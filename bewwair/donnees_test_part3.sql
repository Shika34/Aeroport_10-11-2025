-- ============================================
-- JEU DE DONNÉES TEST - PARTIE 3
-- BILLETS, BAGAGES, COLIS, RETARDS, SERVICES
-- Date : 5 novembre 2025
-- ============================================

USE aeroport_gestion;

SET FOREIGN_KEY_CHECKS = 0;

-- ============================================
-- 13. BILLETS (250 billets - 1 par réservation)
-- ============================================

-- Les billets sont créés automatiquement par le trigger trg_after_insert_reservation
-- Mais au cas où, on peut les créer manuellement :

INSERT INTO BILLET (numero_billet, numero_siege, classe, porte_embarquement, heure_embarquement, statut_billet, id_reservation)
SELECT 
    CONCAT('BIL', DATE_FORMAT(NOW(), '%Y'), LPAD(r.id_reservation, 6, '0')),
    CONCAT(
        CHAR(65 + FLOOR(RAND() * 26)),  -- Lettre A-Z
        LPAD(FLOOR(1 + RAND() * 50), 2, '0')  -- Numéro 01-50
    ),
    r.classe,
    (SELECT pe.numero_porte FROM VOL v 
     INNER JOIN PORTE_EMBARQUEMENT pe ON v.id_porte = pe.id_porte 
     WHERE v.id_vol = r.id_vol LIMIT 1),
    CASE 
        WHEN v.statut_vol IN ('embarquement', 'décollé', 'atterri') 
        THEN SEC_TO_TIME(TIME_TO_SEC(v.heure_depart_prevue) - 3600)  -- 1h avant
        ELSE NULL
    END,
    CASE 
        WHEN r.statut_reservation = 'annulée' THEN 'annulé'
        WHEN v.statut_vol = 'atterri' THEN 'utilisé'
        ELSE 'valide'
    END,
    r.id_reservation
FROM RESERVATION r
INNER JOIN VOL v ON r.id_vol = v.id_vol
WHERE r.statut_reservation != 'annulée'
ON DUPLICATE KEY UPDATE numero_billet = numero_billet;  -- Éviter les doublons

-- ============================================
-- 14. BAGAGES (400 bagages)
-- ============================================

-- Créer 1 à 3 bagages par réservation confirmée
INSERT INTO BAGAGE (numero_etiquette, poids_kg, type_bagage, statut_bagage, description, id_passager, id_vol)
SELECT 
    CONCAT('BAG', v.numero_vol, '-', LPAD(FLOOR(10000 + RAND() * 90000), 5, '0')),
    CASE 
        WHEN bagage_type = 'cabine' THEN ROUND(3 + RAND() * 7, 2)   -- Cabine: 3-10 kg
        ELSE ROUND(10 + RAND() * 22, 2)  -- Soute: 10-32 kg
    END,
    bagage_type,
    CASE 
        WHEN v.statut_vol = 'prévu' THEN 'enregistré'
        WHEN v.statut_vol = 'embarquement' THEN 'embarqué'
        WHEN v.statut_vol = 'atterri' THEN 
            CASE WHEN RAND() > 0.95 THEN 'perdu' ELSE 'livré' END
        WHEN v.statut_vol = 'décollé' THEN 'embarqué'
        ELSE 'enregistré'
    END,
    CASE FLOOR(1 + RAND() * 5)
        WHEN 1 THEN 'Valise rigide noire'
        WHEN 2 THEN 'Sac à dos bleu'
        WHEN 3 THEN 'Valise souple grise'
        WHEN 4 THEN 'Sac de voyage rouge'
        ELSE 'Valise cabine'
    END,
    r.id_passager,
    r.id_vol
FROM RESERVATION r
INNER JOIN VOL v ON r.id_vol = v.id_vol
CROSS JOIN (
    SELECT 'cabine' AS bagage_type
    UNION ALL SELECT 'soute'
    UNION ALL SELECT 'soute'
) bagage_types
WHERE r.statut_reservation = 'confirmée'
    AND v.type_vol IN ('passagers', 'mixte')
    AND RAND() > 0.2  -- 80% des passagers ont des bagages
LIMIT 400;

-- ============================================
-- 15. COLIS_FRET (150 colis)
-- ============================================

