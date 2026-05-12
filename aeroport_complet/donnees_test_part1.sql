-- ============================================
-- JEU DE DONNÉES TEST - GESTION AÉROPORT
-- PARTIE 1 : TERMINAUX, COMPAGNIES, PORTES, ZONES, AVIONS
-- Adapté au schéma aeroport_complet.sql
-- Date : 12 mai 2026
-- ============================================

USE aeroport_complet;

-- Désactiver les vérifications temporairement pour l'insertion
SET FOREIGN_KEY_CHECKS = 0;
SET SQL_MODE='NO_AUTO_VALUE_ON_ZERO';

-- ============================================
-- SUPPRESSION DES DONNÉES EXISTANTES
-- ============================================

TRUNCATE TABLE AUTORISATION_ACCES;
TRUNCATE TABLE AFFECTATION_TERMINAL;
TRUNCATE TABLE SERVICE_AU_SOL;
TRUNCATE TABLE RETARD_ANNULATION;
TRUNCATE TABLE COLIS_FRET;
TRUNCATE TABLE BAGAGE;
TRUNCATE TABLE BILLET;
TRUNCATE TABLE RESERVATION;
TRUNCATE TABLE VOL;
TRUNCATE TABLE AVION;
TRUNCATE TABLE ZONE_SECURITE;
TRUNCATE TABLE PORTE_EMBARQUEMENT;
TRUNCATE TABLE DESTINATAIRE;
TRUNCATE TABLE EXPEDITEUR;
TRUNCATE TABLE EMPLOYE;
TRUNCATE TABLE PASSAGER;
TRUNCATE TABLE PERSONNE;
TRUNCATE TABLE COMPAGNIE_AERIENNE;
TRUNCATE TABLE TERMINAL;

-- ============================================
-- 1. TERMINAUX (4 terminaux)
-- Schéma : id_terminal, nom, capacite_max, type_terminal ENUM('international','national','low-cost')
-- ============================================

INSERT INTO TERMINAL (id_terminal, nom, capacite_max, type_terminal) VALUES
(1, 'Terminal 1 - International', 10000, 'international'),
(2, 'Terminal 2 - National', 8000, 'national'),
(3, 'Terminal 3 - Low-Cost', 6000, 'low-cost'),
(4, 'Terminal 4 - Fret', 5000, NULL);  -- Type non couvert par l'ENUM, NULL accepté

-- ============================================
-- 2. COMPAGNIES AÉRIENNES (30 compagnies)
-- Schéma : id_compagnie, nom, code_iata, code_icao, pays_origine, type_compagnie ENUM('traditionnelle','low-cost','cargo'), statut_actif
-- ============================================

