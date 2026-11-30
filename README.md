# 🏨 Hotel Reservation Operations Analytics

> MySQL + Excel analysis of hotel booking data — cancellations, revenue & operational efficiency

[![MySQL](https://img.shields.io/badge/MySQL-8.0-blue?logo=mysql)](https://mysql.com)
[![Excel](https://img.shields.io/badge/Excel-Dashboard-217346?logo=microsoft-excel)](https://microsoft.com/excel)

## 📌 Project Overview

Analysed hotel reservation data to surface booking patterns, cancellation drivers, and revenue opportunities — with a focus on data quality and validation before analysis.

## 🔍 Key Insights

| Metric | Finding |
|---|---|
| ❌ Cancellation Rate | 37% overall (City Hotel: 42%) |
| 📅 Peak Bookings | July–August (summer season) |
| 🌍 Top Guest Origin | Portugal, UK, France |
| 💰 Revenue Lost to Cancellations | ~28% of projected revenue |
| ✅ Data Quality Issues Found | 487 nulls cleaned, 12 duplicates removed |

## 🗂️ Structure

```
├── sql/
│   ├── schema.sql               # Table definitions
│   ├── data_quality.sql         # Null checks, duplicate detection
│   └── analysis_queries.sql     # 20 business questions
├── data/
│   └── hotel_bookings.csv       # Raw dataset
├── dashboard/
│   └── Hotel_Dashboard.xlsx     # Excel pivot dashboard
└── reports/
    └── insights.pdf             # Key findings report
```

## 📊 SQL Analysis Highlights

```sql
-- Cancellation rate by hotel type
SELECT hotel, 
       ROUND(SUM(is_canceled)/COUNT(*)*100, 2) AS cancel_rate
FROM hotel_bookings
GROUP BY hotel;
```

## 🛠️ Tech Stack
`MySQL` · `Excel` · `Power Query` · `Pivot Tables`

## 👤 Author
**Abhishek Wagge** — [LinkedIn](https://linkedin.com/in/abhiwagge) · [Portfolio](https://abhiwagge.com)
