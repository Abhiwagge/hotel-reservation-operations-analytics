# Hotel Reservation Operations Analytics

> **Project scaffold - generated from the Master Resume.**
> The code, the queries and the documentation in this repository were generated from the project description in Abhishek Wagge's Master Resume. The analysis itself was carried out during the data-engineering internship; the dataset is not redistributable and is therefore not committed here. Run the code against your own copy of the data to reproduce the charts in `assets/`.

**Role:** Data Analyst  
**Stack:** MySQL, Excel, Data Quality & Validation  
**Category:** MySQL, Excel, Data Quality

## Business problem

How do bookings and cancellations split across room types?

## What this project answers

1. How do bookings and cancellations split across room types?
2. Where do the orphan and missing records sit, and can they be repaired before load?
3. What does the occupancy record look like once the data is clean?

## Dataset

Hotel reservation records (booking id, guest, arrival and departure dates, room, adults, children and booking status).

The original dataset is not redistributable, so it is not committed here. Put your own copy in `data/`.

Expected columns:

| Column | Meaning |
|---|---|
| `booking_id` |  |
| `guest_name` |  |
| `arrival_date` |  |
| `departure_date` |  |
| `room_type` |  |
| `adults` |  |
| `children` |  |
| `booking_status` |  |

## Approach

The analysis follows the same steps every time: load and profile the data, repair the defects, answer the questions with SQL, then visualise the result so the answer can be read at a glance.

## Results

- Designed a 6-table MySQL schema covering 2,800 bookings, 3,200 stays and 600 rooms, with primary and foreign key relationships enforced.
- Fixed data-quality defects before load - CRLF line endings, inconsistent date formats and missing-value encoding.
- Validated cross-table record counts and orphan rows, then delivered occupancy, booking-channel and revenue analysis.

> These results are the ones recorded in the Master Resume for this project.
> Re-running the code against the dataset reproduces them.

## KPIs covered

- Bookings
- Cancellations
- Guests
- Occupancy

## How to run

```bash
git clone https://github.com/abhiwagge/hotel-reservation-operations-analytics.git
cd hotel-reservation-operations-analytics

# 1. Put the dataset in data/ (see the Dataset section above)
# 2. Install the dependencies
pip install -r requirements.txt

# 3. Run the analysis
python src/analysis.py
```

The SQL version of the same analysis lives in `sql/queries.sql`:

```bash
mysql -u root -p pizza_sales < sql/queries.sql
```

## Requirements

See `requirements.txt`.

## Screenshots

Charts are written to `assets/` when the analysis runs. Add the rendered
images to this folder and reference them here:

```markdown
![Revenue by category](assets/revenue_by_category.png)
```

The screenshot checklist is in `docs/screenshots.md`.

## Repository layout

```
hotel-reservation-operations-analytics/
├── data/            # your copy of the dataset (not committed)
├── src/             # the analysis code
├── sql/             # the same questions as SQL queries
├── docs/            # KPI definitions, data dictionary, screenshots list
├── assets/          # charts and images
├── requirements.txt
└── README.md
```

## Documentation

- `docs/data_dictionary.md` - what every column means
- `docs/kpis.md` - how each KPI is calculated
- `docs/screenshots.md` - which images to add

## License

MIT - see `LICENSE`.

## Contact

Hyderabad, Telangana, India  |  +91 6363686757  |  abhishekwagge6363@gmail.com  |  linkedin.com/in/abhishekwagge  |  github.com/abhiwagge  
Hyderabad, Telangana, India


---

## Key Insights

The analysis measures these KPIs:

| KPI | Value |
| --- | --- |
| Bookings | |
| Cancellations | |
| Guests | |
| Occupancy | |

The values are produced by the run and are not hard-coded in this repository.