INSERT INTO COMPAGNIE_AERIENNE (id_compagnie, nom, code_iata, code_icao, pays_origine, type_compagnie) VALUES
(1, 'Air France', 'AF', 'AFR', 'France', 'traditionnelle'),
(2, 'EasyJet', 'U2', 'EZY', 'Royaume-Uni', 'low-cost'),
(3, 'Lufthansa', 'LH', 'DLH', 'Allemagne', 'traditionnelle'),
(4, 'British Airways', 'BA', 'BAW', 'Royaume-Uni', 'traditionnelle'),
(5, 'Ryanair', 'FR', 'RYR', 'Irlande', 'low-cost'),
(6, 'KLM', 'KL', 'KLM', 'Pays-Bas', 'traditionnelle'),
(7, 'Iberia', 'IB', 'IBE', 'Espagne', 'traditionnelle'),
(8, 'Swiss', 'LX', 'SWR', 'Suisse', 'traditionnelle'),
(9, 'Alitalia', 'AZ', 'AZA', 'Italie', 'traditionnelle'),
(10, 'TAP Portugal', 'TP', 'TAP', 'Portugal', 'traditionnelle'),
(11, 'Vueling', 'VY', 'VLG', 'Espagne', 'low-cost'),
(12, 'Transavia', 'TO', 'TRA', 'France', 'low-cost'),
(13, 'Brussels Airlines', 'SN', 'BEL', 'Belgique', 'traditionnelle'),
(14, 'Austrian Airlines', 'OS', 'AUA', 'Autriche', 'traditionnelle'),
(15, 'SAS', 'SK', 'SAS', 'Suède', 'traditionnelle'),
(16, 'Finnair', 'AY', 'FIN', 'Finlande', 'traditionnelle'),
(17, 'Aer Lingus', 'EI', 'EIN', 'Irlande', 'traditionnelle'),
(18, 'Norwegian', 'DY', 'NAX', 'Norvège', 'low-cost'),
(19, 'Wizz Air', 'W6', 'WZZ', 'Hongrie', 'low-cost'),
(20, 'Emirates', 'EK', 'UAE', 'Émirats Arabes Unis', 'traditionnelle'),
(21, 'Qatar Airways', 'QR', 'QTR', 'Qatar', 'traditionnelle'),
(22, 'Turkish Airlines', 'TK', 'THY', 'Turquie', 'traditionnelle'),
(23, 'Air Canada', 'AC', 'ACA', 'Canada', 'traditionnelle'),
(24, 'United Airlines', 'UA', 'UAL', 'États-Unis', 'traditionnelle'),
(25, 'Delta Airlines', 'DL', 'DAL', 'États-Unis', 'traditionnelle'),
(26, 'American Airlines', 'AA', 'AAL', 'États-Unis', 'traditionnelle'),
(27, 'DHL Aviation', 'D0', 'DHX', 'États-Unis', 'cargo'),
(28, 'FedEx Express', 'FX', 'FDX', 'États-Unis', 'cargo'),
(29, 'UPS Airlines', '5X', 'UPS', 'États-Unis', 'cargo'),
(30, 'Cargolux', 'CV', 'CLX', 'Luxembourg', 'cargo');

-- ============================================
-- 3. PORTES D'EMBARQUEMENT (100 portes)
-- Schéma : numero_porte UNIQUE, type_porte ENUM('contact','remote','cargo'), statut, id_terminal
-- ============================================

INSERT INTO PORTE_EMBARQUEMENT (numero_porte, type_porte, statut, id_terminal) VALUES
-- Terminal 1 - International (Portes A01-A35) - majoritairement 'contact'
('A01', 'contact', 'disponible', 1),
('A02', 'contact', 'disponible', 1),
('A03', 'contact', 'disponible', 1),
('A04', 'contact', 'occupée', 1),
('A05', 'contact', 'disponible', 1),
('A06', 'contact', 'disponible', 1),
('A07', 'contact', 'occupée', 1),
('A08', 'contact', 'disponible', 1),
('A09', 'contact', 'disponible', 1),
('A10', 'contact', 'disponible', 1),
('A11', 'contact', 'maintenance', 1),
('A12', 'contact', 'disponible', 1),
('A13', 'contact', 'disponible', 1),
('A14', 'contact', 'occupée', 1),
('A15', 'contact', 'disponible', 1),
('A16', 'contact', 'disponible', 1),
('A17', 'contact', 'disponible', 1),
('A18', 'contact', 'disponible', 1),
('A19', 'contact', 'disponible', 1),
('A20', 'contact', 'occupée', 1),
('A21', 'remote', 'disponible', 1),
('A22', 'remote', 'disponible', 1),
('A23', 'remote', 'disponible', 1),
('A24', 'remote', 'disponible', 1),
('A25', 'remote', 'disponible', 1),
('A26', 'remote', 'disponible', 1),
('A27', 'remote', 'disponible', 1),
('A28', 'remote', 'disponible', 1),
('A29', 'remote', 'disponible', 1),
('A30', 'remote', 'disponible', 1),
('A31', 'remote', 'disponible', 1),
('A32', 'remote', 'disponible', 1),
('A33', 'remote', 'disponible', 1),
('A34', 'remote', 'disponible', 1),
('A35', 'remote', 'disponible', 1),

