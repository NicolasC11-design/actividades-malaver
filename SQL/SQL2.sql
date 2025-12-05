/* ==========================================================
=               1. TIPOS DE DATOS Y TABLAS BÁSICAS          =
========================================================== */

-- Crear tabla ESTUDIANTES (ejemplo de tipos de datos)
CREATE TABLE ESTUDIANTES (
    ID_ESTUDIANTE INT,
    NOMBRE VARCHAR(100),
    APELLIDO VARCHAR(100),
    FECHA_NACIMIENTO DATE,
    PROMEDIO DECIMAL(4,2),
    EMAIL VARCHAR(150),
    ACTIVO BOOLEAN,
    FECHA_INSCRIPCION TIMESTAMP
);



/* ==========================================================
=                     2. TABLA PRODUCTOS                     =
========================================================== */

CREATE TABLE PRODUCTOS (
    ID_PRODUCTO INT NOT NULL,
    NOMBRE_PRODUCTO VARCHAR(100) NOT NULL,
    DESCRIPCION TEXT,
    PRECIO DECIMAL(10,2) NOT NULL,
    CANTIDAD_STOCK INT DEFAULT 0,
    ID_PROVEEDOR INT,
    FECHA_ALTA DATE NOT NULL,
    ULTIMA_ACTUALIZACION TIMESTAMP
);



/* ==========================================================
=                     3. RESTRICCIONES                       =
========================================================== */

-- Clave primaria simple
CREATE TABLE EMPLEADOS (
    ID_EMPLEADO INT PRIMARY KEY,
    NOMBRE VARCHAR(100),
    CARGO VARCHAR(50)
);

-- Clave primaria compuesta
CREATE TABLE INSCRIPCIONES (
    ID_ESTUDIANTE INT,
    ID_CURSO INT,
    FECHA_INSCRIPCION DATE,
    PRIMARY KEY (ID_ESTUDIANTE, ID_CURSO)
);



/* ==========================================================
=           4. FOREIGN KEY: CLIENTES - PEDIDOS               =
========================================================== */

CREATE TABLE CLIENTES (
    ID_CLIENTE INT PRIMARY KEY,
    NOMBRE VARCHAR(100) NOT NULL,
    EMAIL VARCHAR(100) UNIQUE
);

CREATE TABLE PEDIDOS (
    ID_PEDIDO INT PRIMARY KEY,
    ID_CLIENTE INT NOT NULL,
    FECHA_PEDIDO DATE NOT NULL,
    TOTAL DECIMAL(10,2),
    FOREIGN KEY (ID_CLIENTE)
        REFERENCES CLIENTES(ID_CLIENTE)
);



/* ==========================================================
=                   5. CHECK Y DEFAULT                       =
========================================================== */

CREATE TABLE PRODUCTOS_CHECK (
    ID_PRODUCTO INT PRIMARY KEY,
    NOMBRE VARCHAR(100),
    PRECIO DECIMAL(10,2),
    DESCUENTO INT,
    CHECK (PRECIO > 0),
    CHECK (DESCUENTO >= 0 AND DESCUENTO <= 100)
);

CREATE TABLE PRODUCTOS_DEFAULT (
    ID_PRODUCTO INT PRIMARY KEY,
    NOMBRE VARCHAR(100),
    STOCK INT DEFAULT 0,
    ACTIVO BOOLEAN DEFAULT TRUE
);



/* ==========================================================
=               6. EJERCICIO PRACTICO: LIBROS                =
========================================================== */

CREATE TABLE LIBROS (
    ID_LIBRO INT PRIMARY KEY,
    TITULO VARCHAR(200) NOT NULL,
    AUTOR VARCHAR(150) NOT NULL,
    ISBN VARCHAR(13) UNIQUE NOT NULL,
    ANIO_PUBLICACION INT,
    NUMERO_PAGINAS INT,
    EDITORIAL VARCHAR(100),
    DISPONIBLE BOOLEAN DEFAULT TRUE,
    CANTIDAD_COPIAS INT DEFAULT 1,
    FECHA_REGISTRO DATE DEFAULT CURRENT_DATE,
    CHECK (ANIO_PUBLICACION > 1000 
           AND ANIO_PUBLICACION <= EXTRACT(YEAR FROM CURRENT_DATE)),
    CHECK (NUMERO_PAGINAS > 0),
    CHECK (CANTIDAD_COPIAS >= 0)
);



