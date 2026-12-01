# Hotel Reservation Operations Analytics — Project Deliverable
**StayPoint Hospitality | MySQL Business Analytics Project**

This report covers all four sprints: ER-diagram reasoning (no SQL), database design, Sprint 3 basic exploration, and Sprint 4 objective-based analysis. Every number below was produced by actually running the queries in `hotel_reservation_analytics.sql` against the provided CSV data (not estimated), so the results and the SQL file are internally consistent. Row counts match the project documentation exactly: guests 350, hotels 25, rooms 600, bookings 2,800, stays 3,200, staff 70.

---

## Sprint 1.4 — Analytical Thinking from the ER Diagram

*(Planning only — no SQL, as instructed.)*

**1. Guests who made multiple bookings**
Tables: `bookings` (guest_id, booking_id), `guests` (guest_id, guest_name). `guests.guest_id` → `bookings.guest_id` is one-to-many. Logic: group `bookings` by `guest_id`, count the rows per guest, keep groups with a count greater than one, then join back to `guests` to attach readable names.

**2. Stays checked in but later marked no-show or cancelled**
Tables: `stays` only (`status`, `check_in_date`, `check_out_date`, `nights_stayed`). This is the one place the ER diagram's naming is slightly misleading: `status` is the *final* outcome of the stay, not a running state, so a "No-show" or "Cancelled" row already tells you the check-in never actually happened — check it by looking at whether `nights_stayed` and `check_out_date` are effectively empty for those statuses. Logic: filter `stays` where `status IN ('No-show','Cancelled')` and inspect `check_in_date` vs. `nights_stayed`/`check_out_date` to confirm no real occupancy occurred.

**3. Individual vs. Corporate guests on booking activity**
Tables: `guests` (guest_type), `bookings` (booking_id, nights_booked, total_amount), joined on `guest_id`. Logic: group `bookings` by `guests.guest_type` and compare counts, average nights, and average/total spend between the two groups.

**4. Booking channels vs. nights stayed and spend**
Table: `bookings` alone (`booking_channel`, `nights_booked`, `total_amount`) — no join required, since both the channel and the transaction facts live on the same row. Logic: group by `booking_channel` and aggregate nights and amount.

**5. Staff who handled stays and their ratings**
Tables: `staff` (staff_id, staff_name, rating), `stays` (staff_id, stay_id), joined on `staff_id`. Logic: group `stays` by `staff_id`, count stays handled, and bring in `rating` from `staff` to see if workload and rating move together.

**6. Room type vs. stay duration**
Tables: `rooms` (room_id, room_type), `stays` (room_id, nights_stayed, stay_duration_hrs), joined on `room_id`. Logic: group by `room_type` and average `nights_stayed`/`stay_duration_hrs`.

**7. Booking performance across hotels**
Tables: `hotels` (hotel_id, hotel_name), `bookings` (hotel_id, booking_id, total_amount, nights_booked), joined on `hotel_id`. Logic: group by hotel and compare booking counts and revenue.

**8. Room capacity vs. service requests**
Tables: `rooms` (room_id, max_occupancy), `stays` (room_id, service_requests), joined on `room_id`. Logic: bucket rooms by `max_occupancy`, then average `service_requests` per bucket.

**9. Stay outcomes across booking channels**
Tables: `bookings` (booking_id, booking_channel), `stays` (booking_id, status), joined on `booking_id`. Logic: group `stays` by `bookings.booking_channel` and break down the four status values as a percentage of each channel's stays.

**10. Connecting a guest to their bookings and stays**
Chain: `guests.guest_id` → `bookings.guest_id` → `stays.booking_id`. This is a two-hop join: `guests` to `bookings` on `guest_id`, then `bookings` to `stays` on `booking_id`. This is the only way to see, for one guest, every booking they made and what actually happened operationally (room, staff, status) for each one.

---

## Sprint 2 — Database Setup

The full schema (`CREATE DATABASE`, six `CREATE TABLE` statements with primary keys, foreign keys, and constraints) and the `LOAD DATA INFILE` import statements are in **`hotel_reservation_analytics.sql`**. Design and data-quality notes worth flagging rather than glossing over:

