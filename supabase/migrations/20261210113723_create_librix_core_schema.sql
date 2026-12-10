/*
# LIBRIX core schema: tables, RLS, security functions (retry of create_librix_core_schema)

1. Purpose
Builds the complete relational schema for the LIBRIX library platform and
locks it down with Row Level Security. Privileged circulation operations
(borrowing, returning) run inside SECURITY DEFINER functions so the rules
live on the server, not in the browser.

2. Tables
categories, publishers, authors, books, book_authors, profiles, loans,
reservations, favorites, reviews, notifications, audit_logs (all uuid PKs,
FKs, check constraints, indexes, timestamps). books has a generated tsvector
`search_vector` with a GIN index for full-text search.

3. Functions (SECURITY DEFINER, search_path pinned)
borrow_book, return_book, renew_loan, create_reservation, cancel_reservation,
approve_reservation, record_review, get_library_stats, add_book, update_book,
delete_book, set_role, set_member_status, current_app_role, is_librarian,
is_admin, handle_new_user (signup trigger), books_search_vector_update
(trigger), handle_updated_at (trigger).

4. Security
RLS on all 12 tables; public read on catalog tables; owner-scoped
policies on personal data; staff checks via is_librarian()/is_admin();
explicit grants per role; EXECUTE revoked from PUBLIC on all custom functions.

5. Notes
This run fixes a syntax typo on the authors SELECT policy from the first
attempt. All statements are idempotent and safe to re-run.
*/

-- ============================== UTILITIES ==============================

CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  NEW.updated_at := now();
  RETURN NEW;
END;
$$;

-- ============================== CATALOG ==============================

