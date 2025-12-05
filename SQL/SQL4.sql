-- ===========================
-- SQL + IA: Script combinado
-- Páginas 1-67 (Postgres + Python)
-- Fuente: 01_SQL-Avanzado-y-Analisis-de-Datos-con-Inteligencia-Artificial.pdf. :contentReference[oaicite:1]{index=1}
-- ===========================

/* --------------------------
   1) CREAR LA BASE DE DATOS
   -------------------------- */
-- Crear la base de datos principal
CREATE DATABASE escuela_psql;
-- (Ejecutar en postgres o con un usuario con privilegios)

/* --------------------------
   2) CONECTARSE A LA BD (psql)
   -------------------------- */
-- En psql: \c escuela_psql;
-- Ver la BD actual:
SELECT current_database();

/* --------------------------
   3) CREAR TABLAS PRINCIPALES
   -------------------------- */
-- Tabla estudiantes
CREATE TABLE estudiantes (
    id SERIAL PRIMARY KEY,                              -- id autoincremental
    nombre VARCHAR(50) NOT NULL,                        -- nombre obligatorio
    edad INT CHECK (edad BETWEEN 15 AND 60),            -- validar rango
    email VARCHAR(100) UNIQUE,                          -- email único
    fecha_nacimiento DATE,
    direccion VARCHAR(100),
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    activo BOOLEAN DEFAULT TRUE
);

-- Tabla cursos
CREATE TABLE cursos (
    codigo VARCHAR(10) PRIMARY KEY,                     -- ej: MATE101
    nombre VARCHAR(100) NOT NULL,
    creditos INT CHECK (creditos > 0),
    profesor VARCHAR(50),
    profesor_id INT,
    departamento_id INT
);

-- Tabla matriculas (relaciona estudiantes con cursos)
CREATE TABLE matriculas (
    id SERIAL PRIMARY KEY,
    estudiante_id INT REFERENCES estudiantes(id) ON DELETE CASCADE,
    curso_codigo VARCHAR(10) REFERENCES cursos(codigo) ON DELETE CASCADE,
    fecha DATE DEFAULT CURRENT_DATE,
    calificacion DECIMAL(3,1) CHECK (calificacion BETWEEN 0 AND 10),
    asistencia DECIMAL(4,2),
    comentario TEXT,
    UNIQUE(estudiante_id, curso_codigo)
);

/* --------------------------
   4) TABLAS ADICIONALES (para ejemplos)
   -------------------------- */
-- Tabla profesores (para joins avanzados)
CREATE TABLE profesores (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100),
    email VARCHAR(100)
);

-- Tabla departamentos
CREATE TABLE departamentos (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100)
);

