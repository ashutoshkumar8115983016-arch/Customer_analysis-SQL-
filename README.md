# 📞 Customer Calls & Sales SQL Analytics (PostgreSQL)

> SQL portfolio project analyzing customer sales data and call-center activity — 30 business problems solved using advanced PostgreSQL.

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15+-blue?style=flat-square&logo=postgresql)
![Domain](https://img.shields.io/badge/Domain-CRM%20%7C%20Call%20Analytics%20%7C%20Sales-purple?style=flat-square)
![Queries](https://img.shields.io/badge/Business%20Queries-30-success?style=flat-square)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen?style=flat-square)

---

## 📌 Project Overview

This project analyzes a simulated **CRM + call-center dataset** and solves **30 business problems** across:

- 👥 Customer profiling & segmentation
- 💰 Spending tiers & high-value customers
- 📞 Call-center performance (callers, call results, daily volume)
- 📈 Call volume trends & cumulative jumps
- 🏆 Top customers, top callers, brand-wise leaders
- 🔍 Pattern matching, aggregation, subqueries, window functions

Goal: Demonstrate **strong SQL problem-solving** using `LIKE`, `IN`, `BETWEEN`, `CASE`, subqueries, CTEs, `DENSE_RANK`, `NTILE`, `PERCENT_RANK`, `LAG`, window frames, and `NOT EXISTS`.

---

## 🗃️ Data Model (ER Overview)

All relationships are **one-to-many (parent → child)**:

```text
customers      1 ──< customer_calls     (customer_calls.customer_id)
