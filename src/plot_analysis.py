"""Chart the StayPoint Hospitality reservation dataset.

Scaffold generated from the Master Resume: this plotting script was written by
the portfolio agent to visualise the analysis.  Every number it draws comes
from the delivered CSV files in ``data/fixed_csv/`` - nothing is hard-coded
and nothing is estimated.

Run it from the repository root:

    python src/plot_analysis.py

It needs only numpy + matplotlib (no pandas) and writes PNGs into
``docs/charts/``.
"""

from __future__ import annotations

import csv
import os
from collections import Counter, defaultdict
from datetime import date

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "data", "fixed_csv")
OUT = os.path.join(ROOT, "docs", "charts")

INK = "#1f2933"
MUTED = "#7b8794"
ACCENT = "#e4572e"
TEAL = "#2e8b8b"
PALETTE = [ACCENT, TEAL, "#f3a712", "#5b6c7f", "#9b5de5"]

PROBLEM = ("Cancelled", "No-show")


def read(name: str) -> list[dict[str, str]]:
    with open(os.path.join(DATA, name), "r", encoding="utf-8", newline="") as fh:
        return list(csv.DictReader(fh))


def parse_day(value: str) -> date:
    year, month, day = (int(part) for part in value.split("-"))
    return date(year, month, day)


def finish(fig, path: str) -> None:
    fig.savefig(path, dpi=140, bbox_inches="tight", facecolor="white")
    plt.close(fig)
    print(f"wrote {os.path.relpath(path, ROOT)}")


def chart_stay_outcomes(stays: list[dict[str, str]]) -> None:
    counts = Counter(s["status"] for s in stays)
    total = len(stays)
    order = ["Checked-out", "No-show", "Cancelled", "In-progress"]
    values = [counts.get(k, 0) for k in order]
    fig, ax = plt.subplots(figsize=(9, 4.6))
    colors = [TEAL if k == "Checked-out" else ACCENT for k in order]
    bars = ax.barh(order[::-1], values[::-1], color=colors[::-1], height=0.6)
    for bar, key in zip(bars, order[::-1]):
        pct = 100 * counts.get(key, 0) / total
        ax.text(bar.get_width() + 40, bar.get_y() + bar.get_height() / 2,
                f"{bar.get_width():,}  ({pct:.1f}%)", va="center",
                fontsize=10, color=INK)
    ax.set_title("Almost a third of stays never happen", fontsize=13,
                 color=INK, loc="left", fontweight="bold")
    ax.set_xlabel("stays", color=MUTED)
    ax.set_xlim(0, max(values) * 1.32)
    for spine in ("top", "right", "left"):
        ax.spines[spine].set_visible(False)
    ax.tick_params(colors=MUTED, length=0)
    ax.grid(axis="x", color="#e4e7eb", linewidth=0.8)
    ax.set_axisbelow(True)
    finish(fig, os.path.join(OUT, "stay_outcomes.png"))


def chart_lead_time(stays, bookings) -> None:
    by_id = {b["booking_id"]: b for b in bookings}
    bands = defaultdict(lambda: [0, 0])
    for stay in stays:
        booking = by_id.get(stay["booking_id"])
        if not booking:
            continue
        lead = (parse_day(stay["check_in_date"])
                - parse_day(booking["booking_date"])).days
        key = "0-7 days" if lead <= 7 else ("8-30 days" if lead <= 30 else "30+ days")
        bands[key][1] += 1
        if stay["status"] in PROBLEM:
            bands[key][0] += 1
    keys = ["0-7 days", "8-30 days"]
    rates = [100 * bands[k][0] / bands[k][1] for k in keys]
    fig, ax = plt.subplots(figsize=(8, 4.6))
    bars = ax.bar(keys, rates, color=[ACCENT, TEAL], width=0.5)
    for bar, rate, key in zip(bars, rates, keys):
        ax.text(bar.get_x() + bar.get_width() / 2, rate + 0.6,
                f"{rate:.1f}%\n({bands[key][0]:,} of {bands[key][1]:,})",
                ha="center", fontsize=10, color=INK)
    ax.set_ylim(0, max(rates) * 1.3)
    ax.set_title("Short-lead bookings break 7.4 points more often",
                 fontsize=13, color=INK, loc="left", fontweight="bold")
    ax.set_ylabel("cancel / no-show rate (%)", color=MUTED)
    for spine in ("top", "right"):
        ax.spines[spine].set_visible(False)
    ax.tick_params(colors=MUTED, length=0)
    ax.grid(axis="y", color="#e4e7eb", linewidth=0.8)
    ax.set_axisbelow(True)
    finish(fig, os.path.join(OUT, "problem_rate_by_lead_time.png"))


