# 01 · Data, Database, DBMS & RDBMS

> **Goal of this note:** Understand *where data lives*, *why databases were invented*, and *what RDBMS means*, before writing a single SQL query.

---

## 📑 Contents
1. [Data vs Information](#1-data-vs-information)
2. [Life before databases (File System)](#2-life-before-databases-the-file-system)
3. [What is a Database?](#3-what-is-a-database)
4. [What is a DBMS?](#4-what-is-a-dbms)
5. [Types of databases](#5-types-of-databases)
6. [What is an RDBMS?](#6-what-is-an-rdbms)
7. [DBMS vs RDBMS](#7-dbms-vs-rdbms)
8. [Popular RDBMS software](#8-popular-rdbms-software)
9. [How a request travels (architecture)](#9-how-a-request-travels-architecture)
10. [Interview questions](#10-interview-questions)

---

## 1. Data vs Information

| | Data | Information |
|---|---|---|
| **What** | Raw, unprocessed facts | Processed, meaningful data |
| **Example** | `Asha, 88, 92, 79` | "Asha's average mark is 86.3" |
| **Useful on its own?** | No | Yes, helps decisions |

```
 Raw Data ──► Processing ──► Information ──► Decision
 (88,92,79)    (average)     (avg = 86.3)    (give distinction)
```

**Why this matters:** A database's job is to **store data safely** and make it easy to **turn it into information**.

---

## 2. Life before databases: the File System

Early companies stored data in **paper registers**, then in **computer files** (text files, spreadsheets).

### Problems with file systems

| Problem | What it means | Real example |
|---|---|---|
| **Data redundancy** | Same data stored in many places | Customer address saved in Sales file, Billing file and Delivery file |
| **Data inconsistency** | Copies stop matching | Address changed in Sales file but not in Billing, so the courier goes to the wrong place |
| **Difficult searching** | No fast way to query | Finding all customers from Mysore means reading the whole file |
| **No security** | Anyone with the file sees everything | A clerk can open the salary file |
| **Concurrent access problems** | Two people editing = corruption | Two cashiers update the same balance at the same time and one update is lost |
| **No crash recovery** | Power cut mid-update leaves a half-written file | Bank transfer: money deducted but never credited |
| **Data isolation** | Data scattered in different formats | Excel + text + PDF, can't combine easily |

```
FILE SYSTEM                              DATABASE
┌───────────┐ ┌───────────┐              ┌─────────────────────────────┐
│ Sales.xls │ │Billing.xls│              │            DBMS             │
│ Ravi, Blr │ │ Ravi, Blr │              │   ┌─────────────────────┐   │
└───────────┘ └───────────┘              │   │ Ravi, Blr (ONE copy)│   │
 two copies, may disagree ❌             │   └─────────────────────┘   │
                                         └─────────────────────────────┘
                                          single source of truth ✅
```

**👉 This pain is exactly *why* databases were invented.**

---

## 3. What is a Database?

> A **database** is an **organized collection of related data**, stored so it can be easily accessed, managed and updated.

**Everyday examples**
- Your phone's contact list
- Amazon's products, users and orders
- A bank's accounts and transactions
- IRCTC's trains and bookings

**Why "organized" matters:** Like a library. Books are arranged by category and number, so you find one in seconds instead of searching a heap.

---

## 4. What is a DBMS?

> A **DBMS (Database Management System)** is **software** that lets you create, store, retrieve, update and protect the data in a database.

The database is the **data**. The DBMS is the **manager** of that data. You never touch the files directly; you ask the DBMS.

```
 User / Application ──► DBMS ──► Database (files on disk)
      "give me Ravi's   (the     [ stored data ]
       address"        manager)
```

### What a DBMS does (and why each is needed)

| Function | Why it's needed |
|---|---|
| **Storage management** | Decides how data is physically saved on disk |
| **Retrieval (querying)** | Fast search among millions of records |
| **Security** | Who can read or change what (users, passwords, permissions) |
| **Integrity** | Enforces rules (age can't be negative, no duplicate IDs) |
| **Concurrency control** | Many users at once without conflicts |
| **Backup & recovery** | Restore data after a crash |
| **Transaction management** | All-or-nothing updates (bank transfer) |

### Advantages of using a DBMS
1. Reduced redundancy
2. Data consistency
3. Data sharing between users and apps
4. Security and access control
5. Backup and recovery
6. Enforced standards and rules

### Disadvantages (be honest, interviewers ask this)
- Costly software and hardware (for big systems)
- Complex to design and administer
- Overkill for tiny data (a to-do list doesn't need Oracle)
- Single point of failure if not replicated

---

## 5. Types of databases

| Type | How data is organized | Example | Notes |
|---|---|---|---|
| **Hierarchical** | Tree (parent → child) | IBM IMS | Old; rigid |
| **Network** | Graph with many links | IDMS | Old; complex |
| **Relational (RDBMS)** | **Tables** with relationships | MySQL, PostgreSQL, Oracle | ⭐ Most used; **SQL lives here** |
| **NoSQL: Document** | JSON-like documents | MongoDB | Flexible structure |
| **NoSQL: Key-Value** | key → value | Redis | Very fast, caching |
| **NoSQL: Column-family** | Wide columns | Cassandra | Huge scale |
| **NoSQL: Graph** | Nodes and edges | Neo4j | Social networks |

> 📌 NoSQL doesn't mean "no SQL ever." It means **"Not Only SQL."** Relational and NoSQL are used together in real companies.

---

## 6. What is an RDBMS?

> An **RDBMS (Relational Database Management System)** is a DBMS that stores data in **tables (relations)** and connects those tables through **relationships (keys)**.

### Where did it come from?
- **1970:** *E.F. Codd*, a researcher at IBM, published the paper *"A Relational Model of Data for Large Shared Data Banks."*
- His idea: **store data in simple tables and use mathematics (set theory) to query it.**
- Earlier systems (hierarchical/network) forced programmers to write complex code to navigate data. The relational model made data access **simple, flexible and independent of physical storage.**

### Core idea in one picture

```
 students                              courses
┌────┬───────┬───────────┐            ┌────┬──────────┬────────────┐
│ id │ name  │ city      │            │ id │ title    │ student_id │
├────┼───────┼───────────┤            ├────┼──────────┼────────────┤
│ 1  │ Asha  │ Bangalore │◄───────────│101 │ Python   │ 1          │
│ 2  │ Ravi  │ Mysore    │◄─────┐     │102 │ SQL      │ 2          │
└────┴───────┴───────────┘      └─────│103 │ Java     │ 2          │
                                       └────┴──────────┴────────────┘
        Tables are linked by a common column (key)
```

### Relational model terms

| Formal term | Everyday term |
|---|---|
| Relation | Table |
| Tuple | Row / Record |
| Attribute | Column / Field |
| Domain | Allowed values for a column |
| Degree | Number of columns |
| Cardinality | Number of rows |

### Properties of an RDBMS
- Data in **tables** (rows and columns)
- Each table has a **primary key**
- Tables are **related** via foreign keys
- Supports **SQL**
- Supports **ACID** transactions (covered later)
- Enforces **constraints** (rules)

---

## 7. DBMS vs RDBMS

| Feature | DBMS | RDBMS |
|---|---|---|
| Storage | Files, hierarchical or any form | Tables (rows and columns) |
| Relationships between data | Usually not supported | Yes, via keys |
| Normalization | Not supported | Supported |
| Data volume | Small | Large |
| Users | Usually single-user | Multi-user |
| Security | Low | High |
| ACID | Not always | Yes |
| Distributed DB | Not supported | Supported |
| Examples | XML store, Windows Registry, file-based DBs | MySQL, Oracle, PostgreSQL, SQL Server |

---

## 8. Popular RDBMS software

| Software | Owned by | Known for |
|---|---|---|
| **MySQL** | Oracle Corp | Free, popular for web apps ⭐ (good for beginners) |
| **PostgreSQL** | Open source community | Powerful, advanced features |
| **Oracle Database** | Oracle Corp | Large enterprises, banks |
| **Microsoft SQL Server** | Microsoft | Windows/enterprise |
| **SQLite** | Open source | Tiny, inside mobile apps and browsers |
| **MariaDB** | Community fork of MySQL | MySQL-compatible |

> All of them use SQL. The basics you learn work in all. Only small details (dialects) differ.

---

## 9. How a request travels (architecture)

```
 ┌──────────┐   1. SQL query    ┌────────────┐   2. read/write   ┌───────────┐
 │ Client   │ ────────────────► │   DBMS     │ ────────────────► │  Storage  │
 │ (app /   │                   │  (server)  │                   │  (disk)   │
 │ Workbench│ ◄──────────────── │            │ ◄──────────────── │           │
 └──────────┘   4. result       └────────────┘   3. data         └───────────┘
```

**Example flow:** you click "My Orders" on Flipkart → the app sends a SQL query → the DBMS finds your rows → returns them → the app displays them.

---

## 10. Interview questions

**Q1. What is the difference between data and information?**
Data = raw facts; information = processed data that has meaning.

**Q2. What problems of the file system does a DBMS solve?**
Redundancy, inconsistency, poor searching, weak security, concurrency problems, no crash recovery.

**Q3. Database vs DBMS?**
Database = the stored data. DBMS = the software that manages it.

**Q4. What is an RDBMS?**
A DBMS that stores data in related tables using keys, and is queried with SQL.

**Q5. DBMS vs RDBMS (any 3 differences)?**
RDBMS stores data in tables, supports relationships/keys, supports normalization and multi-user ACID transactions; a basic DBMS may not.

**Q6. Who proposed the relational model?**
E.F. Codd (IBM, 1970).

**Q7. Name 4 RDBMS.**
MySQL, PostgreSQL, Oracle, SQL Server.

**Q8. Is MongoDB an RDBMS?**
No, it is a NoSQL document database.

---

### ✅ Quick self-check
1. Why can a file system show two different addresses for the same customer?
2. In one line, how is a DBMS different from a database?
3. What connects two tables in an RDBMS?

*(Answers: 1. redundancy leads to inconsistency; 2. DBMS = software, database = data; 3. keys, a primary key linked to a foreign key.)*

---
⬅️ Start of series · ➡️ Next: [02 · What is SQL](./02-what-is-sql.md)
