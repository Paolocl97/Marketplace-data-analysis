-- ==========================================
-- 01. EXPLORACION INICIAL
-- ==========================================

-- Objetivo:
-- Conocer los primeros registros de la tabla orders.

-- Conceptos:
-- SELECT: selecciona las columnas.
-- FROM: indica la tabla de origen.
-- LIMIT: limita la cantidad de registros.

SELECT *
FROM orders
LIMIT 10;


-- ==========================================
-- 02. FILTRAR PEDIDOS ENTREGADOS
-- ==========================================

-- Objetivo:
-- Obtener pedidos cuyo estado sea delivered.

-- Conceptos:
-- WHERE: filtra registros según una condición.
-- = : compara si un valor es igual a otro.
-- 'delivered': valor de texto que buscamos.

SELECT *
FROM orders
WHERE order_status = 'delivered'
LIMIT 10;


-- ==========================================
-- 03. CANTIDAD DE PEDIDOS POR ESTADO
-- ==========================================

-- Objetivo:
-- Conocer cuántos pedidos existen en cada estado.

-- Conceptos:
-- COUNT(*): cuenta los registros.
-- GROUP BY: agrupa registros que comparten un valor.
-- ORDER BY: ordena los resultados.
-- DESC: orden descendente (de mayor a menor).

SELECT
    order_status,
    COUNT(*) AS cantidad_pedidos
FROM orders
GROUP BY order_status
ORDER BY cantidad_pedidos DESC;

-- Resultado:
-- Total de pedidos: 99.441.
-- Pedidos entregados: 96.478.
-- Los pedidos delivered representan aproximadamente
-- el 97% del total.



-- ==========================================
-- 04. PORCENTAJE DE PEDIDOS POR ESTADO
-- ==========================================

-- Objetivo:
-- Calcular la participación porcentual de cada estado.

-- Conceptos:
-- SUM() OVER(): calcula el total general sin agrupar
-- los resultados en una sola fila.
-- ROUND(): redondea el resultado decimal.
-- CAST(): convierte el resultado a tipo numérico decimal.

SELECT
    order_status,
    COUNT(*) AS cantidad_pedidos,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS porcentaje
FROM orders
GROUP BY order_status
ORDER BY cantidad_pedidos DESC;

-- Resultado:
-- El 97.02% de los pedidos figura como entregado.
-- El 1.11% permanece en estado shipped.
-- Los pedidos cancelados representan el 0.63%.
-- Los porcentajes se calcularon sobre 99.441 pedidos.



-- ==========================================
-- 05. EVOLUCION MENSUAL DE PEDIDOS
-- ==========================================

-- Objetivo:
-- Analizar la cantidad de pedidos realizados por mes.

-- Conceptos:
-- ::timestamp: convierte texto en fecha y hora.
-- DATE_TRUNC(): agrupa fechas según una unidad de tiempo.
-- COUNT(*): cuenta los pedidos.
-- GROUP BY: agrupa los registros por mes.
-- ORDER BY: ordena cronológicamente.

SELECT
    DATE_TRUNC('month', order_purchase_timestamp::timestamp) AS mes,
    COUNT(*) AS cantidad_pedidos
FROM orders
GROUP BY mes
ORDER BY mes;


-- Resultado:
-- Se observa un crecimiento importante durante 2017.
-- Noviembre de 2017 registra el máximo: 7.544 pedidos.
-- Durante 2018 el volumen mensual se mantiene relativamente estable.
-- Septiembre y octubre de 2018 presentan datos parciales.
-- No deben interpretarse como una caída real de ventas.


-- ==========================================
-- 06. PERIODO TEMPORAL DEL DATASET
-- ==========================================

-- Objetivo:
-- Identificar la primera y última fecha de compra.

-- Conceptos:
-- MIN(): obtiene el valor mínimo.
-- MAX(): obtiene el valor máximo.
-- CAST (::timestamp): convierte texto en fecha y hora.

SELECT
    MIN(order_purchase_timestamp::timestamp) AS primera_compra,
    MAX(order_purchase_timestamp::timestamp) AS ultima_compra
FROM orders;

-- Resultado:
-- Primera compra: 04-09-2016.
-- Última compra: 17-10-2018.
-- El dataset cubre aproximadamente 2 años y 1 mes.
-- Octubre de 2018 es un período parcial.


-- ==========================================
-- 07. CANTIDAD DE PEDIDOS POR AÑO
-- ==========================================

-- Objetivo:
-- Comparar el volumen de pedidos entre años.

-- Conceptos:
-- EXTRACT(): extrae una parte de una fecha.
-- GROUP BY: agrupa los pedidos por año.
-- COUNT(*): cuenta los registros.

SELECT
    EXTRACT(YEAR FROM order_purchase_timestamp::timestamp) AS anio,
    COUNT(*) AS cantidad_pedidos
FROM orders
GROUP BY anio
ORDER BY anio;

-- Interpretación:
-- 2016 registra 329 pedidos, ya que el dataset comienza en septiembre.
-- 2017 registra 45.101 pedidos y corresponde al primer año completo.
-- 2018 registra 54.011 pedidos, pero los datos terminan en octubre.
-- Por lo tanto, no es correcto comparar directamente 2017 y 2018
-- como si ambos fueran años completos.

-- ==========================================
-- 08. PEDIDOS POR AÑO Y MES
-- ==========================================

-- Objetivo:
-- Analizar cómo se distribuyen los pedidos
-- durante cada año y mes.

-- Conceptos:
-- EXTRACT(): obtiene el año y mes de una fecha.
-- GROUP BY: agrupa por año y mes.
-- COUNT(*): cuenta los pedidos.

SELECT
    EXTRACT(YEAR FROM order_purchase_timestamp::timestamp) AS anio,
    EXTRACT(MONTH FROM order_purchase_timestamp::timestamp) AS mes,
    COUNT(*) AS cantidad_pedidos
FROM orders
GROUP BY anio, mes
ORDER BY anio, mes;

-- Interpretación:
-- Durante 2017 se observa un crecimiento general de los pedidos.
-- Noviembre de 2017 registra el máximo del año, con 7.544 pedidos.
-- Durante enero-agosto de 2018, el volumen se mantiene relativamente estable,
-- con aproximadamente 6.000 a 7.300 pedidos mensuales.
-- Septiembre y octubre de 2018 presentan datos parciales, por lo que
-- no deben interpretarse como una disminución real de la actividad.

-- ==========================================
-- 09. VALOR TOTAL DE LOS PRODUCTOS VENDIDOS
-- ==========================================

-- Objetivo:
-- Calcular el valor bruto total de los productos
-- registrados en los pedidos.

-- Conceptos:
-- SUM(): suma los valores de una columna.
-- ROUND(): redondea el resultado.

SELECT
    ROUND(SUM(price)::numeric, 2) AS ventas_brutas
FROM order_items;

-- Interpretación:
-- El valor bruto total de los productos registrados es R$ 13.595.200.
-- Este indicador considera la suma de los precios de los artículos,
-- sin descontar costos ni gastos.
-- No debe confundirse con la utilidad o beneficio neto del negocio.


-- ==========================================
-- 10. VENTAS BRUTAS POR CATEGORÍA
-- ==========================================

-- Objetivo:
-- Identificar las categorías que generan
-- mayor valor bruto en ventas.

-- Conceptos:
-- JOIN: combina registros de dos tablas.
-- ON: define la condición de relación.
-- GROUP BY: agrupa los resultados.
-- SUM(): calcula el total de ventas.

SELECT
    p.product_category_name,
    ROUND(SUM(oi.price)::numeric, 2) AS ventas_brutas
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY ventas_brutas DESC;

-- Interpretación:
-- beleza_saude lidera las ventas brutas por categoría,
-- seguida de relogios_presentes y cama_mesa_banho.
-- Las cinco primeras categorías presentan los mayores
-- valores acumulados de ventas.
-- Existe una categoría sin nombre asociado que registra
-- R$ 179.535 en ventas. Se conservará para investigar
-- posteriormente la calidad de los datos.

-- ==========================================
-- 11. CANTIDAD DE PRODUCTOS VENDIDOS POR CATEGORÍA
-- ==========================================

-- Objetivo:
-- Identificar las categorías con mayor volumen
-- de productos vendidos.

-- Conceptos:
-- COUNT(*): cuenta los registros de cada categoría.
-- JOIN: relaciona productos con sus ventas.
-- GROUP BY: agrupa por categoría.

SELECT
    p.product_category_name,
    COUNT(*) AS unidades_vendidas
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY unidades_vendidas DESC;

-- Interpretación:
-- cama_mesa_banho lidera en volumen con 11.115 unidades vendidas.
-- beleza_saude ocupa el segundo lugar en unidades, pero lidera
-- en ventas brutas.
-- relogios_presentes ocupa el séptimo lugar en unidades,
-- pero el segundo en ventas brutas.
-- Esto evidencia que el volumen de unidades y el valor de ventas
-- son indicadores diferentes.

-- ==========================================
-- 12. PRECIO PROMEDIO POR CATEGORÍA
-- ==========================================

-- Objetivo:
-- Comparar el precio promedio de los productos
-- vendidos en cada categoría.

-- Conceptos:
-- AVG(): calcula el promedio de una columna.
-- JOIN: relaciona las tablas.
-- GROUP BY: agrupa por categoría.

SELECT
    p.product_category_name,
    ROUND(AVG(oi.price)::numeric, 2) AS precio_promedio
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY precio_promedio DESC;

-- Interpretación:
-- pcs presenta el mayor precio promedio por artículo vendido,
-- con R$ 1.098,34.
-- relogios_presentes también aparece entre las categorías
-- con mayor precio promedio y ocupa el segundo lugar
-- en ventas brutas.
-- Un precio promedio elevado no implica necesariamente
-- un mayor volumen de unidades ni mayores ventas totales.
-- Es necesario analizar conjuntamente estos indicadores.


-- ==========================================
-- 13. RESUMEN COMERCIAL POR CATEGORÍA
-- ==========================================

-- Objetivo:
-- Consolidar los principales indicadores comerciales
-- para comparar el desempeño de cada categoría.