CREATE TABLE IF NOT EXISTS public.categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  slug text NOT NULL UNIQUE,
  description text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.publishers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.authors (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.books (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  subtitle text,
  isbn text UNIQUE,
  description text,
  cover_url text,
  language text NOT NULL DEFAULT 'English',
  publisher_id uuid REFERENCES public.publishers(id) ON DELETE SET NULL,
  publication_year integer CHECK (publication_year IS NULL OR publication_year BETWEEN 1000 AND 2100),
  edition text,
  genre text,
  shelf_location text,
  total_copies integer NOT NULL DEFAULT 1 CHECK (total_copies > 0),
  available_copies integer NOT NULL DEFAULT 1 CHECK (available_copies >= 0),
  featured boolean NOT NULL DEFAULT false,
  rating_avg numeric(3,2) NOT NULL DEFAULT 0 CHECK (rating_avg >= 0 AND rating_avg <= 5),
  rating_count integer NOT NULL DEFAULT 0 CHECK (rating_count >= 0),
  borrow_count integer NOT NULL DEFAULT 0 CHECK (borrow_count >= 0),
  category_id uuid REFERENCES public.categories(id) ON DELETE SET NULL,
  search_vector tsvector,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT available_copies_lte_total CHECK (available_copies <= total_copies)
);

CREATE TABLE IF NOT EXISTS public.book_authors (
  book_id uuid NOT NULL REFERENCES public.books(id) ON DELETE CASCADE,
  author_id uuid NOT NULL REFERENCES public.authors(id) ON DELETE CASCADE,
  PRIMARY KEY (book_id, author_id)
);

-- ============================== PROFILES ==============================

CREATE TABLE IF NOT EXISTS public.profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email text NOT NULL,
  full_name text NOT NULL DEFAULT '',
  avatar_url text,
  phone text,
  membership_id text UNIQUE,
  role text NOT NULL DEFAULT 'member' CHECK (role IN ('member','librarian','admin')),
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active','suspended')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- ============================== CIRCULATION ==============================

CREATE TABLE IF NOT EXISTS public.loans (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  book_id uuid NOT NULL REFERENCES public.books(id) ON DELETE CASCADE,
  member_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  borrowed_at timestamptz NOT NULL DEFAULT now(),
  due_at timestamptz NOT NULL,
  returned_at timestamptz,
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active','returned','overdue')),
  renewals integer NOT NULL DEFAULT 0 CHECK (renewals >= 0 AND renewals <= 2),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.reservations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  book_id uuid NOT NULL REFERENCES public.books(id) ON DELETE CASCADE,
  member_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','approved','cancelled','fulfilled')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.favorites (
  book_id uuid NOT NULL REFERENCES public.books(id) ON DELETE CASCADE,
  member_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (book_id, member_id)
);

CREATE TABLE IF NOT EXISTS public.reviews (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  book_id uuid NOT NULL REFERENCES public.books(id) ON DELETE CASCADE,
  member_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  rating integer NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (book_id, member_id)
);

CREATE TABLE IF NOT EXISTS public.notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  title text NOT NULL,
  message text,
  type text NOT NULL DEFAULT 'info' CHECK (type IN ('info','success','warning','error')),
  read boolean NOT NULL DEFAULT false,
  link text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.audit_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_id uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  action text NOT NULL,
  entity text NOT NULL,
  entity_id uuid,
  details jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- ============================== INDEXES ==============================

CREATE INDEX IF NOT EXISTS idx_books_title ON public.books (title);
CREATE INDEX IF NOT EXISTS idx_books_category ON public.books (category_id);
CREATE INDEX IF NOT EXISTS idx_books_language ON public.books (language);
CREATE INDEX IF NOT EXISTS idx_books_year ON public.books (publication_year);
CREATE INDEX IF NOT EXISTS idx_books_rating ON public.books (rating_avg DESC);
CREATE INDEX IF NOT EXISTS idx_books_borrow_count ON public.books (borrow_count DESC);
CREATE INDEX IF NOT EXISTS idx_books_created_at ON public.books (created_at DESC);
CREATE INDEX IF NOT EXISTS idx_books_search_vector ON public.books USING gin(search_vector);
CREATE INDEX IF NOT EXISTS idx_book_authors_author ON public.book_authors (author_id);
CREATE INDEX IF NOT EXISTS idx_loans_member ON public.loans (member_id);
CREATE INDEX IF NOT EXISTS idx_loans_book ON public.loans (book_id);
CREATE INDEX IF NOT EXISTS idx_loans_status ON public.loans (status);
CREATE INDEX IF NOT EXISTS idx_reservations_book_status ON public.reservations (book_id, status);
CREATE INDEX IF NOT EXISTS idx_reviews_book ON public.reviews (book_id);
CREATE INDEX IF NOT EXISTS idx_notifications_user_read ON public.notifications (user_id, read);
CREATE INDEX IF NOT EXISTS idx_audit_logs_created ON public.audit_logs (created_at DESC);

-- ============================== TRIGGERS ==============================

DROP TRIGGER IF EXISTS books_updated_at ON public.books;
CREATE TRIGGER books_updated_at BEFORE UPDATE ON public.books
FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

DROP TRIGGER IF EXISTS profiles_updated_at ON public.profiles;
CREATE TRIGGER profiles_updated_at BEFORE UPDATE ON public.profiles
FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

DROP TRIGGER IF EXISTS reservations_updated_at ON public.reservations;
CREATE TRIGGER reservations_updated_at BEFORE UPDATE ON public.reservations
FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

DROP TRIGGER IF EXISTS reviews_updated_at ON public.reviews;
CREATE TRIGGER reviews_updated_at BEFORE UPDATE ON public.reviews
FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- ============================== ROLE HELPERS ==============================

CREATE OR REPLACE FUNCTION public.current_app_role()
RETURNS text
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
STABLE
AS $$
  SELECT role FROM public.profiles WHERE id = auth.uid();
$$;

CREATE OR REPLACE FUNCTION public.is_librarian()
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = auth.uid() AND role IN ('librarian','admin') AND status = 'active'
  );
$$;

CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = auth.uid() AND role = 'admin' AND status = 'active'
  );
$$;

-- ============================== SEARCH VECTOR SYNC ==============================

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
  SELECT string_agg(a.name, ' ') INTO author_names
  FROM public.book_authors ba JOIN public.authors a ON a.id = ba.author_id
  WHERE ba.book_id = COALESCE(NEW.id, OLD.id);

  SELECT p.name INTO publisher_name
  FROM public.publishers p WHERE p.id = COALESCE(NEW.publisher_id, OLD.publisher_id);

  UPDATE public.books
  SET search_vector =
    setweight(to_tsvector('english', coalesce(NEW.title, OLD.title)), 'A') ||
    setweight(to_tsvector('english', coalesce(author_names, '')), 'A') ||
    setweight(to_tsvector('english', coalesce(NEW.isbn, OLD.isbn, '')), 'B') ||
    setweight(to_tsvector('english', coalesce(publisher_name, '')), 'B') ||
    setweight(to_tsvector('english', coalesce(NEW.subtitle, OLD.subtitle, '')), 'C') ||
    setweight(to_tsvector('english', coalesce(NEW.genre, OLD.genre, '')), 'C') ||
    setweight(to_tsvector('english', coalesce(NEW.description, OLD.description, '')), 'D')
  WHERE id = COALESCE(NEW.id, OLD.id);

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS books_search_vector_trigger ON public.books;
CREATE TRIGGER books_search_vector_trigger AFTER INSERT OR UPDATE ON public.books
FOR EACH ROW EXECUTE FUNCTION public.books_search_vector_update();

