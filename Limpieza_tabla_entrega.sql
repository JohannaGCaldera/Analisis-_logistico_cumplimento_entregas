						-- Limpieza de la tabla --
USE PROYECTO_LOGYSTICA;

-- Seleccionamos todo para examinar la tabla --

SELECT * 
FROM tabla_entregas_limpio;

-- Seleccionamos todos los campos vacios para visualizarlos
SELECT * 
FROM tabla_entregas_limpio
WHERE Fecha__entrega_real IS NULL
	OR TRIM(REPLACE(REPLACE(fecha__entrega_real, '\r', ''), '\n', '')) = '';
    
    /* Con el siguiente codigo actualizamos la tabla y 
    los campos vacios se convierten en un valor NULL*/
    
    UPDATE tabla_entregas_limpio
    SET fecha__entrega_real = NULL
    WHERE TRIM(REPLACE(REPLACE(fecha__entrega_real, '\r', ''), '\n', '')) = '';
    
    /*Codigo que comprueba el formato de cada celda y 
    asi se ve rapidamente si hace falta una uniformizacion o conversion*/
    
    DESCRIBE tabla_entregas_limpio;
    
   /* Vamos a coger columna por columna para convertir 
   las 3 columnas de fecha en formato Datetime*/
   
  -- Fecha__entrega_real
   /* Doble verificacion "Hex check" para ver si todas la entradas 
   tienen el mismo formato, el mismo numero de caracteres y codigo sin error */
   
    SELECT 
    fecha__entrega_real,
    CHAR_LENGTH(fecha__entrega_real) AS num_chars,
    HEX(fecha__entrega_real) AS hex_code
FROM tabla_entregas_limpio
WHERE fecha__entrega_real IS NOT NULL
LIMIT 5;

/* Utilizando Select se prueba el efecto que va a tener 
el codigo antes de actualizar definitivamente la tabla*/

SELECT 
    fecha__entrega_real,
    CAST(TRIM(fecha__entrega_real) AS DATETIME) AS test_cast
FROM tabla_entregas_limpio
LIMIT 5;

-- Todo es correcto y se procede a la actualizacion de la tabla en 2 pasos --
-- Paso 1 : Update --

UPDATE tabla_entregas_limpio
SET fecha__entrega_real = CAST(TRIM(fecha__entrega_real) AS DATETIME);

-- Paso 2: Modificar tabla --

ALTER TABLE tabla_entregas_limpio
MODIFY COLUMN fecha__entrega_real DATETIME;

-- Fecha_ prometido --

SELECT fecha_prometido,
CAST(TRIM(fecha_prometido) AS DATETIME) AS test
FROM tabla_entregas_limpio;

UPDATE tabla_entregas_limpio
SET fecha_prometido = CAST(TRIM(fecha_prometido) AS DATETIME);

ALTER TABLE tabla_entregas_limpio
MODIFY COLUMN fecha_prometido DATETIME;

-- Fecha_Pedido --

SELECT fecha_pedido,
CAST(TRIM(fecha_pedido) AS DATETIME) AS test
FROM tabla_entregas_limpio;

UPDATE tabla_entregas_limpio
SET fecha_pedido = CAST(TRIM(fecha_pedido) AS DATETIME);

ALTER TABLE tabla_entregas_limpio
MODIFY fecha_pedido DATETIME;

-- Verificar los cambios --

DESCRIBE tabla_entregas_limpio;

/* Con las siguientes consultas se buscan varias veces duplicados en la columna nombre_producto. 
 Las primeras dos consultas de "count" revelan dos resultados distintos: primera de 1000 y la segunda de 775.
 Esto indica posibles 225 duplicados. Combinando los resultados de las siguientes consultas
 se observa que no son duplicados de nombre sino pedidos distintos del mismo producto*/
 
SELECT COUNT(nombre_producto)
FROM tabla_entregas_limpio;

SELECT COUNT(DISTINCT(nombre_producto))
FROM tabla_entregas_limpio;

SELECT COUNT(nombre_producto) AS county, fecha_pedido, Referencia, Codigo_EAN
FROM tabla_entregas_limpio
GROUP BY  fecha_pedido, referencia, codigo_EAN;

SELECT nombre_producto,
RANK () OVER (
PARTITION BY nombre_producto
ORDER BY fecha_pedido ) AS posicion
FROM tabla_entregas_limpio;

SELECT
    nombre_producto,
    COUNT(*) AS times_repeated
FROM tabla_entregas_limpio
GROUP BY nombre_producto
HAVING COUNT(*) > 1
ORDER BY times_repeated DESC;

/* Al incluir en la consulta fecha_pedido y no hay resultado
 significa que no se encuentran duplicados efectivos de nombre, sino pedidos distintos del mismo producto*/
 
SELECT
    nombre_producto, fecha_pedido,
    COUNT(*) AS times_repeated
FROM tabla_entregas_limpio
GROUP BY nombre_producto, fecha_pedido
HAVING COUNT(*) > 1
ORDER BY times_repeated DESC;

--  Verificamos los nombres formados de muchas letras --

SELECT DISTINCT nombre_producto
FROM tabla_entregas_limpio
WHERE Nombre_Producto NOT LIKE '% %'
AND char_length(nombre_producto) > 5
ORDER BY char_length(nombre_producto) DESC;

-- Consulta para ver si existen 2 o varias palabras unidas juntas por error --

SELECT DISTINCT nombre_producto
FROM tabla_entregas_limpio
WHERE REGEXP_LIKE(nombre_producto, '[a-zñáéíóú][A-ZÑÁÉÍÓÚ]', 'c');

/* Ultimas consultas comprueban que el numero de filas sea coherente, 
que las claves primarias y los ID sean unicos
y que las fechas esten en los rangos previstos */

DESCRIBE tabla_entregas_limpio;

SELECT 
    COUNT(*) AS final_rows, 
    MIN(fecha_pedido) AS min_pedido, MAX(fecha_pedido) AS max_pedido,
    MIN(fecha_prometido) AS min_prometido, MAX(fecha_prometido) AS max_prometido,
    MIN(fecha__entrega_real) AS min_entrega, MAX(fecha__entrega_real) AS max_entrega
FROM tabla_entregas_limpio;

SELECT Referencia, COUNT(*) AS total
FROM tabla_entregas_limpio
GROUP BY Referencia
HAVING COUNT(*) > 1;
