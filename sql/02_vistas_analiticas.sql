-- =====================================================
-- PROYECTO: OLIST MARKETPLACE DATA ANALYSIS
-- ARCHIVO: 02_vistas_analiticas.sql
-- DESCRIPCIÓN: Vistas analíticas para análisis comercial
-- =====================================================


-- =====================================================
-- VISTA 1: DETALLE GENERAL DE VENTAS
-- Nombre: vw_olist_sales_detail
--
-- Objetivo:
-- Integrar información de pedidos, productos,
-- vendedores, clientes y pagos en una sola vista.
--
-- Granularidad:
-- Una fila por producto dentro de cada pedido.
-- =====================================================

CREATE OR REPLACE VIEW vw_olist_sales_detail AS

SELECT
    oi.order_id,
    oi.order_item_id,

    o.order_status,

    NULLIF(
        TRIM(o.order_purchase_timestamp), ''
    )::timestamp AS order_purchase_timestamp,

    c.customer_city,
    c.customer_state,

    oi.product_id,
    ct.product_category_name_english AS categoria,

    oi.seller_id,
    s.seller_state,

    oi.price,
    oi.freight_value,

    oi.price + oi.freight_value AS total_item_com_frete,

    pr.total_pagado,
    pr.cantidad_registros_pago,
    pr.tipos_pago_utilizados,
    pr.maximo_cuotas

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN products p
    ON oi.product_id = p.product_id

LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name

JOIN sellers s
    ON oi.seller_id = s.seller_id

JOIN customers c
    ON o.customer_id = c.customer_id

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

SELECT COUNT(*) AS total_registros
FROM vw_olist_sales_detail;


-- =====================================================
-- VISTA 2: RESUMEN MENSUAL DE VENTAS
-- Nombre: vw_sales_overview
--
-- Objetivo:
-- Analizar la evolución mensual de pedidos,
-- unidades y ventas de productos entregados.
--
-- Granularidad: una fila por mes.
-- =====================================================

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

-- =====================================================
-- VISTA 3: VENTAS POR CATEGORÍA
-- Nombre: vw_sales_by_category
--
-- Objetivo:
-- Identificar las categorías que generan
-- mayores ingresos y volumen de ventas.
--
-- Granularidad: una fila por categoría.
-- =====================================================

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

-- =====================================================
-- VISTA 4: ANÁLISIS DE CLIENTES POR ESTADO
-- Nombre: vw_customer_analysis
--
-- Objetivo:
-- Analizar la distribución geográfica de clientes,
-- pedidos e ingresos por estado brasileño.
--
-- Granularidad: una fila por estado.
-- =====================================================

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

-- =====================================================
-- VISTA 5: RENDIMIENTO DE VENDEDORES
-- Nombre: vw_seller_performance
--
-- Objetivo:
-- Analizar ventas, pedidos y unidades por vendedor.
--
-- Granularidad: una fila por vendedor.
-- =====================================================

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

SELECT
    table_name AS nombre_vista
FROM information_schema.views
WHERE table_schema = 'public'
AND table_name IN (
    'vw_olist_sales_detail',
    'vw_sales_overview',
    'vw_sales_by_category',
    'vw_customer_analysis',
    'vw_seller_performance'
)
ORDER BY table_name;