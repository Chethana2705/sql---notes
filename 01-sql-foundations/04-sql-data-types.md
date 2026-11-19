# 04 · SQL Data Types

> **Goal of this note:** Learn what a data type is, why every column needs one, and how to pick the right one (MySQL-style syntax).
> This note uses **pictures instead of big tables**, so look at each image first, then read the short explanation under it.

---

## 📑 Contents
1. [What is a data type & why it exists](#1-what-is-a-data-type--why-it-exists)
2. [The big picture](#2-the-big-picture)
3. [Numeric types](#3-numeric-types)
4. [Text types](#4-text-types)
5. [Date & time types](#5-date--time-types)
6. [Boolean, ENUM, JSON, BLOB](#6-boolean-enum-json-blob)
7. [NULL](#7-null-the-no-value-value)
8. [How to choose the right type](#8-how-to-choose-the-right-type)
9. [Common mistakes](#9-common-mistakes)
10. [Interview questions](#10-interview-questions)

---

## 1. What is a data type & why it exists

> A **data type** tells the database **what kind of value** a column can store.

```sql
CREATE TABLE students (
    student_id INT,            -- whole number
    name       VARCHAR(50),    -- text, up to 50 characters
    marks      DECIMAL(5,2),   -- number with decimals, like 88.50
    dob        DATE            -- a calendar date
);
```

### Why is it necessary? (5 reasons)

1. **Saves memory.** A small number should not take a big box.
2. **Rejects wrong data.** Text like `'abc'` cannot go into an `INT` column.
3. **Allows correct operations.** You can add numbers, subtract dates, but not "add" two names.
4. **Sorts correctly.** As numbers: 2, 9, 10, 100. As text: '10', '100', '2', '9' (text is compared one character at a time).
5. **Faster searching.** Compact, fixed types are quicker to index and search.

---

## 2. The big picture

![All SQL data types in one picture](./images/types-overview.png)

Four families:
- **Numeric:** numbers
- **Text:** words and sentences
- **Date & Time:** calendar and clock values
- **Other:** yes/no, fixed lists, JSON, files

Every column picks exactly **one** type.

---

## 3. Numeric types

### 3.1 Integers (whole numbers, no decimal point)

![Integer types and their sizes](./images/integer-types.png)

**How to read the picture:** a longer bar means more memory used, but a bigger number it can hold.

- Use **INT** for most things (IDs, quantity). It is the green one.
- Use **TINYINT** for tiny values like age.
- Use **BIGINT** only when numbers can pass about 2 billion.

**SIGNED vs UNSIGNED**
- *Signed* (default): allows negative and positive numbers.
- *Unsigned*: no negatives, so the positive range doubles.

```sql
age   TINYINT UNSIGNED     -- 0 to 255, perfect for age
price INT UNSIGNED         -- never negative
```

**Overflow:** a value too big for the type is rejected.
```sql
INSERT INTO t (age) VALUES (300);   -- age is TINYINT UNSIGNED (max 255)
-- Error: Out of range value
```

### 3.2 DECIMAL(p, s): exact decimals ⭐

![How DECIMAL(7,2) works](./images/decimal.png)

- **p** (precision) = total digits
- **s** (scale) = digits after the decimal point

Use it for **money, marks, percentages**, anything that must be exact.

### 3.3 FLOAT / DOUBLE: approximate decimals

![DECIMAL vs FLOAT](./images/decimal-vs-float.png)

FLOAT and DOUBLE store **approximate** values, so tiny errors can appear. Never store money in FLOAT, because the errors add up over millions of transactions.

- `FLOAT` uses 4 bytes (about 7 digits of accuracy).
- `DOUBLE` uses 8 bytes (about 15 digits of accuracy).

---

## 4. Text types

![CHAR vs VARCHAR](./images/char-vs-varchar.png)

**CHAR(n)**: fixed length
- Always uses all **n** slots, and shorter words are padded with spaces.
- n can be 0 to 255.
- Use for values with the **same length every time**: PIN code `'560001'`, state code `'KA'`, country code `'IN'`.

**VARCHAR(n)**: variable length ⭐
- Stores only the letters you give, plus a small length marker.
- n can go up to 65,535 (limited by the row size in MySQL).
- Use for **names, emails, addresses**.

**TEXT**: very long text (blog posts, descriptions, comments)
- `TEXT` holds about 64 KB, `MEDIUMTEXT` about 16 MB, `LONGTEXT` about 4 GB.
- Use VARCHAR when the length is reasonable. TEXT is harder to index.

**Quotes:** text always goes in **single quotes**.
```sql
SELECT * FROM students WHERE name = 'Asha';      -- correct
INSERT INTO books VALUES ('Ravi''s book');       -- double the apostrophe
```

---

## 5. Date & time types

![Date and time types](./images/date-time-types.png)

```sql
CREATE TABLE orders (
    order_id   INT PRIMARY KEY AUTO_INCREMENT,
    order_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO orders (order_date) VALUES ('2026-11-19');
SELECT NOW();       -- current date and time
SELECT CURDATE();   -- current date
```

**DATETIME vs TIMESTAMP** (popular interview question)
- **DATETIME** stores the value exactly as you give it, for years 1000 to 9999.
- **TIMESTAMP** converts to UTC and back, and works only for 1970 to 2038. It is best for "created_at" and "updated_at" logs.

> Always write dates as `YYYY-MM-DD`. The format `03-04-2026` could mean March 4 or April 3.

**Why not store dates as text?** Real date types let you do date maths (`DATEDIFF`), sort by time correctly, and reject impossible dates like `2026-02-30`.

---

## 6. Boolean, ENUM, JSON, BLOB

**BOOLEAN**: true or false. MySQL stores it as `TINYINT(1)`: 0 = false, 1 = true.
```sql
is_active BOOLEAN DEFAULT TRUE
```

**ENUM**: only values from a fixed list are allowed.
```sql
status ENUM('pending', 'shipped', 'delivered')
-- inserting 'cancelled' gives an error
```

**JSON**: stores flexible, structured data.
```sql
preferences JSON      -- {"theme": "dark", "lang": "en"}
```

**BLOB**: raw bytes (images, files). It is usually better to keep files in storage and save only the **path or URL** in the database.

---

## 7. NULL: the "no value" value

- `NULL` means **unknown or missing**.
- It is **not** `0` and **not** an empty string `''`.
- Any type can hold NULL, unless the column is `NOT NULL`.

```sql
SELECT * FROM students WHERE phone IS NULL;    -- correct
SELECT * FROM students WHERE phone = NULL;     -- never matches anything
SELECT 5 + NULL;                               -- result is NULL
```

NULL gets its own topic later.

---

## 8. How to choose the right type

![Flowchart for choosing a data type](./images/choose-a-type.png)

### Real column examples

- `student_id` → `INT UNSIGNED AUTO_INCREMENT`
- `age` → `TINYINT UNSIGNED`
- `name` → `VARCHAR(50)`
- `email` → `VARCHAR(100)`
- `phone` → `VARCHAR(15)` (you never do maths on it, and it can start with 0 or +91)
- `pincode` → `CHAR(6)`
- `price` → `DECIMAL(10,2)`
- `dob` → `DATE`
- `created_at` → `TIMESTAMP`
- `is_active` → `BOOLEAN`

---

## 9. Common mistakes

1. **Phone number as INT.** Leading 0 is lost, `+91` cannot be stored, and `9845012345` is bigger than the INT limit. Use `VARCHAR(15)`.
2. **Money as FLOAT.** Rounding errors. Use `DECIMAL(10,2)`.
3. **Dates as VARCHAR.** No date maths and wrong sorting. Use `DATE`.
4. **VARCHAR(255) everywhere.** Wastes space and weakens validation. Size it to the real need.
5. **BIGINT "to be safe".** 8 bytes for every value across millions of rows. Pick by realistic range.
6. **PIN code as INT.** `012345` becomes `12345`. Use `CHAR(6)`.
7. **A list inside one cell** ("Python, Java"). Use a separate table instead.

---

## 10. Interview questions

**Q1. What is a data type and why is it needed?**
It defines what kind of value a column holds. It is needed for memory saving, validation, correct operations, sorting, and speed.

**Q2. CHAR vs VARCHAR?**
CHAR is fixed length and padded. VARCHAR is variable length and stores only what is used.

**Q3. FLOAT vs DECIMAL?**
FLOAT is approximate and fast. DECIMAL is exact, so use it for money.

**Q4. What does DECIMAL(10,2) mean?**
10 digits in total, 2 after the decimal point. The maximum is 99,999,999.99.

**Q5. DATETIME vs TIMESTAMP?**
DATETIME stores the value as is, for years 1000 to 9999. TIMESTAMP converts to UTC, covers 1970 to 2038, and uses less space.

**Q6. Why store phone numbers as VARCHAR and not INT?**
You do not do maths on them, leading zeros and `+` must be kept, and the value can exceed the INT range.

**Q7. What is the range of TINYINT?**
-128 to 127 signed, and 0 to 255 unsigned.

**Q8. What is NULL? Is it the same as 0 or an empty string?**
No. NULL means the value is unknown or missing.

**Q9. What does UNSIGNED do?**
It disallows negative numbers, so the positive range doubles.

**Q10. When would you use TEXT instead of VARCHAR?**
For very long content, such as articles and descriptions.

---

### ✅ Quick self-check
1. Best data type for `price` and for `pincode`?
2. Why is `'10' < '2'` true when numbers are stored as text?
3. What happens when you insert 300 into a `TINYINT UNSIGNED` column?

*(Answers: 1. `DECIMAL(10,2)` and `CHAR(6)`. 2. Text is compared one character at a time, and `'1'` is less than `'2'`. 3. Error: out of range.)*

---
⬅️ Previous: [03 · Tables, Rows, Columns & Keys](./03-tables-rows-columns-keys.md) · ➡️ Next: [05 · SQL Command Categories](../02-sql-commands/05-sql-command-categories.md)