INSERT INTO COLIS_FRET (numero_colis, poids_kg, volume_m3, type_contenu, temperature_requise, 
                        valeur_declaree, statut_colis, description, id_expediteur, id_destinataire, id_vol)
SELECT 
    CONCAT('FRET', DATE_FORMAT(NOW(), '%Y%m'), '-', LPAD(FLOOR(10000 + RAND() * 90000), 5, '0')),
    ROUND(50 + RAND() * 5000, 2),  -- 50 kg à 5000 kg
    ROUND(0.5 + RAND() * 20, 3),   -- 0.5 m³ à 20 m³
    CASE FLOOR(1 + RAND() * 4)
        WHEN 1 THEN 'marchandise générale'
        WHEN 2 THEN 'matériel médical'
        WHEN 3 THEN 'denrées périssables'
        ELSE 'produits dangereux'
    END,
    CASE 
        WHEN FLOOR(1 + RAND() * 4) = 3 THEN ROUND(-20 + RAND() * 25, 1)  -- Périssables: -20°C à +5°C
        ELSE NULL
    END,
    ROUND(1000 + RAND() * 50000, 2),  -- Valeur: 1000€ à 50000€
    CASE 
        WHEN v.statut_vol = 'prévu' THEN 'en attente'
        WHEN v.statut_vol = 'embarquement' THEN 'chargé'
        WHEN v.statut_vol = 'décollé' THEN 'en transit'
        WHEN v.statut_vol = 'atterri' THEN 
            CASE WHEN RAND() > 0.9 THEN 'en transit' ELSE 'livré' END
        ELSE 'en attente'
    END,
    CASE FLOOR(1 + RAND() * 10)
        WHEN 1 THEN 'Palette de produits pharmaceutiques'
        WHEN 2 THEN 'Conteneur de pièces automobiles'
        WHEN 3 THEN 'Cartons de vêtements'
        WHEN 4 THEN 'Matériel électronique'
        WHEN 5 THEN 'Denrées alimentaires surgelées'
        WHEN 6 THEN 'Equipements médicaux'
        WHEN 7 THEN 'Produits chimiques (ADR)'
        WHEN 8 THEN 'Documents confidentiels'
        WHEN 9 THEN 'Pièces détachées avion'
        ELSE 'Marchandise générale diverses'
    END,
    (SELECT id_expediteur FROM EXPEDITEUR ORDER BY RAND() LIMIT 1),
    (SELECT id_destinataire FROM DESTINATAIRE ORDER BY RAND() LIMIT 1),
    v.id_vol
FROM VOL v
WHERE v.type_vol IN ('cargo', 'mixte')
    AND v.statut_vol != 'annulé'
ORDER BY RAND()
LIMIT 150;

-- ============================================
-- 16. RETARDS ET ANNULATIONS (100 incidents)
-- ============================================

INSERT INTO RETARD_ANNULATION (type_incident, duree_retard_minutes, raison, date_incident, description_detaillee, id_vol)
SELECT 
    CASE 
        WHEN RAND() > 0.3 THEN 'retard'
        ELSE 'annulation'
    END,
    CASE 
        WHEN RAND() > 0.3 THEN FLOOR(15 + RAND() * 300)  -- Retard: 15 à 315 minutes
        ELSE NULL
    END,
    CASE FLOOR(1 + RAND() * 4)
        WHEN 1 THEN 'météo'
        WHEN 2 THEN 'technique'
        WHEN 3 THEN 'opérationnel'
        ELSE 'autre'
    END,
    TIMESTAMP(v.date_depart, v.heure_depart_prevue),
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
    END,
    v.id_vol
FROM VOL v
WHERE v.statut_vol IN ('annulé') OR (v.statut_vol = 'décollé' AND RAND() > 0.6)
ORDER BY RAND()
LIMIT 100;

-- ============================================
-- 17. SERVICES AU SOL (200 services)
-- ============================================

