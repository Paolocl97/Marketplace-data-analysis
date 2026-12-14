
SELECT
    table_schema,
    table_name,
    pg_size_pretty(
        pg_total_relation_size(
            quote_ident(table_schema) || '.' || quote_ident(table_name)
        )
    ) AS tamanio,
    (
        SELECT reltuples::BIGINT
        FROM pg_class
        WHERE oid = (
            quote_ident(table_schema) || '.' || quote_ident(table_name)
        )::regclass
    ) AS filas_estimadas
FROM information_schema.tables
WHERE table_type = 'BASE TABLE'
  AND table_schema NOT IN ('pg_catalog', 'information_schema')
ORDER BY table_schema, table_name;



SELECT 'category_translation' AS tabla, COUNT(*) AS registros FROM public.category_translation
UNION ALL
SELECT 'customers', COUNT(*) FROM public.customers
UNION ALL
SELECT 'geolocation', COUNT(*) FROM public.geolocation
UNION ALL
SELECT 'order_items', COUNT(*) FROM public.order_items
UNION ALL
SELECT 'order_payments', COUNT(*) FROM public.order_payments
UNION ALL
SELECT 'order_reviews', COUNT(*) FROM public.order_reviews
UNION ALL
SELECT 'orders', COUNT(*) FROM public.orders
UNION ALL
SELECT 'products', COUNT(*) FROM public.products
UNION ALL
SELECT 'sellers', COUNT(*) FROM public.sellers
ORDER BY tabla;



SELECT
    table_name,
    ordinal_position AS posicion,
    column_name AS columna,
    data_type AS tipo_dato,
    is_nullable AS permite_nulos
FROM information_schema.columns
WHERE table_schema = 'public'
ORDER BY table_name, ordinal_position;

-- ============================================================
-- AUDITORÍA: RESTRICCIONES DE INTEGRIDAD DE LA BASE DE DATOS
-- Objetivo: identificar las claves primarias, foráneas y
-- restricciones UNIQUE declaradas en el esquema public.
-- ============================================================

SELECT
    tc.table_name,              -- Tabla donde está definida la restricción
    tc.constraint_name,         -- Nombre de la restricción
    tc.constraint_type,         -- Tipo: PRIMARY KEY, FOREIGN KEY o UNIQUE
    kcu.column_name,            -- Columna afectada por la restricción
    ccu.table_name AS tabla_referenciada,       -- Tabla destino de la FK
    ccu.column_name AS columna_referenciada    -- Columna destino de la FK

FROM information_schema.table_constraints tc

-- Relacionamos la restricción con las columnas de la tabla
LEFT JOIN information_schema.key_column_usage kcu
    ON tc.constraint_name = kcu.constraint_name
    AND tc.constraint_schema = kcu.constraint_schema
    AND tc.table_name = kcu.table_name

-- Obtenemos la tabla y columna referenciadas por las claves foráneas
LEFT JOIN information_schema.constraint_column_usage ccu
    ON tc.constraint_name = ccu.constraint_name
    AND tc.constraint_schema = ccu.constraint_schema

-- Limitamos la revisión al esquema público
WHERE tc.table_schema = 'public'

-- Solo nos interesan estas tres clases de restricciones
AND tc.constraint_type IN ('PRIMARY KEY', 'FOREIGN KEY', 'UNIQUE')

-- Ordenamos los resultados para facilitar su lectura
ORDER BY
    tc.table_name,
    tc.constraint_type,
    kcu.ordinal_position;



-- ============================================================
-- AUDITORÍA DE CALIDAD: VALORES NULOS EN LA TABLA ORDERS
-- Objetivo: identificar campos que contienen valores NULL.
-- ============================================================

SELECT
    COUNT(*) AS total_registros, -- Total de pedidos analizados

    -- Identificadores y estado del pedido
    COUNT(*) FILTER (WHERE order_id IS NULL) AS order_id_nulos,
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS customer_id_nulos,
    COUNT(*) FILTER (WHERE order_status IS NULL) AS order_status_nulos,

    -- Fechas relevantes del ciclo del pedido
    COUNT(*) FILTER (WHERE order_purchase_timestamp IS NULL) AS fecha_compra_nula,
    COUNT(*) FILTER (WHERE order_approved_at IS NULL) AS fecha_aprobacion_nula,
    COUNT(*) FILTER (WHERE order_delivered_carrier_date IS NULL) AS fecha_entrega_transportista_nula,
    COUNT(*) FILTER (WHERE order_delivered_customer_date IS NULL) AS fecha_entrega_cliente_nula,
    COUNT(*) FILTER (WHERE order_estimated_delivery_date IS NULL) AS fecha_entrega_estimada_nula

FROM orders;

-- ============================================================
-- AUDITORÍA DE CALIDAD: VALORES NULOS EN CUSTOMERS
-- Objetivo: identificar campos sin información de clientes.
-- ============================================================

