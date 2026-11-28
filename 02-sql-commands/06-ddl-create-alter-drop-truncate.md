# 06 · DDL: CREATE, ALTER, DROP, TRUNCATE

> **Goal of this note:** Build and change databases and tables with DDL commands, understand which changes are permanent, and practice with a full set of exercises.
> Run every example yourself in **MySQL Workbench** (or DB Fiddle). Reading alone will not make it stick.

---

## 📑 Contents
1. [What is DDL and why it exists](#1-what-is-ddl-and-why-it-exists)
2. [Where things live](#2-where-things-live)
3. [The life of a table](#3-the-life-of-a-table)
4. [Database commands](#4-database-commands)
5. [CREATE TABLE](#5-create-table)
6. [Looking at a table](#6-looking-at-a-table)
7. [ALTER TABLE](#7-alter-table)
8. [RENAME TABLE](#8-rename-table)
9. [TRUNCATE TABLE](#9-truncate-table)
10. [DROP TABLE and DROP DATABASE](#10-drop-table-and-drop-database)
11. [DDL cannot be rolled back](#11-ddl-cannot-be-rolled-back)
12. [Common errors and what they mean](#12-common-errors-and-what-they-mean)
13. [Safe habits](#13-safe-habits)
14. [Practice exercises](#14-practice-exercises)
15. [Interview questions](#15-interview-questions)

---

## 1. What is DDL and why it exists

> **DDL = Data Definition Language.** The commands that **create and change the structure** of a database: databases, tables, and columns.

**Why it exists:** Data needs a container with a clear shape before you can store anything. DDL builds that container (CREATE), reshapes it when requirements change (ALTER), empties it (TRUNCATE), and removes it (DROP).

**Why it is necessary:**
- Without CREATE, there is nowhere to put data.
- Requirements change all the time (a new column like `email` is needed), and ALTER lets you change the table **without throwing away existing data**.
- DROP and TRUNCATE keep the database clean (remove test tables, reset tables).

**Commands in this group:** `CREATE`, `ALTER`, `DROP`, `TRUNCATE`, `RENAME`

---

## 2. Where things live

![Server, database, table, columns](./images/ddl-hierarchy.png)

You always work **from the outside in**:
1. Create (or pick) a **database**.
2. Create **tables** inside it.
3. Tables have **columns** (structure) and **rows** (data).

---

## 3. The life of a table

![Life of a table](./images/table-lifecycle.png)

Read it left to right. CREATE, ALTER, TRUNCATE, and DROP are DDL. INSERT is DML (we cover it in the next note), shown dashed because it changes **data**, not structure.

---

## 4. Database commands

```sql
CREATE DATABASE college_db;            -- make a new database
SHOW DATABASES;                        -- list all databases
USE college_db;                        -- select it (all next commands run inside it)
SELECT DATABASE();                     -- which database am I in right now?
DROP DATABASE college_db;              -- delete it and EVERYTHING inside
```

**Why `USE`?** A server holds many databases. `USE` tells MySQL which one your next commands are for. Forget it and you get *"No database selected"*.

**Avoid errors with IF NOT EXISTS / IF EXISTS**
```sql
CREATE DATABASE IF NOT EXISTS college_db;   -- no error if it already exists
DROP DATABASE IF EXISTS college_db;         -- no error if it does not exist
```

> ⚠️ `DROP DATABASE` deletes **all tables and all data** inside it, with no undo.

---

## 5. CREATE TABLE

### Syntax
```sql
CREATE TABLE table_name (
    column_name  data_type  [constraints],
    column_name  data_type  [constraints],
    ...
);
```

### Example 1: a simple table
```sql
CREATE TABLE departments (
    dept_id   INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL
);
```

### Example 2: a table with a foreign key and more rules
```sql
CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    name       VARCHAR(50)  NOT NULL,
    email      VARCHAR(100) UNIQUE,
    marks      DECIMAL(5,2) DEFAULT 0,
    dob        DATE,
    dept_id    INT,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);
```

**Reading it line by line**
- `PRIMARY KEY AUTO_INCREMENT`: unique ID that MySQL numbers for you (1, 2, 3...)
- `NOT NULL`: this value is compulsory
- `UNIQUE`: no two students can share an email
- `DEFAULT 0`: if no marks are given, store 0
- `FOREIGN KEY ... REFERENCES`: `dept_id` must match an existing department

> **Order matters.** Create `departments` **before** `students`, because `students` points to it. Constraints get their own note later; here we only use them.

### Example 3: copy an existing table

```sql
-- Copy only the structure (empty table, keeps keys and indexes)
CREATE TABLE students_backup LIKE students;

-- Copy structure + data (does NOT copy keys and indexes properly)
CREATE TABLE students_copy AS SELECT * FROM students;
```

| | `LIKE` | `AS SELECT` |
|---|---|---|
| Copies column structure | Yes | Yes |
| Copies data | No | Yes |
| Copies keys and indexes | Yes | No |

### Naming rules and habits
- Use lowercase with underscores: `order_items`, not `OrderItems`.
- No spaces, and do not start with a number.
- Do not use SQL keywords as names (`order`, `group`, `select`).
- Table names: plural nouns (`students`). Column names: clear (`dept_id`, `created_at`).

---

## 6. Looking at a table

After creating a table, always check it.

```sql
SHOW TABLES;                    -- tables in the current database
DESCRIBE students;              -- columns, types, keys (short form: DESC students;)
SHOW CREATE TABLE students;     -- the exact CREATE statement that rebuilds it
```

**What `DESCRIBE students;` shows** (similar to):

| Field | Type | Null | Key | Default | Extra |
|---|---|---|---|---|---|
| student_id | int | NO | PRI | NULL | auto_increment |
| name | varchar(50) | NO | | NULL | |
| email | varchar(100) | YES | UNI | NULL | |
| marks | decimal(5,2) | YES | | 0.00 | |
| dob | date | YES | | NULL | |
| dept_id | int | YES | MUL | NULL | |

`PRI` = primary key, `UNI` = unique, `MUL` = a column that can repeat (here, the foreign key).

---

## 7. ALTER TABLE

**Why it came:** Real projects change. Dropping the table and rebuilding it would lose all the data. **ALTER changes the shape and keeps the data.**

![Four everyday ALTER changes](./images/alter-operations.png)

### 7.1 ADD a column
```sql
ALTER TABLE students ADD city VARCHAR(30);                 -- added at the end
ALTER TABLE students ADD phone VARCHAR(15) AFTER email;    -- placed after email
ALTER TABLE students ADD roll_no INT FIRST;                -- placed first
```
Existing rows get `NULL` in the new column (or the DEFAULT, if you set one).

### 7.2 MODIFY a column (change type, size, or rules)
```sql
ALTER TABLE students MODIFY name VARCHAR(80) NOT NULL;
```
> ⚠️ `MODIFY` **replaces the whole column definition.** If the column was `NOT NULL` and you write only `MODIFY name VARCHAR(80)`, the `NOT NULL` rule is lost. Always restate everything you want to keep.
> Making a column **smaller** (`VARCHAR(80)` to `VARCHAR(10)`) can fail or cut data if existing values are longer.

### 7.3 RENAME a column
```sql
ALTER TABLE students RENAME COLUMN city TO hometown;                -- MySQL 8.0+
ALTER TABLE students CHANGE city hometown VARCHAR(30);              -- works in all versions
```
`CHANGE` needs the **full definition** again (new name + type). `RENAME COLUMN` only needs the names.

### 7.4 DROP a column
```sql
ALTER TABLE students DROP COLUMN hometown;
```
The column **and all its data** are gone.

### 7.5 Add or remove rules later
```sql
ALTER TABLE students ADD UNIQUE (phone);                    -- no duplicate phones
ALTER TABLE students ADD CONSTRAINT chk_marks CHECK (marks BETWEEN 0 AND 100);
ALTER TABLE students ALTER marks SET DEFAULT 0;             -- change a default
ALTER TABLE students DROP INDEX email;                      -- remove the UNIQUE rule on email
-- Adding a foreign key later (only if the column does not have one yet):
-- ALTER TABLE students ADD FOREIGN KEY (dept_id) REFERENCES departments(dept_id);
```
*(`CHECK` is enforced in MySQL 8.0.16 and later.)*

### 7.6 Several changes in one command
```sql
ALTER TABLE students
    ADD city VARCHAR(30),
    ADD gender CHAR(1),
    MODIFY name VARCHAR(80) NOT NULL;
```
One command is faster than three separate ones.

---

## 8. RENAME TABLE

```sql
RENAME TABLE students TO learners;                    -- rename one table
ALTER TABLE learners RENAME TO students;              -- same thing, using ALTER
RENAME TABLE students TO s_old, departments TO d_old; -- rename several at once
```

---

## 9. TRUNCATE TABLE

```sql
TRUNCATE TABLE students_backup;
```

- Removes **all rows** very fast.
- The **table and its structure stay**.
- Resets `AUTO_INCREMENT` back to 1.
- **No WHERE clause**: it is all or nothing.
- In MySQL it is auto-committed, so **you cannot roll it back**.
- It **fails if another table's foreign key points to this table**. Empty the child table first.

**Why TRUNCATE when DELETE exists?** `DELETE FROM students;` removes row by row and logs every row, which is slow for millions of rows. TRUNCATE clears the table in one step.

---

## 10. DROP TABLE and DROP DATABASE

```sql
DROP TABLE students_backup;                  -- error if it does not exist
DROP TABLE IF EXISTS students_backup;        -- safe version
DROP TABLE IF EXISTS students_copy, students_backup;   -- several at once
DROP DATABASE IF EXISTS college_db;          -- everything inside goes too
```

### Drop order with foreign keys

![Correct and wrong drop order](./images/drop-order.png)

A table that other tables point to (the **parent**) cannot be dropped while those child tables exist. **Drop the child first, then the parent.** The same rule applies in reverse when creating: **parent first, then child.**

---

## 11. DDL cannot be rolled back

In MySQL, every DDL statement **commits immediately**, even if you are inside a transaction.

```sql
START TRANSACTION;
DROP TABLE students_backup;
ROLLBACK;            -- too late: the table is already gone
```

Compare:

| Command | Type | Can ROLLBACK? |
|---|---|---|
| `DELETE` | DML | Yes |
| `UPDATE` | DML | Yes |
| `TRUNCATE` | DDL | No |
| `DROP` | DDL | No |
| `ALTER` | DDL | No |

This is why the habits in section 13 matter.

---

## 12. Common errors and what they mean

| Error message | Cause | Fix |
|---|---|---|
| `Table 'students' already exists` (1050) | CREATE on an existing name | `CREATE TABLE IF NOT EXISTS` or drop it first |
| `Unknown table 'x'` (1051) | DROP of a table that does not exist | `DROP TABLE IF EXISTS` |
| `Table 'db.x' doesn't exist` (1146) | Wrong table name or wrong database | Check `SHOW TABLES;` and `SELECT DATABASE();` |
| `No database selected` | Forgot `USE` | `USE college_db;` |
| `You have an error in your SQL syntax` (1064) | Typo, missing comma, or reserved word | Re-read the statement near the quoted part |
| `Cannot drop table ... referenced by a foreign key constraint` | Dropping a parent table first | Drop the child table first |
| `Cannot add foreign key constraint` | Parent table missing, or types do not match | Create the parent first; make the column types identical |
| `Duplicate column name` | ADD of a column that already exists | Check with `DESCRIBE` |

---

## 13. Safe habits

1. **Check where you are:** `SELECT DATABASE();` before any DROP or TRUNCATE.
2. **Use IF EXISTS / IF NOT EXISTS** so scripts do not stop on small errors.
3. **Practice only in a practice database** (for example `practice_db`), never in real data.
4. **Back up before risky changes:** `CREATE TABLE students_backup AS SELECT * FROM students;`
5. **Run `DESCRIBE` after every change** to confirm what happened.
6. **Read the command twice before pressing run**, especially DROP.

---

## 14. Practice exercises

A ready-to-run script with all the answers is here: [`practice/06-ddl-practice.sql`](./practice/06-ddl-practice.sql). Try each exercise on your own first, then open the answer.

### Part A: guided exercises (college database)

**Ex 1.** Create a database `practice_db` and switch to it.
<details><summary>Answer</summary>

```sql
CREATE DATABASE IF NOT EXISTS practice_db;
USE practice_db;
```
</details>

**Ex 2.** Create `departments` with `dept_id` (primary key) and `dept_name` (text up to 50, required).
<details><summary>Answer</summary>

```sql
CREATE TABLE departments (
    dept_id   INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL
);
```
</details>

**Ex 3.** Create `students` with: `student_id` (auto-numbered primary key), `name` (required), `email` (unique), `marks` (up to 100.00, default 0), `dept_id` (foreign key to departments).
<details><summary>Answer</summary>

```sql
CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    name       VARCHAR(50) NOT NULL,
    email      VARCHAR(100) UNIQUE,
    marks      DECIMAL(5,2) DEFAULT 0,
    dept_id    INT,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);
```
</details>

**Ex 4.** List the tables, then view the structure of `students`.
<details><summary>Answer</summary>

```sql
SHOW TABLES;
DESCRIBE students;
```
</details>

**Ex 5.** Add a column `city` (text up to 30) to `students`.
<details><summary>Answer</summary>

```sql
ALTER TABLE students ADD city VARCHAR(30);
```
</details>

**Ex 6.** Add a column `phone` (up to 15 characters) so that it sits right after `email`.
<details><summary>Answer</summary>

```sql
ALTER TABLE students ADD phone VARCHAR(15) AFTER email;
```
</details>

**Ex 7.** Change `name` so it can hold 80 characters and is still required.
<details><summary>Answer</summary>

```sql
ALTER TABLE students MODIFY name VARCHAR(80) NOT NULL;
```
</details>

**Ex 8.** Rename the column `city` to `hometown`.
<details><summary>Answer</summary>

```sql
ALTER TABLE students RENAME COLUMN city TO hometown;
```
</details>

**Ex 9.** Remove the column `hometown`.
<details><summary>Answer</summary>

```sql
ALTER TABLE students DROP COLUMN hometown;
```
</details>

**Ex 10.** Rename the table `students` to `learners`, check it with `SHOW TABLES`, then rename it back.
<details><summary>Answer</summary>

```sql
RENAME TABLE students TO learners;
SHOW TABLES;
RENAME TABLE learners TO students;
```
</details>

**Ex 11.** Make an empty copy of `students` called `students_backup` that keeps the keys.
<details><summary>Answer</summary>

```sql
CREATE TABLE students_backup LIKE students;
```
</details>

**Ex 12.** Empty `students_backup` with TRUNCATE, then confirm the structure is still there.
<details><summary>Answer</summary>

```sql
TRUNCATE TABLE students_backup;
DESCRIBE students_backup;
```
</details>

**Ex 13.** Drop `students_backup` safely (no error even if it is missing).
<details><summary>Answer</summary>

```sql
DROP TABLE IF EXISTS students_backup;
```
</details>

**Ex 14.** Try `DROP TABLE departments;` while `students` still exists. Read the error. Then drop both tables in the correct order.
<details><summary>Answer</summary>

```sql
DROP TABLE departments;        -- ERROR: referenced by a foreign key
DROP TABLE students;           -- child first
DROP TABLE departments;        -- then parent
```
</details>

**Ex 15.** Drop the whole `practice_db` database.
<details><summary>Answer</summary>

```sql
DROP DATABASE IF EXISTS practice_db;
```
</details>

### Part B: break it on purpose (and read the errors)

1. Run `CREATE TABLE departments (...)` twice. What error do you get?
2. Run `DROP TABLE no_such_table;`. Then run it with `IF EXISTS`. What changes?
3. Create `students` **before** `departments` (with the foreign key). What error do you get?
4. Add a column that already exists. What error do you get?
5. Shrink `name` to `VARCHAR(2)` after adding long names later (you will practice INSERT in the next note). What happens?

### Part C: practice on your own (no answers given)

**Library database** (create it and its tables yourself)
1. Create `library_db` and switch to it.
2. Create `authors` (`author_id` PK, `author_name` required, `country`).
3. Create `books` (`book_id` auto PK, `title` required, `price` exact decimal, `published_on` date, `author_id` FK to authors).
4. Add a `pages` column to `books`, then a `language` column placed after `title`.
5. Change `price` so it allows values up to 99999.99.
6. Rename `country` in `authors` to `nationality`.
7. Make an empty copy of `books` called `books_archive`.
8. Add a check rule so `price` is never negative (MySQL 8.0.16+).
9. Drop everything in the correct order and delete the database.

**E-commerce database**
1. Create `shop_db`.
2. Create `customers`, `products`, `orders`, and `order_items`. Decide which table is the child of which, and create them in the correct order.
3. Add `phone` to `customers`, make `email` unique, and add `stock` to `products` with a default of 0.
4. Drop all four tables in the correct order.

---

## 15. Interview questions

**Q1. What is DDL? Name its commands.**
Data Definition Language: CREATE, ALTER, DROP, TRUNCATE, RENAME. It defines and changes structure.

**Q2. DELETE vs TRUNCATE vs DROP?**
DELETE removes chosen rows (DML, can be rolled back). TRUNCATE removes all rows and resets the counter (DDL, no rollback). DROP removes the whole table (DDL, no rollback).

**Q3. Can you roll back a DDL command?**
Not in MySQL. DDL statements commit automatically.

**Q4. What does ALTER do? Give examples.**
It changes the structure of an existing table: ADD, MODIFY, CHANGE or RENAME, and DROP a column; add or drop constraints; rename the table.

**Q5. MODIFY vs CHANGE?**
MODIFY changes a column's type or rules but not its name. CHANGE can also rename it, and needs the full definition again.

**Q6. What does `CREATE TABLE ... LIKE` do versus `CREATE TABLE ... AS SELECT`?**
LIKE copies the structure including keys but no data. AS SELECT copies structure and data but not keys and indexes.

**Q7. Why can't you drop a parent table first?**
Child tables hold foreign keys that point to it. Drop the child first.

**Q8. Why does TRUNCATE fail on some tables?**
It fails when another table has a foreign key referencing it.

**Q9. Does TRUNCATE reset AUTO_INCREMENT? Does DELETE?**
TRUNCATE does. A plain DELETE does not.

**Q10. What does IF NOT EXISTS do?**
It makes CREATE skip silently when the object already exists, so no error.

---

### ✅ Quick self-check
1. Which command empties a table but keeps its structure and cannot be undone?
2. In which order do you create `departments` and `students`, and in which order do you drop them?
3. What goes wrong if you write `MODIFY name VARCHAR(80)` on a `NOT NULL` column?

*(Answers: 1. TRUNCATE. 2. Create departments first, then students; drop students first, then departments. 3. The NOT NULL rule is lost because MODIFY replaces the whole definition.)*

---
⬅️ Previous: [05 · SQL Command Categories](./05-sql-command-categories.md) · ➡️ Next: *07 · DML: INSERT, UPDATE, DELETE (coming next)*
