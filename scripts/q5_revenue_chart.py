"""
CineTrack v3 | Q5 chart: monthly revenue and average receipt, Sep to Nov 2026.

Folder layout this script expects:
    Cine Platform_Group 5/
    ├── queries/q5_aggregate.sql        (Q5 only; a USE line is fine)
    ├── scripts/q5_revenue_chart.py     (this file)
    └── figures/                         (created automatically for the PNG)

Install once (use the same Python that runs this file):
    python3 -m pip install sqlalchemy pymysql pandas matplotlib

Run:
    python3 scripts/q5_revenue_chart.py
The password is asked in the terminal and is never stored in this file.
"""
import os
import sys
from getpass import getpass
from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd
from matplotlib.patches import FancyBboxPatch, Rectangle
from matplotlib.ticker import FuncFormatter, MultipleLocator
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL
from sqlalchemy.exc import SQLAlchemyError

# ---------------------------------------------------------------------------
# 0. Settings
# ---------------------------------------------------------------------------
PROJECT_DIR = Path(__file__).resolve().parent.parent
SQL_FILE = PROJECT_DIR / "queries" / "q5_aggregate.sql"
OUTPUT_PNG = PROJECT_DIR / "figures" / "q5_revenue_chart.png"

DB_HOST = os.environ.get("CINE_DB_HOST") or input("MySQL host (RDS endpoint): ").strip()
DB_PORT = int(os.environ.get("CINE_DB_PORT", "3306"))
DB_USER = os.environ.get("CINE_DB_USER") or input("MySQL username: ").strip()
DB_NAME = os.environ.get("CINE_DB_NAME", "cine_platform_group5")

# ---------------------------------------------------------------------------
# 1. Read Q5 from the .sql file (the USE line is skipped: DB_NAME already
#    selects the database, and the driver runs one statement at a time)
# ---------------------------------------------------------------------------
if not SQL_FILE.exists():
    sys.exit(f"SQL file not found: {SQL_FILE}")

sql_lines = SQL_FILE.read_text(encoding="utf-8").splitlines()
sql = "\n".join(line for line in sql_lines
                if not line.strip().upper().startswith("USE "))

# ---------------------------------------------------------------------------
# 2. Connect to MySQL and run the query
# ---------------------------------------------------------------------------
password = os.environ.get("CINE_DB_PASSWORD") or getpass(f"MySQL password for {DB_USER}: ")

url = URL.create(
    drivername="mysql+pymysql",
    username=DB_USER,
    password=password,
    host=DB_HOST,
    port=DB_PORT,
    database=DB_NAME,
)
engine = create_engine(url)

try:
    with engine.connect() as conn:
        df = pd.read_sql(text(sql), conn)
except SQLAlchemyError as err:
    sys.exit(f"Database error: {getattr(err, 'orig', err)}")
finally:
    engine.dispose()

if df.empty:
    sys.exit("Q5 returned no rows. Check that the database has payment data.")

# MySQL returns DECIMAL values; turn them into plain numbers. An empty month
# gives NULL for SUM and AVG, which becomes 0 here.
df["collected_usd"] = pd.to_numeric(df["collected_usd"]).fillna(0)
df["receipt_count"] = pd.to_numeric(df["receipt_count"]).fillna(0).astype(int)
if "avg_receipt_usd" in df.columns:
    df["avg_receipt_usd"] = pd.to_numeric(df["avg_receipt_usd"]).fillna(0)
else:  # Q5 without AVG: work it out from SUM / COUNT
    df["avg_receipt_usd"] = (df["collected_usd"] / df["receipt_count"].where(df["receipt_count"] > 0)).fillna(0).round(2)

print(df.to_string(index=False))

# Figures used in the headline and the summary cards
total_revenue = df["collected_usd"].sum()
total_receipts = int(df["receipt_count"].sum())
overall_avg = total_revenue / total_receipts if total_receipts else 0
first_month, last_month = df["payment_month"].iloc[0], df["payment_month"].iloc[-1]


