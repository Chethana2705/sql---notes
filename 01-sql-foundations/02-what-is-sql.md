# 02 · What is SQL?

> **Goal of this note:** Understand what SQL is, why it was created, why it's still the #1 data skill, and how a database actually runs your query.

---

## 📑 Contents
1. [What is SQL?](#1-what-is-sql)
2. [Why SQL was created (history)](#2-why-sql-was-created-history)
3. [Why do we use SQL?](#3-why-do-we-use-sql)
4. [Declarative vs Procedural](#4-declarative-vs-procedural-the-big-idea)
5. [SQL vs MySQL vs others](#5-sql-vs-mysql-vs-sql-server-common-confusion)
6. [SQL dialects](#6-sql-dialects)
7. [What happens when you run a query?](#7-what-happens-when-you-run-a-query)
8. [Basic syntax rules](#8-basic-syntax-rules)
9. [Your first queries](#9-your-first-queries)
10. [Where SQL is used](#10-where-sql-is-used)
11. [Interview questions](#11-interview-questions)

---

## 1. What is SQL?

> **SQL = Structured Query Language** (pronounced "S-Q-L" or "sequel").
> It is the **standard language used to communicate with a relational database.**

With SQL you can:

| You want to... | SQL does it with |
|---|---|
| Create a table | `CREATE TABLE` |
| Store data | `INSERT` |
| Ask questions about data | `SELECT` |
| Change data | `UPDATE` |
| Delete data | `DELETE` |
| Control who can access | `GRANT` / `REVOKE` |

**Breaking the name down**
- **Structured:** works on data organized in tables (structure)
- **Query:** a question or request you ask the database
- **Language:** has its own grammar and keywords

> ⚠️ SQL is **not** a general programming language like Java or Python. It is a **domain-specific language**, built only for working with data.

---

## 2. Why SQL was created (history)

| Year | Event |
|---|---|
| **1970** | E.F. Codd (IBM) proposes the relational model |
| **~1974** | Donald Chamberlin and Raymond Boyce (IBM) create **SEQUEL** (*Structured English Query Language*) to query relational data in near-English |
| **Later** | Name shortened to **SQL** (SEQUEL was a trademark issue) |
| **1979** | Oracle (then Relational Software) releases the first commercial SQL database |
| **1986** | **ANSI** makes SQL a standard; **1987** ISO follows |
| **Since** | Regular standard updates (SQL-92, SQL:1999, 2003, 2011, 2016...) |

### The problem SQL solved
Before SQL, to get data you had to **write long programs** that told the computer *step by step how to dig through files.* Only programmers could do it, and every database had its own commands.

SQL gave:
1. **Simple, English-like commands:** non-programmers can learn it
2. **One standard** across different databases
3. **You say WHAT you want, the database figures out HOW**

---

## 3. Why do we use SQL?

1. **Easy to learn:** reads almost like English
2. **Fast:** the database engine optimizes your query
3. **Handles huge data:** millions or billions of rows
4. **Standard:** skills transfer between MySQL, PostgreSQL, Oracle, etc.
5. **Powerful:** filter, sort, group, combine, and calculate in one statement
6. **Universal demand:** developers, testers, data analysts, data scientists, ML engineers, DevOps all use it

> 💡 For an **AI/ML graduate**: before you train a model, the data usually sits in a database. SQL is how you get, clean, and prepare it.

---

## 4. Declarative vs Procedural (the big idea)

| | Procedural (Java, Python, C) | Declarative (SQL) |
|---|---|---|
| You describe | **HOW** to do it, step by step | **WHAT** result you want |
| Who decides the method? | You | The database (optimizer) |

**Same task, two styles:** "Find students from Bangalore"

**Procedural thinking (Java-like):**
```java
for (Student s : students) {
    if (s.city.equals("Bangalore")) {
        result.add(s);
    }
}
```

**Declarative (SQL):**
```sql
SELECT * FROM students WHERE city = 'Bangalore';
```

You never said *"loop"* or *"use an index."* The database chooses the fastest path itself.

**Analogy:** Ordering food at a restaurant. You say *"one masala dosa"* (WHAT). You don't walk into the kitchen and instruct how to heat the pan (HOW).

---

## 5. SQL vs MySQL vs SQL Server (common confusion)

```
        SQL                         ← the LANGUAGE
         │
         ├── MySQL                  ← software (RDBMS) that understands SQL
         ├── PostgreSQL             ← software
         ├── Oracle DB              ← software
         └── SQL Server             ← software
```

| Term | Meaning | Analogy |
|---|---|---|
| **SQL** | The language | English |
| **MySQL / Oracle / etc.** | Software that stores data and understands SQL | A person who speaks English |

> ❌ "I'm learning MySQL" is not the same as "I'm learning SQL." You learn SQL (the language) **using** MySQL (the tool).

---

## 6. SQL dialects

All databases support core SQL, but each adds its own flavor.

| Task | MySQL | SQL Server | Oracle |
|---|---|---|---|
| Limit rows | `LIMIT 5` | `SELECT TOP 5` | `FETCH FIRST 5 ROWS ONLY` |
| Current date | `NOW()` | `GETDATE()` | `SYSDATE` |
| Auto ID | `AUTO_INCREMENT` | `IDENTITY` | `SEQUENCE` / `IDENTITY` |

**Good news:** ~90% is the same. Learn core SQL once; adjust small details later. *These notes use MySQL-style syntax.*

---

## 7. What happens when you run a query?

```
  Your SQL text
       │
       ▼
┌──────────────┐   Is the syntax correct? Are table/column names real?
│ 1. PARSER    │   ❌ error here = "syntax error"
└──────┬───────┘
       ▼
┌──────────────┐   Many ways to get the answer, picks the CHEAPEST plan
│ 2. OPTIMIZER │   (use an index? which table first?)
└──────┬───────┘
       ▼
┌──────────────┐   Runs the chosen plan: reads data from storage
│ 3. EXECUTOR  │
└──────┬───────┘
       ▼
   Result set (a table of rows) returned to you
```

**Why it matters:** because the optimizer decides how to run the query, *how you write it* can still affect speed. Later topics (indexes, joins) build on this.

---

## 8. Basic syntax rules

| Rule | Detail | Example |
|---|---|---|
| **Statements end with `;`** | Marks the end of a command | `SELECT * FROM students;` |
| **Keywords are case-insensitive** | `select` = `SELECT` | both work |
| **Convention:** keywords in UPPERCASE | Readability | `SELECT name FROM students;` |
| **Text values in single quotes** | `'Asha'` | `WHERE name = 'Asha'` |
| **Numbers have no quotes** | | `WHERE marks = 88` |
| **Comments** | `-- single line` · `/* multi line */` | |
| **Whitespace/newlines ignored** | Format for readability | |

> ⚠️ Table and column **names** may be case-sensitive on some systems (e.g., MySQL on Linux treats table names as case-sensitive). Keep names consistent, ideally lowercase with underscores: `student_marks`.

**Readable formatting**
```sql
SELECT   name,
         marks
FROM     students
WHERE    city = 'Bangalore'
ORDER BY marks DESC;
```

---

## 9. Your first queries

Assume a `students` table:

| student_id | name | city | marks |
|---|---|---|---|
| 1 | Asha | Bangalore | 88 |
| 2 | Ravi | Mysore | 75 |
| 3 | Meena | Bangalore | 92 |

```sql
-- 1. See everything
SELECT * FROM students;

-- 2. See only some columns
SELECT name, marks FROM students;

-- 3. Filter rows
SELECT name FROM students WHERE marks > 80;
```

**Output of query 3:**

| name |
|---|
| Asha |
| Meena |

**Reading it like English:** *"SELECT the name FROM the students table WHERE marks are greater than 80."*

---

## 10. Where SQL is used

| Role | How they use SQL |
|---|---|
| Backend developer | Store and fetch app data |
| QA / Tester | Verify data after test actions |
| Data analyst | Reports, dashboards |
| Data scientist / ML engineer | Extract and prepare training data |
| Data engineer | Build data pipelines |
| Business analyst | Answer business questions |

**Real-life apps:** Banking, e-commerce, hospital systems, IRCTC, Instagram metadata, school/college portals.

---

## 11. Interview questions

**Q1. What is SQL?**
Structured Query Language, the standard language for creating, querying and managing data in relational databases.

**Q2. Is SQL a programming language?**
It's a domain-specific, declarative query language. It's not general-purpose like Java or Python.

**Q3. SQL vs MySQL?**
SQL is the language; MySQL is a database software that implements it.

**Q4. What does declarative mean?**
You specify *what* result you want, not *how* to compute it.

**Q5. Who developed SQL?**
Donald Chamberlin and Raymond Boyce at IBM (based on Codd's relational model).

**Q6. Is SQL case-sensitive?**
Keywords are not. Data comparison and object names may be, depending on the database/collation.

**Q7. What are SQL's main sub-languages?**
DDL, DML, DQL, DCL, TCL (covered in later notes).

---

### ✅ Quick self-check
1. In one line, SQL vs MySQL?
2. Why is SQL called *declarative*?
3. Which component of the DBMS picks the fastest way to run your query?

*(Answers: 1. language vs software; 2. you state WHAT, not HOW; 3. the optimizer.)*

---
⬅️ Previous: [01 · Data, Database, DBMS, RDBMS](./01-data-database-dbms-rdbms.md) · ➡️ Next: [03 · Tables, Rows, Columns & Keys](./03-tables-rows-columns-keys.md)
