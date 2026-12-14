
# Olist Marketplace Analytics

Proyecto de análisis de datos desarrollado sobre el marketplace brasileño Olist. El objetivo es estudiar el rendimiento comercial de los vendedores, identificar patrones de comportamiento y generar información útil para la toma de decisiones mediante análisis exploratorio, SQL, Machine Learning y visualización de datos.

## Objetivo del proyecto

Analizar el desempeño de los vendedores a partir de sus pedidos entregados, utilizando métricas comerciales y técnicas de segmentación para identificar distintos perfiles de actividad y volumen de ventas.

## Alcance del análisis

- Análisis exploratorio de datos (EDA).
- Análisis de pedidos, clientes, productos, pagos, reseñas y vendedores.
- Exploración y validación de calidad de datos.
- Construcción de vistas analíticas mediante PostgreSQL.
- Cálculo de pedidos, unidades vendidas, ventas de productos y ticket promedio por vendedor.
- Segmentación exploratoria de vendedores mediante K-Means.
- Visualización de resultados mediante Tableau.

## Tecnologías utilizadas

- **PostgreSQL:** consultas SQL, transformación y agregación de datos.
- **Python:** análisis exploratorio, preparación de datos y Machine Learning.
- **Pandas y NumPy:** manipulación y procesamiento de datos.
- **Scikit-learn:** implementación y evaluación de K-Means.
- **Matplotlib y Seaborn:** visualización y exploración de datos.
- **Tableau Public:** visualización y comunicación de resultados.
- **Jupyter Notebook:** desarrollo y documentación del análisis.

## Resultados principales

Se analizaron 2.970 vendedores con al menos un pedido entregado, agrupados en tres segmentos exploratorios:

| Segmento | Vendedores | Participación |
|---|---:|---:|
| Baja actividad | 1.284 | 43,23 % |
| Alto volumen | 859 | 28,92 % |
| Alto ticket | 827 | 27,85 % |
| **Total** | **2.970** | **100 %** |

El análisis considera aproximadamente R$13,22 millones en ventas de productos correspondientes a pedidos entregados.

Los segmentos representan patrones de comportamiento identificados mediante K-Means y no categorías definitivas de desempeño.

## Estructura del proyecto

```text
Marketplace/
├── data/
│   ├── raw/
│   ├── processed/
│   └── README.md
├── docs/
│   ├── auditoria_calidad_datos.md
│   ├── conclusiones_y_recomendaciones.md
│   └── metodologia.md
├── notebooks/
│   └── analisis_marketplace_reorganizado.ipynb
├── sql/
│   ├── 01_exploracion.sql
│   ├── 02_vistas_analiticas.sql
│   └── 03_Auditoria_datos.sql
├── src/
├── .gitignore
├── README.md
├── requirements.txt
└── olist_segmentacion_vendedores.twbx
```

## Instalación y configuración

### Requisitos previos

- Python 3.14
- PostgreSQL 19
- Git

### 1. Clonar el repositorio

```bash
git clone URL_DEL_REPOSITORIO
cd Marketplace
```

### 2. Crear y activar el entorno virtual

```bash
python -m venv .venv
source .venv/bin/activate
```

### 3. Instalar dependencias

```bash
pip install -r requirements.txt
```

### 4. Configurar PostgreSQL

Crear una base de datos llamada `olist` en PostgreSQL.

Importar los archivos CSV originales ubicados en `data/raw/` en sus respectivas tablas.

Ejecutar los scripts SQL de la carpeta `sql/` en el siguiente orden:

1. `01_exploracion.sql`
2. `02_vistas_analiticas.sql`
3. `03_Auditoria_datos.sql`

### 5. Configurar las credenciales

Crear un archivo `.env` en la raíz del proyecto con las credenciales de PostgreSQL:

```env
DB_USER=tu_usuario
DB_PASSWORD=tu_contraseña
DB_HOST=localhost
DB_PORT=5432
DB_NAME=olist
```

No compartir este archivo ni subirlo a GitHub.

### 6. Ejecutar el análisis

Abrir Jupyter Notebook desde la carpeta raíz del proyecto:

```bash
jupyter notebook
```

Abrir `notebooks/analisis_marketplace_reorganizado.ipynb` y ejecutar las celdas en orden.

El notebook realiza el análisis exploratorio, consulta la vista de rendimiento de vendedores, entrena el modelo K-Means y genera el archivo procesado de segmentación.

## Visualización en Tableau

El proyecto incluye el archivo empaquetado `olist_segmentacion_vendedores.twbx`, que contiene el dashboard de segmentación y rendimiento de vendedores.

Puede abrirse utilizando Tableau Desktop o Tableau Public.

## Documentación

En la carpeta `docs/` se encuentran:

- **metodologia.md:** enfoque, preparación de datos y metodología de segmentación.
- **auditoria_calidad_datos.md:** controles de calidad, anomalías y limitaciones identificadas.
- **conclusiones_y_recomendaciones.md:** interpretación de los segmentos y propuestas de acción.

## Consideraciones y limitaciones

- El análisis de segmentación considera únicamente vendedores con al menos un pedido entregado.
- Se excluyen 125 vendedores registrados que no tienen pedidos entregados.
- Las ventas consideradas corresponden al valor de los productos y no incluyen el costo de envío.
- No se dispone de información suficiente para calcular márgenes de rentabilidad.
- La segmentación tiene carácter exploratorio y depende de las variables seleccionadas y de los parámetros del modelo.
- Los resultados representan información histórica del dataset y no datos en tiempo real.

## Fuente de datos y licencia

Dataset original: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).

Publicado por Olist en Kaggle.

Licencia de los datos: [Creative Commons BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).

Los datos originales y derivados se comparten respetando las condiciones de dicha licencia. Este proyecto no está afiliado ni cuenta con el respaldo oficial de Olist.

---

**Proyecto desarrollado con fines de aprendizaje y demostración de competencias en Data Analytics y Business Intelligence.**
