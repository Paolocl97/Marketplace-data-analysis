# Auditoría de calidad de datos

## 1. Objetivo

Evaluar la consistencia e integridad de las principales tablas del dataset Olist antes de utilizar sus datos en el análisis comercial y la segmentación de vendedores.

La revisión consideró valores nulos, duplicados, unicidad de identificadores, integridad referencial y anomalías en variables relevantes.

## 2. Integridad referencial

Se comprobaron seis relaciones entre tablas:

- `orders.customer_id` → `customers.customer_id`
- `order_items.order_id` → `orders.order_id`
- `order_items.product_id` → `products.product_id`
- `order_items.seller_id` → `sellers.seller_id`
- `order_payments.order_id` → `orders.order_id`
- `order_reviews.order_id` → `orders.order_id`

**Resultado:** no se encontraron registros huérfanos en las relaciones evaluadas.

Sin embargo, la inspección del esquema mostró que las tablas no tenían restricciones declaradas de clave primaria, clave foránea o unicidad. Por lo tanto, la integridad se comprobó mediante consultas, pero no estaba garantizada por restricciones de la base de datos.

## 3. Valores nulos

Se revisaron los valores faltantes en las principales tablas.

### Reseñas

La tabla `order_reviews` contiene 99.224 registros.

- `review_comment_title`: 87.656 valores nulos (88,34%).
- `review_comment_message`: 58.247 valores nulos (58,70%).

La ausencia de comentarios escritos no implica necesariamente que la reseña sea inválida, ya que existen puntuaciones sin texto asociado.

### Productos

La tabla `products` contiene 32.951 registros.

Se encontraron:

- 610 valores nulos en `product_name_lenght`.
- 610 valores nulos en `product_description_lenght`.
- 610 valores nulos en `product_photos_qty`.
- 2 valores nulos en `product_weight_g`.
- 2 valores nulos en cada una de las dimensiones `product_length_cm`, `product_height_cm` y `product_width_cm`.

No se imputaron ni eliminaron estos registros, porque no eran necesarios para las métricas principales de segmentación.

### Otras tablas

En las columnas revisadas de `orders`, `customers`, `sellers`, `order_items`, `order_payments`, `category_translation` y `geolocation` no se encontraron valores nulos.

## 4. Duplicados y unicidad

Se verificaron las claves e identificadores de las principales tablas.

Los identificadores de pedidos, clientes, vendedores y productos no presentaron duplicados en las comprobaciones realizadas.

También se comprobó la unicidad de las claves compuestas de `order_items` y `order_payments`.

### Reseñas

Se encontraron 99.224 registros y 98.410 identificadores `review_id` distintos.

Existen 789 grupos de identificadores repetidos, asociados a pedidos diferentes. No se encontraron filas completamente idénticas en todas las columnas.

Esto indica que `review_id` no debe asumirse como una clave única confiable en esta fuente.

### Geolocalización

La tabla `geolocation` contiene 1.000.163 registros.

Se identificaron 738.016 combinaciones distintas de los campos geográficos revisados. Se encontraron 128.264 grupos con duplicados, que representan 262.147 filas adicionales respecto de las combinaciones únicas.

También se observaron inconsistencias potenciales entre códigos postales, ciudades, estados y coordenadas.

No se realizó una depuración geográfica exhaustiva porque esta tabla no era necesaria para la segmentación principal.

## 5. Anomalías en variables económicas

En `order_payments` se identificaron:

- 9 registros con `payment_value` igual a cero.
- 6 correspondían a pagos de tipo voucher.
- 3 correspondían a registros `not_defined`.
- 2 registros de tarjeta de crédito presentaban cero cuotas, pese a tener valores positivos.

No se encontraron valores negativos en las variables económicas revisadas de precios, fletes y pagos.

Tampoco se encontraron puntuaciones fuera del rango de 1 a 5 en `review_score`.

Estos registros se conservaron y se documentaron como anomalías de la fuente, sin asumir que debían eliminarse automáticamente.

## 6. Limitaciones estructurales

Se identificaron dos aspectos adicionales:

- Algunas fechas de pedidos y fechas límite de envío están almacenadas como texto (`VARCHAR`) en lugar de tipos de fecha.
- Algunas variables económicas utilizan tipos de punto flotante (`REAL`), en lugar de tipos decimales apropiados para cálculos financieros exactos.

Estos aspectos deberían considerarse en una implementación productiva, especialmente si se desarrollan análisis temporales o conciliaciones financieras de alta precisión.

## 7. Decisiones adoptadas

Para este proyecto se decidió:

- Conservar los datos originales.
- No eliminar registros únicamente por presentar valores nulos.
- No modificar manualmente anomalías sin una regla de negocio verificable.
- Excluir del análisis de vendedores a quienes no tenían pedidos entregados, debido al alcance definido.
- Validar las métricas de rendimiento mediante cálculos independientes sobre las tablas originales.
- Documentar los problemas que podrían afectar análisis futuros.

## 8. Conclusión

Las comprobaciones realizadas no detectaron problemas de integridad referencial en las relaciones evaluadas ni diferencias entre las métricas de la vista analítica y su recálculo independiente.

Sin embargo, se identificaron limitaciones en la unicidad de algunos identificadores, duplicados geográficos, valores faltantes y anomalías en registros de pagos.

Estas observaciones no invalidan automáticamente el análisis de segmentación, pero deben considerarse al ampliar el proyecto hacia análisis de reseñas, geografía, pagos o cumplimiento logístico.

La auditoría realizada tiene un alcance acotado y no constituye una certificación integral de calidad de todo el dataset.