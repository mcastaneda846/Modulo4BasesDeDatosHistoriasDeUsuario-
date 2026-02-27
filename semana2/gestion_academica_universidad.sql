CREATE TABLE estudiantes (
id_estudiante SERIAL primary key,
nombre_completo VARCHAR(50) not null,
correo_electronico VARCHAR(50),
genero VARCHAR(20),
identificacion VARCHAR(10) unique,
carrera VARCHAR(50) not null,
fecha_nacimiento DATE not null,
fecha_ingreso DATE not null 
);

ALTER TABLE estudiantes
  ALTER COLUMN correo_electronico TYPE VARCHAR(100),
  ADD CONSTRAINT unique_correo_electronico UNIQUE (correo_electronico);

CREATE TABLE docentes (
  id_docente INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nombre_completo VARCHAR(100) NOT NULL,
  correo_institucional VARCHAR(100) NOT NULL UNIQUE,
  departamento_academico VARCHAR(100) NOT NULL,
  anios_experiencia INTEGER NOT NULL CHECK (anios_experiencia >= 0)
);

create table cursos (
id_curso INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
nombre VARCHAR(100) not null,
codigo VARCHAR(50) unique,
creditos INT not null,
semestre INT NOT NULL CHECK (semestre > 0),
id_docente INTEGER NOT NULL,

FOREIGN key(id_docente)
	REFERENCES docentes(id_docente)
	on delete CASCADE
);

CREATE TABLE inscripciones (
  id_inscripcion INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

  id_estudiante INTEGER NOT NULL,
  id_curso INTEGER NOT NULL,

  fecha_inscripcion DATE NOT NULL DEFAULT CURRENT_DATE,

  calificacion_final NUMERIC(4,2)
    CHECK (calificacion_final BETWEEN 0 AND 5),

  CONSTRAINT fk_inscripcion_estudiante
    FOREIGN KEY (id_estudiante)
    REFERENCES estudiantes(id_estudiante)
    ON DELETE CASCADE,

  CONSTRAINT fk_inscripcion_curso
    FOREIGN KEY (id_curso)
    REFERENCES cursos(id_curso)
    ON DELETE CASCADE,

  CONSTRAINT unique_inscripcion
    UNIQUE (id_estudiante, id_curso)
);


-- Insertar datos en las diferentes tablas.

INSERT INTO estudiantes
(nombre_completo, correo_electronico, genero, identificacion, carrera, fecha_nacimiento, fecha_ingreso)
VALUES
('Juan David Pérez', 'juan.perez@gmail.com', 'Masculino', '1001', 'Ingeniería de Sistemas', '2002-05-10', '2023-01-15'),
('María Fernanda Torres', 'maria.torres@gmail.com', 'Femenino', '1002', 'Ingeniería de Sistemas', '2001-08-22', '2022-01-15'),
('Santiago López', 'santiago.lopez@gmail.com', 'Masculino', '1003', 'Ingeniería Industrial', '2000-11-03', '2021-01-15'),
('Valentina Rodríguez', 'valentina.rodriguez@gmail.com', 'Femenino', '1004', 'Ingeniería Civil', '2003-03-18', '2024-01-15'),
('Andrés Felipe Gómez', 'andres.gomez@gmail.com', 'Masculino', '1005', 'Ingeniería de Sistemas', '2002-12-09', '2023-01-15');


INSERT INTO docentes 
(nombre_completo, correo_institucional, departamento_academico, anios_experiencia)
VALUES
('Laura Martínez Gómez', 'laura.martinez@universidad.edu', 'Ingeniería de Sistemas', 8),
('Carlos Andrés Ruiz', 'carlos.ruiz@universidad.edu', 'Matemáticas', 12),
('Diana Patricia López', 'diana.lopez@universidad.edu', 'Ciencias Básicas', 5);


INSERT INTO cursos
(nombre, codigo, creditos, semestre, id_docente)
VALUES
('Base de Datos', 'BD101', 3, 3, 1),
('Programación II', 'PRG202', 4, 2, 1),
('Cálculo Diferencial', 'MAT110', 4, 1, 2),
('Física I', 'FIS101', 3, 1, 3);


INSERT INTO inscripciones
(id_estudiante, id_curso, calificacion_final)
VALUES
(1, 1, 4.5),
(1, 2, 4.0),
(2, 1, 3.8),
(2, 3, 4.2),
(3, 3, 3.5),
(3, 4, 4.1),
(4, 4, 4.7),
(5, 2, 3.9);

/* QUERYS */

--Listar todos los estudiantes con sus incripciones y cursos(JOIN)
/* Como todos los estudiantes que ingresé tienen inscripciones usé INNER JOIN,
 * pero si por el contrario tuviese estudiantes que no, implementaría
 * el LEFT JOIN para poder visualizarlos todos, aun aquellos que no tienen
 * inscripciones */
SELECT
	e.nombre_completo AS estudiantes,
	c.nombre AS cursos,
	i.fecha_inscripcion AS inscripciones
FROM
	estudiantes e
INNER JOIN inscripciones i ON
	e.id_estudiante = i.id_estudiante
INNER JOIN cursos c ON
	i.id_curso = c.id_curso;


-- Listar cursos dictados por docentes con > 5 años de experiencia.
SELECT
	c.nombre AS cursos,
	d.nombre_completo AS docentes,
	d.anios_experiencia
