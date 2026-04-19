-- Afficher tous les vols annulés cette semaine
SELECT numero_vol, r.type_incident
FROM vol v
JOIN retard_annulation r ON
r.id_vol = v.id_vol
WHERE r.type_incident = 'annulation'