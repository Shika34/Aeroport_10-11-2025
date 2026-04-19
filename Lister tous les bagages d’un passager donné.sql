-- 9. Lister tous les bagages d’un passager donné (num_passport = ?).
SELECT b.numero_etiquette, b.description, p.id_passager, p.numero_passeport
FROM bagage b
JOIN passager p ON
b.id_passager = p.id_passager
WHERE numero_passeport ='NL551908'



