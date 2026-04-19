-- 10. Compter le nombre de vols low-cost programmés ce mois-ci.
SELECT COUNT(id_vol), c.type_compagnie
FROM VOL v
JOIN compagnie_aerienne c ON
v.id_compagnie = c.id_compagnie
WHERE c.type_compagnie = 'low-cost'
GROUP BY v.id_vol