-- Terminal 2 - National (Portes B01-B30)
('B01', 'contact', 'disponible', 2),
('B02', 'contact', 'occupée', 2),
('B03', 'contact', 'disponible', 2),
('B04', 'contact', 'disponible', 2),
('B05', 'contact', 'disponible', 2),
('B06', 'contact', 'occupée', 2),
('B07', 'contact', 'disponible', 2),
('B08', 'contact', 'disponible', 2),
('B09', 'contact', 'disponible', 2),
('B10', 'contact', 'disponible', 2),
('B11', 'contact', 'disponible', 2),
('B12', 'contact', 'disponible', 2),
('B13', 'contact', 'disponible', 2),
('B14', 'contact', 'occupée', 2),
('B15', 'contact', 'disponible', 2),
('B16', 'remote', 'disponible', 2),
('B17', 'remote', 'disponible', 2),
('B18', 'remote', 'disponible', 2),
('B19', 'remote', 'disponible', 2),
('B20', 'remote', 'disponible', 2),
('B21', 'remote', 'disponible', 2),
('B22', 'remote', 'disponible', 2),
('B23', 'remote', 'disponible', 2),
('B24', 'remote', 'disponible', 2),
('B25', 'remote', 'disponible', 2),
('B26', 'remote', 'disponible', 2),
('B27', 'remote', 'disponible', 2),
('B28', 'remote', 'disponible', 2),
('B29', 'remote', 'disponible', 2),
('B30', 'remote', 'disponible', 2),

-- Terminal 3 - Low-Cost (Portes C01-C25) - majoritairement 'remote'
('C01', 'remote', 'disponible', 3),
('C02', 'remote', 'occupée', 3),
('C03', 'remote', 'disponible', 3),
('C04', 'remote', 'disponible', 3),
('C05', 'remote', 'occupée', 3),
('C06', 'remote', 'disponible', 3),
('C07', 'remote', 'disponible', 3),
('C08', 'remote', 'disponible', 3),
('C09', 'remote', 'disponible', 3),
('C10', 'remote', 'occupée', 3),
('C11', 'remote', 'disponible', 3),
('C12', 'remote', 'disponible', 3),
('C13', 'remote', 'disponible', 3),
('C14', 'remote', 'disponible', 3),
('C15', 'remote', 'disponible', 3),
('C16', 'remote', 'disponible', 3),
('C17', 'remote', 'disponible', 3),
('C18', 'remote', 'disponible', 3),
('C19', 'remote', 'disponible', 3),
('C20', 'remote', 'disponible', 3),
('C21', 'remote', 'disponible', 3),
('C22', 'remote', 'disponible', 3),
('C23', 'remote', 'disponible', 3),
('C24', 'remote', 'disponible', 3),
('C25', 'remote', 'disponible', 3),

-- Terminal 4 - Fret (Zones F01-F10) - type 'cargo'
('F01', 'cargo', 'disponible', 4),
('F02', 'cargo', 'occupée', 4),
('F03', 'cargo', 'disponible', 4),
('F04', 'cargo', 'disponible', 4),
('F05', 'cargo', 'occupée', 4),
('F06', 'cargo', 'disponible', 4),
('F07', 'cargo', 'disponible', 4),
('F08', 'cargo', 'disponible', 4),
('F09', 'cargo', 'disponible', 4),
('F10', 'cargo', 'disponible', 4);

-- ============================================
-- 4. ZONES DE SÉCURITÉ (40 zones)
-- Schéma : nom_zone, niveau_securite TINYINT (1-5), type_zone ENUM('publique','embarquement','piste','fret'), description, id_terminal
-- NB : 'maintenance' n'est PAS dans l'ENUM → remappé en 'embarquement' (sécurisé) ou 'piste' selon contexte
-- ============================================

INSERT INTO ZONE_SECURITE (nom_zone, niveau_securite, type_zone, description, id_terminal) VALUES
-- Terminal 1
('Zone Publique T1', 1, 'publique', 'Hall d\'arrivée et départs', 1),
('Zone Embarquement T1 - A', 3, 'embarquement', 'Portes A01-A15', 1),
('Zone Embarquement T1 - B', 3, 'embarquement', 'Portes A16-A35', 1),
('Zone VIP T1', 4, 'embarquement', 'Salon VIP Air France', 1),
('Zone Maintenance T1', 5, 'piste', 'Zone technique réservée', 1),
('Zone Douane T1', 4, 'embarquement', 'Contrôle douanier', 1),
('Zone Commerciale T1', 2, 'embarquement', 'Boutiques duty-free', 1),
('Zone Bagages T1', 3, 'embarquement', 'Tri bagages internationaux', 1),
('Zone Piste T1', 5, 'piste', 'Accès pistes 08L/26R', 1),
('Zone Service T1', 4, 'piste', 'Maintenance avions', 1),

