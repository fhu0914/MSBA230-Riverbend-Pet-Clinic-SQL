# Riverbend Pet Clinic: SQL Server Database and Reporting

Team project for MSBA 230 (Database Management), University of the Pacific, Fall 2026.

A three-person team designed a relational database for a fictional multi-site pet clinic, built it in SQL Server, loaded realistic sample data, and wrote the queries and a monthly report the clinic managers asked for.

## Business questions answered

- Which appointments are scheduled this week, and who is the main contact for each pet?
- Which pets have never had a completed visit?
- What is monthly revenue by service category?
- Which vets handled the most completed appointments in the last 30 days?
- Which owners have more than one pet, and how much have they been billed?
- Which dogs and cats are overdue for vaccination?
- Which invoices are still unpaid, and by how much?
- What share of past appointments at each clinic were cancelled or no-shows?
- Which pets are registered to more than one owner?
- Price update and data cleanup tasks (Q11 and Q12)

## Files

| File | What it does |
| --- | --- |
| `sql/01_create_tables.sql` | Creates the schema (clinics, vets, owners, pets, appointments, services, prescriptions, invoices, payments) with keys and constraints. Safe to re-run. |
| `sql/02_insert_sample_data.sql` | Loads fictional sample data. Appointment dates are relative to today, so "this week" and "last 30 days" queries always return results. Runs in one transaction. |
| `sql/03_queries.sql` | 12 queries (Q1 to Q12): joins, aggregations, subqueries, `NOT EXISTS`, an `UPDATE` and a safe `DELETE`. |
| `sql/04_monthly_report_script.sql` | Monthly report for one clinic and month: completed appointments and revenue by vet, with input checks and test cases. |

## How to run

1. Create an empty database in SQL Server (for example `RiverbendPetClinic`).
2. Run `01_create_tables.sql`, then `02_insert_sample_data.sql`.
3. Run `03_queries.sql` and `04_monthly_report_script.sql`.

Tested on Microsoft SQL Server (T-SQL) in SSMS.

## My role

I coordinated the three-person team and wrote the Part 3 queries and the monthly report script.

## Notes

- All names, phone numbers and emails in the sample data are fictional.
- AI tools were used as permitted by the course and recorded in the course's AI usage log.

Author: Fangqi (Lilian) Hu