SELECT
    COUNT(*) AS total_registros, -- Total de clientes registrados

    -- Identificadores de clientes
    COUNT(*) FILTER (
        WHERE customer_id IS NULL
    ) AS customer_id_nulos,

    COUNT(*) FILTER (
        WHERE customer_unique_id IS NULL
    ) AS customer_unique_id_nulos,

    -- Información geográfica
    COUNT(*) FILTER (
        WHERE customer_zip_code_prefix IS NULL
    ) AS codigo_postal_nulo,

    COUNT(*) FILTER (
        WHERE customer_city IS NULL
    ) AS ciudad_nula,

    COUNT(*) FILTER (
        WHERE customer_state IS NULL
    ) AS estado_nulo

FROM customers;

-- ============================================================
-- AUDITORÍA DE CALIDAD: VALORES NULOS EN SELLERS
-- Objetivo: identificar información faltante de vendedores.
-- ============================================================

SELECT
    COUNT(*) AS total_registros, -- Total de vendedores

    -- Identificador del vendedor
    COUNT(*) FILTER (
        WHERE seller_id IS NULL
    ) AS seller_id_nulos,

    -- Información geográfica
    COUNT(*) FILTER (
        WHERE seller_zip_code_prefix IS NULL
    ) AS codigo_postal_nulo,

    COUNT(*) FILTER (
        WHERE seller_city IS NULL
    ) AS ciudad_nula,

    COUNT(*) FILTER (
        WHERE seller_state IS NULL
    ) AS estado_nulo

FROM sellers;

-- ============================================================
-- AUDITORÍA DE CALIDAD: VALORES NULOS EN PRODUCTS
-- Objetivo: detectar información faltante de los productos.
-- ============================================================

SELECT
    COUNT(*) AS total_registros, -- Total de productos

    -- Identificación y clasificación
    COUNT(*) FILTER (
        WHERE product_id IS NULL
    ) AS product_id_nulos,

    COUNT(*) FILTER (
        WHERE product_category_name IS NULL
    ) AS categoria_nula,

    -- Características descriptivas
    COUNT(*) FILTER (
        WHERE product_name_lenght IS NULL
    ) AS largo_nombre_nulo,

    COUNT(*) FILTER (
        WHERE product_description_lenght IS NULL
    ) AS largo_descripcion_nulo,

    COUNT(*) FILTER (
        WHERE product_photos_qty IS NULL
    ) AS cantidad_fotos_nula,

    -- Características físicas
    COUNT(*) FILTER (
        WHERE product_weight_g IS NULL
    ) AS peso_nulo,

    COUNT(*) FILTER (
        WHERE product_length_cm IS NULL
    ) AS largo_nulo,

    COUNT(*) FILTER (
        WHERE product_height_cm IS NULL
    ) AS alto_nulo,

    COUNT(*) FILTER (
        WHERE product_width_cm IS NULL
    ) AS ancho_nulo

FROM products;

-- ============================================================
-- AUDITORÍA DE CALIDAD: VALORES NULOS EN ORDER_ITEMS
-- Objetivo: detectar información faltante en las líneas
-- de productos asociados a cada pedido.
-- ============================================================

SELECT
    COUNT(*) AS total_registros, -- Total de líneas de pedido

    -- Identificadores y relaciones
    COUNT(*) FILTER (
        WHERE order_id IS NULL
    ) AS order_id_nulos,

    COUNT(*) FILTER (
        WHERE order_item_id IS NULL
    ) AS order_item_id_nulos,

    COUNT(*) FILTER (
        WHERE product_id IS NULL
    ) AS product_id_nulos,

    COUNT(*) FILTER (
        WHERE seller_id IS NULL
    ) AS seller_id_nulos,

    -- Fecha límite de envío
    COUNT(*) FILTER (
        WHERE shipping_limit_date IS NULL
    ) AS fecha_limite_envio_nula,

    -- ============================================================
-- AUDITORÍA DE CALIDAD: VALORES NULOS EN ORDER_PAYMENTS
-- Objetivo: identificar información faltante en los pagos.
-- ============================================================

SELECT
    COUNT(*) AS total_registros, -- Total de registros de pago

    -- Identificación del pedido y secuencia del pago
    COUNT(*) FILTER (
        WHERE order_id IS NULL
    ) AS order_id_nulos,

    COUNT(*) FILTER (
        WHERE payment_sequential IS NULL
    ) AS secuencia_pago_nula,

    -- Información del medio de pago
    COUNT(*) FILTER (
        WHERE payment_type IS NULL
    ) AS tipo_pago_nulo,

    COUNT(*) FILTER (
        WHERE payment_installments IS NULL
    ) AS cuotas_nulas,

    -- Importe del pago
    COUNT(*) FILTER (
        WHERE payment_value IS NULL
    ) AS valor_pago_nulo

FROM order_payments;

    -- Valores económicos
    COUNT(*) FILTER (
        WHERE price IS NULL
    ) AS precio_nulo,

    COUNT(*) FILTER (
        WHERE freight_value IS NULL
    ) AS costo_envio_nulo

FROM order_items;

-- ============================================================
-- AUDITORÍA DE CALIDAD: VALORES NULOS EN ORDER_REVIEWS
-- Objetivo: identificar información faltante en las reseñas.
-- ============================================================

