import { useEffect, useState } from 'react';
import type { Adapost } from './types';
import { api } from './api';

export default function AdaposturiPage() {
  const [adaposturi, setAdaposturi] = useState<Adapost[]>([]);

  useEffect(() => {
    api.get<Adapost[]>('/adaposturi')
      .then(response => {
        setAdaposturi(response.data);
      })
      .catch(error => {
        console.error(error);
      });
  }, []);

  return (
    <div style={{ padding: '20px' }}>
      <h1>Lista Adăposturi</h1>
      <div className="grid">
        {adaposturi.map(adapost => (
          <div key={adapost.id} className="card">
            <h3>{adapost.nume}</h3>
            <p><strong>Oraș:</strong> {adapost.oras}</p>
            <p><strong>Țară:</strong> {adapost.tara}</p>
            <div style={{ marginTop: '10px' }}>
              <span className="badge">Capacitate: {adapost.capacitate_maxima}</span>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}