/* ==========================================================
=                      7. ALTER TABLE                        =
========================================================== */

ALTER TABLE LIBROS ADD COLUMN CATEGORIA VARCHAR(50);
ALTER TABLE LIBROS ALTER COLUMN DISPONIBLE SET DEFAULT FALSE;
ALTER TABLE LIBROS DROP COLUMN NUMERO_PAGINAS;



/* ==========================================================
=                      8. DROP TABLE                         =
========================================================== */

DROP TABLE IF EXISTS CALCULOS_TEMPORALES;



/* ==========================================================
=             9. RELACIÓN UNO A MUCHOS (1:N)                 =
========================================================== */

CREATE TABLE CLIENTES_1N (
    ID_CLIENTE INT PRIMARY KEY,
    NOMBRE VARCHAR(100),
    EMAIL VARCHAR(100)
);

CREATE TABLE PEDIDOS_1N (
    ID_PEDIDO INT PRIMARY KEY,
    ID_CLIENTE INT NOT NULL,
    TOTAL DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (ID_CLIENTE) REFERENCES CLIENTES_1N(ID_CLIENTE)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);



/* ==========================================================
=              10. MUCHOS A MUCHOS (N:M)                     =
========================================================== */

CREATE TABLE ESTUDIANTES_M (
    ID_ESTUDIANTE INT PRIMARY KEY,
    NOMBRE VARCHAR(100),
    APELLIDO VARCHAR(100),
    EMAIL VARCHAR(100)
);

CREATE TABLE CURSOS_M (
    ID_CURSO INT PRIMARY KEY,
    NOMBRE_CURSO VARCHAR(100),
    CODIGO_CURSO VARCHAR(20) UNIQUE,
    CREDITOS INT CHECK (CREDITOS > 0)
);

CREATE TABLE INSCRIPCIONES_M (
    ID_INSCRIPCION INT PRIMARY KEY,
    ID_ESTUDIANTE INT NOT NULL,
    ID_CURSO INT NOT NULL,
    FECHA_INSCRIPCION DATE DEFAULT CURRENT_DATE,
    FOREIGN KEY (ID_ESTUDIANTE) REFERENCES ESTUDIANTES_M(ID_ESTUDIANTE),
    FOREIGN KEY (ID_CURSO) REFERENCES CURSOS_M(ID_CURSO),
    UNIQUE (ID_ESTUDIANTE, ID_CURSO)
);



/* ==========================================================
=       11. SISTEMA DE VENTAS (CLIENTES-CATEGORIAS...)       =
========================================================== */

-- Tabla CLIENTES
CREATE TABLE CLIENTES_V (
 ID_CLIENTE INT PRIMARY KEY,
 NOMBRE VARCHAR(100) NOT NULL,
 APELLIDO VARCHAR(100) NOT NULL,
 EMAIL VARCHAR(100) UNIQUE NOT NULL,
 TELEFONO VARCHAR(20),
 DIRECCION TEXT,
 CIUDAD VARCHAR(50),
 FECHA_REGISTRO DATE DEFAULT CURRENT_DATE,
 ACTIVO BOOLEAN DEFAULT TRUE
);

-- Categorías
CREATE TABLE CATEGORIAS_V (
 ID_CATEGORIA INT PRIMARY KEY,
 NOMBRE_CATEGORIA VARCHAR(50) UNIQUE NOT NULL,
 DESCRIPCION TEXT
);