-- Conceptos:
-- SUM(): calcula las ventas brutas.
-- COUNT(): cuenta las unidades vendidas.
-- AVG(): calcula el precio promedio.
-- JOIN: relaciona las tablas.

SELECT
    p.product_category_name,
    COUNT(*) AS unidades_vendidas,
    ROUND(SUM(oi.price)::numeric, 2) AS ventas_brutas,
    ROUND(AVG(oi.price)::numeric, 2) AS precio_promedio
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY ventas_brutas DESC
LIMIT 10;

-- Interpretación:
-- beleza_saude lidera las ventas brutas con R$ 1.258.660.
-- relogios_presentes destaca por su precio promedio de R$ 201,14.
-- cama_mesa_banho lidera en unidades vendidas con 11.115,
-- pero presenta un precio promedio de R$ 93,30.
-- cool_stuff registra un volumen menor de unidades,
-- pero consigue ventas brutas de R$ 635.297.
-- El análisis conjunto de facturación, volumen y precio
-- permite comprender mejor el desempeño comercial.


-- ==========================================
-- 14. CANTIDAD DE CLIENTES ÚNICOS
-- ==========================================

-- Objetivo:
-- Identificar cuántos clientes distintos
-- están registrados en el marketplace.

-- Conceptos:
-- COUNT(): cuenta registros.
-- DISTINCT: elimina valores repetidos del conteo.

SELECT
    COUNT(DISTINCT customer_unique_id) AS clientes_unicos
FROM customers;

-- Interpretación:
-- El marketplace registra 96.096 clientes únicos.
-- La tabla customers contiene 99.441 registros.
-- La diferencia se explica por la distinción entre customer_id
-- y customer_unique_id, que permite identificar clientes
-- aunque tengan diferentes registros asociados a pedidos.

-- ==========================================
-- 15. FRECUENCIA DE COMPRA POR CLIENTE
-- ==========================================

-- Objetivo:
-- Identificar cuántos clientes realizaron
-- una, dos o más compras.

-- Conceptos:
-- JOIN: relaciona clientes con pedidos.
-- COUNT(): cuenta pedidos.
-- GROUP BY: agrupa por cliente.
-- Subconsulta: permite utilizar un resultado
-- como fuente de otra consulta.

SELECT
    pedidos_por_cliente.cantidad_pedidos,
    COUNT(*) AS cantidad_clientes
FROM (
    SELECT
        c.customer_unique_id,
        COUNT(o.order_id) AS cantidad_pedidos
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
) AS pedidos_por_cliente
GROUP BY pedidos_por_cliente.cantidad_pedidos
ORDER BY pedidos_por_cliente.cantidad_pedidos;

-- Interpretación:
-- 93.099 clientes realizaron una sola compra.
-- 2.997 clientes realizaron dos o más compras.
-- El 96,88% de los clientes registrados compró una sola vez
-- durante el periodo analizado.
-- Este resultado sugiere una baja recurrencia de compra
-- dentro de la ventana temporal disponible.
-- No representa necesariamente el comportamiento de compra
-- durante toda la vida de cada cliente.

-- ==========================================
-- 16. PORCENTAJE DE CLIENTES SEGÚN FRECUENCIA
-- ==========================================

-- Objetivo:
-- Calcular la distribución porcentual de clientes
-- según su cantidad de pedidos.

-- Conceptos:
-- Subconsulta: obtiene los pedidos por cliente.
-- GROUP BY: agrupa clientes por frecuencia.
-- SUM() OVER(): calcula el total general.
-- ROUND(): redondea el porcentaje.

SELECT
    cantidad_pedidos,
    COUNT(*) AS cantidad_clientes,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS porcentaje_clientes
FROM (
    SELECT
        c.customer_unique_id,
        COUNT(o.order_id) AS cantidad_pedidos
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
) AS frecuencia_clientes
GROUP BY cantidad_pedidos
ORDER BY cantidad_pedidos;

-- Interpretación:
-- El 96,88% de los clientes realizó una sola compra.
-- El 2,86% realizó dos compras.
-- Los clientes con tres o más compras representan
-- una proporción muy pequeña del total.
-- Se observa una baja recurrencia de compra durante
-- el periodo disponible en el dataset.
-- Los porcentajes de grupos pequeños pueden aparecer
-- como 0,00% debido al redondeo.

-- ==========================================
-- 17. DISTRIBUCIÓN DE CLIENTES POR ESTADO
-- ==========================================

-- Objetivo:
-- Identificar los estados con mayor cantidad
-- de clientes únicos.

-- Conceptos:
-- COUNT(DISTINCT): cuenta clientes sin repetirlos.
-- GROUP BY: agrupa por estado.
-- ORDER BY: ordena de mayor a menor.

SELECT
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS clientes
FROM customers
GROUP BY customer_state
ORDER BY clientes DESC;

-- Interpretación:
-- São Paulo lidera con 40.302 clientes, aproximadamente
-- el 41,9% de la base total.
-- Rio de Janeiro y Minas Gerais ocupan el segundo
-- y tercer lugar, respectivamente.
-- Los tres estados concentran aproximadamente el 66,5%
-- de los clientes únicos.
-- Se observa una importante concentración geográfica
-- de clientes en el sudeste de Brasil.

-- ==========================================
-- 18. PARTICIPACIÓN DE CLIENTES POR ESTADO
-- ==========================================

-- Objetivo:
-- Calcular qué porcentaje de los clientes
-- pertenece a cada estado de Brasil.

-- Conceptos:
-- COUNT(DISTINCT): cuenta clientes únicos.
-- SUM() OVER(): calcula el total general.
-- ROUND(): redondea el porcentaje.

SELECT
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS clientes,
    ROUND(
        COUNT(DISTINCT customer_unique_id) * 100.0
        / SUM(COUNT(DISTINCT customer_unique_id)) OVER (),
        2
    ) AS porcentaje
FROM customers
GROUP BY customer_state
ORDER BY clientes DESC;

-- Interpretación:
-- São Paulo concentra el 41,92% de los clientes únicos.
-- Rio de Janeiro representa el 12,88% y Minas Gerais el 11,71%.
-- Los tres estados reúnen conjuntamente el 66,51%
-- de la base de clientes.
-- Se observa una fuerte concentración geográfica
-- de clientes en el sudeste de Brasil.

-- ==========================================
-- 19. DISTRIBUCIÓN DE MÉTODOS DE PAGO
-- ==========================================

-- Objetivo:
-- Identificar los métodos de pago más utilizados
-- en los pedidos del marketplace.

-- Conceptos:
-- GROUP BY: agrupa los registros por método de pago.
-- COUNT(*): cuenta los registros.
-- SUM(): calcula el valor total asociado.

SELECT
    payment_type,
    COUNT(*) AS cantidad_registros,
    ROUND(SUM(payment_value)::numeric, 2) AS valor_total
FROM order_payments
GROUP BY payment_type
ORDER BY cantidad_registros DESC;

-- Interpretación:
-- La tarjeta de crédito representa el 73,92% de los registros
-- de pago y aproximadamente el 78,34% del valor total.
-- Boleto ocupa el segundo lugar, con el 19,05% de los registros.
-- Voucher y tarjeta de débito presentan una participación menor.
-- Se identifican tres registros con método de pago no definido.
-- COUNT(*) representa registros de pago, no pedidos únicos.

-- ==========================================
-- 20. PARTICIPACIÓN DEL VALOR POR MÉTODO DE PAGO
-- ==========================================

-- Objetivo:
-- Calcular qué porcentaje del valor total pagado
-- corresponde a cada método de pago.

-- Conceptos:
-- SUM(): calcula el valor por método.
-- OVER(): permite calcular el total general.
-- ::numeric: convierte el resultado a tipo numérico.
-- ROUND(): redondea el porcentaje.

SELECT
    payment_type,
    ROUND(SUM(payment_value)::numeric, 2) AS valor_total,
    ROUND(
        (
            SUM(payment_value) * 100.0
            / SUM(SUM(payment_value)) OVER ()
        )::numeric,
        2
    ) AS porcentaje_valor
FROM order_payments
GROUP BY payment_type
ORDER BY valor_total DESC;

-- Interpretación:
-- La tarjeta de crédito concentra el 78,34% del valor total pagado.
-- Boleto representa el 17,92%.
-- Ambos métodos reúnen el 96,26% del valor procesado.
-- Voucher y tarjeta de débito presentan participaciones menores.
-- La tarjeta de crédito es el principal medio de pago
-- tanto por cantidad de registros como por valor económico.

-- ==========================================
-- 21. DISTRIBUCIÓN DE CUOTAS DE PAGO
-- ==========================================

-- Objetivo:
-- Analizar cuántas cuotas utilizan los clientes
-- al realizar sus pagos.

-- Conceptos:
-- GROUP BY: agrupa por cantidad de cuotas.
-- COUNT(*): cuenta registros de pago.
-- SUM(): calcula el valor asociado.

SELECT
    payment_installments,
    COUNT(*) AS cantidad_registros,
    ROUND(SUM(payment_value)::numeric, 2) AS valor_total
FROM order_payments
WHERE payment_type = 'credit_card'
GROUP BY payment_installments
ORDER BY payment_installments;

-- ==========================================
-- 22. REVISIÓN DE CUOTAS NULAS O CERO
-- ==========================================

-- Objetivo:
-- Comprobar si existen registros de tarjeta
-- de crédito sin cantidad de cuotas definida
-- o con valor igual a cero.

SELECT
    payment_installments,
    COUNT(*) AS cantidad_registros
FROM order_payments
WHERE payment_type = 'credit_card'
  AND (
      payment_installments IS NULL
      OR payment_installments = 0
  )
GROUP BY payment_installments
ORDER BY payment_installments;

-- ==========================================
-- 23. IDENTIFICAR CUOTAS NULL
-- ==========================================

-- Objetivo:
-- Comprobar cuántos registros de tarjeta
-- de crédito tienen cuotas sin definir.

SELECT
    COUNT(*) AS registros_sin_cuotas
FROM order_payments
WHERE payment_type = 'credit_card'
  AND payment_installments IS NULL;

