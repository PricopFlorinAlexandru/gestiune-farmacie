INSERT INTO categorii(denumire, descriere) VALUES
('Analgezice','Produse pentru calmarea durerii'),
('Vitamine','Suplimente și vitamine'),
('Dermatologie','Produse pentru îngrijirea pielii'),
('Dispozitive medicale','Dispozitive și accesorii');

INSERT INTO furnizori(denumire, telefon, email, oras) VALUES
('Distribuitor Farma Nord','0262000001','contact@nord.example','Baia Mare'),
('MedSupply SRL','0262000002','office@medsupply.example','Cluj-Napoca'),
('Health Logistic','0262000003','vanzari@healthlog.example','Oradea');

INSERT INTO produse(cod_produs, denumire, substanta_activa, forma_farmaceutica, pret_vanzare, stoc_minim, categorie_id) VALUES
('P001','Paracetamol 500 mg','Paracetamol','comprimate',12.50,20,1),
('P002','Ibuprofen 200 mg','Ibuprofen','comprimate',18.90,15,1),
('P003','Vitamina C 1000 mg','Acid ascorbic','comprimate efervescente',22.00,10,2),
('P004','Cremă hidratantă','Glicerină','cremă',35.00,8,3),
('P005','Termometru digital',NULL,'dispozitiv',29.90,5,4);

INSERT INTO loturi(produs_id, furnizor_id, numar_lot, data_receptie, data_expirare, cantitate_initiala, cantitate_disponibila, cost_unitar) VALUES
(1,1,'PAR-2026-01',CURRENT_DATE-30,CURRENT_DATE+400,100,72,6.00),
(1,2,'PAR-2026-02',CURRENT_DATE-10,CURRENT_DATE+650,80,80,6.20),
(2,1,'IBU-2026-01',CURRENT_DATE-20,CURRENT_DATE+300,60,35,9.00),
(3,2,'VITC-2026-01',CURRENT_DATE-15,CURRENT_DATE+500,50,24,11.00),
(4,3,'CREM-2026-01',CURRENT_DATE-40,CURRENT_DATE+180,30,18,18.00),
(5,3,'TERM-2026-01',CURRENT_DATE-5,CURRENT_DATE+1200,20,14,15.00);

INSERT INTO angajati(nume, prenume, functie, data_angajarii) VALUES
('Pop','Andrei','Farmacist','2023-03-01'),
('Ionescu','Maria','Asistent farmacist','2024-06-15');

-- Vânzări demonstrative pe ultimele 35 de zile, cu variație deterministă.
INSERT INTO vanzari(data_ora, angajat_id, modalitate_plata, status)
SELECT (CURRENT_DATE - gs)::timestamp + INTERVAL '12 hours',
       CASE WHEN gs % 2 = 0 THEN 1 ELSE 2 END,
       CASE WHEN gs % 2 = 0 THEN 'card' ELSE 'cash' END,
       'finalizata'
FROM generate_series(1,35) AS gs;

INSERT INTO pozitii_vanzare(vanzare_id, produs_id, lot_id, cantitate, pret_unitar)
SELECT v.vanzare_id,
       p.produs_id,
       l.lot_id,
       (1 + ((v.vanzare_id + p.produs_id) % 4))::INTEGER,
       p.pret_vanzare
FROM vanzari v
JOIN produse p ON p.produs_id IN (1,2,3)
JOIN LATERAL (
    SELECT lot_id FROM loturi
    WHERE produs_id = p.produs_id AND cantitate_disponibila > 0
    ORDER BY data_expirare LIMIT 1
) l ON TRUE;
