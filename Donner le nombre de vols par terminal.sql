SELECT COUNT(numero_vol), t.nom_terminal
FROM vol v
JOIN terminal t ON
v.id_terminal = t.id_terminal
WHERE t.id_terminal
GROUP BY t.id_terminal
