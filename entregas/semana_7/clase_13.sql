-- =====================================================================
-- Clase 13 · Vistas, índices, funciones, procedimientos y triggers
-- Base: minimercado (recreada con datasets/minimercado.sql)
-- =====================================================================


-- ===================== VISTAS =====================

-- 1. vista_detalle_ventas: una fila por cada producto vendido
CREATE OR REPLACE VIEW vista_detalle_ventas AS
SELECT v.id                                AS venta_id,
       v.fecha,
       c.nombre                            AS cliente,
       mp.nombre                           AS metodo_pago,
       p.nombre                            AS producto,
       pr.nombre                           AS proveedor,
       vp.cantidad,
       vp.precio_unitario,
       vp.cantidad * vp.precio_unitario    AS subtotal
FROM ventas v
JOIN clientes c         ON c.id  = v.cliente_id
JOIN metodos_pago mp    ON mp.id = v.metodo_pago_id
JOIN venta_productos vp ON vp.venta_id = v.id
JOIN productos p        ON p.id  = vp.producto_id
JOIN proveedores pr     ON pr.id = p.proveedor_id;

SELECT * FROM vista_detalle_ventas ORDER BY venta_id LIMIT 20;


-- 2a. Total gastado por cada cliente, de mayor a menor
SELECT cliente, SUM(subtotal) AS total_gastado
FROM vista_detalle_ventas
GROUP BY cliente
ORDER BY total_gastado DESC;

-- 2b. Productos más vendidos (unidades), de mayor a menor
SELECT producto, SUM(cantidad) AS unidades_vendidas
FROM vista_detalle_ventas
GROUP BY producto
ORDER BY unidades_vendidas DESC;


-- 3. vista_stock_bajo: productos con menos de 10 unidades
CREATE OR REPLACE VIEW vista_stock_bajo AS
SELECT p.id,
       p.nombre,
       p.stock,
       pr.nombre   AS proveedor,
       pr.telefono AS telefono_proveedor
FROM productos p
JOIN proveedores pr ON pr.id = p.proveedor_id
WHERE p.stock < 10;

SELECT * FROM vista_stock_bajo ORDER BY stock;


-- 4. Vista materializada mv_ventas_por_mes
CREATE MATERIALIZED VIEW mv_ventas_por_mes AS
SELECT date_trunc('month', fecha)::date AS mes,
       COUNT(*)                         AS cantidad_ventas,
       SUM(total)                       AS total_vendido
FROM ventas
GROUP BY date_trunc('month', fecha)
ORDER BY mes;

-- Consulta inicial
SELECT * FROM mv_ventas_por_mes ORDER BY mes DESC;

-- Insertar una venta nueva
INSERT INTO ventas (cliente_id, metodo_pago_id, fecha, total)
VALUES (1, 1, CURRENT_TIMESTAMP, 100.00);

-- Volver a consultar: NO cambió. Una vista materializada guarda una copia
-- de los datos al momento de crearla y no se actualiza sola.
SELECT * FROM mv_ventas_por_mes ORDER BY mes DESC;

-- Actualizar la vista materializada
REFRESH MATERIALIZED VIEW mv_ventas_por_mes;

-- Consultar otra vez: ahora sí aparece la venta nueva
SELECT * FROM mv_ventas_por_mes ORDER BY mes DESC;


-- ===================== ÍNDICES =====================

-- 5. Índices que ya tiene la base
SELECT tablename, indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;
-- Ya tienen índice:
--  * la columna id de cada tabla: PostgreSQL crea un índice automático por cada PRIMARY KEY
--  * clientes.email: la restricción UNIQUE también crea un índice
--  * venta_productos(venta_id, producto_id): es la PK compuesta
-- Las claves foráneas (ventas.cliente_id, etc.) NO se indexan automáticamente.


-- 6. Tabla de 1 millón de filas
CREATE TABLE prueba_indices AS
SELECT g                                                         AS id,
       (random() * 10000)::int + 1                               AS cliente_id,
       NOW() - (random() * 365) * INTERVAL '1 day'               AS fecha,
       ROUND((random() * 1000)::numeric, 2)                      AS total
FROM generate_series(1, 1000000) AS g;

SELECT COUNT(*) FROM prueba_indices;

-- Sin índice
EXPLAIN ANALYZE SELECT * FROM prueba_indices WHERE cliente_id = 500;

-- Crear el índice
CREATE INDEX idx_prueba_cliente_id ON prueba_indices (cliente_id);
ANALYZE prueba_indices;

-- Con índice
EXPLAIN ANALYZE SELECT * FROM prueba_indices WHERE cliente_id = 500;

-- Resultados (completar con lo que te salga a ti):
--  Sin índice: Execution Time: ___ ms  -> Seq Scan (Parallel Seq Scan)
--  Con índice: Execution Time: ___ ms  -> Bitmap Index Scan / Index Scan

DROP TABLE prueba_indices;