FROM
	cursos c
INNER JOIN docentes d ON
	c.id_docente = d.id_docente
WHERE
	d.anios_experiencia > 5;


-- Obtener promedio de calificaciones por curso(GROUP BY + AVG)
SELECT 
	c.nombre AS curso,
	AVG(i.calificacion_final) AS promedio_calificacion
FROM
	cursos c
INNER JOIN inscripciones i ON
	c.id_curso = i.id_curso
GROUP BY
	c.id_curso, c.nombre ;


-- Mostrar estudiantes inscritos en más de un curso (HAVING COUNT(*) > 1
SELECT
	e.nombre_completo AS estudiantes,
	count(i.id_curso) AS cantidad_cursos_inscritos
FROM
	estudiantes e
JOIN inscripciones i ON
	e.id_estudiante = i.id_estudiante
GROUP BY
	e.id_estudiante,
	e.nombre_completo
HAVING
	count(i.id_curso) > 1;


-- ALTER TABLE: agregar columna estado_academico a estudiantes.
ALTER TABLE estudiantes ADD estado_academico VARCHAR(50);


-- Eliminar un docente y observar el efecto en cursos (revisar ON DELETE en la FK).
/* Al eliminar un docente, los cursos asociados son eliminados automáticamente
debido a la restricción ON DELETE CASCADE definida en la clave foránea de la tabla cursos.*/
DELETE FROM docentes d WHERE id_docente = 1;


-- Consultar cursos con más de 2 estudiantes inscritos (GROUP BY + COUNT + HAVING).
SELECT
	c.nombre AS cursos,
	COUNT(i.id_estudiante) AS estudiantes_inscritos
FROM
	cursos c
JOIN inscripciones i 
ON
	c.id_curso = i.id_curso
GROUP BY
	c.id_curso,
	c.nombre
HAVING
	COUNT(i.id_estudiante) >= 2;


/* Subconsultas y funciones:
* Estudiantes cuya calificación promedio sea > promedio GENERAL (
	AVG() + subconsulta
).*/
SELECT
	e.id_estudiante,
	e.nombre_completo,
	AVG(i.calificacion_final) AS promedio_estudiante
FROM
	inscripciones i
JOIN estudiantes e
    ON
	i.id_estudiante = e.id_estudiante
GROUP BY
	e.id_estudiante,
	e.nombre_completo
HAVING
	AVG(i.calificacion_final) > (
		SELECT
			AVG(calificacion_final)
		FROM
			inscripciones
	);
	

-- Nombres de carreras con estudiantes inscritos en cursos del semestre ≥ 2 (IN o EXISTS).
SELECT
	DISTINCT 
	e.carrera AS nombre_carrera
FROM
	estudiantes e
WHERE
	EXISTS (
		SELECT
			1
		FROM
			inscripciones i
		INNER JOIN cursos c ON
			c.id_curso = i.id_curso
		WHERE
			i.id_estudiante = e.id_estudiante
			AND c.semestre >= 2
	)
	
	
-- Usar ROUND, SUM, MAX, MIN, COUNT para obtener indicadores.
SELECT 
    COUNT(*) AS total_inscripciones,
    ROUND(AVG(calificacion_final), 2) AS promedio_general,
    MAX(calificacion_final) AS nota_maxima,
    MIN(calificacion_final) AS nota_minima
FROM inscripciones;


-- Crea la vista vista_historial_academico que muestre: nombre del estudiante, nombre del curso, nombre del docente, semestre y calificación final.
CREATE VIEW vista_historial_academico AS
SELECT
	e.nombre_completo AS nombre_estudiante,
	c.nombre AS nombre_curso,
	d.nombre_completo AS nombre_docente,
	c.semestre,
	i.calificacion_final
FROM docentes d 
JOIN cursos c ON d.id_docente = c.id_docente
JOIN inscripciones i  ON i.id_curso = c.id_curso
JOIN estudiantes e ON e.id_estudiante = i.id_estudiante;


-- Para visualizar la vista.
SELECT * FROM vista_historial_academico; 


-- Control de acceso y transacciones: 
CREATE ROLE revisor_academico; 


-- Otorga permisos de solo lectura a un rol revisor_academico sobre la vista (GRANT SELECT).
GRANT SELECT ON vista_historial_academico TO revisor_academico;
SELECT * FROM vista_historial_academico;


-- Revoca permisos de modificación de datos en inscripciones para ese rol (REVOKE).
REVOKE INSERT, UPDATE, DELETE
ON inscripciones
FROM revisor_academico;

-- Simula actualización de calificaciones usando BEGIN, SAVEPOINT, ROLLBACK y COMMIT.
BEGIN;

-- Primera actualización correcta
UPDATE inscripciones
SET calificacion_final = 4.0
WHERE id_inscripcion = 1;

-- Punto de guardado
SAVEPOINT punto1;

-- Segunda actualización con error (nota fuera de rango)
UPDATE inscripciones
SET calificacion_final = 10.0
WHERE id_inscripcion = 2;

-- Se detecta el error y se revierte
ROLLBACK TO punto1;

-- Corrección
UPDATE inscripciones
SET calificacion_final = 4.5
WHERE id_inscripcion = 2;

-- Confirmar cambios
COMMIT;

SELECT * FROM vista_historial_academico;
