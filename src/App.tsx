import { FormEvent, ReactNode, useEffect, useMemo, useState } from 'react';
import { ArrowRight, Bookmark, BookOpenCheck, Check, ChevronDown, Clock3, GraduationCap, Grid2X2, Heart, LayoutList, Library, LogOut, MapPin, Menu, Plus, Search, ShieldCheck, Sparkles, UserRound, UserPlus, Users, X } from 'lucide-react';

type Role = 'admin' | 'librarian' | 'student';

type User = {
  name: string;
  email: string;
  role: Role;
  studentId?: string;
  status?: 'Pending' | 'Active' | 'Suspended';
};

type Book = {
  id: string;
  title: string;
  author: string;
  category: string;
  year: number;
  rating: number;
  copies: number;
  shelf: string;
  description: string;
  accent: string;
  featured?: boolean;
};

type Loan = {
  id: string;
  bookId: string;
  title: string;
  memberName: string;
  dueDate: string;
  status: 'Active' | 'Reserved';
};

const starterBooks: Book[] = [
  { id: '1', title: '1984', author: 'George Orwell', category: 'Fiction', year: 1949, rating: 4.8, copies: 5, shelf: 'A-01', description: 'A dystopian cautionary tale about surveillance, thought control and totalitarianism.', accent: '#5c2d3c', featured: true },
  { id: '2', title: 'To Kill a Mockingbird', author: 'Harper Lee', category: 'Fiction', year: 1960, rating: 4.9, copies: 4, shelf: 'A-02', description: 'A timeless story of conscience and justice in the American South.', accent: '#bc6c35', featured: true },
  { id: '3', title: 'The Great Gatsby', author: 'F. Scott Fitzgerald', category: 'Fiction', year: 1925, rating: 4.6, copies: 4, shelf: 'A-03', description: 'A portrait of ambition, wealth and lost love in the Jazz Age.', accent: '#3e6471' },
  { id: '4', title: 'One Hundred Years of Solitude', author: 'Gabriel Garcia Marquez', category: 'Fiction', year: 1967, rating: 4.7, copies: 3, shelf: 'A-04', description: 'The sweeping, magical-realist history of the Buendia family.', accent: '#7a3d24', featured: true },
  { id: '5', title: 'Sapiens', author: 'Yuval Noah Harari', category: 'History', year: 2011, rating: 4.8, copies: 6, shelf: 'B-01', description: 'A brief history of humankind, from foraging bands to algorithms.', accent: '#a56f43', featured: true },
  { id: '6', title: 'Thinking, Fast and Slow', author: 'Daniel Kahneman', category: 'Psychology', year: 2011, rating: 4.7, copies: 4, shelf: 'B-02', description: 'How two systems of thought shape judgment and decision-making.', accent: '#59613d', featured: true },
  { id: '7', title: 'Becoming', author: 'Michelle Obama', category: 'Biography', year: 2018, rating: 4.8, copies: 4, shelf: 'C-01', description: 'An intimate account of the former First Lady’s life and journey.', accent: '#8c4f68' },
  { id: '8', title: 'Steve Jobs', author: 'Walter Isaacson', category: 'Biography', year: 2011, rating: 4.5, copies: 3, shelf: 'C-02', description: 'The definitive biography of Apple’s exacting and visionary founder.', accent: '#42484a' },
  { id: '9', title: 'The Structure of Scientific Revolutions', author: 'Thomas S. Kuhn', category: 'Science', year: 1962, rating: 4.6, copies: 2, shelf: 'D-01', description: 'How science advances through paradigm shifts and revolutions.', accent: '#2f5d62' },
  { id: '10', title: 'The Art of Computer Programming', author: 'Donald Knuth', category: 'Science', year: 1997, rating: 4.9, copies: 2, shelf: 'D-02', description: 'The foundational monograph on algorithms and data structures.', accent: '#555b72', featured: true },
  { id: '11', title: 'Gödel, Escher, Bach', author: 'Douglas Hofstadter', category: 'Philosophy', year: 1979, rating: 4.7, copies: 2, shelf: 'D-03', description: 'A playful exploration of consciousness and formal systems.', accent: '#a06658' },
  { id: '12', title: 'The Pragmatic Programmer', author: 'David Thomas & Andrew Hunt', category: 'Science', year: 1999, rating: 4.8, copies: 3, shelf: 'D-04', description: 'Practical habits and timeless advice for software developers.', accent: '#3e6251' },
  { id: '13', title: 'Leviathan', author: 'Thomas Hobbes', category: 'Philosophy', year: 1651, rating: 4.4, copies: 2, shelf: 'E-01', description: 'The foundational text of modern political philosophy.', accent: '#755d45' },
  { id: '14', title: 'The Wealth of Nations', author: 'Adam Smith', category: 'Business', year: 1776, rating: 4.6, copies: 3, shelf: 'E-02', description: 'The landmark study that founded modern economic thought.', accent: '#496251' },
  { id: '15', title: 'Das Kapital', author: 'Karl Marx', category: 'Business', year: 1867, rating: 4.5, copies: 2, shelf: 'E-03', description: 'A critical analysis of capitalism, value and labour.', accent: '#8b3f39' },
  { id: '16', title: 'The Fifth Season', author: 'N. K. Jemisin', category: 'Fantasy', year: 2015, rating: 4.7, copies: 3, shelf: 'F-01', description: 'A woman discovers her world-changing power in a continent in crisis.', accent: '#5c4f78', featured: true },
  { id: '17', title: 'The Martian', author: 'Andy Weir', category: 'Fantasy', year: 2011, rating: 4.8, copies: 4, shelf: 'F-02', description: 'One astronaut’s improvised fight to survive alone on Mars.', accent: '#9b5b3c' },
  { id: '18', title: 'Dune', author: 'Frank Herbert', category: 'Fantasy', year: 1965, rating: 4.9, copies: 5, shelf: 'F-03', description: 'An epic struggle over the desert planet Arrakis.', accent: '#a45c32', featured: true },
  { id: '19', title: 'Beloved', author: 'Toni Morrison', category: 'Fiction', year: 1987, rating: 4.7, copies: 3, shelf: 'A-05', description: 'A haunting meditation on memory, motherhood and freedom.', accent: '#664650' },
  { id: '20', title: 'Never Let Me Go', author: 'Kazuo Ishiguro', category: 'Fiction', year: 2005, rating: 4.5, copies: 3, shelf: 'A-06', description: 'A quiet, devastating story about memory and mortality.', accent: '#6e7d63' },
  { id: '21', title: 'Things Fall Apart', author: 'Chinua Achebe', category: 'Fiction', year: 1958, rating: 4.6, copies: 4, shelf: 'A-07', description: 'A classic account of a changing Igbo community in colonial Nigeria.', accent: '#7d4d32' },
  { id: '22', title: 'The Warmth of Other Suns', author: 'Isabel Wilkerson', category: 'History', year: 2010, rating: 4.8, copies: 2, shelf: 'B-03', description: 'An epic history of America’s Great Migration.', accent: '#547071' },
  { id: '23', title: "Man's Search for Meaning", author: 'Viktor E. Frankl', category: 'Psychology', year: 1946, rating: 4.8, copies: 4, shelf: 'B-04', description: 'Finding meaning in suffering through memoir and psychology.', accent: '#7d5d4a' },
  { id: '24', title: 'A Manual for Writers', author: 'Kate L. Turabian', category: 'Science', year: 2018, rating: 4.4, copies: 3, shelf: 'E-04', description: 'The essential guide to research, writing and citation.', accent: '#4f6672' },
];

