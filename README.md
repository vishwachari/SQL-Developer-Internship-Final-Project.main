# 📚 Library Management System – SQL Project

## 📌 Overview

This project involves building a **Library Management Database System** using **MySQL Workbench**.  
The system helps manage **Books, Authors, Members, and Borrowed Books (Loans)**, while also tracking **due dates**, **returns**, and **overdue notifications**.  
Views, triggers, and reports are implemented to automate processes and provide actionable insights.

## 🛠 Tools Used

- **MySQL Workbench** (Database Design & SQL Execution)
- **MySQL Server 8.x**
- **dbdiagram.io** (for ER Diagram)
- **SQL Triggers & Views** for automation and reporting

## 🎯 Objectives

- Design a **normalized** relational schema for library operations
- Implement **many-to-many** relationship between Books & Authors
- Track **borrowed books** and **due dates**
- Automatically update **available copies** on borrow and return
- Identify **overdue books** and generate **notifications**
- Create **views** to support reporting and analytics

## 📦 Deliverables

| File | Description |
|------|-------------|
| `schema_library_mysql.sql` | Creates all tables + constraints |
| `sample_data_library_mysql.sql` | Inserts sample data (Books, Authors, Members, Loans) |
| `views_triggers_queries_library_mysql.sql` | Contains Views, Triggers & Reporting Queries |
| `Library_Management_System_Report_MySQL.pdf` | Final 1–2 page project report |
| `sql-entity` | PDF file for EER Diagram |

## 🗂 Database Schema (Tables)

- **authors**
- **categories**
- **books**
- **book_authors** (Bridge Table for Many-to-Many)
- **members**
- **loans**
- **due_notifications**
- **calendar_days** (Helper table for trend reports)

## 🧠 Key Features

- ✅ **Auto Due-Date Assignment** → 14 days by default  
- ✅ **Stock Management** → available_copies increases/decreases automatically  
- ✅ **Overdue Detection** → status switches to `OVERDUE` when due date passes  
- ✅ **Automated Notifications** → overdue loans recorded in `due_notifications`  
- ✅ **Pre-built Analytical Views**:
  - `v_overdue_loans` – List of overdue books
  - `v_top_books` – Most borrowed books
  - `v_member_current_borrows` – Active borrowed count per member
  - `v_daily_loan_trend` – Borrow activity trend over 30 days

## 📈 Key Reports

| Report | Insight |
|--------|---------|
| **Top Borrowed Books** | Identifies most in-demand books |
| **Overdue Books Report** | Helps the librarian take action |
| **Member Borrowing Patterns** | Shows which members borrow frequently |
| **Category-wise Circulation** | Identifies popular subject areas |

