"""Check the delivered dataset before trusting any number built on top of it.

Scaffold generated from the Master Resume: this verification script was
written by the portfolio agent.  It re-derives the headline figures quoted in
``docs/analysis-report.md`` straight from the CSV files, so the report can be
checked rather than taken on trust.

Run it from the repository root:

    python src/verify_dataset.py

It uses only the Python standard library - no pandas, no database - and exits
non-zero if a check fails.
"""

from __future__ import annotations

import csv
import os
import sys
from collections import Counter, defaultdict
from datetime import date

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "data", "fixed_csv")
PROBLEM = ("Cancelled", "No-show")

EXPECTED_ROWS = {
    "hotels.csv": 25,
    "guests.csv": 350,
    "rooms.csv": 600,
    "staff.csv": 70,
    "bookings.csv": 2800,
    "stays.csv": 3200,
}

failures: list[str] = []


def read(name: str) -> list[dict[str, str]]:
    path = os.path.join(DATA, name)
    if not os.path.exists(path):
        failures.append(f"missing file {name}")
        return []
    with open(path, "r", encoding="utf-8", newline="") as fh:
        return list(csv.DictReader(fh))


def check(label: str, actual, expected, tolerance: float = 0.0) -> None:
    ok = abs(actual - expected) <= tolerance if isinstance(actual, float) \
        else actual == expected
    mark = "PASS" if ok else "FAIL"
    print(f"  [{mark}] {label}: {actual:,}" if isinstance(actual, int)
          else f"  [{mark}] {label}: {actual}")
    if not ok:
        failures.append(f"{label}: expected {expected}, got {actual}")


def parse_day(value: str) -> date:
    year, month, day = (int(part) for part in value.split("-"))
    return date(year, month, day)


def main() -> int:
    print(f"StayPoint Hospitality - dataset verification\n{'-' * 52}")
    tables = {name: read(name) for name in EXPECTED_ROWS}

    print("\nRow counts")
    for name, expected in EXPECTED_ROWS.items():
        check(name, len(tables[name]), expected)

    hotels = tables["hotels.csv"]
    guests = tables["guests.csv"]
    rooms = tables["rooms.csv"]
    staff = tables["staff.csv"]
    bookings = tables["bookings.csv"]
    stays = tables["stays.csv"]
    if not bookings or not stays:
        print("\nDataset incomplete - stopping.")
        return 1

    print("\nReferential integrity")
    guest_ids = {g["guest_id"] for g in guests}
    hotel_ids = {h["hotel_id"] for h in hotels}
    room_ids = {r["room_id"] for r in rooms}
    staff_ids = {s["staff_id"] for s in staff}
    booking_ids = {b["booking_id"] for b in bookings}
    check("orphan bookings.guest_id",
          sum(1 for b in bookings if b["guest_id"] not in guest_ids), 0)
    check("orphan bookings.hotel_id",
          sum(1 for b in bookings if b["hotel_id"] not in hotel_ids), 0)
    check("orphan rooms.hotel_id",
          sum(1 for r in rooms if r["hotel_id"] not in hotel_ids), 0)
    check("orphan stays.booking_id",
          sum(1 for s in stays if s["booking_id"] not in booking_ids), 0)
    check("orphan stays.room_id",
          sum(1 for s in stays if s["room_id"] not in room_ids), 0)
    check("orphan stays.staff_id",
          sum(1 for s in stays if s["staff_id"] not in staff_ids), 0)
    check("hotels.total_rooms vs rooms rows",
          sum(int(h["total_rooms"]) for h in hotels), len(rooms))

    print("\nHeadline figures quoted in the report")
    total_amount = sum(float(b["total_amount"]) for b in bookings)
    check("total booking amount (Rs)", round(total_amount, 2), 45823178.73, 0.01)
    avg_nights = sum(int(b["nights_booked"]) for b in bookings) / len(bookings)
    check("average nights per booking", round(avg_nights, 2), 3.32, 0.005)

    statuses = Counter(s["status"] for s in stays)
    check("stays checked out", statuses.get("Checked-out", 0), 2117)
    check("stays no-show", statuses.get("No-show", 0), 542)
    check("stays cancelled", statuses.get("Cancelled", 0), 480)
    check("stays in progress", statuses.get("In-progress", 0), 61)
    problem = statuses.get("No-show", 0) + statuses.get("Cancelled", 0)
    check("problem-stay rate (%)", round(100 * problem / len(stays), 1), 31.9, 0.1)

    tiers = Counter(g["loyalty_tier"] for g in guests)
    check("guests with a null loyalty tier", tiers.get("\\N", 0), 148)

    print("\nStructural quirks the report calls out")
    per_booking = Counter(s["booking_id"] for s in stays)
    multi = sum(1 for value in per_booking.values() if value > 1)
    zero = len(booking_ids) - len(per_booking)
    check("bookings carrying two stay rows", multi, 600)
    check("bookings with no stay row at all", zero, 200)

    print("\nThe headline finding: lead time vs problem rate")
    by_id = {b["booking_id"]: b for b in bookings}
    bands = defaultdict(lambda: [0, 0])
    for stay in stays:
        booking = by_id.get(stay["booking_id"])
        if not booking:
            continue
        lead = (parse_day(stay["check_in_date"])
                - parse_day(booking["booking_date"])).days
        key = "0-7" if lead <= 7 else ("8-30" if lead <= 30 else "30+")
        bands[key][1] += 1
        if stay["status"] in PROBLEM:
            bands[key][0] += 1
    rates = {}
    for key, (bad, total) in sorted(bands.items()):
        rate = 100 * bad / total
        rates[key] = rate
        print(f"  lead {key:5s}: {bad:,}/{total:,} = {rate:.1f}%")
    gap = rates.get("0-7", 0) - rates.get("8-30", 0)
    check("lead-time gap (percentage points)", round(gap, 1), 7.4, 0.1)

    print(f"\n{'-' * 52}")
    if failures:
        print(f"{len(failures)} CHECK(S) FAILED:")
        for item in failures:
            print(f"  - {item}")
        return 1
    print("All checks passed - the report's figures reproduce from this data.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
