-- ============================================
-- JEU DE DONNÉES TEST - PARTIE 3
-- BILLETS, BAGAGES, COLIS, RETARDS, SERVICES, AFFECTATIONS, AUTORISATIONS
-- Adapté au schéma aeroport_complet.sql
-- Date : 12 mai 2026
-- ============================================

USE aeroport_complet;

SET FOREIGN_KEY_CHECKS = 0;

-- ============================================
-- 13. BILLETS (1 billet par réservation non annulée)
-- Schéma : numero_billet UNIQUE, numero_siege, classe, porte_embarquement, heure_embarquement,
--         statut_billet ENUM('valide','utilisé','annulé'), id_reservation UNIQUE
-- ============================================

INSERT INTO BILLET (numero_billet, numero_siege, classe, porte_embarquement, heure_embarquement, statut_billet, id_reservation)
SELECT 
    CONCAT('BIL', DATE_FORMAT(NOW(), '%Y'), LPAD(r.id_reservation, 6, '0')) AS numero_billet,
    CONCAT(
        CHAR(65 + ((r.id_reservation * 7) % 26)),    -- Lettre A-Z déterministe
        LPAD(1 + ((r.id_reservation * 13) % 50), 2, '0')  -- Numéro 01-50
    ) AS numero_siege,
    r.classe,
    pe.numero_porte AS porte_embarquement,
    CASE 
        WHEN v.statut_vol IN ('embarquement', 'décollé', 'atterri') 
        THEN SEC_TO_TIME(GREATEST(0, TIME_TO_SEC(v.heure_depart_prevue) - 3600))  -- 1h avant départ
        ELSE NULL
    END AS heure_embarquement,
    CASE 
        WHEN r.statut_reservation = 'annulée' THEN 'annulé'
        WHEN v.statut_vol = 'atterri' THEN 'utilisé'
        ELSE 'valide'
    END AS statut_billet,
    r.id_reservation
FROM RESERVATION r
INNER JOIN VOL v ON r.id_vol = v.id_vol
LEFT JOIN PORTE_EMBARQUEMENT pe ON v.id_porte = pe.id_porte
WHERE r.statut_reservation != 'annulée';

-- ============================================
-- 14. BAGAGES (~400 bagages : 1 à 3 par réservation confirmée)
-- Schéma : numero_etiquette UNIQUE, poids_kg DECIMAL(5,2) > 0, type_bagage ENUM('cabine','soute'),
--         statut_bagage ENUM('enregistré','embarqué','livré'), description, id_passager, id_vol
-- NB : pas de statut 'perdu' dans le schéma
-- ============================================

INSERT INTO BAGAGE (numero_etiquette, poids_kg, type_bagage, statut_bagage, description, id_passager, id_vol)
SELECT 
    CONCAT('BAG', v.numero_vol, '-', LPAD(r.id_reservation, 5, '0'), '-', bagage_types.idx) AS numero_etiquette,
    CASE 
        WHEN bagage_types.type_bag = 'cabine' THEN ROUND(3 + RAND() * 7, 2)    -- Cabine: 3-10 kg
        ELSE ROUND(10 + RAND() * 22, 2)                                         -- Soute: 10-32 kg
    END AS poids_kg,
    bagage_types.type_bag,
    CASE 
        WHEN v.statut_vol = 'prévu' THEN 'enregistré'
        WHEN v.statut_vol = 'embarquement' THEN 'embarqué'
        WHEN v.statut_vol = 'atterri' THEN 'livré'
        WHEN v.statut_vol = 'décollé' THEN 'embarqué'
        ELSE 'enregistré'
    END AS statut_bagage,
    CASE FLOOR(1 + RAND() * 5)
        WHEN 1 THEN 'Valise rigide noire'
        WHEN 2 THEN 'Sac à dos bleu'
        WHEN 3 THEN 'Valise souple grise'
        WHEN 4 THEN 'Sac de voyage rouge'
        ELSE 'Valise cabine'
    END AS description,
    r.id_passager,
    r.id_vol
FROM RESERVATION r
INNER JOIN VOL v ON r.id_vol = v.id_vol
CROSS JOIN (
    SELECT 1 AS idx, 'cabine' AS type_bag
    UNION ALL SELECT 2, 'soute'
    UNION ALL SELECT 3, 'soute'
    UNION ALL SELECT 4, 'soute'
) bagage_types
WHERE r.statut_reservation = 'confirmée'
    AND v.type_vol IN ('passagers', 'mixte')
