import { useEffect, useState } from 'react';
import type { Transfer } from './types';
import { api } from './api';

export default function TransferuriPage() {
    const [transferuri, setTransferuri] = useState<Transfer[]>([]);

    useEffect(() => {
        api.get<Transfer[]>('/transferuri')
            .then(response => {
                setTransferuri(response.data);
            })
            .catch(error => {
                console.error(error);
            });
    }, []);

    return (
        <div>
            <h1>Istoric Transferuri</h1>
            <ul>
                {transferuri.map(transfer => (
                    <li key={transfer.id}>
                        Animal ID: {transfer.animal_id} | Sursa: {transfer.adapost_sursa_id} {'->'} Destinatie: {transfer.adapost_destinatie_id}
                        <br />
                        Data: {transfer.data_transfer} | Motiv: {transfer.motiv}
                    </li>
                ))}
            </ul>
        </div>
    );
}