SELECT
    COUNT(*) AS total_registros, -- Total de registros de reseñas

    -- Identificación de la reseña y del pedido
    COUNT(*) FILTER (
        WHERE review_id IS NULL
    ) AS review_id_nulos,

    COUNT(*) FILTER (
        WHERE order_id IS NULL
    ) AS order_id_nulos,

    -- Evaluación del cliente
    COUNT(*) FILTER (
        WHERE review_score IS NULL
    ) AS puntuacion_nula,

    -- Comentarios: pueden estar vacíos legítimamente
    COUNT(*) FILTER (
        WHERE review_comment_title IS NULL
    ) AS titulo_comentario_nulo,

    COUNT(*) FILTER (
        WHERE review_comment_message IS NULL
    ) AS mensaje_comentario_nulo,

    -- Fechas de creación y respuesta
    COUNT(*) FILTER (
        WHERE review_creation_date IS NULL
    ) AS fecha_creacion_nula,

    COUNT(*) FILTER (
        WHERE review_answer_timestamp IS NULL
    ) AS fecha_respuesta_nula

FROM order_reviews;

-- ============================================================
-- AUDITORÍA DE CALIDAD: VALORES NULOS EN CATEGORY_TRANSLATION
-- Objetivo: comprobar la integridad del diccionario que
-- relaciona las categorías originales con sus traducciones.
-- ============================================================

SELECT
    COUNT(*) AS total_registros, -- Total de categorías

    -- Nombre original de la categoría
    COUNT(*) FILTER (
        WHERE product_category_name IS NULL
    ) AS categoria_original_nula,

    -- Nombre traducido al inglés
    COUNT(*) FILTER (
        WHERE product_category_name_english IS NULL
    ) AS categoria_traducida_nula

FROM category_translation;

-- ============================================================
-- AUDITORÍA DE CALIDAD: VALORES NULOS EN GEOLOCATION
-- Objetivo: identificar registros con información geográfica
-- incompleta.
-- ============================================================

SELECT
    COUNT(*) AS total_registros, -- Total de registros geográficos

    -- Código postal
    COUNT(*) FILTER (
        WHERE geolocation_zip_code_prefix IS NULL
    ) AS codigo_postal_nulo,

    -- Coordenadas geográficas
    COUNT(*) FILTER (
        WHERE geolocation_lat IS NULL
    ) AS latitud_nula,

    COUNT(*) FILTER (
        WHERE geolocation_lng IS NULL
    ) AS longitud_nula,

    -- Información administrativa
    COUNT(*) FILTER (
        WHERE geolocation_city IS NULL
    ) AS ciudad_nula,

    COUNT(*) FILTER (
        WHERE geolocation_state IS NULL
    ) AS estado_nulo

FROM geolocation;


-- ============================================================
-- AUDITORÍA DE DUPLICADOS: TABLA ORDERS
-- Objetivo: verificar si order_id identifica de forma única
-- cada pedido.
-- ============================================================

SELECT
    order_id,                         -- Identificador del pedido
    COUNT(*) AS cantidad_registros    -- Veces que aparece

FROM orders

-- Agrupamos los registros por identificador
GROUP BY order_id

-- Mostramos únicamente los identificadores repetidos
HAVING COUNT(*) > 1

-- Ordenamos para facilitar la revisión
ORDER BY cantidad_registros DESC;

-- ============================================================
-- AUDITORÍA DE DUPLICADOS: TABLA CUSTOMERS
-- Objetivo: comprobar la unicidad de customer_id.
-- No evaluamos customer_unique_id porque puede repetirse.
-- ============================================================

SELECT
    customer_id,                      -- Identificador del registro
    COUNT(*) AS cantidad_registros    -- Veces que aparece

FROM customers

-- Agrupamos por identificador de cliente
GROUP BY customer_id

-- Filtramos únicamente los identificadores repetidos
HAVING COUNT(*) > 1

-- Mostramos primero los que más se repiten
ORDER BY cantidad_registros DESC;

-- ============================================================
-- AUDITORÍA DE DUPLICADOS: TABLA SELLERS
-- Objetivo: comprobar que cada vendedor tenga un identificador
-- único dentro de la tabla.
-- ============================================================

SELECT
    seller_id,                        -- Identificador del vendedor
    COUNT(*) AS cantidad_registros    -- Veces que aparece

FROM sellers

-- Agrupamos los registros por vendedor
GROUP BY seller_id

-- Mostramos únicamente los identificadores repetidos
HAVING COUNT(*) > 1

-- Ordenamos por cantidad de apariciones
ORDER BY cantidad_registros DESC;

-- ============================================================
-- AUDITORÍA DE DUPLICADOS: TABLA PRODUCTS
-- Objetivo: comprobar que cada producto tenga un identificador
-- único dentro de la tabla.
-- ============================================================

SELECT
    product_id,                       -- Identificador del producto
    COUNT(*) AS cantidad_registros    -- Veces que aparece

FROM products

