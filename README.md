# Database Migration — Homework 2 (DDL & DML)

This project contains the full implementation of Homework 2 (DDL/DML) for the database course.
The work includes:

* Creating the initial database schema
* Populating the tables with initial data
* Migrating the schema to the new design
* Updating existing data according to the new requirements

All SQL scripts are written for **PostgreSQL**.

---

## 📦 Structure (Tasks Overview)

### 1. Initial Schema

Three tables are created:

* `orders`
* `products`
* `order_items`

The initial schema follows the assignment’s first part.

---

### 2. Data Population

Initial records are inserted:

* Two orders
* Two products (`p1`, `p2`)
* Order items linking orders with products

---

### 3. Schema Migration

The schema is modified according to the new design:

* Added `p_id` (primary key) to `products`
* Added `product_id`, `price`, `total` to `order_items`
* Removed `product_name`
* Recreated all constraints (PK, FK)
* Migrated all existing data without losing references
* Added `CHECK (total = amount * price)`

---

### 4. Data Update Tasks

The following update tasks are implemented:

1. Rename product **p1 → product1**
2. Remove product **p2** from **order 1** (without using `p_id`)
3. Delete **order 2**
4. Change price of **product1** to **5** and update totals accordingly
5. Add a new order with today’s date and insert a record for buying
   **3 units of product1**, without explicitly using `p_id`

---
## ✔ Result

After running the script, the database matches the final target schema and contains all required updates exactly as specified in the assignment.
