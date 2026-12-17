-- Rulați interogările separat, în ordinea dorită. Interogările 18-20 modifică datele.

-- 1. Lista produselor active
SELECT produs_id, cod_produs, denumire, pret_vanzare FROM produse WHERE activ = TRUE ORDER BY denumire;

-- 2. Produse cu preț peste 20 lei
SELECT denumire, pret_vanzare FROM produse WHERE pret_vanzare > 20 ORDER BY pret_vanzare DESC;

-- 3. Produse și categoria lor (JOIN)
SELECT p.denumire, c.denumire AS categorie FROM produse p JOIN categorii c USING(categorie_id) ORDER BY c.denumire, p.denumire;

-- 4. Stocul curent pentru fiecare produs
SELECT * FROM v_stoc_produse ORDER BY stoc_curent;

-- 5. Produse sub stocul minim
SELECT * FROM v_stoc_produse WHERE stoc_curent < stoc_minim;

-- 6. Loturi care expiră în următoarele 90 de zile
SELECT p.denumire, l.numar_lot, l.data_expirare FROM loturi l JOIN produse p USING(produs_id) WHERE l.data_expirare BETWEEN CURRENT_DATE AND CURRENT_DATE + 90 ORDER BY l.data_expirare;

-- 7. Produse și furnizorii lor
SELECT p.denumire, f.denumire AS furnizor, l.numar_lot FROM loturi l JOIN produse p USING(produs_id) JOIN furnizori f USING(furnizor_id) ORDER BY p.denumire;

-- 8. Numărul de produse pe categorie
SELECT c.denumire, COUNT(p.produs_id) AS nr_produse FROM categorii c LEFT JOIN produse p USING(categorie_id) GROUP BY c.denumire ORDER BY nr_produse DESC;

-- 9. Cantitatea totală vândută pe produs
SELECT p.denumire, SUM(pv.cantitate) AS total_vandut FROM pozitii_vanzare pv JOIN produse p USING(produs_id) JOIN vanzari v USING(vanzare_id) WHERE v.status='finalizata' GROUP BY p.denumire ORDER BY total_vandut DESC;

-- 10. Venit total pe fiecare produs
SELECT p.denumire, SUM(pv.cantitate * pv.pret_unitar) AS venit FROM pozitii_vanzare pv JOIN produse p USING(produs_id) JOIN vanzari v USING(vanzare_id) WHERE v.status='finalizata' GROUP BY p.denumire ORDER BY venit DESC;

-- 11. Zile cu venit peste 50 lei (HAVING)
SELECT v.data_ora::DATE AS zi, SUM(pv.cantitate*pv.pret_unitar) AS venit FROM vanzari v JOIN pozitii_vanzare pv USING(vanzare_id) WHERE v.status='finalizata' GROUP BY zi HAVING SUM(pv.cantitate*pv.pret_unitar)>50 ORDER BY zi;

-- 12. Vânzări realizate de fiecare angajat
SELECT a.nume, a.prenume, COUNT(v.vanzare_id) AS nr_vanzari FROM angajati a LEFT JOIN vanzari v USING(angajat_id) GROUP BY a.angajat_id ORDER BY nr_vanzari DESC;

-- 13. Produse care nu au fost vândute
SELECT p.produs_id, p.denumire FROM produse p WHERE NOT EXISTS (SELECT 1 FROM pozitii_vanzare pv WHERE pv.produs_id=p.produs_id);

-- 14. Produse cu preț peste media prețurilor
SELECT denumire, pret_vanzare FROM produse WHERE pret_vanzare > (SELECT AVG(pret_vanzare) FROM produse) ORDER BY pret_vanzare DESC;

-- 15. Ultimele 10 vânzări
SELECT vanzare_id, data_ora, modalitate_plata, status FROM vanzari ORDER BY data_ora DESC LIMIT 10;

-- 16. Valoarea totală a fiecărei vânzări
SELECT v.vanzare_id, v.data_ora, SUM(pv.cantitate*pv.pret_unitar) AS valoare FROM vanzari v JOIN pozitii_vanzare pv USING(vanzare_id) GROUP BY v.vanzare_id ORDER BY v.data_ora DESC;

-- 17. Vânzări pe modalitate de plată
SELECT modalitate_plata, COUNT(*) AS nr_tranzactii FROM vanzari WHERE status='finalizata' GROUP BY modalitate_plata;

-- 18. Inserarea unui produs de test
INSERT INTO produse(cod_produs,denumire,forma_farmaceutica,pret_vanzare,stoc_minim,categorie_id) VALUES ('TEST01','Produs demonstrativ','capsule',10.00,3,2) ON CONFLICT(cod_produs) DO NOTHING;

-- 19. Actualizarea prețului produsului de test
UPDATE produse SET pret_vanzare=11.00 WHERE cod_produs='TEST01';

-- 20. Ștergerea produsului de test
DELETE FROM produse WHERE cod_produs='TEST01';

-- 21. Folosirea unui VIEW: produse cu stoc redus
SELECT * FROM v_stoc_produse WHERE stoc_curent <= stoc_minim ORDER BY denumire;

-- 22. Evoluția vânzărilor pe luni
SELECT DATE_TRUNC('month', data_ora)::DATE AS luna, COUNT(*) AS nr_vanzari FROM vanzari WHERE status='finalizata' GROUP BY luna ORDER BY luna;

-- 23. Clasamentul produselor după venit (window function)
SELECT denumire, venit, DENSE_RANK() OVER(ORDER BY venit DESC) AS pozitie FROM (SELECT p.denumire, SUM(pv.cantitate*pv.pret_unitar) venit FROM produse p JOIN pozitii_vanzare pv USING(produs_id) GROUP BY p.denumire) s;

-- 24. Stoc valoric estimat pe produs
SELECT p.denumire, SUM(l.cantitate_disponibila*l.cost_unitar) AS valoare_stoc FROM produse p JOIN loturi l USING(produs_id) GROUP BY p.denumire ORDER BY valoare_stoc DESC;