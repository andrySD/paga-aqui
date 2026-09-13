BEGIN;

DO $contact_message_test$
DECLARE
  v_result jsonb;
  v_id uuid;
  v_failed boolean;
  i integer;
BEGIN
  DELETE FROM private.contact_messages
   WHERE email IN (
     'smoke-phone@example.test',
     'smoke-email@example.test',
     'smoke-rate@example.test'
   )
      OR phone IN ('+5351111111', '+5352222222', '+5353333333')
      OR device_hash IN (
        private.device_trial_hash('smoke-contact-device-a'),
        private.device_trial_hash('smoke-contact-device-b'),
        private.device_trial_hash('smoke-contact-device-store')
      )
      OR message LIKE 'Anon cap %';

  BEGIN
    PERFORM public.submit_contact_message(
      'Seven digits should fail',
      '1234567',
      NULL,
      'license'
    );
    RAISE EXCEPTION 'seven-digit phone was accepted';
  EXCEPTION
    WHEN others THEN
      IF SQLERRM = 'seven-digit phone was accepted' THEN
        RAISE;
      END IF;
      IF SQLERRM <> 'invalid contact message' THEN
        RAISE EXCEPTION 'unexpected short-phone error: %', SQLERRM;
      END IF;
  END;

  BEGIN
    PERFORM public.submit_contact_message(
      '   ',
      '+5351111111',
      NULL,
      'license'
    );
    RAISE EXCEPTION 'empty message was accepted';
  EXCEPTION
    WHEN others THEN
      IF SQLERRM = 'empty message was accepted' THEN
        RAISE;
      END IF;
      IF SQLERRM <> 'invalid contact message' THEN
        RAISE EXCEPTION 'unexpected empty-message error: %', SQLERRM;
      END IF;
  END;

  v_result := public.submit_contact_message(
    'Need help with the paywall',
    NULL,
    NULL,
    'license'
  );
  IF NOT EXISTS (
    SELECT 1
      FROM private.contact_messages
     WHERE id = (v_result->>'id')::uuid
       AND message = 'Need help with the paywall'
       AND phone IS NULL
       AND email IS NULL
       AND source = 'license'
       AND device_hash IS NULL
  ) THEN
    RAISE EXCEPTION 'message-only row was not stored correctly';
  END IF;

  v_result := public.submit_contact_message(
    'Need help with the paywall hashed',
    NULL,
    NULL,
    'license',
    'smoke-contact-device-store'
  );
  IF NOT EXISTS (
    SELECT 1
      FROM private.contact_messages
     WHERE id = (v_result->>'id')::uuid
       AND device_hash = private.device_trial_hash('smoke-contact-device-store')
       AND user_id IS NULL
  ) THEN
    RAISE EXCEPTION 'device hash was not stored';
  END IF;

  v_result := public.submit_contact_message(
    '  Phone only problem  ',
    '+53 5 111 1111',
    '  ',
    'license'
  );
  v_id := (v_result->>'id')::uuid;
  IF v_id IS NULL OR v_result->>'created_at' IS NULL THEN
    RAISE EXCEPTION 'phone-only insert failed: %', v_result;
  END IF;
  IF NOT EXISTS (
    SELECT 1
      FROM private.contact_messages
     WHERE id = v_id
       AND message = 'Phone only problem'
       AND phone = '+5351111111'
       AND email IS NULL
       AND source = 'license'
       AND user_id IS NULL
  ) THEN
    RAISE EXCEPTION 'phone-only row was not stored correctly';
  END IF;

  v_result := public.submit_contact_message(
    'Email only suggestion',
    NULL,
    '  smoke-email@example.test  ',
    'trial'
  );
  IF NOT EXISTS (
    SELECT 1
      FROM private.contact_messages
     WHERE id = (v_result->>'id')::uuid
       AND email = 'smoke-email@example.test'
       AND phone IS NULL
       AND source = 'trial'
  ) THEN
    RAISE EXCEPTION 'email-only row was not stored correctly';
  END IF;

  FOR i IN 1..10 LOOP
    PERFORM public.submit_contact_message(
      'Rate ' || i::text,
      '+5353333333',
      'smoke-rate@example.test',
      'profile'
    );
  END LOOP;

  v_failed := false;
  BEGIN
    PERFORM public.submit_contact_message(
      'Rate 11 should fail',
      '+5353333333',
      'smoke-rate@example.test',
      'profile'
    );
  EXCEPTION
    WHEN others THEN
      v_failed := true;
      IF SQLERRM <> 'over_request_rate_limit' THEN
        RAISE EXCEPTION 'unexpected rate-limit error: %', SQLERRM;
      END IF;
  END;
  IF NOT v_failed THEN
    RAISE EXCEPTION 'eleventh hourly message for the same contact was accepted';
  END IF;

  FOR i IN 1..10 LOOP
    PERFORM public.submit_contact_message(
      'Device rate',
      NULL,
      NULL,
      'license',
      'smoke-contact-device-a'
    );
  END LOOP;

  v_failed := false;
  BEGIN
    PERFORM public.submit_contact_message(
      'Device rate 11 should fail',
      NULL,
      NULL,
      'license',
      'smoke-contact-device-a'
    );
  EXCEPTION
    WHEN others THEN
      v_failed := true;
      IF SQLERRM <> 'over_request_rate_limit' THEN
        RAISE EXCEPTION 'unexpected device rate-limit error: %', SQLERRM;
      END IF;
  END;
  IF NOT v_failed THEN
    RAISE EXCEPTION 'eleventh hourly message for the same device was accepted';
  END IF;

  v_result := public.submit_contact_message(
    'Other device still works',
    NULL,
    NULL,
    'license',
    'smoke-contact-device-b'
  );
  IF v_result->>'id' IS NULL THEN
    RAISE EXCEPTION 'a different device was blocked by another device limit';
  END IF;

  BEGIN
    PERFORM public.submit_contact_message(
      'Invalid android id still sends',
      NULL,
      NULL,
      'license',
      repeat('x', 300)
    );
  EXCEPTION
    WHEN others THEN
      RAISE EXCEPTION 'invalid ANDROID_ID blocked submit: %', SQLERRM;
  END;

  FOR i IN 1..12 LOOP
    PERFORM public.submit_contact_message(
      'Anon cap ' || i::text,
      NULL,
      NULL,
      'license'
    );
  END LOOP;

  DELETE FROM private.contact_messages
   WHERE email IN (
     'smoke-phone@example.test',
     'smoke-email@example.test',
     'smoke-rate@example.test'
   )
      OR phone IN ('+5351111111', '+5352222222', '+5353333333')
      OR device_hash IN (
        private.device_trial_hash('smoke-contact-device-a'),
        private.device_trial_hash('smoke-contact-device-b'),
        private.device_trial_hash('smoke-contact-device-store')
      )
      OR message LIKE 'Anon cap %'
      OR message IN (
        'Device rate',
        'Need help with the paywall hashed',
        'Other device still works',
        'Invalid android id still sends'
      );