-- Agrupamos los registros por producto
GROUP BY product_id

-- Mostramos únicamente los identificadores repetidos
HAVING COUNT(*) > 1

-- Ordenamos por cantidad de apariciones
ORDER BY cantidad_registros DESC;

-- ============================================================
-- AUDITORÍA DE DUPLICADOS: ORDER_ITEMS
-- Objetivo: comprobar la unicidad de la clave compuesta.
-- Cada línea se identifica mediante pedido + número de ítem.
-- ============================================================

SELECT
    order_id,                         -- Identificador del pedido
    order_item_id,                    -- Número de línea dentro del pedido
    COUNT(*) AS cantidad_registros    -- Veces que aparece la combinación

FROM order_items

-- Agrupamos por ambos campos para evaluar la clave compuesta
GROUP BY
    order_id,
    order_item_id

-- Mostramos combinaciones repetidas
HAVING COUNT(*) > 1

-- Ordenamos para facilitar la inspección
ORDER BY cantidad_registros DESC;

-- ============================================================
-- AUDITORÍA DE DUPLICADOS: ORDER_PAYMENTS
-- Objetivo: comprobar la unicidad de cada registro de pago.
-- Un pedido puede tener varios pagos, pero cada secuencia
-- debería aparecer una sola vez dentro del mismo pedido.
-- ============================================================

SELECT
    order_id,                         -- Identificador del pedido
    payment_sequential,               -- Número secuencial del pago
    COUNT(*) AS cantidad_registros    -- Veces que aparece la combinación

FROM order_payments

-- Agrupamos por pedido y secuencia de pago
GROUP BY
    order_id,
    payment_sequential

-- Mostramos únicamente las combinaciones repetidas
HAVING COUNT(*) > 1

-- Ordenamos por cantidad de apariciones
ORDER BY cantidad_registros DESC;

-- ============================================================
-- AUDITORÍA DE DUPLICADOS: ORDER_REVIEWS
-- Objetivo: identificar los review_id que aparecen más de una vez.
-- No eliminaremos registros hasta entender su comportamiento.
-- ============================================================

SELECT
    review_id,                         -- Identificador de la reseña
    COUNT(*) AS cantidad_registros,    -- Número de apariciones
    COUNT(DISTINCT order_id) AS pedidos_asociados -- Pedidos diferentes

FROM order_reviews

-- Agrupamos por identificador de reseña
GROUP BY review_id

-- Mostramos únicamente los identificadores repetidos
HAVING COUNT(*) > 1

-- Ordenamos para revisar primero los más repetidos
ORDER BY cantidad_registros DESC;

-- ============================================================
-- INVESTIGACIÓN DE REVIEWS REPETIDOS
-- Objetivo: inspeccionar todas las filas asociadas a un mismo
-- review_id para determinar por qué aparece en varios pedidos.
-- ============================================================

SELECT
    review_id,                 -- Identificador de la reseña
    order_id,                  -- Pedido asociado
    review_score,               -- Puntuación otorgada
    review_comment_title,       -- Título del comentario
    review_comment_message,    -- Texto del comentario
    review_creation_date,       -- Fecha de creación
    review_answer_timestamp     -- Fecha de respuesta

FROM order_reviews

-- Utilizamos el primer identificador repetido de tu captura
WHERE review_id = '08528f70f579f0c830189efc523d2182'

-- Ordenamos cronológicamente los registros
ORDER BY review_creation_date;

-- ============================================================
-- AUDITORÍA DE REVIEWS REPETIDOS
-- Objetivo: clasificar los review_id repetidos según:
-- 1. Cantidad de pedidos asociados.
-- 2. Cantidad de versiones de contenido diferentes.
-- ============================================================

WITH reviews_repetidos AS (

    -- Identificamos los review_id que aparecen más de una vez
    SELECT
        review_id
    FROM order_reviews
    GROUP BY review_id
    HAVING COUNT(*) > 1

),

analisis AS (

    -- Analizamos el contenido de cada review_id repetido
    SELECT
        r.review_id,

        COUNT(*) AS cantidad_registros,

        -- Cantidad de pedidos distintos asociados
        COUNT(DISTINCT r.order_id) AS pedidos_asociados,

        -- Comprobamos si cambia la puntuación
        COUNT(DISTINCT r.review_score) AS puntuaciones_diferentes,

        -- Comprobamos si cambia el título
        COUNT(DISTINCT r.review_comment_title) AS titulos_diferentes,

        -- Comprobamos si cambia el mensaje
        COUNT(DISTINCT r.review_comment_message) AS mensajes_diferentes,

        -- Comprobamos si cambia la fecha de creación
        COUNT(DISTINCT r.review_creation_date) AS fechas_creacion_diferentes,

        -- Comprobamos si cambia la fecha de respuesta
        COUNT(DISTINCT r.review_answer_timestamp) AS fechas_respuesta_diferentes

    FROM order_reviews r

    -- Limitamos el análisis a los identificadores repetidos
    INNER JOIN reviews_repetidos rr
        ON r.review_id = rr.review_id

    GROUP BY r.review_id
)