LIMIT 400;

-- ============================================
-- 15. COLIS_FRET (150 colis)
-- Schéma : numero_colis UNIQUE, poids_kg DECIMAL(8,2) > 0 et <= 100000, volume_m3 DECIMAL(6,3) > 0,
--         type_contenu ENUM('marchandise générale','matériel médical','denrées périssables','produits dangereux'),
--         temperature_requise DECIMAL(4,1) entre -80 et +100,
--         valeur_declaree DECIMAL(12,2) >= 0,
--         statut_colis ENUM('en attente','chargé','en transit','livré'),
--         description, id_expediteur, id_destinataire, id_vol
-- ============================================

INSERT INTO COLIS_FRET (numero_colis, poids_kg, volume_m3, type_contenu, temperature_requise, 
                        valeur_declaree, statut_colis, description, id_expediteur, id_destinataire, id_vol)
SELECT 
    CONCAT('FRET', DATE_FORMAT(NOW(), '%Y%m'), '-', LPAD(v.id_vol, 4, '0'), '-', LPAD(mult.idx, 2, '0'), '-', LPAD(FLOOR(10000 + RAND() * 90000), 5, '0')) AS numero_colis,
    ROUND(50 + RAND() * 5000, 2) AS poids_kg,
    CAST(LEAST(0.5 + RAND() * 19, 999.999) AS DECIMAL(6,3)) AS volume_m3,
    type_contenu_choisi,
    -- Température requise uniquement pour les périssables (autres = NULL)
    CASE 
        WHEN type_contenu_choisi = 'denrées périssables' THEN ROUND(-20 + RAND() * 25, 1)
        ELSE NULL
    END AS temperature_requise,
    ROUND(1000 + RAND() * 50000, 2) AS valeur_declaree,
    CASE 
        WHEN v.statut_vol = 'prévu' THEN 'en attente'
        WHEN v.statut_vol = 'embarquement' THEN 'chargé'
        WHEN v.statut_vol = 'décollé' THEN 'en transit'
        WHEN v.statut_vol = 'atterri' THEN 'livré'
        ELSE 'en attente'
    END AS statut_colis,
    CASE FLOOR(1 + RAND() * 10)
        WHEN 1 THEN 'Palette de produits pharmaceutiques'
        WHEN 2 THEN 'Conteneur de pièces automobiles'
        WHEN 3 THEN 'Cartons de vêtements'
        WHEN 4 THEN 'Matériel électronique'
        WHEN 5 THEN 'Denrées alimentaires surgelées'
        WHEN 6 THEN 'Équipements médicaux'
        WHEN 7 THEN 'Produits chimiques (ADR)'
        WHEN 8 THEN 'Documents confidentiels'
        WHEN 9 THEN 'Pièces détachées avion'
        ELSE 'Marchandise générale diverses'
    END AS description,
    (SELECT id_expediteur FROM EXPEDITEUR ORDER BY RAND() LIMIT 1) AS id_expediteur,
    (SELECT id_destinataire FROM DESTINATAIRE ORDER BY RAND() LIMIT 1) AS id_destinataire,
    v.id_vol
FROM VOL v
CROSS JOIN (
    SELECT 1 AS idx UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5
        UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9 UNION SELECT 10
) mult
CROSS JOIN (
    SELECT 
        CASE FLOOR(1 + RAND() * 4)
            WHEN 1 THEN 'marchandise générale'
            WHEN 2 THEN 'matériel médical'
            WHEN 3 THEN 'denrées périssables'
            ELSE 'produits dangereux'
        END AS type_contenu_choisi
) types
WHERE v.type_vol IN ('cargo', 'mixte')
    AND v.statut_vol != 'annulé'
ORDER BY RAND()
LIMIT 150;

-- ============================================
-- 16. RETARDS ET ANNULATIONS (~100 incidents)
-- Schéma : type_incident ENUM('retard','annulation'), duree_retard_minutes,
--         raison ENUM('météo','technique','opérationnel','autre'), date_incident DATETIME,
--         description_detaillee, id_vol
-- chk_duree_retard : si type='retard' alors duree > 0
-- ============================================

