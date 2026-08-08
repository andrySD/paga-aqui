-- Place reporting (#39): counts, reports table, grace period, cron soft-hide

ALTER TABLE public.places
  ADD COLUMN IF NOT EXISTS report_count integer NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS report_threshold_at timestamptz NULL;

COMMENT ON COLUMN public.places.report_count IS 'Number of unique user reports for this place';
COMMENT ON COLUMN public.places.report_threshold_at IS 'When report_count first crossed >10; starts 30-day grace period';

CREATE TABLE IF NOT EXISTS public.place_reports (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  place_id uuid NOT NULL REFERENCES public.places(id) ON DELETE CASCADE,
  reporter_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (place_id, reporter_id)
);

CREATE INDEX IF NOT EXISTS place_reports_place_id_idx ON public.place_reports (place_id);
CREATE INDEX IF NOT EXISTS place_reports_reporter_id_idx ON public.place_reports (reporter_id);

ALTER TABLE public.place_reports ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS place_reports_insert_own ON public.place_reports;
CREATE POLICY place_reports_insert_own
  ON public.place_reports
  FOR INSERT
  TO authenticated
  WITH CHECK (
    reporter_id = auth.uid()
    AND NOT EXISTS (
      SELECT 1 FROM public.places p
      WHERE p.id = place_id AND p.created_by = auth.uid()
    )
  );

DROP POLICY IF EXISTS place_reports_select_own ON public.place_reports;
CREATE POLICY place_reports_select_own
  ON public.place_reports
  FOR SELECT
  TO authenticated
  USING (reporter_id = auth.uid());

-- Increment report_count; set threshold when crossing >10
CREATE OR REPLACE FUNCTION public.handle_place_report_insert()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  new_count integer;
BEGIN
  UPDATE public.places
  SET report_count = report_count + 1
  WHERE id = NEW.place_id
  RETURNING report_count INTO new_count;

  IF new_count > 10 THEN
    UPDATE public.places
    SET report_threshold_at = COALESCE(report_threshold_at, now())
    WHERE id = NEW.place_id;
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS place_reports_after_insert ON public.place_reports;
CREATE TRIGGER place_reports_after_insert
  AFTER INSERT ON public.place_reports
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_place_report_insert();

-- Creator content update resets reports (not is_hidden-only updates)
CREATE OR REPLACE FUNCTION public.handle_place_content_update_reset_reports()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NEW.is_hidden IS DISTINCT FROM OLD.is_hidden
     AND NEW.title IS NOT DISTINCT FROM OLD.title
     AND NEW.description IS NOT DISTINCT FROM OLD.description
     AND NEW.lat IS NOT DISTINCT FROM OLD.lat
     AND NEW.lng IS NOT DISTINCT FROM OLD.lng THEN
    RETURN NEW;
  END IF;

  IF NEW.title IS DISTINCT FROM OLD.title
     OR NEW.description IS DISTINCT FROM OLD.description
     OR NEW.lat IS DISTINCT FROM OLD.lat
     OR NEW.lng IS DISTINCT FROM OLD.lng THEN
    NEW.report_count := 0;
    NEW.report_threshold_at := NULL;
    DELETE FROM public.place_reports WHERE place_id = NEW.id;
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS places_before_update_reset_reports ON public.places;
CREATE TRIGGER places_before_update_reset_reports
  BEFORE UPDATE ON public.places
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_place_content_update_reset_reports();

-- Enable pg_cron and schedule daily soft-hide after 30-day grace
CREATE EXTENSION IF NOT EXISTS pg_cron WITH SCHEMA pg_catalog;

GRANT USAGE ON SCHEMA cron TO postgres;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA cron TO postgres;

SELECT cron.schedule(
  'soft_hide_ignored_reported_places',
  '0 4 * * *',
  $$UPDATE public.places
     SET is_hidden = true
     WHERE is_hidden = false
       AND report_count > 10
       AND report_threshold_at IS NOT NULL
       AND report_threshold_at < now() - interval '30 days'$$
);
