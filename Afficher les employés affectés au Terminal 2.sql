-- 6. Afficher les employés affectés au Terminal 2.
SELECT e.id_employe, e.matricule, a.id_terminal
FROM employe e
JOIN affectation_terminal a ON
e.id_employe = a.id_employe
WHERE id_terminal = 2