const categories = ['All', 'Fiction', 'Science', 'History', 'Business', 'Philosophy', 'Psychology', 'Biography', 'Fantasy'];

function App() {
  const [session, setSession] = useState<User | null>(() => {
    const saved = localStorage.getItem('librix-session');
    return saved ? JSON.parse(saved) : null;
  });
  const [authMode, setAuthMode] = useState<'login' | 'register'>('login');
  const [page, setPage] = useState<'discover' | 'catalog' | 'loans' | 'members' | 'profile'>('discover');
  const [books, setBooks] = useState<Book[]>(() => {
    const saved = localStorage.getItem('librix-books');
    return saved ? JSON.parse(saved) : starterBooks;
  });
  const [loans, setLoans] = useState<Loan[]>(() => {
    const saved = localStorage.getItem('librix-loans');
    return saved ? JSON.parse(saved) : [];
  });
  const [members, setMembers] = useState<User[]>(() => {
    const saved = localStorage.getItem('librix-members');
    return saved ? JSON.parse(saved) : [];
  });
  const [favorites, setFavorites] = useState<string[]>(() => {
    const saved = localStorage.getItem('librix-favorites');
    return saved ? JSON.parse(saved) : [];
  });
  const [query, setQuery] = useState('');
  const [category, setCategory] = useState('All');
  const [availableOnly, setAvailableOnly] = useState(false);
  const [sort, setSort] = useState('Featured');
  const [view, setView] = useState<'grid' | 'list'>('grid');
  const [selected, setSelected] = useState<Book | null>(null);
  const [showAddBook, setShowAddBook] = useState(false);
  const [showAddMember, setShowAddMember] = useState(false);
  const [memberSearch, setMemberSearch] = useState('');
  const [notice, setNotice] = useState('');

  useEffect(() => { localStorage.setItem('librix-books', JSON.stringify(books)); }, [books]);
  useEffect(() => { localStorage.setItem('librix-loans', JSON.stringify(loans)); }, [loans]);
  useEffect(() => { localStorage.setItem('librix-members', JSON.stringify(members)); }, [members]);
  useEffect(() => { localStorage.setItem('librix-favorites', JSON.stringify(favorites)); }, [favorites]);
  useEffect(() => {
    if (session) localStorage.setItem('librix-session', JSON.stringify(session));
    else localStorage.removeItem('librix-session');
  }, [session]);
  useEffect(() => {
    if (!notice) return;
    const timeout = window.setTimeout(() => setNotice(''), 2600);
    return () => window.clearTimeout(timeout);
  }, [notice]);

  const filtered = useMemo(() => {
    const normalized = query.trim().toLowerCase();
    const result = books.filter((book) =>
      (!normalized || `${book.title} ${book.author} ${book.category}`.toLowerCase().includes(normalized)) &&
      (category === 'All' || book.category === category) &&
      (!availableOnly || book.copies > 0)
    );
    return [...result].sort((a, b) => {
      if (sort === 'Newest') return b.year - a.year;
      if (sort === 'Rating') return b.rating - a.rating;
      if (sort === 'Title') return a.title.localeCompare(b.title);
      return Number(Boolean(b.featured)) - Number(Boolean(a.featured));
    });
  }, [books, query, category, availableOnly, sort]);

  const toggleFavorite = (id: string) => setFavorites((current) => current.includes(id) ? current.filter((item) => item !== id) : [...current, id]);

  const reserveBook = (book: Book) => {
    if (!session) return;
    if (book.copies < 1) {
      setNotice(`You joined the waitlist for ${book.title}`);
      setSelected(null);
      return;
    }
    setBooks((current) => current.map((item) => item.id === book.id ? { ...item, copies: item.copies - 1 } : item));
    const due = new Date();
    due.setDate(due.getDate() + 14);
    setLoans((current) => [...current, { id: crypto.randomUUID(), bookId: book.id, title: book.title, memberName: session.name, dueDate: due.toLocaleDateString(), status: 'Active' }]);
    setNotice(`${book.title} reserved for 14 days`);
    setSelected(null);
  };

  const returnBook = (loanId: string) => {
    const loan = loans.find((item) => item.id === loanId);
    if (loan) setBooks((current) => current.map((book) => book.id === loan.bookId ? { ...book, copies: book.copies + 1 } : book));
    setLoans((current) => current.filter((item) => item.id !== loanId));
    setNotice('Book returned successfully');
  };

  if (!session) {
    return <AuthScreen mode={authMode} setMode={setAuthMode} accounts={members} onLogin={setSession} onRegister={(user) => {
      setMembers((current) => current.some((member) => member.email === user.email) ? current : [...current, user]);
      setSession(user);
    }} onRequest={(user) => {
      if (members.some((member) => member.email.toLowerCase() === user.email.toLowerCase())) return false;
      setMembers((current) => [...current, user]);
      return true;
    }} />;
  }

  const isStaff = session.role === 'admin' || session.role === 'librarian';
  const myLoans = loans.filter((loan) => isStaff || loan.memberName === session.name);

  return (
    <div className="app-shell">
      <header className="topbar">
        <button className="icon-button mobile-menu" aria-label="Open menu"><Menu size={20} /></button>
        <button className="brand" onClick={() => setPage('discover')}><div className="brand-mark"><span>Li</span></div><span>LIBRIX</span></button>
        <nav className="main-nav" aria-label="Main navigation">
          <button className={`nav-item ${page === 'discover' ? 'active' : ''}`} onClick={() => setPage('discover')}>Discover</button>
          <button className={`nav-item ${page === 'catalog' ? 'active' : ''}`} onClick={() => setPage('catalog')}>Catalog</button>
          <button className={`nav-item ${page === 'loans' ? 'active' : ''}`} onClick={() => setPage('loans')}>My loans</button>
          {isStaff && <button className={`nav-item ${page === 'members' ? 'active' : ''}`} onClick={() => setPage('members')}>Members</button>}
        </nav>
        <div className="top-actions">
          <button className="icon-button notification" aria-label="Notifications"><span className="notification-dot" /><Clock3 size={19} /></button>
          <button className="profile-button" onClick={() => setPage('profile')}><span className="avatar">{session.name.split(' ').map((word) => word[0]).join('').slice(0, 2).toUpperCase()}</span><span className="profile-name">{session.name}</span><ChevronDown size={15} /></button>
        </div>
      </header>

      {page === 'profile' ? (
        <main className="dashboard-page"><Profile user={session} favorites={favorites.length} loans={myLoans.length} onLogout={() => setSession(null)} /></main>
      ) : page === 'loans' ? (
        <main className="dashboard-page">
          <div className="page-title-row"><div><span className="section-kicker">Circulation</span><h1>{isStaff ? 'All active loans' : 'My loans & reservations'}</h1></div></div>
          {myLoans.length ? <div className="loan-list">{myLoans.map((loan) => <article className="loan-row" key={loan.id}><div className="loan-icon"><Library size={20} /></div><div><h3>{loan.title}</h3><p>{loan.memberName} · Due {loan.dueDate}</p></div><span className={`status-pill ${loan.status.toLowerCase()}`}>{loan.status}</span>{isStaff ? <button className="small-action" onClick={() => returnBook(loan.id)}>Mark returned</button> : <button className="small-action" onClick={() => returnBook(loan.id)}>Return</button>}</article>)}</div> : <div className="empty-state"><Bookmark size={28} /><h3>No active loans</h3><p>Reserve a book from the catalog to get started.</p><button onClick={() => setPage('catalog')}>Browse catalog</button></div>}
        </main>
      ) : page === 'members' && isStaff ? (
        <main className="dashboard-page">
          <div className="admin-welcome"><div className="admin-welcome-copy"><span className="section-kicker">LIBRIX administration</span><h1>Members & access</h1><p>Manage student accounts and keep your library community moving.</p></div><div className="admin-welcome-art"><div className="admin-orbit" /><ShieldCheck size={44} /></div></div>
          <div className="stats-grid"><Stat label="Member accounts" value={String(members.length)} icon={<Users size={20} />} /><Stat label="Pending approvals" value={String(members.filter((member) => member.status === 'Pending').length)} icon={<ShieldCheck size={20} />} /><Stat label="Active loans" value={String(loans.length)} icon={<Bookmark size={20} />} /></div>
          <div className="members-toolbar"><div><h2>Student accounts</h2><p>Review member details and account access.</p></div><div className="member-actions"><label className="member-search"><Search size={16} /><input value={memberSearch} onChange={(event) => setMemberSearch(event.target.value)} placeholder="Search students" /></label><button className="add-book-button" onClick={() => setShowAddMember(true)}><UserPlus size={16} /> Add student</button></div></div>
          {members.filter((member) => `${member.name} ${member.email} ${member.studentId || ''}`.toLowerCase().includes(memberSearch.trim().toLowerCase())).length ? (
            <div className="members-table"><div className="table-head"><span>Member</span><span>Membership ID</span><span>Account type</span><span>Access</span></div>{members.filter((member) => `${member.name} ${member.email} ${member.studentId || ''}`.toLowerCase().includes(memberSearch.trim().toLowerCase())).map((member) => <div className="table-row" key={member.email}><span><b>{member.name}</b><small>{member.email}</small></span><span>{member.studentId || '—'}</span><span className="member-role">{member.role}</span><span className="member-access-actions">{member.status === 'Pending' ? <><button className="approve-button" onClick={() => setMembers((current) => current.map((item) => item.email === member.email ? { ...item, status: 'Active' } : item))}><Check size={13} /> Approve</button><button className="reject-button" onClick={() => setMembers((current) => current.filter((item) => item.email !== member.email))}>Decline</button></> : <button className={`member-status ${member.status === 'Suspended' ? 'suspended' : ''}`} onClick={() => setMembers((current) => current.map((item) => item.email === member.email ? { ...item, status: item.status === 'Suspended' ? 'Active' : 'Suspended' } : item))}><i />{member.status || 'Active'}</button>}</span></div>)}</div>
          ) : <div className="members-empty"><Users size={24} /><b>{memberSearch ? 'No matching students' : 'No student accounts yet'}</b><span>{memberSearch ? 'Try another name, email or membership ID.' : 'Add a student account or invite them to register.'}</span></div>}
        </main>
      ) : (
        <main>
          {page === 'discover' && <section className="hero"><div className="hero-copy"><div className="eyebrow"><Sparkles size={14} /> Curated for curious minds</div><h1>Find your next<br /><em>great read.</em></h1><p>Explore our collection and discover a story worth staying up for.</p><SearchBox query={query} setQuery={setQuery} /></div><div className="hero-art" aria-hidden="true"><div className="art-orbit orbit-one" /><div className="art-orbit orbit-two" /><div className="book-stack"><div className="cover cover-back"><span>THE<br />WARMTH</span></div><div className="cover cover-mid"><span>DUNE</span></div><div className="cover cover-front"><span>SAPIENS</span><small>A brief history of humankind</small></div></div></div></section>}

          <section className="catalog-section">
            <div className="catalog-heading"><div><span className="section-kicker">{isStaff ? 'Admin catalog' : 'Library collection'}</span><h2>{page === 'discover' ? 'Explore books' : 'Complete catalog'}</h2></div><div className="catalog-controls"><button className={`switch-label ${availableOnly ? 'active' : ''}`} type="button" aria-pressed={availableOnly} onClick={() => setAvailableOnly((current) => !current)}><span className="switch" />Available now</button><label className="sort-control"><span>Sort:</span><select value={sort} onChange={(event) => setSort(event.target.value)}><option>Featured</option><option>Newest</option><option>Rating</option><option>Title</option></select><ChevronDown size={14} /></label><div className="view-toggle"><button className={view === 'grid' ? 'active' : ''} onClick={() => setView('grid')} aria-label="Grid view"><Grid2X2 size={17} /></button><button className={view === 'list' ? 'active' : ''} onClick={() => setView('list')} aria-label="List view"><LayoutList size={18} /></button></div>{isStaff && <button className="add-book-button" onClick={() => setShowAddBook(true)}><Plus size={16} /> Add book</button>}</div></div>
            <div className="category-tabs" role="tablist">{categories.map((item) => <button key={item} role="tab" aria-selected={category === item} className={category === item ? 'active' : ''} onClick={() => setCategory(item)}>{item}</button>)}</div>
            <div className="results-meta"><span>{filtered.length} {filtered.length === 1 ? 'book' : 'books'} found</span></div>
            {filtered.length ? <BookGrid books={filtered} view={view} favorites={favorites} toggleFavorite={toggleFavorite} setSelected={setSelected} /> : <div className="empty-state"><Search size={28} /><h3>No books found</h3><p>Try a different search or category.</p><button onClick={() => { setQuery(''); setCategory('All'); setAvailableOnly(false); }}>Clear filters</button></div>}
          </section>
        </main>
      )}

      {selected && <BookModal book={selected} favorite={favorites.includes(selected.id)} toggleFavorite={() => toggleFavorite(selected.id)} close={() => setSelected(null)} reserve={() => reserveBook(selected)} />}
      {showAddBook && <AddBookModal close={() => setShowAddBook(false)} add={(book) => { setBooks((current) => [book, ...current]); setShowAddBook(false); setNotice('New book added to the catalog'); }} />}
      {showAddMember && <AddMemberModal close={() => setShowAddMember(false)} add={(member) => {
        if (members.some((item) => item.email.toLowerCase() === member.email.toLowerCase())) {
          setNotice('A member with this email already exists');
          return;
        }
        setMembers((current) => [...current, member]);
        setShowAddMember(false);
        setNotice('Student account added');
      }} />}
      {notice && <div className="toast" role="status"><span><Check size={15} /></span>{notice}</div>}
      <footer><span><UserRound size={15} /> {books.length} books · {categories.length - 1} categories</span><span>LIBRIX Library System</span></footer>
    </div>
  );
}