-- Productos
CREATE TABLE PRODUCTOS_V (
 ID_PRODUCTO INT PRIMARY KEY,
 NOMBRE_PRODUCTO VARCHAR(100) NOT NULL,
 DESCRIPCION TEXT,
 ID_CATEGORIA INT NOT NULL,
 PRECIO_UNITARIO DECIMAL(10,2) NOT NULL,
 STOCK_ACTUAL INT DEFAULT 0,
 STOCK_MINIMO INT DEFAULT 10,
 ACTIVO BOOLEAN DEFAULT TRUE,
 FOREIGN KEY (ID_CATEGORIA) REFERENCES CATEGORIAS_V(ID_CATEGORIA),
 CHECK (PRECIO_UNITARIO > 0),
 CHECK (STOCK_ACTUAL >= 0),
 CHECK (STOCK_MINIMO >= 0)
);

-- Pedidos
CREATE TABLE PEDIDOS_V (
 ID_PEDIDO INT PRIMARY KEY,
 ID_CLIENTE INT NOT NULL,
 FECHA_PEDIDO TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 ESTADO VARCHAR(20) DEFAULT 'Pendiente',
 SUBTOTAL DECIMAL(10,2) DEFAULT 0,
 IMPUESTO DECIMAL(10,2) DEFAULT 0,
 TOTAL DECIMAL(10,2) DEFAULT 0,
 FOREIGN KEY (ID_CLIENTE) REFERENCES CLIENTES_V(ID_CLIENTE)
);

-- Detalle pedidos
CREATE TABLE DETALLE_PEDIDOS_V (
 ID_DETALLE INT PRIMARY KEY,
 ID_PEDIDO INT NOT NULL,
 ID_PRODUCTO INT NOT NULL,
 CANTIDAD INT NOT NULL,
 PRECIO_UNITARIO DECIMAL(10,2) NOT NULL,
 DESCUENTO DECIMAL(5,2) DEFAULT 0,
 SUBTOTAL DECIMAL(10,2) NOT NULL,
 FOREIGN KEY (ID_PEDIDO) REFERENCES PEDIDOS_V(ID_PEDIDO) ON DELETE CASCADE,
 FOREIGN KEY (ID_PRODUCTO) REFERENCES PRODUCTOS_V(ID_PRODUCTO)
);



/* ==========================================================
=                 12. INSERTS DE PRUEBA                      =
========================================================== */

INSERT INTO CLIENTES_V (ID_CLIENTE, NOMBRE, APELLIDO, EMAIL)
VALUES (1,'Juan','Pérez','jp@correo.com');

INSERT INTO CATEGORIAS_V VALUES
(1,'Electrónica','Equipo técnico'),
(2,'Ropa','Prendas de vestir');

INSERT INTO PRODUCTOS_V VALUES
(10,'Laptop',NULL,1,2500000,20,5,TRUE);



/* ==========================================================
=                   13. CONSULTAS SELECT                     =
========================================================== */

SELECT * FROM CLIENTES_V;
SELECT NOMBRE, EMAIL FROM CLIENTES_V;
SELECT NOMBRE FROM CLIENTES_V WHERE CIUDAD = 'Bogotá';
SELECT * FROM PRODUCTOS_V ORDER BY PRECIO_UNITARIO DESC;



/* ==========================================================
=                     14. LIKE, IN, BETWEEN                  =
========================================================== */

SELECT * FROM CLIENTES_V WHERE EMAIL LIKE '%gmail%';
SELECT * FROM PRODUCTOS_V WHERE PRECIO_UNITARIO BETWEEN 100000 AND 500000;
SELECT * FROM CLIENTES_V WHERE CIUDAD IN ('Bogotá','Cali');



/* ==========================================================
=                 15. AGREGACIONES Y GROUP BY                =
========================================================== */

SELECT COUNT(*) FROM CLIENTES_V;
SELECT AVG(PRECIO_UNITARIO) FROM PRODUCTOS_V;

SELECT ID_CATEGORIA, SUM(PRECIO_UNITARIO)
FROM PRODUCTOS_V
GROUP BY ID_CATEGORIA;



/* ==========================================================
=                     16. HAVING                              =
========================================================== */

SELECT ID_CATEGORIA, COUNT(*)
FROM PRODUCTOS_V
GROUP BY ID_CATEGORIA
HAVING COUNT(*) > 1;



/* ==========================================================
=                     17. JOINS                               =
========================================================== */

