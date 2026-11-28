# Olist E-Commerce Retention, RFM & Churn Analytics

Análisis *end-to-end* de retención por cohortes, segmentación RFM y predicción de *churn* sobre el dataset público de *e-commerce* de Olist (Brasil, 2016–2018), utilizando PostgreSQL, SQLAlchemy, Python y scikit-learn.

## Estructura del proyecto

```text
olist-retention-analytics/
├── data/raw/                        # Archivos CSV originales de Olist (ignorados en git)
├── notebooks/
│   ├── 01_cohortes_retencion.ipynb  # Carga desde PostgreSQL, validación y matriz de cohortes
│   └── 02_rfm_churn.ipynb           # Segmentación RFM, etiqueta temporal y modelos baseline
├── src/
│   └── db.py                        # Conexión segura a PostgreSQL con python-dotenv y SQLAlchemy
├── sql/                             # Scripts y vistas analíticas (analytics.vw_orders_summary)
├── .env.example                     # Plantilla de variables de entorno
├── .gitignore
└── README.md
```

## Flujo de trabajo y hallazgos principales

1. **Preparación y conexión (`src/db.py` + `.env`)**
   - Extracción de **96,478 órdenes entregadas** (`delivered`) correspondientes a **93,358 clientes únicos** (`customer_unique_id`) entre **2016-09-15** y **2018-08-29**.
   - Gestión segura de credenciales mediante variables de entorno (`.env` excluido del repositorio).

2. **Análisis de cohortes y retención (`01_cohortes_retencion.ipynb`)**
   - Cohorte definida por el mes de primera compra entregada (`cohort_month`) y evolución mensual (`cohort_index`).
   - **Hallazgo:** la retención mensual es baja (típicamente entre **0.1% y 0.7%**), reflejando un *marketplace* con alta proporción de compras puntuales o espaciadas.

3. **Segmentación RFM y predicción de churn (`02_rfm_churn.ipynb`)**
   - **Frecuencia:** ~97.0% de los clientes únicos registran 1 sola compra entregada; la mediana de recencia al cierre (`2018-08-30`) es de **219 días**.
   - **Definición de churn sin *data leakage*:** corte histórico al **2018-05-31** (75,387 clientes) y ventana futura de **90 días** (`churn = 1` si no hay nueva compra entregada en ese periodo), resultando en un desbalance extremo (**99.44% churn = 1** vs. **0.56% churn = 0**).
   - **Modelos *baseline*:** Regresión Logística (`ROC-AUC: 0.6020`) y Random Forest (`ROC-AUC: 0.5856`) con `class_weight="balanced"` y división estratificada. En la Regresión Logística, `avg_order_value` y `recency_days` empujan hacia `churn = 1`, mientras que `monetary` y `total_items` pesan en sentido opuesto.

## Cómo ejecutar el proyecto

1. Configura tus variables de entorno copiando `.env.example` a `.env` y completando las credenciales de PostgreSQL.
2. Verifica que existan las vistas analíticas en la base de datos (`analytics.vw_orders_summary`).
3. Ejecuta los *notebooks* en orden (`01_cohortes_retencion.ipynb` y `02_rfm_churn.ipynb`) con el entorno de Python configurado.