INSERT INTO RETARD_ANNULATION (type_incident, duree_retard_minutes, raison, date_incident, description_detaillee, id_vol)
SELECT 
    type_inc,
    -- Durée NULL pour annulation, sinon entre 15 et 315 min
    CASE 
        WHEN type_inc = 'retard' THEN 15 + FLOOR(RAND() * 300)
        ELSE NULL
    END AS duree_retard_minutes,
    CASE FLOOR(1 + RAND() * 4)
        WHEN 1 THEN 'météo'
        WHEN 2 THEN 'technique'
        WHEN 3 THEN 'opérationnel'
        ELSE 'autre'
    END AS raison,
    TIMESTAMP(v.date_depart, v.heure_depart_prevue) AS date_incident,
    CASE FLOOR(1 + RAND() * 10)
        WHEN 1 THEN 'Conditions météorologiques défavorables - Brouillard dense'
        WHEN 2 THEN 'Problème technique détecté lors du contrôle pré-vol'
        WHEN 3 THEN 'Retard du vol précédent - Effet domino'
        WHEN 4 THEN 'Attente d''un créneau de décollage - Trafic dense'
        WHEN 5 THEN 'Grève du personnel de contrôle aérien'
        WHEN 6 THEN 'Maintenance non programmée requise'
        WHEN 7 THEN 'Attente de bagages en correspondance'
        WHEN 8 THEN 'Orage violent sur la zone de destination'
        WHEN 9 THEN 'Problème de ravitaillement en carburant'
        ELSE 'Incident passager - Urgence médicale'
    END AS description_detaillee,
    v.id_vol
FROM VOL v
CROSS JOIN (
    SELECT 'retard' AS type_inc UNION SELECT 'retard' UNION SELECT 'retard'
    UNION SELECT 'annulation'
) types_inc
WHERE 
    -- Annulations sur tous les vols annulés ; retards possibles sur n'importe quel autre vol
    (types_inc.type_inc = 'annulation' AND v.statut_vol = 'annulé')
    OR (types_inc.type_inc = 'retard' AND v.statut_vol != 'annulé')
ORDER BY RAND()
LIMIT 100;

-- ============================================
-- 17. SERVICES AU SOL (200 services)
-- Schéma : type_service ENUM('maintenance','ravitaillement','nettoyage','chargement fret','déchargement'),
--         date_service, heure_debut, heure_fin, statut_service ENUM('planifié','en cours','terminé','annulé'),
--         commentaires, id_avion, id_employe
-- chk_heures_service : heure_fin > heure_debut
-- ============================================

INSERT INTO SERVICE_AU_SOL (type_service, date_service, heure_debut, heure_fin, statut_service, commentaires, id_avion, id_employe)
SELECT 
    CASE FLOOR(1 + RAND() * 5)
        WHEN 1 THEN 'maintenance'
        WHEN 2 THEN 'ravitaillement'
        WHEN 3 THEN 'nettoyage'
        WHEN 4 THEN 'chargement fret'
        ELSE 'déchargement'   -- ENUM = 'déchargement' (pas 'déchargement fret')
    END AS type_service,
    DATE_ADD(CURDATE(), INTERVAL (FLOOR(-10 + RAND() * 40)) DAY) AS date_service,
    SEC_TO_TIME(calculs.heure_deb) AS heure_debut,
    SEC_TO_TIME(calculs.heure_deb + calculs.duree_service) AS heure_fin,
    CASE FLOOR(1 + RAND() * 4)
        WHEN 1 THEN 'terminé'
        WHEN 2 THEN 'en cours'
        WHEN 3 THEN 'planifié'
        ELSE 'annulé'
    END AS statut_service,
    CASE FLOOR(1 + RAND() * 8)
        WHEN 1 THEN 'Service effectué dans les délais'
        WHEN 2 THEN 'Légère anomalie détectée et corrigée'
        WHEN 3 THEN 'Ravitaillement complet: 45000 litres'
        WHEN 4 THEN 'Nettoyage approfondi cabine et cockpit'
        WHEN 5 THEN 'Chargement de 15 tonnes de fret'
        WHEN 6 THEN 'Maintenance préventive moteur gauche'
        WHEN 7 THEN 'Remplacement pièce usagée détectée'
        ELSE 'Service standard sans incident'
    END AS commentaires,
    (SELECT id_avion FROM AVION ORDER BY RAND() LIMIT 1) AS id_avion,
    (SELECT id_employe FROM EMPLOYE 
        WHERE fonction IN ('Technicien maintenance', 'Agent de piste', 'Bagagiste', 'Agent de nettoyage', 'Mécanicien') 
        ORDER BY RAND() LIMIT 1) AS id_employe
