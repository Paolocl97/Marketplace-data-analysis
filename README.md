# Olist Marketplace Analytics

![Dashboard Olist](docs/images/dashboard-olist-preview.png)

**Análisis exploratorio, rendimiento comercial y segmentación de vendedores de un marketplace brasileño.**

[Ver dashboard interactivo en Tableau Public](https://public.tableau.com/views/Libro1_17969369702770/Dashboard1?:language=es-ES&publish=yes)

---

## Descripción del proyecto

Proyecto de análisis de datos desarrollado sobre el marketplace brasileño Olist. El objetivo es estudiar el rendimiento comercial de los vendedores, identificar patrones de comportamiento y generar información útil para la toma de decisiones mediante análisis exploratorio, SQL, Machine Learning y visualización de datos.

## Objetivo del proyecto

Analizar el desempeño de los vendedores a partir de sus pedidos entregados, utilizando métricas comerciales y técnicas de segmentación para identificar distintos perfiles de actividad y volumen de ventas.

## Alcance del análisis

- Análisis exploratorio de datos (EDA).
- Análisis de pedidos, clientes, productos, pagos, reseñas y vendedores.
- Exploración y evaluación de calidad de datos.
- Construcción de consultas y vistas analíticas en PostgreSQL.
- Análisis del rendimiento comercial de los vendedores.
- Segmentación de vendedores mediante K-Means.
- Visualización de resultados mediante Tableau Public.

## Dashboard interactivo

El dashboard permite explorar los principales resultados de la segmentación de vendedores.

**[Abrir dashboard en Tableau Public](https://public.tableau.com/views/Libro1_17969369702770/Dashboard1?:language=es-ES&publish=yes)**

También puedes descargar el archivo empaquetado de Tableau incluido en este repositorio:

`olist_segmentacion_vendedores.twbx`

## Resultados principales

Se analizaron **2.970 vendedores** con al menos un pedido entregado y se identificaron tres segmentos mediante K-Means.

| Segmento | Vendedores | Distribución |
|---|---:|---:|
| Baja actividad | 1.284 | 43,23 % |
| Alto volumen | 859 | 28,92 % |
| Alto ticket | 827 | 27,85 % |
| **Total** | **2.970** | **100 %** |

**Ventas de productos analizadas:** aproximadamente R$ 13,22 millones.

### Interpretación de los segmentos

- **Baja actividad:** vendedores con menor frecuencia de pedidos y menor volumen de ventas.
- **Alto volumen:** vendedores con mayor cantidad de pedidos y unidades comercializadas.
- **Alto ticket:** vendedores caracterizados por un mayor valor promedio por pedido.

Los nombres representan interpretaciones de los grupos identificados por el algoritmo. La segmentación es exploratoria y no constituye una clasificación definitiva del desempeño de los vendedores.

## Metodología

El proyecto combina herramientas de análisis de datos, procesamiento y visualización.

1. **Exploración y preparación:** revisión de las fuentes de datos y comprensión de las relaciones entre tablas.
2. **Calidad de datos:** identificación de valores nulos, duplicados, anomalías e integridad referencial.
3. **Análisis SQL:** construcción de consultas y vistas analíticas en PostgreSQL.
4. **Análisis con Python:** procesamiento, análisis exploratorio y preparación de variables.
5. **Segmentación:** aplicación de K-Means utilizando transformación logarítmica y estandarización de variables.
6. **Evaluación e interpretación:** comparación de alternativas de segmentación y análisis de los perfiles obtenidos.
7. **Visualización:** comunicación de los resultados mediante un dashboard en Tableau Public.

Para más detalles, consulta `docs/metodologia.md`.

## Tecnologías utilizadas

| Tecnología | Aplicación |
|---|---|
| PostgreSQL | Consultas, transformación y análisis de datos |
| Python | Procesamiento y análisis exploratorio |
| Pandas y NumPy | Manipulación y transformación de datos |
| Scikit-learn | Modelamiento y segmentación K-Means |
| Matplotlib y Seaborn | Visualización exploratoria |
| Tableau Public | Dashboard interactivo |
| Jupyter Notebook | Desarrollo y documentación del análisis |
| Git y GitHub | Control de versiones y publicación |

## Estructura del proyecto

```text
Marketplace-data-analysis/
│
├── data/
│   ├── raw/                  # Datos originales
│   ├── processed/            # Datos procesados
│   └── README.md             # Fuente y licencia de los datos
│
├── docs/
│   ├── images/               # Imágenes del proyecto
│   ├── metodologia.md
│   ├── auditoria_calidad_datos.md
│   └── conclusiones_y_recomendaciones.md
│
├── notebooks/
│   └── analisis_marketplace_reorganizado.ipynb
│
├── sql/
│   ├── 01_exploracion.sql
│   ├── 02_vistas_analiticas.sql
│   └── 03_Auditoria_datos.sql
│
├── olist_segmentacion_vendedores.twbx
├── requirements.txt
├── .gitignore
└── README.md
```

## Instalación y configuración

### Requisitos

- Python 3.14.
- PostgreSQL 19.
- Git.
- Jupyter Notebook.

### 1. Clonar el repositorio

```bash
git clone https://github.com/Paolocl97/Marketplace-data-analysis.git
cd Marketplace-data-analysis
```

### 2. Crear un entorno virtual

```bash
python3 -m venv .venv
source .venv/bin/activate
```

### 3. Instalar dependencias

```bash
pip install -r requirements.txt
```

### 4. Configurar PostgreSQL

Crear una base de datos llamada `olist` e importar los archivos CSV originales de `data/raw/` en sus respectivas tablas.

Ejecutar los scripts SQL en el siguiente orden:

1. `sql/01_exploracion.sql`
2. `sql/02_vistas_analiticas.sql`
3. `sql/03_Auditoria_datos.sql`

### 5. Configurar variables de entorno

Crear un archivo `.env` en la raíz del proyecto:

```env
DB_USER=tu_usuario
DB_PASSWORD=tu_contraseña
DB_HOST=localhost
DB_PORT=5432
DB_NAME=olist
```

No publicar este archivo ni compartir credenciales.

### 6. Ejecutar el análisis

Abrir Jupyter Notebook y ejecutar:

`notebooks/analisis_marketplace_reorganizado.ipynb`

## Documentación adicional

- `docs/metodologia.md`: metodología y decisiones del análisis.
- `docs/auditoria_calidad_datos.md`: resultados de la revisión de calidad de datos.
- `docs/conclusiones_y_recomendaciones.md`: interpretación de resultados y recomendaciones.

## Limitaciones del análisis

- El análisis de rendimiento y la segmentación consideran vendedores con al menos un pedido entregado. De los 3.095 vendedores registrados, 2.970 cumplen este criterio.
- Las ventas corresponden al valor de los productos y no incluyen el costo de envío.
- No se dispone de información de costos ni márgenes de rentabilidad.
- La segmentación K-Means es exploratoria y depende de las variables seleccionadas y del procesamiento aplicado.
- Los resultados corresponden al período histórico cubierto por el dataset y no representan información en tiempo real.

## Fuente de datos y licencia

**Dataset:** Brazilian E-Commerce Public Dataset by Olist.

**Fuente:** [Kaggle – Olist Brazilian E-Commerce](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

**Publicador:** Olist.

**Licencia del dataset:** CC BY-NC-SA 4.0.

Los datos originales y procesados incluidos en este repositorio se utilizan respetando las condiciones de atribución y licencia correspondientes. Este proyecto es independiente y no está afiliado ni respaldado por Olist.

Para más información sobre la fuente y atribución, consulta `data/README.md`.

---

**Proyecto desarrollado con fines educativos y de portafolio profesional en Data Analytics y Business Intelligence.**