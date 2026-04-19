SELECT
    id_vol,
    numero_vol,
    date_arrivee,
    heure_arrivee_prevue,
    aeroport_origine,
    aeroport_destination,
    statut_vol
FROM VOL
WHERE type_vol = 'cargo'
  AND TIMESTAMP(date_arrivee, heure_arrivee_prevue) >= NOW()
  AND TIMESTAMP(date_arrivee, heure_arrivee_prevue) < DATE_ADD(NOW(), INTERVAL 5000 HOUR);