function AuthScreen({ mode, setMode, accounts, onLogin, onRegister, onRequest }: { mode: 'login' | 'register'; setMode: (mode: 'login' | 'register') => void; accounts: User[]; onLogin: (user: User) => void; onRegister: (user: User) => void; onRequest: (user: User) => boolean }) {
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [studentId, setStudentId] = useState('');
  const [role, setRole] = useState<Role>('student');
  const [registerRole, setRegisterRole] = useState<Role>('student');
  const [error, setError] = useState('');
  const [requestSubmitted, setRequestSubmitted] = useState(false);

  const authenticate = (event: FormEvent) => {
    event.preventDefault();
    if (mode === 'register' && (!name.trim() || !email.trim() || !studentId.trim())) {
      setError('Please complete your name, email and student ID.');
      return;
    }
    if (!email.trim() || !password.trim()) {
      setError('Enter your email and password.');
      return;
    }
    if (mode === 'register' && accounts.some((account) => account.email.toLowerCase() === email.trim().toLowerCase())) {
      setError('An account already uses this email address.');
      return;
    }
    if (mode === 'login') {
      const account = accounts.find((item) => item.email.toLowerCase() === email.trim().toLowerCase());
      if (account && account.status === 'Pending') {
        setError('Your staff/admin request is waiting for approval.');
        return;
      }
      if (account && account.status === 'Suspended') {
        setError('This account is suspended. Please contact the library.');
        return;
      }
      if (account && account.role !== role) {
        setError(`This email is registered as ${account.role}. Choose the matching account type.`);
        return;
      }
      if (account) {
        setError('');
        onLogin(account);
        return;
      }
      setError('No account found. Register first or use a demo account.');
      return;
    }
    setError('');
    const user: User = { name: name.trim(), email: email.trim(), role: registerRole, studentId: studentId.trim(), status: registerRole === 'student' ? 'Active' : 'Pending' };
    if (registerRole === 'student') {
      onRegister(user);
      return;
    }
    if (onRequest(user)) setRequestSubmitted(true);
    else setError('An account already uses this email address.');
  };

  if (requestSubmitted) {
    return <div className="auth-shell">
      <section className="auth-brand"><div className="brand"><div className="brand-mark"><span>Li</span></div><span>LIBRIX</span></div><div className="auth-art"><div className="knowledge-grid" /><div className="auth-ring ring-a" /><div className="auth-ring ring-b" /><div className="auth-book"><span>REQUEST RECEIVED</span><b>LIBRIX</b><small>Approval in progress</small></div></div><div className="auth-brand-copy"><span>INSTITUTIONAL KNOWLEDGE HUB</span><p>One card. Thousands of stories.<br />A smarter way to use your library.</p></div></section>
      <section className="auth-panel"><div className="auth-card request-success"><span className="request-success-icon"><Clock3 size={25} /></span><span className="section-kicker">Request submitted</span><h1>{registerRole === 'admin' ? 'Admin access requested' : 'Staff access requested'}</h1><p className="auth-lead">Your request is now pending. A library administrator must approve this account before you can sign in.</p><div className="request-summary"><span>Requested account</span><b>{registerRole === 'admin' ? 'Administrator' : 'Library staff'}</b><small>{email}</small></div><button className="auth-submit" onClick={() => { setRequestSubmitted(false); setMode('login'); }}>Back to sign in<ArrowRight size={17} /></button></div></section>
    </div>;
  }

  const visualRole = mode === 'register' ? registerRole : role;

  return (
    <div className="auth-shell">
      <section className="auth-brand">
        <div className="brand"><div className="brand-mark"><span>Li</span></div><span>LIBRIX</span></div>
        <div className={`auth-art ${visualRole}-art`}>
          <div className="knowledge-grid" />
          <div className="auth-ring ring-a" />
          <div className="auth-ring ring-b" />
          <span className="education-node node-one">A</span>
          <span className="education-node node-two">∑</span>
          <span className="education-node node-three">Aa</span>
          <span className="knowledge-spark spark-one" />
          <span className="knowledge-spark spark-two" />
          <span className="knowledge-spark spark-three" />
          <div className="auth-book"><span>{visualRole === 'admin' ? 'LIBRARY ADMIN' : visualRole === 'librarian' ? 'LIBRARY TEAM' : 'STUDENT ACCESS'}</span><b>LIBRIX</b><small>{visualRole === 'student' ? 'Your next chapter starts here' : 'Knowledge in good hands'}</small></div>
          <div className="book-shadow" />
        </div>
        <div className="auth-brand-copy">
          <span>INSTITUTIONAL KNOWLEDGE HUB</span>
          <p>One card. Thousands of stories.<br />A smarter way to use your library.</p>
        </div>
      </section>
      <section className="auth-panel">
        <div className={`auth-card auth-role-${visualRole}`} key={`${mode}-${visualRole}`}>
          <span className="section-kicker">{mode === 'login' ? 'Your library, your way' : 'Join the Librix community'}</span>
          <h1>{mode === 'login' ? role === 'admin' ? 'Admin sign in' : role === 'librarian' ? 'Staff sign in' : 'Student sign in' : 'Create your account'}</h1>
          <p className="auth-lead">{mode === 'login' ? role === 'admin' ? 'Manage members, catalog and circulation.' : role === 'librarian' ? 'Support readers and manage daily circulation.' : 'Keep your loans, reservations and reading list together.' : 'Choose the account type that best describes you.'}</p>
          <form onSubmit={authenticate}>
            {mode === 'register' && <>
              <label>Full name<input value={name} onChange={(event) => setName(event.target.value)} placeholder="Jamie Student" /></label>
              <label>Student / membership ID<input value={studentId} onChange={(event) => setStudentId(event.target.value)} placeholder="LIB-2026-001" /></label>
              <div className="register-role-block">
                <span className="register-role-label">I’m registering as</span>
                <div className="role-picker registration-roles" aria-label="Choose registration type">
                  <button type="button" className={registerRole === 'student' ? 'selected' : ''} onClick={() => setRegisterRole('student')}><GraduationCap size={17} /><span>Student</span><small>Instant access</small></button>
                  <button type="button" className={registerRole === 'librarian' ? 'selected' : ''} onClick={() => setRegisterRole('librarian')}><BookOpenCheck size={17} /><span>Staff</span><small>Needs approval</small></button>
                  <button type="button" className={registerRole === 'admin' ? 'selected' : ''} onClick={() => setRegisterRole('admin')}><ShieldCheck size={17} /><span>Admin</span><small>Needs approval</small></button>
                </div>
                {registerRole !== 'student' && <p className="approval-note"><ShieldCheck size={14} /> Staff and admin access is reviewed by a library administrator.</p>}
              </div>
            </>}
            {mode === 'login' && <div className="role-picker" aria-label="Choose account type">
              <button type="button" className={role === 'student' ? 'selected' : ''} onClick={() => setRole('student')}><GraduationCap size={17} /><span>Student</span></button>
              <button type="button" className={role === 'admin' ? 'selected' : ''} onClick={() => setRole('admin')}><ShieldCheck size={17} /><span>Admin</span></button>
              <button type="button" className={role === 'librarian' ? 'selected' : ''} onClick={() => setRole('librarian')}><BookOpenCheck size={17} /><span>Staff</span></button>
            </div>}
            <label>Email address<input type="email" value={email} onChange={(event) => setEmail(event.target.value)} placeholder="you@library.edu" /></label>
            <label>Password<input type="password" value={password} onChange={(event) => setPassword(event.target.value)} placeholder="Enter your password" /></label>
            {error && <div className="auth-error">{error}</div>}
            <button className="auth-submit" type="submit">{mode === 'login' ? 'Sign in' : 'Create account'}<ArrowRight size={17} /></button>
          </form>
          <div className="auth-switch">{mode === 'login' ? 'New here?' : 'Already registered?' } <button onClick={() => { setMode(mode === 'login' ? 'register' : 'login'); setError(''); }}>{mode === 'login' ? 'Create an account' : 'Sign in'}</button></div>
          {mode === 'login' && <div className="demo-login"><button onClick={() => onLogin({ name: 'Alex Morgan', email: 'admin@librix.edu', role: 'admin' })}>Demo admin</button><button onClick={() => onLogin({ name: 'Jamie Student', email: 'student@librix.edu', role: 'student', studentId: 'LIB-2026-104' })}>Demo student</button></div>}
        </div>
      </section>
    </div>
  );
}