-- Clasificamos los identificadores según su comportamiento
SELECT
    COUNT(*) AS review_id_repetidos,

    COUNT(*) FILTER (
        WHERE pedidos_asociados = cantidad_registros
    ) AS asociados_a_pedidos_distintos,

    COUNT(*) FILTER (
        WHERE puntuaciones_diferentes = 1
          AND titulos_diferentes = 1
          AND mensajes_diferentes = 1
          AND fechas_creacion_diferentes = 1
          AND fechas_respuesta_diferentes = 1
    ) AS contenido_identico,

    COUNT(*) FILTER (
        WHERE puntuaciones_diferentes > 1
           OR titulos_diferentes > 1
           OR mensajes_diferentes > 1
           OR fechas_creacion_diferentes > 1
           OR fechas_respuesta_diferentes > 1
    ) AS contenido_diferente

FROM analisis;

-- ============================================================
-- AUDITORÍA DE DUPLICADOS EXACTOS: ORDER_REVIEWS
-- Objetivo: detectar filas idénticas en todas las columnas.
-- Se incluye order_id para distinguir reseñas asociadas
-- a pedidos diferentes de filas realmente duplicadas.
-- ============================================================

SELECT
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp,

    -- Número de veces que aparece la misma combinación
    COUNT(*) AS cantidad_registros

FROM order_reviews

-- Agrupamos utilizando todas las columnas de la tabla
GROUP BY
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp

-- Mostramos únicamente filas completamente repetidas
HAVING COUNT(*) > 1

ORDER BY cantidad_registros DESC;

-- ============================================================
-- AUDITORÍA DE DUPLICADOS: CATEGORY_TRANSLATION
-- Objetivo: comprobar si una categoría original tiene
-- más de una traducción registrada.
-- ============================================================

SELECT
    product_category_name,             -- Categoría original
    COUNT(*) AS cantidad_registros     -- Veces que aparece

FROM category_translation

-- Agrupamos por nombre original de categoría
GROUP BY product_category_name

-- Mostramos únicamente categorías repetidas
HAVING COUNT(*) > 1

ORDER BY cantidad_registros DESC;

-- ============================================================
-- AUDITORÍA DE DUPLICADOS EXACTOS: GEOLOCATION
-- Objetivo: identificar registros geográficos repetidos
-- en todas sus columnas.
-- Importante: un código postal puede tener varias coordenadas.
-- ============================================================

SELECT
    geolocation_zip_code_prefix, -- Código postal
    geolocation_lat,             -- Latitud
    geolocation_lng,             -- Longitud
    geolocation_city,            -- Ciudad
    geolocation_state,           -- Estado

    COUNT(*) AS cantidad_registros -- Número de repeticiones

FROM geolocation

-- Agrupamos por todas las columnas para detectar
-- únicamente registros completamente idénticos
GROUP BY
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state

-- Mostramos solo las combinaciones repetidas
HAVING COUNT(*) > 1

ORDER BY cantidad_registros DESC;

-- ============================================================
-- AUDITORÍA DE GEOLOCATION: CUANTIFICACIÓN DE DUPLICADOS
-- Objetivo:
-- 1. Contar las combinaciones geográficas distintas.
-- 2. Identificar cuántas combinaciones están duplicadas.
-- 3. Calcular cuántas filas adicionales representan.
-- ============================================================

WITH grupos_geograficos AS (

    -- Agrupamos registros geográficos completamente idénticos
    SELECT
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        geolocation_city,
        geolocation_state,

        -- Cantidad de veces que aparece cada combinación
        COUNT(*) AS cantidad_registros

    FROM geolocation

    GROUP BY
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        geolocation_city,
        geolocation_state
)

-- Resumimos el impacto de los duplicados
SELECT
    SUM(cantidad_registros) AS total_registros_originales,

    COUNT(*) AS combinaciones_geograficas_distintas,

    COUNT(*) FILTER (
        WHERE cantidad_registros > 1
    ) AS grupos_con_duplicados,

    SUM(cantidad_registros) FILTER (
        WHERE cantidad_registros > 1
    ) AS registros_en_grupos_duplicados,

    -- Filas que exceden una aparición por combinación
    SUM(cantidad_registros - 1) FILTER (
        WHERE cantidad_registros > 1
    ) AS registros_redundantes,

    MAX(cantidad_registros) AS maxima_repeticion

FROM grupos_geograficos;

-- ============================================================
-- AUDITORÍA GEOGRÁFICA: CONSISTENCIA DE CÓDIGOS POSTALES
-- Objetivo: identificar códigos postales asociados a más
-- de una ciudad o estado.
-- No asumimos que un código postal tenga una sola coordenada.
-- ============================================================

SELECT
    geolocation_zip_code_prefix, -- Código postal analizado

    -- Número de ciudades diferentes asociadas
    COUNT(DISTINCT geolocation_city) AS ciudades_distintas,

    -- Número de estados diferentes asociados
    COUNT(DISTINCT geolocation_state) AS estados_distintos,

    -- Cantidad de coordenadas diferentes
    COUNT(DISTINCT (geolocation_lat, geolocation_lng))
        AS ubicaciones_distintas

