CREATE TABLE conductores ( 
	id SERIAL PRIMARY KEY,
	nombre VARCHAR(100),
	licencia VARCHAR(100) UNIQUE,
	fecha_ingreso TIMESTAMP
);

CREATE TABLE vehiculos (
	id SERIAL PRIMARY KEY,
	patente VARCHAR(50) UNIQUE,
	modelo VARCHAR(100),
	conductor_id INTEGER UNIQUE REFERENCES conductores(id)
);

ALTER TABLE conductores ALTER COLUMN nombre SET NOT NULL;

CREATE TABLE profesores (
	id SERIAL PRIMARY KEY,
	nombre VARCHAR(100) NOT NULL,
	especialidad VARCHAR(50),
	fecha_contratacion TIMESTAMP
);

CREATE TABLE clases (
	id SERIAL PRIMARY KEY,
	nombre VARCHAR(100) NOT NULL,
	horario time,
	profesor_id INTEGER NOT NULL REFERENCES profesores(id)
);

-- Tabla de pacientes
CREATE TABLE pacientes (
  id               serial PRIMARY KEY,
  nombre           varchar(100) NOT NULL,
  fecha_nacimiento date,
  telefono         varchar(20)
);

-- Tabla de enfermedades
CREATE TABLE enfermedades (
  id             serial PRIMARY KEY,
  nombre         varchar(100) NOT NULL,
  descripcion    text,
  nivel_gravedad varchar(20) CHECK (nivel_gravedad IN ('leve', 'moderada', 'grave'))
);

-- Relación N:N: un paciente puede tener muchas enfermedades
-- y una enfermedad puede afectar a muchos pacientes.
-- La PK compuesta evita registrar dos veces el mismo par.
CREATE TABLE pacientes_enfermedades (
  paciente_id       int  NOT NULL REFERENCES pacientes(id),
  enfermedad_id     int  NOT NULL REFERENCES enfermedades(id),
  fecha_diagnostico date,
  PRIMARY KEY (paciente_id, enfermedad_id)
);

/*-----4. Insertar 2–3 filas en cada tabla-----*/

-- conductores (primero, porque vehiculos depende de ellos)
INSERT INTO conductores (nombre, licencia, fecha_ingreso) VALUES
('Juan Pérez',   'LIC-001', '2022-03-15 08:00:00'),
('María Gómez',  'LIC-002', '2023-01-10 09:30:00'),
('Carlos López', 'LIC-003', '2023-06-01 07:45:00');

-- vehiculos (conductor_id es UNIQUE: un conductor por vehículo)
INSERT INTO vehiculos (patente, modelo, conductor_id) VALUES
('AB123CD', 'Toyota Hilux',     1),
('AC456EF', 'Ford Transit',     2),
('AD789GH', 'Renault Kangoo',   3);

-- profesores (primero, porque clases depende de ellos)
INSERT INTO profesores (nombre, especialidad, fecha_contratacion) VALUES
('Laura Fernández', 'Matemática', '2020-02-01 10:00:00'),
('Pedro Ramírez',   'Historia',   '2021-08-15 10:00:00'),
('Ana Torres',      'Inglés',     '2022-03-10 10:00:00');

-- clases
INSERT INTO clases (nombre, horario, profesor_id) VALUES
('Álgebra I',         '08:00', 1),
('Historia Argentina','10:30', 2),
('Inglés Intermedio', '14:00', 3);

-- pacientes
INSERT INTO pacientes (nombre, fecha_nacimiento, telefono) VALUES
('Lucía Martínez',  '1985-04-12', '11-5555-0001'),
('Diego Sánchez',   '1978-09-30', '11-5555-0002'),
('Sofía Romero',    '1992-12-05', '11-5555-0003');

-- enfermedades
INSERT INTO enfermedades (nombre, descripcion, nivel_gravedad) VALUES
('Gripe',       'Infección viral respiratoria común.',        'leve'),
('Asma',        'Enfermedad crónica de las vías respiratorias.', 'moderada'),
('Diabetes tipo 2', 'Alteración crónica del metabolismo de la glucosa.', 'grave');

-- pacientes_enfermedades (N:N; PK compuesta evita duplicar el par)
INSERT INTO pacientes_enfermedades (paciente_id, enfermedad_id, fecha_diagnostico) VALUES
(1, 1, '2024-05-10'),
(1, 2, '2015-03-22'),
(2, 3, '2020-11-01'),
(3, 1, '2024-06-18');

/*-----5. Probar constraints: dos vehículos al mismo conductor-----*/
-- El conductor 1 (Juan Pérez) ya tiene el vehículo AB123CD.
-- Este INSERT DEBE FALLAR porque vehiculos.conductor_id es UNIQUE:
INSERT INTO vehiculos (patente, modelo, conductor_id) VALUES ('ZZ999ZZ', 'Fiat Fiorino', 1);

/* Error devuelto por Postgres:
ERROR:  duplicate key value violates unique constraint "vehiculos_conductor_id_key"
DETAIL:  Key (conductor_id)=(1) already exists.

Conclusión: la restricción UNIQUE sobre conductor_id impide asignar un segundo
vehículo al mismo conductor (relación 1:1). */
