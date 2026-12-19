# CineTrack database

Final project for Database Design and Implementation, Tunghai University, Group 5. Database, models, queries and charts by Tran Dang Minh Dac.

CineTrack is a fictional cinema platform that runs an online streaming service alongside ten physical theaters in ten Taiwanese cities. Members pay a monthly subscription to stream movies online. In November 2026, CineTrack added walk-in ticket sales at its theaters and began offering members one birthday gift per year, redeemable at any theater.

This repository holds the MySQL database that records these activities, its logical and physical models, six SQL queries, and two Python charts built from the query results.

## Repository structure

```
.
├── database/
│   ├── CineTrack_Database.sql                Creates the schema, constraints and sample data
│   └── Validate_audits.sql                   20 data audits that must all return zero
├── models/
│   ├── cine_platform_group5.mwb              Physical model (MySQL Workbench)
│   ├── cine_platform_group5_logical.drawio   Logical model (draw.io)
│   └── exports/                              PNG exports of both models
├── queries/
│   ├── q1_basic.sql
│   ├── q2_basic.sql
│   ├── q3_join.sql
│   ├── q4_join.sql
│   ├── q5_aggregate.sql
│   └── q6_aggregate.sql
├── scripts/
│   ├── q5_revenue_chart.py                   Chart of Q5 (monthly revenue and average receipt)
│   └── q6_paid_visits_chart.py               Chart of Q6 (paid walk-in visits per theater)
└── figures/                                  PNG charts saved by the scripts
```

## Database design

The schema `cine_platform_group5` has 15 tables normalized to 3NF.

| Area | Tables |
| --- | --- |
| Customers and subscriptions | customers, subscription_plans, subscriptions, payments |
| Movie catalog and streaming | movies, genres, movie_genres, watch_sessions, ratings |
| Theaters and tickets | theaters, screens, screenings, walk_in_visits |
| Birthday gifts | birthday_gifts, birthday_gift_redemptions |

The script creates 15 primary keys, 18 foreign keys, 11 unique constraints and 12 CHECK constraints. Each table holds 10 to 20 rows of fictional sample data. Business rules enforced by the schema include:

| Rule | Enforced by |
| --- | --- |
| One email address per customer account | `uq_customers_email` |
| One payment per subscription per billing month | `uq_payment_billing_start` (subscription_id, billing_period_start) |
| A payment is either a subscription payment or a walk-in ticket | `ck_payment_classification` |
| One rating per customer per movie | primary key of `ratings` (customer_id, movie_id) |
| One screen cannot start two shows at the same time | `uq_screening_start` (screen_id, starts_at) |
| One payment per walk-in visit | `uq_walk_in_visits_payment_id` |
| One birthday gift per customer per calendar year | `uq_gift_customer_year` (customer_id, YEAR(redeemed_at)) |

Twelve foreign keys use `ON DELETE RESTRICT`, so subscriptions, payments, tickets, screenings, screens and gift records cannot disappear as a side effect. The other six use `ON DELETE CASCADE` for genre links, ratings and viewing history. All foreign keys use `ON UPDATE CASCADE` except `payments.subscription_id`, which a CHECK constraint uses.

### Logical model

![Logical model](models/exports/logical_model.png)

### Physical model

![Physical model](models/exports/physical_model.png)

## Queries

| No. | Type | Question | Tables |
| --- | --- | --- | --- |
| Q1 | Basic | Which films were released in 2024 or later? | movies |
| Q2 | Basic | Which monthly plans cost less than USD 15? | subscription_plans |
| Q3 | JOIN | Who received a birthday gift in November 2026, and where? | birthday_gift_redemptions, customers, birthday_gifts, theaters |
| Q4 | JOIN | What is showing at each theater on 15 November 2026? | screenings, screens, theaters, movies |
| Q5 | Aggregate | How much revenue was collected each month, and what was the average receipt? | payments |
| Q6 | Aggregate | Which theaters recorded at least 2 paid walk-in visits? | theaters, screens, screenings, walk_in_visits |

## Charts

![Q5 revenue chart](figures/q5_revenue_chart.png)

![Q6 paid visits chart](figures/q6_paid_visits_chart.png)

## How to run

Requirements: MySQL 8.0.16 or later (the script uses CHECK constraints and a functional index) and, for the charts, Python 3.

1. Create the database. On an empty server, open `database/CineTrack_Database.sql` in MySQL Workbench and run the whole script, or use the command line:

   ```bash
   mysql -h <host> -u <user> -p < database/CineTrack_Database.sql
   ```

   Running the script a second time on the same schema fails at the constraint section with a duplicate-constraint error. To rebuild from scratch, remove the two dashes in front of the `DROP SCHEMA` line at the top of the file.

2. Check the sample data. Open `database/Validate_audits.sql` and run it. It returns one table with 20 audits for rules that constraints cannot enforce, such as overlapping screenings or a visit after the show started. Every `violations` value must be 0.

3. Run the queries. Open any file in `queries/` and execute it. If a file has no `USE` line, run `USE cine_platform_group5;` first.

4. Draw the charts.

   ```bash
   python3 -m pip install sqlalchemy pymysql pandas matplotlib
   python3 scripts/q5_revenue_chart.py
   python3 scripts/q6_paid_visits_chart.py
   ```

   Each script asks for the MySQL host, username and password when it starts, and saves its PNG to `figures/`. No connection details are stored in the code. To skip the prompts, set the environment variables `CINE_DB_HOST`, `CINE_DB_USER` and `CINE_DB_PASSWORD` before running.

## Data note

All names, email addresses (`@example.invalid`), theaters and payments in the sample data are fictional.
