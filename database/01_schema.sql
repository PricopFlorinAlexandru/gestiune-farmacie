-- Schema bazei de date: gestiune farmacie
CREATE TABLE categorii (
    categorie_id SERIAL PRIMARY KEY,
    denumire VARCHAR(80) NOT NULL UNIQUE,
    descriere TEXT
);

CREATE TABLE furnizori (
    furnizor_id SERIAL PRIMARY KEY,
    denumire VARCHAR(120) NOT NULL,
    telefon VARCHAR(20),
    email VARCHAR(120),
    oras VARCHAR(80)
);

CREATE TABLE produse (
    produs_id SERIAL PRIMARY KEY,
    cod_produs VARCHAR(30) NOT NULL UNIQUE,
    denumire VARCHAR(150) NOT NULL,
    substanta_activa VARCHAR(120),
    forma_farmaceutica VARCHAR(60),
    pret_vanzare NUMERIC(10,2) NOT NULL CHECK (pret_vanzare >= 0),
    stoc_minim INTEGER NOT NULL DEFAULT 5 CHECK (stoc_minim >= 0),
    categorie_id INTEGER NOT NULL REFERENCES categorii(categorie_id),
    activ BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE loturi (
    lot_id SERIAL PRIMARY KEY,
    produs_id INTEGER NOT NULL REFERENCES produse(produs_id),
    furnizor_id INTEGER NOT NULL REFERENCES furnizori(furnizor_id),
    numar_lot VARCHAR(50) NOT NULL,
    data_receptie DATE NOT NULL DEFAULT CURRENT_DATE,
    data_expirare DATE NOT NULL,
    cantitate_initiala INTEGER NOT NULL CHECK (cantitate_initiala >= 0),
    cantitate_disponibila INTEGER NOT NULL CHECK (cantitate_disponibila >= 0),
    cost_unitar NUMERIC(10,2) NOT NULL CHECK (cost_unitar >= 0),
    UNIQUE(produs_id, numar_lot),
    CHECK (data_expirare > data_receptie),
    CHECK (cantitate_disponibila <= cantitate_initiala)
);

CREATE TABLE angajati (
    angajat_id SERIAL PRIMARY KEY,
    nume VARCHAR(80) NOT NULL,
    prenume VARCHAR(80) NOT NULL,
    functie VARCHAR(60) NOT NULL,
    data_angajarii DATE NOT NULL,
    activ BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE vanzari (
    vanzare_id SERIAL PRIMARY KEY,
    data_ora TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    angajat_id INTEGER NOT NULL REFERENCES angajati(angajat_id),
    modalitate_plata VARCHAR(20) NOT NULL CHECK (modalitate_plata IN ('cash','card')),
    status VARCHAR(20) NOT NULL DEFAULT 'finalizata' CHECK (status IN ('finalizata','anulata'))
);

CREATE TABLE pozitii_vanzare (
    pozitie_id SERIAL PRIMARY KEY,
    vanzare_id INTEGER NOT NULL REFERENCES vanzari(vanzare_id) ON DELETE CASCADE,
    produs_id INTEGER NOT NULL REFERENCES produse(produs_id),
    lot_id INTEGER NOT NULL REFERENCES loturi(lot_id),
    cantitate INTEGER NOT NULL CHECK (cantitate > 0),
    pret_unitar NUMERIC(10,2) NOT NULL CHECK (pret_unitar >= 0)
);

CREATE TABLE predictii_ia (
    predictie_id SERIAL PRIMARY KEY,
    produs_id INTEGER NOT NULL REFERENCES produse(produs_id),
    data_predictie DATE NOT NULL,
    cantitate_estimata NUMERIC(10,2) NOT NULL CHECK (cantitate_estimata >= 0),
    model VARCHAR(100) NOT NULL,
    creat_la TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_loturi_expirare ON loturi(data_expirare);
CREATE INDEX idx_vanzari_data ON vanzari(data_ora);
CREATE INDEX idx_pozitii_produs ON pozitii_vanzare(produs_id);

-- Stocul curent este calculat din loturi, evitând duplicarea aceleiași informații.
CREATE VIEW v_stoc_produse AS
SELECT p.produs_id, p.cod_produs, p.denumire, p.stoc_minim,
       COALESCE(SUM(l.cantitate_disponibila),0)::INTEGER AS stoc_curent
FROM produse p
LEFT JOIN loturi l ON l.produs_id = p.produs_id
GROUP BY p.produs_id, p.cod_produs, p.denumire, p.stoc_minim;

CREATE VIEW v_vanzari_zilnice_produs AS
SELECT pv.produs_id, p.denumire AS produs,
       v.data_ora::DATE AS data_vanzare,
       SUM(pv.cantitate)::INTEGER AS cantitate_vanduta
FROM pozitii_vanzare pv
JOIN vanzari v ON v.vanzare_id = pv.vanzare_id
JOIN produse p ON p.produs_id = pv.produs_id
WHERE v.status = 'finalizata'
GROUP BY pv.produs_id, p.denumire, v.data_ora::DATE;