def pct_change(new, old):
    """Percent change from old to new, or None when old is 0."""
    return None if old == 0 else (new - old) / old * 100


# ---------------------------------------------------------------------------
# 3. Style
# ---------------------------------------------------------------------------
BLUE = "#257de0"        # highlighted month (the latest)
BLUE_SOFT = "#84b9f3"   # earlier months
TEXT = "#191919"
TEXT_SOFT = "#666666"
GRID = "#ececec"
CARD = "#f3f6fa"

plt.rcParams.update({
    "font.family": ["Inter", "Helvetica Neue", "Arial", "DejaVu Sans"],
    "font.size": 12,
    "axes.edgecolor": GRID,
    "xtick.color": TEXT,
    "ytick.color": TEXT_SOFT,
})

money = FuncFormatter(lambda v, _: f"${v:,.0f}")
x = list(range(len(df)))
x_labels = [f"{m}\n{n} receipt{'s' if n != 1 else ''}"
            for m, n in zip(df["payment_month"], df["receipt_count"])]
colors = [BLUE_SOFT] * (len(df) - 1) + [BLUE]

fig = plt.figure(figsize=(13.33, 7.5))   # 16:9, fits a slide

# ---- Headline -------------------------------------------------------------
rev_growth = pct_change(df["collected_usd"].iloc[-1], df["collected_usd"].iloc[-2]) if len(df) > 1 else None
if rev_growth is not None and rev_growth > 0:
    prev_month = df["payment_month"].iloc[-2]
    last_revenue = df["collected_usd"].iloc[-1]
    headline = (f"{last_month} revenue was USD {last_revenue:,.2f}, up {rev_growth:.0f}% on {prev_month}")
else:
    headline = f"CineTrack monthly revenue, {first_month} to {last_month}"
fig.text(0.045, 0.935, headline, fontsize=22, fontweight="bold", color=TEXT, va="top")
fig.text(0.045, 0.875, f"All payments (subscriptions and walk-in tickets), {first_month} to {last_month}  |  Query Q5",
         fontsize=13, color=TEXT_SOFT, va="top")

# ---- Summary cards --------------------------------------------------------
cards = [
    ("Total revenue", f"${total_revenue:,.2f}"),
    ("Receipts", f"{total_receipts}"),
    ("Average receipt", f"${overall_avg:,.2f}"),
]
card_w, card_gap, card_y, card_h = 0.285, 0.02, 0.665, 0.145
for i, (label, value) in enumerate(cards):
    left = 0.045 + i * (card_w + card_gap)
    fig.patches.append(FancyBboxPatch(
        (left, card_y), card_w, card_h, boxstyle="round,pad=0,rounding_size=0.012",
        transform=fig.transFigure, facecolor=CARD, edgecolor="none", zorder=0))
    fig.text(left + 0.02, card_y + card_h - 0.03, label.upper(), fontsize=11,
             color=TEXT_SOFT, fontweight="bold", va="top")
    fig.text(left + 0.02, card_y + 0.025, value, fontsize=26, color=TEXT,
             fontweight="bold", va="bottom")

# ---- Chart areas ----------------------------------------------------------
ax1 = fig.add_axes((0.075, 0.13, 0.41, 0.42))
ax2 = fig.add_axes((0.565, 0.13, 0.41, 0.42))


def rounded_bar(ax, xc, height, width, color, radius_px=6):
    """Bar with rounded top corners and a square base."""
    fig.canvas.draw()
    bbox = ax.get_window_extent()
    x_per_px = (ax.get_xlim()[1] - ax.get_xlim()[0]) / bbox.width
    y_per_px = (ax.get_ylim()[1] - ax.get_ylim()[0]) / bbox.height
    r = min(radius_px * x_per_px, width / 2)
    aspect = y_per_px / x_per_px
    if height <= 0:
        return
    ax.add_patch(FancyBboxPatch((xc - width / 2, 0), width, height,
                                boxstyle=f"round,pad=0,rounding_size={r}",
                                mutation_aspect=aspect, facecolor=color,
                                edgecolor="none", zorder=3))
    # square off the bottom corners
    ax.add_patch(Rectangle((xc - width / 2, 0), width, min(height, r * aspect),
                           facecolor=color, edgecolor="none", zorder=3))