-- ==========================================
-- 24. RANGO DE CUOTAS EN TARJETAS DE CRÉDITO
-- ==========================================

-- Objetivo:
-- Identificar el mínimo y máximo de cuotas
-- registradas para tarjetas de crédito.

SELECT
    MIN(payment_installments) AS minimo_cuotas,
    MAX(payment_installments) AS maximo_cuotas,
    COUNT(*) AS total_registros
FROM order_payments
WHERE payment_type = 'credit_card';

-- Interpretación:
-- La modalidad de una cuota es la más frecuente,
-- con 25.455 registros.
-- Las modalidades de 2 y 3 cuotas también presentan
-- una utilización importante.
-- Los pagos en 10 cuotas acumulan R$ 2.211.580.
-- Se identifican dos registros con cero cuotas,
-- que quedan documentados como anomalías.
-- El rango observado va desde 0 hasta 24 cuotas.

-- ==========================================
-- 26. CUMPLIMIENTO DE FECHAS DE ENTREGA
-- ==========================================

-- Objetivo:
-- Clasificar los pedidos entregados según
-- si llegaron a tiempo o después de la fecha estimada.

SELECT
    CASE
        WHEN order_delivered_customer_date::timestamp
             <= order_estimated_delivery_date::timestamp
        THEN 'A tiempo'
        ELSE 'Con retraso'
    END AS estado_entrega,
    COUNT(*) AS cantidad_pedidos
FROM orders
WHERE order_status = 'delivered'
  AND NULLIF(TRIM(order_delivered_customer_date), '') IS NOT NULL
  AND NULLIF(TRIM(order_estimated_delivery_date), '') IS NOT NULL
GROUP BY estado_entrega
ORDER BY cantidad_pedidos DESC;
-- Resultado:
-- 88.644 pedidos llegaron a tiempo.
-- 7.826 pedidos llegaron con retraso.
-- Total evaluado: 96.470 pedidos.
--
-- Interpretación:
-- El 91,89% de los pedidos se entregó dentro
-- de la fecha estimada y el 8,11% presentó retrasos.

-- ==========================================
-- 27. PORCENTAJE DE CUMPLIMIENTO DE ENTREGA
-- ==========================================

SELECT
    CASE
        WHEN order_delivered_customer_date::timestamp
             <= order_estimated_delivery_date::timestamp
        THEN 'A tiempo'
        ELSE 'Con retraso'
    END AS estado_entrega,
    COUNT(*) AS cantidad_pedidos,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS porcentaje
FROM orders
WHERE order_status = 'delivered'
  AND NULLIF(TRIM(order_delivered_customer_date), '') IS NOT NULL
  AND NULLIF(TRIM(order_estimated_delivery_date), '') IS NOT NULL
GROUP BY estado_entrega
ORDER BY cantidad_pedidos DESC;

-- ==========================================
-- 28. TIEMPO PROMEDIO DE ENTREGA
-- ==========================================

-- Objetivo:
-- Calcular cuántos días tarda, en promedio,
-- un pedido desde su compra hasta su entrega.

SELECT
    ROUND(
        AVG(
            EXTRACT(
                EPOCH FROM (
                    order_delivered_customer_date::timestamp
                    - order_purchase_timestamp::timestamp
                )
            ) / 86400
        )::numeric,
        2
    ) AS promedio_dias_entrega
FROM orders
WHERE order_status = 'delivered'
  AND NULLIF(TRIM(order_purchase_timestamp), '') IS NOT NULL
  AND NULLIF(TRIM(order_delivered_customer_date), '') IS NOT NULL;

-- Resultado:
-- Tiempo promedio entre compra y entrega: 12,56 días.
--
-- Interpretación:
-- Los pedidos entregados tardaron en promedio
-- 12,56 días desde la compra hasta su recepción.
-- Este indicador complementa el porcentaje de
-- cumplimiento de fechas de entrega.

-- ==========================================
-- 29. TIEMPO DE ENTREGA SEGÚN CUMPLIMIENTO
-- ==========================================

SELECT
    CASE
        WHEN order_delivered_customer_date::timestamp
             <= order_estimated_delivery_date::timestamp
        THEN 'A tiempo'
        ELSE 'Con retraso'
    END AS estado_entrega,
    COUNT(*) AS cantidad_pedidos,
    ROUND(
        AVG(
            EXTRACT(
                EPOCH FROM (
                    order_delivered_customer_date::timestamp
                    - order_purchase_timestamp::timestamp
                )
            ) / 86400
        )::numeric,
        2
    ) AS promedio_dias_entrega
FROM orders
WHERE order_status = 'delivered'
  AND NULLIF(TRIM(order_purchase_timestamp), '') IS NOT NULL
  AND NULLIF(TRIM(order_delivered_customer_date), '') IS NOT NULL
  AND NULLIF(TRIM(order_estimated_delivery_date), '') IS NOT NULL
GROUP BY estado_entrega
ORDER BY promedio_dias_entrega DESC;

-- Resultado:
-- Pedidos a tiempo: 88.644
-- Tiempo promedio: 10,88 días.
--
-- Pedidos con retraso: 7.826
-- Tiempo promedio: 31,52 días.
--
-- Interpretación:
-- Los pedidos atrasados tardaron en promedio
-- 20,64 días adicionales respecto de los pedidos
-- entregados a tiempo.
-- El tiempo promedio de entrega de los pedidos
-- atrasados fue casi 3 veces mayor.

-- ==========================================
-- 30. PROMEDIO DE DÍAS DE RETRASO
-- ==========================================

SELECT
    ROUND(
        AVG(
            EXTRACT(
                EPOCH FROM (
                    order_delivered_customer_date::timestamp
                    - order_estimated_delivery_date::timestamp
                )
            ) / 86400
        )::numeric,
        2
    ) AS promedio_dias_retraso,
    ROUND(
        MAX(
            EXTRACT(
                EPOCH FROM (
                    order_delivered_customer_date::timestamp
                    - order_estimated_delivery_date::timestamp
                )
            ) / 86400
        )::numeric,
        2
    ) AS maximo_dias_retraso
FROM orders
WHERE order_status = 'delivered'
  AND NULLIF(TRIM(order_delivered_customer_date), '') IS NOT NULL
  AND NULLIF(TRIM(order_estimated_delivery_date), '') IS NOT NULL
  AND order_delivered_customer_date::timestamp
      > order_estimated_delivery_date::timestamp;

-- Resultado:
-- Retraso promedio: 9,55 días.
-- Mayor retraso registrado: 188,98 días.
--
-- Interpretación:
-- Los pedidos atrasados llegaron, en promedio,
-- 9,55 días después de la fecha estimada.
-- Se identificó un retraso máximo de 188,98 días,
-- lo que evidencia la existencia de casos extremos.

-- ==========================================
-- 31. DISTRIBUCIÓN GEOGRÁFICA DE CLIENTES
-- ==========================================

SELECT
    customer_state AS estado,
    COUNT(*) AS cantidad_clientes,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS porcentaje_clientes
FROM customers
GROUP BY customer_state
ORDER BY cantidad_clientes DESC
LIMIT 10;

-- Resultado:
-- São Paulo concentra el 41,98% de los clientes.
-- Río de Janeiro representa el 12,92%.
-- Minas Gerais representa el 11,70%.
-- Los tres estados concentran el 66,60% de los clientes.
--
-- Interpretación:
-- La base de clientes presenta una alta concentración
-- geográfica en el sudeste de Brasil, especialmente
-- en São Paulo.

-- ==========================================
-- 32. VENTAS POR ESTADO DEL CLIENTE
-- ==========================================

SELECT
    c.customer_state AS estado,
    COUNT(DISTINCT o.order_id) AS cantidad_pedidos,
    ROUND(SUM(oi.price)::numeric, 2) AS ventas_productos
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY c.customer_state
ORDER BY ventas_productos DESC
LIMIT 10;

-- Resultado:
-- São Paulo lidera con R$ 5.204.010 en ventas.
-- Río de Janeiro ocupa el segundo lugar con R$ 1.824.030.
-- Minas Gerais ocupa el tercer lugar con R$ 1.585.260.
--
-- Interpretación:
-- Los estados con mayor concentración de clientes
-- también lideran las ventas de productos.
-- São Paulo destaca como el principal mercado
-- de Olist, tanto por clientes como por ventas.
--
-- Nota:
-- Las ventas corresponden a la suma de price
-- de order_items. No representan utilidad ni
-- incluyen los costos de envío.

-- ==========================================
-- 33. VALOR PROMEDIO DE PEDIDO POR ESTADO
-- ==========================================

SELECT
    c.customer_state AS estado,
    COUNT(DISTINCT o.order_id) AS cantidad_pedidos,
    ROUND(
        SUM(oi.price)::numeric
        / COUNT(DISTINCT o.order_id),
        2
    ) AS valor_promedio_pedido
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY c.customer_state
ORDER BY valor_promedio_pedido DESC
LIMIT 10;

-- Resultado:
-- Paraíba presenta el mayor valor promedio por pedido:
-- R$ 216,67.
-- Amapá ocupa el segundo lugar con R$ 198,15.
-- Acre ocupa el tercer lugar con R$ 197,32.
--
-- Interpretación:
-- Los estados con mayor volumen de ventas no
-- necesariamente presentan el mayor valor promedio
-- por pedido.
-- São Paulo lidera en ventas totales, mientras
-- Paraíba lidera en valor promedio por pedido.
--
-- Nota:
-- El indicador considera únicamente el valor de
-- los productos (price), sin incluir el envío.

-- ==========================================
-- 34. CALIFICACIÓN PROMEDIO SEGÚN
--     CUMPLIMIENTO DE ENTREGA
-- ==========================================

SELECT
    CASE
        WHEN o.order_delivered_customer_date::timestamp
             <= o.order_estimated_delivery_date::timestamp
        THEN 'A tiempo'
        ELSE 'Con retraso'
    END AS estado_entrega,
    COUNT(r.review_id) AS cantidad_resenas,
    ROUND(AVG(r.review_score)::numeric, 2) AS calificacion_promedio
