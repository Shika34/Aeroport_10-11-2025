-- ============================================
-- JEU DE DONNÉES TEST - PARTIE 2
-- PERSONNES, PASSAGERS, EMPLOYÉS, EXPÉDITEURS, DESTINATAIRES, VOLS, RÉSERVATIONS
-- Adapté au schéma aeroport_complet.sql
-- Date : 12 mai 2026
-- ============================================

USE aeroport_complet;

SET FOREIGN_KEY_CHECKS = 0;

-- ============================================
-- 6. PERSONNES (300 personnes au total)
-- Schéma : id_personne, nom, prenom, date_naissance, adresse, telephone, email, type_personne
-- NB : PAS de colonnes ville/pays dans le schéma
-- ============================================

-- 150 PASSAGERS - 10 nommés explicitement
INSERT INTO PERSONNE (type_personne, nom, prenom, email, telephone, adresse) VALUES
('passager', 'Dupont', 'Jean', 'jean.dupont@email.fr', '+33612345678', '12 rue de la Paix, Paris'),
('passager', 'Martin', 'Sophie', 'sophie.martin@email.fr', '+33698765432', '45 avenue des Champs, Lyon'),
('passager', 'Bernard', 'Pierre', 'pierre.bernard@email.fr', '+33623456789', '78 boulevard Victor Hugo, Marseille'),
('passager', 'Dubois', 'Marie', 'marie.dubois@email.fr', '+33654321098', '23 rue Nationale, Toulouse'),
('passager', 'Thomas', 'Luc', 'luc.thomas@email.fr', '+33687654321', '56 avenue de la République, Nice'),
('passager', 'Robert', 'Julie', 'julie.robert@email.fr', '+33676543211', '89 rue du Commerce, Nantes'),
('passager', 'Richard', 'Paul', 'paul.richard@email.fr', '+33665432109', '34 place de la Mairie, Strasbourg'),
('passager', 'Petit', 'Anne', 'anne.petit@email.fr', '+33654321097', '67 rue de Rivoli, Bordeaux'),
('passager', 'Durand', 'François', 'francois.durand@email.fr', '+33643210987', '90 boulevard Haussmann, Lille'),
('passager', 'Leroy', 'Isabelle', 'isabelle.leroy@email.fr', '+33632109876', '12 avenue Foch, Rennes');

-- 140 passagers supplémentaires avec données générées
INSERT INTO PERSONNE (type_personne, nom, prenom, email, telephone, adresse)
SELECT 
    'passager',
    CONCAT('Nom', LPAD(FLOOR(1000 + RAND() * 9000), 4, '0')),
    CASE FLOOR(1 + RAND() * 20)
        WHEN 1 THEN 'Alexandre' WHEN 2 THEN 'Camille' WHEN 3 THEN 'Nicolas'
        WHEN 4 THEN 'Emma' WHEN 5 THEN 'Thomas' WHEN 6 THEN 'Léa'
        WHEN 7 THEN 'Hugo' WHEN 8 THEN 'Chloé' WHEN 9 THEN 'Lucas'
        WHEN 10 THEN 'Manon' WHEN 11 THEN 'Antoine' WHEN 12 THEN 'Sarah'
        WHEN 13 THEN 'Maxime' WHEN 14 THEN 'Laura' WHEN 15 THEN 'Julien'
        WHEN 16 THEN 'Marine' WHEN 17 THEN 'Romain' WHEN 18 THEN 'Clara'
        WHEN 19 THEN 'Mathieu' ELSE 'Julie'
    END,
    CONCAT('prenom', t1.n, t2.n, t3.n, t4.n, FLOOR(1000 + RAND() * 9000), '@email.com'),
    CONCAT('+336', LPAD(FLOOR(10000000 + RAND() * 90000000), 8, '0')),
    CONCAT(
        FLOOR(1 + RAND() * 200), ' ', 
        CASE FLOOR(1 + RAND() * 5)
            WHEN 1 THEN 'rue de la Liberté'
            WHEN 2 THEN 'avenue Jean Jaurès'
            WHEN 3 THEN 'boulevard Voltaire'
            WHEN 4 THEN 'place de la République'
            ELSE 'impasse des Roses'
        END,
        ', ',
        CASE FLOOR(1 + RAND() * 15)
            WHEN 1 THEN 'Paris' WHEN 2 THEN 'Lyon' WHEN 3 THEN 'Marseille'
            WHEN 4 THEN 'Toulouse' WHEN 5 THEN 'Nice' WHEN 6 THEN 'Nantes'
            WHEN 7 THEN 'Strasbourg' WHEN 8 THEN 'Bordeaux' WHEN 9 THEN 'Lille'
            WHEN 10 THEN 'Rennes' WHEN 11 THEN 'Reims' WHEN 12 THEN 'Le Havre'
            WHEN 13 THEN 'Saint-Étienne' WHEN 14 THEN 'Toulon' ELSE 'Grenoble'
        END
    )
