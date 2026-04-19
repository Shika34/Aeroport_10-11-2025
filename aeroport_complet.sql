-- ========================================
-- PHASE 1 : Tables indépendantes (sans FK)
-- ========================================

CREATE TABLE TERMINAL (
  id_terminal INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
  nom VARCHAR(100) NOT NULL UNIQUE,
  capacite_max INT,
  type_terminal ENUM('international','national','low-cost')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE COMPAGNIE_AERIENNE (
  id_compagnie INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
  nom VARCHAR(100) NOT NULL,
  code_iata CHAR(2) UNIQUE,
  code_icao CHAR(3) UNIQUE,
  pays_origine VARCHAR(50),
  type_compagnie ENUM('traditionnelle','low-cost','cargo'),
  statut_actif BOOLEAN DEFAULT TRUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE PERSONNE (
  id_personne INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
  nom VARCHAR(100) NOT NULL,
  prenom VARCHAR(100) NOT NULL,
  date_naissance DATE,
  adresse VARCHAR(255),
  telephone VARCHAR(20),
  email VARCHAR(100),
  type_personne ENUM('passager','employe','expediteur','destinataire') NOT NULL,

  -- Horodatages automatiques
  date_creation DATETIME DEFAULT CURRENT_TIMESTAMP,
  date_modification DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  -- Index pour améliorer les performances
  INDEX idx_type (type_personne),
  INDEX idx_email (email),
  INDEX idx_nom_prenom (nom, prenom),

  -- Contrainte sur l'email (format basique)
  CONSTRAINT chk_email_format CHECK (email LIKE '%@%.%')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- PHASE 2 : Spécialisations de PERSONNE
-- ========================================

CREATE TABLE PASSAGER (
  id_passager INT NOT NULL PRIMARY KEY,
  numero_passeport VARCHAR(20) NOT NULL UNIQUE,
  date_expiration_passeport DATE NOT NULL,
  nationalite VARCHAR(50) NOT NULL,
  date_naissance DATE NOT NULL,

  -- Contraintes de clés étrangères
  FOREIGN KEY (id_passager) REFERENCES PERSONNE(id_personne)
      ON DELETE CASCADE
      ON UPDATE CASCADE,
  -- Index pour les recherches fréquentes
  INDEX idx_passeport (numero_passeport),
  INDEX idx_nationalite (nationalite),

  -- Contraintes métier
  -- CONSTRAINT chk_passeport_valide
  --   CHECK (date_expiration_passeport > (CURRENT_DATE)),
  -- CONSTRAINT chk_age_majeur
  --   CHECK (TIMESTAMPDIFF(YEAR, date_naissance, (CURRENT_DATE)) >= 0),
  -- CONSTRAINT chk_date_naissance_realiste
  --   CHECK (date_naissance >= '1900-01-01'
  --     AND date_naissance <= (CURRENT_DATE))
  -- Note: Contraintes CHECK avec CURDATE() retirées (non supportées en MySQL 8.0)
    -- À valider au niveau application ou via TRIGGER
    CONSTRAINT chk_date_naissance 
        CHECK (date_naissance >= '1900-01-01' AND date_naissance <= '2025-12-31')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → PERSONNE

CREATE TABLE EMPLOYE (
  id_employe INT PRIMARY KEY NOT NULL,
  matricule VARCHAR(20) NOT NULL UNIQUE,
  fonction VARCHAR(100) NOT NULL,
  date_embauche DATE NOT NULL,
  statut ENUM('actif','congé','inactif') DEFAULT 'actif',

  -- Contraintes de clés étrangères
  FOREIGN KEY (id_employe) REFERENCES PERSONNE(id_personne)
      ON DELETE CASCADE
      ON UPDATE CASCADE,

  -- Index pour les recherches fréquentes
  INDEX idx_matricule (matricule),
  INDEX idx_fonction (fonction),
  INDEX idx_statut (statut)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → PERSONNE

CREATE TABLE EXPEDITEUR (
  id_expediteur INT PRIMARY KEY NOT NULL,
  type_expediteur ENUM('entreprise'),
  numero_siret VARCHAR(14),
  code_client VARCHAR(20) UNIQUE,

  -- Contraintes de clés étrangères
  FOREIGN KEY (id_expediteur) REFERENCES PERSONNE(id_personne)
      ON DELETE CASCADE
      ON UPDATE CASCADE,

  -- Index pour les recherches fréquentes
  INDEX idx_type_exp (type_expediteur),
  INDEX idx_siret (numero_siret),
    
    CONSTRAINT chk_siret_entreprise 
        CHECK (type_expediteur != 'entreprise' OR numero_siret IS NOT NULL)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → PERSONNE

CREATE TABLE DESTINATAIRE (
  id_destinataire INT PRIMARY KEY NOT NULL,
  type_destinataire ENUM('entreprise'),
  numero_siret VARCHAR(14),
  code_client VARCHAR(20) UNIQUE,

  -- Contraintes de clés étrangères
  FOREIGN KEY (id_destinataire) REFERENCES PERSONNE(id_personne)
      ON DELETE CASCADE
      ON UPDATE CASCADE,

  -- Index pour les recherches fréquentes
  INDEX idx_type_dest (type_destinataire),
  INDEX idx_siret (numero_siret),
    
  CONSTRAINT chk_siret_entreprise_dest 
      CHECK (type_destinataire != 'entreprise' OR numero_siret IS NOT NULL)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → PERSONNE

-- ========================================
-- PHASE 3 : Tables avec une FK
-- ========================================

CREATE TABLE PORTE_EMBARQUEMENT (
  id_porte INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
  numero_porte VARCHAR(10) NOT NULL UNIQUE,
  type_porte ENUM('contact','remote','cargo'),
  statut ENUM('disponible','occupée',  'maintenance') DEFAULT 'disponible',
  id_terminal INT NOT NULL,

  CONSTRAINT fk_porte_terminal 
        FOREIGN KEY (id_terminal) REFERENCES TERMINAL(id_terminal) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
  UNIQUE KEY uk_numero_porte (numero_porte),
  INDEX idx_terminal (id_terminal),
  INDEX idx_statut (statut)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;  -- FK → TERMINAL

CREATE TABLE ZONE_SECURITE (
  id_zone INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
  nom_zone VARCHAR(100) NOT NULL,
  niveau_securite TINYINT,
  type_zone ENUM('publique','embarquement','piste','fret') NOT NULL,
  description TEXT,
  id_terminal INT NOT NULL,

  CONSTRAINT fk_zone_terminal 
      FOREIGN KEY (id_terminal) REFERENCES TERMINAL(id_terminal) 
      ON DELETE RESTRICT ON UPDATE CASCADE,
    
    INDEX idx_terminal (id_terminal),
    INDEX idx_niveau (niveau_securite),
    
    CONSTRAINT chk_niveau_securite 
        CHECK (niveau_securite BETWEEN 1 AND 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → TERMINAL

CREATE TABLE AVION (
  id_avion INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
  immatriculation VARCHAR(20) NOT NULL UNIQUE,
  modele VARCHAR(50) NOT NULL,
  constructeur VARCHAR(50),
  annee_fabrication SMALLINT,
  capacite_passagers SMALLINT,
  capacite_cargo_kg INT,
  type_avion ENUM('passagers','cargo'),
  statut ENUM('en service','maintenance','hors service'),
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → COMPAGNIE


-- ========================================
-- PHASE 4 : Tables avec plusieurs FK
-- ========================================

CREATE TABLE VOL (
  -- Clé primaire
  id_vol INT PRIMARY KEY AUTO_INCREMENT NOT NULL,

  -- Identifiant unique du vol
  numero_vol VARCHAR(10) NOT NULL UNIQUE,

  -- Dates
  date_depart DATE NOT NULL,
  date_arrivee DATE NOT NULL,

  -- Heures
  heure_depart_prevue TIME NOT NULL,
  heure_arrivee_prevue TIME NOT NULL,

  -- Aéroports
  aeroport_origine VARCHAR(100) NOT NULL,
  aeroport_destination VARCHAR(100) NOT NULL,

  -- Types et statuts (énumérations)
  type_vol ENUM('passagers','cargo', 'mixte') NOT NULL,
  statut_vol ENUM('prévu','embarquement','décollé','atterri','annulé') DEFAULT 'prévu',
  
  -- Durée prévue
  duree_prevue TIME,

  -- Clés étrangères
  id_avion INT NOT NULL,
  id_compagnie INT NOT NULL,
  id_terminal INT NOT NULL,
  id_porte INT, -- Nullable (peut ne pas être assigné)

  -- Contraintes de clés étrangères
  FOREIGN KEY (id_avion) REFERENCES AVION(id_avion)
      ON DELETE RESTRICT -- Empêcher suppression si vol existe
      ON UPDATE CASCADE,
  FOREIGN KEY (id_compagnie) REFERENCES COMPAGNIE_AERIENNE(id_compagnie)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,

  FOREIGN KEY (id_terminal) REFERENCES TERMINAL(id_terminal)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,

  FOREIGN KEY (id_porte) REFERENCES PORTE_EMBARQUEMENT(id_porte)
    ON DELETE SET NULL -- Si porte supprimée, mettre NULL
    ON UPDATE CASCADE,

  -- Index
  INDEX idx_numero_vol (numero_vol),
  INDEX idx_date_depart (date_depart),
  INDEX idx_statut (statut_vol),
  INDEX idx_avion (id_avion),
  INDEX idx_compagnie (id_compagnie),
  INDEX idx_terminal (id_terminal),

  -- Contraintes métier
  CONSTRAINT chk_dates
    CHECK (date_arrivee >= date_depart),
  CONSTRAINT chk_heures_prevues
    CHECK (heure_arrivee_prevue > heure_depart_prevue),
  CONSTRAINT chk_aeroports_differents
    CHECK (aeroport_origine != aeroport_destination),
  CONSTRAINT chk_duree_positive
    CHECK (duree_prevue IS NULL OR duree_prevue > '00:00:00')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;  -- FK → AVION, COMPAGNIE, TERMINAL, PORTE

CREATE TABLE RESERVATION (
  -- Clé primaire
  id_reservation INT PRIMARY KEY AUTO_INCREMENT NOT NULL,

  -- Numéro unique de réservation
  numero_reservation VARCHAR(20) NOT NULL UNIQUE,

 -- Date de réservation (automatique)
  date_reservation DATETIME DEFAULT CURRENT_TIMESTAMP,

  -- Statut (énumération)
  statut_reservation ENUM('confirmée','en attente','annulée') DEFAULT 'en attente',

  -- Classe (énumération)
  classe ENUM('économique','affaires','première') NOT NULL DEFAULT 'économique',
  
  -- Prix (DECIMAL pour précision exacte)
  prix DECIMAL(10, 2) NOT NULL,

  -- Clés étrangères
  id_passager INT NOT NULL,
  id_vol INT NOT NULL,

  -- Contraintes FK
  FOREIGN KEY(id_passager) REFERENCES PASSAGER(id_passager)
      ON DELETE CASCADE
      ON UPDATE CASCADE,
  FOREIGN KEY(id_vol) REFERENCES VOL(id_vol)
    ON DELETE RESTRICT -- Empêcher suppression si réservation existe
    ON UPDATE CASCADE,
-- Index
INDEX idx_numero_reservation (numero_reservation),
INDEX idx_date_reservation (date_reservation),
INDEX idx_statut (statut_reservation),
INDEX idx_passager (id_passager),
INDEX idx_vol (id_vol),
-- Contraintes métier
CONSTRAINT chk_prix_positif
CHECK (prix >= 0),
CONSTRAINT chk_prix_maximum
CHECK (prix <= 50000.00), -- Max 50 000€
-- Contrainte d'unicité : un passager ne peut avoir qu'une réservation par vol
CONSTRAINT uk_passager_vol UNIQUE (id_passager, id_vol)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → PASSAGER, VOL

CREATE TABLE BILLET (
  id_billet INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
  numero_billet VARCHAR(20) NOT NULL UNIQUE,
  numero_siege VARCHAR(5),
  classe ENUM('économique','affaires','première'),
  porte_embarquement VARCHAR(10),
  heure_embarquement TIME,
  statut_billet ENUM('valide','utilisé','annulé'),
  id_reservation INT NOT NULL UNIQUE,

  CONSTRAINT fk_billet_reservation 
        FOREIGN KEY (id_reservation) REFERENCES RESERVATION(id_reservation) 
        ON DELETE CASCADE ON UPDATE CASCADE,
    
    INDEX idx_numero_billet (numero_billet),
    INDEX idx_statut (statut_billet),
    INDEX idx_reservation (id_reservation)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → RESERVATION

CREATE TABLE BAGAGE (
  id_bagage INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
  numero_etiquette VARCHAR(20) NOT NULL UNIQUE,
  poids_kg DECIMAL(5, 2) NOT NULL ,
  type_bagage ENUM('cabine','soute'),
  statut_bagage ENUM('enregistré','embarqué','livré'),
  description VARCHAR(255),
  id_passager INT NOT NULL,
  id_vol INT NOT NULL,
  CONSTRAINT chk_poids_kg CHECK(poids_kg >0),
  FOREIGN KEY (id_passager) REFERENCES PASSAGER(id_passager),
  FOREIGN KEY (id_vol) REFERENCES VOL(id_vol),

  -- Créer des index sur les FK pour performances
  INDEX idx_passager (id_passager),
  INDEX idx_vol (id_vol)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → PASSAGER, VOL

CREATE TABLE COLIS_FRET (
  id_colis INT PRIMARY KEY AUTO_INCREMENT NOT NULL,

  -- Numéro unique du colis
  numero_colis VARCHAR(30) NOT NULL UNIQUE,

  -- Mesures précises (DECIMAL)
  poids_kg DECIMAL(8, 2) NOT NULL, -- Max 999 999,99 kg
  volume_m3 DECIMAL(6, 3) NOT NULL, -- Max 999,999 m³

  -- Type de contenu (énumération)
  type_contenu ENUM('marchandise générale','matériel médical','denrées périssables','produits dangereux') NOT NULL,
  
  -- Température requise (peut être négative)
  temperature_requise DECIMAL(4, 1), -- -99.9 à 999.9 °C

  -- Valeur déclarée (montant précis)
  valeur_declaree DECIMAL(12, 2), -- Max 9 999 999 999,99 €

  -- Statut (énumération)
  statut_colis ENUM('en attente','chargé','en transit','livré') DEFAULT 'en attente',
  
  -- Description (texte long)
  description TEXT,

  -- Horodatages
  date_creation DATETIME DEFAULT CURRENT_TIMESTAMP,
  date_modification DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE
  CURRENT_TIMESTAMP,

  -- Clés étrangères
  id_expediteur INT NOT NULL,
  id_destinataire INT NOT NULL,
  id_vol INT NOT NULL,

  -- Contraintes FK
  FOREIGN KEY(id_expediteur) REFERENCES EXPEDITEUR(id_expediteur)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,

  FOREIGN KEY(id_destinataire) REFERENCES DESTINATAIRE(id_destinataire)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,

  FOREIGN KEY(id_vol) REFERENCES VOL(id_vol)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,

  -- Index
  INDEX idx_numero_colis (numero_colis),
  INDEX idx_statut (statut_colis),
  INDEX idx_type_contenu (type_contenu),
  INDEX idx_expediteur (id_expediteur),
  INDEX idx_destinataire (id_destinataire),
  INDEX idx_vol (id_vol),

  -- Contraintes métier
  CONSTRAINT chk_poids_positif
    CHECK (poids_kg > 0),
  CONSTRAINT chk_volume_positif
    CHECK (volume_m3 > 0),
  CONSTRAINT chk_poids_maximum
    CHECK (poids_kg <= 100000.00), -- Max 100 tonnes
  CONSTRAINT chk_valeur_positive
    CHECK (valeur_declaree IS NULL OR valeur_declaree >= 0),
  CONSTRAINT chk_temperature_realiste
    CHECK (temperature_requise IS NULL
    OR (temperature_requise >= -80.0 AND temperature_requise <= 100.0))  
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → EXPEDITEUR, DESTINATAIRE, VOL

CREATE TABLE RETARD_ANNULATION (
  id_incident INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
  type_incident ENUM('retard','annulation'),
  duree_retard_minutes INT,
  raison ENUM('météo','technique','opérationnel','autre'),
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → VOL

CREATE TABLE SERVICE_AU_SOL (
  id_service INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
  type_service ENUM('maintenance','ravitaillement','nettoyage','chargement fret','déchargement'),
  date_service DATE NOT NULL,
  heure_debut TIME NOT NULL,
  heure_fin TIME NOT NULL,
  statut_service ENUM('planifié','en cours','terminé','annulé') DEFAULT 'planifié',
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;  -- FK → AVION, EMPLOYE

-- ========================================
-- PHASE 5 : Tables associatives (N:N)
-- ========================================

CREATE TABLE AFFECTATION_TERMINAL (
  -- Clés étrangères (composent la PK)
  id_employe INT NOT NULL,
  id_terminal INT NOT NULL,

  -- Attributs de l'association
  date_affectation DATE NOT NULL,
  date_fin_affectation DATE,

  -- Clé primaire composée
  PRIMARY KEY(id_employe, id_terminal),

  -- Contraintes FK
  FOREIGN KEY(id_employe) REFERENCES EMPLOYE(id_employe)
  ON DELETE CASCADE
  ON UPDATE CASCADE,
  FOREIGN KEY(id_terminal) REFERENCES TERMINAL(id_terminal)
  ON DELETE CASCADE
  ON UPDATE CASCADE,

  -- Index
  INDEX idx_employe (id_employe),
  INDEX idx_terminal (id_terminal),
  INDEX idx_date_affectation (date_affectation),

  -- Contraintes métier
  CONSTRAINT chk_dates_affectation
    CHECK (date_fin_affectation IS NULL
        OR date_fin_affectation >= date_affectation)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → EMPLOYE, TERMINAL

CREATE TABLE AUTORISATION_ACCES (
  id_autorisation INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
  date_debut_validite DATE NOT NULL,
  date_fin_validite DATE NOT NULL,
  statut_autorisation ENUM('active','expirée'),
  id_employe INT NOT NULL,
  id_zone INT NOT NULL,
  FOREIGN KEY (id_employe) REFERENCES EMPLOYE(id_employe),
  FOREIGN KEY (id_zone) REFERENCES ZONE_SECURITE(id_zone),
  CHECK (date_fin_validite >= date_debut_validite)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → EMPLOYE, ZONE_SECURITE