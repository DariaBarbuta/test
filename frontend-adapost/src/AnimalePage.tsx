import { useEffect, useState } from 'react';
import type { Animal } from './types';
import { api } from './api';

export default function AnimalePage() {
  const [animale, setAnimale] = useState<Animal[]>([]);

  useEffect(() => {
    api.get<Animal[]>('/animale')
      .then(response => {
        setAnimale(response.data);
      })
      .catch(error => {
        console.error(error);
      });
  }, []);

  return (
    <div style={{ padding: '20px' }}>
      <h1>Lista Animale</h1>
      <div className="grid">
        {animale.map(animal => (
          <div key={animal.id} className="card">
            <h3>{animal.nume}</h3>
            <p><strong>Specie:</strong> {animal.specie}</p>
            <p><strong>Rasa:</strong> {animal.rasa}</p>
            <p><strong>Data Intrarii:</strong> {animal.data_intrarii}</p>
            <div style={{ marginTop: '10px' }}>
              <span className="badge">Cusca ID: {animal.cusca_id}</span>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}