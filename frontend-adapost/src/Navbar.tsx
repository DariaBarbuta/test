import { Link } from 'react-router-dom';

export default function Navbar() {
  return (
    <nav style={{ padding: '10px', backgroundColor: '#eee', marginBottom: '20px' }}>
      <Link to="/" style={{ marginRight: '15px' }}>Acasa</Link>
      <Link to="/animale" style={{ marginRight: '15px' }}>Animale</Link>
      <Link to="/adauga-animal" style={{ marginRight: '15px' }}>Adauga Animal</Link>
      <Link to="/adaposturi">Adaposturi</Link>
      <Link to="/adoptii" style={{ marginRight: '15px' }}>Adoptii</Link>
      <Link to="/angajati" style={{ marginRight: '15px' }}>Angajati</Link>
      <Link to="/transferuri" style={{ marginRight: '15px' }}>Transferuri</Link>
      <Link to="/rapoarte" style={{ marginRight: '15px' }}>Rapoarte</Link>
    </nav>
  );
}