# 🏨 Hotel Reservation Operations Analytics
### StayPoint Hospitality | MySQL Business Analytics Project
**Author:** Abhishek Wagge &nbsp;|&nbsp; **Tools:** MySQL 8.0, Excel &nbsp;|&nbsp; **Dataset:** 2024–2026

---

## 📋 Executive Summary

> **3 numbers that matter most from this analysis:**
>
> | KPI | Value | Action |
> |---|---|---|
> | 🚨 Last-minute cancellation rate | **36.9%** (vs 29.5% for 8–30 day bookings) | Require deposit for 0–7 day bookings |
> | 💀 Ghost bookings (no stay record) | **7.1%** of all bookings (200 of 2,800) | Fix reporting — these are invisible in stay-only dashboards |
> | 💰 Suite revenue premium | **2.5× more** than Standard (₹27,477 vs ₹10,781 avg) | Promote Suite upgrades at booking to boost revenue without volume |

---

## 🗂️ Dataset Overview

| Table | Rows | Description |
|---|---|---|
| `hotels` | 25 | Hotel properties across India |
| `guests` | 350 | Guest profiles (Individual & Corporate) |
| `rooms` | 600 | Room inventory (4 types, 25 hotels) |
| `staff` | 70 | Hotel staff (5 departments) |
| `bookings` | 2,800 | Reservation transactions (2024–2026) |
| `stays` | 3,200 | Actual stay outcomes |

```
guests ──┐
         ├──► bookings ──► stays ◄── rooms
hotels ──┘                   │
                             └──► staff
```

---

## 🔧 Sprint 2 — Database Design & Data Quality

### Schema Highlights
- **6 tables** with full foreign key referential integrity (zero orphaned keys)
- **Constraints** on all enum-like columns (`star_rating`, `status`, `is_active`)
- **7 indexes** on all foreign key and filter columns for query performance
- `check_out_date` nullable in schema (good practice) — all rows populated in this dataset

### ⚠️ Data Quality Issues Found & Fixed

| Issue | Detail | Fix |
|---|---|---|
| CRLF line endings | `guests.csv` and `bookings.csv` used Windows `\r\n`; other 4 files used `\n` — caused MySQL to append `\r` to last column of every row | Normalized to LF in `fixed_csv/` |
| Date format mismatch | Same 2 files used `DD-MM-YYYY`; others used `YYYY-MM-DD` | Converted to ISO format |
| NULL vs "None" | `loyalty_tier` stored as literal `"None"` string — not SQL `NULL` | Replaced with `\N` marker |
| Double stays | 600 bookings (21%) have 2 `stays` rows with no distinguishing field | Flagged — queries aggregate at stays grain to avoid double-counting |
| Ghost bookings | 200 bookings (7.1%) have zero stay records | Flagged — use `LEFT JOIN` on stays, not inner join |

---

## 📊 Sprint 3 — Basic Exploration

| Metric | Result |
|---|---|
| Total Guests | **350** |
| Total Bookings | **2,800** |
| Total Stays | **3,200** |
| Distinct Room Types | **4** (Standard, Deluxe, Executive, Suite) |
| Active Staff | **63 of 70** (90% active) |
| Booking Channels | **5** (Website, Mobile App, Travel Agent, Walk-in, Phone) |
| **Total Revenue** | **₹4.58 Crore** |
| Avg Nights per Booking | **3.32 nights** |

---

## 🔍 Sprint 4 — Objective-Based Analysis

### 4.1 Booking Demand

#### Hotels by Revenue vs. Bookings
```
Booking counts: tightly clustered (113–129 per hotel) — demand is spread evenly
Revenue:        highly variable — Mumbai Suites earns 50% MORE than Kolkata Residency
                on nearly the same booking count → driven by room-type mix, not volume
```

#### Booking Channels
| Channel | Bookings | % Share | Avg Value |
|---|---|---|---|
| Website | 984 | 35.1% | ₹15,548 |
| Mobile App | 875 | 31.3% | **₹17,427** ← highest |
| Travel Agent | 405 | 14.5% | ₹16,200 |
| Walk-in | 314 | 11.2% | ₹15,900 |
| Phone | 222 | 7.9% | ₹15,100 |

> **Insight:** Digital channels carry 66% of all bookings. Mobile App commands an 11% value premium over Website — worth investigating (higher room-tier mix? different guest segment?).

#### Room Type Demand
| Room Type | Bookings | Avg Value | Revenue Share |
|---|---|---|---|
| Standard | 1,259 (45%) | ₹10,781 | Highest volume |
| Deluxe | 841 (30%) | ₹18,500 | — |
| Suite | 444 (16%) | **₹27,477** ← 2.5× Standard | — |
| Executive | 256 (9%) | ₹22,000 | — |