FROM orders o
JOIN order_reviews r
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND NULLIF(TRIM(o.order_delivered_customer_date), '') IS NOT NULL
  AND NULLIF(TRIM(o.order_estimated_delivery_date), '') IS NOT NULL
GROUP BY estado_entrega
ORDER BY calificacion_promedio DESC;

-- Resultado:
-- Pedidos entregados a tiempo:
-- 88.653 reseñas, calificación promedio 4,29.
--
-- Pedidos entregados con retraso:
-- 7.700 reseñas, calificación promedio 2,57.
--
-- Diferencia de calificación: 1,72 puntos.
--
-- Interpretación:
-- Los pedidos entregados a tiempo presentan una
-- calificación promedio considerablemente superior.
-- Existe una asociación importante entre el cumplimiento
-- de las fechas de entrega y la satisfacción del cliente.
--
-- Nota:
-- La relación observada no demuestra causalidad.


-- ==========================================
-- 35. DISTRIBUCIÓN DE CALIFICACIONES
--     SEGÚN CUMPLIMIENTO DE ENTREGA
-- ==========================================

SELECT
    CASE
        WHEN o.order_delivered_customer_date::timestamp
             <= o.order_estimated_delivery_date::timestamp
        THEN 'A tiempo'
        ELSE 'Con retraso'
    END AS estado_entrega,
    r.review_score AS calificacion,
    COUNT(*) AS cantidad_resenas
FROM orders o
JOIN order_reviews r
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND NULLIF(TRIM(o.order_delivered_customer_date), '') IS NOT NULL
  AND NULLIF(TRIM(o.order_estimated_delivery_date), '') IS NOT NULL
GROUP BY estado_entrega, r.review_score
ORDER BY estado_entrega, calificacion;

-- Resultado:
-- Los pedidos entregados a tiempo presentan:
-- 82,67% de calificaciones de 4 y 5 estrellas.
-- 9,23% de calificaciones de 1 y 2 estrellas.
--
-- Los pedidos entregados con retraso presentan:
-- 34,61% de calificaciones de 4 y 5 estrellas.
-- 54,03% de calificaciones de 1 y 2 estrellas.
--
-- Interpretación:
-- Existe una fuerte asociación entre los retrasos
-- logísticos y las evaluaciones negativas de los clientes.
-- Más de la mitad de las reseñas de pedidos atrasados
-- corresponden a 1 o 2 estrellas.
--
-- Nota:
-- La asociación observada no demuestra causalidad.

-- ==========================================
-- 36. RESUMEN GENERAL DE VENDEDORES
-- ==========================================

-- Objetivo:
-- Conocer la cantidad de vendedores registrados,
-- vendedores activos y pedidos gestionados.

SELECT
    COUNT(DISTINCT s.seller_id) AS vendedores_registrados,
    COUNT(DISTINCT oi.seller_id) AS vendedores_activos,
    COUNT(DISTINCT oi.order_id) AS pedidos_gestionados,
    COUNT(*) AS unidades_vendidas,
    ROUND(SUM(oi.price)::numeric, 2) AS ventas_totales
FROM sellers s
LEFT JOIN order_items oi
    ON s.seller_id = oi.seller_id;

-- Resultado:
-- Vendedores registrados: 3.095.
-- Vendedores con actividad: 3.095.
-- Pedidos gestionados: 98.666.
-- Unidades vendidas: 112.650.
-- Ventas totales: R$ 13.594.800.
--
-- Interpretación:
-- Todos los vendedores registrados presentan
-- al menos una venta durante el período analizado.
-- La cantidad de unidades vendidas supera la
-- cantidad de pedidos debido a que un pedido
-- puede contener productos de distintos vendedores.

-- ==========================================
-- 37. TOP 10 VENDEDORES POR VENTAS
-- ==========================================

SELECT
    oi.seller_id,
    COUNT(DISTINCT oi.order_id) AS pedidos,
    COUNT(*) AS unidades_vendidas,
    ROUND(SUM(oi.price)::numeric, 2) AS ventas_totales
FROM order_items oi
GROUP BY oi.seller_id
ORDER BY ventas_totales DESC
LIMIT 10;

-- Resultado:
-- El vendedor líder genera R$ 229.474 en ventas.
-- El segundo vendedor genera R$ 222.776.
-- El tercer vendedor lidera en cantidad de pedidos
-- y unidades vendidas dentro del TOP 10.
--
-- Interpretación:
-- Los vendedores con mayor facturación no
-- necesariamente son los que gestionan más pedidos.
-- Existe una diferencia entre volumen de operaciones
-- y valor monetario generado.

-- ==========================================
-- 38. PARTICIPACIÓN DE LOS TOP 10 VENDEDORES
-- ==========================================

WITH ventas_vendedor AS (
    SELECT
        seller_id,
        SUM(price) AS ventas
    FROM order_items
    GROUP BY seller_id
),
ranking AS (
    SELECT
        seller_id,
        ventas,
        ROW_NUMBER() OVER (
            ORDER BY ventas DESC
        ) AS posicion
    FROM ventas_vendedor
)
SELECT
    ROUND(SUM(ventas)::numeric, 2) AS ventas_top_10,
    ROUND(
        (
            SUM(ventas) * 100.0 /
            (SELECT SUM(price) FROM order_items)
        )::numeric,
        2
    ) AS porcentaje_ventas_totales
FROM ranking
WHERE posicion <= 10;

-- Resultado:
-- Ventas TOP 10 vendedores: R$ 1.787.240.
-- Participación sobre ventas totales: 13,15%.
-- Participación del resto de vendedores: 86,85%.
--
-- Interpretación:
-- Los diez principales vendedores representan
-- el 13,15% de las ventas totales del marketplace.
-- Esto sugiere que las ventas no están excesivamente
-- concentradas en un grupo reducido de vendedores.

-- ==========================================
-- 39. CLASIFICACIÓN DE VENDEDORES POR VENTAS
-- ==========================================

WITH ventas_vendedor AS (
    SELECT
        seller_id,
        SUM(price) AS ventas
    FROM order_items
    GROUP BY seller_id
)
SELECT
    CASE
        WHEN ventas < 10000 THEN 'Pequeños'
        WHEN ventas <= 50000 THEN 'Medianos'
        ELSE 'Grandes'
    END AS segmento_vendedor,
    COUNT(*) AS cantidad_vendedores,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS porcentaje_vendedores,
    ROUND(SUM(ventas)::numeric, 2) AS ventas_totales
FROM ventas_vendedor
GROUP BY segmento_vendedor
ORDER BY ventas_totales DESC;

-- Resultado:
-- Pequeños: 2.803 vendedores (90,57%).
-- Ventas: R$ 4.583.860.
--
-- Medianos: 252 vendedores (8,14%).
-- Ventas: R$ 4.992.870.
--
-- Grandes: 40 vendedores (1,29%).
-- Ventas: R$ 4.014.920.
--
-- Interpretación:
-- Los vendedores medianos y grandes representan
-- solamente el 9,43% de la red, pero generan
-- aproximadamente el 66,27% de las ventas.
--
-- El marketplace presenta una distribución
-- desigual de la facturación entre vendedores.
--
-- Nota:
-- Los segmentos se definieron mediante umbrales
-- manuales de ventas, no mediante clustering.

-- ==========================================
-- 40. VENTA PROMEDIO POR VENDEDOR
--     SEGÚN SEGMENTO
-- ==========================================

WITH ventas_vendedor AS (
    SELECT
        seller_id,
        SUM(price) AS ventas
    FROM order_items
    GROUP BY seller_id
),
segmentacion AS (
    SELECT
        seller_id,
        ventas,
        CASE
            WHEN ventas < 10000 THEN 'Pequeños'
            WHEN ventas <= 50000 THEN 'Medianos'
            ELSE 'Grandes'
        END AS segmento
    FROM ventas_vendedor
)
SELECT
    segmento,
    COUNT(*) AS cantidad_vendedores,
    ROUND(AVG(ventas)::numeric, 2) AS venta_promedio_vendedor,
    ROUND(MIN(ventas)::numeric, 2) AS venta_minima,
    ROUND(MAX(ventas)::numeric, 2) AS venta_maxima
FROM segmentacion
GROUP BY segmento
ORDER BY venta_promedio_vendedor DESC;

-- Resultado:
-- Grandes: R$ 100.373,03 promedio por vendedor.
-- Medianos: R$ 19.812,98 promedio por vendedor.
-- Pequeños: R$ 1.635,34 promedio por vendedor.
--
-- Interpretación:
-- Los vendedores grandes generan aproximadamente
-- 61 veces más ventas que los vendedores pequeños.
-- Los vendedores medianos generan aproximadamente
-- 12 veces más ventas que los pequeños.
--
-- Existe una marcada diferencia de desempeño
-- comercial entre los segmentos.
--
-- Nota:
-- La clasificación utiliza umbrales de ventas
-- definidos manualmente.

-- ==========================================
-- 41. DISTRIBUCIÓN GEOGRÁFICA DE VENDEDORES
-- ==========================================

SELECT
    seller_state AS estado,
    COUNT(*) AS cantidad_vendedores,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS porcentaje_vendedores
FROM sellers
GROUP BY seller_state
ORDER BY cantidad_vendedores DESC
LIMIT 10;

-- Resultado:
-- São Paulo concentra 1.849 vendedores (59,74%).
-- Paraná ocupa el segundo lugar con 349 vendedores.
-- Minas Gerais ocupa el tercer lugar con 244.
--
-- Interpretación:
-- Existe una importante concentración geográfica
-- de vendedores en São Paulo.
--
-- Comparación:
-- São Paulo concentra el 59,74% de los vendedores,
-- pero el 41,98% de los clientes.
-- Esto representa una diferencia de 17,76 puntos
-- porcentuales entre ambas distribuciones.

-- ==========================================
-- 42. RELACIÓN ENTRE VENDEDORES Y CLIENTES
--     POR ESTADO
-- ==========================================