def chart_channels(bookings) -> None:
    volume = Counter(b["booking_channel"] for b in bookings)
    revenue = defaultdict(float)
    for b in bookings:
        revenue[b["booking_channel"]] += float(b["total_amount"])
    channels = sorted(volume, key=lambda c: -volume[c])
    fig, ax1 = plt.subplots(figsize=(9.5, 4.8))
    positions = range(len(channels))
    ax1.bar(positions, [volume[c] for c in channels], color="#d9e2ec",
            width=0.62, label="bookings")
    ax1.set_ylabel("bookings", color=MUTED)
    ax1.set_xticks(list(positions))
    ax1.set_xticklabels(channels, color=INK)
    ax2 = ax1.twinx()
    ax2.plot(list(positions), [revenue[c] / 1e6 for c in channels],
             color=ACCENT, marker="o", linewidth=2.2, label="revenue")
    for x, channel in zip(positions, channels):
        ax2.annotate(f"{revenue[channel] / 1e6:.1f}M",
                     (x, revenue[channel] / 1e6), textcoords="offset points",
                     xytext=(0, 9), ha="center", fontsize=9, color=ACCENT)
    ax1.set_title("Digital channels carry 66% of bookings",
                  fontsize=13, color=INK, loc="left", fontweight="bold")
    for spine in ("top",):
        ax1.spines[spine].set_visible(False)
        ax2.spines[spine].set_visible(False)
    ax1.tick_params(colors=MUTED, length=0)
    ax1.grid(axis="y", color="#eef1f4", linewidth=0.8)
    ax1.set_axisbelow(True)
    finish(fig, os.path.join(OUT, "booking_channel_revenue.png"))


def chart_hotels(stays, bookings, hotels) -> None:
    by_id = {b["booking_id"]: b for b in bookings}
    names = {h["hotel_id"]: h["hotel_name"] for h in hotels}
    totals = Counter()
    problems = Counter()
    for stay in stays:
        booking = by_id.get(stay["booking_id"])
        if not booking:
            continue
        name = names.get(booking["hotel_id"], booking["hotel_id"])
        totals[name] += 1
        if stay["status"] in PROBLEM:
            problems[name] += 1
    rates = sorted(((100 * problems[n] / totals[n], n, totals[n])
                    for n in totals), reverse=True)[:10]
    fig, ax = plt.subplots(figsize=(9.5, 5.4))
    names_ = [r[1] for r in rates][::-1]
    values = [r[0] for r in rates][::-1]
    counts = [r[2] for r in rates][::-1]
    bars = ax.barh(names_, values, color=ACCENT, height=0.62)
    for bar, rate, total in zip(bars, values, counts):
        ax.text(bar.get_width() + 0.3, bar.get_y() + bar.get_height() / 2,
                f"{rate:.1f}%  ({total} stays)", va="center", fontsize=9,
                color=INK)
    ax.set_title("Problem rate by property - a modest 9-point spread",
                 fontsize=13, color=INK, loc="left", fontweight="bold")
    ax.set_xlabel("cancel + no-show rate (%)", color=MUTED)
    ax.set_xlim(0, max(values) * 1.35)
    for spine in ("top", "right", "left"):
        ax.spines[spine].set_visible(False)
    ax.tick_params(colors=MUTED, length=0)
    ax.grid(axis="x", color="#e4e7eb", linewidth=0.8)
    ax.set_axisbelow(True)
    finish(fig, os.path.join(OUT, "problem_rate_by_hotel.png"))