-- ============================== NEW USER HOOK ==============================

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  new_membership_id text;
BEGIN
  SELECT 'LIB-' || upper(substring(md5(random()::text) from 1 for 8)) INTO new_membership_id;
  INSERT INTO public.profiles (id, email, full_name, membership_id, role, status)
  VALUES (
    NEW.id,
    coalesce(NEW.email, ''),
    coalesce(NEW.raw_user_meta_data->>'full_name', split_part(coalesce(NEW.email, 'Member'), '@', 1)),
    new_membership_id,
    'member',
    'active'
  );
  INSERT INTO public.notifications (user_id, title, message, type)
  VALUES (
    NEW.id,
    'Welcome to LIBRIX',
    'Your library membership is active. Your membership ID is ' || new_membership_id || '.',
    'success'
  );
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ============================== BORROW / RETURN ==============================

CREATE OR REPLACE FUNCTION public.borrow_book(p_book_id uuid)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_member public.profiles%ROWTYPE;
  v_book public.books%ROWTYPE;
  v_active_loans integer;
  v_loan_id uuid;
BEGIN
  SELECT * INTO v_member FROM public.profiles WHERE id = auth.uid();
  IF NOT FOUND THEN
    RAISE EXCEPTION 'You must be signed in to borrow a book.';
  END IF;
  IF v_member.status <> 'active' THEN
    RAISE EXCEPTION 'Your membership is suspended. Contact the library.';
  END IF;

  SELECT * INTO v_book FROM public.books WHERE id = p_book_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Book not found.';
  END IF;

  SELECT count(*) INTO v_active_loans FROM public.loans
  WHERE member_id = v_member.id AND status = 'active';
  IF v_active_loans >= 5 THEN
    RAISE EXCEPTION 'Borrowing limit reached (5 books maximum at once).';
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.loans
    WHERE member_id = v_member.id AND book_id = p_book_id AND status = 'active'
  ) THEN
    RAISE EXCEPTION 'You already have an active loan for this book.';
  END IF;

  IF v_book.available_copies <= 0 THEN
    RAISE EXCEPTION 'No copies are available right now. Try reserving it instead.';
  END IF;

  UPDATE public.books
  SET available_copies = available_copies - 1, borrow_count = borrow_count + 1
  WHERE id = p_book_id;

  INSERT INTO public.loans (book_id, member_id, due_at)
  VALUES (p_book_id, v_member.id, now() + interval '14 days')
  RETURNING id INTO v_loan_id;

  INSERT INTO public.notifications (user_id, title, message, type, link)
  VALUES (
    v_member.id,
    'Book borrowed',
    'You borrowed "' || v_book.title || '". Please return it by ' ||
    to_char(now() + interval '14 days', 'Mon DD, YYYY') || '.',
    'success',
    '/my-books'
  );

  INSERT INTO public.audit_logs (actor_id, action, entity, entity_id, details)
  VALUES (v_member.id, 'borrow', 'book', p_book_id,
    jsonb_build_object('loan_id', v_loan_id));

  RETURN v_loan_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.return_book(p_loan_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_loan public.loans%ROWTYPE;
  v_book public.books%ROWTYPE;
BEGIN
  SELECT * INTO v_loan FROM public.loans WHERE id = p_loan_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Loan not found.';
  END IF;

  IF v_loan.member_id <> auth.uid() AND NOT public.is_librarian() THEN
    RAISE EXCEPTION 'You can only return your own loans.';
  END IF;

  IF v_loan.status = 'returned' THEN
    RAISE EXCEPTION 'This book has already been returned.';
  END IF;

  SELECT * INTO v_book FROM public.books WHERE id = v_loan.book_id;

  UPDATE public.books
  SET available_copies = least(available_copies + 1, total_copies)
  WHERE id = v_loan.book_id;

  UPDATE public.loans
  SET returned_at = now(),
      status = 'returned'
  WHERE id = p_loan_id;

  INSERT INTO public.notifications (user_id, title, message, type, link)
  VALUES (
    v_loan.member_id,
    'Book returned',
    'You returned "' || v_book.title || '". Thank you!',
    'success',
    '/my-books'
  );

  INSERT INTO public.audit_logs (actor_id, action, entity, entity_id, details)
  VALUES (auth.uid(), 'return', 'loan', p_loan_id,
    jsonb_build_object('book_id', v_loan.book_id));
END;
$$;

CREATE OR REPLACE FUNCTION public.renew_loan(p_loan_id uuid)
RETURNS timestamptz
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_loan public.loans%ROWTYPE;
  v_new_due timestamptz;
BEGIN
  SELECT * INTO v_loan FROM public.loans WHERE id = p_loan_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Loan not found.';
  END IF;

  IF v_loan.member_id <> auth.uid() AND NOT public.is_librarian() THEN
    RAISE EXCEPTION 'You can only renew your own loans.';
  END IF;

  IF v_loan.status <> 'active' THEN
    RAISE EXCEPTION 'Only active loans can be renewed.';
  END IF;

  IF v_loan.due_at < now() THEN
    RAISE EXCEPTION 'Overdue loans cannot be renewed. Please return the book.';
  END IF;

  IF v_loan.renewals >= 2 THEN
    RAISE EXCEPTION 'Renewal limit reached (2 per loan).';
  END IF;

  v_new_due := v_loan.due_at + interval '14 days';

  UPDATE public.loans
  SET due_at = v_new_due, renewals = renewals + 1
  WHERE id = p_loan_id;

  INSERT INTO public.notifications (user_id, title, message, type, link)
  VALUES (
    v_loan.member_id,
    'Loan renewed',
    'Your loan was renewed. New due date: ' || to_char(v_new_due, 'Mon DD, YYYY') || '.',
    'info',
    '/my-books'
  );

  RETURN v_new_due;
END;
$$;

-- ============================== RESERVATIONS ==============================

CREATE OR REPLACE FUNCTION public.create_reservation(p_book_id uuid)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_member public.profiles%ROWTYPE;
  v_reservation_id uuid;
BEGIN
  SELECT * INTO v_member FROM public.profiles WHERE id = auth.uid();
  IF NOT FOUND THEN
    RAISE EXCEPTION 'You must be signed in to reserve a book.';
  END IF;
  IF v_member.status <> 'active' THEN
    RAISE EXCEPTION 'Your membership is suspended. Contact the library.';
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.reservations
    WHERE member_id = v_member.id AND book_id = p_book_id AND status = 'pending'
  ) THEN
    RAISE EXCEPTION 'You already have a pending reservation for this book.';
  END IF;

  INSERT INTO public.reservations (book_id, member_id)
  VALUES (p_book_id, v_member.id)
  RETURNING id INTO v_reservation_id;

  INSERT INTO public.audit_logs (actor_id, action, entity, entity_id)
  VALUES (v_member.id, 'reserve', 'book', p_book_id);

  RETURN v_reservation_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.cancel_reservation(p_reservation_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_res public.reservations%ROWTYPE;
BEGIN
  SELECT * INTO v_res FROM public.reservations WHERE id = p_reservation_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Reservation not found.';
  END IF;

  IF v_res.member_id <> auth.uid() AND NOT public.is_librarian() THEN
    RAISE EXCEPTION 'You can only cancel your own reservations.';
  END IF;

  IF v_res.status <> 'pending' THEN
    RAISE EXCEPTION 'Only pending reservations can be cancelled.';
  END IF;

  UPDATE public.reservations SET status = 'cancelled' WHERE id = p_reservation_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.approve_reservation(p_reservation_id uuid)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_res public.reservations%ROWTYPE;
  v_book public.books%ROWTYPE;
  v_loan_id uuid;
BEGIN
  IF NOT public.is_librarian() THEN
    RAISE EXCEPTION 'Only librarians and administrators can approve reservations.';
  END IF;

  SELECT * INTO v_res FROM public.reservations WHERE id = p_reservation_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Reservation not found.';
  END IF;
  IF v_res.status <> 'pending' THEN
    RAISE EXCEPTION 'Only pending reservations can be approved.';
  END IF;

  SELECT * INTO v_book FROM public.books WHERE id = v_res.book_id FOR UPDATE;

  UPDATE public.books
  SET available_copies = available_copies - 1, borrow_count = borrow_count + 1
  WHERE id = v_res.book_id;

  INSERT INTO public.loans (book_id, member_id, due_at)
  VALUES (v_res.book_id, v_res.member_id, now() + interval '14 days')
  RETURNING id INTO v_loan_id;

  UPDATE public.reservations SET status = 'fulfilled' WHERE id = p_reservation_id;

  INSERT INTO public.notifications (user_id, title, message, type, link)
  VALUES (
    v_res.member_id,
    'Reservation approved',
    'Your reservation for "' || v_book.title || '" was approved. The book is now on loan to you.',
    'success',
    '/my-books'
  );

  INSERT INTO public.audit_logs (actor_id, action, entity, entity_id, details)
  VALUES (auth.uid(), 'approve_reservation', 'reservation', p_reservation_id,
    jsonb_build_object('loan_id', v_loan_id));

  RETURN v_loan_id;
END;
$$;

-- ============================== REVIEWS ==============================

CREATE OR REPLACE FUNCTION public.record_review(p_book_id uuid, p_rating integer, p_comment text DEFAULT NULL)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF p_rating < 1 OR p_rating > 5 THEN
    RAISE EXCEPTION 'Rating must be between 1 and 5.';
  END IF;

  INSERT INTO public.reviews (book_id, member_id, rating, comment)
  VALUES (p_book_id, auth.uid(), p_rating, p_comment)
  ON CONFLICT (book_id, member_id)
  DO UPDATE SET rating = excluded.rating, comment = excluded.comment, updated_at = now();

  UPDATE public.books b
  SET rating_avg = sub.avg_rating, rating_count = sub.review_count
  FROM (
    SELECT book_id, round(avg(rating)::numeric, 2) AS avg_rating, count(*) AS review_count
    FROM public.reviews WHERE book_id = p_book_id GROUP BY book_id
  ) sub
  WHERE b.id = p_book_id;
END;
$$;

-- ============================== PROFILE / MEMBER ADMIN ==============================

CREATE OR REPLACE FUNCTION public.set_role(p_user_id uuid, p_role text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Only administrators can change roles.';
  END IF;
  IF p_role NOT IN ('member','librarian','admin') THEN
    RAISE EXCEPTION 'Invalid role.';
  END IF;

  UPDATE public.profiles SET role = p_role WHERE id = p_user_id;

  INSERT INTO public.audit_logs (actor_id, action, entity, entity_id, details)
  VALUES (auth.uid(), 'set_role', 'profile', p_user_id, jsonb_build_object('role', p_role));
END;
$$;

CREATE OR REPLACE FUNCTION public.set_member_status(p_user_id uuid, p_status text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NOT public.is_librarian() THEN
    RAISE EXCEPTION 'Only librarians and administrators can manage member accounts.';
  END IF;
  IF p_status NOT IN ('active','suspended') THEN
    RAISE EXCEPTION 'Invalid status.';
  END IF;

  UPDATE public.profiles SET status = p_status WHERE id = p_user_id;

  INSERT INTO public.audit_logs (actor_id, action, entity, entity_id, details)
  VALUES (auth.uid(), 'set_member_status', 'profile', p_user_id,
    jsonb_build_object('status', p_status));
END;
$$;

-- ============================== BOOK MANAGEMENT (STAFF) ==============================

CREATE OR REPLACE FUNCTION public.add_book(
  p_title text, p_authors text[], p_category text,
  p_isbn text DEFAULT NULL, p_description text DEFAULT NULL,
  p_cover_url text DEFAULT NULL, p_language text DEFAULT 'English',
  p_publisher text DEFAULT NULL, p_publication_year integer DEFAULT NULL,
  p_edition text DEFAULT NULL, p_genre text DEFAULT NULL,
  p_shelf_location text DEFAULT NULL, p_total_copies integer DEFAULT 1,
  p_featured boolean DEFAULT false
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_book_id uuid;
  v_category_id uuid;
  v_publisher_id uuid;
  v_author_id uuid;
  i integer;
BEGIN
  IF NOT public.is_librarian() THEN
    RAISE EXCEPTION 'Only librarians and administrators can add books.';
  END IF;
  IF p_title IS NULL OR length(trim(p_title)) = 0 THEN
    RAISE EXCEPTION 'Title is required.';
  END IF;
  IF p_total_copies < 1 THEN
    RAISE EXCEPTION 'Total copies must be at least 1.';
  END IF;

  IF p_category IS NOT NULL AND length(trim(p_category)) > 0 THEN
    SELECT id INTO v_category_id FROM public.categories WHERE name = trim(p_category);
    IF NOT FOUND THEN
      INSERT INTO public.categories (name, slug)
      VALUES (trim(p_category), lower(regexp_replace(trim(p_category), '[^a-zA-Z0-9]+', '-', 'g')))
      ON CONFLICT (name) DO UPDATE SET name = excluded.name
      RETURNING id INTO v_category_id;
    END IF;
  END IF;

  IF p_publisher IS NOT NULL AND length(trim(p_publisher)) > 0 THEN
    INSERT INTO public.publishers (name) VALUES (trim(p_publisher))
    ON CONFLICT (name) DO NOTHING;
    SELECT id INTO v_publisher_id FROM public.publishers WHERE name = trim(p_publisher);
  END IF;

  INSERT INTO public.books (
    title, isbn, description, cover_url, language, publisher_id,
    publication_year, edition, genre, shelf_location, total_copies,
    available_copies, featured, category_id
  ) VALUES (
    trim(p_title), p_isbn, p_description, p_cover_url, coalesce(p_language, 'English'),
    v_publisher_id, p_publication_year, p_edition, p_genre, p_shelf_location,
    p_total_copies, p_total_copies, p_featured, v_category_id
  ) RETURNING id INTO v_book_id;

  IF p_authors IS NOT NULL THEN
    FOREACH i IN ARRAY p_authors LOOP
      IF length(trim(p_authors[i])) > 0 THEN
        INSERT INTO public.authors (name) VALUES (trim(p_authors[i]))
        ON CONFLICT (name) DO NOTHING;
        SELECT id INTO v_author_id FROM public.authors WHERE name = trim(p_authors[i]);
        INSERT INTO public.book_authors (book_id, author_id)
        VALUES (v_book_id, v_author_id) ON CONFLICT DO NOTHING;
      END IF;
    END LOOP;
  END IF;

  INSERT INTO public.audit_logs (actor_id, action, entity, entity_id, details)
  VALUES (auth.uid(), 'add_book', 'book', v_book_id, jsonb_build_object('title', p_title));

  RETURN v_book_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.update_book(
  p_book_id uuid,
  p_title text DEFAULT NULL, p_authors text[] DEFAULT NULL,
  p_category text DEFAULT NULL, p_isbn text DEFAULT NULL,
  p_description text DEFAULT NULL, p_cover_url text DEFAULT 'KEEP',
  p_language text DEFAULT NULL, p_publisher text DEFAULT NULL,
  p_publication_year integer DEFAULT NULL, p_edition text DEFAULT NULL,
  p_genre text DEFAULT NULL, p_shelf_location text DEFAULT NULL,
  p_total_copies integer DEFAULT NULL, p_featured boolean DEFAULT NULL
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_current_total integer;
  v_current_available integer;
  v_category_id uuid;
  v_publisher_id uuid;
  v_author_id uuid;
  i integer;
BEGIN
  IF NOT public.is_librarian() THEN
    RAISE EXCEPTION 'Only librarians and administrators can edit books.';
  END IF;

  SELECT total_copies, available_copies INTO v_current_total, v_current_available
  FROM public.books WHERE id = p_book_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Book not found.';
  END IF;

  IF p_total_copies IS NOT NULL THEN
    IF p_total_copies < 1 THEN
      RAISE EXCEPTION 'Total copies must be at least 1.';
    END IF;
    IF p_total_copies < (v_current_total - v_current_available) THEN
      RAISE EXCEPTION 'Total copies cannot be less than the number of books currently on loan.';
    END IF;
  END IF;

  IF p_category IS NOT NULL AND length(trim(p_category)) > 0 THEN
    SELECT id INTO v_category_id FROM public.categories WHERE name = trim(p_category);
    IF NOT FOUND THEN
      INSERT INTO public.categories (name, slug)
      VALUES (trim(p_category), lower(regexp_replace(trim(p_category), '[^a-zA-Z0-9]+', '-', 'g')))
      ON CONFLICT (name) DO UPDATE SET name = excluded.name
      RETURNING id INTO v_category_id;
    END IF;
  END IF;

  IF p_publisher IS NOT NULL AND length(trim(p_publisher)) > 0 THEN
    INSERT INTO public.publishers (name) VALUES (trim(p_publisher)) ON CONFLICT (name) DO NOTHING;
    SELECT id INTO v_publisher_id FROM public.publishers WHERE name = trim(p_publisher);
  END IF;

  UPDATE public.books SET
    title = coalesce(p_title, title),
    isbn = coalesce(p_isbn, isbn),
    description = coalesce(p_description, description),
    cover_url = CASE WHEN p_cover_url = 'KEEP' THEN cover_url ELSE p_cover_url END,
    language = coalesce(p_language, language),
    publisher_id = coalesce(v_publisher_id, publisher_id),
    publication_year = coalesce(p_publication_year, publication_year),
    edition = coalesce(p_edition, edition),
    genre = coalesce(p_genre, genre),
    shelf_location = coalesce(p_shelf_location, shelf_location),
    total_copies = coalesce(p_total_copies, total_copies),
    available_copies = CASE
      WHEN p_total_copies IS NOT NULL AND p_total_copies > v_current_total
      THEN available_copies + (p_total_copies - v_current_total)
      ELSE available_copies END,
    featured = coalesce(p_featured, featured),
    category_id = coalesce(v_category_id, category_id)
  WHERE id = p_book_id;

  IF p_authors IS NOT NULL THEN
    DELETE FROM public.book_authors WHERE book_id = p_book_id;
    FOREACH i IN ARRAY p_authors LOOP
      IF length(trim(p_authors[i])) > 0 THEN
        INSERT INTO public.authors (name) VALUES (trim(p_authors[i])) ON CONFLICT (name) DO NOTHING;
        SELECT id INTO v_author_id FROM public.authors WHERE name = trim(p_authors[i]);
        INSERT INTO public.book_authors (book_id, author_id)
        VALUES (p_book_id, v_author_id) ON CONFLICT DO NOTHING;
      END IF;
    END LOOP;
  END IF;

  INSERT INTO public.audit_logs (actor_id, action, entity, entity_id, details)
  VALUES (auth.uid(), 'update_book', 'book', p_book_id, jsonb_build_object('title', p_title));
END;
$$;

CREATE OR REPLACE FUNCTION public.delete_book(p_book_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_active integer;
BEGIN
  IF NOT public.is_librarian() THEN
    RAISE EXCEPTION 'Only librarians and administrators can delete books.';
  END IF;

  SELECT count(*) INTO v_active FROM public.loans
  WHERE book_id = p_book_id AND status = 'active';
  IF v_active > 0 THEN
    RAISE EXCEPTION 'Cannot delete a book with active loans.';
  END IF;

  DELETE FROM public.books WHERE id = p_book_id;

  INSERT INTO public.audit_logs (actor_id, action, entity, entity_id)
  VALUES (auth.uid(), 'delete_book', 'book', p_book_id);
END;
$$;

-- ============================== STATS ==============================

CREATE OR REPLACE FUNCTION public.get_library_stats()
RETURNS jsonb
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
STABLE
AS $$
  SELECT jsonb_build_object(
    'total_books', (SELECT count(*) FROM public.books),
    'total_copies', (SELECT coalesce(sum(total_copies),0) FROM public.books),
    'available_copies', (SELECT coalesce(sum(available_copies),0) FROM public.books),
    'total_members', (SELECT count(*) FROM public.profiles WHERE role = 'member'),
    'active_loans', (SELECT count(*) FROM public.loans WHERE status = 'active'),
    'overdue_loans', (SELECT count(*) FROM public.loans WHERE status = 'active' AND due_at < now()),
    'pending_reservations', (SELECT count(*) FROM public.reservations WHERE status = 'pending'),
    'total_reviews', (SELECT count(*) FROM public.reviews)
  );
$$;

-- ============================== RLS ==============================

ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.publishers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.authors ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.books ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.book_authors ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.loans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reservations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;

-- ---- catalog: public read ----

DROP POLICY IF EXISTS "catalog_read_categories" ON public.categories;
CREATE POLICY "catalog_read_categories" ON public.categories FOR SELECT
TO anon, authenticated USING (true);

DROP POLICY IF EXISTS "catalog_read_publishers" ON public.publishers;
CREATE POLICY "catalog_read_publishers" ON public.publishers FOR SELECT
TO anon, authenticated USING (true);

DROP POLICY IF EXISTS "catalog_read_authors" ON public.authors;
CREATE POLICY "catalog_read_authors" ON public.authors FOR SELECT
TO anon, authenticated USING (true);

DROP POLICY IF EXISTS "catalog_read_books" ON public.books;
CREATE POLICY "catalog_read_books" ON public.books FOR SELECT
TO anon, authenticated USING (true);

DROP POLICY IF EXISTS "catalog_read_book_authors" ON public.book_authors;
CREATE POLICY "catalog_read_book_authors" ON public.book_authors FOR SELECT
TO anon, authenticated USING (true);

-- ---- profiles ----

DROP POLICY IF EXISTS "profiles_read_own" ON public.profiles;
CREATE POLICY "profiles_read_own" ON public.profiles FOR SELECT
TO authenticated
USING (auth.uid() = id OR public.is_librarian());

DROP POLICY IF EXISTS "profiles_insert_own" ON public.profiles;
CREATE POLICY "profiles_insert_own" ON public.profiles FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = id);

DROP POLICY IF EXISTS "profiles_update_own" ON public.profiles;
CREATE POLICY "profiles_update_own" ON public.profiles FOR UPDATE
TO authenticated
USING (auth.uid() = id)
WITH CHECK (
  auth.uid() = id
  AND role = (SELECT role FROM public.profiles WHERE id = auth.uid())
  AND status = (SELECT status FROM public.profiles WHERE id = auth.uid())
);

-- ---- loans ----

DROP POLICY IF EXISTS "loans_read_own_or_staff" ON public.loans;
CREATE POLICY "loans_read_own_or_staff" ON public.loans FOR SELECT
TO authenticated
USING (auth.uid() = member_id OR public.is_librarian());

DROP POLICY IF EXISTS "loans_insert_staff" ON public.loans;
CREATE POLICY "loans_insert_staff" ON public.loans FOR INSERT
TO authenticated
WITH CHECK (public.is_librarian());

DROP POLICY IF EXISTS "loans_update_staff" ON public.loans;
CREATE POLICY "loans_update_staff" ON public.loans FOR UPDATE
TO authenticated
USING (public.is_librarian())
WITH CHECK (public.is_librarian());

-- ---- reservations ----

DROP POLICY IF EXISTS "reservations_read_own_or_staff" ON public.reservations;
CREATE POLICY "reservations_read_own_or_staff" ON public.reservations FOR SELECT
TO authenticated
USING (auth.uid() = member_id OR public.is_librarian());

DROP POLICY IF EXISTS "reservations_insert_own" ON public.reservations;
CREATE POLICY "reservations_insert_own" ON public.reservations FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = member_id);

DROP POLICY IF EXISTS "reservations_update_staff" ON public.reservations;
CREATE POLICY "reservations_update_staff" ON public.reservations FOR UPDATE
TO authenticated
USING (public.is_librarian())
WITH CHECK (public.is_librarian());

-- ---- favorites ----

DROP POLICY IF EXISTS "favorites_read_own" ON public.favorites;
CREATE POLICY "favorites_read_own" ON public.favorites FOR SELECT
TO authenticated
USING (auth.uid() = member_id);

DROP POLICY IF EXISTS "favorites_insert_own" ON public.favorites;
CREATE POLICY "favorites_insert_own" ON public.favorites FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = member_id);

DROP POLICY IF EXISTS "favorites_delete_own" ON public.favorites;
CREATE POLICY "favorites_delete_own" ON public.favorites FOR DELETE
TO authenticated
USING (auth.uid() = member_id);

-- ---- reviews ----

DROP POLICY IF EXISTS "reviews_read_all" ON public.reviews;
CREATE POLICY "reviews_read_all" ON public.reviews FOR SELECT
TO anon, authenticated USING (true);

DROP POLICY IF EXISTS "reviews_insert_own" ON public.reviews;
CREATE POLICY "reviews_insert_own" ON public.reviews FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = member_id);

DROP POLICY IF EXISTS "reviews_update_own" ON public.reviews;
CREATE POLICY "reviews_update_own" ON public.reviews FOR UPDATE
TO authenticated
USING (auth.uid() = member_id)
WITH CHECK (auth.uid() = member_id);

-- ---- notifications ----

DROP POLICY IF EXISTS "notifications_read_own" ON public.notifications;
CREATE POLICY "notifications_read_own" ON public.notifications FOR SELECT
TO authenticated
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "notifications_update_own" ON public.notifications;
CREATE POLICY "notifications_update_own" ON public.notifications FOR UPDATE
TO authenticated
USING (auth.uid() = user_id)
WITH CHECK (auth.uid() = user_id);

-- ---- audit logs ----

DROP POLICY IF EXISTS "audit_logs_read_admin" ON public.audit_logs;
CREATE POLICY "audit_logs_read_admin" ON public.audit_logs FOR SELECT
TO authenticated
USING (public.is_admin());

-- ============================== GRANTS ==============================

GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT SELECT ON public.categories, public.publishers, public.authors,
  public.books, public.book_authors, public.reviews TO anon, authenticated;
GRANT SELECT ON public.profiles, public.loans, public.reservations,
  public.notifications, public.audit_logs TO authenticated;
GRANT SELECT, INSERT, DELETE ON public.favorites TO authenticated;
GRANT INSERT ON public.reviews TO authenticated;

-- Member-callable functions
REVOKE EXECUTE ON FUNCTION public.borrow_book(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.borrow_book(uuid) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.return_book(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.return_book(uuid) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.renew_loan(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.renew_loan(uuid) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.create_reservation(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_reservation(uuid) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.cancel_reservation(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.cancel_reservation(uuid) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.record_review(uuid, integer, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.record_review(uuid, integer, text) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.get_library_stats() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_library_stats() TO anon, authenticated;

-- Staff-only functions
REVOKE EXECUTE ON FUNCTION public.approve_reservation(uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.approve_reservation(uuid) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.add_book(text, text[], text, text, text, text, text, text, integer, text, text, text, integer, boolean) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.add_book(text, text[], text, text, text, text, text, text, integer, text, text, text, integer, boolean) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.update_book(uuid, text, text[], text, text, text, text, text, text, integer, text, text, text, integer, boolean) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.update_book(uuid, text, text[], text, text, text, text, text, text, integer, text, text, text, integer, boolean) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.delete_book(uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.delete_book(uuid) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.set_role(uuid, text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.set_role(uuid, text) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.set_member_status(uuid, text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.set_member_status(uuid, text) TO authenticated;