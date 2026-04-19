SELECT id_colis, numero_colis, poids_kg, description
FROM colis_fret
JOIN vol ON
vol.id_vol = colis_fret.id_vol
WHERE aeroport_destination = 'prague'