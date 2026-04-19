-- 2. Afficher les passagers d’un vol donné.

SELECT p.nom, p.prenom , v.numero_vol, v.aeroport_destination FROM personne p
JOIN passager pa ON
 p.id_personne = pa.id_passager
JOIN reservation re
ON pa.id_passager = re.id_passager 
JOIN vol v ON
re.id_vol = v.id_vol WHERE
v.id_vol = 113 
