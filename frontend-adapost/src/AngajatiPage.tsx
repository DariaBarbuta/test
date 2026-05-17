import { useEffect, useState } from 'react';
import type { Angajat } from './types';
import { api } from './api';

export default function AngajatiPage() {
    const [angajati, setAngajati] = useState<Angajat[]>([]);

    useEffect(() => {
        api.get<Angajat[]>('/angajati')
            .then(response => {
                setAngajati(response.data);
            })
            .catch(error => {
                console.error(error);
            });
    }, []);

    return (
        <div>
            <h1>Lista Angajati</h1>
            <ul>
                {angajati.map(angajat => (
                    <li key={angajat.id}>
                        {angajat.nume} {angajat.prenume} - {angajat.functie} (Tel: {angajat.telefon})
                    </li>
                ))}
            </ul>
        </div>
    );
}