import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { api } from './api';

export default function AdaugaAnimalPage() {
  const [nume, setNume] = useState('');
  const [specie, setSpecie] = useState('');
  const [rasa, setRasa] = useState('');
  const [dataNasterii, setDataNasterii] = useState('');
  const [dataIntrarii, setDataIntrarii] = useState('');
  const [cuscaId, setCuscaId] = useState('');
  const navigate = useNavigate();

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const animalNou = {
      nume,
      specie,
      rasa,
      data_nasterii: dataNasterii,
      data_intrarii: dataIntrarii,
      cusca_id: Number(cuscaId)
    };

    api.post('/animale', animalNou)
      .then(() => {
        navigate('/animale');
      })
      .catch(error => {
        console.error(error);
      });
  };

  return (
    <div>
      <h1>Adauga Animal Nou</h1>
      <form onSubmit={handleSubmit} style={{ display: 'flex', flexDirection: 'column', gap: '10px', width: '300px' }}>
        <input type="text" placeholder="Nume" value={nume} onChange={e => setNume(e.target.value)} required />
        <input type="text" placeholder="Specie" value={specie} onChange={e => setSpecie(e.target.value)} required />
        <input type="text" placeholder="Rasa" value={rasa} onChange={e => setRasa(e.target.value)} required />
        <input type="date" placeholder="Data Nasterii" value={dataNasterii} onChange={e => setDataNasterii(e.target.value)} required />
        <input type="date" placeholder="Data Intrarii" value={dataIntrarii} onChange={e => setDataIntrarii(e.target.value)} required />
        <input type="number" placeholder="ID Cusca" value={cuscaId} onChange={e => setCuscaId(e.target.value)} required />
        <button type="submit">Salveaza</button>
      </form>
    </div>
  );
}