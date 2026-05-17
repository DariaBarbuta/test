CREATE TABLE "ADAPOST" (
    id SERIAL PRIMARY KEY,
    nume VARCHAR(100) NOT NULL,
    oras VARCHAR(50) NOT NULL,
    tara VARCHAR(50) NOT NULL,
    capacitate_maxima INT NOT NULL
);

CREATE TABLE "ANGAJAT" (
    id SERIAL PRIMARY KEY,
    nume VARCHAR(50) NOT NULL,
    prenume VARCHAR(50) NOT NULL,
    telefon VARCHAR(15),
    functie VARCHAR(50) NOT NULL,
    salariu NUMERIC(8,2) NOT NULL,
    adapost_id INT REFERENCES "ADAPOST"(id) ON DELETE CASCADE
);

CREATE TABLE "CUSCA" (
    id SERIAL PRIMARY KEY,
    capacitate INT NOT NULL,
    tip_specie VARCHAR(50) NOT NULL,
    adapost_id INT REFERENCES "ADAPOST"(id) ON DELETE CASCADE
);

CREATE TABLE "ANIMAL" (
    id SERIAL PRIMARY KEY,
    nume VARCHAR(50) NOT NULL,
    specie VARCHAR(50) NOT NULL,
    rasa VARCHAR(50),
    data_nasterii DATE,
    data_intrarii DATE NOT NULL,
    cusca_id INT REFERENCES "CUSCA"(id) ON DELETE SET NULL
);

CREATE TABLE "ADOPTIE" (
    id SERIAL PRIMARY KEY,
    animal_id INT REFERENCES "ANIMAL"(id) ON DELETE CASCADE,
    nume_adoptator VARCHAR(100) NOT NULL,
    telefon_adoptator VARCHAR(15) NOT NULL,
    data_adoptiei DATE NOT NULL,
    motiv_returnare VARCHAR(255)
);

CREATE TABLE "TRANSFER" (
    id SERIAL PRIMARY KEY,
    animal_id INT REFERENCES "ANIMAL"(id) ON DELETE CASCADE,
    adapost_sursa_id INT REFERENCES "ADAPOST"(id),
    adapost_destinatie_id INT REFERENCES "ADAPOST"(id),
    data_transfer DATE NOT NULL,
    motiv VARCHAR(255) NOT NULL
);


INSERT INTO "ADAPOST" (nume, oras, tara, capacitate_maxima) VALUES 
('Speranta Iasi', 'Iasi', 'Romania', 100),
('Happy Paws', 'Iasi', 'Romania', 50),
('Bucuresti Rescue', 'Bucuresti', 'Romania', 200),
('Cluj Shelter', 'Cluj-Napoca', 'Romania', 150),
('Timisoara Animals', 'Timisoara', 'Romania', 120),
('Brasov Safe Haven', 'Brasov', 'Romania', 80),
('Constanta Sea Rescue', 'Constanta', 'Romania', 90),
('Craiova Pets', 'Craiova', 'Romania', 60),
('Galati Shelter', 'Galati', 'Romania', 70),
('Oradea Hope', 'Oradea', 'Romania', 110),
('Sibiu Paws', 'Sibiu', 'Romania', 85),
('Arad Rescue', 'Arad', 'Romania', 65),
('Pitesti Safe Pets', 'Pitesti', 'Romania', 55),
('Bacau Shelter', 'Bacau', 'Romania', 75),
('Suceava Animals', 'Suceava', 'Romania', 95);

INSERT INTO "ANGAJAT" (nume, prenume, telefon, functie, salariu, adapost_id) VALUES
('Popescu', 'Ion', '0711111111', 'Ingrijitor', 3500.00, 1),
('Ionescu', 'Maria', '0722222222', 'Medic Veterinar', 6500.00, 1),
('Radu', 'Andrei', '0733333333', 'Manager', 8000.00, 1),
('Dumitru', 'Elena', '0744444444', 'Ingrijitor', 3500.00, 2),
('Stan', 'Florin', '0755555555', 'Medic Veterinar', 6500.00, 2),
('Matei', 'Cristina', '0766666666', 'Ingrijitor', 3600.00, 3),
('Gheorghe', 'Vasile', '0777777777', 'Medic Veterinar', 6700.00, 3),
('Marin', 'Ana', '0788888888', 'Ingrijitor', 3400.00, 4),
('Toma', 'George', '0799999999', 'Manager', 7500.00, 4),
('Serban', 'Roxana', '0712121212', 'Medic Veterinar', 6600.00, 5),
('Ilie', 'Mihai', '0723232323', 'Ingrijitor', 3500.00, 6),
('Dragomir', 'Diana', '0734343434', 'Ingrijitor', 3550.00, 7),
('Olaru', 'Bogdan', '0745454545', 'Medic Veterinar', 6400.00, 8),
('Voicu', 'Alina', '0756565656', 'Ingrijitor', 3450.00, 9),
('Badea', 'Catalin', '0767676767', 'Manager', 7800.00, 10);