FROM geolocation

-- Agrupamos todos los registros por código postal
GROUP BY geolocation_zip_code_prefix

-- Mostramos códigos postales asociados a varias ciudades
-- o a más de un estado
HAVING COUNT(DISTINCT geolocation_city) > 1
    OR COUNT(DISTINCT geolocation_state) > 1

ORDER BY
    estados_distintos DESC,
    ciudades_distintas DESC;

-- ============================================================
-- AUDITORÍA GEOLOCATION: RESUMEN DE CONSISTENCIA POSTAL
-- Objetivo: cuantificar los códigos postales asociados a:
-- 1. Varias ciudades.
-- 2. Varios estados.
-- 3. Varias ubicaciones geográficas.
-- ============================================================

WITH analisis_postal AS (

    -- Calculamos la diversidad geográfica de cada código postal
    SELECT
        geolocation_zip_code_prefix,

        COUNT(DISTINCT geolocation_city)
            AS ciudades_distintas,

        COUNT(DISTINCT geolocation_state)
            AS estados_distintos,

        COUNT(DISTINCT (geolocation_lat, geolocation_lng))
            AS ubicaciones_distintas

    FROM geolocation

    GROUP BY geolocation_zip_code_prefix
)

-- Resumimos los resultados de todos los códigos postales
SELECT
    COUNT(*) AS total_codigos_postales,

    -- Códigos asociados a varias ciudades
    COUNT(*) FILTER (
        WHERE ciudades_distintas > 1
    ) AS codigos_con_varias_ciudades,

    -- Códigos asociados a varios estados
    COUNT(*) FILTER (
        WHERE estados_distintos > 1
    ) AS codigos_con_varios_estados,

    -- Códigos asociados a varias coordenadas
    COUNT(*) FILTER (
        WHERE ubicaciones_distintas > 1
    ) AS codigos_con_varias_ubicaciones

FROM analisis_postal;

-- ============================================================
-- INVESTIGACIÓN: CÓDIGOS POSTALES ASOCIADOS A VARIOS ESTADOS
-- Objetivo: inspeccionar los ocho casos detectados.
-- Buscamos determinar si existen inconsistencias geográficas.
-- ============================================================

SELECT
    geolocation_zip_code_prefix, -- Código postal

    -- Estados asociados al código postal
    STRING_AGG(
        DISTINCT geolocation_state,
        ', '
        ORDER BY geolocation_state
    ) AS estados,

    -- Ciudades asociadas al código postal
    STRING_AGG(
        DISTINCT geolocation_city,
        ', '
        ORDER BY geolocation_city
    ) AS ciudades,

    -- Cantidad de coordenadas diferentes
    COUNT(DISTINCT (geolocation_lat, geolocation_lng))
        AS ubicaciones_distintas,

    -- Total de registros originales
    COUNT(*) AS total_registros

FROM geolocation

-- Agrupamos por código postal
GROUP BY geolocation_zip_code_prefix

-- Seleccionamos únicamente los códigos asociados a varios estados
HAVING COUNT(DISTINCT geolocation_state) > 1

ORDER BY geolocation_zip_code_prefix;

-- ============================================================
-- AUDITORÍA DE INTEGRIDAD REFERENCIAL
-- Objetivo: detectar registros que apuntan a identificadores
-- inexistentes en sus respectivas tablas de referencia.
--
-- Un resultado de 0 significa que no encontramos registros
-- huérfanos en esa relación.
-- ============================================================

SELECT
    -- Pedidos que apuntan a clientes inexistentes
    (
        SELECT COUNT(*)
        FROM orders o
        LEFT JOIN customers c
            ON o.customer_id = c.customer_id
        WHERE c.customer_id IS NULL
    ) AS pedidos_sin_cliente,

    -- Líneas de pedido que apuntan a pedidos inexistentes
    (
        SELECT COUNT(*)
        FROM order_items oi
        LEFT JOIN orders o
            ON oi.order_id = o.order_id
        WHERE o.order_id IS NULL
    ) AS items_sin_pedido,

    -- Líneas de pedido que apuntan a productos inexistentes
    (
        SELECT COUNT(*)
        FROM order_items oi
        LEFT JOIN products p
            ON oi.product_id = p.product_id
        WHERE p.product_id IS NULL
    ) AS items_sin_producto,

    -- Líneas de pedido que apuntan a vendedores inexistentes
    (
        SELECT COUNT(*)
        FROM order_items oi
        LEFT JOIN sellers s
            ON oi.seller_id = s.seller_id
        WHERE s.seller_id IS NULL
    ) AS items_sin_vendedor,

    -- Pagos asociados a pedidos inexistentes
    (
        SELECT COUNT(*)
        FROM order_payments op
        LEFT JOIN orders o
            ON op.order_id = o.order_id
        WHERE o.order_id IS NULL
    ) AS pagos_sin_pedido,

    -- Reseñas asociadas a pedidos inexistentes
    (
        SELECT COUNT(*)
        FROM order_reviews r
        LEFT JOIN orders o
            ON r.order_id = o.order_id
        WHERE o.order_id IS NULL
    ) AS resenas_sin_pedido;
    
    -- ============================================================