WITH vendedores AS (
    SELECT
        seller_state AS estado,
        COUNT(*) AS cantidad_vendedores
    FROM sellers
    GROUP BY seller_state
),
clientes AS (
    SELECT
        customer_state AS estado,
        COUNT(*) AS cantidad_clientes
    FROM customers
    GROUP BY customer_state
)
SELECT
    v.estado,
    v.cantidad_vendedores,
    c.cantidad_clientes,
    ROUND(
        (
            v.cantidad_vendedores::numeric /
            NULLIF(c.cantidad_clientes, 0)
        ) * 100,
        2
    ) AS vendedores_por_cada_100_clientes
FROM vendedores v
JOIN clientes c
    ON v.estado = c.estado
ORDER BY vendedores_por_cada_100_clientes DESC;

-- Resultado:
-- Paraná: 6,92 vendedores por cada 100 clientes.
-- Santa Catarina: 5,22.
-- São Paulo: 4,43.
--
-- Interpretación:
-- Paraná y Santa Catarina presentan la mayor
-- relación entre vendedores y clientes registrados.
-- São Paulo lidera en cantidad absoluta de vendedores,
-- pero no en presencia relativa respecto de clientes.
--
-- Nota:
-- La comparación utiliza el estado de residencia
-- registrado de clientes y vendedores. No representa
-- una relación comercial directa entre ambos.

-- ==========================================
-- 43. VENTAS SEGÚN ESTADO DEL VENDEDOR
-- ==========================================

SELECT
    s.seller_state AS estado,
    COUNT(DISTINCT s.seller_id) AS vendedores,
    COUNT(DISTINCT oi.order_id) AS pedidos,
    ROUND(SUM(oi.price)::numeric, 2) AS ventas_totales
FROM sellers s
JOIN order_items oi
    ON s.seller_id = oi.seller_id
GROUP BY s.seller_state
ORDER BY ventas_totales DESC
LIMIT 10;

-- Resultado:
-- São Paulo lidera con R$ 8.755.560 en ventas.
-- Paraná ocupa el segundo lugar con R$ 1.261.840.
-- Minas Gerais ocupa el tercer lugar con R$ 1.011.530.
--
-- Interpretación:
-- São Paulo concentra aproximadamente el 64,40%
-- de las ventas totales del marketplace.
-- Esto confirma su importancia como principal
-- centro comercial de Olist.
--
-- También destaca Bahía, que genera R$ 285.561
-- con solamente 19 vendedores registrados.
--
-- Nota:
-- Las ventas se atribuyen al estado registrado
-- del vendedor, no al estado del cliente.

-- ==========================================
-- 44. RESUMEN GENERAL DEL CATÁLOGO
-- ==========================================

SELECT
    COUNT(DISTINCT p.product_id) AS productos_registrados,
    COUNT(DISTINCT oi.product_id) AS productos_vendidos,
    COUNT(DISTINCT p.product_category_name) AS categorias_registradas,
    COUNT(*) AS unidades_vendidas,
    ROUND(SUM(oi.price)::numeric, 2) AS ventas_totales
FROM products p
LEFT JOIN order_items oi
    ON p.product_id = oi.product_id;

-- Resultado:
-- Productos registrados: 32.951.
-- Productos vendidos: 32.951.
-- Categorías registradas: 74.
-- Unidades vendidas: 112.650.
-- Ventas totales: R$ 13.595.300.
--
-- Interpretación:
-- Todos los productos registrados aparecen al menos
-- una vez en los registros de ventas.
-- Sin embargo, esto no implica que todos tengan
-- un volumen de demanda significativo.

-- ==========================================
-- 45. TOP 10 PRODUCTOS POR FACTURACIÓN
-- ==========================================

SELECT
    oi.product_id,
    COUNT(DISTINCT oi.order_id) AS pedidos,
    COUNT(*) AS unidades_vendidas,
    ROUND(SUM(oi.price)::numeric, 2) AS ventas_totales,
    ROUND(AVG(oi.price)::numeric, 2) AS precio_promedio
FROM order_items oi
GROUP BY oi.product_id
ORDER BY ventas_totales DESC
LIMIT 10;

-- Resultado:
-- El producto líder genera R$ 63.885 en ventas.
-- El tercer producto genera R$ 48.899 con 35 unidades.
-- El décimo producto vende 527 unidades.
--
-- Interpretación:
-- Los productos con mayor facturación no necesariamente
-- son los que tienen mayor volumen de unidades vendidas.
-- Algunos productos generan ingresos elevados debido
-- a su precio promedio, mientras otros destacan por volumen.

-- ==========================================
-- 46. TOP 10 PRODUCTOS POR UNIDADES VENDIDAS
-- ==========================================

SELECT
    oi.product_id,
    COUNT(DISTINCT oi.order_id) AS pedidos,
    COUNT(*) AS unidades_vendidas,
    ROUND(SUM(oi.price)::numeric, 2) AS ventas_totales,
    ROUND(AVG(oi.price)::numeric, 2) AS precio_promedio
FROM order_items oi
GROUP BY oi.product_id
ORDER BY unidades_vendidas DESC
LIMIT 10;

-- Resultado:
-- El producto aca2eb7d lidera con 527 unidades.
-- El producto 99a4788c ocupa el segundo lugar con 488.
-- Cinco productos aparecen en ambos TOP 10.
--
-- Interpretación:
-- Algunos productos destacan simultáneamente por
-- volumen y facturación.
-- Otros presentan un alto volumen de unidades,
-- pero una facturación relativamente baja.
--
-- Esto demuestra la importancia de analizar
-- conjuntamente volumen, precio y facturación.

-- ==========================================
-- 47. ESTADÍSTICAS GENERALES DE PRECIOS
-- ==========================================

SELECT
    ROUND(MIN(price)::numeric, 2) AS precio_minimo,
    ROUND(MAX(price)::numeric, 2) AS precio_maximo,
    ROUND(AVG(price)::numeric, 2) AS precio_promedio,
    ROUND(
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY price)::numeric,
        2
    ) AS precio_mediano
FROM order_items;

-- Resultado:
-- Precio mínimo: R$ 0,85.
-- Precio máximo: R$ 6.735,00.
-- Precio promedio: R$ 120,65.
-- Precio mediano: R$ 74,99.
--
-- Interpretación:
-- El precio promedio es superior a la mediana,
-- lo que sugiere una distribución sesgada hacia
-- los precios más elevados.
-- Algunos productos de alto valor incrementan
-- el promedio general.
--
-- La mediana representa mejor el precio central
-- de las unidades vendidas.

-- ==========================================
-- 48. DISTRIBUCIÓN DE UNIDADES POR RANGO
--     DE PRECIO
-- ==========================================

SELECT
    CASE
        WHEN price < 50 THEN 'Menos de R$ 50'
        WHEN price < 100 THEN 'R$ 50 - R$ 99,99'
        WHEN price < 250 THEN 'R$ 100 - R$ 249,99'
        WHEN price < 500 THEN 'R$ 250 - R$ 499,99'
        ELSE 'R$ 500 o más'
    END AS rango_precio,
    COUNT(*) AS unidades_vendidas,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS porcentaje_unidades,
    ROUND(SUM(price)::numeric, 2) AS ventas_totales
FROM order_items
GROUP BY rango_precio
ORDER BY MIN(price);

-- Resultado:
-- Menos de R$ 50: 34,64% de las unidades.
-- R$ 50 a R$ 99,99: 29,42%.
-- R$ 100 a R$ 249,99: 27,37%.
-- R$ 250 a R$ 499,99: 5,70%.
-- R$ 500 o más: 2,88%.
--
-- Interpretación:
-- El 64,06% de las unidades vendidas corresponde
-- a productos con precios inferiores a R$ 100.
--
-- Los productos de R$ 500 o más representan
-- solamente el 2,88% del volumen, pero generan
-- aproximadamente el 22,02% de las ventas.
--
-- Esto demuestra la diferencia entre volumen
-- comercial y contribución a la facturación.

-- ==========================================
-- 49. PRODUCTOS DE ALTO VALOR POR CATEGORÍA
-- ==========================================

SELECT
    COALESCE(
        p.product_category_name,
        'Sin categoría'
    ) AS categoria,
    COUNT(*) AS unidades_vendidas,
    ROUND(SUM(oi.price)::numeric, 2) AS ventas_totales,
    ROUND(AVG(oi.price)::numeric, 2) AS precio_promedio
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
WHERE oi.price >= 500
GROUP BY p.product_category_name
ORDER BY ventas_totales DESC
LIMIT 10;

-- Resultado:
-- Relojes y regalos lidera con R$ 479.867.
-- Belleza y salud ocupa el segundo lugar con R$ 302.144.
-- PCs presenta el mayor precio promedio del TOP 10:
-- R$ 1.103,61.
--
-- Interpretación:
-- Relojes y regalos destaca por su combinación
-- de volumen y facturación dentro del segmento
-- de productos de R$ 500 o más.
--
-- Las categorías tecnológicas presentan precios
-- promedio elevados, pero no necesariamente
-- lideran en facturación.

-- ==========================================
-- 50. PARTICIPACIÓN POR CATEGORÍA
--     EN PRODUCTOS DE ALTO VALOR
-- ==========================================

SELECT
    COALESCE(
        p.product_category_name,
        'Sin categoría'
    ) AS categoria,
    ROUND(SUM(oi.price)::numeric, 2) AS ventas_totales,
    ROUND(
        (
            SUM(oi.price) * 100.0 /
            SUM(SUM(oi.price)) OVER ()
        )::numeric,
        2
    ) AS participacion_porcentual
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
WHERE oi.price >= 500
GROUP BY p.product_category_name
ORDER BY ventas_totales DESC
LIMIT 10;

-- Resultado:
-- Relojes y regalos lidera con el 16,03%.
-- Belleza y salud ocupa el segundo lugar con 10,09%.
-- PCs representa el 7,45%.
-- Las diez principales categorías concentran el 66,84%.
--
-- Interpretación:
-- Las ventas de productos de alto valor están
-- distribuidas entre distintas categorías.
-- Relojes y regalos lidera individualmente,
-- pero no existe una categoría dominante.

-- ==========================================
-- 51. REVISIÓN DE TRADUCCIÓN DE CATEGORÍAS
-- ==========================================

