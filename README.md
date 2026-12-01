# Hotel Reservation Operations Analytics - StayPoint Hospitality

A MySQL business-analytics project: a six-table reservation database designed
from an ER diagram, loaded from CSV after real data-quality defects were
fixed, then analysed with objective-based SQL to produce five
evidence-ranked recommendations for hotel operations.

**The business problem.** A 25-property hotel group books **Rs 45,823,178.73**
a year across five channels - but Operations could not answer three
questions: where the bookings actually come from, how often a reservation
turns into a real stay, and which single lever would reduce the failure
rate most. Every KPI was being pulled from `stays` alone, which quietly
hides 7% of bookings that never produced a stay row at all.

**What this repository contains.** The complete, runnable project: the
schema, the import scripts, every analysis query, the delivered dataset, the
ER diagram, and the charts drawn from that data.

---

## Dataset

The delivered reservation system - 6 tables, every foreign key resolving.

| Table | Rows | What it holds |
|---|---:|---|
| `hotels` | 25 | Property, city, star rating, total rooms, opening date |
| `guests` | 350 | Guest, city, guest type, preferred room, loyalty tier |
| `rooms` | 600 | Room, hotel, type, floor, occupancy, nightly price |
| `staff` | 70 | Name, hire date, rating, department, active flag |
| `bookings` | 2,800 | Reservation, hotel, channel, nights booked, amount |
| `stays` | 3,200 | The stay itself: room, staff, dates, outcome, requests |

Referential integrity was verified directly: **zero orphaned foreign keys**,
and the sum of `hotels.total_rooms` matches the `rooms` table exactly (600).

> **Data quality was dealt with before anything was loaded.** The raw
> exports arrived with CRLF line endings, `DD-MM-YYYY` dates mixed with ISO
> dates, and the string `None` standing in for a missing loyalty tier. The
> corrected files in `data/fixed_csv/` are the ones the queries run against;
> `src/verify_dataset.py` re-checks them and reproduces every headline
> number in the report from scratch.

## Approach

The project runs in four sprints, and the reasoning comes before the SQL.

1. **Analytical thinking (planning only).** For each business question,
   decide which tables, joins and grouping logic it needs - before writing
   a single query.
2. **Database design.** The full MySQL schema: six tables, primary and
   foreign keys, check constraints, indexes - plus the import, with the
   data-quality defects caught before they broke the load.
3. **Basic exploration.** Eight foundational queries that establish the
   shape of the dataset: totals, categories, channels, headline revenue.
4. **Objective-based analysis.** Five business objectives - demand, guest
   behaviour, stay performance, staff and room use, and booking problems -
   each answered and then ranked by the strength of the evidence behind it.

### ER diagram

![ER diagram - StayPoint Hospitality reservation system](docs/er-diagram.png)

## Key insights

Each of these comes out of the queries in `sql/`, and each one says what to
do, not only what happened.

1. **Short-lead bookings break 7.5 points more often.** Reservations made
   0-7 days ahead fail at **36.9%**; those made 8-30 days ahead fail at
   **29.5%**. Short-lead is a symptom, not the cause - it is where
   walk-ins and cancellations land. *Action: target pre-arrival
   confirmation for the 0-7 day band first.*
2. **31.9% of stays never happen.** 2,117 checked out, but 542 no-shows and
   480 cancellations. The no-show rate is the single largest recoverable
   revenue pool in the dataset. *Action: a simple pre-arrival reminder for
   the highest-risk bookings, not a blanket discount.*
3. **Digital carries two-thirds of the bookings.** Mobile App 875 and
   Website 984 out of 2,800 - 66% - and those two channels also carry the
   best average booking value. Phone bookings (222) carry the worst.
   *Action: keep pushing traffic to the app rather than to call-centre
   volume.*
4. **Corporate is under-priced, not under-sold.** Corporate guests are 109
   against 241 individual, but they stay longer and carry more total
   revenue per booking. *Action: a corporate rate card, sold on volume, is
   worth more than discounting to individuals.*