> **Insight:** A hotel with fewer bookings but a Suite-heavy mix will out-earn a high-volume Standard property. Revenue strategy = room-type mix, not just occupancy.

#### Year-over-Year Growth
```
2024: 885 bookings  (full year)
2025: 1,048 bookings (full year)  → +18.4% YoY growth
2026: 867 bookings  (Jan–Aug only) → annualised ~1,300 → continued growth
```
> ⚠️ Present 2026 as partial-year — showing it flat vs 2025 would be misleading.

---

### 4.2 Guest Booking Behaviour

#### Individual vs. Corporate
| Segment | Guests | Bookings | Avg Value | Avg Nights | Total Revenue |
|---|---|---|---|---|---|
| Individual | 233 | 1,903 | ₹16,497 | 3.32 | ₹31.4M |
| Corporate | 106 | 897 | ₹16,086 | 3.31 | ₹14.4M |

> **Insight:** Booking value and nights are within 3% — there is **no meaningful behavioral difference** between segments. Revenue gap is a headcount effect only. Don't build differentiated strategy on a gap that isn't there.

#### Loyalty Tier — Does It Track Value?
| Tier | Guests | Avg Booking Value |
|---|---|---|
| Gold | — | ₹16,865 |
| None | — | ₹16,400 |
| Silver | — | ₹16,100 |
| **Platinum** | — | **₹15,632** ← *lowest* |

> 🚨 **Red flag:** Platinum guests have the **lowest** average booking value. At least 4 of the top 10 spenders have `loyalty_tier = None`. The loyalty program is not tracking actual value — fix enrollment before using tier as a segmentation variable.

---

### 4.3 Stay Performance

#### Overall Outcomes
```
✅ Checked-out   : 2,117 (66.2%)
❌ No-show       :   542 (16.9%)
❌ Cancelled     :   480 (15.0%)
⏳ In-progress   :    61  (1.9%)

Combined failure rate: 31.9% — almost 1 in 3 stays never happened
```

#### Problem Rate by Hotel (Top 5)
| Hotel | Total Stays | Problem Rate |
|---|---|---|
| Kochi Palace | — | **39.2%** |
| Indore Plaza | 138 | **38.4%** |
| Ahmedabad Plaza | — | **38.3%** |
| Delhi Retreat | — | **37.7%** |
| Portfolio Avg | 3,200 | **31.9%** |

> **Insight:** Spread is ~9 points (30–39%). These 4 properties deserve root-cause investigation, but no hotel is fundamentally broken relative to the rest.

#### Channel Problem Rates
| Channel | Problem Rate |
|---|---|
| Mobile App | 33.8% |
| Travel Agent | 32.2% |
| Phone | 31.4% |
| Website | 30.9% |
| Walk-in | **29.8%** |

> Only 4-point spread across all channels — essentially flat. No channel is a clear outlier.

---

### 4.4 Staff & Room Performance

#### Department Comparison
| Department | Stays | Avg Rating | Completion % |
|---|---|---|---|
| Front Desk | 980 | 4.29 | **67.9%** |
| Concierge | 664 | 4.02 | 66.0% |
| Maintenance | 223 | 3.89 | 65.9% |
| Housekeeping | 976 | 4.16 | 65.3% |
| Guest Services | 357 | 4.21 | 64.4% |

> 3.5-point range across departments — not meaningful. Department does not drive stay outcomes.

#### Staff Rating vs. Completion Rate
| Rating Band | Completion Rate |
|---|---|
| ★★★ 4.5–5.0 | 68.5% |
| ★★ 4.0–4.49 | 66.0% |
| ★ 3.5–3.99 | 65.0% |
| Below 3.5 | 63.7% |

> Weak but real positive trend (5-point spread). Use as a minor factor in staffing decisions — don't oversell it as a primary driver.

#### Room Utilisation
| Room Type | Total | Used | Utilisation |
|---|---|---|---|
| Standard | 271 | 271 | **100%** |
| Deluxe | 185 | 184 | 99.5% |
| Executive | 52 | 51 | 98.1% |
| Suite | 92 | 90 | 97.8% |

> Excellent utilisation across all types — no dead inventory.

---

### 4.5 Problems & Root Causes

#### 🏆 Strongest Finding: Booking Lead Time

```
0–7 days (last-minute):   36.9% problem rate  ← 7.4 points higher
8–30 days:                29.5% problem rate
```

> **This is the clearest, most actionable pattern in the entire dataset** — a 7.4-point gap, larger than any hotel-, channel-, star-rating- or room-type-level variation found.