-- 7. Índices en el minimercado
CREATE INDEX idx_ventas_cliente_id           ON ventas (cliente_id);
CREATE INDEX idx_venta_productos_producto_id ON venta_productos (producto_id);
CREATE INDEX idx_ventas_fecha                ON ventas (fecha);

SELECT tablename, indexname
FROM pg_indexes
WHERE schemaname = 'public' AND indexname LIKE 'idx_%'
ORDER BY tablename, indexname;


-- ===================== FUNCIONES Y PROCEDIMIENTOS =====================

-- 8. fn_total_gastado
CREATE OR REPLACE FUNCTION fn_total_gastado(p_cliente_id INT)
RETURNS NUMERIC AS $$
BEGIN
    RETURN COALESCE((
        SELECT SUM(vp.cantidad * vp.precio_unitario)
        FROM ventas v
        JOIN venta_productos vp ON vp.venta_id = v.id
        WHERE v.cliente_id = p_cliente_id
    ), 0);
END;
$$ LANGUAGE plpgsql;

-- Todos los clientes con su total gastado, de mayor a menor
SELECT c.id, c.nombre, fn_total_gastado(c.id) AS total_gastado
FROM clientes c
ORDER BY total_gastado DESC;


-- 9. sp_aumentar_precios
CREATE OR REPLACE PROCEDURE sp_aumentar_precios(p_proveedor_id INT, p_porcentaje NUMERIC)
LANGUAGE plpgsql
AS $$
DECLARE
    v_actualizados INT;
BEGIN
    UPDATE productos
    SET precio = ROUND(precio * (1 + p_porcentaje / 100), 2)
    WHERE proveedor_id = p_proveedor_id;

    GET DIAGNOSTICS v_actualizados = ROW_COUNT;
    RAISE NOTICE 'Productos actualizados: %', v_actualizados;
END;
$$;

-- Precios ANTES (Lácteos del Valle)
SELECT p.id, p.nombre, p.precio
FROM productos p
JOIN proveedores pr ON pr.id = p.proveedor_id
WHERE pr.nombre = 'Lácteos del Valle'
ORDER BY p.id;

-- Aumentar 10 %
CALL sp_aumentar_precios(
    (SELECT id FROM proveedores WHERE nombre = 'Lácteos del Valle'),
    10
);

-- Precios DESPUÉS
SELECT p.id, p.nombre, p.precio
FROM productos p
JOIN proveedores pr ON pr.id = p.proveedor_id
WHERE pr.nombre = 'Lácteos del Valle'
ORDER BY p.id;


-- ===================== TRIGGERS =====================

-- 10. trg_descontar_stock
CREATE OR REPLACE FUNCTION fn_descontar_stock()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE productos
    SET stock = stock - NEW.cantidad
    WHERE id = NEW.producto_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_descontar_stock
AFTER INSERT ON venta_productos
FOR EACH ROW
EXECUTE FUNCTION fn_descontar_stock();

-- Stock ANTES
SELECT id, nombre, stock FROM productos WHERE nombre = 'Leche Entera 1L';

-- Crear una venta nueva y ver su id
INSERT INTO ventas (cliente_id, metodo_pago_id, fecha, total)
VALUES (1, 1, CURRENT_TIMESTAMP, NULL)
RETURNING id;

-- Agregar 2 unidades de Leche Entera a esa venta
-- (currval devuelve el id de la venta recién creada en esta misma sesión)
INSERT INTO venta_productos (venta_id, producto_id, cantidad, precio_unitario)
SELECT currval(pg_get_serial_sequence('ventas', 'id')), id, 2, precio
FROM productos
WHERE nombre = 'Leche Entera 1L';

-- Stock DESPUÉS (debe haber bajado 2)
SELECT id, nombre, stock FROM productos WHERE nombre = 'Leche Entera 1L';


-- 11. Agregar Jamón Cocido (stock 0) a la misma venta
-- OJO: esta sentencia da ERROR a propósito; ejecútala sola.
INSERT INTO venta_productos (venta_id, producto_id, cantidad, precio_unitario)
SELECT currval(pg_get_serial_sequence('ventas', 'id')), id, 1, precio
FROM productos
WHERE nombre = 'Jamón Cocido 200g';

-- Verificar que la línea NO se guardó (devuelve solo la Leche Entera)
SELECT * FROM venta_productos
WHERE venta_id = currval(pg_get_serial_sequence('ventas', 'id'));

-- Explicación:
-- El INSERT falla con: new row for relation "productos" violates check constraint
-- "productos_stock_check". El trigger intenta dejar el stock en 0 - 1 = -1, pero
-- productos tiene CHECK (stock >= 0). Ese error aborta la sentencia completa, y
-- PostgreSQL revierte todo lo que hizo (el INSERT en venta_productos y el UPDATE
-- del stock). Por eso la línea NO se guardó y el stock del Jamón sigue en 0.
