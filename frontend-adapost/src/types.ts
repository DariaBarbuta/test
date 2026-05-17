export interface Adapost {
  id: number;
  nume: string;
  oras: string;
  tara: string;
  capacitate_maxima: number;
}

export interface Animal {
  id: number;
  nume: string;
  specie: string;
  rasa: string;
  data_nasterii: string;
  data_intrarii: string;
  cusca_id: number;
}

export interface Adoptie {
  id: number;
  animal_id: number;
  nume_adoptator: string;
  telefon_adoptator: string;
  data_adoptiei: string;
  motiv_returnare: string | null;
}

export interface Angajat {
  id: number;
  nume: string;
  prenume: string;
  telefon: string;
  functie: string;
  salariu: number;
  adapost_id: number;
}

export interface Transfer {
  id: number;
  animal_id: number;
  adapost_sursa_id: number;
  adapost_destinatie_id: number;
  data_transfer: string;
  motiv: string;
}