5. **The property spread is narrow - about 9 points.** No single hotel is
   an outlier, which means this is a system problem, not a management
   problem. Fixing it at chain level beats chasing individual properties.
   *Action: one chain-wide policy on lead time and confirmation.*

### Charts

Every chart below is drawn from `data/fixed_csv/` by `src/plot_analysis.py`.

**Almost a third of stays never happen**

![Stay outcomes](docs/charts/stay_outcomes.png)

**Short-lead bookings break 7.5 points more often**

![Problem rate by lead time](docs/charts/problem_rate_by_lead_time.png)

**Digital channels carry 66% of bookings**

![Bookings and revenue by channel](docs/charts/booking_channel_revenue.png)

**The revenue gap is headcount, not behaviour**

![Guest segment revenue](docs/charts/guest_segment_revenue.png)

**Monthly booking volume - noisy, no clean seasonal pattern**

![Monthly booking trend](docs/charts/monthly_booking_trend.png)

**Problem rate by property - a modest 9-point spread**

![Problem rate by hotel](docs/charts/problem_rate_by_hotel.png)

## Repository layout

```
.
├── data/fixed_csv/           the six delivered CSV files
├── docs/
│   ├── er-diagram.png        the MySQL Workbench ER diagram
│   ├── analysis-report.md    the full written report
│   └── charts/               six charts drawn from the data
├── sql/
│   ├── 01_schema.sql         database + six tables, keys, constraints
│   ├── 02_load_data.sql      the import
│   ├── 03_exploration.sql    sprint 3 - the eight foundational queries
│   ├── 04_booking_demand.sql      objective 4.1
│   ├── 05_guest_behaviour.sql     objective 4.2
│   ├── 06_stay_performance.sql    objective 4.3
│   ├── 07_staff_and_room_performance.sql   objective 4.4
│   ├── 08_booking_problems.sql    objective 4.5
│   └── hotel_reservation_analytics.sql   the whole script in one file
└── src/
    ├── verify_dataset.py     re-checks the data and reproduces the report
    └── plot_analysis.py      draws the six charts
```

## How to run

### The SQL

```bash
# 1. schema - creates the database and the six tables
mysql -u root -p < sql/01_schema.sql

# 2. import - reads the CSVs from data/fixed_csv/
#    (LOCAL INFILE needs the flag enabled)
mysql --local-infile=1 -u root -p < sql/02_load_data.sql

# 3. exploration, then each objective in turn
mysql -u root -p < sql/03_exploration.sql
mysql -u root -p < sql/04_booking_demand.sql
mysql -u root -p < sql/05_guest_behaviour.sql
mysql -u root -p < sql/06_stay_performance.sql
mysql -u root -p < sql/07_staff_and_room_performance.sql
mysql -u root -p < sql/08_booking_problems.sql
```

### The checks and the charts

```bash
# reproduces every headline figure in the report from the CSVs
python src/verify_dataset.py

# redraws the six charts into docs/charts/
pip install numpy matplotlib
python src/plot_analysis.py
```

`verify_dataset.py` exits non-zero if any check fails, so it works as a
pre-commit gate as well as a report.

## Requirements

- **MySQL 8.0 or newer** - the schema uses `CHECK` constraints and
  `DECIMAL(12,2)` money columns.
- **Python 3.9 or newer** for the two helper scripts.
- **`numpy` and `matplotlib`** for the charts only. Both scripts use the
  standard library otherwise - `verify_dataset.py` needs nothing extra, and
  it reads the CSVs with `csv`, not `pandas`, so it runs anywhere.

## Licence

MIT - see [LICENSE](LICENSE).

## Notes on the helper scripts

`src/verify_dataset.py` and `src/plot_analysis.py` were written to go with
this project: the first to make the report's figures reproducible rather than
merely stated, the second to draw the charts straight from the delivered
CSVs. The SQL, the schema, the dataset and the analysis are the project
itself.
