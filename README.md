# Aplicație pentru evidența și gestiunea activității dintr-o farmacie

Proiect didactic pentru disciplina Proiectarea Bazelor de Date.

## Funcționalități
- administrarea categoriilor, furnizorilor și produselor;
- evidența vânzărilor și a pozițiilor de vânzare în baza de date;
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
Codul sursă, scripturile SQL, documentația și prezentarea proiectului sunt disponibile în repository-ul GitHub:

https://github.com/PricopFlorinAlexandru/gestiune-farmacie

Proiectul a fost gestionat cu Git, iar modificările au fost publicate în repository prin operațiile commit și push.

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
Completează numele, grupa, cadrul didactic și anul universitar în documentație. Rulează scripturile, verifică rezultatele, adaugă capturi proprii din pgAdmin și aplicație și adaptează concluziile la ce ai implementat efectiv. Proiectul reprezintă o aplicație demonstrativă implementată și testată, cu limitările și posibilitățile de dezvoltare ulterioară prezentate în documentație.