-- Terminal 2
('Zone Publique T2', 1, 'publique', 'Hall principal T2', 2),
('Zone Embarquement T2 - A', 3, 'embarquement', 'Portes B01-B15', 2),
('Zone Embarquement T2 - B', 3, 'embarquement', 'Portes B16-B30', 2),
('Zone Salon T2', 3, 'embarquement', 'Salon Air France', 2),
('Zone Maintenance T2', 5, 'piste', 'Ateliers techniques', 2),
('Zone Bagages T2', 3, 'embarquement', 'Tri bagages nationaux', 2),
('Zone Piste T2', 5, 'piste', 'Accès pistes 08R/26L', 2),
('Zone Commerciale T2', 2, 'embarquement', 'Boutiques et restaurants', 2),
('Zone Sécurité T2', 4, 'embarquement', 'Poste de contrôle', 2),
('Zone Service T2', 4, 'piste', 'Services au sol', 2),

-- Terminal 3
('Zone Publique T3', 1, 'publique', 'Hall T3 Low-Cost', 3),
('Zone Embarquement T3', 2, 'embarquement', 'Portes C01-C25', 3),
('Zone Self-Service T3', 2, 'publique', 'Enregistrement automatique', 3),
('Zone Bagages T3', 3, 'embarquement', 'Tri bagages low-cost', 3),
('Zone Piste T3', 5, 'piste', 'Accès pistes 09/27', 3),
('Zone Maintenance T3', 5, 'piste', 'Maintenance légère', 3),
('Zone Commercial T3', 1, 'publique', 'Snack bars', 3),
('Zone Sécurité T3', 3, 'embarquement', 'Contrôle sécurité', 3),
('Zone Parking T3', 2, 'publique', 'Accès parking buses', 3),
('Zone Service T3', 4, 'piste', 'Rampe services', 3),

-- Terminal 4
('Zone Publique T4', 2, 'publique', 'Réception fret', 4),
('Zone Fret Standard T4', 3, 'fret', 'Marchandises générales', 4),
('Zone Fret Sécurisé T4', 5, 'fret', 'Marchandises de valeur', 4),
('Zone Fret Périssable T4', 4, 'fret', 'Chambre froide', 4),
('Zone Fret Dangereux T4', 5, 'fret', 'Produits dangereux', 4),
('Zone Douane T4', 4, 'fret', 'Contrôle douanier fret', 4),
('Zone Piste T4', 5, 'piste', 'Accès pistes cargo', 4),
('Zone Maintenance T4', 5, 'piste', 'Maintenance cargo', 4),
('Zone Stockage T4', 3, 'fret', 'Entrepôt temporaire', 4),
('Zone Service T4', 4, 'piste', 'Chargement déchargement', 4);

-- ============================================
-- 5. AVIONS (120 avions)
-- Schéma : type_avion ENUM('passagers','cargo') -- PAS de 'mixte'
-- ============================================

