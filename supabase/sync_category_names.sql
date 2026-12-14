-- ISM Digital Museum category-name synchronisation.
-- Keep legacy exhibits.category in sync with exhibition_categories.name.
-- Trigger executes with the caller's permissions; admin-only RLS on categories/exhibits remains enforced.
CREATE OR REPLACE FUNCTION private.museum_category_name_cascade()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN
 IF NEW.name IS DISTINCT FROM OLD.name THEN
  UPDATE public.exhibits SET category=NEW.name
  WHERE category_id=NEW.id AND category IS DISTINCT FROM NEW.name;
 END IF;
 RETURN NEW;
END; $$;
REVOKE ALL ON FUNCTION private.museum_category_name_cascade() FROM PUBLIC, anon, authenticated;
DROP TRIGGER IF EXISTS museum_category_name_cascade ON public.exhibition_categories;
CREATE TRIGGER museum_category_name_cascade
AFTER UPDATE OF name ON public.exhibition_categories
FOR EACH ROW EXECUTE FUNCTION private.museum_category_name_cascade();