- **Two of the six source files had a genuine defect that breaks a straightforward import.** `guests.csv` and `bookings.csv` were saved with Windows-style CRLF line endings, while the other four files (`hotels.csv`, `rooms.csv`, `staff.csv`, `stays.csv`) use plain LF. MySQL's `LOAD DATA INFILE` splits rows on `\n` by default, so on those two files the leftover `\r` gets glued onto the **last column of every row** — `account_since` in guests.csv becomes `05-12-2017\r`, and `total_amount` in bookings.csv becomes `10659.2\r`. Combined with those same two files using `DD-MM-YYYY` dates instead of the `YYYY-MM-DD` every other file uses, this is what actually throws an import error (either a date-parse failure or, under MySQL's default strict SQL mode, a rejected row). I verified this at the byte level rather than assuming it — see the corrected `fixed_csv/` folder delivered alongside this report, where all six files now use consistent LF endings and ISO dates so no `STR_TO_DATE`/`NULLIF` workaround is needed at load time.
- **`loyalty_tier` is nullable, not `NOT NULL`.** 148 of 350 guests have no loyalty tier. In the original CSV this was stored as the literal text `"None"` (not a blank field), which pandas' default parser happens to read as missing — but a plain SQL import would have loaded it as the four-character string `"None"`, not a real `NULL`. The corrected CSV replaces it with the `\N` marker `LOAD DATA INFILE` recognizes as true SQL `NULL`.
- **`check_out_date` is populated for every stay, including No-show, Cancelled, and In-progress ones** — I initially assumed it would be left blank for stays that never happened and stated that in an earlier draft of this analysis; that was wrong, and I'm correcting it here rather than leaving it uncorrected. For No-show/Cancelled rows, `check_out_date` simply equals `check_in_date` with `nights_stayed = 0`, which is how the source system flags "never actually occupied" rather than using a null checkout date. The column is still left nullable in the schema as a matter of good practice, but no row in the current dataset actually uses that flexibility.

Referential integrity was checked directly (not assumed): every `guest_id`, `hotel_id`, `room_id`, and `staff_id` referenced by a child table exists in its parent table — zero orphaned foreign keys. `SUM(hotels.total_rooms)` also equals exactly 600, matching the `rooms` table row count, so the room inventory numbers are internally consistent.

One structural quirk worth noting for whoever owns this data model: **600 of the 2,800 bookings (21%) have two rows in `stays`**, and **200 bookings (7%) have zero stays**. A booking normally maps to one stay; two stays per booking could represent a modified/re-issued stay, but as delivered there's no field distinguishing "original" from "amended," so any analysis (including this one) that treats `stays` as one-row-per-booking will double-count those 600 bookings. All queries below aggregate through `stays` directly rather than assuming a 1:1 relationship, but if this database is going into production, that ambiguity needs a business answer, not an analyst's guess.

---

## Sprint 3 — Basic Analysis / Data Exploration

| # | Question | Result |
|---|---|---|
| 1 | Total guests | **350** |
| 2 | Total bookings | **2,800** |
| 3 | Total stays | **3,200** |
| 4 | Distinct room types | **Deluxe, Executive, Standard, Suite** |
| 5 | Active staff members | **63** of 70 (7 inactive) |
| 6 | Distinct booking channels | **Mobile App, Phone, Travel Agent, Walk-in, Website** |
| 7 | Total booking amount | **₹45,823,178.73** |
| 8 | Average nights booked per booking | **3.32 nights** |

SQL for all eight queries is in the script under `SPRINT 3`.

---

## Sprint 4 — Objective-Based Analysis

### 4.1 Understand Booking Demand
**Objective:** where and how bookings are being generated.

**Q1 — Which hotels generate the most bookings and revenue?**
Top 5 by booking count: Kolkata Residency (129 bookings, ₹15.4L), Mumbai Suites (128, ₹23.2L), Goa Grand (122, ₹17.4L), Kochi Retreat (122, ₹18.1L), Indore Plaza (119, ₹17.0L).
*Insight:* Booking counts across the top 10 hotels are tightly clustered (113–129), so demand is spread fairly evenly across the portfolio rather than concentrated in one or two flagship properties — but booking count and revenue don't move together (Mumbai Suites earns 50% more revenue than Kolkata Residency on almost the same booking count), which points to Q3 below.

**Q2 — How do booking channels compare?**
Website (984 bookings) and Mobile App (875) dominate volume; Travel Agent (405), Walk-in (314), and Phone (222) trail well behind. But Mobile App has the highest average booking value (₹17,427) versus Website's ₹15,548 — an 11% gap.
*Insight:* Digital channels already carry ~66% of all bookings. Mobile App converts a slightly higher-value booking on average; that's worth a follow-up on *why* (higher-tier room mix? different guest segment?) before assuming the channel itself drives value.