-- AUDITORÍA DE VALIDEZ: VALORES ECONÓMICOS
-- Objetivo: detectar precios, fletes y pagos negativos
-- o iguales a cero en las tablas transaccionales.
--
-- No modificamos los datos; solamente identificamos anomalías.
-- ============================================================

SELECT
    -- Precios de los productos
    (SELECT COUNT(*)
     FROM order_items
     WHERE price <= 0) AS precios_menores_o_iguales_a_cero,

    -- Costos de envío
    (SELECT COUNT(*)
     FROM order_items
     WHERE freight_value < 0) AS fletes_negativos,

    -- Pagos
    (SELECT COUNT(*)
     FROM order_payments
     WHERE payment_value <= 0) AS pagos_menores_o_iguales_a_cero,

    -- Cuotas de pago
    (SELECT COUNT(*)
     FROM order_payments
     WHERE payment_installments <= 0) AS cuotas_invalidas;
    
    -- ============================================================
-- INVESTIGACIÓN DE PAGOS NO POSITIVOS
-- Objetivo: revisar los nueve registros detectados.
-- Incluimos el pedido y el tipo de pago para entender su contexto.
-- ============================================================

SELECT
    order_id,              -- Pedido asociado
    payment_sequential,    -- Secuencia del pago
    payment_type,          -- Medio de pago
    payment_installments,  -- Cantidad de cuotas
    payment_value          -- Valor registrado

FROM order_payments

-- Seleccionamos pagos iguales o inferiores a cero
WHERE payment_value <= 0

-- Ordenamos por pedido y secuencia
ORDER BY order_id, payment_sequential;

-- ============================================================
-- INVESTIGACIÓN DE CUOTAS INVÁLIDAS
-- Objetivo: inspeccionar los pagos con cero o menos cuotas.
-- Revisaremos también el tipo y valor del pago asociado.
-- ============================================================

SELECT
    order_id,              -- Pedido asociado
    payment_sequential,    -- Secuencia del pago
    payment_type,          -- Medio de pago
    payment_installments,  -- Cantidad de cuotas
    payment_value          -- Importe del pago

FROM order_payments

-- Identificamos cuotas iguales o inferiores a cero
WHERE payment_installments <= 0

-- Ordenamos para facilitar la inspección
ORDER BY order_id, payment_sequential;


-- ============================================================
-- AUDITORÍA DE VALIDEZ: PUNTUACIONES DE ORDER_REVIEWS
-- Objetivo: detectar puntuaciones fuera del rango permitido.
-- El rango esperado es de 1 a 5.
-- ============================================================

SELECT
    review_score,                    -- Puntuación registrada
    COUNT(*) AS cantidad_registros   -- Cantidad de reseñas con esa puntuación

FROM order_reviews

-- Buscamos puntuaciones inferiores a 1 o superiores a 5
WHERE review_score < 1
   OR review_score > 5

-- Agrupamos para cuantificar las anomalías
GROUP BY review_score

ORDER BY review_score;

-- ============================================================
-- VALIDACIÓN DEL MODELO ANALÍTICO: VW_SELLER_PERFORMANCE
-- Objetivo: obtener la definición SQL de la vista.
-- Revisaremos joins, filtros, agrupaciones y cálculos.
-- ============================================================

SELECT
    pg_get_viewdef(
        'public.vw_seller_performance'::regclass,
        true
    ) AS definicion_vista;

-- ============================================================
-- VALIDACIÓN DE VW_SELLER_PERFORMANCE
-- Objetivo: comparar los resultados de la vista con un
-- cálculo independiente realizado directamente desde las
-- tablas originales.
-- ============================================================

WITH calculo_independiente AS (

    -- Recalculamos las métricas desde las tablas originales
    SELECT
        oi.seller_id,

        COUNT(DISTINCT oi.order_id) AS pedidos,

        COUNT(*) AS unidades_vendidas,

        ROUND(SUM(oi.price::numeric), 2) AS ventas_productos,

        ROUND(
            SUM(oi.price::numeric) /
            NULLIF(COUNT(DISTINCT oi.order_id), 0),
            2
        ) AS venta_promedio_por_pedido

    FROM order_items oi

    -- Relacionamos las líneas con sus pedidos
    INNER JOIN orders o
        ON oi.order_id = o.order_id

    -- Consideramos únicamente pedidos entregados
    WHERE o.order_status = 'delivered'

    GROUP BY oi.seller_id
)

-- Comparamos los resultados con la vista existente
SELECT
    COUNT(*) AS vendedores_comparados,

    COUNT(*) FILTER (
        WHERE v.pedidos <> c.pedidos
    ) AS diferencias_pedidos,

    COUNT(*) FILTER (
        WHERE v.unidades_vendidas <> c.unidades_vendidas
    ) AS diferencias_unidades,

    COUNT(*) FILTER (
        WHERE v.ventas_productos <> c.ventas_productos
    ) AS diferencias_ventas,

    COUNT(*) FILTER (
        WHERE v.venta_promedio_por_pedido <>
              c.venta_promedio_por_pedido
    ) AS diferencias_ticket_promedio