function SearchBox({ query, setQuery }: { query: string; setQuery: (value: string) => void }) {
  return <div className="search-box"><Search size={20} /><input value={query} onChange={(event) => setQuery(event.target.value)} placeholder="Search by title, author, or topic..." aria-label="Search books" />{query && <button className="clear-search" onClick={() => setQuery('')} aria-label="Clear search"><X size={17} /></button>}</div>;
}

function BookGrid({ books, view, favorites, toggleFavorite, setSelected }: { books: Book[]; view: 'grid' | 'list'; favorites: string[]; toggleFavorite: (id: string) => void; setSelected: (book: Book) => void }) {
  return <div className={`book-grid ${view === 'list' ? 'list-view' : ''}`}>{books.map((book) => <article className="book-card" key={book.id}><button className="cover-button" onClick={() => setSelected(book)}><div className="book-cover" style={{ '--cover': book.accent } as React.CSSProperties}><span className="cover-category">{book.category}</span><div className="cover-title">{book.title}</div><div className="cover-author">{book.author}</div></div></button><button className={`favorite-button ${favorites.includes(book.id) ? 'active' : ''}`} onClick={() => toggleFavorite(book.id)} aria-label="Toggle favorite"><Heart size={17} fill={favorites.includes(book.id) ? 'currentColor' : 'none'} /></button><div className="book-info"><button className="book-title" onClick={() => setSelected(book)}>{book.title}</button><p>{book.author}</p><div className="book-meta"><span className="rating">★ {book.rating}</span><span className={book.copies ? 'availability' : 'availability unavailable'}>{book.copies ? `${book.copies} available` : 'On loan'}</span></div></div></article>)}</div>;
}

