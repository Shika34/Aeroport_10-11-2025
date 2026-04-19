-- Lister les colis transportés par un vol cargo (vol_id = ?)
SELECT numero_colis, v.type_vol
FROM colis_fret c
JOIN vol v ON
c.id_vol = v.id_vol
WHERE type_vol = 'cargo'