FROM vw_seller_performance v

INNER JOIN calculo_independiente c
    ON v.seller_id = c.seller_id;

-- ============================================================
-- VALIDACIÓN DE COBERTURA DE VENDEDORES
-- Objetivo: identificar vendedores que no aparecen en la vista
-- de rendimiento porque no tienen pedidos entregados.
-- ============================================================

SELECT
    COUNT(*) AS vendedores_totales,

    -- Vendedores presentes en la vista analítica
    COUNT(*) FILTER (
        WHERE vp.seller_id IS NOT NULL
    ) AS vendedores_con_pedidos_entregados,

    -- Vendedores que no aparecen en la vista
    COUNT(*) FILTER (
        WHERE vp.seller_id IS NULL
    ) AS vendedores_sin_pedidos_entregados

FROM sellers s

-- Relacionamos los vendedores con la vista de rendimiento
LEFT JOIN vw_seller_performance vp
    ON s.seller_id = vp.seller_id;

-- ============================================================
-- INVESTIGACIÓN DE LOS 125 VENDEDORES FUERA DE LA VISTA
-- Objetivo: distinguir vendedores sin pedidos de aquellos
-- que tienen actividad, pero ningún pedido entregado.
-- ============================================================

WITH actividad_vendedores AS (

    -- Contamos los pedidos asociados a cada vendedor
    -- y separamos los entregados del resto.
    SELECT
        oi.seller_id,

        COUNT(DISTINCT oi.order_id) AS pedidos_totales,

        COUNT(DISTINCT oi.order_id) FILTER (
            WHERE o.order_status = 'delivered'
        ) AS pedidos_entregados

    FROM order_items oi

    INNER JOIN orders o
        ON oi.order_id = o.order_id

    GROUP BY oi.seller_id
)

-- Clasificamos los vendedores que no aparecen en la vista
SELECT
    CASE
        WHEN a.seller_id IS NULL
            THEN 'Sin lineas de pedido'

        WHEN a.pedidos_totales > 0
         AND a.pedidos_entregados = 0
            THEN 'Con pedidos, pero ninguno entregado'

        ELSE 'Otra situacion'
    END AS situacion,

    COUNT(*) AS cantidad_vendedores

FROM sellers s

LEFT JOIN actividad_vendedores a
    ON s.seller_id = a.seller_id

-- Excluimos a los vendedores presentes en la vista
LEFT JOIN vw_seller_performance vp
    ON s.seller_id = vp.seller_id

WHERE vp.seller_id IS NULL

GROUP BY 1
ORDER BY cantidad_vendedores DESC;

-- ============================================================
-- VALIDACIÓN DE VENTAS TOTALES
-- Objetivo: comparar las ventas de productos calculadas
-- desde order_items con la suma de vw_seller_performance.
--
-- Ambas cifras deben coincidir porque utilizan exclusivamente
-- pedidos entregados y suman el precio de los productos.
-- ============================================================

SELECT
    -- Ventas calculadas directamente desde las tablas originales
    (
        SELECT ROUND(SUM(oi.price::numeric), 2)
        FROM order_items oi
        INNER JOIN orders o
            ON oi.order_id = o.order_id
        WHERE o.order_status = 'delivered'
    ) AS ventas_desde_tablas_originales,

    -- Ventas calculadas desde la vista de vendedores
    (
        SELECT ROUND(SUM(ventas_productos), 2)
        FROM vw_seller_performance
    ) AS ventas_desde_vista,

    -- Diferencia entre ambos cálculos
    (
        SELECT ROUND(SUM(oi.price::numeric), 2)
        FROM order_items oi
        INNER JOIN orders o
            ON oi.order_id = o.order_id
        WHERE o.order_status = 'delivered'
    )
    -
    (
        SELECT ROUND(SUM(ventas_productos), 2)
        FROM vw_seller_performance
    ) AS diferencia;
    
    -- ============================================================
-- VALIDACIÓN DE COBERTURA DE LA SEGMENTACIÓN
-- Objetivo: comprobar que todos los vendedores de la vista
-- estén incluidos en el CSV de segmentación.
--
-- Comparamos el total de vendedores con la cantidad
-- de vendedores clasificados en cada segmento.
-- ============================================================

SELECT
    COUNT(*) AS total_vendedores,

    -- Vendedores asignados a alguno de los tres segmentos
    COUNT(*) FILTER (
        WHERE segmento IS NOT NULL
    ) AS vendedores_clasificados,

    -- Vendedores sin segmento asignado
    COUNT(*) FILTER (
        WHERE segmento IS NULL
    ) AS vendedores_sin_clasificar,

    -- Cantidad de segmentos diferentes
    COUNT(DISTINCT segmento) AS segmentos_identificados

FROM df_sellers;