-- ============================================
-- JEU DE DONNÉES TEST - PARTIE 2
-- PERSONNES, VOLS, RÉSERVATIONS, BAGAGES
-- Date : 5 novembre 2025
-- ============================================

USE aeroport_gestion;

SET FOREIGN_KEY_CHECKS = 0;

-- ============================================
-- 6. PERSONNES (300 personnes au total)
-- ============================================

-- 150 PASSAGERS
INSERT INTO PERSONNE (type_personne, nom, prenom, email, telephone, adresse, ville, pays) VALUES
-- Passagers français (50)
('passager', 'Dupont', 'Jean', 'jean.dupont@email.fr', '+33612345678', '12 rue de la Paix', 'Paris', 'France'),
('passager', 'Martin', 'Sophie', 'sophie.martin@email.fr', '+33698765432', '45 avenue des Champs', 'Lyon', 'France'),
('passager', 'Bernard', 'Pierre', 'pierre.bernard@email.fr', '+33623456789', '78 boulevard Victor Hugo', 'Marseille', 'France'),
('passager', 'Dubois', 'Marie', 'marie.dubois@email.fr', '+33654321098', '23 rue Nationale', 'Toulouse', 'France'),
('passager', 'Thomas', 'Luc', 'luc.thomas@email.fr', '+33687654321', '56 avenue de la République', 'Nice', 'France'),
('passager', 'Robert', 'Julie', 'julie.robert@email.fr', '+33676543210', '89 rue du Commerce', 'Nantes', 'France'),
('passager', 'Richard', 'Paul', 'paul.richard@email.fr', '+33665432109', '34 place de la Mairie', 'Strasbourg', 'France'),
('passager', 'Petit', 'Anne', 'anne.petit@email.fr', '+33654321098', '67 rue de Rivoli', 'Bordeaux', 'France'),
('passager', 'Durand', 'François', 'francois.durand@email.fr', '+33643210987', '90 boulevard Haussmann', 'Lille', 'France'),
('passager', 'Leroy', 'Isabelle', 'isabelle.leroy@email.fr', '+33632109876', '12 avenue Foch', 'Rennes', 'France');

-- Générons 140 passagers supplémentaires avec des données aléatoires
INSERT INTO PERSONNE (type_personne, nom, prenom, email, telephone, adresse, ville, pays)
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
    CONCAT('prenom', FLOOR(1000 + RAND() * 9000), '@email.com'),
    CONCAT('+336', LPAD(FLOOR(10000000 + RAND() * 90000000), 8, '0')),
    CONCAT(FLOOR(1 + RAND() * 200), ' ', 
        CASE FLOOR(1 + RAND() * 5)
            WHEN 1 THEN 'rue de la Liberté'
            WHEN 2 THEN 'avenue Jean Jaurès'
            WHEN 3 THEN 'boulevard Voltaire'
            WHEN 4 THEN 'place de la République'
            ELSE 'impasse des Roses'
        END
    ),
    CASE FLOOR(1 + RAND() * 15)
        WHEN 1 THEN 'Paris' WHEN 2 THEN 'Lyon' WHEN 3 THEN 'Marseille'
        WHEN 4 THEN 'Toulouse' WHEN 5 THEN 'Nice' WHEN 6 THEN 'Nantes'
        WHEN 7 THEN 'Strasbourg' WHEN 8 THEN 'Bordeaux' WHEN 9 THEN 'Lille'
        WHEN 10 THEN 'Rennes' WHEN 11 THEN 'Reims' WHEN 12 THEN 'Le Havre'
        WHEN 13 THEN 'Saint-Étienne' WHEN 14 THEN 'Toulon' ELSE 'Grenoble'
    END,
    CASE FLOOR(1 + RAND() * 10)
        WHEN 1 THEN 'France' WHEN 2 THEN 'Belgique' WHEN 3 THEN 'Suisse'
        WHEN 4 THEN 'Royaume-Uni' WHEN 5 THEN 'Allemagne' WHEN 6 THEN 'Espagne'
        WHEN 7 THEN 'Italie' WHEN 8 THEN 'Portugal' WHEN 9 THEN 'Pays-Bas'
        ELSE 'Luxembourg'
    END
FROM 
    (SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) t1,
    (SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) t2,
    (SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) t3,
    (SELECT 1 UNION SELECT 2) t4
