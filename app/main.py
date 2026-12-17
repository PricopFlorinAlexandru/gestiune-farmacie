import os
import pandas as pd
import psycopg2
import streamlit as st

st.set_page_config(page_title="Gestiune farmacie", page_icon="💊", layout="wide")
st.title("💊 Sistem de gestiune a farmaciei")
st.caption("Aplicație demonstrativă pentru administrarea produselor și consultarea stocurilor.")

@st.cache_resource
def get_conn():
    url = os.getenv("DATABASE_URL")
    if not url:
        st.error("Setează variabila DATABASE_URL înainte de pornirea aplicației.")
        st.stop()
    return psycopg2.connect(url)

conn = get_conn()

def read_df(sql, params=None):
    return pd.read_sql_query(sql, conn, params=params)

tab1, tab2, tab3 = st.tabs(["Produse", "Adaugă produs", "Rapoarte"])

with tab1:
    st.subheader("Catalog produse")
    df = read_df("""
        SELECT p.produs_id, p.cod_produs, p.denumire, c.denumire AS categorie,
               p.pret_vanzare, s.stoc_curent, s.stoc_minim
        FROM produse p JOIN categorii c USING(categorie_id)
        JOIN v_stoc_produse s USING(produs_id)
        ORDER BY p.denumire
    """)
    st.dataframe(df, use_container_width=True, hide_index=True)
    st.subheader("Modifică prețul unui produs")
    if not df.empty:
        selected = st.selectbox("Produs", df["produs_id"].tolist(),
                                format_func=lambda x: df.loc[df.produs_id == x, "denumire"].iloc[0])
        new_price = st.number_input("Preț nou (lei)", min_value=0.0, value=10.0, step=0.5)
        if st.button("Actualizează prețul"):
            with conn.cursor() as cur:
                cur.execute("UPDATE produse SET pret_vanzare=%s WHERE produs_id=%s", (new_price, int(selected)))
            conn.commit()
            st.success("Preț actualizat.")
            st.cache_data.clear()
            st.rerun()

with tab2:
    st.subheader("Adaugă produs")
    cats = read_df("SELECT categorie_id, denumire FROM categorii ORDER BY denumire")
    with st.form("new_product"):
        code = st.text_input("Cod produs")
        name = st.text_input("Denumire")
        substance = st.text_input("Substanță activă (opțional)")
        form = st.text_input("Formă farmaceutică")
        price = st.number_input("Preț de vânzare (lei)", min_value=0.0, value=10.0)
        min_stock = st.number_input("Stoc minim", min_value=0, value=5, step=1)
        category = st.selectbox("Categorie", cats["categorie_id"].tolist(),
                                format_func=lambda x: cats.loc[cats.categorie_id == x, "denumire"].iloc[0])
        submitted = st.form_submit_button("Salvează produsul")
        if submitted:
            if not code.strip() or not name.strip():
                st.error("Codul și denumirea sunt obligatorii.")
            else:
                try:
                    with conn.cursor() as cur:
                        cur.execute("""INSERT INTO produse
                            (cod_produs,denumire,substanta_activa,forma_farmaceutica,pret_vanzare,stoc_minim,categorie_id)
                            VALUES (%s,%s,%s,%s,%s,%s,%s)""",
                            (code.strip(), name.strip(), substance or None, form or None, price, min_stock, category))
                    conn.commit()
                    st.success("Produs adăugat.")
                except psycopg2.Error as e:
                    conn.rollback()
                    st.error(f"Nu s-a putut salva produsul: {e.pgerror}")

with tab3:
    st.subheader("Indicatori")
    totals = read_df("""
        SELECT COUNT(*) AS nr_produse,
               COALESCE(SUM(stoc_curent),0) AS unitati_in_stoc,
               COUNT(*) FILTER (WHERE stoc_curent < stoc_minim) AS produse_sub_prag
        FROM v_stoc_produse
    """)
    c1,c2,c3 = st.columns(3)
    c1.metric("Produse", int(totals.iloc[0]["nr_produse"]))
    c2.metric("Unități în stoc", int(totals.iloc[0]["unitati_in_stoc"]))
    c3.metric("Produse sub stoc minim", int(totals.iloc[0]["produse_sub_prag"]))
    st.subheader("Vânzări după produs")
    sales = read_df("""
        SELECT p.denumire, SUM(pv.cantitate) AS bucati,
               SUM(pv.cantitate*pv.pret_unitar) AS venit
        FROM pozitii_vanzare pv JOIN produse p USING(produs_id)
        JOIN vanzari v USING(vanzare_id)
        WHERE v.status='finalizata'
        GROUP BY p.denumire ORDER BY venit DESC
    """)
    st.dataframe(sales, use_container_width=True, hide_index=True)