**Q3 — Demand by room type requested**
Standard is requested most often (1,259 bookings, 45%) but Suite carries the highest average ticket (₹27,477 vs. Standard's ₹10,781 — a 2.5x difference). Deluxe (841 bookings) and Executive (256) sit in between.
*Insight:* This answers the Q1 puzzle above — hotel revenue depends heavily on room-type mix, not just booking count. A hotel with fewer bookings but a Suite-heavy mix will out-earn a higher-volume Standard-heavy hotel.

**Q4/Q5 — Trend over time**
Bookings grew from 885 (2024, full year) to 1,048 (2025, full year) to 867 (2026, partial — data ends August). Annualizing 2026 (867 ÷ 8 months × 12 ≈ 1,300) suggests continued growth rather than a slowdown. Month-to-month volume is noisy (51–153 bookings/month) with no obvious seasonal pattern in this data.
*Insight:* Report the 2026 figure as partial-year, not as a year-over-year decline — presenting it flat against a full 2025 would be a misleading comparison.

---

### 4.2 Understand Guest Booking Behaviour
**Objective:** how guests use the reservation service.

**Q1 — Bookings-per-guest distribution**
Ranges from 1 booking (17 guests) up to double digits; a full breakdown of all 38 distinct counts is in the SQL output. The bulk of guests fall between 2 and 9 bookings, with a long tail of a few very frequent bookers.

**Q2 — Top spenders**
The #1 guest, a Corporate account ("Gwendolyn Klein," Gold tier), made **64 bookings totaling ₹1,196,046** — more than double the #3 guest's spend, and 3.5x more bookings than most guests in the top 10. The top 10 list is a mix of Corporate and Individual guests; several top-10 Individual guests have **no loyalty tier at all** despite outspending Gold/Platinum members.
*Insight:* Loyalty tier is not reliably tracking actual value. At least 4 of the top 10 spenders by revenue have `loyalty_tier = None` — either the loyalty program has a real enrollment gap among high-value guests, or the tier field isn't being kept in sync with actual spend. Either way, it's a program integrity issue, not just a data quirk.

**Q3 — Individual vs. Corporate**
Individual guests: 233 guests, 1,903 bookings, avg ₹16,497/booking, avg 3.32 nights, ₹31.4M total revenue.
Corporate guests: 106 guests, 897 bookings, avg ₹16,086/booking, avg 3.31 nights, ₹14.4M total revenue.
*Insight:* Average booking value and nights are almost identical between the two segments (within 3%) — Corporate guests book less often per capita (8.5 bookings/guest vs. 8.2 for Individual, essentially a tie) but Individual guests generate more than double the total revenue simply because there are more than twice as many of them. There is no strong behavioral difference between the segments in this data; don't build a strategy on a distinction that isn't actually there.

**Q4/Q5 — Geography and loyalty tier**
Guest home city and booking volume roughly track each other (Jaipur, Bengaluru, and Ahmedabad lead with ~290–300 bookings each), with average booking value varying by about ±20% across cities (Goa highest at ₹19,639, Delhi lowest at ₹14,900) — not a dramatic spread. Loyalty tier also shows only a narrow band: Gold ₹16,865 average vs. Platinum's ₹15,632 — Platinum guests, counter to what a typical loyalty-tier design would predict, do **not** have the highest average booking value.
*Insight:* Neither geography nor loyalty tier is a strong lever here — the differences are single-digit-to-low-double-digit percentages, well within what you'd expect from a top-tier program not consistently correlating with the highest spenders (consistent with the Q2 finding above).

---

### 4.3 Evaluate Stay Performance
**Objective:** how well stays are being completed.

**Q1 — Overall outcome breakdown**
Checked-out 66.2% (2,117), No-show 16.9% (542), Cancelled 15.0% (480), In-progress 1.9% (61).
*Insight:* Combined, **almost 32% of all stays never resulted in an actual visit** (No-show + Cancelled). That is a large number to treat as background noise — it's the single biggest performance signal in this dataset, larger than any hotel-, channel-, or room-type-level variation found below.

**Q2 — Hotel-level problem rates**
Highest: Kochi Palace (39.2%), Indore Plaza (38.4%), Ahmedabad Plaza (38.3%), Delhi Retreat (37.7%). Lowest of the reported set still sits around 30%.
*Insight:* Be honest about the size of this spread: it's roughly 30–39%, a ~9-point range on a metric with a portfolio-wide baseline near 32%. That's a real but modest gap — worth an operational look at the worst 3–4 properties, but not evidence of one hotel being fundamentally broken relative to the rest.

**Q3 — Duration/service-requests by status**
Cancelled and No-show stays show 0 for nights stayed, duration, and service requests by construction (no stay occurred). Checked-out stays average 3.29 nights, 81.0 hours, 1.08 service requests; In-progress stays (still open) average 2.34 nights and 0.62 requests so far.

**Q4 — Channel-level problem rates**
Mobile App 33.8%, Travel Agent 32.2%, Phone 31.4%, Website 30.9%, Walk-in 29.8%.
*Insight:* This is a 4-point spread across all five channels — essentially flat. Mobile App bookings are both the highest-value channel (Q4.1) and the highest-problem channel, which is worth investigating together, but the gap itself is not large enough to call any channel a clear outlier.

**Q5 — Trend over time**
Monthly completion rate fluctuates between roughly 57% and 76% with no consistent upward or downward trend across the 32-month window.
*Insight:* The ~32% problem rate is stable, not worsening — useful to know before recommending a "fix the trend" intervention that isn't needed; the issue is a steady-state rate, not a developing crisis.

---

### 4.4 Understand Staff and Room Performance
**Objective:** how hotel resources are being utilized.

**Q1 — Top staff by stays handled**
Led by Anthony Humphrey (Housekeeping, 59 stays, rating 3.94), Philip Cannon and Jeffrey Chavez (Front Desk, 57 each, ratings 4.82 and 4.13).
*Insight:* Workload volume and rating don't move together at the individual level — the busiest staff member has a below-average rating (3.94) while a similarly busy colleague has a 4.82.

**Q2 — Department comparison**
Front Desk: 980 stays, avg rating 4.29, 67.9% completion. Concierge: 664 stays, 4.02 rating, 66.0%. Maintenance: 223 stays, 3.89, 65.9%. Housekeeping: 976 stays, 4.16, 65.3%. Guest Services: 357 stays, 4.21, 64.4%.
*Insight:* Completion rate across departments spans only 64.4%–67.9%, a 3.5-point range — not meaningful separation. Department does not appear to drive stay outcomes in this data.

**Q3 — Staff rating band vs. completion rate**
Below 3.5: 63.7% completion. 3.5–3.99: 65.0%. 4.0–4.49: 66.0%. 4.5–5.0: 68.5%.
*Insight:* This is the honest answer to "does a higher-rated staff member get better outcomes": there is a small, monotonic upward trend (63.7% → 68.5%, a ~5-point spread) as rating increases, but it's a weak relationship, not a strong one. I would not use staff rating alone to predict or explain stay outcomes — it's directionally consistent but far from a driving factor.

**Q4 — Room type usage**
Standard: 1,440 stays, avg 2.21 nights, 0.71 service requests, ₹3,257/night. Deluxe: 1,018 stays, 2.25 nights, 0.71 requests, ₹4,774/night. Suite: 464 stays, 2.18 nights, 0.84 requests, ₹8,862/night. Executive: 278 stays, 2.26 nights, 0.71 requests, ₹6,992/night.
*Insight:* Average nights stayed is essentially flat across all four room types (2.18–2.26) — room type does not predict length of stay in this data. Suite guests do generate somewhat more service requests (0.84 vs. ~0.71 elsewhere), consistent with higher-spend guests expecting more attention, but the gap is small.

**Q5 — Room capacity vs. service requests**
2-person rooms: 1.07 avg requests. 3-person: 1.03. 4-person: 1.20.
*Insight:* There is **no clear, consistent relationship** between room capacity and service requests — 3-person rooms are actually slightly lower than 2-person, and 4-person is only marginally higher. If the Operations team's hypothesis was "bigger rooms/more occupants means more service demand," this data does not support that; don't act on it as if it does.

**Q6 — Room utilization**
Deluxe: 184 of 185 rooms used at least once. Executive: 51 of 52. Standard: 271 of 271 (100%). Suite: 90 of 92.
*Insight:* Utilization is excellent across the board (98–100%) — there is no meaningful pool of "dead" room inventory to flag here.

---

### 4.5 Identify Booking and Stay Problems
**Objective:** why some bookings require extra effort or fail to complete.

**Q1 — Bookings with no stay record at all**
200 of 2,800 bookings (7.1%) have zero rows in `stays` — meaning even a No-show or Cancelled record was never created for them. Combined with the 32% cancel/no-show rate *within* stays that were created, the true failure rate across all bookings is higher than the stays table alone would suggest.
*Insight:* This is worth flagging explicitly to Operations: if only `stays` is queried (a natural first instinct), 7% of bookings are invisible to the analysis entirely. Any KPI built purely on `stays` understates total booking friction.

**Q2 — Problem rate by room type requested**
Executive 33.0%, Deluxe 32.9%, Standard 31.8%, Suite 29.9%.
*Insight:* A 3-point spread — negligible. Room type requested is not a meaningful driver of cancellation/no-show risk.

**Q3 — Service requests vs. duration (completed stays only)**
0 requests: 81.3 hrs avg. 1–2 requests: 81.3 hrs. 3+ requests: 78.5 hrs.
*Insight:* No relationship — stays with more service requests are not longer or shorter in any meaningful way.

**Q4 — Hotels with the most problem stays**
By raw count: Mumbai Suites and Indore Plaza tie at 53 problem stays each (out of 152 and 138 total, respectively — 34.9% and 38.4% rates). Delhi Retreat: 52 problems (37.7%). These three, plus Kolkata Residency and Kochi Palace, are the properties I'd start with if Operations wants to run root-cause investigations, since they combine both high volume and above-average problem rate.

**Q5 — Star rating vs. problem rate**
3-star: 32.6%. 4-star: 31.6%. 5-star: 31.3%.
*Insight:* Essentially flat (1.3-point spread) — star rating has no meaningful relationship with cancellation/no-show risk in this portfolio. Don't assume higher-star properties manage bookings better; they don't, in this data.

**Q6 — Booking lead time vs. problem rate**
0–7 days before check-in: 36.9% problem rate. 8–30 days: 29.5%.
*Insight:* This is the **strongest, most actionable pattern found in the entire analysis** — a 7.4-point gap, larger than any hotel-, channel-, room-type-, or star-rating-level difference reported above. Bookings made close to the stay date are meaningfully more likely to cancel or no-show. (Every stay in this dataset falls within a 0–30 day booking-to-check-in window, so there's no longer-lead-time comparison available — worth noting as a data-coverage limit rather than implying long-lead bookings don't exist.)

---

## Final Conclusions and Recommendations

Ranked by strength of evidence, not by how interesting they sound:

1. **Booking lead time is the clearest lever found.** Last-minute bookings (0–7 days out) cancel/no-show at 36.9% vs. 29.5% for 8–30 day bookings. If Operations wants one place to act first — deposits, stricter confirmation requirements, or overbooking buffers for short-lead bookings — this is the pattern with the most support in the data.
2. **The 32% overall cancel/no-show rate is a portfolio-wide, stable baseline, not a localized or worsening problem.** It doesn't trend up or down over 32 months, and it doesn't vary sharply by hotel, channel, room type, or star rating (all of those spreads are single-digit percentage points). Fixing it will take a systemic intervention, not picking off one "bad" hotel or channel.
3. **7% of bookings never generate any stay record**, which means analyses built only on the `stays` table already undercount total booking friction. Any dashboard or KPI should be built on `bookings LEFT JOIN stays`, not `stays` alone.
4. **The loyalty program doesn't track actual spend well.** Several of the highest-revenue guests have no loyalty tier, and Platinum guests don't have the highest average booking value — Gold does. Worth a conversation with whoever owns the loyalty program before using tier as a segmentation variable elsewhere.
5. **Individual vs. Corporate guests are not behaviorally distinct** in this data (booking value and nights within 3% of each other). Revenue differences between the two groups are almost entirely a headcount effect (more than twice as many Individual guests), not a behavior difference — don't design differentiated strategy around a gap that isn't really there.
6. **Room capacity, staff department, and hotel star rating showed no meaningful relationship with service requests or stay outcomes.** These were reasonable hypotheses to test (and the Operations team was right to ask), but the honest answer from this dataset is that none of them panned out. Reporting a null result here is more useful than manufacturing a story around a 1–3 point gap that's likely noise.
7. **Staff rating shows a weak but real positive relationship with completion rate** (63.7% → 68.5% across rating bands) — worth keeping as a minor factor in staffing/training decisions, but it should not be oversold as a primary driver.

**One data-quality caveat that should travel with every result above:** 600 bookings (21%) have two `stays` rows instead of one, with no field distinguishing why. All queries here aggregate at the `stays` grain (correct for stay-level questions) rather than assuming one stay per booking, but if any future report joins `bookings` to `stays` and then groups by `booking_id` expecting a 1:1 relationship, it will silently double-count roughly a fifth of the portfolio. That ambiguity needs a definitive answer from whoever owns the source system, not an assumption baked into downstream reporting.