LIMIT 140;

-- 100 EMPLOYÉS
INSERT INTO PERSONNE (type_personne, nom, prenom, email, telephone, adresse, ville, pays)
SELECT 
    'employe',
    CONCAT('Staff', LPAD(FLOOR(1000 + RAND() * 9000), 4, '0')),
    CASE FLOOR(1 + RAND() * 10)
        WHEN 1 THEN 'Michel' WHEN 2 THEN 'Christine' WHEN 3 THEN 'Philippe'
        WHEN 4 THEN 'Catherine' WHEN 5 THEN 'Alain' WHEN 6 THEN 'Nathalie'
        WHEN 7 THEN 'Bernard' WHEN 8 THEN 'Sylvie' WHEN 9 THEN 'Daniel'
        ELSE 'Françoise'
    END,
    CONCAT('employe', FLOOR(1000 + RAND() * 9000), '@aeroport.fr'),
    CONCAT('+336', LPAD(FLOOR(10000000 + RAND() * 90000000), 8, '0')),
    CONCAT(FLOOR(1 + RAND() * 200), ' rue du Personnel'),
    'Paris',
    'France'
FROM 
    (SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) t1,
    (SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) t2,
    (SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4) t3
LIMIT 100;

-- 30 EXPÉDITEURS
INSERT INTO PERSONNE (type_personne, nom, prenom, email, telephone, adresse, ville, pays)
SELECT 
    'expediteur',
    CONCAT('Entreprise', LPAD(FLOOR(100 + RAND() * 900), 3, '0')),
    'Logistique',
    CONCAT('contact', FLOOR(100 + RAND() * 900), '@entreprise.com'),
    CONCAT('+331', LPAD(FLOOR(10000000 + RAND() * 90000000), 8, '0')),
    CONCAT(FLOOR(1 + RAND() * 500), ' avenue de l\'Industrie'),
    CASE FLOOR(1 + RAND() * 5)
        WHEN 1 THEN 'Paris' WHEN 2 THEN 'Lyon'
        WHEN 3 THEN 'Marseille' WHEN 4 THEN 'Toulouse'
        ELSE 'Lille'
    END,
    'France'
FROM 
    (SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) t1,
    (SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6) t2
LIMIT 30;

-- 20 DESTINATAIRES
INSERT INTO PERSONNE (type_personne, nom, prenom, email, telephone, adresse, ville, pays)
SELECT 
    'destinataire',
    CONCAT('Société', LPAD(FLOOR(100 + RAND() * 900), 3, '0')),
    'Réception',
    CONCAT('reception', FLOOR(100 + RAND() * 900), '@societe.com'),
    CONCAT('+332', LPAD(FLOOR(10000000 + RAND() * 90000000), 8, '0')),
    CONCAT(FLOOR(1 + RAND() * 300), ' rue du Commerce'),
    CASE FLOOR(1 + RAND() * 5)
        WHEN 1 THEN 'Bordeaux' WHEN 2 THEN 'Nice'
        WHEN 3 THEN 'Nantes' WHEN 4 THEN 'Strasbourg'
        ELSE 'Rennes'
    END,
    'France'
FROM 
    (SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) t1,
    (SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4) t2
LIMIT 20;

-- ============================================
-- 7. PASSAGERS (150 passagers)
-- ============================================

-- Créer les 150 passagers en prenant les 150 premières personnes de type 'passager'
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
        LPAD(FLOOR(100000 + RAND() * 900000), 6, '0')
    ),
    DATE_ADD(CURDATE(), INTERVAL FLOOR(1 + RAND() * 3650) DAY),  -- Expiration entre 1 et 10 ans
    CASE FLOOR(1 + RAND() * 10)
        WHEN 1 THEN 'Française' WHEN 2 THEN 'Belge' WHEN 3 THEN 'Suisse'
        WHEN 4 THEN 'Britannique' WHEN 5 THEN 'Allemande' WHEN 6 THEN 'Espagnole'
        WHEN 7 THEN 'Italienne' WHEN 8 THEN 'Portugaise' WHEN 9 THEN 'Néerlandaise'
        ELSE 'Luxembourgeoise'
    END,
    DATE_SUB(CURDATE(), INTERVAL FLOOR(18 + RAND() * 60) * 365 DAY)  -- Âge entre 18 et 78 ans
