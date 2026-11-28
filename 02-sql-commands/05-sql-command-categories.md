# 05 · SQL Command Categories (DDL, DML, DQL, DCL, TCL)

> **Goal of this note:** See the whole map of SQL in one picture, understand *why* commands are grouped, and learn what each group is for.

---

## 📑 Contents
1. [Why SQL commands are grouped](#1-why-sql-commands-are-grouped)
2. [The map](#2-the-map)
3. [DDL: Data Definition Language](#3-ddl-data-definition-language)
4. [DML: Data Manipulation Language](#4-dml-data-manipulation-language)
5. [DQL: Data Query Language](#5-dql-data-query-language)
6. [DCL: Data Control Language](#6-dcl-data-control-language)
7. [TCL: Transaction Control Language](#7-tcl-transaction-control-language)
8. [DELETE vs TRUNCATE vs DROP](#8-delete-vs-truncate-vs-drop)
9. [Real-life analogy](#9-real-life-analogy)
10. [Interview questions](#10-interview-questions)

---

## 1. Why SQL commands are grouped

SQL has dozens of commands. Without grouping, it feels like a messy pile.

**Why it came:** SQL does very different jobs: building tables, changing data, reading data, giving permissions, and saving or undoing work. The standard organizes the commands by **purpose**, so you always know *which tool to reach for*.

**Why it is necessary:**
- You learn SQL in a clear order instead of randomly
- You understand what a command can and cannot undo (some are permanent)
- It is a **very common interview question**

---

## 2. The map

![The five SQL command categories](./images/command-categories.png)

Remember it as one sentence:

> **DDL builds, DML changes, DQL reads, DCL permits, TCL saves.**

---

## 3. DDL: Data Definition Language

**What:** Commands that define or change the **structure** (the shape) of the database.

**Why it exists:** Before you can store any data you need a container with a defined shape: tables, columns, and types.

**Commands:** `CREATE`, `ALTER`, `DROP`, `TRUNCATE`, `RENAME`

```sql
CREATE TABLE students (
    student_id INT PRIMARY KEY,
    name       VARCHAR(50),
    marks      INT
);

ALTER TABLE students ADD city VARCHAR(30);   -- add a column
ALTER TABLE students DROP COLUMN city;       -- remove a column
DROP TABLE students;                         -- delete the whole table
```

**Important:** In MySQL, DDL commands are **auto-committed**. They save immediately and usually **cannot be rolled back**.

---

## 4. DML: Data Manipulation Language

**What:** Commands that **add, change, or remove the data** inside tables.

**Why it exists:** Data is never fixed. A new student joins, an address changes, an order is cancelled.

**Commands:** `INSERT`, `UPDATE`, `DELETE`

```sql
INSERT INTO students (student_id, name, marks) VALUES (1, 'Asha', 88);

UPDATE students SET marks = 90 WHERE student_id = 1;

DELETE FROM students WHERE student_id = 1;
```

> ⚠️ **Never forget WHERE.** `UPDATE students SET marks = 0;` changes **every** row. `DELETE FROM students;` removes **every** row.

DML can be undone with `ROLLBACK` while a transaction is open.

---

## 5. DQL: Data Query Language

**What:** Commands that **read** data without changing it.

**Why it exists:** Stored data is useless unless you can get it back. This is the part of SQL you will use the most.

**Command:** `SELECT`

```sql
SELECT name, marks FROM students WHERE marks > 80 ORDER BY marks DESC;
```

Some books put SELECT inside DML. Both are accepted, so mention this if asked.

---

## 6. DCL: Data Control Language

**What:** Commands that control **who can do what** in the database.

**Why it exists:** A database holds sensitive data (salaries, bank balances). Not everyone should read or change everything.

**Commands:** `GRANT`, `REVOKE`

```sql
GRANT SELECT ON college.students TO 'intern'@'localhost';    -- allow reading only
REVOKE SELECT ON college.students FROM 'intern'@'localhost'; -- take it back
```

---

## 7. TCL: Transaction Control Language

**What:** Commands that manage **transactions**, which are groups of DML changes treated as one unit.

**Why it exists:** Money transfer needs two updates: subtract from A, add to B. If the system crashes after the first, money disappears. A transaction makes both succeed together or both be cancelled.

**Commands:** `COMMIT`, `ROLLBACK`, `SAVEPOINT`

```sql
START TRANSACTION;
UPDATE accounts SET balance = balance - 500 WHERE id = 1;
UPDATE accounts SET balance = balance + 500 WHERE id = 2;
COMMIT;        -- save permanently
-- or ROLLBACK; -- cancel everything since START TRANSACTION
```

`SAVEPOINT name;` creates a checkpoint, and `ROLLBACK TO name;` goes back only up to that point.

---

## 8. DELETE vs TRUNCATE vs DROP

![DELETE vs TRUNCATE vs DROP](./images/delete-truncate-drop.png)

- **DELETE** is a DML command. It removes **chosen rows** (with WHERE), one by one, and can be rolled back.
- **TRUNCATE** is a DDL command. It removes **all rows** quickly and resets the AUTO_INCREMENT counter.
- **DROP** is a DDL command. It removes the **entire table**, structure included.

**Why TRUNCATE when DELETE exists?** DELETE logs every row it removes, which is slow for millions of rows. TRUNCATE clears the table in one step.

---

## 9. Real-life analogy

Think of a **house**:

- **DDL** = constructing walls and rooms (structure)
- **DML** = placing, moving, and removing furniture (contents)
- **DQL** = looking around to see what is inside
- **DCL** = deciding who gets the keys
- **TCL** = pressing "confirm" or "undo" on a change

---

## 10. Interview questions

**Q1. What are the categories of SQL commands?**
DDL, DML, DQL, DCL, and TCL.

**Q2. DDL vs DML?**
DDL changes the structure of the database (tables, columns). DML changes the data inside the tables.

**Q3. Is SELECT DML or DQL?**
It is DQL, though some sources place it under DML.

**Q4. DELETE vs TRUNCATE vs DROP?**
DELETE removes chosen rows and can be rolled back. TRUNCATE removes all rows fast and resets the counter. DROP removes the whole table.

**Q5. Can DDL be rolled back?**
In MySQL, no. DDL statements are auto-committed.

**Q6. What does COMMIT do?**
It saves the changes of the current transaction permanently.

**Q7. What is the use of SAVEPOINT?**
It sets a checkpoint inside a transaction so you can roll back to that point instead of to the start.

**Q8. Which commands belong to DCL?**
GRANT and REVOKE.

---

### ✅ Quick self-check
1. Which category is `ALTER TABLE`?
2. Which category is `UPDATE`?
3. Which command removes all rows but keeps the table?

*(Answers: 1. DDL. 2. DML. 3. TRUNCATE, or DELETE without WHERE.)*

---
⬅️ Previous: [04 · SQL Data Types](../01-sql-foundations/04-sql-data-types.md) · ➡️ Next: [06 · DDL: CREATE, ALTER, DROP, TRUNCATE](./06-ddl-create-alter-drop-truncate.md)