FROM 
    (SELECT 1 AS n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) t1,
    (SELECT 1 AS n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) t2,
    (SELECT 1 AS n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) t3,
    (SELECT 1 AS n UNION SELECT 2) t4
LIMIT 140;

-- 100 EMPLOYÉS
INSERT INTO PERSONNE (type_personne, nom, prenom, email, telephone, adresse)
SELECT 
    'employe',
    CONCAT('Staff', LPAD(FLOOR(1000 + RAND() * 9000), 4, '0')),
    CASE FLOOR(1 + RAND() * 10)
        WHEN 1 THEN 'Michel' WHEN 2 THEN 'Christine' WHEN 3 THEN 'Philippe'
        WHEN 4 THEN 'Catherine' WHEN 5 THEN 'Alain' WHEN 6 THEN 'Nathalie'
        WHEN 7 THEN 'Bernard' WHEN 8 THEN 'Sylvie' WHEN 9 THEN 'Daniel'
        ELSE 'Françoise'
    END,
    CONCAT('employe', t1.n, t2.n, t3.n, FLOOR(1000 + RAND() * 9000), '@aeroport.fr'),
    CONCAT('+336', LPAD(FLOOR(10000000 + RAND() * 90000000), 8, '0')),
    CONCAT(FLOOR(1 + RAND() * 200), ' rue du Personnel, Paris')
FROM 
    (SELECT 1 AS n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) t1,
    (SELECT 1 AS n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) t2,
    (SELECT 1 AS n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4) t3
LIMIT 100;

-- 30 EXPÉDITEURS
INSERT INTO PERSONNE (type_personne, nom, prenom, email, telephone, adresse)
SELECT 
    'expediteur',
    CONCAT('Entreprise', LPAD(FLOOR(100 + RAND() * 900), 3, '0')),
    'Logistique',
    CONCAT('contact', t1.n, t2.n, FLOOR(100 + RAND() * 900), '@entreprise.com'),
    CONCAT('+331', LPAD(FLOOR(10000000 + RAND() * 90000000), 8, '0')),
    CONCAT(FLOOR(1 + RAND() * 500), ' avenue de l\'Industrie, ',
        CASE FLOOR(1 + RAND() * 5)
            WHEN 1 THEN 'Paris' WHEN 2 THEN 'Lyon'
            WHEN 3 THEN 'Marseille' WHEN 4 THEN 'Toulouse'
            ELSE 'Lille'
        END
    )
FROM 
    (SELECT 1 AS n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) t1,
    (SELECT 1 AS n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6) t2
LIMIT 30;

-- 20 DESTINATAIRES
INSERT INTO PERSONNE (type_personne, nom, prenom, email, telephone, adresse)
SELECT 
    'destinataire',
    CONCAT('Société', LPAD(FLOOR(100 + RAND() * 900), 3, '0')),
    'Réception',
    CONCAT('reception', t1.n, t2.n, FLOOR(100 + RAND() * 900), '@societe.com'),
    CONCAT('+332', LPAD(FLOOR(10000000 + RAND() * 90000000), 8, '0')),
    CONCAT(FLOOR(1 + RAND() * 300), ' rue du Commerce, ',
        CASE FLOOR(1 + RAND() * 5)
            WHEN 1 THEN 'Bordeaux' WHEN 2 THEN 'Nice'
            WHEN 3 THEN 'Nantes' WHEN 4 THEN 'Strasbourg'
            ELSE 'Rennes'
        END
    )
FROM 
    (SELECT 1 AS n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) t1,
    (SELECT 1 AS n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4) t2
LIMIT 20;

-- ============================================
-- 7. PASSAGERS (150 passagers)
-- Schéma : id_passager, numero_passeport UNIQUE, date_expiration_passeport, nationalite, date_naissance
-- chk_date_naissance : entre '1900-01-01' et '2025-12-31'
-- ============================================