FROM PERSONNE p
WHERE p.type_personne = 'passager'
LIMIT 150;

-- ============================================
-- 8. EMPLOYÉS (100 employés)
-- ============================================

INSERT INTO EMPLOYE (id_employe, matricule, fonction, date_embauche, statut)
SELECT 
    p.id_personne,
    CONCAT('EMP', LPAD(p.id_personne, 5, '0')),
    CASE FLOOR(1 + RAND() * 15)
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
        WHEN RAND() > 0.2 THEN 'actif'
        WHEN RAND() > 0.5 THEN 'congé'
        ELSE 'inactif'
    END
FROM PERSONNE p
WHERE p.type_personne = 'employe'
LIMIT 100;

-- ============================================
-- 9. EXPÉDITEURS (30 expéditeurs)
-- ============================================

INSERT INTO EXPEDITEUR (id_expediteur, type_expediteur, numero_siret, code_client)
SELECT 
    p.id_personne,
    IF(MOD(p.id_personne, 10) <= 6, 'entreprise', 'particulier'),  -- 70% entreprise
    IF(MOD(p.id_personne, 10) <= 6, 
       CONCAT(LPAD(FLOOR(10000000000000 + (p.id_personne * 123456789) % 90000000000000), 14, '0')),
       NULL
    ),
    CONCAT('CLI-EXP-', LPAD(p.id_personne, 4, '0'))
FROM PERSONNE p
WHERE p.type_personne = 'expediteur'
LIMIT 30;

-- ============================================
-- 10. DESTINATAIRES (20 destinataires)
-- ============================================

INSERT INTO DESTINATAIRE (id_destinataire, type_destinataire, numero_siret, code_client)
SELECT 
    p.id_personne,
    IF(MOD(p.id_personne, 10) <= 6, 'entreprise', 'particulier'),  -- 70% entreprise
    IF(MOD(p.id_personne, 10) <= 6,
       CONCAT(LPAD(FLOOR(20000000000000 + (p.id_personne * 987654321) % 80000000000000), 14, '0')),
       NULL
    ),
    CONCAT('CLI-DEST-', LPAD(p.id_personne, 4, '0'))
FROM PERSONNE p
WHERE p.type_personne = 'destinataire'
LIMIT 20;

-- ============================================
-- 11. VOLS (200 vols)
-- ============================================

-- Créer des vols sur les 30 prochains jours
INSERT INTO VOL (numero_vol, date_depart, heure_depart_prevue, date_arrivee, heure_arrivee_prevue, 
                aeroport_origine, aeroport_destination, type_vol, statut_vol, duree_prevue, 
                id_avion, id_compagnie, id_terminal, id_porte)
