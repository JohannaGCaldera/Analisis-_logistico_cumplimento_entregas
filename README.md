# Análisis Logístico y Cumplimiento de Entregas (OTIF) — MySQL & Power BI



Proyecto integral (End-to-End) de Análisis de datos aplicado a la cadena de suministro y gestión de inventario. A partir de un histórico de 1.000 pedidos distribuidos entre 2025 y 2026, se realizó un proceso completo de limpieza y auditoría de datos en MySQL, seguido de la resolución de 6 preguntas clave de negocio y dashboard interactivo en Power BI.



## Proceso ETL y Calidad de Datos (Limpieza_tabla_entregas.sql)

Antes de calcular métricas de negocio, se ejecutó una auditoría técnica sobre la tabla dentro del esquema PROYECTO_LOGISTICA:
• Normalización de valores NULL. Detección y limpieza de cadenas vacías, espacios y saltos de línea ocultos (\r, \n) en fecha__entrega_real, convirtiéndolos en valores NULL reales para identificar pedidos aún no entregados.
• Verificación hexadecimal (HEX) y tipado. Comprobación de longitud de caracteres y conversión segura de las tres columnas temporales (fecha_pedido, fecha_prometido, fecha__entrega_real) al tipo de dato DATETIME.
• Auditoría de duplicados e integridad. Validación de los 1.000 registros frente a 775 productos únicos mediante funciones de ventana (RANK() OVER), descartando duplicados accidentales y verificando la unicidad de la clave Referencia y los códigos EAN.

## Preguntas de Negocio


### 1. Tasa de Cumplimiento Global (OTIF) y Pedidos Pendientes

• Cumplimiento OTIF: El 72,51 % de los pedidos entregados llegaron en la fecha prometida o antes, frente a un 27,49 % que sufrió retraso.
• Pedidos abiertos: Se detectaron 98 pedidos pendientes (fecha__entrega_real IS NULL) en tránsito o pendientes de recepción.

### 2. Severidad de los Retrasos

• Demora media: Los pedidos entregados fuera de plazo acumulan un retraso promedio de 2,55 días.
• Productos críticos: Se identificó el Top 10 de productos con mayor demora acumulada.

### 3. Estacionalidad Logística (2025 vs. 2026)

• Picos operativos: La comparativa interanual revela que la mayor carga de pedidos y unidades y los meses mas solicitados.

### 4. Impacto de Retrasos en Pedidos Grandes (> 700 unidades)

• Consistencia operativa por volumen: Al segmentar los pedidos entre Alto volumen (> 700 unidades) y Volumen estándar/pequeño, la tasa de retraso se mantiene prácticamente idéntica (27,20 % en pedidos grandes frente a 27,61 % en estándar). Esto demuestra que el tamaño del pedido no penaliza el cumplimiento de entrega.

### 5. Demanda, Rotación de Inventario y Riesgo de Stock

• Top rotación: Identificación de los 15 productos con mayor demanda histórica y los 15 de menor rotación (2 a 3 unidades históricas) para optimizar niveles de stock de seguridad y compras.

## Dashboard Interactivo en Power BI

Página 1: Visión General y Estacionalidad (2025 vs. 2026)
![Visión General y Estacionalidad (2025 vs. 2026)](powerbi/1.png)

Página 2: Diagnostico Retraso
![Diagnostico Retraso](powerbi/2.png)

Página 3: Rotación de Inventario
![Rotación de Inventario](powerbi/3.png)
![Rotación de Inventario](powerbi/4.png)

## Stack Tecnológico


Base de Datos y Consultas: MySQL / SQL (Vistas, CTEs,Suma acumulada SUM(), agregación condicional CASE()).

Visualización de Datos: Power BI Desktop (Navegadores interactivos de marcadores, tarjetas personalizadas)