INSERT INTO PASSAGER (id_passager, numero_passeport, date_expiration_passeport, nationalite, date_naissance)
SELECT 
    p.id_personne,
    CONCAT(
        CASE FLOOR(1 + RAND() * 10)
            WHEN 1 THEN 'FR' WHEN 2 THEN 'BE' WHEN 3 THEN 'CH'
            WHEN 4 THEN 'GB' WHEN 5 THEN 'DE' WHEN 6 THEN 'ES'
            WHEN 7 THEN 'IT' WHEN 8 THEN 'PT' WHEN 9 THEN 'NL'
            ELSE 'LU'
        END,
        LPAD(p.id_personne, 6, '0'),
        LPAD(FLOOR(100 + RAND() * 900), 3, '0')
    ),
    DATE_ADD(CURDATE(), INTERVAL FLOOR(1 + RAND() * 3650) DAY),  -- Expiration entre 1 et 10 ans
    CASE FLOOR(1 + RAND() * 10)
        WHEN 1 THEN 'Française' WHEN 2 THEN 'Belge' WHEN 3 THEN 'Suisse'
        WHEN 4 THEN 'Britannique' WHEN 5 THEN 'Allemande' WHEN 6 THEN 'Espagnole'
        WHEN 7 THEN 'Italienne' WHEN 8 THEN 'Portugaise' WHEN 9 THEN 'Néerlandaise'
        ELSE 'Luxembourgeoise'
    END,
    DATE_SUB(CURDATE(), INTERVAL FLOOR(18 + RAND() * 60) * 365 DAY)  -- Âge entre 18 et 78 ans (donc dans la fourchette du CHECK)
FROM PERSONNE p
WHERE p.type_personne = 'passager'
LIMIT 150;

-- ============================================
-- 8. EMPLOYÉS (100 employés)
-- Schéma : id_employe, matricule UNIQUE, fonction, date_embauche, statut ENUM('actif','congé','inactif')
-- ============================================

INSERT INTO EMPLOYE (id_employe, matricule, fonction, date_embauche, statut)
SELECT 
    p.id_personne,
    CONCAT('EMP', LPAD(p.id_personne, 5, '0')),
    CASE FLOOR(1 + ((p.id_personne * 7) % 15))
        WHEN 1 THEN 'Agent d\'escale'
        WHEN 2 THEN 'Contrôleur aérien'
        WHEN 3 THEN 'Agent de sûreté'
        WHEN 4 THEN 'Technicien maintenance'
        WHEN 5 THEN 'Superviseur'
        WHEN 6 THEN 'Agent d\'enregistrement'
        WHEN 7 THEN 'Bagagiste'
        WHEN 8 THEN 'Agent de nettoyage'
        WHEN 9 THEN 'Responsable opérations'
        WHEN 10 THEN 'Mécanicien'
        WHEN 11 THEN 'Électricien'
        WHEN 12 THEN 'Agent de piste'
        WHEN 13 THEN 'Coordinateur fret'
        WHEN 14 THEN 'Agent douanier'
        ELSE 'Responsable terminal'
    END,
    DATE_SUB(CURDATE(), INTERVAL FLOOR(1 + RAND() * 3650) DAY),  -- Embauché il y a 1 à 10 ans
    CASE 
        WHEN (p.id_personne % 10) < 7 THEN 'actif'
        WHEN (p.id_personne % 10) < 9 THEN 'congé'
        ELSE 'inactif'
    END
FROM PERSONNE p
WHERE p.type_personne = 'employe'
LIMIT 100;

-- ============================================
-- 9. EXPÉDITEURS (30 expéditeurs)
-- Schéma : id_expediteur, type_expediteur ENUM('entreprise'), numero_siret, code_client UNIQUE
-- chk_siret_entreprise : si type='entreprise' alors siret NOT NULL
-- ============================================

INSERT INTO EXPEDITEUR (id_expediteur, type_expediteur, numero_siret, code_client)
SELECT 
    p.id_personne,
    'entreprise',  -- ENUM ne contient que 'entreprise'
    LPAD(FLOOR(10000000000000 + (p.id_personne * 123456789) % 90000000000000), 14, '0'),
    CONCAT('CLI-EXP-', LPAD(p.id_personne, 4, '0'))
FROM PERSONNE p
WHERE p.type_personne = 'expediteur'
LIMIT 30;

-- ============================================
-- 10. DESTINATAIRES (20 destinataires)
-- Schéma : id_destinataire, type_destinataire ENUM('entreprise'), numero_siret, code_client UNIQUE
-- ============================================

