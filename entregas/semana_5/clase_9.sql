/*-----Parte 1 — Tabla de departamentos en venta/alquiler-----*/
/*Creación tabla "apartments"*/
CREATE TABLE apartments (
    id             SERIAL PRIMARY KEY,
    name           VARCHAR(50),
    address        VARCHAR(100),
    city           VARCHAR(50),
    postal_code    VARCHAR(10),
    bedrooms       INT,
    area_m2        NUMERIC(6,2),
    price          NUMERIC(10,2),
    available      BOOLEAN,
    published_date DATE
);

INSERT INTO apartments (name, address, city, postal_code, bedrooms, area_m2, price, available, published_date) VALUES
('Depto A', 'Av. Santa Fe 1234',        'Buenos Aires', 'C1425', 2,  55.50, 120000.00, TRUE,  '2023-08-01'),
('Depto B', 'Av. Corrientes 2450',      'Buenos Aires', 'C1043', 1,  38.00,  85000.00, TRUE,  '2023-08-03'),
('Depto C', 'Calle Defensa 780',        'Buenos Aires', 'C1065', 3,  95.75, 210000.00, FALSE, '2023-07-20'),
('Depto D', 'Av. Cabildo 3300',         'Buenos Aires', 'C1429', 2,  58.00, 135000.00, TRUE,  '2023-09-02'),
('Depto E', 'Calle Thames 1500',        'Buenos Aires', 'C1414', 4, 130.00, 320000.00, TRUE,  '2023-09-10'),
('Depto F', 'Av. Rivadavia 6100',       'Buenos Aires', 'C1406', 2,  52.30, 110000.00, FALSE, '2023-06-15'),
('Depto G', 'Calle Gorriti 4800',       'Buenos Aires', 'C1414', 1,  32.00,  78000.00, TRUE,  '2023-10-05'),
('Depto H', 'Av. Libertador 5200',      'Buenos Aires', 'C1426', 3, 110.50, 280000.00, TRUE,  '2023-10-12'),
('Depto I', 'Bv. San Juan 640',         'Cordoba',      'X5000', 2,  60.00,  90000.00, TRUE,  '2023-08-14'),
('Depto J', 'Av. Colon 1120',           'Cordoba',      'X5000', 1,  35.50,  62000.00, TRUE,  '2023-08-20'),
('Depto K', 'Calle Obispo Trejo 250',   'Cordoba',      'X5000', 3,  88.00, 150000.00, FALSE, '2023-07-05'),
('Depto L', 'Av. Velez Sarsfield 700',  'Cordoba',      'X5000', 2,  57.80,  88000.00, TRUE,  '2023-09-18'),
('Depto M', 'Calle Rosario de Santa Fe 90', 'Cordoba',  'X5000', 4, 120.00, 210000.00, TRUE,  '2023-11-01'),
('Depto N', 'Calle Cordoba 1500',       'Rosario',      'S2000', 2,  54.00,  95000.00, TRUE,  '2023-08-25'),
('Depto O', 'Bv. Oronio Lugones 330',   'Rosario',      'S2000', 1,  30.00,  58000.00, FALSE, '2023-07-12'),
('Depto P', 'Av. Pellegrini 880',       'Rosario',      'S2000', 3,  92.00, 165000.00, TRUE,  '2023-09-30'),
('Depto Q', 'Calle Mitre 450',          'Rosario',      'S2000', 2,  59.50,  98000.00, TRUE,  '2023-10-22'),
('Depto R', 'Av. Francia 1700',         'Rosario',      'S2000', 4, 125.00, 230000.00, FALSE, '2023-06-28'),
('Depto S', 'Calle San Martin 1010',    'Mendoza',      'M5500', 2,  56.00,  82000.00, TRUE,  '2023-08-08'),
('Depto T', 'Av. Las Heras 540',        'Mendoza',      'M5500', 1,  36.00,  60000.00, TRUE,  '2023-09-05'),
('Depto U', 'Calle Godoy Cruz 220',     'Mendoza',      'M5500', 3,  85.00, 140000.00, TRUE,  '2023-10-15'),
('Depto V', 'Av. Espana 1300',          'Mendoza',      'M5500', 2,  59.00,  86000.00, FALSE, '2023-07-25'),
('Depto W', 'Calle Chile 800',          'Mendoza',      'M5500', 4, 118.00, 195000.00, TRUE,  '2023-11-10'),
('Depto X', 'Av. Colon 2100',           'Mar del Plata','B7600', 2,  50.00,  92000.00, TRUE,  '2023-08-30'),
('Depto Y', 'Calle Guemes 2650',        'Mar del Plata','B7600', 1,  34.00,  64000.00, FALSE, '2023-07-18'),
('Depto Z', 'Av. Constitucion 3900',    'Mar del Plata','B7600', 3,  90.00, 155000.00, TRUE,  '2023-09-22'),
('Depto AA','Calle Alem 1400',          'Mar del Plata','B7600', 2,  58.50,  99000.00, TRUE,  '2023-10-28'),
('Depto AB','Av. Peralta Ramos 2200',   'Mar del Plata','B7600', 5, 150.00, 270000.00, TRUE,  '2023-11-15'),
('Depto AC','Calle Moreno 980',         'Rosario',      'S2000', 3,  57.00, 105000.00, TRUE,  '2023-11-20'),
('Depto AD','Av. Belgrano 1750',        'Cordoba',      'X5000', 2,  45.00,  76000.00, TRUE,  '2023-11-25');

SELECT * FROM apartments;

/*Ejercicios*/
/*1. Mostrar los departamentos disponibles, ordenados del más barato al más caro.*/
SELECT * 
FROM apartments
WHERE available = TRUE 
ORDER BY price ASC;

