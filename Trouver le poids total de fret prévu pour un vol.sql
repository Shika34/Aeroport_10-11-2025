SELECT SUM(poids_kg) AS poids_total
FROM colis_fret 
JOIN vol ON
colis_fret.id_vol = vol.id_vol 
WHERE id_avion = '169'