SELECT *
FROM category_translation
LIMIT 15;

-- ==========================================
-- 52. TRADUCCIÓN DE CATEGORÍAS MEDIANTE JOIN
-- ==========================================

SELECT
    p.product_category_name AS categoria_portugues,
    ct.product_category_name_english AS categoria_ingles,
    COUNT(*) AS cantidad_productos
FROM products p
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY
    p.product_category_name,
    ct.product_category_name_english
ORDER BY cantidad_productos DESC
LIMIT 15;

-- Resultado:
-- bed_bath_table lidera con 3.029 productos registrados.
-- Le siguen sports_leisure (2.867) y furniture_decor (2.657).
--
-- Interpretación:
-- La categoría con mayor cantidad de productos registrados
-- no necesariamente es la que genera mayores ventas.
-- Es importante diferenciar el tamaño del catálogo
-- del rendimiento comercial de cada categoría.

-- ==========================================
-- 53. VALIDACIÓN DEL NIVEL DE DETALLE
--     DE ORDER_ITEMS
-- ==========================================

SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT order_id) AS pedidos,
    COUNT(DISTINCT product_id) AS productos,
    COUNT(DISTINCT seller_id) AS vendedores,
    COUNT(DISTINCT (order_id, order_item_id))
        AS combinaciones_pedido_producto
FROM order_items;

-- Resultado:
-- order_items contiene 112.650 registros.
-- Existen 98.666 pedidos con productos.
-- La combinación order_id + order_item_id
-- identifica de forma única cada registro.
--
-- Conclusión:
-- El nivel de detalle de nuestra futura tabla
-- analítica será una fila por producto vendido
-- dentro de un pedido.

-- ==========================================
-- 54. VALIDACIÓN DE RELACIÓN ORDER_ITEMS
--     CON ORDERS
-- ==========================================

SELECT
    COUNT(*) AS total_lineas,
    COUNT(o.order_id) AS lineas_con_pedido,
    COUNT(*) - COUNT(o.order_id) AS lineas_sin_pedido
FROM order_items oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id;

-- Resultado:
-- Las 112.650 líneas de order_items tienen
-- un pedido correspondiente en orders.
-- No existen líneas sin pedido asociado.
--
-- Conclusión:
-- La relación order_items -> orders
-- está validada mediante order_id.

-- ==========================================
-- 55. VALIDACIÓN DE RELACIÓN ORDER_ITEMS
--     CON PRODUCTS
-- ==========================================

SELECT
    COUNT(*) AS total_lineas,
    COUNT(p.product_id) AS lineas_con_producto,
    COUNT(*) - COUNT(p.product_id) AS lineas_sin_producto
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id;

-- Resultado:
-- Las 112.650 líneas de order_items tienen
-- un producto correspondiente en products.
-- No existen líneas sin producto asociado.
--
-- Conclusión:
-- La relación order_items -> products
-- está validada mediante product_id.

-- ==========================================
-- 56. VALIDACIÓN DE RELACIÓN ORDER_ITEMS
--     CON SELLERS
-- ==========================================

SELECT
    COUNT(*) AS total_lineas,
    COUNT(s.seller_id) AS lineas_con_vendedor,
    COUNT(*) - COUNT(s.seller_id) AS lineas_sin_vendedor
FROM order_items oi
LEFT JOIN sellers s
    ON oi.seller_id = s.seller_id;

-- Resultado:
-- Las 112.650 líneas de order_items tienen
-- un vendedor correspondiente en sellers.
-- No existen líneas sin vendedor asociado.
--
-- Conclusión:
-- La relación order_items -> sellers
-- está validada mediante seller_id.

-- ==========================================
-- 57. VALIDACIÓN DEL NIVEL DE DETALLE
--     DE ORDER_PAYMENTS
-- ==========================================

SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT order_id) AS pedidos_con_pago,
    COUNT(DISTINCT payment_type) AS tipos_de_pago,
    SUM(payment_value) AS valor_total_pagos
FROM order_payments;

-- Resultado:
-- order_payments contiene 103.886 registros.
-- Existen 99.440 pedidos con registros de pago.
-- Se identifican 5 tipos de pago.
--
-- Interpretación:
-- Un pedido puede tener múltiples registros de pago.
-- No debemos unir directamente order_payments
-- con order_items sin agregar previamente los pagos.
--
-- Se detecta un pedido de diferencia respecto
-- al total de registros de orders.

-- ==========================================
-- 58. PEDIDOS SIN REGISTRO DE PAGO
-- ==========================================

SELECT
    o.order_status,
    COUNT(*) AS cantidad_pedidos
FROM orders o
LEFT JOIN order_payments op
    ON o.order_id = op.order_id
WHERE op.order_id IS NULL
GROUP BY o.order_status
ORDER BY cantidad_pedidos DESC;

-- Resultado:
-- Se identifica 1 pedido sin registro de pago.
-- Su estado es delivered.
--
-- Tratamiento:
-- Se conserva el pedido.
-- No se deben inventar valores de pago ni eliminarlo.
-- Se documenta como una excepción de los datos.

-- ==========================================
-- 59. RESUMEN DE PAGOS POR PEDIDO
-- ==========================================

SELECT
    order_id,
    SUM(payment_value) AS total_pagado,
    COUNT(*) AS cantidad_registros_pago,
    COUNT(DISTINCT payment_type) AS tipos_pago_utilizados,
    MAX(payment_installments) AS maximo_cuotas
FROM order_payments
GROUP BY order_id
LIMIT 10;

-- Resultado:
-- Se obtiene un resumen de pagos por pedido.
-- Se calcula el monto total pagado, la cantidad
-- de registros, los medios de pago utilizados
-- y el máximo de cuotas.
--
-- Interpretación:
-- GROUP BY order_id permite consolidar
-- los múltiples registros de pago de un pedido
-- en una sola fila.


-- ==========================================
-- 60. DISTRIBUCIÓN DE REGISTROS DE PAGO
--     POR PEDIDO
-- ==========================================

SELECT
    cantidad_registros_pago,
    COUNT(*) AS cantidad_pedidos
FROM (
    SELECT
        order_id,
        COUNT(*) AS cantidad_registros_pago
    FROM order_payments
    GROUP BY order_id
) pagos_por_pedido
GROUP BY cantidad_registros_pago
ORDER BY cantidad_registros_pago;

-- Resultado:
-- 96.479 pedidos tienen un registro de pago.
-- 2.961 pedidos tienen dos o más registros.
-- El máximo observado es de 29 registros en un pedido.
--
-- Interpretación:
-- La mayoría de los pedidos tiene un solo registro,
-- pero existen pedidos con múltiples registros de pago.
-- Por ello, debemos consolidar order_payments
-- a nivel de order_id antes de unirlo con order_items.

-- ==========================================
-- 61. VALIDACIÓN DEL RESUMEN DE PAGOS
--     UNA FILA POR PEDIDO
-- ==========================================

SELECT
    COUNT(*) AS total_pedidos_resumidos,
    COUNT(DISTINCT order_id) AS pedidos_unicos,
    COUNT(*) - COUNT(DISTINCT order_id) AS posibles_duplicados
FROM (
    SELECT
        order_id,
        SUM(payment_value) AS total_pagado
    FROM order_payments
    GROUP BY order_id
) pagos_resumidos;

-- Resultado:
-- El resumen de pagos contiene 99.440 registros.
-- Todos corresponden a pedidos únicos.
-- No existen duplicados de order_id.
--
-- Conclusión:
-- La agregación de order_payments por order_id
-- está validada y puede utilizarse para el JOIN.

-- ==========================================
-- 62. VALIDACIÓN DE RELACIÓN ORDERS
--     CON CUSTOMERS
-- ==========================================

SELECT
    COUNT(*) AS total_pedidos,
    COUNT(c.customer_id) AS pedidos_con_cliente,
    COUNT(*) - COUNT(c.customer_id) AS pedidos_sin_cliente
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id;

-- Resultado:
-- Los 99.441 pedidos tienen un cliente asociado.
-- No existen pedidos sin correspondencia en customers.
--
-- Conclusión:
-- La relación orders -> customers está validada
-- mediante customer_id.

-- ==========================================
-- 63. PRIMERA INTEGRACIÓN DE TABLAS
--     BASE DE VENTAS
-- ==========================================

SELECT
    oi.order_id,
    oi.order_item_id,
    o.order_status,
    o.order_purchase_timestamp,
    oi.product_id,
    ct.product_category_name_english AS categoria,
    oi.seller_id,
    oi.price,
    oi.freight_value
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
JOIN sellers s
    ON oi.seller_id = s.seller_id
LIMIT 15;

-- ==========================================
-- 64. VALIDACIÓN DE REGISTROS TRAS LOS JOIN
-- ==========================================

SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT (oi.order_id, oi.order_item_id))
        AS combinaciones_unicas,
    COUNT(*) - COUNT(
        DISTINCT (oi.order_id, oi.order_item_id)
    ) AS registros_duplicados
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
JOIN sellers s
    ON oi.seller_id = s.seller_id;

-- ==========================================
-- 65. INTEGRACIÓN DE INFORMACIÓN DE CLIENTES
-- ==========================================

SELECT
    oi.order_id,
    oi.order_item_id,
    o.order_status,
    o.order_purchase_timestamp,
    c.customer_city,
    c.customer_state,
    oi.product_id,
    ct.product_category_name_english AS categoria,
    oi.seller_id,
    oi.price,
    oi.freight_value
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
JOIN sellers s
    ON oi.seller_id = s.seller_id
LIMIT 15;

-- ==========================================
-- 66. VALIDACIÓN DE REGISTROS CON CLIENTES
-- ==========================================

SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT (oi.order_id, oi.order_item_id))
        AS combinaciones_unicas,
    COUNT(*) - COUNT(
        DISTINCT (oi.order_id, oi.order_item_id)
    ) AS registros_duplicados
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
JOIN sellers s
    ON oi.seller_id = s.seller_id;

-- ==========================================
-- 67. INTEGRACIÓN DE PAGOS RESUMIDOS
-- ==========================================