SELECT C.NOMBRE, P.TOTAL
FROM CLIENTES_V C
INNER JOIN PEDIDOS_V P ON C.ID_CLIENTE = P.ID_CLIENTE;



/* ==========================================================
=                     18. INSERT                              =
========================================================== */

INSERT INTO CLIENTES_V
(ID_CLIENTE, NOMBRE, APELLIDO, EMAIL)
VALUES (2,'Maria','Gómez','mg@correo.com');



/* ==========================================================
=                     19. UPDATE                              =
========================================================== */

UPDATE CLIENTES_V
SET EMAIL='nuevo@correo.com'
WHERE ID_CLIENTE=1;



/* ==========================================================
=                     20. DELETE                              =
========================================================== */

DELETE FROM CLIENTES_V WHERE ID_CLIENTE=2;



/* ==========================================================
=                 21. VISTAS (VIEWS)                          =
========================================================== */

CREATE VIEW VISTA_CLIENTES_RESUMEN AS
SELECT 
 C.ID_CLIENTE,
 C.NOMBRE,
 COUNT(P.ID_PEDIDO) AS TOTAL_PEDIDOS,
 COALESCE(SUM(P.TOTAL),0) AS TOTAL_GASTADO
FROM CLIENTES_V C
LEFT JOIN PEDIDOS_V P ON C.ID_CLIENTE = P.ID_CLIENTE
GROUP BY C.ID_CLIENTE, C.NOMBRE;



/* ==========================================================
=         22. PROCEDIMIENTO ALMACENADO (SP)                   =
========================================================== */

CREATE PROCEDURE sp_registrar_cliente(
    @nombre VARCHAR(100),
    @apellido VARCHAR(100),
    @correo VARCHAR(100)
)
AS
BEGIN
    INSERT INTO CLIENTES_V (NOMBRE, APELLIDO, EMAIL, FECHA_REGISTRO, ACTIVO)
    VALUES (@nombre,@apellido,@correo,CURRENT_DATE,TRUE);
END;



/* ==========================================================
=                          23. TRIGGER                        =
========================================================== */

CREATE TABLE AUDITORIA_PRECIOS (
 ID_AUDITORIA INT PRIMARY KEY,
 ID_PRODUCTO INT,
 PRECIO_ANTERIOR DECIMAL(10,2),
 PRECIO_NUEVO DECIMAL(10,2),
 FECHA_CAMBIO TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER trg_auditoria_precio
AFTER UPDATE ON PRODUCTOS_V
FOR EACH ROW
BEGIN
 IF OLD.PRECIO_UNITARIO != NEW.PRECIO_UNITARIO THEN
    INSERT INTO AUDITORIA_PRECIOS
    (ID_PRODUCTO, PRECIO_ANTERIOR, PRECIO_NUEVO)
    VALUES (NEW.ID_PRODUCTO, OLD.PRECIO_UNITARIO, NEW.PRECIO_UNITARIO);
 END IF;
END;



/* ==========================================================
=                        24. INDICES                          =
========================================================== */

CREATE INDEX idx_email ON CLIENTES_V(EMAIL);
CREATE INDEX idx_producto_categoria ON PRODUCTOS_V(ID_CATEGORIA, PRECIO_UNITARIO);



/* ==========================================================
=                25. CTE (WITH) – Expresión común            =
========================================================== */

WITH VentasPorCliente AS (
    SELECT ID_CLIENTE, SUM(TOTAL) AS TOTAL_GASTADO
    FROM PEDIDOS_V
    GROUP BY ID_CLIENTE
)
SELECT * FROM VentasPorCliente;



/* ==========================================================
=             26. FUNCIONES DE VENTANA                       =
========================================================== */

SELECT 
    ID_PRODUCTO,
    NOMBRE_PRODUCTO,
    PRECIO_UNITARIO,
    RANK() OVER (ORDER BY PRECIO_UNITARIO DESC) AS POSICION
FROM PRODUCTOS_V;



/* ==========================================================
=                     FIN DEL SCRIPT                         =
========================================================== */