INSERT INTO SERVICE_AU_SOL (type_service, date_service, heure_debut, heure_fin, statut_service, commentaires, id_avion, id_employe)
SELECT 
    CASE FLOOR(1 + RAND() * 5)
        WHEN 1 THEN 'maintenance'
        WHEN 2 THEN 'ravitaillement'
        WHEN 3 THEN 'nettoyage'
        WHEN 4 THEN 'chargement fret'
        ELSE 'déchargement fret'
    END,
    DATE_ADD(CURDATE(), INTERVAL FLOOR(-10 + RAND() * 40) DAY),  -- Entre -10 et +30 jours
    SEC_TO_TIME(heure_deb),
    SEC_TO_TIME(heure_deb + duree_service),
    CASE 
        WHEN RAND() > 0.3 THEN 'terminé'
        WHEN RAND() > 0.6 THEN 'en cours'
        WHEN RAND() > 0.8 THEN 'planifié'
        ELSE 'annulé'
    END,
    CASE FLOOR(1 + RAND() * 8)
        WHEN 1 THEN 'Service effectué dans les délais'
        WHEN 2 THEN 'Légère anomalie détectée et corrigée'
        WHEN 3 THEN 'Ravitaillement complet: 45000 litres'
        WHEN 4 THEN 'Nettoyage approfondi cabine et cockpit'
        WHEN 5 THEN 'Chargement de 15 tonnes de fret'
        WHEN 6 THEN 'Maintenance préventive moteur gauche'
        WHEN 7 THEN 'Remplacement pièce usagée détectée'
        ELSE 'Service standard sans incident'
    END,
    (SELECT id_avion FROM AVION ORDER BY RAND() LIMIT 1),
    (SELECT id_employe FROM EMPLOYE WHERE fonction IN ('Technicien maintenance', 'Agent de piste', 'Bagagiste', 'Agent de nettoyage') ORDER BY RAND() LIMIT 1)
FROM 
    (SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) t1,
    (SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) t2,
    (SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8) t3,
    (SELECT 
        FLOOR(21600 + RAND() * 36000) AS heure_deb,  -- Entre 6h et 16h
        FLOOR(3600 + RAND() * 10800) AS duree_service  -- Durée 1h à 4h
    ) calculs
LIMIT 200;

-- ============================================
-- 18. AFFECTATIONS TERMINAL (150 affectations)
-- ============================================

-- Créer une affectation unique par employé avec rotation des terminaux
INSERT INTO AFFECTATION_TERMINAL (id_employe, id_terminal, date_affectation, date_fin_affectation)
SELECT 
    e.id_employe,
    (@rnum := @rnum + 1) % 4 + 1 AS id_terminal,  -- Rotation 1,2,3,4,1,2,3,4...
    DATE_SUB(CURDATE(), INTERVAL FLOOR(1 + (e.id_employe * 7) % 730) DAY),
    CASE 
        WHEN (e.id_employe % 10) < 7 THEN NULL
        ELSE DATE_ADD(DATE_SUB(CURDATE(), INTERVAL FLOOR(1 + (e.id_employe * 7) % 730) DAY), INTERVAL FLOOR(180 + (e.id_employe * 11) % 365) DAY)
    END
FROM EMPLOYE e, (SELECT @rnum := -1) r
WHERE e.statut = 'actif'
ORDER BY e.id_employe
LIMIT 80;

-- ============================================
-- 19. AUTORISATIONS ACCÈS (200 autorisations)
-- ============================================

INSERT INTO AUTORISATION_ACCES (date_debut_validite, date_fin_validite, statut_autorisation, id_employe, id_zone)
SELECT 
    date_deb,
    CASE 
        WHEN (e.id_employe + z.id_zone) % 10 < 8 THEN DATE_ADD(date_deb, INTERVAL FLOOR(180 + RAND() * 545) DAY)  -- 80% actives
        ELSE DATE_ADD(date_deb, INTERVAL FLOOR(30 + RAND() * 180) DAY)  -- 20% expirées/révoquées
    END,
    CASE 
        WHEN (e.id_employe + z.id_zone) % 10 < 8 THEN 'active'
        WHEN (e.id_employe + z.id_zone) % 10 = 8 THEN 'expirée'
        ELSE 'révoquée'
    END,
    e.id_employe,
    z.id_zone
FROM EMPLOYE e
CROSS JOIN ZONE_SECURITE z
CROSS JOIN (
    SELECT DATE_SUB(CURDATE(), INTERVAL FLOOR(1 + RAND() * 365) DAY) AS date_deb
) dates
WHERE e.statut = 'actif'
    AND (
        (e.fonction IN ('Agent de piste', 'Technicien maintenance', 'Mécanicien') AND z.type_zone IN ('piste', 'maintenance'))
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
