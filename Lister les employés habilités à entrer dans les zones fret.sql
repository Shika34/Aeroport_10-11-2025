SELECT * 
FROM employe 
JOIN autorisation_acces ON 
autorisation_acces.id_employe = employe.id_employe
JOIN zone_securite
ON autorisation_acces.id_zone = zone_securite.id_zone
WHERE type_zone = 'fret'