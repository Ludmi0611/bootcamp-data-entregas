-- Semana 6 · Clase 11 · Base de datos transaccional: Biblioteca
-- Tablas: autores, libros, socios, carnets, prestamos, prestamo_libros

DROP TABLE IF EXISTS prestamo_libros;
DROP TABLE IF EXISTS prestamos;
DROP TABLE IF EXISTS carnets;
DROP TABLE IF EXISTS socios;
DROP TABLE IF EXISTS libros;
DROP TABLE IF EXISTS autores;

CREATE TABLE autores (
    id_autor     SERIAL PRIMARY KEY,
    nombre       VARCHAR(100) NOT NULL,              -- NOT NULL: todo autor tiene nombre
    nacionalidad VARCHAR(50)  DEFAULT 'Desconocida'  -- DEFAULT: valor si no se informa
);

CREATE TABLE libros (
    id_libro         SERIAL PRIMARY KEY,
    titulo           VARCHAR(150) NOT NULL,
    isbn             VARCHAR(20)  NOT NULL UNIQUE,   -- UNIQUE: no se repite el ISBN
    anio_publicacion INT CHECK (anio_publicacion > 0 AND anio_publicacion <= 2100), -- CHECK: año válido
    -- Relación 1:N autores -> libros: un autor escribe muchos libros, cada libro tiene un solo autor
    id_autor         INT NOT NULL REFERENCES autores (id_autor)
);

CREATE TABLE socios (
    id_socio       SERIAL PRIMARY KEY,
    nombre         VARCHAR(100) NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE,
    fecha_registro DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE carnets (
    id_carnet         SERIAL PRIMARY KEY,
    numero            VARCHAR(20) NOT NULL UNIQUE,
    fecha_emision     DATE NOT NULL DEFAULT CURRENT_DATE,
    fecha_vencimiento DATE NOT NULL,
    -- Relación 1:1 socios <-> carnets: UNIQUE en la FK garantiza un solo carnet por socio
    id_socio          INT NOT NULL UNIQUE REFERENCES socios (id_socio),
    CHECK (fecha_vencimiento > fecha_emision)
);

CREATE TABLE prestamos (
    id_prestamo      SERIAL PRIMARY KEY,
    fecha_prestamo   DATE NOT NULL DEFAULT CURRENT_DATE,
    fecha_devolucion DATE,                           -- NULL mientras no se devuelva
    -- Relación 1:N socios -> prestamos: un socio puede tener muchos préstamos
    id_socio         INT NOT NULL REFERENCES socios (id_socio),
    CHECK (fecha_devolucion IS NULL OR fecha_devolucion >= fecha_prestamo)
);

-- Relación N:N prestamos <-> libros, resuelta con la tabla intermedia prestamo_libros
CREATE TABLE prestamo_libros (
    id_prestamo INT NOT NULL REFERENCES prestamos (id_prestamo),
    id_libro    INT NOT NULL REFERENCES libros (id_libro),
    PRIMARY KEY (id_prestamo, id_libro)              -- PK compuesta: un libro no se repite en un préstamo
);

-- Datos
INSERT INTO autores (nombre, nacionalidad) VALUES
    ('Gabriel García Márquez', 'Colombiana'),
    ('Jorge Luis Borges',      'Argentina'),
    ('Isabel Allende',         'Chilena');

INSERT INTO libros (titulo, isbn, anio_publicacion, id_autor) VALUES
    ('Cien años de soledad',     '978-0307474728', 1967, 1),
    ('El amor en los tiempos del cólera', '978-0307389732', 1985, 1),
    ('Ficciones',                '978-0802130303', 1944, 2),
    ('El Aleph',                 '978-0142437889', 1949, 2),
    ('La casa de los espíritus', '978-1501117015', 1982, 3);

INSERT INTO socios (nombre, email) VALUES
    ('Ana Pérez',   'ana@example.com'),
    ('Luis Gómez',  'luis@example.com'),
    ('Marta Díaz',  'marta@example.com');

INSERT INTO carnets (numero, fecha_emision, fecha_vencimiento, id_socio) VALUES
    ('C-0001', '2026-01-10', '2027-01-10', 1),
    ('C-0002', '2026-02-15', '2027-02-15', 2),
    ('C-0003', '2026-03-20', '2027-03-20', 3);

INSERT INTO prestamos (fecha_prestamo, fecha_devolucion, id_socio) VALUES
    ('2026-11-01', '2026-11-15', 1),
    ('2026-11-10', NULL,         2),
    ('2026-11-20', NULL,         1);

INSERT INTO prestamo_libros (id_prestamo, id_libro) VALUES
    (1, 1),
    (1, 3),
    (2, 3),
    (2, 5),
    (3, 2);

-- Verificación
SELECT 'autores' AS tabla, COUNT(*) FROM autores
UNION ALL SELECT 'libros', COUNT(*) FROM libros
UNION ALL SELECT 'socios', COUNT(*) FROM socios
UNION ALL SELECT 'carnets', COUNT(*) FROM carnets
UNION ALL SELECT 'prestamos', COUNT(*) FROM prestamos
UNION ALL SELECT 'prestamo_libros', COUNT(*) FROM prestamo_libros;
