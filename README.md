# LIBRIX Library Search Engine

LIBRIX is a responsive library management interface for discovering books,
managing loans, and administering member accounts. It includes student,
librarian, and administrator experiences in a polished React application.

## Features

- Search, filter, sort, and switch between grid and list views
- Student and staff registration flows
- Role-based demo sign-in
- Book reservations and loan returns
- Favorites, member profiles, and loan summaries
- Staff catalog management
- Student account approval and suspension controls
- Supabase SQL migrations for a future or existing server-backed implementation

## Tech stack

- React 18
- TypeScript
- Vite
- React Router
- Tailwind CSS
- Lucide React
- Recharts
- Supabase JavaScript SDK

## Getting started

### Prerequisites

- Node.js 18 or newer
- npm

### Install and run

```bash
npm install
npm run dev
```

Open the local URL printed by Vite, normally `http://localhost:5173`.

### Available commands

```bash
npm run dev       # Start the development server
npm run build     # Create a production build
npm run preview   # Preview the production build
npm run lint      # Run ESLint
npm run typecheck # Run TypeScript without emitting files
```

## Demo accounts

Use the demo buttons on the sign-in screen:

- **Demo admin** — access to the catalog and member administration tools
- **Demo student** — access to discovery, reservations, loans, and profile views

You can also register a student immediately or submit a librarian/admin access
request.

## Data storage

The current frontend stores application data in browser `localStorage` under:

- `librix-session`
- `librix-books`
- `librix-loans`
- `librix-members`
- `librix-favorites`

Clearing site data in the browser resets the prototype to its starter catalog.
The password field is currently a UI-only input: account credentials are not
authenticated or persisted securely.

## Supabase schema

The `supabase/migrations` directory contains SQL migrations for the planned
backend:

- Core tables and relationships
- Row Level Security policies
- Full-text book search
- Circulation and administration functions
- Seed data for categories, publishers, authors, and books

The migrations provide the backend foundation, but the current React interface
does not yet call Supabase and does not require Supabase environment variables.
To deploy these migrations, use Supabase CLI or run the SQL files in a Supabase
project in filename order.

## Project structure

```text
src/
  App.tsx       Application screens and client-side state
  index.css     Global and component styles
  main.tsx      React entry point
supabase/
  migrations/   Database schema and seed migrations
dist/           Existing production build
```
