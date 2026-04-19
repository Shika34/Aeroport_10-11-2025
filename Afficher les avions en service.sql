-- Afficher les avions en service
SELECT id_avion, immatriculation, type_avion, statut
FROM avion a
WHERE statut = 'en service'