END;
$contact_message_test$;

DO $contact_message_security_test$
BEGIN
  IF has_schema_privilege('anon', 'private', 'USAGE')
     OR has_schema_privilege('authenticated', 'private', 'USAGE')
     OR has_table_privilege(
          'anon',
          'private.contact_messages',
          'SELECT,INSERT,UPDATE,DELETE'
        )
     OR has_table_privilege(
          'authenticated',
          'private.contact_messages',
          'SELECT,INSERT,UPDATE,DELETE'
        ) THEN
    RAISE EXCEPTION 'contact message storage is directly accessible';
  END IF;

  IF has_function_privilege(
       'anon',
       'private.normalize_contact_phone(text)',
       'EXECUTE'
     )
     OR has_function_privilege(
       'authenticated',
       'private.normalize_contact_phone(text)',
       'EXECUTE'
     )
     OR has_function_privilege(
       'anon',
       'private.normalize_contact_email(text)',
       'EXECUTE'
     )
     OR has_function_privilege(
       'authenticated',
       'private.normalize_contact_email(text)',
       'EXECUTE'
     ) THEN
    RAISE EXCEPTION 'private contact helpers are externally executable';
  END IF;

  IF NOT (
    has_function_privilege(
      'anon',
      'public.submit_contact_message(text, text, text, text, text)',
      'EXECUTE'
    )
    AND has_function_privilege(
      'authenticated',
      'public.submit_contact_message(text, text, text, text, text)',
      'EXECUTE'
    )
  ) THEN
    RAISE EXCEPTION 'contact message RPC grants are incomplete';
  END IF;

  IF EXISTS (
    SELECT 1
      FROM pg_proc p
      JOIN pg_namespace n ON n.oid = p.pronamespace
     WHERE p.proname IN (
       'normalize_contact_phone',
       'normalize_contact_email',
       'submit_contact_message'
     )
       AND (
         NOT p.prosecdef
         OR NOT p.proconfig @> ARRAY['search_path=""']
       )
       AND p.proname = 'submit_contact_message'
  ) THEN
    RAISE EXCEPTION 'submit_contact_message is not hardened';
  END IF;

  IF EXISTS (
    SELECT 1
      FROM pg_proc p
      JOIN pg_namespace n ON n.oid = p.pronamespace
     WHERE p.proname = 'submit_contact_message'
       AND (
         NOT p.prosecdef
         OR NOT p.proconfig @> ARRAY['search_path=""']
       )
  ) THEN
    RAISE EXCEPTION 'submit_contact_message is not hardened';
  END IF;
END;
$contact_message_security_test$;

ROLLBACK;

SELECT 'contact messages smoke passed' AS result;
