-- ================================================
-- SCHEMA COMPLET - ADAPOST DE ANIMALE
-- PostgreSQL cu proceduri, functii si triggere
-- ================================================

DROP TABLE IF EXISTS "INTERVENTIE" CASCADE;
DROP TABLE IF EXISTS "FISA_MEDICALA" CASCADE;
DROP TABLE IF EXISTS "TRANSFER" CASCADE;
DROP TABLE IF EXISTS "ADOPTIE" CASCADE;
DROP TABLE IF EXISTS "ANIMAL" CASCADE;
DROP TABLE IF EXISTS "CUSCA" CASCADE;
DROP TABLE IF EXISTS "ANGAJAT" CASCADE;
DROP TABLE IF EXISTS "ADAPOST" CASCADE;

-- ================================================
-- CREARE TABELE
-- ================================================

CREATE TABLE "ADAPOST" (
    id SERIAL PRIMARY KEY,
    nume VARCHAR(100) NOT NULL,
    oras VARCHAR(50) NOT NULL,
    tara VARCHAR(50) NOT NULL,
    capacitate_maxima INT NOT NULL CHECK (capacitate_maxima > 0),
    latitudine DECIMAL(9,6),
    longitudine DECIMAL(9,6)
);

CREATE TABLE "ANGAJAT" (
    id SERIAL PRIMARY KEY,
    nume VARCHAR(50) NOT NULL,
    prenume VARCHAR(50) NOT NULL,
    telefon VARCHAR(15),
    functie VARCHAR(50) NOT NULL,
    salariu NUMERIC(8,2) NOT NULL CHECK (salariu >= 0),
    adapost_id INT REFERENCES "ADAPOST"(id) ON DELETE CASCADE,
    specializare_specie VARCHAR(50)
);

CREATE TABLE "CUSCA" (
    id SERIAL PRIMARY KEY,
    capacitate INT NOT NULL CHECK (capacitate > 0),
    locuri_disponibile INT NOT NULL,
    tip_specie VARCHAR(50) NOT NULL,
    adapost_id INT REFERENCES "ADAPOST"(id) ON DELETE CASCADE,
    CONSTRAINT chk_locuri CHECK (locuri_disponibile >= 0 AND locuri_disponibile <= capacitate)
);

CREATE TABLE "ANIMAL" (
    id SERIAL PRIMARY KEY,
    nume VARCHAR(50) NOT NULL,
    specie VARCHAR(50) NOT NULL,
    rasa VARCHAR(50),
    data_nasterii DATE,
    data_intrarii DATE NOT NULL DEFAULT CURRENT_DATE,
    cusca_id INT REFERENCES "CUSCA"(id) ON DELETE SET NULL,
    adoptat BOOLEAN DEFAULT FALSE
);

CREATE TABLE "FISA_MEDICALA" (
    id SERIAL PRIMARY KEY,
    animal_id INT UNIQUE REFERENCES "ANIMAL"(id) ON DELETE CASCADE,
    data_creare DATE NOT NULL DEFAULT CURRENT_DATE,
    observatii VARCHAR(500)
);

CREATE TABLE "INTERVENTIE" (
    id SERIAL PRIMARY KEY,
    fisa_id INT REFERENCES "FISA_MEDICALA"(id) ON DELETE CASCADE,
    tip VARCHAR(50) NOT NULL,
    descriere VARCHAR(255),
    data_interventie DATE NOT NULL,
    veterinar_id INT REFERENCES "ANGAJAT"(id) ON DELETE SET NULL,
    cost NUMERIC(8,2) DEFAULT 0
);

