/*
# Fix recursive search-vector trigger on books

1. Problem
`books_search_vector_update()` runs AFTER INSERT OR UPDATE on `books` and
performs an UPDATE on `books` itself. The nested UPDATE re-fired the same
trigger, recursing until the stack depth limit was hit (any insert failed).

2. Fix
Add a recursion guard using `pg_trigger_depth()`: when the trigger fires as
part of another trigger's nested UPDATE, it returns immediately without
touching the row. Top-level inserts/updates still rebuild the vector.

3. Security
No policy or grant changes; function stays SECURITY DEFINER with a pinned
search_path.
*/

CREATE OR REPLACE FUNCTION public.books_search_vector_update()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  author_names text;
  publisher_name text;
BEGIN
  IF pg_trigger_depth() > 1 THEN
    RETURN NEW;
  END IF;

  SELECT string_agg(a.name, ' ') INTO author_names
  FROM public.book_authors ba JOIN public.authors a ON a.id = ba.author_id
  WHERE ba.book_id = NEW.id;

  SELECT p.name INTO publisher_name
  FROM public.publishers p WHERE p.id = NEW.publisher_id;

  UPDATE public.books
  SET search_vector =
    setweight(to_tsvector('english', coalesce(NEW.title, '')), 'A') ||
    setweight(to_tsvector('english', coalesce(author_names, '')), 'A') ||
    setweight(to_tsvector('english', coalesce(NEW.isbn, '')), 'B') ||
    setweight(to_tsvector('english', coalesce(publisher_name, '')), 'B') ||
    setweight(to_tsvector('english', coalesce(NEW.subtitle, '')), 'C') ||
    setweight(to_tsvector('english', coalesce(NEW.genre, '')), 'C') ||
    setweight(to_tsvector('english', coalesce(NEW.description, '')), 'D')
  WHERE id = NEW.id;

  RETURN NEW;
END;
$$;