INSERT INTO DESTINATAIRE (id_destinataire, type_destinataire, numero_siret, code_client)
SELECT 
    p.id_personne,
    'entreprise',  -- ENUM ne contient que 'entreprise'
    LPAD(FLOOR(20000000000000 + (p.id_personne * 987654321) % 80000000000000), 14, '0'),
    CONCAT('CLI-DEST-', LPAD(p.id_personne, 4, '0'))
FROM PERSONNE p
WHERE p.type_personne = 'destinataire'
LIMIT 20;

-- ============================================
-- 11. VOLS (200 vols)
-- Schéma : numero_vol UNIQUE, dates, heures, aéroports différents, type_vol ENUM('passagers','cargo','mixte'),
--         statut_vol, duree_prevue, id_avion, id_compagnie, id_terminal, id_porte (nullable)
-- chk_aeroports_differents : origine != destination
-- chk_heures_prevues : heure_arrivee > heure_depart
-- chk_dates : date_arrivee >= date_depart
-- ============================================

INSERT INTO VOL (numero_vol, date_depart, heure_depart_prevue, date_arrivee, heure_arrivee_prevue, 
                aeroport_origine, aeroport_destination, type_vol, statut_vol, duree_prevue, 
                id_avion, id_compagnie, id_terminal, id_porte)
SELECT 
    -- Numéro de vol unique : code IATA + 4 chiffres dérivés de id_avion + multiplicateur + heure
    CONCAT(
        ca.code_iata,
        LPAD((a.id_avion * 137 + mult.m * 1009 + calculs.heure_dep) % 10000, 4, '0')
    ) AS numero_vol,
    DATE_ADD(CURDATE(), INTERVAL calculs.jour DAY) AS date_depart,
    SEC_TO_TIME(calculs.heure_dep) AS heure_depart_prevue,
    -- L'arrivée tombe le même jour (durée < 12h dans cette plage)
    DATE_ADD(CURDATE(), INTERVAL calculs.jour DAY) AS date_arrivee,
    SEC_TO_TIME(calculs.heure_dep + calculs.duree) AS heure_arrivee_prevue,
    'Paris CDG' AS aeroport_origine,
    -- Destination explicitement différente de l'origine
    CASE FLOOR(1 + RAND() * 20)
        WHEN 1 THEN 'Londres Heathrow' WHEN 2 THEN 'Amsterdam Schiphol' WHEN 3 THEN 'Francfort Main'
        WHEN 4 THEN 'Madrid Barajas' WHEN 5 THEN 'Rome Fiumicino' WHEN 6 THEN 'Barcelone El Prat'
        WHEN 7 THEN 'Munich Franz Josef Strauss' WHEN 8 THEN 'Lisbonne Portela' WHEN 9 THEN 'Zurich'
        WHEN 10 THEN 'Vienne Schwechat' WHEN 11 THEN 'Copenhague Kastrup' WHEN 12 THEN 'Stockholm Arlanda'
        WHEN 13 THEN 'Oslo Gardermoen' WHEN 14 THEN 'Helsinki Vantaa' WHEN 15 THEN 'Dublin'
        WHEN 16 THEN 'Bruxelles Zaventem' WHEN 17 THEN 'Istanbul' WHEN 18 THEN 'Athènes'
        WHEN 19 THEN 'Prague' ELSE 'Budapest'
    END AS aeroport_destination,
    -- type_vol : cohérent avec le type d'avion (cargo -> cargo, sinon passagers ou mixte)
    CASE 
        WHEN a.type_avion = 'cargo' THEN 'cargo'
        WHEN a.capacite_cargo_kg > 0 AND RAND() > 0.5 THEN 'mixte'
        ELSE 'passagers'
    END AS type_vol,
    CASE FLOOR(1 + RAND() * 5)
        WHEN 1 THEN 'prévu'
        WHEN 2 THEN 'embarquement'
        WHEN 3 THEN 'décollé'
        WHEN 4 THEN 'atterri'
        ELSE 'annulé'
    END AS statut_vol,
    SEC_TO_TIME(calculs.duree) AS duree_prevue,
    a.id_avion,
    ca.id_compagnie,
    -- Terminal cohérent avec le type de compagnie
    CASE 
        WHEN ca.type_compagnie = 'low-cost' THEN 3
        WHEN ca.type_compagnie = 'cargo' THEN 4
        WHEN MOD(a.id_avion, 2) = 0 THEN 1
        ELSE 2
    END AS id_terminal,
    -- Porte : on prend une porte du bon terminal
    (SELECT pe.id_porte FROM PORTE_EMBARQUEMENT pe
     WHERE pe.id_terminal = CASE 
        WHEN ca.type_compagnie = 'low-cost' THEN 3
        WHEN ca.type_compagnie = 'cargo' THEN 4
        WHEN MOD(a.id_avion, 2) = 0 THEN 1
        ELSE 2
     END
     ORDER BY RAND() LIMIT 1) AS id_porte
