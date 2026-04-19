CREATE TABLE TERMINAL (
  id_terminal INT PRIMARY KEY AUTO_INCREMENT,
  nom VARCHAR(100) NOT NULL UNIQUE,
  capacite_max INT,
  type_terminal ENUM('international','national','low-cost')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE COMPAGNIE_AERIENNE (
  id_compagnie INT PRIMARY KEY AUTO_INCREMENT,
  nom VARCHAR(100) NOT NULL,
  code_iata CHAR(2) UNIQUE,
  code_icao CHAR(3) UNIQUE,
  pays_origine VARCHAR(50),
  type_compagnie ENUM('traditionnelle','low-cost','cargo'),
  statut_actif BOOLEAN DEFAULT TRUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE PERSONNE (
  id_personne INT PRIMARY KEY AUTO_INCREMENT,
  nom VARCHAR(100) NOT NULL,
  prenom VARCHAR(100) NOT NULL,
  date_naissance DATE,
  adresse VARCHAR(255),
  telephone VARCHAR(20),
  email VARCHAR(100),
  type_personne ENUM('passager','employe','expediteur','destinataire')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE PASSAGER (
  id_passager INT PRIMARY KEY,
  numero_passeport VARCHAR(20) NOT NULL UNIQUE,
  date_expiration_passeport DATE NOT NULL,
  nationalite VARCHAR(50),
  FOREIGN KEY (id_passager) REFERENCES PERSONNE(id_personne)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → PERSONNE

CREATE TABLE EMPLOYE (
  id_employe INT PRIMARY KEY,
  matricule VARCHAR(20) NOT NULL UNIQUE,
  fonction VARCHAR(100) NOT NULL,
  date_embauche DATE NOT NULL,
  statut ENUM('actif','congé','inactif'),
  FOREIGN KEY (id_employe) REFERENCES PERSONNE(id_personne)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → PERSONNE

CREATE TABLE EXPEDITEUR (
  id_expediteur INT PRIMARY KEY,
  type_expediteur ENUM('entreprise'),
  numero_siret VARCHAR(14),
  code_client VARCHAR(20) UNIQUE,
  FOREIGN KEY (id_expediteur) REFERENCES PERSONNE(id_personne)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → PERSONNE

CREATE TABLE DESTINATAIRE (
  id_destinataire INT PRIMARY KEY,
  type_destinataire ENUM('entreprise'),
  numero_siret VARCHAR(14),
  code_client VARCHAR(20) UNIQUE,
  FOREIGN KEY (id_destinataire) REFERENCES PERSONNE(id_personne)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → PERSONNE

CREATE TABLE PORTE_EMBARQUEMENT (
  id_porte INT PRIMARY KEY AUTO_INCREMENT,
  numero_porte VARCHAR(10) NOT NULL UNIQUE,
  type_porte ENUM('contact','remote','cargo'),
  statut_porte ENUM('disponible','occupée'),
  id_terminal INT NOT NULL,
  FOREIGN KEY (id_terminal) REFERENCES TERMINAL(id_terminal)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;  -- FK → TERMINAL

CREATE TABLE ZONE_SECURITE (
  id_zone INT PRIMARY KEY AUTO_INCREMENT,
  nom_zone VARCHAR(100) NOT NULL,
  niveau_securite TINYINT,
  type_zone ENUM('publique','embarquement','piste','fret'),
  description TEXT,
  id_terminal INT NOT NULL,
  FOREIGN KEY (id_terminal) REFERENCES TERMINAL(id_terminal)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → TERMINAL

CREATE TABLE AVION (
  id_avion INT PRIMARY KEY AUTO_INCREMENT,
  immatriculation VARCHAR(20) NOT NULL UNIQUE,
  modele VARCHAR(50) NOT NULL,
  constructeur VARCHAR(50),
  annee_fabrication SMALLINT,
  capacite_passagers SMALLINT,
  capacite_cargo_kg INT,
  type_avion ENUM('passagers','cargo'),
  statut ENUM('en service','maintenance','hors service'),
  id_compagnie INT NOT NULL,
  FOREIGN KEY (id_compagnie) REFERENCES COMPAGNIE_AERIENNE(id_compagnie)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → COMPAGNIE

CREATE TABLE VOL (
  id_vol INT PRIMARY KEY AUTO_INCREMENT,
  numero_vol VARCHAR(10) NOT NULL UNIQUE,
  date_depart DATE NOT NULL,
  heure_depart_prevue TIME NOT NULL,
  date_arrivee DATE NOT NULL,
  heure_arrivee_prevue TIME NOT NULL,
  aeroport_origine VARCHAR(100) NOT NULL,
  aeroport_destination VARCHAR(100) NOT NULL,
  type_vol ENUM('passagers','cargo'),
  statut_vol ENUM('prévu','embarquement','décollé','atterri'),
  duree_prevue TIME,
  id_avion INT NOT NULL,
  id_compagnie INT NOT NULL,
  id_terminal INT NOT NULL,
  id_porte INT,
  FOREIGN KEY (id_avion) REFERENCES AVION(id_avion),
  FOREIGN KEY (id_compagnie) REFERENCES COMPAGNIE_AERIENNE(id_compagnie),
  FOREIGN KEY (id_terminal) REFERENCES TERMINAL(id_terminal),
  FOREIGN KEY (id_porte) REFERENCES PORTE_EMBARQUEMENT(id_porte)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;  -- FK → AVION, COMPAGNIE, TERMINAL, PORTE

CREATE TABLE RESERVATION (
  id_reservation INT PRIMARY KEY AUTO_INCREMENT,
  numero_reservation VARCHAR(20) NOT NULL UNIQUE,
  date_reservation DATE NOT NULL,
  statut_reservation ENUM('confirmée','en attente','annulée'),
  classe ENUM('économique','affaires','première'),
  prix DECIMAL(10, 2) NOT NULL,
  id_passager INT NOT NULL,
  id_vol INT NOT NULL,
  FOREIGN KEY(id_passager) REFERENCES PASSAGER(id_passager),
  FOREIGN KEY(id_vol) REFERENCES VOL(id_vol)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → PASSAGER, VOL

CREATE TABLE BILLET (
  id_billet INT PRIMARY KEY AUTO_INCREMENT,
  numero_billet VARCHAR(20) NOT NULL UNIQUE,
  numero_siege VARCHAR(5),
  classe ENUM('économique','affaires','première'),
  porte_embarquement VARCHAR(10),
  heure_embarquement TIME,
  statut_billet ENUM('valide','utilisé','annulé'),
  id_reservation INT NOT NULL UNIQUE,
  FOREIGN KEY(id_reservation) REFERENCES RESERVATION(id_reservation)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → RESERVATION

CREATE TABLE BAGAGE (
  id_bagage INT PRIMARY KEY AUTO_INCREMENT,
  numero_etiquette VARCHAR(20) NOT NULL UNIQUE,
  poids_kg DECIMAL(5, 2) NOT NULL ,
  type_bagage ENUM('cabine','soute'),
  statut_bagage ENUM('enregistré','embarqué','livré'),
  description VARCHAR(255),
  id_passager INT NOT NULL,
  id_vol INT NOT NULL,
  constraint chk_poids_kg CHECK(poids_kg >0),
  FOREIGN KEY (id_passager) REFERENCES PASSAGER(id_passager),
  FOREIGN KEY (id_vol) REFERENCES VOL(id_vol)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → PASSAGER, VOL

CREATE TABLE COLIS_FRET (
  id_colis INT PRIMARY KEY AUTO_INCREMENT,
  numero_colis VARCHAR(30) NOT NULL UNIQUE,
  poids_kg DECIMAL(8, 2) NOT NULL,
  volume_m3 DECIMAL(6, 3) NOT NULL,
  type_contenu ENUM('marchandise générale','matériel médical','denrées périssables','produits dangereux') NOT NULL,
  temperature_requise DECIMAL(4, 1),
  valeur_declaree DECIMAL(12, 2),
  statut_colis ENUM('en attente','chargé','en transit','livré') DEFAULT 'en attente',
  description TEXT,
  id_expediteur INT NOT NULL,
  id_destinataire INT NOT NULL,
  id_vol INT NOT NULL,
  FOREIGN KEY(id_expediteur) REFERENCES EXPEDITEUR(id_expediteur),
  FOREIGN KEY(id_destinataire) REFERENCES DESTINATAIRE(id_destinataire),
  FOREIGN KEY(id_vol) REFERENCES VOL(id_vol)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → EXPEDITEUR, DESTINATAIRE, VOL

CREATE TABLE RETARD_ANNULATION (
  id_incident INT PRIMARY KEY AUTO_INCREMENT,
  type_incident ENUM('retard','annulation'),
  duree_retard_minutes INT,
  raison ENUM('météo','technique','opérationnel','autre'),
  date_incident DATETIME NOT NULL,
  description_detaillee TEXT,
  id_vol INT NOT NULL,
  FOREIGN KEY(id_vol) REFERENCES VOL(id_vol)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → VOL

CREATE TABLE SERVICE_AU_SOL (
  id_service INT PRIMARY KEY AUTO_INCREMENT,
  type_service ENUM('maintenance','ravitaillement','nettoyage','chargement fret','déchargement'),
  date_service DATE NOT NULL,
  heure_debut TIME NOT NULL,
  heure_fin TIME NOT NULL,
  statut_service ENUM('planifié','en cours','terminé','annulé'),
  commentaires TEXT,
  id_avion INT NOT NULL,
  id_employe INT NOT NULL,
  FOREIGN KEY(id_avion) REFERENCES AVION(id_avion),
  FOREIGN KEY(id_employe) REFERENCES EMPLOYE(id_employe)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;  -- FK → AVION, EMPLOYE

CREATE TABLE AFFECTATION_TERMINAL (
  id_employe INT,
  id_terminal INT,
  date_affectation DATE NOT NULL,
  date_fin_affectation DATE,
  PRIMARY KEY(id_employe, id_terminal),
  FOREIGN KEY(id_employe) REFERENCES EMPLOYE(id_employe),
  FOREIGN KEY(id_terminal) REFERENCES TERMINAL(id_terminal)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → EMPLOYE, TERMINAL

CREATE TABLE AUTORISATION_ACCES (
  id_autorisation INT PRIMARY KEY AUTO_INCREMENT,
  date_debut_validite DATE NOT NULL,
  date_fin_validite DATE NOT NULL,
  statut_autorisation ENUM('active','expirée'),
  id_employe INT NOT NULL,
  id_zone INT NOT NULL,
  FOREIGN KEY (id_employe) REFERENCES EMPLOYE(id_employe),
  FOREIGN KEY (id_zone) REFERENCES ZONE_SECURITE(id_zone),
  CHECK (date_fin_validite >= date_debut_validite)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; -- FK → EMPLOYE, ZONE_SECURITE





