INSERT INTO "CUSCA" (capacitate, tip_specie, adapost_id) VALUES
(5, 'Caine', 1), 
(3, 'Pisica', 1), 
(4, 'Iepure', 1),
(2, 'Furet', 2), 
(6, 'Caine', 2), 
(5, 'Porcusor de Guineea', 3),
(2, 'Chinchilla', 3), 
(5, 'Pisica', 3), 
(4, 'Papagal Ara', 4),
(10, 'Caine', 4), 
(2, 'Iguana', 5), 
(4, 'Broasca Testoasa', 6),
(10, 'Hamster', 7), 
(3, 'Arici', 8), 
(2, 'Ponei', 9);

INSERT INTO "ANIMAL" (nume, specie, rasa, data_nasterii, data_intrarii, cusca_id) VALUES
('Max', 'Caine', 'Ciobanesc German', '2020-05-10', '2023-01-15', 1),
('Bella', 'Pisica', 'Maidaneza', '2021-08-20', '2023-02-10', 2),
('Oreo', 'Iepure', 'Cap de Leu', '2023-04-05', '2023-08-05', 3),
('Zorro', 'Furet', 'Angora', '2022-11-15', '2023-03-22', 4),
('Rocky', 'Caine', 'Maidanez', '2021-04-12', '2023-04-05', 5),
('Pufi', 'Porcusor de Guineea', 'Peruano', '2023-01-10', '2023-05-12', 6),
('Cici', 'Chinchilla', 'Standard Gray', '2022-09-01', '2023-06-18', 7),
('Simba', 'Pisica', 'Maidaneza', '2022-07-08', '2023-05-15', 8),
('Coco', 'Papagal Ara', 'Macao', '2015-05-20', '2023-06-01', 9),
('Buddy', 'Caine', 'Bulldog', '2020-03-14', '2023-06-20', 10),
('Spike', 'Iguana', 'Iguana Verde', '2018-10-10', '2023-07-05', 11),
('Testi', 'Broasca Testoasa', 'Testoasa de uscat', '2010-04-22', '2023-07-15', 12),
('Speedy', 'Hamster', 'Sirian', '2023-08-01', '2023-09-02', 13),
('Sonic', 'Arici', 'Arici African', '2022-12-05', '2023-09-10', 14),
('Fulger', 'Ponei', 'Shetland', '2017-03-30', '2023-09-25', 15);

INSERT INTO "ADOPTIE" (animal_id, nume_adoptator, telefon_adoptator, data_adoptiei, motiv_returnare) VALUES
(1, 'Popa Laurentiu', '0710000001', '2023-10-01', NULL),
(2, 'Iancu Sorin', '0710000002', '2023-10-05', NULL),
(3, 'Dinu Mihaela', '0710000003', '2023-10-10', 'Alergie in familie'),
(4, 'Stoica Razvan', '0710000004', '2023-10-15', NULL),
(5, 'Munteanu Carmen', '0710000005', '2023-10-20', NULL),
(6, 'Balan Gabriel', '0710000006', '2023-10-25', NULL),
(7, 'Costea Andreea', '0710000007', '2023-11-01', 'Lipsa spatiu'),
(8, 'Rusu Stefan', '0710000008', '2023-11-05', NULL),
(9, 'Ivan Daniela', '0710000009', '2023-11-10', NULL),
(10, 'Mihai Valentin', '0710000010', '2023-11-15', NULL),
(11, 'Gavrila Roxana', '0710000011', '2023-11-20', NULL),
(12, 'Lazar Alexandru', '0710000012', '2023-11-25', NULL),
(13, 'Cristea Elena', '0710000013', '2023-12-01', NULL),
(14, 'Nistor Bogdan', '0710000014', '2023-12-05', NULL),
(15, 'Tudor Ana', '0710000015', '2023-12-10', NULL);

INSERT INTO "TRANSFER" (animal_id, adapost_sursa_id, adapost_destinatie_id, data_transfer, motiv) VALUES
(3, 1, 2, '2023-10-12', 'Capacitate depasita dupa returnare'),
(7, 3, 4, '2023-11-03', 'Capacitate depasita'),
(1, 1, 3, '2023-01-20', 'Tratament medical specializat'),
(2, 1, 2, '2023-02-15', 'Eliberare locuri pisici'),
(4, 2, 1, '2023-03-25', 'Cerere adoptie Iasi'),
(5, 2, 3, '2023-04-10', 'Echilibrare capacitate'),
(6, 3, 1, '2023-04-15', 'Schimb specie'),
(8, 3, 5, '2023-05-20', 'Spatiu insuficient'),
(9, 4, 6, '2023-06-05', 'Cerere pasari Brasov'),
(10, 4, 7, '2023-06-25', 'Mutare voluntara'),
(11, 5, 8, '2023-07-15', 'Capacitate maxima atinsa'),
(12, 6, 9, '2023-07-30', 'Reorganizare adapost'),
(13, 7, 10, '2023-08-10', 'Lipsa custi rozatoare'),
(14, 8, 11, '2023-08-25', 'Cerere caini nordici'),
(15, 9, 12, '2023-09-15', 'Comasare adaposturi');