-- Tabla de logs y auditoría
CREATE TABLE log_operaciones (
    id SERIAL PRIMARY KEY,
    operacion TEXT,
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

/* --------------------------
   5) INSERTS DE EJEMPLO (datos de prueba)
   -------------------------- */
INSERT INTO estudiantes (nombre, edad, email, fecha_nacimiento)
VALUES
('Ana Torres', 20, 'ana@email.com', '2004-01-05'),
('Luis Mendoza', 22, 'luis@email.com', '2002-03-12'),
('Marta Rojas', 19, 'marta@email.com', '2005-06-20'),
('Carlos Pérez', 21, 'carlos@email.com', '2003-11-02'),
('Sofia García', 23, 'sofia@email.com', '2001-09-17');

INSERT INTO cursos (codigo, nombre, creditos, profesor)
VALUES
('MATE101','Álgebra Lineal',4,'Prof. Ramírez'),
('PROG201','Programación I',5,'Ing. Fernández'),
('FIS150','Física General',4,'Dr. Martínez'),
('QUIM101','Química Básica',3,'Dra. López');

-- Matrículas de ejemplo
INSERT INTO matriculas (estudiante_id, curso_codigo, calificacion, asistencia, comentario)
VALUES
(1,'MATE101',8.2,0.95,'Muy buen curso'),
(1,'PROG201',9.1,0.98,'Interesante y práctico'),
(2,'MATE101',7.5,0.90,NULL),
(2,'FIS150',8.8,0.92,'Buen profesor'),
(3,'PROG201',9.3,0.99,'Me encantó'),
(4,'QUIM101',6.5,0.87,'Contenido básico');

/* --------------------------
   6) CONSULTAS BÁSICAS Y VALIDACIÓN
   -------------------------- */
-- Contar registros por tabla (verificar carga)
SELECT 'Estudiantes' AS tabla, COUNT(*) AS registros FROM estudiantes
UNION ALL
SELECT 'Cursos', COUNT(*) FROM cursos
UNION ALL
SELECT 'Matrículas', COUNT(*) FROM matriculas;

-- Selección simple con filtro
SELECT nombre, edad FROM estudiantes WHERE edad > 20;

-- JOIN: unir estudiantes, matriculas y cursos
SELECT
  e.id AS estudiante_id,
  e.nombre AS estudiante,
  c.codigo AS curso_codigo,
  c.nombre AS curso,
  m.calificacion
FROM matriculas m
JOIN estudiantes e ON m.estudiante_id = e.id
JOIN cursos c ON m.curso_codigo = c.codigo;

/* --------------------------
   7) AGREGACIONES Y GROUP BY
   -------------------------- */
-- Promedio de edad
SELECT AVG(edad) AS promedio_edad FROM estudiantes;

-- Cantidad de estudiantes por curso
SELECT curso_codigo, COUNT(*) AS total_estudiantes
FROM matriculas
GROUP BY curso_codigo;

-- Estadísticas de calificaciones
SELECT
    AVG(calificacion) AS promedio,
    MAX(calificacion) AS maxima,
    MIN(calificacion) AS minima,
    STDDEV(calificacion) AS desviacion,
    VARIANCE(calificacion) AS varianza
FROM matriculas;

/* --------------------------
   8) FUNCIONES DE VENTANA (RANK, AVG OVER)
   -------------------------- */
-- Ranking por promedio (por estudiante)
SELECT
  e.nombre,
  AVG(m.calificacion) AS promedio,
  RANK() OVER (ORDER BY AVG(m.calificacion) DESC) AS ranking,
  DENSE_RANK() OVER (ORDER BY AVG(m.calificacion) DESC) AS ranking_denso
FROM estudiantes e
JOIN matriculas m ON e.id = m.estudiante_id
GROUP BY e.nombre
ORDER BY ranking;

-- Promedio móvil (window frames)
SELECT
    estudiante_id,
    curso_codigo,
    fecha,
    calificacion,
    AVG(calificacion) OVER (
        PARTITION BY estudiante_id
        ORDER BY fecha
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS promedio_movil
FROM matriculas
ORDER BY estudiante_id, fecha;

/* --------------------------
   9) PERCENTILES Y CORRELACIÓN
   -------------------------- */
-- Percentiles
SELECT
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY calificacion) AS p25,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY calificacion) AS p50,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY calificacion) AS p75
FROM matriculas;

-- Correlación entre edad y calificación
SELECT CORR(e.edad, m.calificacion) AS correlacion_edad_calificacion
FROM estudiantes e
JOIN matriculas m ON e.id = m.estudiante_id;

/* --------------------------
   10) CTEs (WITH) Y CONSULTA MAESTRA
   -------------------------- */
WITH promedios AS (
  SELECT estudiante_id, AVG(calificacion) as prom
  FROM matriculas
  GROUP BY estudiante_id
)
SELECT p.estudiante_id, e.nombre, p.prom
FROM promedios p
JOIN estudiantes e ON p.estudiante_id = e.id
WHERE p.prom > 8;

-- Consulta maestra (vista 360)
SELECT
    c.nombre AS curso,
    COUNT(m.estudiante_id) AS total_estudiantes,
    AVG(e.edad) AS edad_promedio,
    MIN(e.edad) AS edad_minima,
    MAX(e.edad) AS edad_maxima,
    AVG(m.calificacion) AS calificacion_promedio,
    STDDEV(m.calificacion) AS desviacion_calificacion,
    SUM(c.creditos) AS creditos_acumulados
FROM cursos c
LEFT JOIN matriculas m ON c.codigo = m.curso_codigo
LEFT JOIN estudiantes e ON m.estudiante_id = e.id
GROUP BY c.nombre, c.creditos
ORDER BY total_estudiantes DESC;

/* --------------------------
   11) VISTAS Y VISTA MATERIALIZADA
   -------------------------- */
-- Vista simple para promedios
CREATE OR REPLACE VIEW vista_calificaciones_promedio AS
SELECT 
    e.nombre,
    AVG(m.calificacion) AS promedio_calificacion,
    COUNT(m.curso_codigo) AS cursos_tomados