function BookModal({ book, favorite, toggleFavorite, close, reserve }: { book: Book; favorite: boolean; toggleFavorite: () => void; close: () => void; reserve: () => void }) {
  return <div className="modal-backdrop" onMouseDown={(event) => { if (event.target === event.currentTarget) close(); }}><section className="book-modal" role="dialog" aria-modal="true"><button className="modal-close" onClick={close} aria-label="Close"><X size={20} /></button><div className="modal-cover" style={{ '--cover': book.accent } as React.CSSProperties}><span className="cover-category">{book.category}</span><div className="cover-title">{book.title}</div><div className="cover-author">{book.author}</div></div><div className="modal-details"><span className="modal-kicker">{book.category} · {book.year}</span><h2>{book.title}</h2><p className="modal-author">by {book.author}</p><div className="modal-rating"><span>★ {book.rating}</span><small>Library rating</small></div><p className="modal-description">{book.description}</p><div className="detail-row"><div><MapPin size={17} /><span><small>Location</small>Shelf {book.shelf}</span></div><div><Bookmark size={17} /><span><small>Availability</small>{book.copies} copies available</span></div></div><div className="modal-actions"><button className="primary-action" onClick={reserve}>{book.copies ? 'Reserve this book' : 'Join waitlist'}<ArrowRight size={17} /></button><button className={`secondary-action ${favorite ? 'active' : ''}`} onClick={toggleFavorite} aria-label="Toggle favorite"><Heart size={18} fill={favorite ? 'currentColor' : 'none'} /></button></div></div></section></div>;
}

