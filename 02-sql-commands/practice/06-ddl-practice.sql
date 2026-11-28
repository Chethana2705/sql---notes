-- ============================================================
-- 06 · DDL PRACTICE (MySQL 8.0+)
-- Run this script step by step, NOT all at once.
-- After each step, run the check line (SHOW / DESCRIBE).
-- Try to write each statement yourself first, then compare.
-- ============================================================


-- ---------- Ex 1: database ----------
CREATE DATABASE IF NOT EXISTS practice_db;
USE practice_db;
SELECT DATABASE();                      -- check: should show practice_db


-- ---------- Ex 2: parent table ----------
CREATE TABLE departments (
    dept_id   INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL
);
DESCRIBE departments;


-- ---------- Ex 3: child table with a foreign key ----------
CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    name       VARCHAR(50) NOT NULL,
    email      VARCHAR(100) UNIQUE,
    marks      DECIMAL(5,2) DEFAULT 0,
    dept_id    INT,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);


-- ---------- Ex 4: look around ----------
SHOW TABLES;
DESCRIBE students;
SHOW CREATE TABLE students;


-- ---------- Ex 5: ADD a column ----------
ALTER TABLE students ADD city VARCHAR(30);
DESCRIBE students;


-- ---------- Ex 6: ADD a column in a chosen position ----------
ALTER TABLE students ADD phone VARCHAR(15) AFTER email;
DESCRIBE students;


-- ---------- Ex 7: MODIFY (restate NOT NULL, or it is lost!) ----------
ALTER TABLE students MODIFY name VARCHAR(80) NOT NULL;
DESCRIBE students;


-- ---------- Ex 8: RENAME a column ----------
ALTER TABLE students RENAME COLUMN city TO hometown;
DESCRIBE students;


-- ---------- Ex 9: DROP a column ----------
ALTER TABLE students DROP COLUMN hometown;
DESCRIBE students;


-- ---------- Ex 10: RENAME the table and back ----------
RENAME TABLE students TO learners;
SHOW TABLES;
RENAME TABLE learners TO students;
SHOW TABLES;


-- ---------- Ex 11: empty copy that keeps keys ----------
CREATE TABLE students_backup LIKE students;
DESCRIBE students_backup;


-- ---------- Ex 12: TRUNCATE (removes rows, keeps structure) ----------
TRUNCATE TABLE students_backup;
DESCRIBE students_backup;               -- structure is still there


-- ---------- Ex 13: safe DROP ----------
DROP TABLE IF EXISTS students_backup;
SHOW TABLES;


-- ---------- Ex 14: drop order with a foreign key ----------
-- Step 1: run this line alone and READ THE ERROR (it should fail):
-- DROP TABLE departments;
-- Step 2: now the correct order
DROP TABLE students;                    -- child first
DROP TABLE departments;                 -- then parent
SHOW TABLES;                            -- should be empty


-- ---------- Ex 15: clean up ----------
DROP DATABASE IF EXISTS practice_db;
SHOW DATABASES;                         -- practice_db should be gone


-- ============================================================
-- BREAK IT ON PURPOSE (run one at a time, read each error)
-- ============================================================
-- 1) Run the Ex 2 CREATE TABLE statement twice.
-- 2) DROP TABLE no_such_table;   then   DROP TABLE IF EXISTS no_such_table;
-- 3) Create "students" (with the foreign key) BEFORE "departments".
-- 4) ALTER TABLE students ADD name VARCHAR(10);   (column already exists)
-- 5) Run a statement before any USE command in a fresh session.


-- ============================================================
-- YOUR OWN PRACTICE: write these yourself (no answers)
-- ============================================================
-- LIBRARY: library_db -> authors, books (FK to authors)
--   add pages, add language AFTER title, widen price,
--   rename country -> nationality, books_archive LIKE books,
--   add CHECK (price >= 0), drop everything in the right order.
--
-- E-COMMERCE: shop_db -> customers, products, orders, order_items
--   decide parent/child order, add phone, unique email,
--   stock DEFAULT 0, drop all in the right order.
