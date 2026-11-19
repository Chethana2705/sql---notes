# 03 · Tables, Rows, Columns & Keys

> **Goal of this note:** Understand how data is structured in an RDBMS, why *keys* exist, and how tables are linked to each other.

---

## 📑 Contents
1. [Anatomy of a table](#1-anatomy-of-a-table)
2. [Rules of a relational table](#2-rules-of-a-relational-table)
3. [Why do we need keys?](#3-why-do-we-need-keys)
4. [Types of keys](#4-types-of-keys)
5. [Primary key in depth](#5-primary-key-in-depth)
6. [Foreign key in depth](#6-foreign-key-in-depth)
7. [Relationships between tables](#7-relationships-between-tables)
8. [Natural vs Surrogate keys](#8-natural-vs-surrogate-keys)
9. [Full worked example](#9-full-worked-example)
10. [Interview questions](#10-interview-questions)

---

## 1. Anatomy of a table

A **table** stores data about **one kind of thing** (students, products, orders).

```
                    COLUMNS (attributes / fields)
                 ┌────────────┬─────────┬───────────┬───────┐
   HEADER  ───►  │ student_id │  name   │   city    │ marks │
                 ├────────────┼─────────┼───────────┼───────┤
   ROW 1   ───►  │     1      │  Asha   │ Bangalore │  88   │  ← one record
   ROW 2   ───►  │     2      │  Ravi   │ Mysore    │  75   │
   ROW 3   ───►  │     3      │  Meena  │ Bangalore │  92   │
                 └────────────┴─────────┴───────────┴───────┘
                                   ▲
                       CELL = one value (e.g., 'Ravi')
```

| Term | Meaning | Example |
|---|---|---|
| **Table** | Collection of related data | `students` |
| **Column / Field / Attribute** | One property of the thing. Has a name and a data type | `name`, `marks` |
| **Row / Record / Tuple** | One complete entry | Asha's whole row |
| **Cell / Value** | Intersection of a row and a column | `88` |
| **Schema** | The blueprint: table names, columns, types, rules | `students(student_id INT, name VARCHAR...)` |
| **Degree** | Number of columns | 4 |
| **Cardinality** | Number of rows | 3 |

**Why tables?** They're simple, familiar (like Excel), and mathematically precise, which makes powerful querying possible.

---

## 2. Rules of a relational table

1. Each **column has a unique name** in the table.
2. All values in a column are of the **same data type** (marks are always numbers).
3. Each **cell holds a single value** (no lists like "Python, Java" in one cell).
4. **Order of rows and columns doesn't matter**, since SQL doesn't promise any order unless you use `ORDER BY`.
5. **No two rows are completely identical** (a primary key ensures this).

**Why rule 3 matters:**

❌ Bad:

| id | name | skills |
|---|---|---|
| 1 | Asha | Python, Java, SQL |

Searching "who knows Java" becomes messy. 

✅ Good: use a separate row/table per skill (this idea leads to **Normalization**, a later topic).

---

## 3. Why do we need keys?

Imagine two students both named **Ravi** in Bangalore.

| name | city |
|---|---|
| Ravi | Bangalore |
| Ravi | Bangalore |

Which Ravi should be updated? Which one failed the exam? **The database can't tell.** 💥

**Keys solve two problems:**
1. **Uniquely identify** each row
2. **Link** one table to another

Think of a key like an **Aadhaar number**: names repeat, but the Aadhaar number never does.

---

## 4. Types of keys

```
                       Super Key
              (any column set that is unique)
                           │
                    Candidate Key
        (minimal super key: no extra column needed)
                 ┌─────────┴─────────┐
           Primary Key          Alternate Key
        (the ONE chosen)     (candidates not chosen)

        Foreign Key  → refers to another table's primary key
        Composite Key → a key made of 2+ columns
```

### Using this table for all examples

`employees`

| emp_id | email | phone | name | dept_id |
|---|---|---|---|---|
| 1 | asha@x.com | 98450 | Asha | 10 |
| 2 | ravi@x.com | 98451 | Ravi | 20 |
| 3 | meena@x.com | 98452 | Meena | 10 |

| Key | Definition | In our table |
|---|---|---|
| **Super Key** | Any set of columns that uniquely identifies a row (may contain extra columns) | `emp_id`, `email`, `{emp_id, name}`, `{email, phone}` |
| **Candidate Key** | A *minimal* super key. Remove any column and uniqueness breaks. These are the "candidates" for primary key | `emp_id`, `email`, `phone` |
| **Primary Key (PK)** | The one candidate key you **choose** as the main identifier | `emp_id` |
| **Alternate Key** | Candidate keys that were **not** chosen | `email`, `phone` |
| **Unique Key** | Column(s) forced to have no duplicates, but **allows NULL** | `email` |
| **Composite Key** | A key made of **two or more columns** together | `{student_id, course_id}` in an enrollment table |
| **Foreign Key (FK)** | A column that **refers to the PK of another table** | `dept_id` → `departments.dept_id` |

> `{emp_id, name}` is a **super key** but *not* a candidate key, because `name` is extra: `emp_id` alone already identifies the row.

---

## 5. Primary key in depth

**Rules**
- Must be **unique**: no two rows share it
- Must be **NOT NULL**: every row needs an identity
- **Only one** primary key per table (it can be composite)
- Should be **stable**: don't pick something that changes (like a phone number)
- Automatically gets an **index** (fast lookup)

```sql
CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    name   VARCHAR(50)
);

-- Duplicate PK is rejected:
INSERT INTO employees VALUES (1, 'Asha');
INSERT INTO employees VALUES (1, 'Ravi');   -- ❌ Error: Duplicate entry '1'
```

### Composite primary key example
A student can take many courses, and a course has many students. One column can't identify an enrollment, but the **pair** can.

| student_id | course_id | grade |
|---|---|---|
| 1 | 101 | A |
| 1 | 102 | B |
| 2 | 101 | A |

```sql
CREATE TABLE enrollments (
    student_id INT,
    course_id  INT,
    grade      CHAR(1),
    PRIMARY KEY (student_id, course_id)
);
```
Here `(1, 101)` appears once, while `student_id = 1` alone appears twice, and that's fine.

---

## 6. Foreign key in depth

**Why it exists:** To **link tables** and keep the link **valid**. This protection is called **referential integrity**.

`departments` (parent table)

| dept_id (PK) | dept_name |
|---|---|
| 10 | IT |
| 20 | HR |

`employees` (child table)

| emp_id (PK) | name | dept_id (FK) |
|---|---|---|
| 1 | Asha | 10 |
| 2 | Ravi | 20 |

```
 employees.dept_id  ───────►  departments.dept_id
   (child / FK)                 (parent / PK)
```

```sql
CREATE TABLE departments (
    dept_id   INT PRIMARY KEY,
    dept_name VARCHAR(50)
);

CREATE TABLE employees (
    emp_id  INT PRIMARY KEY,
    name    VARCHAR(50),
    dept_id INT,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);
```

### What the foreign key prevents

| Action | Result |
|---|---|
| Insert employee with `dept_id = 99` (no such department) | ❌ Rejected: no orphan records |
| Delete department 10 while employees still use it | ❌ Rejected (by default) |
| Insert employee with `dept_id = NULL` | ✅ Allowed (employee has no department yet) |

### Foreign key facts
- FK values may be **duplicated** (many employees, same department)
- FK may be **NULL** (unless you add NOT NULL)
- FK must match a **PK (or unique) value** in the parent table
- A table can have **multiple foreign keys**
- A table can reference **itself** (employee → manager, also an employee)

### ON DELETE / ON UPDATE actions

| Option | Meaning |
|---|---|
| `RESTRICT` / `NO ACTION` | Block the delete (default) |
| `CASCADE` | Delete/update child rows automatically |
| `SET NULL` | Set child FK to NULL |

```sql
FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
    ON DELETE SET NULL
    ON UPDATE CASCADE
```

---

## 7. Relationships between tables

| Type | Meaning | Example | How it's built |
|---|---|---|---|
| **One-to-One (1:1)** | One row ↔ one row | Person ↔ Passport | FK with UNIQUE |
| **One-to-Many (1:N)** ⭐ most common | One row ↔ many rows | 1 Department → many Employees | FK on the "many" side |
| **Many-to-Many (M:N)** | Many ↔ many | Students ↔ Courses | A **third (junction) table** with two FKs |

### One-to-Many
```
 departments            employees
 ┌────┬──────┐         ┌────┬───────┬─────────┐
 │ 10 │ IT   │ ──┬───► │ 1  │ Asha  │   10    │
 └────┴──────┘   └───► │ 3  │ Meena │   10    │
 ┌────┬──────┐         └────┴───────┴─────────┘
 │ 20 │ HR   │ ──────► │ 2  │ Ravi  │   20    │
 └────┴──────┘
```

### Many-to-Many via junction table
```
 students            enrollments              courses
 ┌────┬──────┐      ┌─────────┬─────────┐     ┌─────┬────────┐
 │ 1  │Asha  │◄─────│ stu_id  │ crs_id  │────►│ 101 │ Python │
 │ 2  │Ravi  │◄─────│    1    │   101   │     │ 102 │ SQL    │
 └────┴──────┘      │    1    │   102   │     └─────┴────────┘
                    │    2    │   101   │
                    └─────────┴─────────┘
```

### ER diagram (renders on GitHub)

```mermaid
erDiagram
    DEPARTMENTS ||--o{ EMPLOYEES : "has"
    STUDENTS ||--o{ ENROLLMENTS : "takes"
    COURSES  ||--o{ ENROLLMENTS : "has"
    DEPARTMENTS {
        int dept_id PK
        string dept_name
    }
    EMPLOYEES {
        int emp_id PK
        string name
        int dept_id FK
    }
```

---

## 8. Natural vs Surrogate keys

| | Natural key | Surrogate key |
|---|---|---|
| **What** | Real-world data used as key | Artificial ID created just for the database |
| **Example** | Email, Aadhaar, PAN | `1, 2, 3...` (AUTO_INCREMENT) |
| **Pros** | Meaningful | Stable, short, fast, never changes |
| **Cons** | Can change (email/phone changes), may be long | No business meaning |

> In practice, most tables use a **surrogate primary key** (`id INT AUTO_INCREMENT`) and put `UNIQUE` on natural identifiers like email.

```sql
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,   -- surrogate PK
    email   VARCHAR(100) UNIQUE NOT NULL,     -- natural, unique
    name    VARCHAR(50)
);
```

---

## 9. Full worked example

**Scenario:** A small college.

```sql
CREATE TABLE departments (
    dept_id   INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL
);

CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    name       VARCHAR(50) NOT NULL,
    email      VARCHAR(100) UNIQUE,
    dept_id    INT,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

INSERT INTO departments VALUES (10, 'AIML'), (20, 'CSE');

INSERT INTO students (name, email, dept_id) VALUES
 ('Asha',  'asha@x.com',  10),
 ('Ravi',  'ravi@x.com',  20),
 ('Meena', 'meena@x.com', 10);
```

**Test the rules**
```sql
INSERT INTO students (name, email, dept_id) VALUES ('Kiran','asha@x.com',10);
-- ❌ UNIQUE violated: duplicate email

INSERT INTO students (name, email, dept_id) VALUES ('Kiran','kiran@x.com',99);
-- ❌ FOREIGN KEY violated: department 99 does not exist
```

---

## 10. Interview questions

**Q1. What is a primary key?**
A column (or set of columns) that uniquely identifies each row; it cannot be NULL or duplicate.

**Q2. Primary key vs Unique key?**

| | Primary Key | Unique Key |
|---|---|---|
| Duplicates | No | No |
| NULL | Not allowed | Allowed (MySQL permits multiple NULLs) |
| Per table | Only one | Many |

**Q3. What is a foreign key?**
A column that references the primary key of another table, enforcing referential integrity.

**Q4. Can a foreign key be NULL? Can it have duplicates?**
Yes to both.

**Q5. Candidate key vs Super key?**
A candidate key is a minimal super key (no unnecessary column).

**Q6. What is a composite key?**
A key formed by combining two or more columns.

**Q7. How do you model a many-to-many relationship?**
With a junction table holding foreign keys to both tables.

**Q8. Can a table have more than one primary key?**
No, only one primary key (but it can be composite).

**Q9. What is referential integrity?**
The guarantee that every foreign key value matches an existing primary key in the parent table (or is NULL).

**Q10. What is an alternate key?**
A candidate key that was not selected as the primary key.

---

### ✅ Quick self-check
1. Why can't `name` be a primary key in a students table?
2. Which table holds the foreign key in a one-to-many relationship, the "one" side or the "many" side?
3. How do you represent Students ↔ Courses?

*(Answers: 1. names repeat; 2. the "many" side; 3. a junction table `enrollments(student_id, course_id)`.)*

---
⬅️ Previous: [02 · What is SQL](./02-what-is-sql.md) · ➡️ Next: [04 · SQL Data Types](./04-sql-data-types.md)
