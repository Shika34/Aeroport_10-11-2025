SELECT type_incident , id_incident, duree_retard_minutes, description_detaillee
FROM retard_annulation 
JOIN vol 
ON retard_annulation.id_vol = vol.id_vol 
JOIN compagnie_aerienne 
ON compagnie_aerienne.id_compagnie = vol.id_compagnie 
WHERE type_compagnie = 'low-cost'