# SQL Practice — Microsoft AdventureWorks

A collection of **SQL (T-SQL / SQL Server)** practice exercises completed while learning SQL and data analysis using Microsoft's official sample databases (**AdventureWorks** & **AdventureWorksDW**).

---

## 📁 Repository Structure

| File | Main Topics | Databases Used |
| :--- | :--- | :--- |
| [AdventureWorksDW_diagram.pdf](./AdventureWorksDW_diagram.pdf) | Entity Relationship Diagram (ERD) for AdventureWorksDW | — |
| [Lecture 1.sql](./Lecture%201.sql) | Basic queries, `JOIN`, `GROUP BY`, CTEs, Window Functions & YoY growth | `AdventureWorksFull`, `AdventureWorksDW2019`, `AdventureWorksDW2020` |
| [Lecture 2.sql](./Lecture%202.sql) | Subqueries, Window Functions (`AVG`, `LAG`, `DENSE_RANK`), Self-Join & Recursive CTE | `AdventureWorksDW2020` |
| [Lecture 3.sql](./Lecture%203.sql) | `GROUPING SETS`, `ROLLUP`, `PIVOT` / `UNPIVOT`, Temp Tables & `INTERSECT` | `AdventureWorksDW2020` |
| [Lecture 4 Cohort case.sql](./Lecture%204%20Cohort%20case.sql) | Customer Retention Cohort Analysis & `LEAD` | `AdventureWorksDW2020`, `AdventureWorksFull` |
| [Lecture 5 RFM analysis.sql](./Lecture%205%20RFM%20analysis.sql) | RFM Customer Segmentation (`NTILE`) & End-of-Month Inventory | `AdventureWorksDW2019`, `AdventureWorksDW2020` |

---

## 🛠️ Tools & Sample Databases

- **DBMS:** Microsoft SQL Server (T-SQL)
- **Recommended Clients:** SQL Server Management Studio (SSMS) or Azure Data Studio
- **Microsoft Sample Databases:**
  - `AdventureWorksFull` (OLTP)
  - `AdventureWorksDW2019` / `AdventureWorksDW2020` (Data Warehouse)
- **Official Microsoft Download Link:**  
  https://learn.microsoft.com/en-us/sql/samples/adventureworks-install-configure

---

## 🚀 How to Run

1. Download and restore the `.bak` sample databases from Microsoft's official documentation link above into your SQL Server instance.
2. Open any `.sql` file in SSMS or Azure Data Studio.
3. Verify the database name in the `USE ...` statement at the top of each query matches your restored database name, then highlight the query block and press **Execute (`F5`)**.