FROM 
    (SELECT 1 AS n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) t1,
    (SELECT 1 AS n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) t2,
    (SELECT 1 AS n UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8) t3,
    (SELECT 
        FLOOR(21600 + RAND() * 36000) AS heure_deb,    -- 6h - 16h
        FLOOR(3600 + RAND() * 10800) AS duree_service  -- 1h - 4h
    ) calculs
LIMIT 200;

-- ============================================
-- 18. AFFECTATIONS TERMINAL
-- Schéma : id_employe + id_terminal = PK composée, date_affectation, date_fin_affectation
-- chk_dates_affectation : date_fin >= date_affectation OR NULL
-- ============================================

-- Pour respecter la PK composée (id_employe, id_terminal), on génère une affectation unique par employé actif
INSERT INTO AFFECTATION_TERMINAL (id_employe, id_terminal, date_affectation, date_fin_affectation)
SELECT 
    e.id_employe,
    1 + (e.id_employe % 4) AS id_terminal,  -- Rotation 1, 2, 3, 4
    DATE_SUB(CURDATE(), INTERVAL (1 + (e.id_employe * 7) % 730) DAY) AS date_affectation,
    CASE 
        WHEN (e.id_employe % 10) < 7 THEN NULL  -- 70% des affectations en cours
        ELSE DATE_SUB(CURDATE(), INTERVAL (1 + (e.id_employe * 3) % 30) DAY)  -- 30% terminées récemment
    END AS date_fin_affectation
FROM EMPLOYE e
WHERE e.statut = 'actif'
LIMIT 80;

-- ============================================
-- 19. AUTORISATIONS ACCÈS (~200 autorisations)
-- Schéma : date_debut_validite, date_fin_validite, statut_autorisation ENUM('active','expirée'),
--         id_employe, id_zone — CHECK(date_fin >= date_debut)
-- NB : pas de statut 'révoquée' dans le schéma
-- ============================================

INSERT INTO AUTORISATION_ACCES (date_debut_validite, date_fin_validite, statut_autorisation, id_employe, id_zone)
SELECT 
    date_deb,
    DATE_ADD(date_deb, INTERVAL 
        CASE 
            WHEN (e.id_employe + z.id_zone) % 10 < 8 THEN 180 + FLOOR(RAND() * 545)  -- 80% longues
            ELSE 30 + FLOOR(RAND() * 180)                                             -- 20% courtes
        END DAY) AS date_fin_validite,
    CASE 
        WHEN (e.id_employe + z.id_zone) % 10 < 8 THEN 'active'
        ELSE 'expirée'
    END AS statut_autorisation,
    e.id_employe,
    z.id_zone
FROM EMPLOYE e
CROSS JOIN ZONE_SECURITE z
CROSS JOIN (
    SELECT DATE_SUB(CURDATE(), INTERVAL FLOOR(1 + RAND() * 365) DAY) AS date_deb
) dates
WHERE e.statut = 'actif'
    AND (
        (e.fonction IN ('Agent de piste', 'Technicien maintenance', 'Mécanicien') AND z.type_zone = 'piste')
        OR (e.fonction IN ('Agent d''escale', 'Agent d''enregistrement', 'Superviseur') AND z.type_zone IN ('embarquement', 'publique'))
        OR (e.fonction IN ('Agent de sûreté', 'Agent douanier') AND z.niveau_securite >= 3)
        OR (e.fonction IN ('Coordinateur fret', 'Bagagiste') AND z.type_zone = 'fret')
        OR (e.fonction = 'Responsable terminal')
    )
ORDER BY RAND()
LIMIT 200;

-- ============================================
-- FIN PARTIE 3
-- ============================================

SET FOREIGN_KEY_CHECKS = 1;

SELECT 'Partie 3 - Données insérées avec succès !' AS Message;
SELECT 
    'BILLET' AS Table_Name, COUNT(*) AS Count FROM BILLET
UNION ALL SELECT 'BAGAGE', COUNT(*) FROM BAGAGE
UNION ALL SELECT 'COLIS_FRET', COUNT(*) FROM COLIS_FRET
UNION ALL SELECT 'RETARD_ANNULATION', COUNT(*) FROM RETARD_ANNULATION
UNION ALL SELECT 'SERVICE_AU_SOL', COUNT(*) FROM SERVICE_AU_SOL
UNION ALL SELECT 'AFFECTATION_TERMINAL', COUNT(*) FROM AFFECTATION_TERMINAL
UNION ALL SELECT 'AUTORISATION_ACCES', COUNT(*) FROM AUTORISATION_ACCES;
