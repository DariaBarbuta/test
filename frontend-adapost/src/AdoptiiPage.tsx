import { useEffect, useState } from 'react';
import type { Adoptie } from './types';
import { api } from './api';

export default function AdoptiiPage() {
  const [adoptii, setAdoptii] = useState<Adoptie[]>([]);

  useEffect(() => {
    api.get<Adoptie[]>('/adoptii')
      .then(response => {
        setAdoptii(response.data);
      })
      .catch(error => {
        console.error(error);
      });
  }, []);

  return (
    <div>
      <h1>Lista Adoptii</h1>
      <ul>
        {adoptii.map(adoptie => (
          <li key={adoptie.id}>
            Adoptator: {adoptie.nume_adoptator} - Animal ID: {adoptie.animal_id} (Data: {adoptie.data_adoptiei})
          </li>
        ))}
      </ul>
    </div>
  );
}