CREATE TABLE "ADOPTIE" (
    id SERIAL PRIMARY KEY,
    animal_id INT REFERENCES "ANIMAL"(id) ON DELETE CASCADE,
    nume_adoptator VARCHAR(100) NOT NULL,
    telefon_adoptator VARCHAR(15) NOT NULL,
    data_adoptiei DATE NOT NULL,
    data_returnare DATE,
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

-- ================================================
-- TRIGGER 1: Verifica capacitatea custii inainte de inserare animal
-- ================================================

CREATE OR REPLACE FUNCTION fn_verifica_capacitate_cusca()
RETURNS TRIGGER AS $$
DECLARE
    v_capacitate INT;
    v_nr_animale INT;
BEGIN
    SELECT capacitate INTO v_capacitate FROM "CUSCA" WHERE id = NEW.cusca_id;
    SELECT COUNT(*) INTO v_nr_animale FROM "ANIMAL" WHERE cusca_id = NEW.cusca_id;

    IF v_nr_animale >= v_capacitate THEN
        RAISE EXCEPTION 'CUSCA_PLINA: Cusca cu ID % a atins capacitatea maxima de % animale!',
            NEW.cusca_id, v_capacitate;
    END IF;

    UPDATE "CUSCA"
    SET locuri_disponibile = v_capacitate - v_nr_animale - 1
    WHERE id = NEW.cusca_id;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_verifica_capacitate_cusca
BEFORE INSERT ON "ANIMAL"
FOR EACH ROW EXECUTE FUNCTION fn_verifica_capacitate_cusca();

-- ================================================
-- TRIGGER 2: Actualizeaza starea de adoptie a animalului
-- ================================================

CREATE OR REPLACE FUNCTION fn_actualizeaza_stare_adoptie()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE "ANIMAL" SET adoptat = TRUE WHERE id = NEW.animal_id;
    ELSIF TG_OP = 'UPDATE' AND NEW.data_returnare IS NOT NULL AND OLD.data_returnare IS NULL THEN
        UPDATE "ANIMAL" SET adoptat = FALSE WHERE id = NEW.animal_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_actualizeaza_stare_adoptie
AFTER INSERT OR UPDATE ON "ADOPTIE"
FOR EACH ROW EXECUTE FUNCTION fn_actualizeaza_stare_adoptie();

-- ================================================
-- FUNCTIE: Raport grad de ocupare pe adapost
-- ================================================

CREATE OR REPLACE FUNCTION get_grad_ocupare()
RETURNS TABLE(
    adapost_id INT,
    nume_adapost VARCHAR,
    capacitate_maxima INT,
    numar_animale BIGINT,
    procent_ocupare DECIMAL
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        a.id AS adapost_id,
        a.nume AS nume_adapost,
        a.capacitate_maxima,
        COUNT(an.id) AS numar_animale,
        ROUND(COUNT(an.id)::DECIMAL / a.capacitate_maxima * 100, 2) AS procent_ocupare
    FROM "ADAPOST" a
    LEFT JOIN "CUSCA" c ON c.adapost_id = a.id
    LEFT JOIN "ANIMAL" an ON an.cusca_id = c.id
    GROUP BY a.id, a.nume, a.capacitate_maxima
    ORDER BY procent_ocupare DESC;
END;
$$ LANGUAGE plpgsql;

-- ================================================
-- PROCEDURA: Transfer animal intre adaposturi cu validare
-- ================================================

CREATE OR REPLACE PROCEDURE transfer_animal(
    p_animal_id INT,
    p_adapost_dest_id INT,
    p_motiv VARCHAR
) AS $$
DECLARE
    v_cusca_dest_id INT;
    v_specie_animal VARCHAR;
    v_adapost_sursa_id INT;
    v_cusca_sursa_id INT;
BEGIN
    SELECT an.specie, c.adapost_id, an.cusca_id
    INTO v_specie_animal, v_adapost_sursa_id, v_cusca_sursa_id
    FROM "ANIMAL" an
    JOIN "CUSCA" c ON c.id = an.cusca_id
    WHERE an.id = p_animal_id;

    IF v_specie_animal IS NULL THEN
        RAISE EXCEPTION 'ANIMAL_NEGASIT: Animalul cu ID % nu exista!', p_animal_id;
    END IF;

    IF v_adapost_sursa_id = p_adapost_dest_id THEN
        RAISE EXCEPTION 'ADAPOST_IDENTIC: Animalul se afla deja in adapostul %!', p_adapost_dest_id;
    END IF;

    SELECT c.id INTO v_cusca_dest_id
    FROM "CUSCA" c
    WHERE c.adapost_id = p_adapost_dest_id
      AND c.tip_specie = v_specie_animal
      AND c.locuri_disponibile > 0
    LIMIT 1;

    IF v_cusca_dest_id IS NULL THEN
        RAISE EXCEPTION 'CUSCA_INDISPONIBILA: Nu exista cusca disponibila pentru specia % in adapostul %!',
            v_specie_animal, p_adapost_dest_id;
    END IF;

    UPDATE "CUSCA" SET locuri_disponibile = locuri_disponibile + 1 WHERE id = v_cusca_sursa_id;
    UPDATE "ANIMAL" SET cusca_id = v_cusca_dest_id WHERE id = p_animal_id;
    UPDATE "CUSCA" SET locuri_disponibile = locuri_disponibile - 1 WHERE id = v_cusca_dest_id;

    INSERT INTO "TRANSFER" (animal_id, adapost_sursa_id, adapost_destinatie_id, data_transfer, motiv)
    VALUES (p_animal_id, v_adapost_sursa_id, p_adapost_dest_id, CURRENT_DATE, p_motiv);
END;
$$ LANGUAGE plpgsql;

-- ================================================
-- FUNCTIE: Calculeaza sansa de adoptie a unui animal
-- ================================================

CREATE OR REPLACE FUNCTION calculeaza_sansa_adoptie(p_animal_id INT)
RETURNS TABLE(animal_id INT, nume VARCHAR, scor DECIMAL, nivel VARCHAR) AS $$
DECLARE
    v_varsta_ani DECIMAL;
    v_nr_operatii INT;
    v_returnari INT;
    v_scor DECIMAL := 100;
BEGIN
    SELECT EXTRACT(YEAR FROM AGE(CURRENT_DATE, COALESCE(an.data_nasterii, CURRENT_DATE - INTERVAL '2 year')))
    INTO v_varsta_ani
    FROM "ANIMAL" an WHERE an.id = p_animal_id;

    IF v_varsta_ani > 8 THEN v_scor := v_scor - 40;
    ELSIF v_varsta_ani > 5 THEN v_scor := v_scor - 20;
    ELSIF v_varsta_ani > 3 THEN v_scor := v_scor - 10;
    END IF;

    SELECT COUNT(*) INTO v_nr_operatii
    FROM "INTERVENTIE" i
    JOIN "FISA_MEDICALA" fm ON fm.id = i.fisa_id
    WHERE fm.animal_id = p_animal_id AND i.tip = 'Operatie';
    v_scor := v_scor - (v_nr_operatii * 5);

    SELECT COUNT(*) INTO v_returnari
    FROM "ADOPTIE" WHERE animal_id = p_animal_id AND motiv_returnare IS NOT NULL;
    v_scor := v_scor - (v_returnari * 15);

    v_scor := GREATEST(v_scor, 0);

    RETURN QUERY
    SELECT p_animal_id, an.nume, v_scor,
        CASE
            WHEN v_scor >= 80 THEN 'Ridicata'
            WHEN v_scor >= 50 THEN 'Medie'
            ELSE 'Scazuta'
        END AS nivel
    FROM "ANIMAL" an WHERE an.id = p_animal_id;
END;
$$ LANGUAGE plpgsql;

-- ================================================
-- POPULARE DATE
-- ================================================

INSERT INTO "ADAPOST" (nume, oras, tara, capacitate_maxima, latitudine, longitudine) VALUES
('Speranta Iasi',        'Iasi',        'Romania', 100, 47.1585, 27.6014),
('Happy Paws',           'Iasi',        'Romania',  50, 47.1600, 27.5900),
('Bucuresti Rescue',     'Bucuresti',   'Romania', 200, 44.4268, 26.1025),
('Cluj Shelter',         'Cluj-Napoca', 'Romania', 150, 46.7712, 23.6236),
('Timisoara Animals',    'Timisoara',   'Romania', 120, 45.7489, 21.2087),
('Brasov Safe Haven',    'Brasov',      'Romania',  80, 45.6427, 25.5887),
('Constanta Sea Rescue', 'Constanta',   'Romania',  90, 44.1598, 28.6348),
('Craiova Pets',         'Craiova',     'Romania',  60, 44.3302, 23.7949),
('Galati Shelter',       'Galati',      'Romania',  70, 45.4353, 28.0080),
('Oradea Hope',          'Oradea',      'Romania', 110, 47.0722, 21.9218),
('Sibiu Paws',           'Sibiu',       'Romania',  85, 45.7983, 24.1256),
('Arad Rescue',          'Arad',        'Romania',  65, 46.1865, 21.3123),
('Pitesti Safe Pets',    'Pitesti',     'Romania',  55, 44.8601, 24.8679),
('Bacau Shelter',        'Bacau',       'Romania',  75, 46.5671, 26.9138),
('Suceava Animals',      'Suceava',     'Romania',  95, 47.6349, 26.2574);

INSERT INTO "ANGAJAT" (nume, prenume, telefon, functie, salariu, adapost_id, specializare_specie) VALUES
('Popescu',  'Ion',      '0711111111', 'Ingrijitor',       3500.00,  1, 'Caine'),
('Ionescu',  'Maria',    '0722222222', 'Medic Veterinar',  6500.00,  1, 'Caine'),
('Radu',     'Andrei',   '0733333333', 'Manager',          8000.00,  1, NULL),
('Dumitru',  'Elena',    '0744444444', 'Ingrijitor',       3500.00,  2, 'Pisica'),
('Stan',     'Florin',   '0755555555', 'Medic Veterinar',  6500.00,  2, 'Pisica'),
('Matei',    'Cristina', '0766666666', 'Ingrijitor',       3600.00,  3, 'Caine'),
('Gheorghe', 'Vasile',   '0777777777', 'Medic Veterinar',  6700.00,  3, 'Caine'),
('Marin',    'Ana',      '0788888888', 'Ingrijitor',       3400.00,  4, 'Iepure'),
('Toma',     'George',   '0799999999', 'Manager',          7500.00,  4, NULL),
('Serban',   'Roxana',   '0712121212', 'Medic Veterinar',  6600.00,  5, 'Reptila'),
('Ilie',     'Mihai',    '0723232323', 'Ingrijitor',       3500.00,  6, 'Caine'),
('Dragomir', 'Diana',    '0734343434', 'Ingrijitor',       3550.00,  7, 'Pasare'),
('Olaru',    'Bogdan',   '0745454545', 'Medic Veterinar',  6400.00,  8, 'Rozatoare'),
('Voicu',    'Alina',    '0756565656', 'Ingrijitor',       3450.00,  9, 'Arici'),
('Badea',    'Catalin',  '0767676767', 'Manager',          7800.00, 10, NULL);

INSERT INTO "CUSCA" (capacitate, locuri_disponibile, tip_specie, adapost_id) VALUES
(5, 5, 'Caine',               1),
(3, 3, 'Pisica',              1),
(4, 4, 'Iepure',              1),
(2, 2, 'Furet',               2),
(6, 6, 'Caine',               2),
(5, 5, 'Porcusor de Guineea', 3),
(2, 2, 'Chinchilla',          3),
(5, 5, 'Pisica',              3),
(4, 4, 'Papagal',             4),
(10,10, 'Caine',              4),
(2, 2, 'Iguana',              5),
(4, 4, 'Broasca Testoasa',    6),
(10,10, 'Hamster',            7),
(3, 3, 'Arici',               8),
(2, 2, 'Ponei',               9);

INSERT INTO "ANIMAL" (nume, specie, rasa, data_nasterii, data_intrarii, cusca_id) VALUES
('Max',    'Caine',               'Ciobanesc German',    '2020-05-10', '2023-01-15', 1),
('Bella',  'Pisica',              'Maidaneza',           '2021-08-20', '2023-02-10', 2),
('Oreo',   'Iepure',              'Cap de Leu',          '2023-04-05', '2023-08-05', 3),
('Zorro',  'Furet',               'Angora',              '2022-11-15', '2023-03-22', 4),
('Rocky',  'Caine',               'Maidanez',            '2021-04-12', '2023-04-05', 5),
('Pufi',   'Porcusor de Guineea', 'Peruano',             '2023-01-10', '2023-05-12', 6),
('Cici',   'Chinchilla',          'Standard Gray',       '2022-09-01', '2023-06-18', 7),
('Simba',  'Pisica',              'Maidaneza',           '2022-07-08', '2023-05-15', 8),
('Coco',   'Papagal',             'Macao',               '2015-05-20', '2023-06-01', 9),
('Buddy',  'Caine',               'Bulldog',             '2020-03-14', '2023-06-20', 10),
('Spike',  'Iguana',              'Iguana Verde',        '2018-10-10', '2023-07-05', 11),
('Testi',  'Broasca Testoasa',    'Testoasa de uscat',   '2010-04-22', '2023-07-15', 12),
('Speedy', 'Hamster',             'Sirian',              '2023-08-01', '2023-09-02', 13),
('Sonic',  'Arici',               'Arici African',       '2022-12-05', '2023-09-10', 14),
('Fulger', 'Ponei',               'Shetland',            '2017-03-30', '2023-09-25', 15);

INSERT INTO "FISA_MEDICALA" (animal_id, data_creare, observatii) VALUES
(1,  '2023-01-16', 'Animal sanatos la intrare'),
(2,  '2023-02-11', 'Vaccinuri la zi'),
(3,  '2023-08-06', 'Necesita monitorizare'),
(4,  '2023-03-23', 'Examinat complet'),
(5,  '2023-04-06', 'Rani minore tratate'),
(6,  '2023-05-13', 'Animal tanar, sanatos'),
(7,  '2023-06-19', 'Fara probleme medicale'),
(8,  '2023-05-16', 'Stare buna'),
(9,  '2023-06-02', 'Papagal batran, atentie la dieta'),
(10, '2023-06-21', 'Obezitate usoara'),
(11, '2023-07-06', 'Reptila adaptata la captivitate'),
(12, '2023-07-16', 'Testoasa varstnica, ingrijire speciala'),
(13, '2023-09-03', 'Hamster tanar si vioi'),
(14, '2023-09-11', 'Arici activ noaptea'),
(15, '2023-09-26', 'Ponei sociabil');

INSERT INTO "INTERVENTIE" (fisa_id, tip, descriere, data_interventie, veterinar_id, cost) VALUES
(1,  'Vaccin',   'Antirabic + Polivalent',          '2023-01-17', 2,  150.00),
(1,  'Control',  'Control rutinar 3 luni',           '2023-04-17', 2,   80.00),
(2,  'Vaccin',   'Leucemie felina',                  '2023-02-12', 5,  120.00),
(3,  'Control',  'Verificare dinti',                 '2023-08-10', 2,   60.00),
(4,  'Vaccin',   'Antirabic',                        '2023-03-25', 5,  100.00),
(5,  'Operatie', 'Curatare rani si tratament local', '2023-04-08', 7,  350.00),
(6,  'Vaccin',   'Vaccin rozatoare',                 '2023-05-15', 13,  80.00),
(7,  'Control',  'Examinare generala',               '2023-06-20', 13,  70.00),
(8,  'Vaccin',   'Trivalent feline',                 '2023-05-18', 5,  130.00),
(9,  'Control',  'Verificare pene si cioc',          '2023-06-05', 12, 100.00),
(10, 'Control',  'Dieta si monitorizare greutate',   '2023-06-23', 7,   90.00),
(11, 'Control',  'Examinare piele si solzi',         '2023-07-08', 10, 110.00),
(12, 'Control',  'Evaluare mobilitate',              '2023-07-18', 10, 120.00),
(13, 'Vaccin',   'Preventiv rozatoare',              '2023-09-05', 13,  50.00),
(14, 'Control',  'Verificare tepi si stare generala','2023-09-13', 14,  60.00);

INSERT INTO "ADOPTIE" (animal_id, nume_adoptator, telefon_adoptator, data_adoptiei, motiv_returnare) VALUES
(1,  'Popa Laurentiu',   '0710000001', '2023-10-01', NULL),
(2,  'Iancu Sorin',      '0710000002', '2023-10-05', NULL),
(3,  'Dinu Mihaela',     '0710000003', '2023-10-10', 'Alergie in familie'),
(4,  'Stoica Razvan',    '0710000004', '2023-10-15', NULL),
(5,  'Munteanu Carmen',  '0710000005', '2023-10-20', NULL),
(6,  'Balan Gabriel',    '0710000006', '2023-10-25', NULL),
(7,  'Costea Andreea',   '0710000007', '2023-11-01', 'Lipsa spatiu'),
(8,  'Rusu Stefan',      '0710000008', '2023-11-05', NULL),
(9,  'Ivan Daniela',     '0710000009', '2023-11-10', NULL),
(10, 'Mihai Valentin',   '0710000010', '2023-11-15', NULL),
(11, 'Gavrila Roxana',   '0710000011', '2023-11-20', NULL),
(12, 'Lazar Alexandru',  '0710000012', '2023-11-25', NULL),
(13, 'Cristea Elena',    '0710000013', '2023-12-01', NULL),
(14, 'Nistor Bogdan',    '0710000014', '2023-12-05', NULL),
(15, 'Tudor Ana',        '0710000015', '2023-12-10', NULL);

INSERT INTO "TRANSFER" (animal_id, adapost_sursa_id, adapost_destinatie_id, data_transfer, motiv) VALUES
(3,  1, 2, '2023-10-12', 'Capacitate depasita dupa returnare'),
(7,  3, 4, '2023-11-03', 'Capacitate depasita'),
(1,  1, 3, '2023-01-20', 'Tratament medical specializat'),
(2,  1, 2, '2023-02-15', 'Eliberare locuri pisici'),
(4,  2, 1, '2023-03-25', 'Cerere adoptie Iasi'),
(5,  2, 3, '2023-04-10', 'Echilibrare capacitate'),
(6,  3, 1, '2023-04-15', 'Schimb specie'),
(8,  3, 5, '2023-05-20', 'Spatiu insuficient'),
(9,  4, 6, '2023-06-05', 'Cerere pasari Brasov'),
(10, 4, 7, '2023-06-25', 'Mutare voluntara'),
(11, 5, 8, '2023-07-15', 'Capacitate maxima atinsa'),
(12, 6, 9, '2023-07-30', 'Reorganizare adapost'),
(13, 7, 10,'2023-08-10', 'Lipsa custi rozatoare'),
(14, 8, 11,'2023-08-25', 'Cerere caini nordici'),
(15, 9, 12,'2023-09-15', 'Comasare adaposturi');
