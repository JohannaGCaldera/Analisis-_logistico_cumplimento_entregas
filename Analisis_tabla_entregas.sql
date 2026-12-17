                       -- Analisis de negocio --
USE PROYECTO_LOGISTICA;

/* 1.Tasa de Cumplimiento (OTIF - On-Time Delivery): 
¿Qué porcentaje de pedidos entregados llegaron en la fecha prometida o antes 
(fecha__entrega_real <= fecha_prometido) frente a los que llegaron con retraso? */

WITH primero AS
(
SELECT count(fecha__entrega_real) AS pedidos_tiempo
FROM tabla_entregas_limpio
WHERE fecha__entrega_real <= fecha_prometido
),
segundo AS
(
SELECT count(fecha__entrega_real) AS total_pedidos
FROM tabla_entregas_limpio
)
SELECT 
round(100-(primero.pedidos_tiempo/ segundo.total_pedidos)*100, 2) AS en_retraso,
round((primero.pedidos_tiempo/ segundo.total_pedidos)*100, 2) AS otif
FROM primero
CROSS JOIN segundo;

-- Segunda opcion optimizada en una sola lectura. Vista para BI --

SELECT 
    ROUND(
        SUM(CASE WHEN fecha__entrega_real <= fecha_prometido THEN 1 ELSE 0 END) * 100.0 / COUNT(fecha__entrega_real), 
    2) AS otif
FROM tabla_entregas_limpio;

/* 2. Severidad de los Retrasos: De los pedidos entregados fuera de plazo, 
¿cuál es el retraso promedio en días (DATEDIFF) y cuáles son los 10 productos con 
mayor demora acumulada? */

SELECT 
Nombre_Producto,
SUM(datediff(fecha__entrega_real, fecha_prometido)) AS diferencia_acumulada
FROM tabla_entregas_limpio
WHERE fecha__entrega_real > fecha_prometido
GROUP BY Nombre_Producto
ORDER BY diferencia_acumulada DESC
LIMIT 10;

/* 3. Auditoría de Pedidos Pendientes / No Entregados: ¿Cuántos pedidos tienen 
fecha__entrega_real vacía (NULL), cuántas unidades representan en total y 
qué pedidos ya superaron su fecha_prometido sin haber sido entregados? */

SELECT 
COUNT(*) AS total_null,
SUM(unidades_pedidas) AS total_unidades
FROM tabla_entregas_limpio
WHERE fecha__entrega_real IS NULL;

-- Opcion 2 para identificar NULL

SELECT
SUM(CASE WHEN fecha__entrega_real IS NULL THEN 1
ELSE 0 END) AS nulos
FROM tabla_entregas_limpio;

SELECT
*
FROM tabla_entregas_limpio
WHERE fecha_prometido<curdate()
AND fecha__entrega_real IS NULL;

/*4.Demanda y Rotación de Inventario: ¿Cuáles son los 15 productos con mayor 
volumen de Unidades_Pedidas históricas y cuáles tienen menor rotación?*/

SELECT
Nombre_Producto,
SUM(unidades_pedidas) AS historico_unidades,
COUNT(*) AS veces_pedido
FROM tabla_entregas_limpio
GROUP BY Nombre_Producto
ORDER BY historico_unidades DESC
LIMIT 15;

SELECT
Nombre_Producto,
SUM(unidades_pedidas) AS menos_unidades,
COUNT(*) AS numero_pedidos
FROM tabla_entregas_limpio
GROUP BY Nombre_Producto
ORDER BY menos_unidades ASC
LIMIT 15;

/*5. Estacionalidad Logística (2025 vs. 2026): ¿En qué meses se concentra el mayor 
volumen de pedidos y unidades solicitadas, y aumentan los retrasos en los meses de 
mayor carga operativa? */

SELECT 
SUM(Unidades_Pedidas) AS total_unidades_pedidas,
DATE_FORMAT(fecha_pedido, '%Y-%M') AS mes_año,
COUNT(*) AS numero_pedidos
FROM
tabla_entregas_limpio
GROUP BY DATE_FORMAT(fecha_pedido, '%Y-%M')
ORDER BY total_unidades_pedidas DESC;

-- Opcion 2 Comparativa ejecutiva lado a lado 2025-2026 --

SELECT
MONTH(fecha_pedido) AS mes,
MONTHNAME(fecha_pedido) AS nombre_mes,
ROUND(AVG(CASE 
        WHEN YEAR(fecha_pedido) = 2025 AND fecha__entrega_real > fecha_prometido 
        THEN DATEDIFF(fecha__entrega_real, fecha_prometido) 
    END), 2) AS retraso_dias_2025,
COUNT(CASE WHEN YEAR(fecha_pedido) =2025 THEN 1 END) AS pedidos_2025,
SUM(CASE WHEN YEAR(fecha_pedido)=2025 THEN Unidades_pedidas ELSE 0 END) AS unidades_2025,
COUNT(CASE WHEN YEAR(fecha_pedido) =2026 THEN 1 END) AS pedidos_2026,
SUM(CASE WHEN YEAR(fecha_pedido)=2026 THEN Unidades_pedidas ELSE 0 END) AS unidades_2026,
ROUND(AVG(CASE 
        WHEN YEAR(fecha_pedido) = 2026 AND fecha__entrega_real > fecha_prometido 
        THEN DATEDIFF(fecha__entrega_real, fecha_prometido) 
    END), 2) AS retraso_dias_2026
FROM tabla_entregas_limpio
WHERE YEAR(fecha_pedido) IN (2025,2026)
GROUP BY mes, nombre_mes
ORDER BY mes ASC;

/*  6.	Impacto de Retrasos en Pedidos Grandes: ¿Los pedidos de alto volumen 
(por ejemplo, Unidades_Pedidas > 700) sufren más días de retraso que los pedidos 
pequeños?*/

SELECT 
    CASE 
        WHEN Unidades_Pedidas > 700 THEN 'Alto volumen'
        ELSE 'Volumen estándar/pequeño'
    END AS segmento_pedido,
    COUNT(*) AS pedidos_entregados,
    SUM(CASE WHEN fecha__entrega_real > fecha_prometido THEN 1 ELSE 0 END) AS pedidos_con_retraso,
    ROUND(
        SUM(CASE WHEN fecha__entrega_real > fecha_prometido THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 
    2) AS tasa_retraso_pct,
    ROUND(AVG(CASE 
        WHEN fecha__entrega_real > fecha_prometido 
        THEN DATEDIFF(fecha__entrega_real, fecha_prometido) 
    END), 2) AS promedio_dias_retraso
FROM tabla_entregas_limpio
WHERE fecha__entrega_real IS NOT NULL
GROUP BY segmento_pedido
ORDER BY promedio_dias_retraso DESC;
    