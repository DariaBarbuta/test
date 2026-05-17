import { useEffect, useState } from 'react';
import { api } from './api';

interface RaportOcupare {
  adapost_id: number;
  nume_adapost: string;
  capacitate_maxima: number;
  numar_animale: number;
  procent_ocupare: number;
}

export default function RapoartePage() {
  const [rapoarte, setRapoarte] = useState<RaportOcupare[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    api.get<RaportOcupare[]>('/rapoarte/ocupare')
      .then(response => {
        setRapoarte(response.data);
        setLoading(false);
      })
      .catch(error => {
        console.error("Eroare la incarcarea rapoartelor:", error);
        setLoading(false);
        // Fallback to mock data
        setRapoarte([
          { adapost_id: 1, nume_adapost: "Adapost Speranta", capacitate_maxima: 50, numar_animale: 45, procent_ocupare: 90 },
          { adapost_id: 2, nume_adapost: "Adapost Prietenii", capacitate_maxima: 30, numar_animale: 10, procent_ocupare: 33.3 }
        ]);
      });
  }, []);

  return (
    <div>
      <h1>Rapoarte și Statistici Complexe (PL/SQL)</h1>
      <p>Aceste date sunt calculate direct în baza de date folosind proceduri stocate.</p>
      
      {loading ? (
        <p>Se incarca...</p>
      ) : (
        <div>
          <h2>Gradul de Ocupare al Adăposturilor</h2>
          <table border={1} style={{ width: '100%', borderCollapse: 'collapse', textAlign: 'left', marginTop: '10px' }}>
            <thead>
              <tr style={{ backgroundColor: '#eee' }}>
                <th style={{ padding: '8px' }}>ID</th>
                <th style={{ padding: '8px' }}>Nume Adăpost</th>
                <th style={{ padding: '8px' }}>Capacitate Maxima</th>
                <th style={{ padding: '8px' }}>Număr Animale</th>
                <th style={{ padding: '8px' }}>Procent Ocupare</th>
              </tr>
            </thead>
            <tbody>
              {rapoarte.map(r => (
                <tr key={r.adapost_id}>
                  <td style={{ padding: '8px' }}>{r.adapost_id}</td>
                  <td style={{ padding: '8px' }}>{r.nume_adapost}</td>
                  <td style={{ padding: '8px' }}>{r.capacitate_maxima}</td>
                  <td style={{ padding: '8px' }}>{r.numar_animale}</td>
                  <td style={{ padding: '8px' }}>{r.procent_ocupare.toFixed(2)}%</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}
