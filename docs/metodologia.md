# Metodología del proyecto

## 1. Enfoque analítico

El proyecto utiliza un enfoque de análisis descriptivo y exploratorio para estudiar el rendimiento comercial de los vendedores del marketplace Olist.

El proceso combina consultas SQL para obtener métricas desde una base de datos relacional, Python para el análisis y la segmentación, y Tableau para comunicar los resultados.

## 2. Fuente de datos y población analizada

Se utilizaron las tablas del dataset público de Olist, almacenadas en PostgreSQL.

La base de datos contiene información sobre vendedores, clientes, pedidos, productos, artículos de pedidos, pagos, reseñas y geolocalización.

Para el análisis de rendimiento se consideraron los pedidos cuyo estado es `delivered`.

La población analizada comprende 2.970 vendedores con al menos un pedido entregado. Aunque el dataset contiene 3.095 vendedores registrados, se excluyeron 125 que no tenían pedidos entregados.

## 3. Preparación y transformación de datos

Se utilizó PostgreSQL para relacionar las tablas y calcular métricas comerciales por vendedor.

Se creó la vista `vw_seller_performance`, que consolida la información de vendedores y artículos de pedidos entregados.

Las métricas calculadas fueron:

- **Pedidos:** cantidad de pedidos distintos entregados asociados al vendedor.
- **Unidades vendidas:** cantidad de registros de artículos de pedidos asociados al vendedor.
- **Ventas de productos:** suma del precio de los productos vendidos, sin incluir el costo de envío.
- **Venta promedio por pedido:** ventas de productos divididas por la cantidad de pedidos distintos del vendedor.

Los resultados de la vista se utilizaron posteriormente como entrada para el análisis en Python.

## 4. Análisis y segmentación

Se utilizó Python y las bibliotecas Pandas, NumPy y Scikit-learn.

Para la segmentación se aplicó el algoritmo K-Means, utilizando tres variables:

- Cantidad de pedidos.
- Ventas de productos.
- Venta promedio por pedido.

Las variables fueron transformadas mediante logaritmo y posteriormente estandarizadas para reducir el efecto de las diferencias de escala.

Se evaluaron distintas cantidades de clusters mediante el coeficiente Silhouette.

Se seleccionó una solución de tres segmentos considerando también la distribución y la interpretabilidad comercial de los grupos. Esta decisión no corresponde al máximo Silhouette observado: la solución de dos clusters obtuvo 0,394, mientras que la de tres obtuvo 0,387.

Los resultados se interpretaron a partir de las características de cada grupo y se asignaron nombres descriptivos.

## 5. Visualización

Los resultados de la segmentación se exportaron a CSV y se conectaron a Tableau Public.

Se construyó un dashboard ejecutivo con indicadores de distribución de vendedores, ventas totales de productos y ticket promedio por segmento.

## 6. Validación

Se realizaron comprobaciones sobre la consistencia de las métricas comerciales, la integridad de las relaciones entre tablas y la clasificación final de vendedores.

La vista SQL fue contrastada con cálculos independientes sobre las tablas originales, sin diferencias en las métricas evaluadas.

El archivo final de segmentación contiene 2.970 registros, sin vendedores duplicados ni registros sin clasificación, distribuidos en tres segmentos.

## 7. Limitaciones metodológicas

- El análisis considera únicamente pedidos entregados.
- La segmentación utiliza variables comerciales de volumen y valor, sin incorporar dimensiones de puntualidad, cancelaciones o satisfacción del cliente.
- K-Means identifica agrupaciones estadísticas exploratorias; los segmentos no representan categorías objetivas o permanentes de desempeño.
- La elección de tres clusters priorizó la interpretación y distribución de los grupos, aunque dos clusters obtuvieron un Silhouette ligeramente superior.
- Los resultados describen el comportamiento histórico disponible y no constituyen predicciones de ventas futuras.

## 8. Herramientas

- PostgreSQL: consultas y transformación de datos.
- Python: análisis y segmentación.
- Pandas y NumPy: procesamiento de datos.
- Scikit-learn: modelamiento K-Means.
- Tableau Public: visualización.
- Jupyter Notebook: entorno de desarrollo y análisis.