function AddBookModal({ close, add }: { close: () => void; add: (book: Book) => void }) {
  const [title, setTitle] = useState('');
  const [author, setAuthor] = useState('');
  const [category, setCategory] = useState('Fiction');
  const [copies, setCopies] = useState(1);
  const [year, setYear] = useState(new Date().getFullYear());
  const submit = (event: FormEvent) => {
    event.preventDefault();
    if (!title.trim() || !author.trim()) return;
    add({ id: crypto.randomUUID(), title: title.trim(), author: author.trim(), category, year, copies, rating: 0, shelf: `N-${String(year).slice(-2)}`, description: 'A new title added to the LIBRIX collection.', accent: '#526d60' });
  };
  return <div className="modal-backdrop" onMouseDown={(event) => { if (event.target === event.currentTarget) close(); }}><form className="add-modal" onSubmit={submit}><button type="button" className="modal-close" onClick={close}><X size={20} /></button><span className="section-kicker">Catalog management</span><h2>Add new book</h2><label>Book title<input required value={title} onChange={(event) => setTitle(event.target.value)} placeholder="e.g. The Midnight Library" /></label><label>Author<input required value={author} onChange={(event) => setAuthor(event.target.value)} placeholder="Author name" /></label><div className="form-row"><label>Category<select value={category} onChange={(event) => setCategory(event.target.value)}>{categories.filter((item) => item !== 'All').map((item) => <option key={item}>{item}</option>)}</select></label><label>Copies<input type="number" min="1" value={copies} onChange={(event) => setCopies(Number(event.target.value))} /></label><label>Year<input type="number" min="1000" max="2100" value={year} onChange={(event) => setYear(Number(event.target.value))} /></label></div><button className="auth-submit" type="submit"><Plus size={17} /> Add to catalog</button></form></div>;
}

