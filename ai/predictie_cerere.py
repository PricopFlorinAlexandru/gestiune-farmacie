"""
Flux didactic IA: extrage vânzările agregate din PostgreSQL, pregătește datele,
antrenează un model RandomForest și salvează predicția pentru ziua următoare.
Predicțiile sunt orientative și nu înlocuiesc decizia farmacistului.
"""
import os
import psycopg2
import pandas as pd
from sklearn.ensemble import RandomForestRegressor
from sklearn.metrics import mean_absolute_error
from sklearn.model_selection import train_test_split

DB_URL = os.getenv("DATABASE_URL")
if not DB_URL:
    raise SystemExit("Setează DATABASE_URL înainte de rulare.")

with psycopg2.connect(DB_URL) as conn:
    data = pd.read_sql_query("""
        SELECT produs_id, data_vanzare, cantitate_vanduta
        FROM v_vanzari_zilnice_produs
        ORDER BY produs_id, data_vanzare
    """, conn)

if data.empty:
    raise SystemExit("Nu există date de vânzări. Rulează mai întâi 02_seed.sql.")

data["data_vanzare"] = pd.to_datetime(data["data_vanzare"])
data["zi_saptamana"] = data["data_vanzare"].dt.dayofweek
data["luna"] = data["data_vanzare"].dt.month
data["zi_an"] = data["data_vanzare"].dt.dayofyear
data = data.dropna(subset=["produs_id", "cantitate_vanduta"])

X = data[["produs_id", "zi_saptamana", "luna", "zi_an"]]
y = data["cantitate_vanduta"]

if len(data) >= 5:
    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.25, random_state=42
    )
else:
    X_train, X_test, y_train, y_test = X, X, y, y

model = RandomForestRegressor(n_estimators=100, random_state=42)
model.fit(X_train, y_train)
pred_test = model.predict(X_test)
mae = mean_absolute_error(y_test, pred_test)

tomorrow = pd.Timestamp.today().normalize() + pd.Timedelta(days=1)
rows = []
for product_id in sorted(data["produs_id"].unique()):
    sample = pd.DataFrame([{
        "produs_id": product_id,
        "zi_saptamana": tomorrow.dayofweek,
        "luna": tomorrow.month,
        "zi_an": tomorrow.dayofyear
    }])
    prediction = max(0.0, float(model.predict(sample)[0]))
    rows.append((int(product_id), tomorrow.date(), round(prediction, 2),
                 "RandomForestRegressor"))

with psycopg2.connect(DB_URL) as conn:
    with conn.cursor() as cur:
        for product_id, pred_date, quantity, model_name in rows:
            cur.execute("""
                INSERT INTO predictii_ia(produs_id,data_predictie,cantitate_estimata,model)
                VALUES (%s,%s,%s,%s)
            """, (product_id, pred_date, quantity, model_name))

print(f"Rânduri de antrenare: {len(data)}")
print(f"MAE pe setul de test: {mae:.3f} unități")
print(f"Predicții salvate în predictii_ia: {len(rows)}")
print("Interpretare: MAE reprezintă eroarea absolută medie; setul demonstrativ este mic,")
print("deci rezultatul este educațional și nu trebuie folosit pentru aprovizionare reală.")
