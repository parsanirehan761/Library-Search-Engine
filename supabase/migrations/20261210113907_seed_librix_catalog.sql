/*
# Seed LIBRIX catalog data (cast fix for VALUES join)

Same content as before: 8 categories, 10 publishers, 23 authors, 24 books,
24 author links. The join now casts the VALUES columns to uuid explicitly,
which fixes the "operator does not exist: uuid = text" error. Idempotent.
*/

INSERT INTO public.categories (id, name, slug, description) VALUES
  ('11111111-1111-1111-1111-111111111101', 'Fiction', 'fiction', 'Novels and literary fiction'),
  ('11111111-1111-1111-1111-111111111102', 'Science & Technology', 'science-technology', 'Science, engineering and computing'),
  ('11111111-1111-1111-1111-111111111103', 'History', 'history', 'Historical scholarship and narrative'),
  ('11111111-1111-1111-1111-111111111104', 'Business & Economics', 'business-economics', 'Markets, management and finance'),
  ('11111111-1111-1111-1111-111111111105', 'Philosophy', 'philosophy', 'Thought, ethics and ideas'),
  ('11111111-1111-1111-1111-111111111106', 'Psychology', 'psychology', 'Mind and behaviour'),
  ('11111111-1111-1111-1111-111111111107', 'Biography', 'biography', 'Lives and memoirs'),
  ('11111111-1111-1111-1111-111111111108', 'Fantasy & Science Fiction', 'fantasy-science-fiction', 'Speculative worlds')
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.publishers (id, name) VALUES
  ('22222222-2222-2222-2222-222222222201', 'Penguin Random House'),
  ('22222222-2222-2222-2222-222222222202', 'HarperCollins'),
  ('22222222-2222-2222-2222-222222222203', 'MIT Press'),
  ('22222222-2222-2222-2222-222222222204', 'Oxford University Press'),
  ('22222222-2222-2222-2222-222222222205', 'Simon & Schuster'),
  ('22222222-2222-2222-2222-222222222206', 'W. W. Norton'),
  ('22222222-2222-2222-2222-222222222207', 'Farrar, Straus and Giroux'),
  ('22222222-2222-2222-2222-222222222208', 'Tor Books'),
  ('22222222-2222-2222-2222-222222222209', 'Cambridge University Press'),
  ('22222222-2222-2222-2222-222222222210', 'Princeton University Press')
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.authors (id, name) VALUES
  ('33333333-3333-3333-3333-333333333301', 'George Orwell'),
  ('33333333-3333-3333-3333-333333333302', 'Harper Lee'),
  ('33333333-3333-3333-3333-333333333303', 'F. Scott Fitzgerald'),
  ('33333333-3333-3333-3333-333333333304', 'Gabriel García Márquez'),
  ('33333333-3333-3333-3333-333333333305', 'Yuval Noah Harari'),
  ('33333333-3333-3333-3333-333333333306', 'Michelle Obama'),
  ('33333333-3333-3333-3333-333333333307', 'Walter Isaacson'),
  ('33333333-3333-3333-3333-333333333308', 'Daniel Kahneman'),
  ('33333333-3333-3333-3333-333333333310', 'N. K. Jemisin'),
  ('33333333-3333-3333-3333-333333333311', 'Andy Weir'),
  ('33333333-3333-3333-3333-333333333312', 'Toni Morrison'),
  ('33333333-3333-3333-3333-333333333313', 'Kazuo Ishiguro'),
  ('33333333-3333-3333-3333-333333333314', 'Chinua Achebe'),
  ('33333333-3333-3333-3333-333333333315', 'Isabel Wilkerson'),
  ('33333333-3333-3333-3333-333333333316', 'Thomas S. Kuhn'),
  ('33333333-3333-3333-3333-333333333317', 'Donald Knuth'),
  ('33333333-3333-3333-3333-333333333318', 'Douglas Hofstadter'),
  ('33333333-3333-3333-3333-333333333323', 'Adam Smith'),
  ('33333333-3333-3333-3333-333333333324', 'Karl Marx'),
  ('33333333-3333-3333-3333-333333333327', 'Viktor E. Frankl'),
  ('33333333-3333-3333-3333-333333333328', 'Kate L. Turabian'),
  ('33333333-3333-3333-3333-333333333329', 'Robert A. Heinlein')
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.books
  (id, title, subtitle, isbn, description, language, publisher_id, publication_year,
   edition, genre, shelf_location, total_copies, available_copies, featured,
   rating_avg, rating_count, borrow_count, category_id)
