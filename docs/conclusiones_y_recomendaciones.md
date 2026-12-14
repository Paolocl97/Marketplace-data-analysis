# Conclusiones y recomendaciones de negocio

## 1. Resumen ejecutivo

El análisis de vendedores del marketplace Olist permitió estudiar el comportamiento comercial de 2.970 vendedores con al menos un pedido entregado.

Se analizaron métricas de pedidos, unidades vendidas, ventas de productos y venta promedio por pedido. Posteriormente, mediante K-Means, se identificaron tres segmentos exploratorios con características comerciales diferenciadas.

El volumen total de ventas de productos considerado en el análisis fue de aproximadamente R$13,22 millones.

## 2. Principales hallazgos

### Segmento 1: Baja actividad

- Vendedores: 1.284 (43,23%).
- Mediana de pedidos: 3.
- Mediana de ventas de productos: R$180,80.
- Mediana de venta promedio por pedido: R$64,31.

Este grupo concentra la mayor cantidad de vendedores y presenta niveles relativamente bajos de actividad comercial.

**Oportunidad de negocio:** estudiar posibles iniciativas de activación, capacitación y acompañamiento comercial para vendedores con baja actividad.

### Segmento 2: Alto volumen

- Vendedores: 859 (28,92%).
- Mediana de pedidos: 48.
- Mediana de ventas de productos: R$5.231,02.
- Mediana de venta promedio por pedido: R$105,14.

Este grupo se caracteriza por una actividad comercial considerablemente superior, tanto en cantidad de pedidos como en unidades vendidas.

**Oportunidad de negocio:** analizar estrategias de retención, continuidad operativa y capacidad logística para vendedores con mayor volumen.

### Segmento 3: Alto ticket

- Vendedores: 827 (27,85%).
- Mediana de pedidos: 6.
- Mediana de ventas de productos: R$1.334,67.
- Mediana de venta promedio por pedido: R$264,45.

Este grupo presenta un valor promedio por pedido superior al de los otros segmentos, aunque su volumen de actividad es menor que el del grupo de alto volumen.

**Oportunidad de negocio:** investigar categorías, productos y características comerciales que expliquen los mayores valores por pedido.

## 3. Interpretación general

Los resultados muestran que los vendedores no presentan un único patrón de comportamiento comercial.

Se identifican perfiles diferenciados entre vendedores con baja actividad, vendedores con alto volumen de operaciones y vendedores con mayor valor promedio por pedido.

Esta clasificación permite explorar estrategias comerciales diferenciadas en lugar de aplicar las mismas acciones a todos los vendedores.

Los segmentos deben interpretarse como agrupaciones exploratorias y no como evaluaciones definitivas de la calidad o rentabilidad de cada vendedor.

## 4. Recomendaciones

A partir de los resultados se proponen las siguientes líneas de investigación y acción:

1. **Activación de vendedores:** investigar qué factores explican la baja actividad y evaluar programas de acompañamiento.
2. **Retención de vendedores de alto volumen:** estudiar posibles riesgos operacionales y necesidades de soporte logístico.
3. **Análisis de vendedores de alto ticket:** identificar categorías y características de productos asociadas a mayores valores por pedido.
4. **Análisis complementario:** incorporar puntualidad de entrega, cancelaciones, reseñas y satisfacción del cliente para enriquecer la evaluación del desempeño.
5. **Seguimiento temporal:** estudiar cómo evolucionan los segmentos a lo largo del tiempo para identificar cambios en el comportamiento comercial.

## 5. Limitaciones de las conclusiones

- Las métricas se calcularon considerando pedidos entregados.
- Las ventas corresponden al precio de los productos y excluyen los costos de envío.
- El análisis no incorpora costos, comisiones ni márgenes de rentabilidad.
- No se evaluó causalidad entre las características de los vendedores y sus resultados comerciales.
- Los segmentos fueron construidos mediante variables de actividad y valor, por lo que no representan una evaluación integral del desempeño.
- Las recomendaciones son hipótesis de negocio que requerirían análisis adicionales para convertirse en decisiones operacionales.

## 6. Conclusión final

El proyecto demuestra cómo integrar SQL, Python, Machine Learning y Business Intelligence para transformar datos transaccionales en información útil para el análisis comercial.

La segmentación permite identificar patrones de comportamiento y formular hipótesis para orientar futuras iniciativas de gestión de vendedores.

El principal valor del análisis no está únicamente en la aplicación de K-Means, sino en el proceso completo de extracción, validación, transformación, interpretación y comunicación de los datos.