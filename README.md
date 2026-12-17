# Aplicație pentru evidența și gestiunea activității dintr-o farmacie

Proiect didactic pentru disciplina Proiectarea Bazelor de Date.

## Funcționalități
- administrarea categoriilor, furnizorilor și produselor;
- evidența loturilor, stocurilor și termenelor de expirare;
- înregistrarea vânzărilor și a pozițiilor din vânzare;
- rapoarte SQL pentru vânzări și stocuri;
- aplicație CRUD realizată cu Streamlit;
- flux IA/ML pentru estimarea cantității vândute și salvarea predicțiilor în PostgreSQL.

## Tehnologii
PostgreSQL, Python 3.10+, Streamlit, Pandas, scikit-learn, psycopg2.

## 1. Instalare
1. Instalează PostgreSQL și creează baza de date `farmacie_db`.
2. Deschide proiectul în terminal.
3. Creează un mediu virtual:
   - Windows: `py -m venv .venv` apoi `.venv\\Scripts\\activate`
   - Linux/macOS: `python3 -m venv .venv` apoi `source .venv/bin/activate`
4. Instalează dependențele: `pip install -r app/requirements.txt`
5. Setează variabila `DATABASE_URL`, de exemplu:
   `postgresql://postgres:PAROLA_TA@localhost:5432/farmacie_db`
6. În pgAdmin sau psql execută, în ordine:
   - `database/01_schema.sql`
   - `database/02_seed.sql`
   - `database/03_queries.sql` (interogările se rulează individual, după caz).
7. Pornește aplicația: `streamlit run app/main.py`
8. Rulează componenta IA: `python ai/predictie_cerere.py`

Nu introduce parola reală în fișiere și nu o încărca pe GitHub.

## 2. Configurarea conexiunii
Setează `DATABASE_URL` în terminal înainte de pornire.

PowerShell:
`$env:DATABASE_URL="postgresql://postgres:PAROLA_TA@localhost:5432/farmacie_db"`

Linux/macOS:
`export DATABASE_URL="postgresql://postgres:PAROLA_TA@localhost:5432/farmacie_db"`

## 3. Git și GitHub
```bash
git init
git add .
git commit -m "v0.1 analiza domeniului si structura proiectului"
git branch -M main
git remote add origin https://github.com/UTILIZATOR/gestiune-farmacie.git
git push -u origin main
```
Înlocuiește `UTILIZATOR` cu numele contului tău GitHub și creează în prealabil un repository gol.

## 4. Etape recomandate și tag-uri
- `v0.1-analiza` – scop, cerințe, README;
- `v0.2-proiectare` – ER, relații, normalizare;
- `v0.3-baza-date` – DDL și date de test;
- `v0.4-aplicatie` – CRUD și interogări;
- `v0.5-ia` – model și salvarea predicțiilor;
- `v1.0-final` – documentație și prezentare.

Tag:
`git tag v0.1-analiza`
`git push origin v0.1-analiza`

## 5. Model de date
Entități: categorii, furnizori, produse, loturi, angajați, vânzări, poziții_vânzare și predicții_IA.
Relațiile sunt explicate în `docs/diagrama_ER.md`.

## 6. Personalizare obligatorie înainte de predare
Completează numele, grupa, cadrul didactic și anul universitar în documentație. Rulează scripturile, verifică rezultatele, adaugă capturi proprii din pgAdmin și aplicație și adaptează concluziile la ce ai implementat efectiv. Proiectul este un punct de pornire pe care trebuie să îl înțelegi și să îl poți explica.