FROM 
    AVION a
    INNER JOIN COMPAGNIE_AERIENNE ca ON a.id_compagnie = ca.id_compagnie
    CROSS JOIN (
        -- Table de multiplicateurs pour générer plusieurs vols par avion
        SELECT 1 AS m UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5
    ) mult
    CROSS JOIN (
        SELECT 
            FLOOR(RAND() * 30) AS jour,
            FLOOR(21600 + RAND() * 32400) AS heure_dep,  -- 6h à 15h (en secondes)
            FLOOR(3600 + RAND() * 10800) AS duree        -- 1h à 4h (en secondes)
    ) calculs
ORDER BY RAND()
LIMIT 200;

-- ============================================
-- 12. RÉSERVATIONS (250 réservations)
-- Schéma : numero_reservation UNIQUE, date_reservation, statut_reservation, classe, prix DECIMAL(10,2),
--         id_passager, id_vol — UNIQUE(id_passager, id_vol)
-- chk_prix_positif, chk_prix_maximum (<=50000)
-- ============================================

-- On utilise une CTE/jointure pour générer des couples (passager, vol) UNIQUES
-- afin de respecter la contrainte uk_passager_vol
INSERT INTO RESERVATION (numero_reservation, date_reservation, statut_reservation, classe, prix, id_passager, id_vol)
SELECT 
    CONCAT('RES', DATE_FORMAT(NOW(), '%Y'), LPAD(ROW_NUMBER() OVER (ORDER BY rand_val), 6, '0')) AS numero_reservation,
    DATE_SUB(date_depart, INTERVAL FLOOR(1 + RAND() * 90) DAY) AS date_reservation,
    CASE 
        WHEN rand_val > 0.85 THEN 'annulée'
        WHEN rand_val > 0.70 THEN 'en attente'
        ELSE 'confirmée'
    END AS statut_reservation,
    classe_choisie,
    CASE classe_choisie
        WHEN 'économique' THEN ROUND(50 + RAND() * 200, 2)   -- 50 - 250€
        WHEN 'affaires' THEN ROUND(300 + RAND() * 500, 2)    -- 300 - 800€
        ELSE ROUND(1000 + RAND() * 2000, 2)                  -- 1000 - 3000€
    END AS prix,
    id_passager,
    id_vol
FROM (
    SELECT 
        v.id_vol,
        v.date_depart,
        pass.id_passager,
        RAND() AS rand_val,
        CASE FLOOR(1 + RAND() * 3)
            WHEN 1 THEN 'économique'
            WHEN 2 THEN 'affaires'
            ELSE 'première'
        END AS classe_choisie,
        ROW_NUMBER() OVER (PARTITION BY v.id_vol ORDER BY RAND()) AS rn_vol
    FROM VOL v
    CROSS JOIN PASSAGER pass
    WHERE v.type_vol IN ('passagers', 'mixte')
      AND v.statut_vol != 'annulé'
) couples
WHERE rn_vol <= 3   -- max 3 réservations par vol pour diversifier
LIMIT 250;

-- ============================================
-- FIN PARTIE 2
-- ============================================

SET FOREIGN_KEY_CHECKS = 1;

SELECT 'Partie 2 - Données insérées avec succès !' AS Message;
SELECT 
    'PERSONNE' AS Table_Name, COUNT(*) AS Count FROM PERSONNE
UNION ALL SELECT 'PASSAGER', COUNT(*) FROM PASSAGER
UNION ALL SELECT 'EMPLOYE', COUNT(*) FROM EMPLOYE
UNION ALL SELECT 'EXPEDITEUR', COUNT(*) FROM EXPEDITEUR
UNION ALL SELECT 'DESTINATAIRE', COUNT(*) FROM DESTINATAIRE
UNION ALL SELECT 'VOL', COUNT(*) FROM VOL
UNION ALL SELECT 'RESERVATION', COUNT(*) FROM RESERVATION;