SELECT
    oi.order_id,
    oi.order_item_id,
    o.order_status,
    o.order_purchase_timestamp,
    c.customer_city,
    c.customer_state,
    oi.product_id,
    ct.product_category_name_english AS categoria,
    oi.seller_id,
    oi.price,
    oi.freight_value,
    pr.total_pagado,
    pr.cantidad_registros_pago,
    pr.tipos_pago_utilizados,
    pr.maximo_cuotas
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
JOIN sellers s
    ON oi.seller_id = s.seller_id
LEFT JOIN (
    SELECT
        order_id,
        SUM(payment_value) AS total_pagado,
        COUNT(*) AS cantidad_registros_pago,
        COUNT(DISTINCT payment_type) AS tipos_pago_utilizados,
        MAX(payment_installments) AS maximo_cuotas
    FROM order_payments
    GROUP BY order_id
) pr
    ON oi.order_id = pr.order_id
LIMIT 15;

-- Resultado:
-- La integración de pagos funciona correctamente.
-- Los pedidos muestran sus importes consolidados
-- junto con la información de productos y clientes.
--
-- Observación:
-- En los registros revisados, total_pagado coincide
-- con price + freight_value.
--
-- Precaución:
-- total_pagado se repite en cada línea del pedido.
-- No sumar directamente esta columna en Power BI
-- sin controlar el nivel de detalle.

-- ==========================================
-- 68. VALIDACIÓN FINAL DE LA INTEGRACIÓN
-- ==========================================

SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT (oi.order_id, oi.order_item_id))
        AS combinaciones_unicas,
    COUNT(*) - COUNT(
        DISTINCT (oi.order_id, oi.order_item_id)
    ) AS registros_duplicados,
    COUNT(pr.order_id) AS lineas_con_pago,
    COUNT(*) - COUNT(pr.order_id) AS lineas_sin_pago
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
JOIN sellers s
    ON oi.seller_id = s.seller_id
LEFT JOIN (
    SELECT
        order_id,
        SUM(payment_value) AS total_pagado
    FROM order_payments
    GROUP BY order_id
) pr
    ON oi.order_id = pr.order_id;

-- Resultado:
-- La integración final conserva 112.650 registros.
-- Las 112.650 combinaciones pedido + ítem son únicas.
-- No existen registros duplicados.
-- 112.647 líneas tienen información de pago.
-- 3 líneas no tienen pago asociado.
--
-- Interpretación:
-- Las 3 líneas sin pago pertenecen a un único pedido
-- que no tiene registros en order_payments.
-- Se conserva mediante LEFT JOIN.
--
-- Conclusión:
-- La integración de las tablas está validada.

-- ==========================================
-- 69. CREACIÓN DE VISTA ANALÍTICA DE VENTAS
-- ==========================================

CREATE OR REPLACE VIEW vw_olist_sales_detail AS

SELECT
    oi.order_id,
    oi.order_item_id,

    -- Información del pedido
    o.order_status,
    NULLIF(
        TRIM(o.order_purchase_timestamp), ''
    )::timestamp AS order_purchase_timestamp,

    -- Información del cliente
    c.customer_city,
    c.customer_state,

    -- Información del producto
    oi.product_id,
    ct.product_category_name_english AS categoria,

    -- Información del vendedor
    oi.seller_id,
    s.seller_state,

    -- Valores de la venta
    oi.price,
    oi.freight_value,
    oi.price + oi.freight_value AS total_item_com_frete,

    -- Información de pagos
    pr.total_pagado,
    pr.cantidad_registros_pago,
    pr.tipos_pago_utilizados,
    pr.maximo_cuotas

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN customers c
    ON o.customer_id = c.customer_id

JOIN products p
    ON oi.product_id = p.product_id

LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name

JOIN sellers s
    ON oi.seller_id = s.seller_id

LEFT JOIN (
    SELECT
        order_id,
        SUM(payment_value) AS total_pagado,
        COUNT(*) AS cantidad_registros_pago,
        COUNT(DISTINCT payment_type) AS tipos_pago_utilizados,
        MAX(payment_installments) AS maximo_cuotas
    FROM order_payments
    GROUP BY order_id
) pr
    ON oi.order_id = pr.order_id;

-- ==========================================
-- 70. CONSULTA DE LA VISTA ANALÍTICA
-- ==========================================

SELECT *
FROM vw_olist_sales_detail
LIMIT 10;

-- ==========================================
-- 71. VALIDACIÓN DE LA VISTA ANALÍTICA
-- ==========================================

SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT (order_id, order_item_id))
        AS combinaciones_unicas
FROM vw_olist_sales_detail;

-- ==========================================
-- 72. RESUMEN GENERAL DE VENTAS
-- ==========================================

SELECT
    COUNT(*) AS total_lineas,
    COUNT(DISTINCT order_id) AS total_pedidos,
    COUNT(DISTINCT product_id) AS productos_distintos,
    ROUND(SUM(price)::numeric, 2) AS ventas_productos,
    ROUND(SUM(freight_value)::numeric, 2) AS total_fletes,
    ROUND(SUM(price + freight_value)::numeric, 2)
        AS ventas_mas_fletes
FROM vw_olist_sales_detail;

-- ==========================================
-- 73. VALIDACIÓN DE VALORES NULOS
--     EN PRECIO Y FLETE
-- ==========================================

SELECT
    COUNT(*) AS total_registros,

    COUNT(*) FILTER (
        WHERE price IS NULL
    ) AS precios_nulos,

    COUNT(*) FILTER (
        WHERE freight_value IS NULL
    ) AS fletes_nulos,

    COUNT(*) FILTER (
        WHERE price IS NULL
           OR freight_value IS NULL
    ) AS registros_con_algun_nulo,

    ROUND(
        SUM(COALESCE(price, 0) + COALESCE(freight_value, 0))::numeric,
        2
    ) AS total_con_nulos_en_cero

FROM vw_olist_sales_detail;

-- ==========================================
-- 74. AUDITORÍA DE IMPORTES DE VENTAS
-- ==========================================

SELECT
    ROUND(SUM(price)::numeric, 2) AS total_productos,

    ROUND(SUM(freight_value)::numeric, 2) AS total_fletes,

    ROUND(
        (SUM(price) + SUM(freight_value))::numeric,
        2
    ) AS suma_componentes,

    ROUND(
        SUM(price + freight_value)::numeric,
        2
    ) AS suma_por_registro,

    ROUND(
        (
            SUM(price + freight_value)
            - SUM(price)
            - SUM(freight_value)
        )::numeric,
        2
    ) AS diferencia

FROM vw_olist_sales_detail;

-- ==========================================
-- 75. DETECCIÓN DE DIFERENCIAS POR REGISTRO
-- ==========================================

SELECT
    COUNT(*) AS total_registros,

    COUNT(*) FILTER (
        WHERE ROUND(
            (price + freight_value)::numeric, 2
        ) <>
        ROUND(price::numeric, 2) +
        ROUND(freight_value::numeric, 2)
    ) AS registros_con_diferencias,

    ROUND(
        SUM(
            (price + freight_value)::numeric
            - price::numeric
            - freight_value::numeric
        ), 2
    ) AS diferencia_acumulada

FROM vw_olist_sales_detail;

-- ==========================================
-- 76. AUDITORÍA DE IMPORTES CON NUMERIC
-- ==========================================

SELECT
    ROUND(SUM(price::numeric), 2) AS total_productos,

    ROUND(SUM(freight_value::numeric), 2) AS total_fletes,

    ROUND(
        SUM(price::numeric + freight_value::numeric), 2
    ) AS total_por_registro,

    ROUND(
        SUM(price::numeric) + SUM(freight_value::numeric), 2
    ) AS total_por_componentes

FROM vw_olist_sales_detail;

-- Resultado:
-- Se recalculan los importes utilizando NUMERIC.
-- Ventas de productos: R$ 13.591.643,70.
-- Fletes: R$ 2.251.909,54.
-- Total productos + fletes: R$ 15.843.553,24.
--
-- Conclusión:
-- Ambos métodos de agregación entregan el mismo total.
-- Se utilizará NUMERIC para los cálculos financieros
-- y ROUND al final de las agregaciones.

-- ==========================================
-- 77. COMPARACIÓN ENTRE VENTAS Y PAGOS
-- ==========================================

WITH ventas_por_pedido AS (
    SELECT
        order_id,
        SUM(price::numeric + freight_value::numeric)
            AS total_venta
    FROM vw_olist_sales_detail
    GROUP BY order_id
),

pagos_por_pedido AS (
    SELECT
        order_id,
        SUM(payment_value::numeric) AS total_pagado
    FROM order_payments
    GROUP BY order_id
)

SELECT
    COUNT(*) AS pedidos_comparados,

    ROUND(SUM(v.total_venta), 2) AS total_ventas,
    
    -- Resultado:
-- Se comparan ventas + fletes contra pagos registrados.
-- Pedidos comparados: 98.665.
-- Total ventas + fletes: R$ 15.843.409,78.
-- Total pagos: R$ 15.846.280,19.
-- Diferencia: R$ 2.870,41.
--
-- Interpretación:
-- Los pagos superan ligeramente el valor de ventas
-- más fletes (aproximadamente 0,018%).
-- La diferencia queda pendiente de investigación.
    
    -- ==========================================
-- 78. PEDIDOS CON DIFERENCIAS ENTRE
--     VENTAS Y PAGOS
-- ==========================================

WITH ventas_por_pedido AS (
    SELECT
        order_id,
        SUM(price::numeric + freight_value::numeric)
            AS total_venta
    FROM vw_olist_sales_detail
    GROUP BY order_id
),

pagos_por_pedido AS (
    SELECT
        order_id,
        SUM(payment_value::numeric) AS total_pagado
    FROM order_payments
    GROUP BY order_id
)

SELECT
    v.order_id,
    ROUND(v.total_venta, 2) AS total_venta,
    ROUND(p.total_pagado, 2) AS total_pagado,
    ROUND(p.total_pagado - v.total_venta, 2) AS diferencia
FROM ventas_por_pedido v
JOIN pagos_por_pedido p
    ON v.order_id = p.order_id