#### Null Results (Hypotheses That Didn't Pan Out)
| Hypothesis | Result |
|---|---|
| Star rating predicts problem rate | ❌ 1.3-point spread (3★: 32.6%, 5★: 31.3%) |
| Room type drives cancellations | ❌ 3-point spread — negligible |
| Bigger rooms = more service requests | ❌ 3-person rooms actually lower than 2-person |
| Service requests → longer stays | ❌ No relationship |

> Reporting null results is part of good analysis. The data doesn't support these hypotheses — don't manufacture a story around 1–3 point gaps.

---

## 🚀 Sprint 5 — Advanced Analysis (Window Functions + CTEs)

### A1: Hotel Monthly Revenue Ranking
```sql
-- RANK() OVER (PARTITION BY month ORDER BY revenue DESC)
-- Tracks each hotel's competitive position month by month
```

### A2: Cumulative Revenue (Running Total)
```sql
-- SUM(...) OVER (ORDER BY month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
-- ₹0 → ₹45.8M journey visualised month-by-month
```

### A3: Guest LTV Segmentation (NTILE)
```sql
-- NTILE(4) OVER (ORDER BY lifetime_value DESC) → Platinum/Gold/Silver/Standard
-- Reveals true high-value guests independent of loyalty tier field
```

### A4: Repeat Guest Segmentation
| Segment | Guests | % |
|---|---|---|
| One-time (1 booking) | 17 | 4.9% |
| Occasional (2–5) | — | — |
| Regular (6–10) | — | — |
| Loyal (11+) | — | — |

### A5: RevPAR Proxy (Revenue per Available Room)
```sql
-- Revenue ÷ total_rooms per hotel per room type
-- Separates true revenue efficiency from raw booking volume
```

### A6: Staff Efficiency Score
```sql
-- (stays_handled × completion_rate × staff_rating) → composite score
-- Surfaces staff who combine high volume + quality outcomes
```

### A7: Month-over-Month Growth (LAG)
```sql
-- LAG(bookings) OVER (ORDER BY month) → MoM% change
-- Tracks booking momentum without manual Excel calculations
```

### A8: Ghost Booking Alert by Hotel
```sql
-- Bookings with zero stay records, ranked by hotel
-- Operational alert: 7.1% of bookings are invisible to stay-only dashboards
```

---

## ✅ Final Recommendations

Ranked by **strength of evidence**:

### 🥇 #1 — Deposits for Last-Minute Bookings
**Evidence:** 36.9% problem rate for 0–7 day bookings vs. 29.5% for 8–30 days (7.4-point gap — largest in dataset)
**Action:** Require non-refundable deposit or card hold for bookings made within 7 days of check-in

### 🥈 #2 — Fix the KPI Dashboard (Use LEFT JOIN)
**Evidence:** 7.1% of bookings (200 of 2,800) have zero stay records — invisible in stay-only reports
**Action:** Rebuild any dashboard that queries `stays` alone → use `bookings LEFT JOIN stays`

### 🥉 #3 — Suite Upsell Program
**Evidence:** Suite avg ₹27,477 vs Standard ₹10,781 — 2.5× revenue on the same booking count
**Action:** A/B test Suite upgrade prompts at checkout for Standard/Deluxe bookers

### #4 — Investigate the Loyalty Program
**Evidence:** Platinum guests have *lower* avg booking value than Gold; 4 of top-10 spenders have no tier
**Action:** Audit loyalty enrollment — high-value guests are being left in lower (or no) tiers

### #5 — Root-Cause the Top 4 Problem Hotels
**Evidence:** Kochi Palace (39.2%), Indore Plaza (38.4%), Ahmedabad Plaza (38.3%), Delhi Retreat (37.7%)
**Action:** Operational review — does the problem originate at booking, confirmation, or check-in?

---

## 🛠️ Tech Stack

![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?style=flat-square&logo=mysql&logoColor=white)
![Excel](https://img.shields.io/badge/Excel-Dashboard-217346?style=flat-square&logo=microsoft-excel&logoColor=white)
![SQL](https://img.shields.io/badge/Advanced_SQL-CTEs_Window_Fns-lightgrey?style=flat-square)

**Concepts used:** JOINs (INNER, LEFT, multi-table) · GROUP BY + HAVING · CASE WHEN · Subqueries · CTEs · Window Functions (RANK, LAG, SUM OVER, NTILE) · Date functions · NULL handling · Referential integrity checks

---

*Author: Abhishek Wagge | [LinkedIn](https://linkedin.com/in/abhiwagge) | [Portfolio](https://abhiwagge.com) | abhishekwagge6363@gmail.com*
