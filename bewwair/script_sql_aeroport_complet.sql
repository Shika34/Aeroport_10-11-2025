-- ============================================
-- SCRIPT SQL COMPLET - GESTION AÉROPORT
-- Modèle Physique de Données (MPD)
-- Module 8 - TP Aéroport
-- Date : 4 novembre 2025
-- ============================================

-- Base de données
DROP DATABASE IF EXISTS aeroport_gestion;
CREATE DATABASE aeroport_gestion 
    DEFAULT CHARACTER SET utf8mb4 
    COLLATE utf8mb4_unicode_ci;

USE aeroport_gestion;

-- ============================================
-- PHASE 1 : TABLES INDÉPENDANTES (sans FK)
-- ============================================

-- Table TERMINAL
CREATE TABLE TERMINAL (
    id_terminal INT PRIMARY KEY AUTO_INCREMENT,
    numero_terminal VARCHAR(10) NOT NULL,
    nom_terminal VARCHAR(100) NOT NULL,
    type_terminal ENUM('international', 'national', 'low-cost', 'fret') NOT NULL,
    capacite_max INT UNSIGNED,
    
    UNIQUE KEY uk_numero_terminal (numero_terminal),
    INDEX idx_type (type_terminal)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table COMPAGNIE_AERIENNE
CREATE TABLE COMPAGNIE_AERIENNE (
    id_compagnie INT PRIMARY KEY AUTO_INCREMENT,
    nom_compagnie VARCHAR(100) NOT NULL,
    code_iata CHAR(2) NOT NULL,
    code_icao CHAR(4) NOT NULL,
    pays_origine VARCHAR(100),
    type_compagnie ENUM('régulière', 'low-cost', 'cargo') NOT NULL,
    
    UNIQUE KEY uk_code_iata (code_iata),
    UNIQUE KEY uk_code_icao (code_icao),
    INDEX idx_nom (nom_compagnie),
    INDEX idx_type (type_compagnie)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table PERSONNE (Entité Mère - Généralisation)
CREATE TABLE PERSONNE (
    id_personne INT PRIMARY KEY AUTO_INCREMENT,
    type_personne ENUM('passager', 'employe', 'expediteur', 'destinataire') NOT NULL,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100),
    email VARCHAR(255),
    telephone VARCHAR(20),
    adresse VARCHAR(255),
    ville VARCHAR(100),
    pays VARCHAR(100),
    date_creation DATETIME DEFAULT CURRENT_TIMESTAMP,
    date_modification DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_type (type_personne),
    INDEX idx_email (email),
    INDEX idx_nom_prenom (nom, prenom)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- PHASE 2 : SPÉCIALISATIONS DE PERSONNE
-- ============================================

-- Table PASSAGER (Spécialisation de PERSONNE)
CREATE TABLE PASSAGER (
    id_passager INT PRIMARY KEY,
    numero_passeport VARCHAR(20) UNIQUE NOT NULL,
    date_expiration_passeport DATE NOT NULL,
    nationalite VARCHAR(50) NOT NULL,
    date_naissance DATE NOT NULL,
    
    CONSTRAINT fk_passager_personne 
        FOREIGN KEY (id_passager) REFERENCES PERSONNE(id_personne) 
        ON DELETE CASCADE ON UPDATE CASCADE,
    
    INDEX idx_passeport (numero_passeport),
    INDEX idx_nationalite (nationalite),
    
    -- Note: Contraintes CHECK avec CURDATE() retirées (non supportées en MySQL 8.0)
    -- À valider au niveau application ou via TRIGGER
    CONSTRAINT chk_date_naissance 
        CHECK (date_naissance >= '1900-01-01' AND date_naissance <= '2025-12-31')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table EMPLOYE (Spécialisation de PERSONNE)
CREATE TABLE EMPLOYE (
    id_employe INT PRIMARY KEY,
    matricule VARCHAR(20) UNIQUE NOT NULL,
    fonction VARCHAR(50) NOT NULL,
    date_embauche DATE NOT NULL,
    statut ENUM('actif', 'congé', 'inactif') DEFAULT 'actif',
    
    CONSTRAINT fk_employe_personne 
        FOREIGN KEY (id_employe) REFERENCES PERSONNE(id_personne) 
        ON DELETE CASCADE ON UPDATE CASCADE,
    
    INDEX idx_matricule (matricule),
    INDEX idx_fonction (fonction),
    INDEX idx_statut (statut)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table EXPEDITEUR (Spécialisation de PERSONNE)
CREATE TABLE EXPEDITEUR (
    id_expediteur INT PRIMARY KEY,
    type_expediteur ENUM('entreprise', 'particulier') NOT NULL,
    numero_siret VARCHAR(14),
    code_client VARCHAR(20),
    
    CONSTRAINT fk_expediteur_personne 
        FOREIGN KEY (id_expediteur) REFERENCES PERSONNE(id_personne) 
        ON DELETE CASCADE ON UPDATE CASCADE,
    
    INDEX idx_type_exp (type_expediteur),
    INDEX idx_siret (numero_siret),
    
    CONSTRAINT chk_siret_entreprise 
        CHECK (type_expediteur != 'entreprise' OR numero_siret IS NOT NULL)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table DESTINATAIRE (Spécialisation de PERSONNE)
CREATE TABLE DESTINATAIRE (
    id_destinataire INT PRIMARY KEY,
    type_destinataire ENUM('entreprise', 'particulier') NOT NULL,
    numero_siret VARCHAR(14),
    code_client VARCHAR(20),
    
    CONSTRAINT fk_destinataire_personne 
        FOREIGN KEY (id_destinataire) REFERENCES PERSONNE(id_personne) 
        ON DELETE CASCADE ON UPDATE CASCADE,
    
    INDEX idx_type_dest (type_destinataire),
    INDEX idx_siret (numero_siret),
    
    CONSTRAINT chk_siret_entreprise_dest 
        CHECK (type_destinataire != 'entreprise' OR numero_siret IS NOT NULL)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- PHASE 3 : TABLES AVEC UNE FK
-- ============================================

-- Table PORTE_EMBARQUEMENT
CREATE TABLE PORTE_EMBARQUEMENT (
    id_porte INT PRIMARY KEY AUTO_INCREMENT,
    numero_porte VARCHAR(10) NOT NULL,
    type_porte ENUM('embarquement passagers', 'zone chargement fret') NOT NULL,
    statut ENUM('disponible', 'occupée', 'maintenance') DEFAULT 'disponible',
    id_terminal INT NOT NULL,
    
    CONSTRAINT fk_porte_terminal 
        FOREIGN KEY (id_terminal) REFERENCES TERMINAL(id_terminal) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
    UNIQUE KEY uk_numero_porte (numero_porte),
    INDEX idx_terminal (id_terminal),
    INDEX idx_statut (statut)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table ZONE_SECURITE
CREATE TABLE ZONE_SECURITE (
    id_zone INT PRIMARY KEY AUTO_INCREMENT,
    nom_zone VARCHAR(100) NOT NULL,
    niveau_securite TINYINT UNSIGNED NOT NULL,
    type_zone ENUM('publique', 'embarquement', 'fret', 'maintenance', 'piste') NOT NULL,
    description TEXT,
    id_terminal INT NOT NULL,
    
    CONSTRAINT fk_zone_terminal 
        FOREIGN KEY (id_terminal) REFERENCES TERMINAL(id_terminal) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
    INDEX idx_terminal (id_terminal),
    INDEX idx_niveau (niveau_securite),
    
    CONSTRAINT chk_niveau_securite 
        CHECK (niveau_securite BETWEEN 1 AND 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table AVION
CREATE TABLE AVION (
    id_avion INT PRIMARY KEY AUTO_INCREMENT,
    immatriculation VARCHAR(20) UNIQUE NOT NULL,
    modele VARCHAR(50) NOT NULL,
    constructeur VARCHAR(50),
    annee_fabrication SMALLINT UNSIGNED,
    capacite_passagers SMALLINT UNSIGNED,
    capacite_cargo_kg INT UNSIGNED,
    type_avion ENUM('passagers', 'cargo', 'mixte') NOT NULL,
    statut ENUM('en service', 'maintenance', 'hors service') DEFAULT 'en service',
    id_compagnie INT NOT NULL,
    
    CONSTRAINT fk_avion_compagnie 
        FOREIGN KEY (id_compagnie) REFERENCES COMPAGNIE_AERIENNE(id_compagnie) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
    INDEX idx_immatriculation (immatriculation),
    INDEX idx_compagnie (id_compagnie),
    INDEX idx_statut (statut),
    
    -- Note: Contrainte CHECK avec YEAR(CURDATE()) retirée (non supportée)
    CONSTRAINT chk_annee_fabrication 
        CHECK (annee_fabrication IS NULL OR 
               (annee_fabrication BETWEEN 1900 AND 2030))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- PHASE 4 : TABLES AVEC PLUSIEURS FK
-- ============================================

-- Table VOL
CREATE TABLE VOL (
    id_vol INT PRIMARY KEY AUTO_INCREMENT,
    numero_vol VARCHAR(20) UNIQUE NOT NULL,
    date_depart DATE NOT NULL,
    heure_depart_prevue TIME NOT NULL,
    heure_depart_reelle TIME,
    date_arrivee DATE NOT NULL,
    heure_arrivee_prevue TIME NOT NULL,
    heure_arrivee_reelle TIME,
    aeroport_origine VARCHAR(100) NOT NULL,
    aeroport_destination VARCHAR(100) NOT NULL,
    type_vol ENUM('passagers', 'cargo', 'mixte') NOT NULL,
    statut_vol ENUM('prévu', 'embarquement', 'décollé', 'atterri', 'annulé') DEFAULT 'prévu',
    duree_prevue TIME,
    id_avion INT NOT NULL,
    id_compagnie INT NOT NULL,
    id_terminal INT NOT NULL,
    id_porte INT,
    
    CONSTRAINT fk_vol_avion 
        FOREIGN KEY (id_avion) REFERENCES AVION(id_avion) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
    CONSTRAINT fk_vol_compagnie 
        FOREIGN KEY (id_compagnie) REFERENCES COMPAGNIE_AERIENNE(id_compagnie) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
    CONSTRAINT fk_vol_terminal 
        FOREIGN KEY (id_terminal) REFERENCES TERMINAL(id_terminal) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
    CONSTRAINT fk_vol_porte 
        FOREIGN KEY (id_porte) REFERENCES PORTE_EMBARQUEMENT(id_porte) 
        ON DELETE SET NULL ON UPDATE CASCADE,
    
    INDEX idx_numero_vol (numero_vol),
    INDEX idx_date_depart (date_depart),
    INDEX idx_statut (statut_vol),
    INDEX idx_avion (id_avion),
    INDEX idx_compagnie (id_compagnie),
    INDEX idx_terminal (id_terminal),
    INDEX idx_porte (id_porte),
    
    CONSTRAINT chk_dates 
        CHECK (date_arrivee >= date_depart),
    
    CONSTRAINT chk_heures_prevues 
        CHECK (heure_arrivee_prevue > heure_depart_prevue),
    
    CONSTRAINT chk_aeroports_differents 
        CHECK (aeroport_origine != aeroport_destination)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table RESERVATION
CREATE TABLE RESERVATION (
    id_reservation INT PRIMARY KEY AUTO_INCREMENT,
    numero_reservation VARCHAR(20) UNIQUE NOT NULL,
    date_reservation DATE DEFAULT (CURRENT_DATE),
    statut_reservation ENUM('confirmée', 'annulée', 'en attente') DEFAULT 'en attente',
    classe ENUM('économique', 'affaires', 'première') NOT NULL DEFAULT 'économique',
    prix DECIMAL(8, 2) NOT NULL,
    id_passager INT NOT NULL,
    id_vol INT NOT NULL,
    
    CONSTRAINT fk_reservation_passager 
        FOREIGN KEY (id_passager) REFERENCES PASSAGER(id_passager) 
        ON DELETE CASCADE ON UPDATE CASCADE,
    
    CONSTRAINT fk_reservation_vol 
        FOREIGN KEY (id_vol) REFERENCES VOL(id_vol) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
    INDEX idx_numero_reservation (numero_reservation),
    INDEX idx_date_reservation (date_reservation),
    INDEX idx_statut (statut_reservation),
    INDEX idx_passager (id_passager),
    INDEX idx_vol (id_vol),
    
    CONSTRAINT chk_prix_positif 
        CHECK (prix >= 0),
    
    CONSTRAINT chk_prix_maximum 
        CHECK (prix <= 50000.00),
    
    CONSTRAINT uk_passager_vol UNIQUE (id_passager, id_vol)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table BILLET
CREATE TABLE BILLET (
    id_billet INT PRIMARY KEY AUTO_INCREMENT,
    numero_billet VARCHAR(20) UNIQUE NOT NULL,
    numero_siege VARCHAR(10),
    classe ENUM('économique', 'affaires', 'première') NOT NULL,
    porte_embarquement VARCHAR(10),
    heure_embarquement TIME,
    statut_billet ENUM('valide', 'utilisé', 'annulé') DEFAULT 'valide',
    id_reservation INT UNIQUE NOT NULL,
    
    CONSTRAINT fk_billet_reservation 
        FOREIGN KEY (id_reservation) REFERENCES RESERVATION(id_reservation) 
        ON DELETE CASCADE ON UPDATE CASCADE,
    
    INDEX idx_numero_billet (numero_billet),
    INDEX idx_statut (statut_billet),
    INDEX idx_reservation (id_reservation)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table BAGAGE
CREATE TABLE BAGAGE (
    id_bagage INT PRIMARY KEY AUTO_INCREMENT,
    numero_etiquette VARCHAR(20) UNIQUE NOT NULL,
    poids_kg DECIMAL(5, 2) NOT NULL,
    type_bagage ENUM('cabine', 'soute') NOT NULL,
    statut_bagage ENUM('enregistré', 'embarqué', 'livré', 'perdu') DEFAULT 'enregistré',
    description VARCHAR(255),
    id_passager INT NOT NULL,
    id_vol INT NOT NULL,
    
    CONSTRAINT fk_bagage_passager 
        FOREIGN KEY (id_passager) REFERENCES PASSAGER(id_passager) 
        ON DELETE CASCADE ON UPDATE CASCADE,
    
    CONSTRAINT fk_bagage_vol 
        FOREIGN KEY (id_vol) REFERENCES VOL(id_vol) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
    INDEX idx_numero_etiquette (numero_etiquette),
    INDEX idx_statut (statut_bagage),
    INDEX idx_passager (id_passager),
    INDEX idx_vol (id_vol),
    
    CONSTRAINT chk_poids_positif 
        CHECK (poids_kg > 0),
    
    CONSTRAINT chk_poids_cabine 
        CHECK (type_bagage != 'cabine' OR poids_kg <= 10.00),
    
    CONSTRAINT chk_poids_soute 
        CHECK (type_bagage != 'soute' OR poids_kg <= 32.00)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table COLIS_FRET
CREATE TABLE COLIS_FRET (
    id_colis INT PRIMARY KEY AUTO_INCREMENT,
    numero_colis VARCHAR(20) UNIQUE NOT NULL,
    poids_kg DECIMAL(8, 2) NOT NULL,
    volume_m3 DECIMAL(6, 3) NOT NULL,
    type_contenu ENUM('marchandise générale', 'matériel médical', 
                      'denrées périssables', 'produits dangereux') NOT NULL,
    temperature_requise DECIMAL(4, 1),
    valeur_declaree DECIMAL(12, 2),
    statut_colis ENUM('en attente', 'chargé', 'en transit', 'livré') DEFAULT 'en attente',
    description TEXT,
    date_creation DATETIME DEFAULT CURRENT_TIMESTAMP,
    date_modification DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    id_expediteur INT NOT NULL,
    id_destinataire INT NOT NULL,
    id_vol INT NOT NULL,
    
    CONSTRAINT fk_colis_expediteur 
        FOREIGN KEY (id_expediteur) REFERENCES EXPEDITEUR(id_expediteur) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
    CONSTRAINT fk_colis_destinataire 
        FOREIGN KEY (id_destinataire) REFERENCES DESTINATAIRE(id_destinataire) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
    CONSTRAINT fk_colis_vol 
        FOREIGN KEY (id_vol) REFERENCES VOL(id_vol) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
    INDEX idx_numero_colis (numero_colis),
    INDEX idx_statut (statut_colis),
    INDEX idx_type_contenu (type_contenu),
    INDEX idx_expediteur (id_expediteur),
    INDEX idx_destinataire (id_destinataire),
    INDEX idx_vol (id_vol),
    
    CONSTRAINT chk_poids_positif_colis 
        CHECK (poids_kg > 0),
    
    CONSTRAINT chk_volume_positif 
        CHECK (volume_m3 > 0),
    
    CONSTRAINT chk_poids_maximum_colis 
        CHECK (poids_kg <= 100000.00),
    
    CONSTRAINT chk_valeur_positive 
        CHECK (valeur_declaree IS NULL OR valeur_declaree >= 0),
    
    CONSTRAINT chk_temperature_realiste 
        CHECK (temperature_requise IS NULL OR 
               (temperature_requise >= -80.0 AND temperature_requise <= 100.0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table RETARD_ANNULATION
CREATE TABLE RETARD_ANNULATION (
    id_incident INT PRIMARY KEY AUTO_INCREMENT,
    type_incident ENUM('retard', 'annulation') NOT NULL,
    duree_retard_minutes SMALLINT,
    raison ENUM('météo', 'technique', 'opérationnel', 'autre') NOT NULL,
    date_incident DATETIME NOT NULL,
    description_detaillee TEXT,
    id_vol INT NOT NULL,
    
    CONSTRAINT fk_incident_vol 
        FOREIGN KEY (id_vol) REFERENCES VOL(id_vol) 
        ON DELETE CASCADE ON UPDATE CASCADE,
    
    INDEX idx_type (type_incident),
    INDEX idx_date (date_incident),
    INDEX idx_vol (id_vol),
    
    CONSTRAINT chk_duree_retard 
        CHECK (type_incident != 'retard' OR duree_retard_minutes > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table SERVICE_AU_SOL
CREATE TABLE SERVICE_AU_SOL (
    id_service INT PRIMARY KEY AUTO_INCREMENT,
    type_service ENUM('maintenance', 'ravitaillement', 'nettoyage', 
                      'chargement fret', 'déchargement fret') NOT NULL,
    date_service DATE NOT NULL,
    heure_debut TIME NOT NULL,
    heure_fin TIME,
    statut_service ENUM('planifié', 'en cours', 'terminé', 'annulé') DEFAULT 'planifié',
    commentaires TEXT,
    id_avion INT NOT NULL,
    id_employe INT NOT NULL,
    
    CONSTRAINT fk_service_avion 
        FOREIGN KEY (id_avion) REFERENCES AVION(id_avion) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
    CONSTRAINT fk_service_employe 
        FOREIGN KEY (id_employe) REFERENCES EMPLOYE(id_employe) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
    INDEX idx_date (date_service),
    INDEX idx_type (type_service),
    INDEX idx_statut (statut_service),
    INDEX idx_avion (id_avion),
    INDEX idx_employe (id_employe),
    
    CONSTRAINT chk_heures_service 
        CHECK (heure_fin IS NULL OR heure_fin > heure_debut)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- PHASE 5 : TABLES ASSOCIATIVES (N:N)
-- ============================================

-- Table AFFECTATION_TERMINAL (Employé ↔ Terminal)
CREATE TABLE AFFECTATION_TERMINAL (
    id_employe INT NOT NULL,
    id_terminal INT NOT NULL,
    date_affectation DATE NOT NULL DEFAULT (CURRENT_DATE),
    date_fin_affectation DATE,
    
    PRIMARY KEY (id_employe, id_terminal),
    
    CONSTRAINT fk_affectation_employe 
        FOREIGN KEY (id_employe) REFERENCES EMPLOYE(id_employe) 
        ON DELETE CASCADE ON UPDATE CASCADE,
    
    CONSTRAINT fk_affectation_terminal 
        FOREIGN KEY (id_terminal) REFERENCES TERMINAL(id_terminal) 
        ON DELETE CASCADE ON UPDATE CASCADE,
    
    INDEX idx_employe (id_employe),
    INDEX idx_terminal (id_terminal),
    INDEX idx_date_affectation (date_affectation),
    
    CONSTRAINT chk_dates_affectation 
        CHECK (date_fin_affectation IS NULL OR 
               date_fin_affectation >= date_affectation)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table AUTORISATION_ACCES (Employé ↔ Zone Sécurité)
CREATE TABLE AUTORISATION_ACCES (
    id_autorisation INT PRIMARY KEY AUTO_INCREMENT,
    date_debut_validite DATE NOT NULL,
    date_fin_validite DATE,
    statut_autorisation ENUM('active', 'expirée', 'révoquée') DEFAULT 'active',
    id_employe INT NOT NULL,
    id_zone INT NOT NULL,
    
    CONSTRAINT fk_autorisation_employe 
        FOREIGN KEY (id_employe) REFERENCES EMPLOYE(id_employe) 
        ON DELETE CASCADE ON UPDATE CASCADE,
    
    CONSTRAINT fk_autorisation_zone 
        FOREIGN KEY (id_zone) REFERENCES ZONE_SECURITE(id_zone) 
        ON DELETE CASCADE ON UPDATE CASCADE,
    
    INDEX idx_employe (id_employe),
    INDEX idx_zone (id_zone),
    INDEX idx_statut (statut_autorisation),
    
    UNIQUE KEY uk_employe_zone (id_employe, id_zone),
    
    CONSTRAINT chk_dates_validite 
        CHECK (date_fin_validite IS NULL OR 
               date_fin_validite >= date_debut_validite)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- VUES UTILES
-- ============================================

-- Vue : Tous les passagers avec leurs informations complètes
CREATE OR REPLACE VIEW V_PASSAGERS AS
SELECT 
    p.id_personne AS id_passager,
    p.nom,
    p.prenom,
    p.email,
    p.telephone,
    pass.numero_passeport,
    pass.date_expiration_passeport,
    pass.nationalite,
    pass.date_naissance,
    TIMESTAMPDIFF(YEAR, pass.date_naissance, CURDATE()) AS age
FROM PERSONNE p
INNER JOIN PASSAGER pass ON p.id_personne = pass.id_passager
WHERE p.type_personne = 'passager';

-- Vue : Tous les employés avec leurs informations complètes
CREATE OR REPLACE VIEW V_EMPLOYES AS
SELECT 
    p.id_personne AS id_employe,
    p.nom,
    p.prenom,
    p.email,
    p.telephone,
    e.matricule,
    e.fonction,
    e.date_embauche,
    e.statut,
    TIMESTAMPDIFF(YEAR, e.date_embauche, CURDATE()) AS anciennete_annees
FROM PERSONNE p
INNER JOIN EMPLOYE e ON p.id_personne = e.id_employe
WHERE p.type_personne = 'employe';

-- Vue : Vols du jour avec détails
CREATE OR REPLACE VIEW V_VOLS_DU_JOUR AS
SELECT 
    v.id_vol,
    v.numero_vol,
    v.date_depart,
    v.heure_depart_prevue,
    v.heure_depart_reelle,
    v.aeroport_origine,
    v.aeroport_destination,
    v.statut_vol,
    c.nom_compagnie,
    c.code_iata,
    a.immatriculation,
    a.modele AS modele_avion,
    t.nom_terminal,
    t.type_terminal,
    p.numero_porte
FROM VOL v
INNER JOIN COMPAGNIE_AERIENNE c ON v.id_compagnie = c.id_compagnie
INNER JOIN AVION a ON v.id_avion = a.id_avion
INNER JOIN TERMINAL t ON v.id_terminal = t.id_terminal
LEFT JOIN PORTE_EMBARQUEMENT p ON v.id_porte = p.id_porte
WHERE v.date_depart = CURDATE();

-- Vue : Réservations avec détails passagers et vols
CREATE OR REPLACE VIEW V_RESERVATIONS_DETAILLEES AS
SELECT 
    r.id_reservation,
    r.numero_reservation,
    r.date_reservation,
    r.statut_reservation,
    r.classe,
    r.prix,
    p.nom AS passager_nom,
    p.prenom AS passager_prenom,
    pass.numero_passeport,
    v.numero_vol,
    v.date_depart,
    v.heure_depart_prevue,
    v.aeroport_origine,
    v.aeroport_destination,
    c.nom_compagnie
FROM RESERVATION r
INNER JOIN PASSAGER pass ON r.id_passager = pass.id_passager
INNER JOIN PERSONNE p ON pass.id_passager = p.id_personne
INNER JOIN VOL v ON r.id_vol = v.id_vol
INNER JOIN COMPAGNIE_AERIENNE c ON v.id_compagnie = c.id_compagnie;

-- ============================================
-- PROCÉDURES STOCKÉES UTILES
-- ============================================

DELIMITER $$

-- Procédure : Créer un nouveau passager
CREATE PROCEDURE sp_creer_passager(
    IN p_nom VARCHAR(100),
    IN p_prenom VARCHAR(100),
    IN p_email VARCHAR(255),
    IN p_telephone VARCHAR(20),
    IN p_numero_passeport VARCHAR(20),
    IN p_date_expiration DATE,
    IN p_nationalite VARCHAR(50),
    IN p_date_naissance DATE,
    OUT p_id_passager INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Erreur lors de la création du passager';
    END;
    
    START TRANSACTION;
    
    -- Créer la personne
    INSERT INTO PERSONNE (type_personne, nom, prenom, email, telephone)
    VALUES ('passager', p_nom, p_prenom, p_email, p_telephone);
    
    SET p_id_passager = LAST_INSERT_ID();
    
    -- Créer le passager
    INSERT INTO PASSAGER (id_passager, numero_passeport, date_expiration_passeport, 
                         nationalite, date_naissance)
    VALUES (p_id_passager, p_numero_passeport, p_date_expiration, 
            p_nationalite, p_date_naissance);
    
    COMMIT;
END$$

-- Procédure : Créer un employé
CREATE PROCEDURE sp_creer_employe(
    IN p_nom VARCHAR(100),
    IN p_prenom VARCHAR(100),
    IN p_email VARCHAR(255),
    IN p_telephone VARCHAR(20),
    IN p_matricule VARCHAR(20),
    IN p_fonction VARCHAR(50),
    IN p_date_embauche DATE,
    OUT p_id_employe INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Erreur lors de la création de l''employé';
    END;
    
    START TRANSACTION;
    
    -- Créer la personne
    INSERT INTO PERSONNE (type_personne, nom, prenom, email, telephone)
    VALUES ('employe', p_nom, p_prenom, p_email, p_telephone);
    
    SET p_id_employe = LAST_INSERT_ID();
    
    -- Créer l'employéwebdb
    INSERT INTO EMPLOYE (id_employe, matricule, fonction, date_embauche)
    VALUES (p_id_employe, p_matricule, p_fonction, p_date_embauche);
    
    COMMIT;
END$$

-- Procédure : Créer une réservation
CREATE PROCEDURE sp_creer_reservation(
    IN p_id_passager INT,
    IN p_id_vol INT,
    IN p_classe VARCHAR(20),
    IN p_prix DECIMAL(8,2),
    OUT p_id_reservation INT,
    OUT p_numero_reservation VARCHAR(20)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Erreur lors de la création de la réservation';
    END;
    
    START TRANSACTION;
    
    -- Générer un numéro de réservation unique
    SET p_numero_reservation = CONCAT('RES', LPAD(FLOOR(RAND() * 1000000), 6, '0'));
    
    -- Créer la réservation
    INSERT INTO RESERVATION (numero_reservation, date_reservation, classe, prix, 
                            id_passager, id_vol)
    VALUES (p_numero_reservation, CURDATE(), p_classe, p_prix, 
            p_id_passager, p_id_vol);
    
    SET p_id_reservation = LAST_INSERT_ID();
    
    COMMIT;
END$$

DELIMITER ;

-- ============================================
-- TRIGGERS
-- ============================================

DELIMITER $$

-- Trigger : Vérifier la cohérence du type_personne pour PASSAGER
CREATE TRIGGER trg_before_insert_passager
BEFORE INSERT ON PASSAGER
FOR EACH ROW
BEGIN
    DECLARE v_type VARCHAR(20);
    
    SELECT type_personne INTO v_type
    FROM PERSONNE
    WHERE id_personne = NEW.id_passager;
    
    IF v_type != 'passager' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La personne doit être de type passager';
    END IF;
END$$

-- Trigger : Vérifier la cohérence du type_personne pour EMPLOYE
CREATE TRIGGER trg_before_insert_employe
BEFORE INSERT ON EMPLOYE
FOR EACH ROW
BEGIN
    DECLARE v_type VARCHAR(20);
    
    SELECT type_personne INTO v_type
    FROM PERSONNE
    WHERE id_personne = NEW.id_employe;
    
    IF v_type != 'employe' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La personne doit être de type employe';
    END IF;
END$$

-- Trigger : Créer automatiquement un billet lors d'une réservation
CREATE TRIGGER trg_after_insert_reservation
AFTER INSERT ON RESERVATION
FOR EACH ROW
BEGIN
    DECLARE v_numero_billet VARCHAR(20);
    
    -- Générer un numéro de billet unique
    SET v_numero_billet = CONCAT('BIL', LPAD(FLOOR(RAND() * 1000000), 6, '0'));
    
    -- Créer le billet
    INSERT INTO BILLET (numero_billet, classe, statut_billet, id_reservation)
    VALUES (v_numero_billet, NEW.classe, 'valide', NEW.id_reservation);
END$$

DELIMITER ;

-- ============================================
-- DONNÉES DE TEST (EXEMPLES)
-- ============================================

-- Insertion de terminaux
INSERT INTO TERMINAL (numero_terminal, nom_terminal, type_terminal, capacite_max) VALUES
('T1', 'Terminal 1 - International', 'international', 10000),
('T2', 'Terminal 2 - National', 'national', 8000),
('T3', 'Terminal 3 - Low-Cost', 'low-cost', 6000),
('T4', 'Terminal 4 - Fret', 'fret', 5000);

-- Insertion de compagnies aériennes
INSERT INTO COMPAGNIE_AERIENNE (nom_compagnie, code_iata, code_icao, pays_origine, type_compagnie) VALUES
('Air France', 'AF', 'AFRF', 'France', 'régulière'),
('EasyJet', 'U2', 'EJEA', 'Royaume-Uni', 'low-cost'),
('Lufthansa Cargo', 'LH', 'DLHC', 'Allemagne', 'cargo'),
('British Airways', 'BA', 'BAAW', 'Royaume-Uni', 'régulière');

-- Insertion de portes d'embarquement
INSERT INTO PORTE_EMBARQUEMENT (numero_porte, type_porte, statut, id_terminal) VALUES
('A01', 'embarquement passagers', 'disponible', 1),
('A02', 'embarquement passagers', 'disponible', 1),
('B01', 'embarquement passagers', 'disponible', 2),
('B02', 'embarquement passagers', 'disponible', 2),
('C01', 'embarquement passagers', 'disponible', 3),
('F01', 'zone chargement fret', 'disponible', 4);

-- Insertion de zones de sécurité
INSERT INTO ZONE_SECURITE (nom_zone, niveau_securite, type_zone, id_terminal) VALUES
('Zone Publique T1', 1, 'publique', 1),
('Zone Embarquement T1', 3, 'embarquement', 1),
('Zone Fret T4', 4, 'fret', 4),
('Zone Piste', 5, 'piste', 1);

-- Insertion d'avions
INSERT INTO AVION (immatriculation, modele, constructeur, annee_fabrication, 
                   capacite_passagers, capacite_cargo_kg, type_avion, id_compagnie) VALUES
('F-HPJA', 'A380-800', 'Airbus', 2015, 516, 0, 'passagers', 1),
('G-EZBA', 'A320-200', 'Airbus', 2018, 186, 0, 'passagers', 2),
('D-ALCC', 'MD-11F', 'McDonnell Douglas', 2010, 0, 90000, 'cargo', 3),
('G-EUUA', 'A320-232', 'Airbus', 2019, 180, 0, 'passagers', 4);

-- Insertion de personnes (passagers)
INSERT INTO PERSONNE (type_personne, nom, prenom, email, telephone) VALUES
('passager', 'Dupont', 'Jean', 'jean.dupont@email.com', '+33612345678'),
('passager', 'Martin', 'Sophie', 'sophie.martin@email.com', '+33698765432'),
('passager', 'Bernard', 'Pierre', 'pierre.bernard@email.com', '+33623456789');

-- Insertion de passagers
INSERT INTO PASSAGER (id_passager, numero_passeport, date_expiration_passeport, nationalite, date_naissance) VALUES
(1, 'FR123456', '2030-12-31', 'Française', '1985-06-15'),
(2, 'FR789012', '2028-06-30', 'Française', '1990-03-20'),
(3, 'FR345678', '2029-09-15', 'Française', '1978-11-05');

-- Insertion de vols
INSERT INTO VOL (numero_vol, date_depart, heure_depart_prevue, date_arrivee, 
                heure_arrivee_prevue, aeroport_origine, aeroport_destination, 
                type_vol, id_avion, id_compagnie, id_terminal, id_porte) VALUES
('AF1234', '2025-11-10', '10:30:00', '2025-11-10', '12:45:00', 
 'Paris CDG', 'Londres Heathrow', 'passagers', 1, 1, 1, 1),
('U23456', '2025-11-10', '14:00:00', '2025-11-10', '15:30:00', 
 'Paris CDG', 'Nice', 'passagers', 2, 2, 3, 5),
('LH9876', '2025-11-11', '08:00:00', '2025-11-11', '11:00:00', 
 'Paris CDG', 'Frankfurt', 'cargo', 3, 3, 4, 6);

-- Insertion de réservations
INSERT INTO RESERVATION (numero_reservation, date_reservation, classe, prix, id_passager, id_vol) VALUES
('RES001234', '2025-11-01', 'économique', 150.00, 1, 1),
('RES002345', '2025-11-02', 'économique', 89.99, 2, 2),
('RES003456', '2025-11-03', 'affaires', 450.00, 3, 1);

-- ============================================
-- FIN DU SCRIPT
-- ============================================

-- Afficher un message de succès
SELECT 'Base de données créée avec succès !' AS Message;
SELECT COUNT(*) AS NombreTables FROM information_schema.tables 
WHERE table_schema = 'aeroport_gestion' AND table_type = 'BASE TABLE';
