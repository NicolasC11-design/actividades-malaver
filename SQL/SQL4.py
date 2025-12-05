# ===========================
# 1) CONEXIÓN A POSTGRES Y CARGA DE DATOS
# ===========================
import pandas as pd
import psycopg2
from sqlalchemy import create_engine

# Conexión (ajusta usuario/contraseña/host/puerto)
conn = psycopg2.connect(
    dbname="escuela_psql",
    user="tu_usuario",
    password="tu_contraseña",
    host="localhost",
    port=5432
)

engine = create_engine('postgresql://tu_usuario:tu_contraseña@localhost:5432/escuela_psql')

# Consulta ejemplo: dataset para modelos
query = """
SELECT 
    e.id AS estudiante_id,
    e.edad,
    c.creditos,
    m.calificacion,
    m.fecha,
    m.asistencia,
    m.comentario,
    c.nombre AS curso_nombre
FROM estudiantes e
JOIN matriculas m ON e.id = m.estudiante_id
JOIN cursos c ON m.curso_codigo = c.codigo
WHERE m.calificacion IS NOT NULL
"""
df = pd.read_sql(query, conn)

# Mostrar resumen
print(df.head())
print(df.describe())

# ===========================
# 2) MODELO SIMPLE: REGRESIÓN LINEAL
# ===========================
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LinearRegression
from sklearn.metrics import mean_squared_error

# Seleccionar features y target
X = df[['edad', 'creditos']].fillna(0)
y = df['calificacion'].astype(float)

# Dividir
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

# Entrenar
modelo_lr = LinearRegression()
modelo_lr.fit(X_train, y_train)

# Predecir y evaluar
y_pred = modelo_lr.predict(X_test)
error = mean_squared_error(y_test, y_pred, squared=False)  # RMSE
print(f"Error (RMSE) regresión lineal: {error:.3f}")

# Guardar modelo
import joblib
joblib.dump(modelo_lr, 'modelo_lr.pkl')

# ===========================
# 3) CLUSTERING (KMeans) - agrupar estudiantes similares
# ===========================
from sklearn.cluster import KMeans
import matplotlib.pyplot as plt

X_cluster = df[['edad', 'creditos']].fillna(0)
kmeans = KMeans(n_clusters=3, random_state=42)
df['cluster'] = kmeans.fit_predict(X_cluster)

# Visualizar (edad vs creditos)
plt.scatter(df['edad'], df['creditos'], c=df['cluster'], alpha=0.7)
plt.xlabel('Edad'); plt.ylabel('Créditos'); plt.title('Clusters de estudiantes')
plt.show()

# ===========================
# 4) RANDOM FOREST (clasificación o regresión según objetivo)
# ===========================
from sklearn.ensemble import RandomForestRegressor

# Modelo ejemplo (regresión para calificación)
rf = RandomForestRegressor(n_estimators=100, random_state=42)
rf.fit(X_train, y_train)
print("RF score (R2) on test:", rf.score(X_test, y_test))

# ===========================
# 5) DETECCIÓN DE ANOMALÍAS (IsolationForest)
# ===========================
from sklearn.ensemble import IsolationForest
iso = IsolationForest(contamination=0.1, random_state=42)
df['anomalia'] = iso.fit_predict(df[['calificacion','edad','asistencia']].fillna(0))
anomalías = df[df['anomalia'] == -1]
print("Anomalías detectadas:", len(anomalías))

# ===========================
# 6) SISTEMA DE RECOMENDACIÓN SIMPLE (cosine similarity)
# ===========================
from sklearn.metrics.pairwise import cosine_similarity
import numpy as np

pivot = df.pivot_table(index='estudiante_id', columns='curso_nombre', values='calificacion', fill_value=0)
similarity_matrix = cosine_similarity(pivot)
def recomendar_cursos(estudiante_id, top_n=3):
    idx = list(pivot.index).index(estudiante_id)
    sims = similarity_matrix[idx]
    similar_idx = np.argsort(sims)[-6:-1]
    cursos_tomados = set(pivot.columns[pivot.loc[estudiante_id] > 0])
    cursos_no_tomados = set(pivot.columns) - cursos_tomados
    recomendaciones = {}
    for curso in cursos_no_tomados:
        score = 0
        for sim in similar_idx:
            score += sims[sim] * pivot.iloc[sim][curso]
        recomendaciones[curso] = score
    return sorted(recomendaciones.items(), key=lambda x: x[1], reverse=True)[:top_n]

# Ejemplo:
# print(recomendar_cursos(1))

# ===========================
# 7) SERIES TEMPORALES (Prophet ejemplo)
# ===========================
# Requiere prophet/prophet instalado. Preparar df_prophet con columnas ds (fecha) y y (valor)
try:
    from prophet import Prophet
    df_ts = df.groupby('fecha').agg(promedio_calificacion=('calificacion','mean')).reset_index().rename(columns={'fecha':'ds','promedio_calificacion':'y'})
    m = Prophet()
    m.fit(df_ts)
    future = m.make_future_dataframe(periods=180,freq='D')
    forecast = m.predict(future)
    fig1 = m.plot(forecast)
except Exception as e:
    print("Prophet no disponible o error al ejecutar:", e)

# ===========================
# 8) NLP: ANALISIS DE SENTIMIENTO (transformers)
# ===========================
try:
    from transformers import pipeline
    sentiment_analyzer = pipeline("sentiment-analysis", model="nlptown/bert-base-multilingual-uncased-sentiment")
    comentarios = df[df['comentario'].notna()]['comentario'].tolist()
    resultados_sent = [sentiment_analyzer(c)[0] for c in comentarios[:10]]  # evaluar las primeras 10 por ejemplo
    print(resultados_sent)
except Exception as e:
    print("Transformers/sentiment no disponible:", e)

# ===========================
# 9) ETL: ejemplo limpieza y carga
# ===========================
from sklearn.impute import SimpleImputer
from sklearn.preprocessing import StandardScaler, OneHotEncoder

# Suponiendo df_raw extraído de otra BD
df_raw = df.copy()
# Imputar edades faltantes
imputer = SimpleImputer(strategy='mean')
df_raw['edad'] = imputer.fit_transform(df_raw[['edad']])
# Normalizar
scaler = StandardScaler()
df_raw[['edad','creditos']] = scaler.fit_transform(df_raw[['edad','creditos']])
# Codificar categorical (departamento/curso)
encoder = OneHotEncoder(sparse=False, handle_unknown='ignore')
if 'curso_nombre' in df_raw.columns:
    encoded = encoder.fit_transform(df_raw[['curso_nombre']])
    df_encoded = pd.DataFrame(encoded, columns=encoder.get_feature_names_out(['curso']))
    df_final = pd.concat([df_raw.reset_index(drop=True), df_encoded], axis=1)
else:
    df_final = df_raw

# Cargar a tabla destino (ejemplo)
# df_final.to_sql('estudiantes_procesados', engine, if_exists='append', index=False, method='multi')

# ===========================
# 10) DESPLIEGUE: API FLASK (esqueleto)
# ===========================
from flask import Flask, request, jsonify
app = Flask(__name__)
# cargar modelo (ejemplo)
# modelo = joblib.load('modelo_lr.pkl')

@app.route('/predict', methods=['POST'])
def predict_api():
    data = request.json
    # validar campos y convertir a features
    # features = ...
    # pred = modelo.predict(features)
    return jsonify({'status':'ok','msg':'Aquí iría la predicción'})

# Para ejecutar: app.run(host='0.0.0.0',port=5000)

# ===========================
# FIN PARTE PYTHON
# ===========================