INSERT INTO AVION (immatriculation, modele, constructeur, annee_fabrication, capacite_passagers, capacite_cargo_kg, type_avion, statut, id_compagnie) VALUES
-- Air France (15 avions)
('F-HPJA', 'A380-800', 'Airbus', 2015, 516, 0, 'passagers', 'en service', 1),
('F-HPJB', 'A380-800', 'Airbus', 2016, 516, 0, 'passagers', 'en service', 1),
('F-GZCA', 'A330-200', 'Airbus', 2012, 224, 0, 'passagers', 'en service', 1),
('F-GZCB', 'A330-200', 'Airbus', 2013, 224, 0, 'passagers', 'en service', 1),
('F-GSQA', 'A320-200', 'Airbus', 2018, 174, 0, 'passagers', 'en service', 1),
('F-GSQB', 'A320-200', 'Airbus', 2019, 174, 0, 'passagers', 'en service', 1),
('F-GSQC', 'A320-200', 'Airbus', 2019, 174, 0, 'passagers', 'en service', 1),
('F-GSQD', 'A320-200', 'Airbus', 2020, 174, 0, 'passagers', 'en service', 1),
('F-GRXA', 'A319-100', 'Airbus', 2017, 140, 0, 'passagers', 'en service', 1),
('F-GRXB', 'A319-100', 'Airbus', 2017, 140, 0, 'passagers', 'en service', 1),
('F-HBNA', 'A350-900', 'Airbus', 2020, 324, 0, 'passagers', 'en service', 1),
('F-HBNB', 'A350-900', 'Airbus', 2021, 324, 0, 'passagers', 'en service', 1),
('F-GZNP', 'A330-200', 'Airbus', 2014, 224, 5000, 'passagers', 'en service', 1),  -- ex-mixte
('F-HTYA', 'Boeing 777-300ER', 'Boeing', 2016, 381, 0, 'passagers', 'en service', 1),
('F-HTYB', 'Boeing 777-300ER', 'Boeing', 2017, 381, 0, 'passagers', 'maintenance', 1),

-- EasyJet (12 avions)
('G-EZBA', 'A320-200', 'Airbus', 2018, 186, 0, 'passagers', 'en service', 2),
('G-EZBB', 'A320-200', 'Airbus', 2018, 186, 0, 'passagers', 'en service', 2),
('G-EZBC', 'A320-200', 'Airbus', 2019, 186, 0, 'passagers', 'en service', 2),
('G-EZBD', 'A320-200', 'Airbus', 2019, 186, 0, 'passagers', 'en service', 2),
('G-EZBE', 'A320-200', 'Airbus', 2020, 186, 0, 'passagers', 'en service', 2),
('G-EZBF', 'A319-100', 'Airbus', 2017, 156, 0, 'passagers', 'en service', 2),
('G-EZBG', 'A319-100', 'Airbus', 2017, 156, 0, 'passagers', 'en service', 2),
('G-EZBH', 'A319-100', 'Airbus', 2018, 156, 0, 'passagers', 'en service', 2),
('G-EZBI', 'A320neo', 'Airbus', 2021, 186, 0, 'passagers', 'en service', 2),
('G-EZBJ', 'A320neo', 'Airbus', 2021, 186, 0, 'passagers', 'en service', 2),
('G-EZBK', 'A320neo', 'Airbus', 2022, 186, 0, 'passagers', 'en service', 2),
('G-EZBL', 'A320neo', 'Airbus', 2022, 186, 0, 'passagers', 'en service', 2),

-- Lufthansa (10 avions)
('D-AIHA', 'A340-600', 'Airbus', 2011, 297, 0, 'passagers', 'en service', 3),
('D-AIHB', 'A340-600', 'Airbus', 2012, 297, 0, 'passagers', 'en service', 3),
('D-AIXA', 'A350-900', 'Airbus', 2020, 293, 0, 'passagers', 'en service', 3),
('D-AIXB', 'A350-900', 'Airbus', 2021, 293, 0, 'passagers', 'en service', 3),
('D-AIXC', 'A350-900', 'Airbus', 2021, 293, 0, 'passagers', 'en service', 3),
('D-AIUA', 'A320-200', 'Airbus', 2018, 180, 0, 'passagers', 'en service', 3),
('D-AIUB', 'A320-200', 'Airbus', 2019, 180, 0, 'passagers', 'en service', 3),
('D-AICA', 'A320neo', 'Airbus', 2022, 180, 0, 'passagers', 'en service', 3),
('D-AICB', 'A320neo', 'Airbus', 2022, 180, 0, 'passagers', 'en service', 3),
('D-ABYA', 'Boeing 747-8', 'Boeing', 2015, 364, 8000, 'passagers', 'en service', 3);  -- ex-mixte


