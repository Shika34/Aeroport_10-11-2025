-- Lister les compagnies aériennes internationales.
SELECT nom_compagnie, t.type_terminal
FROM compagnie_aerienne ca
JOIN vol v ON
v.id_compagnie = ca.id_compagnie
JOIN terminal t ON
t.id_terminal = v.id_terminal
WHERE type_terminal = 'international'