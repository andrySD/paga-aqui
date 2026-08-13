-- Account deletion (#68): orphan places instead of blocking auth.users delete.
-- Favorites and reports already CASCADE; places stay on the map unless hidden.

ALTER TABLE public.places DROP CONSTRAINT places_created_by_fkey;

ALTER TABLE public.places
  ADD CONSTRAINT places_created_by_fkey
  FOREIGN KEY (created_by) REFERENCES auth.users(id)
  ON DELETE SET NULL;