WHERE ABS(p.total_pagado - v.total_venta) > 0.01
ORDER BY ABS(p.total_pagado - v.total_venta) DESC
LIMIT 15;

    ROUND(SUM(p.total_pagado), 2) AS total_pagos,

    ROUND(
        SUM(p.total_pagado) - SUM(v.total_venta), 2
    ) AS diferencia

FROM ventas_por_pedido v
JOIN pagos_por_pedido p
    ON v.order_id = p.order_id;

-- ==========================================
-- 79. INVESTIGACIÓN DE UN PEDIDO
--     CON DIFERENCIA FINANCIERA
-- ==========================================

SELECT
    oi.order_id,
    oi.order_item_id,
    oi.product_id,
    oi.price,
    oi.freight_value,
    oi.price + oi.freight_value AS total_item
FROM order_items oi
WHERE oi.order_id = 'ce6d150fb29ada17d2082f4847107665'
ORDER BY oi.order_item_id;

-- ==========================================
-- 80. REGISTROS DE PAGO DEL PEDIDO
-- ==========================================

SELECT
    order_id,
    payment_type,
    payment_value,
    payment_installments
FROM order_payments
WHERE order_id = 'ce6d150fb29ada17d2082f4847107665';

-- Investigación del pedido:
-- ce6d150fb29ada17d2082f4847107665
--
-- Producto + flete: R$ 1.403,66.
-- Pago registrado: R$ 1.586,47.
-- Diferencia: R$ 182,81.
-- Medio de pago: credit_card.
-- Cuotas: 10.
--
-- Interpretación:
-- El pago supera el valor de venta registrado.
-- Se desconoce la causa de la diferencia.
-- No clasificar automáticamente como intereses.

-- CIERRE DE AUDITORÍA DE VENTAS Y PAGOS
--
-- Se compararon ventas + fletes con pagos registrados.
-- Pedidos comparados: 98.665.
-- Diferencia agregada: R$ 2.870,41.
--
-- Se identificaron diferencias individuales entre pedidos.
-- Se investigó un caso representativo, sin determinar
-- una causa concluyente para la discrepancia.
--
-- Decisión:
-- Se documenta la diferencia como observación de calidad
-- de datos. No se modifican los importes originales.
-- No se continúa con investigaciones individuales.

-- ==========================================
-- 82. MÉTRICAS MENSUALES DE VENTAS
-- ==========================================

SELECT
    DATE_TRUNC(
        'month',
        order_purchase_timestamp
    )::date AS mes,

    COUNT(DISTINCT order_id) AS total_pedidos,

    COUNT(*) AS unidades_vendidas,

    ROUND(
        SUM(price::numeric), 2
    ) AS ventas_productos,

    ROUND(
        SUM(freight_value::numeric), 2
    ) AS total_fletes,

    ROUND(
        AVG(price::numeric), 2
    ) AS precio_promedio_producto

FROM vw_olist_sales_detail

GROUP BY DATE_TRUNC(
    'month',
    order_purchase_timestamp
)

ORDER BY mes;

-- Resultado:
-- Se obtienen métricas mensuales de pedidos,
-- unidades, ventas de productos, fletes
-- y precio promedio por unidad.
--
-- Observación:
-- Octubre de 2016 registra 308 pedidos y 363 unidades.
-- Septiembre y diciembre tienen actividad reducida.
--
-- Precaución:
-- Los primeros meses del período tienen cobertura parcial.

-- ==========================================
-- 83. MÉTRICAS MENSUALES: PEDIDOS Y ENTREGAS
-- ==========================================

SELECT
    DATE_TRUNC('month', order_purchase_timestamp)::date AS mes,

    COUNT(DISTINCT order_id) AS pedidos_recibidos,

    COUNT(DISTINCT order_id)
        FILTER (WHERE order_status = 'delivered') AS pedidos_entregados,

    COUNT(*)
        FILTER (WHERE order_status = 'delivered') AS unidades_entregadas,

    ROUND(
        SUM(price::numeric)
        FILTER (WHERE order_status = 'delivered'), 2
    ) AS ventas_productos_entregados,

    ROUND(
        SUM(freight_value::numeric)
        FILTER (WHERE order_status = 'delivered'), 2
    ) AS fletes_entregados

FROM vw_olist_sales_detail

GROUP BY DATE_TRUNC('month', order_purchase_timestamp)
ORDER BY mes;

-- ==========================================
-- VISTA 1: RESUMEN MENSUAL DE VENTAS
-- ==========================================

CREATE OR REPLACE VIEW vw_sales_overview AS

SELECT
    DATE_TRUNC('month', order_purchase_timestamp)::date AS mes,

    COUNT(DISTINCT order_id) AS pedidos_recibidos,

    COUNT(DISTINCT order_id)
        FILTER (WHERE order_status = 'delivered') AS pedidos_entregados,

    COUNT(*)
        FILTER (WHERE order_status = 'delivered') AS unidades_entregadas,

    ROUND(
        SUM(price::numeric)
        FILTER (WHERE order_status = 'delivered'), 2
    ) AS ventas_productos_entregados,

    ROUND(
        SUM(freight_value::numeric)
        FILTER (WHERE order_status = 'delivered'), 2
    ) AS fletes_entregados

FROM vw_olist_sales_detail

GROUP BY DATE_TRUNC('month', order_purchase_timestamp);

SELECT *
FROM vw_sales_overview
ORDER BY mes;


-- ==========================================
-- 84. ANÁLISIS DE VENTAS POR CATEGORÍA
-- ==========================================

SELECT
    categoria,

    COUNT(DISTINCT order_id) AS pedidos,

    COUNT(*) AS unidades_vendidas,

    ROUND(SUM(price::numeric), 2) AS ventas_productos,

    ROUND(AVG(price::numeric), 2) AS precio_promedio,

    ROUND(
        SUM(price::numeric) /
        NULLIF(COUNT(*), 0), 2
    ) AS ingreso_promedio_por_unidad

FROM vw_olist_sales_detail

WHERE order_status = 'delivered'

GROUP BY categoria

ORDER BY ventas_productos DESC;

-- ==========================================
-- VISTA 2: VENTAS POR CATEGORÍA
-- ==========================================

CREATE OR REPLACE VIEW vw_sales_by_category AS

SELECT
    COALESCE(categoria, 'sin_categoria') AS categoria,

    COUNT(DISTINCT order_id) AS pedidos,

    COUNT(*) AS unidades_vendidas,

    ROUND(SUM(price::numeric), 2) AS ventas_productos,

    ROUND(AVG(price::numeric), 2) AS precio_promedio

FROM vw_olist_sales_detail

WHERE order_status = 'delivered'

GROUP BY categoria;

SELECT *
FROM vw_sales_by_category
ORDER BY ventas_productos DESC;

-- ==========================================
-- 85. ANÁLISIS DE CLIENTES
-- ==========================================

SELECT
    c.customer_state AS estado,

    COUNT(DISTINCT c.customer_unique_id) AS clientes,

    COUNT(DISTINCT o.order_id) AS pedidos,

    ROUND(
        SUM(oi.price::numeric), 2
    ) AS ventas_productos,

    ROUND(
        SUM(oi.price::numeric) /
        NULLIF(COUNT(DISTINCT o.order_id), 0), 2
    ) AS venta_promedio_por_pedido

FROM customers c

JOIN orders o
    ON c.customer_id = o.customer_id

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status = 'delivered'

GROUP BY c.customer_state

ORDER BY ventas_productos DESC;

-- ==========================================
-- VISTA 3: ANÁLISIS DE CLIENTES POR ESTADO
-- ==========================================

CREATE OR REPLACE VIEW vw_customer_analysis AS

SELECT
    c.customer_state AS estado,

    COUNT(DISTINCT c.customer_unique_id) AS clientes,

    COUNT(DISTINCT o.order_id) AS pedidos,

    ROUND(SUM(oi.price::numeric), 2) AS ventas_productos,

    ROUND(
        SUM(oi.price::numeric) /
        NULLIF(COUNT(DISTINCT o.order_id), 0), 2
    ) AS venta_promedio_por_pedido

FROM customers c

JOIN orders o
    ON c.customer_id = o.customer_id

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status = 'delivered'

GROUP BY c.customer_state;

SELECT *
FROM vw_customer_analysis
ORDER BY ventas_productos DESC;

-- ==========================================
-- 86. ANÁLISIS DE RENDIMIENTO DE VENDEDORES
-- ==========================================

SELECT
    s.seller_id,
    s.seller_state AS estado,

    COUNT(DISTINCT oi.order_id) AS pedidos,

    COUNT(*) AS unidades_vendidas,

    ROUND(SUM(oi.price::numeric), 2) AS ventas_productos,

    ROUND(
        SUM(oi.price::numeric) /
        NULLIF(COUNT(DISTINCT oi.order_id), 0), 2
    ) AS venta_promedio_por_pedido

FROM sellers s

JOIN order_items oi
    ON s.seller_id = oi.seller_id

JOIN orders o
    ON oi.order_id = o.order_id

WHERE o.order_status = 'delivered'

GROUP BY s.seller_id, s.seller_state

ORDER BY ventas_productos DESC;

-- ==========================================
-- VISTA 4: RENDIMIENTO DE VENDEDORES
-- ==========================================

CREATE OR REPLACE VIEW vw_seller_performance AS

SELECT
    s.seller_id,

    s.seller_state AS estado,

    COUNT(DISTINCT oi.order_id) AS pedidos,

    COUNT(*) AS unidades_vendidas,

    ROUND(SUM(oi.price::numeric), 2) AS ventas_productos,

    ROUND(
        SUM(oi.price::numeric) /
        NULLIF(COUNT(DISTINCT oi.order_id), 0), 2
    ) AS venta_promedio_por_pedido

FROM sellers s

JOIN order_items oi
    ON s.seller_id = oi.seller_id

JOIN orders o
    ON oi.order_id = o.order_id

WHERE o.order_status = 'delivered'

GROUP BY s.seller_id, s.seller_state;

SELECT *
FROM vw_seller_performance
ORDER BY ventas_productos DESC
LIMIT 10;