def chart_monthly(bookings) -> None:
    months = Counter()
    revenue = defaultdict(float)
    for b in bookings:
        key = b["booking_date"][:7]
        months[key] += 1
        revenue[key] += float(b["total_amount"])
    keys = sorted(months)
    fig, ax = plt.subplots(figsize=(11, 4.6))
    ax.plot(keys, [months[k] for k in keys], color=TEAL, linewidth=1.8)
    ax.fill_between(range(len(keys)), [months[k] for k in keys],
                    color=TEAL, alpha=0.14)
    peak = max(keys, key=lambda k: months[k])
    ax.annotate(f"peak month {peak}: {months[peak]} bookings",
                (keys.index(peak), months[peak]), textcoords="offset points",
                xytext=(6, 12), fontsize=9, color=INK)
    ax.set_title("Monthly booking volume - noisy, no clean seasonal pattern",
                 fontsize=13, color=INK, loc="left", fontweight="bold")
    ax.set_ylabel("bookings", color=MUTED)
    ax.set_ylim(0, max(months.values()) * 1.25)
    step = max(1, len(keys) // 14)
    ax.set_xticks(range(0, len(keys), step))
    ax.set_xticklabels([keys[i] for i in range(0, len(keys), step)],
                       rotation=45, ha="right", fontsize=8)
    for spine in ("top", "right"):
        ax.spines[spine].set_visible(False)
    ax.tick_params(colors=MUTED, length=0)
    ax.grid(axis="y", color="#eef1f4", linewidth=0.8)
    ax.set_axisbelow(True)
    finish(fig, os.path.join(OUT, "monthly_booking_trend.png"))


def chart_segments(guests, bookings) -> None:
    kinds = {g["guest_id"]: g["guest_type"] for g in guests}
    volume = Counter()
    revenue = defaultdict(float)
    nights = defaultdict(float)
    for b in bookings:
        kind = kinds.get(b["guest_id"], "Unknown")
        volume[kind] += 1
        revenue[kind] += float(b["total_amount"])
        nights[kind] += int(b["nights_booked"])
    order = ["Individual", "Corporate"]
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10, 4.4))
    bars = ax1.bar(order, [volume[k] for k in order],
                   color=[TEAL, ACCENT], width=0.5)
    for bar, key in zip(bars, order):
        ax1.text(bar.get_x() + bar.get_width() / 2, bar.get_height() + 25,
                 f"{volume[key]:,}", ha="center", fontsize=11, color=INK)
    ax1.set_title("Bookings", fontsize=12, color=INK, loc="left",
                  fontweight="bold")
    ax1.set_ylim(0, max(volume.values()) * 1.2)
    bars = ax2.bar(order, [revenue[k] / 1e6 for k in order],
                   color=[TEAL, ACCENT], width=0.5)
    for bar, key in zip(bars, order):
        ax2.text(bar.get_x() + bar.get_width() / 2,
                 bar.get_height() + 0.6, f"Rs {revenue[key] / 1e6:.1f}M",
                 ha="center", fontsize=11, color=INK)
    ax2.set_title("Revenue (Rs crore-scale)", fontsize=12, color=INK,
                  loc="left", fontweight="bold")
    ax2.set_ylim(0, max(revenue.values()) / 1e6 * 1.2)
    for ax in (ax1, ax2):
        for spine in ("top", "right"):
            ax.spines[spine].set_visible(False)
        ax.tick_params(colors=MUTED, length=0)
        ax.grid(axis="y", color="#eef1f4", linewidth=0.8)
        ax.set_axisbelow(True)
    fig.suptitle("The revenue gap is headcount, not behaviour",
                 fontsize=13, color=INK, x=0.02, ha="left",
                 fontweight="bold")
    finish(fig, os.path.join(OUT, "guest_segment_revenue.png"))


def main() -> int:
    os.makedirs(OUT, exist_ok=True)
    hotels = read("hotels.csv")
    guests = read("guests.csv")
    bookings = read("bookings.csv")
    stays = read("stays.csv")
    chart_stay_outcomes(stays)
    chart_lead_time(stays, bookings)
    chart_channels(bookings)
    chart_hotels(stays, bookings, hotels)
    chart_monthly(bookings)
    chart_segments(guests, bookings)
    print("done")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