# Left: total revenue per month (bars)
ax1.set_xlim(-0.6, len(df) - 0.4)
ax1.set_ylim(0, max(df["collected_usd"].max(), 1) * 1.28)
for i, (value, color) in enumerate(zip(df["collected_usd"], colors)):
    rounded_bar(ax1, i, value, 0.56, color)
    ax1.annotate(f"${value:,.2f}", (i, value), xytext=(0, 8), textcoords="offset points",
                 ha="center", va="bottom", fontsize=13, fontweight="bold", color=TEXT)
    if i > 0:
        change = pct_change(value, df["collected_usd"].iloc[i - 1])
        if change is not None:
            arrow = "▲" if change >= 0 else "▼"
            ax1.annotate(f"{arrow} {abs(change):.0f}% vs prior month", (i, value),
                         xytext=(0, 27), textcoords="offset points",
                         ha="center", va="bottom", fontsize=10.5, color=TEXT_SOFT)
ax1.set_title("Total revenue per month", loc="left", fontsize=15,
              fontweight="bold", color=TEXT, pad=12)

# Right: average receipt per month (line); the overall average is in the summary card
ax2.set_xlim(-0.6, len(df) - 0.4)
top = max(5, (int(df["avg_receipt_usd"].max() // 5) + 2) * 5)
ax2.set_ylim(0, top)
ax2.yaxis.set_major_locator(MultipleLocator(5))
ax2.plot(x, df["avg_receipt_usd"], color=BLUE, linewidth=2.5, zorder=3,
         solid_capstyle="round")
ax2.scatter(x, df["avg_receipt_usd"], s=110, color=colors, edgecolor="white",
            linewidth=2.5, zorder=4)
for i, value in enumerate(df["avg_receipt_usd"]):
    ax2.annotate(f"${value:,.2f}", (i, value), xytext=(0, 12), textcoords="offset points",
                 ha="center", va="bottom", fontsize=13, fontweight="bold", color=TEXT)
    if i > 0:
        change = pct_change(value, df["avg_receipt_usd"].iloc[i - 1])
        if change is not None:
            arrow = "▲" if change >= 0 else "▼"
            ax2.annotate(f"{arrow} {abs(change):.0f}% vs prior month", (i, value),
                         xytext=(0, 31), textcoords="offset points",
                         ha="center", va="bottom", fontsize=10.5, color=TEXT_SOFT)
ax2.set_title("Average receipt per month", loc="left", fontsize=15,
              fontweight="bold", color=TEXT, pad=12)

# Shared axis styling: light grid behind the data, no box
for ax in (ax1, ax2):
    ax.set_xticks(x)
    ax.set_xticklabels(x_labels, fontsize=12)
    ax.yaxis.set_major_formatter(money)
    ax.yaxis.grid(True, color=GRID, linewidth=1, zorder=0)
    ax.set_axisbelow(True)
    for side in ("top", "right", "left"):
        ax.spines[side].set_visible(False)
    ax.spines["bottom"].set_color("#cfcfcf")
    ax.tick_params(axis="both", length=0, pad=8)

fig.text(0.045, 0.025,
         "Source: CineTrack payments table, query Q5. November is the first month with walk-in ticket sales.",
         fontsize=10.5, color=TEXT_SOFT)

# ---------------------------------------------------------------------------
# 4. Save the PNG for the slides, then show the chart
# ---------------------------------------------------------------------------
OUTPUT_PNG.parent.mkdir(exist_ok=True)
fig.savefig(OUTPUT_PNG, dpi=200, facecolor="white")
print(f"Chart saved to: {OUTPUT_PNG}")
plt.show()