/*2. Mostrar el precio promedio por ciudad.*/
SELECT city, ROUND(AVG(price), 2)
FROM apartments
GROUP BY city;

/*3. Mostrar los departamentos con 2 o más habitaciones y menos de 60 m².*/
SELECT * 
FROM apartments
WHERE bedrooms >= 2 AND area_m2 < 60;

/*-----Parte 2 — Ventas-----*/
CREATE TABLE sales (
    id SERIAL PRIMARY KEY,
    product VARCHAR(50),
    category VARCHAR(30),
    price NUMERIC,
    quantity INT,
    sale_date DATE
);

INSERT INTO sales (product, category, price, quantity, sale_date) VALUES
('Mouse', 'Electronics', 15, 4, '2023-07-10'),
('Keyboard', 'Electronics', 30, 2, '2023-07-11'),
('Notebook', 'Stationery', 8, 10, '2023-07-12'),
('Pen', 'Stationery', 2, 25, '2023-07-13'),
('Headphones', 'Electronics', 40, 3, '2023-07-14'),
('Monitor', 'Electronics', 120, 1, '2023-07-15'),
('Desk Chair', 'Furniture', 85, 2, '2023-07-16'),
('Notebook Case', 'Accessories', 25, 3, '2023-07-17'),
('Printer Paper', 'Stationery', 6, 15, '2023-07-18'),
('USB Drive', 'Electronics', 12, 5, '2023-07-19'),
('Desk Lamp', 'Furniture', 35, 4, '2023-07-20'),
('Stapler', 'Stationery', 7, 6, '2023-07-21'),
('Calculator', 'Electronics', 20, 3, '2023-07-22'),
('Water Bottle', 'Accessories', 10, 8, '2023-07-23'),
('Laptop Stand', 'Accessories', 45, 2, '2023-07-24'),
('Office Desk', 'Furniture', 150, 1, '2023-07-25'),
('Whiteboard', 'Furniture', 60, 1, '2023-07-26'),
('Marker Set', 'Stationery', 5, 12, '2023-07-27'),
('Mouse Pad', 'Accessories', 8, 7, '2023-07-28'),
('Webcam', 'Electronics', 50, 2, '2023-07-29'),
('Smartphone', 'Electronics', 300, 1, '2023-07-30'),
('Notebook Pro', 'Electronics', 900, 1, '2023-07-31'),
('File Cabinet', 'Furniture', 120, 1, '2023-08-01'),
('Backpack', 'Accessories', 40, 3, '2023-08-02'),
('Binder', 'Stationery', 4, 20, '2023-08-03'),
('Headset Stand', 'Accessories', 15, 5, '2023-08-04'),
('Desk Organizer', 'Accessories', 12, 6, '2023-08-05'),
('Laptop Sleeve', 'Accessories', 30, 2, '2023-08-06'),
('Paper Clips', 'Stationery', 1, 50, '2023-08-07'),
('Surge Protector', 'Electronics', 25, 3, '2023-08-08'),
('Pen Holder', 'Accessories', 5, 10, '2023-08-09');

SELECT * FROM sales;
/*Ejercicios*/

/*1. Mostrar todas las ventas de la categoría 'Electronics'.*/
SELECT *
FROM sales
WHERE category = 'Electronics';

/*2. Calcular el total de ingresos por categoría (price * quantity).*/
SELECT category, SUM(price * quantity) AS total_revenue
FROM sales
GROUP BY category;

/*3. Obtener la categoría con mayor ingreso total.*/
SELECT category, SUM(price * quantity) AS total_revenue
FROM sales
GROUP BY category
ORDER BY total_revenue DESC
LIMIT 1;

/*4. Mostrar todas las ventas donde el precio del producto sea mayor a 20.*/
SELECT *
FROM sales
WHERE price > 20;

/*5. Calcular el total de unidades vendidas (SUM(quantity)) por cada producto.*/
SELECT product, SUM(quantity) AS total_units
FROM sales
GROUP BY product;

/*6. Calcular el ingreso promedio por venta (AVG(price * quantity)) para cada producto.*/
SELECT product, ROUND(AVG(price * quantity), 2) AS avg_revenue
FROM sales
GROUP BY product;

/*7. Mostrar los 3 productos con mayor cantidad total vendida (SUM(quantity)) usando ORDER BY y LIMIT.*/
SELECT product, SUM(quantity) AS total_units
FROM sales
GROUP BY product
ORDER BY total_units DESC
LIMIT 3;

/*8. Mostrar todas las ventas realizadas después del 12 de julio de 2023.*/
SELECT *
FROM sales
WHERE sale_date > '2023-07-12';

/*9. Mostrar la categoría y el ingreso total, pero solo para categorías cuyo ingreso sea mayor a 50.*/
SELECT category, SUM(price * quantity) AS total_revenue
FROM sales
GROUP BY category
HAVING SUM(price * quantity) > 50;

/*10. Mostrar todas las ventas donde el nombre del producto comience con la letra H.*/
SELECT *
FROM sales
WHERE product LIKE 'H%';

/*11. Calcular la cantidad promedio de productos vendidos (AVG(quantity)) agrupados por categoría.*/
SELECT category, ROUND(AVG(quantity), 2) AS avg_quantity
FROM sales
GROUP BY category;

/*12. Mostrar todas las ventas y calcular el ingreso por fila (price * quantity), ordenadas de mayor a menor ingreso.*/
SELECT *, price * quantity AS revenue
FROM sales
ORDER BY revenue DESC;

/*13. Mostrar todas las ventas de la categoría 'Electronics' donde la cantidad sea mayor a 2 y el precio menor a 40.*/
SELECT *
FROM sales
WHERE category = 'Electronics'
  AND quantity > 2
  AND price < 40;