FROM estudiantes e
JOIN matriculas m ON e.id = m.estudiante_id
GROUP BY e.nombre;

-- Materialized view (si BD lo soporta)
CREATE MATERIALIZED VIEW mv_estadisticas_curso AS
SELECT 
    c.nombre AS curso,
    COUNT(m.estudiante_id) AS total_estudiantes,
    AVG(m.calificacion) AS promedio,
    STDDEV(m.calificacion) AS desviacion
FROM cursos c
JOIN matriculas m ON c.codigo = m.curso_codigo
GROUP BY c.nombre;

/* --------------------------
   12) PROCEDIMIENTOS Y TRIGGERS (plpgsql)
   -------------------------- */
-- Procedimiento para agregar estudiante y log
CREATE OR REPLACE PROCEDURE agregar_estudiante(
    n_nombre VARCHAR,
    n_edad INT,
    n_email VARCHAR
) AS $$
BEGIN
    INSERT INTO estudiantes (nombre, edad, email)
    VALUES (n_nombre, n_edad, n_email);
    INSERT INTO log_operaciones (operacion, fecha)
    VALUES ('Nuevo estudiante: ' || n_nombre, CURRENT_TIMESTAMP);
END;
$$ LANGUAGE plpgsql;

-- Llamada ejemplo:
-- CALL agregar_estudiante('María González', 21, 'maria@email.com');

-- Trigger: validar calificaciones y auditar
CREATE OR REPLACE FUNCTION validar_calificacion()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.calificacion > 10 THEN
        RAISE EXCEPTION 'La calificación no puede ser mayor a 10';
    END IF;
    IF NEW.calificacion < 0 THEN
        RAISE EXCEPTION 'La calificación no puede ser negativa';
    END IF;
    INSERT INTO log_operaciones (operacion)
    VALUES ('Insert/Update matricula estudiante ' || NEW.estudiante_id);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trig_validar_calificacion
BEFORE INSERT OR UPDATE ON matriculas
FOR EACH ROW EXECUTE FUNCTION validar_calificacion();

/* --------------------------
   13) INDICES, PARTICIONAMIENTO Y OPTIMIZACIÓN
   -------------------------- */
-- Índices
CREATE INDEX idx_estudiante_nombre ON estudiantes(nombre);
CREATE INDEX idx_matriculas_estudiante_fecha ON matriculas(estudiante_id, fecha);

-- Ejemplo de particionado por rango de fechas (Postgres declarative partitioning)
-- Nota: crear tabla principal particionada y particiones específicas
-- (aquí solo ejemplo; adaptar según versión y necesidad)
-- CREATE TABLE matriculas_particionada ( ... ) PARTITION BY RANGE (fecha);

/* --------------------------
   14) CONTROL DE ACCESO Y ROLES (seguridad)
   -------------------------- */
CREATE ROLE analista_datos;
GRANT SELECT ON estudiantes TO analista_datos;
REVOKE INSERT, UPDATE, DELETE ON estudiantes FROM analista_datos;

-- Vista anonymizada para usuarios con menos permisos
CREATE OR REPLACE VIEW estudiantes_anonimos AS
SELECT 
    id,
    LEFT(nombre, 1) || '***' AS nombre,
    (FLOOR(edad/5)*5) AS rango_edad
FROM estudiantes;

/* --------------------------
   15) CONSULTAS TEMPORALES / SERIES
   -------------------------- */
-- Promedio por mes
SELECT
    DATE_TRUNC('month', fecha) AS mes,
    AVG(calificacion) AS promedio_calificacion,
    COUNT(*) AS total_matriculas
FROM matriculas
GROUP BY mes
ORDER BY mes;

/* --------------------------
   16) EJEMPLOS DE USO AVANZADO: MATERIALIZAR Y REFRESCAR
   -------------------------- */
-- Refrescar la vista materializada (cuando se actualicen datos)
REFRESH MATERIALIZED VIEW mv_estadisticas_curso;

/* ===========================
   FIN PARTE SQL (pág.1-67)
   =========================== */

-- ===========================
-- PARTE PYTHON / IA / ML / VISUALIZACIÓN / ETL
-- (Pegar en un archivo .py o en Jupyter)
-- ===========================
-- Requiere: pandas, psycopg2, sqlalchemy, scikit-learn, matplotlib, seaborn, plotly, joblib, fbprophet/prophet si se usa, tensorflow opcional