-- Avions générés (83 unités pour compagnies 4-26 régulières/low-cost)
INSERT INTO AVION (immatriculation, modele, constructeur, annee_fabrication, capacite_passagers, capacite_cargo_kg, type_avion, statut, id_compagnie) 
SELECT 
    CONCAT(
        CASE 
            WHEN t.id_comp BETWEEN 4 AND 7 THEN 'G-'
            WHEN t.id_comp BETWEEN 8 AND 10 THEN 'D-'
            WHEN t.id_comp BETWEEN 11 AND 14 THEN 'EC-'
            WHEN t.id_comp BETWEEN 15 AND 17 THEN 'OE-'
            WHEN t.id_comp BETWEEN 18 AND 19 THEN 'SE-'
            WHEN t.id_comp BETWEEN 20 AND 22 THEN 'A6-'
            WHEN t.id_comp BETWEEN 23 AND 26 THEN 'N-'
            ELSE 'LX-'
        END,
        UPPER(SUBSTRING(MD5(CONCAT(RAND(), t.id_comp, t1.n, t2.n, t3.n)), 1, 4))
    ) AS immatriculation,
    CASE FLOOR(1 + RAND() * 5)
        WHEN 1 THEN 'A320-200'
        WHEN 2 THEN 'Boeing 737-800'
        WHEN 3 THEN 'A321-200'
        WHEN 4 THEN 'A330-300'
        ELSE 'Boeing 787-9'
    END AS modele,
    CASE FLOOR(1 + RAND() * 2)
        WHEN 1 THEN 'Airbus'
        ELSE 'Boeing'
    END AS constructeur,
    2015 + FLOOR(RAND() * 8) AS annee_fabrication,
    150 + FLOOR(RAND() * 250) AS capacite_passagers,
    CASE WHEN RAND() > 0.9 THEN FLOOR(5000 + RAND() * 10000) ELSE 0 END AS capacite_cargo_kg,
    'passagers' AS type_avion,  -- ENUM('passagers','cargo') uniquement
    CASE 
        WHEN RAND() > 0.1 THEN 'en service'
        ELSE 'maintenance'
    END AS statut,
    t.id_comp
FROM 
    (SELECT 1 AS n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) t1,
    (SELECT 1 AS n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) t2,
    (SELECT 1 AS n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4) t3,
    (SELECT id_compagnie AS id_comp FROM COMPAGNIE_AERIENNE WHERE id_compagnie BETWEEN 4 AND 26) t
LIMIT 83;

-- Avions cargo
INSERT INTO AVION (immatriculation, modele, constructeur, annee_fabrication, capacite_passagers, capacite_cargo_kg, type_avion, statut, id_compagnie) VALUES
('N-DHL01', 'Boeing 767-300F', 'Boeing', 2018, 0, 52000, 'cargo', 'en service', 27),
('N-DHL02', 'Boeing 767-300F', 'Boeing', 2019, 0, 52000, 'cargo', 'en service', 27),
('N-FDX01', 'Boeing 777F', 'Boeing', 2020, 0, 102000, 'cargo', 'en service', 28),
('N-FDX02', 'Boeing 777F', 'Boeing', 2021, 0, 102000, 'cargo', 'en service', 28),
('N-UPS01', 'Boeing 747-8F', 'Boeing', 2019, 0, 140000, 'cargo', 'en service', 29),
('N-UPS02', 'Boeing 747-8F', 'Boeing', 2020, 0, 140000, 'cargo', 'en service', 29),
('LX-CLX1', 'Boeing 747-8F', 'Boeing', 2017, 0, 140000, 'cargo', 'en service', 30),
('LX-CLX2', 'Boeing 747-8F', 'Boeing', 2018, 0, 140000, 'cargo', 'en service', 30);


SET FOREIGN_KEY_CHECKS = 1;

SELECT 'Partie 1 - Données de base insérées avec succès !' AS Message;
SELECT 
    'TERMINAL' AS Table_Name, COUNT(*) AS Count FROM TERMINAL
UNION ALL SELECT 'COMPAGNIE_AERIENNE', COUNT(*) FROM COMPAGNIE_AERIENNE
UNION ALL SELECT 'PORTE_EMBARQUEMENT', COUNT(*) FROM PORTE_EMBARQUEMENT
UNION ALL SELECT 'ZONE_SECURITE', COUNT(*) FROM ZONE_SECURITE
UNION ALL SELECT 'AVION', COUNT(*) FROM AVION;