VALUES
  ('aaaaaaaa-0000-4000-8000-000000000001', '1984', NULL,
   '9780451524935',
   'A dystopian social science fiction novel and cautionary tale about the dangers of totalitarianism, mass surveillance and repressive regimentation of people and ideas within a totalitarian state.',
   'English', '22222222-2222-2222-2222-222222222201', 1949, 'Signet Classic', 'Dystopian', 'A-01', 5, 5, true, 0, 0, 0,
   '11111111-1111-1111-1111-111111111101'),

  ('aaaaaaaa-0000-4000-8000-000000000002', 'To Kill a Mockingbird', NULL,
   '9780060935467',
   'A timeless story of conscience in the American South, told through the eyes of young Scout Finch as her father defends a Black man wrongly accused of a crime.',
   'English', '22222222-2222-2222-2222-222222222202', 1960, NULL, 'Southern Gothic', 'A-02', 4, 4, true, 0, 0, 0,
   '11111111-1111-1111-1111-111111111101'),

  ('aaaaaaaa-0000-4000-8000-000000000003', 'The Great Gatsby', NULL,
   '9780743273565',
   'Jay Gatsby''s obsessive love for Daisy Buchanan unfolds against the glittering, morally hollow world of Long Island''s elite in the Jazz Age.',
   'English', '22222222-2222-2222-2222-222222222205', 1925, 'Scribner Paperback', 'Literary Fiction', 'A-03', 4, 4, false, 0, 0, 0,
   '11111111-1111-1111-1111-111111111101'),

  ('aaaaaaaa-0000-4000-8000-000000000004', 'One Hundred Years of Solitude', NULL,
   '9780060883287',
   'The multi-generational story of the Buendía family in the mythical town of Macondo, the founding masterpiece of magical realism.',
   'Spanish', '22222222-2222-2222-2222-222222222207', 1967, 'Harper Perennial', 'Magical Realism', 'A-04', 3, 3, true, 0, 0, 0,
   '11111111-1111-1111-1111-111111111101'),

  ('aaaaaaaa-0000-4000-8000-000000000005', 'Sapiens', 'A Brief History of Humankind',
   '9780062316097',
   'A sweeping narrative of how an insignificant ape became the master of the planet, from the Cognitive Revolution to the age of algorithms.',
   'English', '22222222-2222-2222-2222-222222222202', 2011, NULL, 'Popular Science', 'B-01', 6, 6, true, 0, 0, 0,
   '11111111-1111-1111-1111-111111111103'),

  ('aaaaaaaa-0000-4000-8000-000000000006', 'Thinking, Fast and Slow', NULL,
   '9780374533557',
   'Kahneman reveals how two systems of thought — the fast, intuitive and the slow, deliberate — shape our judgments and decisions, and how both can fail us.',
   'English', '22222222-2222-2222-2222-222222222206', 2011, NULL, 'Cognitive Science', 'B-02', 4, 4, true, 0, 0, 0,
   '11111111-1111-1111-1111-111111111106'),

  ('aaaaaaaa-0000-4000-8000-000000000007', 'Becoming', NULL,
   '9781524763138',
   'The deeply personal memoir of the former First Lady of the United States, tracing her journey from the South Side of Chicago to the White House.',
   'English', '22222222-2222-2222-2222-222222222203', 2018, NULL, 'Memoir', 'C-01', 4, 4, false, 0, 0, 0,
   '11111111-1111-1111-1111-111111111107'),

  ('aaaaaaaa-0000-4000-8000-000000000008', 'Steve Jobs', NULL,
   '9781451648539',
   'The exclusive biography of the Apple co-founder, based on more than forty interviews, charting his obsessive perfectionism and transformative vision.',
   'English', '22222222-2222-2222-2222-222222222205', 2011, NULL, 'Business Biography', 'C-02', 3, 3, false, 0, 0, 0,
   '11111111-1111-1111-1111-111111111107'),

  ('aaaaaaaa-0000-4000-8000-000000000009', 'The Structure of Scientific Revolutions', NULL,
   '9780226458113',
   'Kuhn''s landmark account of how scientific fields lurch between periods of normal science and paradigm-shifting revolutions.',
   'English', '22222222-2222-2222-2222-222222222210', 1962, '4th Edition', 'Philosophy of Science', 'D-01', 2, 2, false, 0, 0, 0,
   '11111111-1111-1111-1111-111111111102'),

  ('aaaaaaaa-0000-4000-8000-000000000010', 'The Art of Computer Programming, Volume 1', 'Fundamental Algorithms',
   '9780201896831',
   'The first volume of Knuth''s legendary monograph: mathematical foundations, information structures and the classical algorithms every programmer should know.',
   'English', '22222222-2222-2222-2222-222222222203', 1997, '3rd Edition', 'Computer Science', 'D-02', 2, 2, true, 0, 0, 0,
   '11111111-1111-1111-1111-111111111102'),

  ('aaaaaaaa-0000-4000-8000-000000000011', 'Gödel, Escher, Bach', 'An Eternal Golden Braid',
   '9780465026562',
   'A playful, profound exploration of how consciousness can emerge from formal systems, weaving together mathematics, art and music.',
   'English', '22222222-2222-2222-2222-222222222209', 1979, '20th Anniversary Edition', 'Cognitive Science', 'D-03', 2, 2, false, 0, 0, 0,
   '11111111-1111-1111-1111-111111111105'),

  ('aaaaaaaa-0000-4000-8000-000000000012', 'The Pragmatic Programmer', 'Your Journey to Mastery',
   '9780135957059',
   'The definitive modern edition of the classic guide: pragmatic habits, craftsmanship and career wisdom for working software developers.',
   'English', '22222222-2222-2222-2222-222222222203', 1999, '20th Anniversary Edition', 'Software Engineering', 'D-04', 3, 3, false, 0, 0, 0,
   '11111111-1111-1111-1111-111111111102'),

  ('aaaaaaaa-0000-4000-8000-000000000013', 'Leviathan', NULL,
   '9780140431957',
   'Hobbes argues that only a sovereign power can rescue humanity from the war of all against all — the founding text of modern political philosophy.',
   'English', '22222222-2222-2222-2222-222222222204', 1651, 'Penguin Classics', 'Political Philosophy', 'E-01', 2, 2, false, 0, 0, 0,
   '11111111-1111-1111-1111-111111111105'),

  ('aaaaaaaa-0000-4000-8000-000000000014', 'The Wealth of Nations', NULL,
   '9780553585971',
   'Smith''s complete treatise on the division of labour, markets and the invisible hand — the book that founded modern economics.',
   'English', '22222222-2222-2222-2222-222222222204', 1776, 'Bantam Classics', 'Economics', 'E-02', 3, 3, false, 0, 0, 0,
   '11111111-1111-1111-1111-111111111104'),

  ('aaaaaaaa-0000-4000-8000-000000000015', 'Das Kapital', 'A Critique of Political Economy',
   '9780140445688',
   'Marx''s analysis of capitalism''s inner workings: value, labour, exploitation and the contradictions that drive economic crises.',
   'German', '22222222-2222-2222-2222-222222222204', 1867, 'Penguin Classics', 'Economics', 'E-03', 2, 2, false, 0, 0, 0,
   '11111111-1111-1111-1111-111111111104'),

  ('aaaaaaaa-0000-4000-8000-000000000016', 'The Fifth Season', NULL,
   '9780356508921',
   'A continent of unstable geology, a woman with the power to shatter the world, and the beginning of the Hugo-winning Broken Earth trilogy.',
   'English', '22222222-2222-2222-2222-222222222208', 2015, NULL, 'Science Fantasy', 'F-01', 3, 3, true, 0, 0, 0,
   '11111111-1111-1111-1111-111111111108'),

  ('aaaaaaaa-0000-4000-8000-000000000017', 'The Martian', NULL,
   '9780553418026',
   'Stranded alone on Mars, astronaut Mark Watney must improvise a way to survive with nothing but botany, engineering and gallows humour.',
   'English', '22222222-2222-2222-2222-222222222208', 2011, NULL, 'Hard Science Fiction', 'F-02', 4, 4, false, 0, 0, 0,
   '11111111-1111-1111-1111-111111111108'),

  ('aaaaaaaa-0000-4000-8000-000000000018', 'Dune', NULL,
   '9780441172719',
   'On the desert planet Arrakis, young Paul Atreides is drawn into a war over the most valuable substance in the universe in science fiction''s grandest epic.',
   'English', '22222222-2222-2222-2222-222222222208', 1965, 'Ace Premium', 'Science Fiction', 'F-03', 5, 5, true, 0, 0, 0,
   '11111111-1111-1111-1111-111111111108'),

  ('aaaaaaaa-0000-4000-8000-000000000019', 'Beloved', NULL,
   '9781400033416',
   'Sethe, a former slave, is haunted — literally — by the daughter she lost. Morrison''s Pulitzer-winning masterpiece about memory and freedom.',
   'English', '22222222-2222-2222-2222-222222222205', 1987, NULL, 'Literary Fiction', 'A-05', 3, 3, false, 0, 0, 0,
   '11111111-1111-1111-1111-111111111101'),

  ('aaaaaaaa-0000-4000-8000-000000000020', 'Never Let Me Go', NULL,
   '9781400078776',
   'Kathy, Ruth and Tommy grow up at a mysterious English boarding school — a quiet, devastating story about memory, mortality and what makes us human.',
   'English', '22222222-2222-2222-2222-222222222207', 2005, NULL, 'Literary Fiction', 'A-06', 3, 3, false, 0, 0, 0,
   '11111111-1111-1111-1111-111111111101'),

  ('aaaaaaaa-0000-4000-8000-000000000021', 'Things Fall Apart', NULL,
   '9780141439581',
   'Okonkwo, a proud man of the Igbo village of Umuofia, struggles against the arrival of missionaries and colonial rule in Achebe''s classic.',
   'English', '22222222-2222-2222-2222-222222222204', 1958, 'Penguin Classics', 'Literary Fiction', 'A-07', 4, 4, false, 0, 0, 0,
   '11111111-1111-1111-1111-111111111101'),

  ('aaaaaaaa-0000-4000-8000-000000000022', 'The Warmth of Other Suns', 'The Epic Story of America''s Great Migration',
   '9780679444329',
   'Wilkerson follows three families out of the Jim Crow South, weaving intimate biography into a monumental history of the Great Migration.',
   'English', '22222222-2222-2222-2222-222222222205', 2010, NULL, 'Narrative History', 'B-03', 2, 2, false, 0, 0, 0,
   '11111111-1111-1111-1111-111111111103'),

  ('aaaaaaaa-0000-4000-8000-000000000023', 'Man''s Search for Meaning', NULL,
   '9780807014295',
   'Frankl''s account of surviving the concentration camps and the therapeutic method he built from it: meaning can be found even in suffering.',
   'English', '22222222-2222-2222-2222-222222222205', 1946, NULL, 'Psychology', 'B-04', 4, 4, false, 0, 0, 0,
   '11111111-1111-1111-1111-111111111106'),

  ('aaaaaaaa-0000-4000-8000-000000000024', 'A Manual for Writers of Research Papers', 'Chicago Style for Students and Researchers',
   '9780226430577',
   'The essential guide to research, writing and citation for students and scholars, from dissertations to term papers.',
   'English', '22222222-2222-2222-2222-222222222210', 2018, '9th Edition', 'Academic Writing', 'E-04', 3, 3, false, 0, 0, 0,
   '11111111-1111-1111-1111-111111111102')
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.book_authors (book_id, author_id)
SELECT links.book_id::uuid, links.author_id::uuid FROM (VALUES
  ('aaaaaaaa-0000-4000-8000-000000000001', '33333333-3333-3333-3333-333333333301'),
  ('aaaaaaaa-0000-4000-8000-000000000002', '33333333-3333-3333-3333-333333333302'),
  ('aaaaaaaa-0000-4000-8000-000000000003', '33333333-3333-3333-3333-333333333303'),
  ('aaaaaaaa-0000-4000-8000-000000000004', '33333333-3333-3333-3333-333333333304'),
  ('aaaaaaaa-0000-4000-8000-000000000005', '33333333-3333-3333-3333-333333333305'),
  ('aaaaaaaa-0000-4000-8000-000000000006', '33333333-3333-3333-3333-333333333308'),
  ('aaaaaaaa-0000-4000-8000-000000000007', '33333333-3333-3333-3333-333333333306'),
  ('aaaaaaaa-0000-4000-8000-000000000008', '33333333-3333-3333-3333-333333333307'),
  ('aaaaaaaa-0000-4000-8000-000000000009', '33333333-3333-3333-3333-333333333316'),
  ('aaaaaaaa-0000-4000-8000-000000000010', '33333333-3333-3333-3333-333333333317'),
  ('aaaaaaaa-0000-4000-8000-000000000011', '33333333-3333-3333-3333-333333333318'),
  ('aaaaaaaa-0000-4000-8000-000000000012', '33333333-3333-3333-3333-333333333317'),
  ('aaaaaaaa-0000-4000-8000-000000000013', '33333333-3333-3333-3333-333333333324'),
  ('aaaaaaaa-0000-4000-8000-000000000014', '33333333-3333-3333-3333-333333333323'),
  ('aaaaaaaa-0000-4000-8000-000000000015', '33333333-3333-3333-3333-333333333324'),
  ('aaaaaaaa-0000-4000-8000-000000000016', '33333333-3333-3333-3333-333333333310'),
  ('aaaaaaaa-0000-4000-8000-000000000017', '33333333-3333-3333-3333-333333333311'),
  ('aaaaaaaa-0000-4000-8000-000000000018', '33333333-3333-3333-3333-333333333329'),
  ('aaaaaaaa-0000-4000-8000-000000000019', '33333333-3333-3333-3333-333333333312'),
  ('aaaaaaaa-0000-4000-8000-000000000020', '33333333-3333-3333-3333-333333333313'),
  ('aaaaaaaa-0000-4000-8000-000000000021', '33333333-3333-3333-3333-333333333314'),
  ('aaaaaaaa-0000-4000-8000-000000000022', '33333333-3333-3333-3333-333333333315'),
  ('aaaaaaaa-0000-4000-8000-000000000023', '33333333-3333-3333-3333-333333333327'),
  ('aaaaaaaa-0000-4000-8000-000000000024', '33333333-3333-3333-3333-333333333328')
) AS links(book_id, author_id)
JOIN public.books b ON b.id = links.book_id::uuid
JOIN public.authors a ON a.id = links.author_id::uuid
ON CONFLICT DO NOTHING;