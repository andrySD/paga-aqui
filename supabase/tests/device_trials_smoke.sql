BEGIN;

DO $device_trial_test$
DECLARE
  v_android_id constant text := 'cursor-device-trial-smoke-20260912';
  v_paid_android_id constant text :=
    'cursor-paid-before-trial-smoke-20260912';
  v_first_claim jsonb;
  v_result jsonb;
  v_first_consumed_at timestamptz;
BEGIN
  DELETE FROM private.device_trials
   WHERE device_hash IN (
     private.device_trial_hash(v_android_id),
     private.device_trial_hash(v_paid_android_id)
   );

  v_result := public.get_device_trial(v_android_id);
  IF v_result->>'status' <> 'unclaimed' THEN
    RAISE EXCEPTION 'expected unclaimed, got %', v_result;
  END IF;

  v_first_claim := public.claim_device_trial(v_android_id);
  IF v_first_claim->>'status' <> 'active'
     OR (v_first_claim->>'newly_claimed')::boolean IS NOT TRUE
     OR (v_first_claim->>'expires_at')::timestamptz
        - (v_first_claim->>'started_at')::timestamptz
        <> interval '72 hours' THEN
    RAISE EXCEPTION 'invalid first claim: %', v_first_claim;
  END IF;

  v_result := public.claim_device_trial(v_android_id);
  IF v_result->>'status' <> 'active'
     OR (v_result->>'newly_claimed')::boolean IS NOT FALSE
     OR v_result->>'started_at' <> v_first_claim->>'started_at'
     OR v_result->>'expires_at' <> v_first_claim->>'expires_at' THEN
    RAISE EXCEPTION 'claim was not idempotent: %', v_result;
  END IF;

  v_result := public.consume_device_trial(v_android_id);
  v_first_consumed_at := (v_result->>'consumed_at')::timestamptz;
  IF v_result->>'status' <> 'consumed'
     OR v_first_consumed_at IS NULL THEN
    RAISE EXCEPTION 'invalid consume result: %', v_result;
  END IF;

  v_result := public.consume_device_trial(v_android_id);
  IF v_result->>'status' <> 'consumed'
     OR (v_result->>'consumed_at')::timestamptz
        IS DISTINCT FROM v_first_consumed_at THEN
    RAISE EXCEPTION 'consume was not idempotent: %', v_result;
  END IF;

  v_result := public.claim_device_trial(v_android_id);
  IF v_result->>'status' <> 'consumed'
     OR (v_result->>'newly_claimed')::boolean IS NOT FALSE THEN
    RAISE EXCEPTION 'claim revived a consumed trial: %', v_result;
  END IF;

  v_result := public.consume_device_trial(v_paid_android_id);
  IF v_result->>'status' <> 'consumed'
     OR v_result->>'started_at' IS NOT NULL
     OR v_result->>'expires_at' IS NOT NULL THEN
    RAISE EXCEPTION 'paid-before-trial created a window: %', v_result;
  END IF;

  v_result := public.claim_device_trial(v_paid_android_id);
  IF v_result->>'status' <> 'consumed'
     OR v_result->>'started_at' IS NOT NULL
     OR v_result->>'expires_at' IS NOT NULL
     OR (v_result->>'newly_claimed')::boolean IS NOT FALSE THEN
    RAISE EXCEPTION 'claim revived paid-before-trial device: %', v_result;
  END IF;

  DELETE FROM private.device_trials
   WHERE device_hash IN (
     private.device_trial_hash(v_android_id),
     private.device_trial_hash(v_paid_android_id)
   );
END;
$device_trial_test$;

DO $device_trial_security_test$
BEGIN
  IF has_schema_privilege('anon', 'private', 'USAGE')
     OR has_schema_privilege('authenticated', 'private', 'USAGE')
     OR has_table_privilege(
          'anon',
          'private.device_trials',
          'SELECT,INSERT,UPDATE,DELETE'
        )
     OR has_table_privilege(
          'authenticated',
          'private.device_trials',
          'SELECT,INSERT,UPDATE,DELETE'
        ) THEN
    RAISE EXCEPTION 'device trial storage is directly accessible';
  END IF;

  IF has_function_privilege(
       'anon',
       'private.device_trial_hash(text)',
       'EXECUTE'
     )
     OR has_function_privilege(
       'authenticated',
       'private.device_trial_hash(text)',
       'EXECUTE'
     ) THEN
    RAISE EXCEPTION 'private device hash helper is externally executable';
  END IF;

  IF NOT (
    has_function_privilege(
      'anon',
      'public.get_device_trial(text)',
      'EXECUTE'
    )
    AND has_function_privilege(
      'anon',
      'public.claim_device_trial(text)',
      'EXECUTE'
    )
    AND has_function_privilege(
      'anon',
      'public.consume_device_trial(text)',
      'EXECUTE'
    )
    AND has_function_privilege(
      'authenticated',
      'public.get_device_trial(text)',
      'EXECUTE'
    )
    AND has_function_privilege(
      'authenticated',
      'public.claim_device_trial(text)',
      'EXECUTE'
    )
    AND has_function_privilege(
      'authenticated',
      'public.consume_device_trial(text)',
      'EXECUTE'
    )
  ) THEN
    RAISE EXCEPTION 'device trial RPC grants are incomplete';
  END IF;

  IF EXISTS (
    SELECT 1
      FROM pg_proc p
      JOIN pg_namespace n ON n.oid = p.pronamespace
     WHERE p.proname IN (
       'device_trial_hash',
       'get_device_trial',
       'claim_device_trial',
       'consume_device_trial'
     )
       AND (
         NOT p.prosecdef
         OR NOT p.proconfig @> ARRAY['search_path=""']
       )
  ) THEN
    RAISE EXCEPTION 'device trial functions are not hardened';
  END IF;
END;
$device_trial_security_test$;

ROLLBACK;

SELECT 'device trial lifecycle passed' AS result;
