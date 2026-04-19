-- Création de la base de données
CREATE SCHEMA IF NOT EXISTS `formenscop_db` DEFAULT CHARACTER SET utf8mb4 ;
USE `formenscop_db` ;

-- -----------------------------------------------------
-- Table `utilisateur`
-- Nettoyage de [cite: 5, 7, 8, 9, 10, 11, 12]
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `utilisateur` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `nom` VARCHAR(100) NOT NULL,
  `prenom` VARCHAR(100) NOT NULL,
  `email` VARCHAR(150) NULL, -- Ajout standard pour l'authentification
  `mot_de_passe` VARCHAR(255) NOT NULL,
  `date_naissance` DATE NULL COMMENT 'Source: dateflaissaric',
  `telephone` VARCHAR(20) NULL,
  `type_contrat` VARCHAR(50) NULL,
  `role` ENUM('ADMIN', 'COORDINATEUR', 'FORMATEUR', 'STAGIAIRE') NOT NULL DEFAULT 'STAGIAIRE',
  PRIMARY KEY (`id`))
ENGINE = InnoDB;

-- -----------------------------------------------------
-- Table `formation`
-- Nettoyage de [cite: 35, 37, 38, 40, 42, 47, 48]
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `formation` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `nom` VARCHAR(150) NOT NULL,
  `type` VARCHAR(100) NULL,
  `lieu` VARCHAR(150) NULL,
  `date_debut` DATE NULL,
  `date_fin` DATE NULL,
  `description` TEXT NULL,
  `niveau_certification` VARCHAR(50) NULL,
  PRIMARY KEY (`id`))
ENGINE = InnoDB;

-- -----------------------------------------------------
-- Table `module`
-- Nettoyage de 
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `module` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `formation_id` INT NOT NULL,
  `nom` VARCHAR(150) NOT NULL,
  `duree_heures` INT NULL,
  `description` TEXT NULL,
  PRIMARY KEY (`id`),
  INDEX `fk_module_formation_idx` (`formation_id` ASC),
  CONSTRAINT `fk_module_formation`
    FOREIGN KEY (`formation_id`)
    REFERENCES `formation` (`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB;

-- -----------------------------------------------------
-- Table `ressource`
-- Nettoyage de [cite: 50, 51]
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `ressource` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `module_id` INT NOT NULL,
  `nom` VARCHAR(150) NULL,
  `type` VARCHAR(50) NULL COMMENT 'Source: kezdeshkov ture (type de ressource)',
  `description` TEXT NULL,
  PRIMARY KEY (`id`),
  INDEX `fk_ressource_module_idx` (`module_id` ASC),
  CONSTRAINT `fk_ressource_module`
    FOREIGN KEY (`module_id`)
    REFERENCES `module` (`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB;

-- -----------------------------------------------------
-- Table `evenement`
-- Nettoyage de [cite: 19, 20, 21, 22, 23, 24, 25, 26, 27]
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `evenement` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `cree_par_utilisateur_id` INT NOT NULL,
  `nom` VARCHAR(150) NOT NULL,
  `type` VARCHAR(50) NULL COMMENT 'Ex: rdv, meeting',
  `debut` DATETIME NOT NULL,
  `fin` DATETIME NOT NULL,
  `statut` ENUM('A_VENIR', 'EN_COURS', 'TERMINE') DEFAULT 'A_VENIR',
  `est_valide` TINYINT(1) DEFAULT 1,
  PRIMARY KEY (`id`),
  INDEX `fk_evenement_utilisateur_idx` (`cree_par_utilisateur_id` ASC),
  CONSTRAINT `fk_evenement_utilisateur`
    FOREIGN KEY (`cree_par_utilisateur_id`)
    REFERENCES `utilisateur` (`id`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;

-- -----------------------------------------------------
-- Table `conges`
-- Nettoyage de [cite: 28, 29, 30, 31, 32, 33, 34]
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `conge` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `utilisateur_id` INT NOT NULL,
  `date_debut` DATE NOT NULL,
  `date_fin` DATE NOT NULL,
  `statut` ENUM('EN_ATTENTE', 'VALIDE', 'REFUSE') DEFAULT 'EN_ATTENTE',
  `est_valide` TINYINT(1) DEFAULT 1,
  PRIMARY KEY (`id`),
  INDEX `fk_conge_utilisateur_idx` (`utilisateur_id` ASC),
  CONSTRAINT `fk_conge_utilisateur`
    FOREIGN KEY (`utilisateur_id`)
    REFERENCES `utilisateur` (`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB;

-- -----------------------------------------------------
-- Table `presence`
-- Nettoyage de [cite: 13, 14, 15, 16, 17, 18]
-- Note: J'ai remplacé les champs 'Nom/Prenom' par une FK vers Utilisateur
-- pour respecter la 3ème forme normale (3NF).
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `presence` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `stagiaire_id` INT NOT NULL,
  `formation_id` INT NOT NULL,
  `date` DATE NOT NULL,
  `est_present` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  INDEX `fk_presence_stagiaire_idx` (`stagiaire_id` ASC),
  INDEX `fk_presence_formation_idx` (`formation_id` ASC),
  CONSTRAINT `fk_presence_stagiaire`
    FOREIGN KEY (`stagiaire_id`)
    REFERENCES `utilisateur` (`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT `fk_presence_formation`
    FOREIGN KEY (`formation_id`)
    REFERENCES `formation` (`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB;