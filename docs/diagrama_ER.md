# Model conceptual ER (descriere Mermaid)

```mermaid
erDiagram
    CATEGORII ||--o{ PRODUSE : incadreaza
    PRODUSE ||--o{ LOTURI : are
    FURNIZORI ||--o{ LOTURI : livreaza
    ANGAJATI ||--o{ VANZARI : opereaza
    VANZARI ||--|{ POZITII_VANZARE : contine
    PRODUSE ||--o{ POZITII_VANZARE : apare_in
    LOTURI ||--o{ POZITII_VANZARE : este_consumat_din
    PRODUSE ||--o{ PREDICTII_IA : are_predictii
```

## Cardinalități și reguli
- O categorie poate grupa zero sau mai multe produse; fiecare produs aparține unei categorii.
- Un produs poate avea mai multe loturi; fiecare lot aparține unui singur produs și unui singur furnizor.
- Un furnizor poate livra mai multe loturi.
- Un angajat poate opera mai multe vânzări; o vânzare este asociată unui angajat.
- O vânzare conține una sau mai multe poziții; fiecare poziție indică produsul și lotul din care se scade stocul.
- Un produs poate avea mai multe predicții IA.

## Reguli de business
1. Codul produsului este unic.
2. Prețurile, cantitățile și costurile nu pot fi negative.
3. Cantitatea vândută trebuie să fie pozitivă.
4. Data expirării trebuie să fie ulterioară datei recepției.
5. O poziție de vânzare trebuie să indice lotul corespunzător produsului.
6. Stocul disponibil nu poate depăși cantitatea inițială.
