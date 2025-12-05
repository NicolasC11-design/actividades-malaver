-- ================================
-- 1. CREACIÓN DE BASE DE DATOS
-- ================================
CREATE DATABASE IF NOT EXISTS firstdb;
USE firstdb;

-- ================================
-- 2. CREACIÓN DE USUARIO Y PERMISOS
-- ================================
CREATE USER IF NOT EXISTS 'guru2b'@'localhost' IDENTIFIED BY 'contraseña';
GRANT ALL ON firstdb.* TO 'guru2b'@'localhost';
FLUSH PRIVILEGES;

-- ================================
-- 3. TABLA PRINCIPAL sales_rep
-- ================================
CREATE TABLE sales_rep(
  employee_number INT PRIMARY KEY,
  surname VARCHAR(40),
  first_name VARCHAR(30),
  commission TINYINT,
  birthday DATE,
  date_joined DATE
);

-- ================================
-- 4. INSERTS
-- ================================
INSERT INTO sales_rep VALUES
(1,'Rive','Sol',10,'2000-05-10','2023-01-01'),
(2,'Gordimer','Charlene',15,'1999-09-20','2022-06-15'),
(3,'Serote','Luis',8,'2001-03-14','2024-02-10');

-- ================================
-- 5. CONSULTAS BÁSICAS
-- ================================
SELECT * FROM sales_rep;
SELECT commission FROM sales_rep WHERE surname='Gordimer';
SELECT * FROM sales_rep WHERE surname LIKE 'Se%';
SELECT * FROM sales_rep ORDER BY surname ASC;
SELECT * FROM sales_rep LIMIT 2;

-- ================================
-- 6. FUNCIONES DE AGREGACIÓN
-- ================================
SELECT MAX(commission) FROM sales_rep;
SELECT MIN(commission) FROM sales_rep;
SELECT AVG(commission) FROM sales_rep;
SELECT SUM(commission) FROM sales_rep;
SELECT COUNT(*) FROM sales_rep;

-- ================================
-- 7. FECHA Y CÁLCULO DE EDAD
-- ================================
SELECT 
  surname,
  first_name,
  (YEAR(CURRENT_DATE) - YEAR(birthday)) 
  - (RIGHT(CURRENT_DATE,5) < RIGHT(birthday,5)) AS age
FROM sales_rep;

-- ================================
-- 8. UPDATE Y DELETE
-- ================================
UPDATE sales_rep SET commission = 12 WHERE employee_number = 1;
DELETE FROM sales_rep WHERE employee_number = 3;

-- ================================
-- 9. ÍNDICES
-- ================================
CREATE INDEX idx_surname ON sales_rep(surname);
CREATE INDEX idx_name ON sales_rep(surname, first_name);

-- ================================
-- 10. TABLAS RELACIONADAS (CLIENTES Y VENTAS)
-- ================================
CREATE TABLE customers(
  id INT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(50),
  email VARCHAR(100)
);

CREATE TABLE sales(
  id INT PRIMARY KEY AUTO_INCREMENT,
  value DECIMAL(10,2),
  sales_rep INT,
  customer_id INT,
  FOREIGN KEY (sales_rep) REFERENCES sales_rep(employee_number),
  FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- ================================
-- 11. INSERTS RELACIONALES
-- ================================
INSERT INTO customers(name,email) VALUES
('Ana Garcia','ana@email.com'),
('Carlos Diaz','carlos@email.com');

INSERT INTO sales(value,sales_rep,customer_id) VALUES
(1200,1,1),
(800,2,2),
(1500,1,2);

-- ================================
-- 12. JOIN
-- ================================
SELECT 
  s.id,
  sr.first_name,
  sr.surname,
  c.name,
  s.value
FROM sales s
JOIN sales_rep sr ON s.sales_rep = sr.employee_number
JOIN customers c ON s.customer_id = c.id;

-- ================================
-- 13. GROUP BY
-- ================================
SELECT sales_rep, SUM(value) AS total
FROM sales
GROUP BY sales_rep
ORDER BY total DESC;

-- ================================
-- 14. SUBCONSULTAS
-- ================================
SELECT name FROM customers
WHERE id IN (
  SELECT customer_id FROM sales WHERE value > 1000
);

-- ================================
-- 15. UNION
-- ================================
SELECT name, 'Customer' AS type FROM customers
UNION
SELECT first_name, 'Employee' FROM sales_rep;

-- ================================
-- 16. VISTA
-- ================================
CREATE VIEW high_value_customers AS
SELECT c.name, SUM(s.value) AS total
FROM customers c
JOIN sales s ON c.id = s.customer_id
GROUP BY c.id
HAVING total > 1000;

-- ================================
-- 17. FUNCIONES DE CADENA
-- ================================
SELECT CONCAT(first_name,' ',surname) FROM sales_rep;
SELECT UPPER(first_name) FROM sales_rep;
SELECT LENGTH(first_name) FROM sales_rep;

-- ================================
-- 18. CONDICIONALES
-- ================================
SELECT first_name,
IF(commission > 10, 'Alta', 'Normal') AS nivel
FROM sales_rep;

-- ================================
-- 19. VARIABLES
-- ================================
SET @total = 0;
SELECT @total := @total + value AS acumulado, id FROM sales;

-- ================================
-- 20. PROCEDIMIENTO ALMACENADO
-- ================================
DELIMITER //
CREATE PROCEDURE GetSalesByCustomer(IN cid INT)
BEGIN
  SELECT * FROM sales WHERE customer_id = cid;
END //
DELIMITER ;
CALL GetSalesByCustomer(2);

-- ================================
-- 21. TRIGGER
-- ================================
CREATE TABLE products(
  id INT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(50),
  stock INT
);

CREATE TABLE order_items(
  id INT PRIMARY KEY AUTO_INCREMENT,
  product_id INT,
  quantity INT
);

DELIMITER //
CREATE TRIGGER update_inventory
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
  UPDATE products 
  SET stock = stock - NEW.quantity
  WHERE id = NEW.product_id;
END //
DELIMITER ;

-- ================================
-- 22. TRANSACCIONES
-- ================================
START TRANSACTION;
UPDATE sales SET value = value - 100 WHERE id = 1;
UPDATE sales SET value = value + 100 WHERE id = 2;
COMMIT;

-- ================================
-- 23. BACKUP (COMANDO DE SISTEMA)
-- ================================
-- mysqldump -u root -p --databases firstdb > backup.sql
-- mysql -u root -p firstdb < backup.sql

-- ================================
-- 24. MODO SEGURO
-- ================================
-- mysql --safe-updates -u root -p
