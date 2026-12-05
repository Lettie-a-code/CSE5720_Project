import { NavLink, Outlet } from 'react-router-dom';

const link = ({ isActive }) =>
  `px-3 py-2 rounded-lg text-sm font-medium transition ${
    isActive ? 'bg-white/10 text-white' : 'text-slate-400 hover:text-white hover:bg-white/5'
  }`;

export default function Layout() {
  return (
    <div className="min-h-screen">
      <header className="border-b border-white/10 bg-slate-950/60 backdrop-blur sticky top-0 z-10">
        <nav className="mx-auto max-w-6xl flex flex-wrap items-center justify-between gap-3 px-4 py-3">
          <span className="font-bold text-lg">
            <span className="bg-gradient-to-r from-indigo-400 to-teal-300 bg-clip-text text-transparent">Campus Reserve</span>
          </span>
          <div className="flex gap-1">
            <NavLink id="nav-search" to="/" end className={link}>Search Reservations</NavLink>
            <NavLink id="nav-create" to="/new" className={link}>New Reservation</NavLink>
          </div>
        </nav>
      </header>
      <main className="mx-auto max-w-6xl px-4 py-8">
        <Outlet />
      </main>
    </div>
  );
}