SELECT 
    CONCAT(
        (SELECT code_iata FROM COMPAGNIE_AERIENNE WHERE id_compagnie = c.id_compagnie),
        LPAD(FLOOR(1000 + (a.id_avion * 137 + jour) % 9000), 4, '0')
    ) AS numero_vol,
    DATE_ADD(CURDATE(), INTERVAL jour DAY) AS date_depart,
    SEC_TO_TIME(heure_dep) AS heure_depart_prevue,
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL jour DAY), INTERVAL FLOOR(duree / 86400) DAY) AS date_arrivee,
    SEC_TO_TIME(MOD(heure_dep + duree, 86400)) AS heure_arrivee_prevue,
    CASE FLOOR(1 + RAND() * 10)
        WHEN 1 THEN 'Paris CDG' WHEN 2 THEN 'Lyon Saint-Exupéry' WHEN 3 THEN 'Marseille Provence'
        WHEN 4 THEN 'Toulouse Blagnac' WHEN 5 THEN 'Nice Côte d''Azur' WHEN 6 THEN 'Nantes Atlantique'
        WHEN 7 THEN 'Bordeaux Mérignac' WHEN 8 THEN 'Lille Lesquin' WHEN 9 THEN 'Strasbourg Entzheim'
        ELSE 'Rennes Saint-Jacques'
    END AS aeroport_origine,
    CASE FLOOR(1 + RAND() * 20)
        WHEN 1 THEN 'Londres Heathrow' WHEN 2 THEN 'Amsterdam Schiphol' WHEN 3 THEN 'Francfort Main'
        WHEN 4 THEN 'Madrid Barajas' WHEN 5 THEN 'Rome Fiumicino' WHEN 6 THEN 'Barcelone El Prat'
        WHEN 7 THEN 'Munich Franz Josef Strauss' WHEN 8 THEN 'Lisbonne Portela' WHEN 9 THEN 'Zurich'
        WHEN 10 THEN 'Vienne Schwechat' WHEN 11 THEN 'Copenhague Kastrup' WHEN 12 THEN 'Stockholm Arlanda'
        WHEN 13 THEN 'Oslo Gardermoen' WHEN 14 THEN 'Helsinki Vantaa' WHEN 15 THEN 'Dublin'
        WHEN 16 THEN 'Bruxelles Zaventem' WHEN 17 THEN 'Istanbul' WHEN 18 THEN 'Athènes'
        WHEN 19 THEN 'Prague' ELSE 'Budapest'
    END AS aeroport_destination,
    a.type_avion,
    CASE 
        WHEN RAND() > 0.7 THEN 'prévu'
        WHEN RAND() > 0.5 THEN 'embarquement'
        WHEN RAND() > 0.3 THEN 'décollé'
        WHEN RAND() > 0.1 THEN 'atterri'
        ELSE 'annulé'
    END AS statut_vol,
    SEC_TO_TIME(duree) AS duree_prevue,
    a.id_avion,
    c.id_compagnie,
    CASE 
        WHEN c.type_compagnie = 'low-cost' THEN 3
        WHEN c.type_compagnie = 'cargo' THEN 4
        WHEN RAND() > 0.5 THEN 1
        ELSE 2
    END AS id_terminal,
    (SELECT id_porte FROM PORTE_EMBARQUEMENT 
     WHERE id_terminal = CASE 
        WHEN c.type_compagnie = 'low-cost' THEN 3
        WHEN c.type_compagnie = 'cargo' THEN 4
        WHEN RAND() > 0.5 THEN 1
        ELSE 2
     END
     ORDER BY RAND() LIMIT 1) AS id_porte
FROM 
    (SELECT id_compagnie, type_compagnie FROM COMPAGNIE_AERIENNE) c
    CROSS JOIN 
    (SELECT id_avion, type_avion, id_compagnie AS avion_compagnie FROM AVION) a
    CROSS JOIN
    (SELECT 
        FLOOR(RAND() * 30) AS jour,
        FLOOR(21600 + RAND() * 43200) AS heure_dep,  -- 6h à 18h
        FLOOR(3600 + RAND() * 10800) AS duree  -- 1h à 4h
    ) calculs
WHERE c.id_compagnie = a.avion_compagnie
    AND (c.type_compagnie != 'cargo' OR a.type_avion = 'cargo')
ORDER BY RAND()
LIMIT 200;

-- ============================================
-- 12. RÉSERVATIONS (250 réservations)
-- ============================================

INSERT INTO RESERVATION (numero_reservation, date_reservation, statut_reservation, classe, prix, id_passager, id_vol)
SELECT 
    CONCAT('RES', DATE_FORMAT(NOW(), '%Y'), LPAD(FLOOR(100000 + RAND() * 900000), 6, '0')),
    DATE_SUB(v.date_depart, INTERVAL FLOOR(1 + RAND() * 90) DAY),  -- Réservé entre 1 et 90 jours avant
    CASE 
        WHEN RAND() > 0.1 THEN 'confirmée'
        WHEN RAND() > 0.5 THEN 'en attente'
        ELSE 'annulée'
    END,
    CASE FLOOR(1 + RAND() * 3)
        WHEN 1 THEN 'économique'
        WHEN 2 THEN 'affaires'
        ELSE 'première'
    END,
    CASE 
        WHEN FLOOR(1 + RAND() * 3) = 1 THEN ROUND(50 + RAND() * 200, 2)   -- Économique: 50-250€
        WHEN FLOOR(1 + RAND() * 3) = 2 THEN ROUND(300 + RAND() * 500, 2)  -- Affaires: 300-800€
        ELSE ROUND(1000 + RAND() * 2000, 2)  -- Première: 1000-3000€
    END,
    (SELECT id_passager FROM PASSAGER ORDER BY RAND() LIMIT 1),
    v.id_vol
FROM VOL v
WHERE v.type_vol IN ('passagers', 'mixte')
    AND v.statut_vol != 'annulé'
ORDER BY RAND()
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