function AddMemberModal({ close, add }: { close: () => void; add: (member: User) => void }) {
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [studentId, setStudentId] = useState('');

  const submit = (event: FormEvent) => {
    event.preventDefault();
    if (!name.trim() || !email.trim() || !studentId.trim()) return;
    add({ name: name.trim(), email: email.trim(), studentId: studentId.trim(), role: 'student', status: 'Active' });
  };

  return <div className="modal-backdrop" onMouseDown={(event) => { if (event.target === event.currentTarget) close(); }}>
    <form className="add-modal member-modal" onSubmit={submit}>
      <button type="button" className="modal-close" onClick={close} aria-label="Close"><X size={20} /></button>
      <span className="section-kicker">Member administration</span>
      <h2>Add student account</h2>
      <p className="modal-description">Create a library member profile with the student’s basic details.</p>
      <label>Full name<input required value={name} onChange={(event) => setName(event.target.value)} placeholder="Student name" /></label>
      <label>Email address<input required type="email" value={email} onChange={(event) => setEmail(event.target.value)} placeholder="student@school.edu" /></label>
      <label>Student / membership ID<input required value={studentId} onChange={(event) => setStudentId(event.target.value)} placeholder="LIB-2026-001" /></label>
      <button className="auth-submit" type="submit"><UserPlus size={17} /> Add student</button>
    </form>
  </div>;
}

function Profile({ user, favorites, loans, onLogout }: { user: User; favorites: number; loans: number; onLogout: () => void }) {
  return <div className="profile-page"><div className="profile-card"><span className="large-avatar">{user.name.split(' ').map((word) => word[0]).join('').slice(0, 2)}</span><h1>{user.name}</h1><p>{user.email}</p><span className="status-pill active">{user.role}</span><div className="profile-stats"><div><b>{loans}</b><span>Active loans</span></div><div><b>{favorites}</b><span>Favorites</span></div></div><button className="logout-button" onClick={onLogout}><LogOut size={16} /> Sign out</button></div></div>;
}

function Stat({ label, value, icon }: { label: string; value: string; icon: ReactNode }) {
  return <div className="stat-card"><div>{icon}</div><span>{label}</span><b>{value}</b></div>;
}

export default App;
