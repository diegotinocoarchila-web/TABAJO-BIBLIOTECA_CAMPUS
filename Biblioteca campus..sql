-- 1. Crear la base de datos y seleccionarla
DROP DATABASE IF EXISTS biblioteca_campus;
CREATE DATABASE biblioteca_campus;
USE biblioteca_campus;

-- 2. Crear las tablas autor y libro con su FOREIGN KEY hacia autor
CREATE TABLE autor (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    nacionalidad VARCHAR(80)
);

CREATE TABLE libro (
    id INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(200) NOT NULL,
    genero VARCHAR(80),
    anio INT,
    id_autor INT NOT NULL,
    CONSTRAINT fk_libro_autor
        FOREIGN KEY (id_autor) REFERENCES autor(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- 3. Crear la tabla socio sin llave primaria y luego agregarla con ALTER TABLE
CREATE TABLE socio (
    id INT NOT NULL,
    nombre VARCHAR(120) NOT NULL,
    programa VARCHAR(120),
    telefono VARCHAR(10)
);

ALTER TABLE socio
    ADD PRIMARY KEY (id);

-- 4. Ampliar el teléfono a VARCHAR(15) con ALTER TABLE ... MODIFY
ALTER TABLE socio
    MODIFY COLUMN telefono VARCHAR(15);

-- 5. Agregar a libro la columna ejemplares (INT, por defecto 1) con ALTER TABLE ... ADD COLUMN
ALTER TABLE libro
    ADD COLUMN ejemplares INT NOT NULL DEFAULT 1;

-- 6. Crear la tabla prestamo con id autoincremental, fecha_devolucion admitiendo NULL y dos FOREIGN KEY
CREATE TABLE prestamo (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_libro INT NOT NULL,
    id_socio INT NOT NULL,
    fecha_prestamo DATE NOT NULL,
    fecha_devolucion DATE NULL,
    CONSTRAINT fk_prestamo_libro
        FOREIGN KEY (id_libro) REFERENCES libro(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_prestamo_socio
        FOREIGN KEY (id_socio) REFERENCES socio(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);


USE biblioteca_campus;

-- 1. Insertar 5 autores, 9 libros, 6 socios y 12 préstamos (ejemplo acorde a los puntos siguientes)
INSERT INTO autor (id, nombre, nacionalidad) VALUES
(1, 'Julio Cortázar', 'Argentina'),
(2, 'Gabriel García Márquez', 'Colombia'),
(3, 'Isabel Allende', 'Chile'),
(4, 'Andrew S. Tanenbaum', 'Estados Unidos'),
(5, 'Martin Kleppmann', 'Reino Unido');

INSERT INTO libro (id, titulo, genero, anio, id_autor, ejemplares) VALUES
(1, 'Rayuela', 'Ficción', 1963, 1, 2),
(2, 'Bestiario', 'Cuento', 1951, 1, 1),
(3, 'Cien años de soledad', 'Realismo mágico', 1967, 2, 3),
(4, 'Crónica de una muerte anunciada', 'Novela', 1981, 2, 2),
(5, 'La casa de los espíritus', 'Novela', 1982, 3, 2),
(6, 'Eva Luna', 'Novela', 1987, 3, 1),
(7, 'Redes de computadoras', 'Tecnología', 2011, 4, 2),
(8, 'Sistemas operativos modernos', 'Tecnología', 2015, 4, 2),
(9, 'Designing Data-Intensive Applications', 'Tecnología', 2017, 5, 3);

INSERT INTO socio (id, nombre, programa, telefono) VALUES
(1, 'Carlos Méndez', 'Ingeniería de Sistemas', '3001112233'),
(2, 'Jorge Ramírez', 'Ingeniería de Software', '3186665544'),
(3, 'Laura Gómez', 'Diseño Gráfico', '3104445566'),
(4, 'Sofía Rojas', 'Administración', '3157778899'),
(5, 'Mateo Vargas', 'Matemáticas', '3209998877'),
(6, 'Andrés Pérez', 'Ingeniería Electrónica', '3112223344');

INSERT INTO prestamo (id, id_libro, id_socio, fecha_prestamo, fecha_devolucion) VALUES
(1, 3, 1, '2026-10-01', '2026-10-15'),
(2, 7, 2, '2026-10-05', '2026-10-20'),
(3, 5, 3, '2026-10-10', NULL),
(4, 9, 4, '2026-10-12', '2026-10-25'),
(5, 1, 1, '2026-11-01', NULL),
(6, 2, 5, '2026-11-02', '2026-11-10'),
(7, 4, 6, '2026-11-03', NULL),
(8, 8, 2, '2026-11-04', NULL),
(9, 6, 3, '2026-11-05', '2026-11-14'),
(10, 1, 6, '2026-11-06', NULL),
(11, 3, 4, '2026-11-07', NULL),
(12, 7, 5, '2026-11-08', '2026-11-15');

-- 2. Carlos devolvió "Rayuela" el 2026-11-16: actualiza el préstamo 5
UPDATE prestamo
SET fecha_devolucion = '2026-11-16'
WHERE id = 5;

-- 3. Jorge registró su teléfono +573186665544: actualízalo
UPDATE socio
SET telefono = '+573186665544'
WHERE id = 2; -- o WHERE nombre = 'Jorge Ramírez'

-- 4. Se compró un ejemplar más de cada libro de Tecnología: actualiza todos con una sola sentencia
SET SQL_SAFE_UPDATES = 0;

UPDATE libro
SET ejemplares = ejemplares + 1
WHERE genero = 'Tecnología';

SET SQL_SAFE_UPDATES = 1;

-- 5. Andrés (socio 6) se retira: elimina primero sus préstamos y luego el socio
DELETE FROM prestamo
WHERE id_socio = 6;

DELETE FROM socio
WHERE id = 6;

-- PARTE 3. DQL - CONSULTAS DE SELECCIÓN

USE biblioteca_campus;

-- Q1: Libros publicados antes de 1980, ordenados del más antiguo al más reciente
SELECT id, titulo, genero, anio, ejemplares
FROM libro
WHERE anio < 1980
ORDER BY anio ASC, titulo ASC;

-- Q2: Novelas publicadas en 1980 o después
SELECT id, titulo, genero, anio, ejemplares
FROM libro
WHERE genero = 'Novela'
  AND anio >= 1980
ORDER BY anio ASC, titulo ASC;

-- Q3: Libros que NO son novelas O que tienen 3 ejemplares o más
SELECT id, titulo, genero, anio, ejemplares
FROM libro
WHERE NOT (genero = 'Novela')
   OR ejemplares >= 3
ORDER BY id ASC;

-- Q4: Préstamos pendientes por devolver (fecha_devolucion en NULL)
SELECT id, id_libro, id_socio, fecha_prestamo, fecha_devolucion
FROM prestamo
WHERE fecha_devolucion IS NULL
ORDER BY fecha_prestamo ASC, id ASC;

SET SQL_SAFE_UPDATES = 0;
	
UPDATE libro
SET ejemplares = ejemplares + 1
WHERE genero = 'Tecnología';

SET SQL_SAFE_UPDATES = 1;


