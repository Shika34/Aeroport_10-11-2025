# Projet Base de Données : Gestion d'Aéroport

Ce dépôt contient le modèle de données et l'implémentation SQL pour un système complet de gestion d'aéroport. 

## Contenu du projet

*   **Modélisation :** Fichiers de conception MySQL Workbench (`.mwb`) illustrant la structure de la base de données.
*   **Scripts DDL :** Le fichier principal `aeroport_complet.sql` contient les instructions de création des tables avec toutes les contraintes d'intégrité (clés primaires, étrangères, contraintes de vérification).
*   **Scripts DML/DQL :** Divers fichiers SQL fournis pour tester la base de données à l'aide de requêtes spécifiques telles que :
    *   Affichage des avions en service.
    *   Liste des colis destinés à un pays spécifique ou liés au fret.
    *   Statistiques sur les vols (ex: vols par terminal, retards, annulations).
    *   Gestion du personnel et des accès aux zones de sécurité.

## Structure de la base de données

La base de données couvre de nombreux aspects de la gestion aéroportuaire :
*   **Infrastructures :** Terminaux, Portes d'embarquement, Zones de sécurité.
*   **Acteurs :** Personnes, Passagers, Employés, Expéditeurs, Destinataires, Compagnies aériennes.
*   **Logistique et Vols :** Avions, Vols, Réservations, Billets, Bagages, Colis Fret.
*   **Opérations :** Services au sol, Retards et annulations, Autorisations d'accès.

## Utilisation

Pour déployer la base de données, vous pouvez exécuter le script `aeroport_complet.sql` dans votre environnement MySQL/MariaDB. Les requêtes de test peuvent ensuite être exécutées pour valider le bon fonctionnement du système.
