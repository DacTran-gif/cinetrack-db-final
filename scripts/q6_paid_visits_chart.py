"""
CineTrack v3 | Q6 chart: theaters with at least 2 paid walk-in visits.

Folder layout this script expects (same as the Q5 script):
    Cine Platform_Group 5/
    ├── queries/q6_aggregate.sql        (Q6 only; a USE line is fine)
    ├── scripts/q6_paid_visits_chart.py (this file)
    └── figures/                         (created automatically for the PNG)

Install once (use the same Python that runs this file):
    python3 -m pip install sqlalchemy pymysql pandas matplotlib

Run:
    python3 scripts/q6_paid_visits_chart.py
The password is asked in the terminal and is never stored in this file.
"""
import os
import sys
from getpass import getpass
from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd
from matplotlib.patches import FancyBboxPatch, Rectangle
from matplotlib.ticker import MaxNLocator
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL
from sqlalchemy.exc import SQLAlchemyError

# ---------------------------------------------------------------------------
# 0. Settings
# ---------------------------------------------------------------------------
PROJECT_DIR = Path(__file__).resolve().parent.parent
QUERIES_DIR = PROJECT_DIR / "queries"
OUTPUT_PNG = PROJECT_DIR / "figures" / "q6_paid_visits_chart.png"
MIN_VISITS = 2   # must match the HAVING threshold in Q6

DB_HOST = os.environ.get("CINE_DB_HOST") or input("MySQL host (RDS endpoint): ").strip()
DB_PORT = int(os.environ.get("CINE_DB_PORT", "3306"))
DB_USER = os.environ.get("CINE_DB_USER") or input("MySQL username: ").strip()
DB_NAME = os.environ.get("CINE_DB_NAME", "cine_platform_group5")

# ---------------------------------------------------------------------------
# 1. Find and read Q6 (any file in queries/ whose name starts with "q6").
#    The USE line is skipped: DB_NAME already selects the database, and the
#    driver runs one statement at a time.
# ---------------------------------------------------------------------------
matches = sorted(QUERIES_DIR.glob("q6*.sql"))
if not matches:
    sys.exit(f"No file starting with 'q6' and ending in .sql was found in {QUERIES_DIR}")
SQL_FILE = matches[0]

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

print(f"Query file: {SQL_FILE.name}")
print(df.to_string(index=False) if not df.empty else "(no rows)")

if df.empty:
    sys.exit(f"Q6 returned no rows: no theater has {MIN_VISITS} or more paid walk-in visits.")

df["paid_visits"] = pd.to_numeric(df["paid_visits"]).astype(int)
df = df.sort_values("paid_visits", ascending=False).reset_index(drop=True)
# Shorter labels: "CineTrack Taichung Central" -> "Taichung Central"
df["label"] = df["theater_name"].str.replace(r"^CineTrack\s+", "", regex=True)

# ---------------------------------------------------------------------------
# 3. Style
# ---------------------------------------------------------------------------
BLUE = "#257de0"        # the leading theater
BLUE_SOFT = "#84b9f3"   # the others
TEXT = "#191919"
TEXT_SOFT = "#666666"
GRID = "#ececec"

plt.rcParams.update({
    "font.family": ["Inter", "Helvetica Neue", "Arial", "DejaVu Sans"],
    "font.size": 12,
    "axes.edgecolor": GRID,
    "xtick.color": TEXT_SOFT,
    "ytick.color": TEXT,
})

# ---------------------------------------------------------------------------
# 4. Draw a horizontal bar chart (long theater names stay readable)
# ---------------------------------------------------------------------------
fig = plt.figure(figsize=(13.33, 7.5))   # 16:9, fits a slide

leader = df.iloc[0]
total_shown = int(df["paid_visits"].sum())
fig.text(0.045, 0.935,
         f"{leader['label']} led with {leader['paid_visits']} paid walk-in visits",
         fontsize=22, fontweight="bold", color=TEXT, va="top")
fig.text(0.045, 0.875,
         f"Theaters with at least {MIN_VISITS} paid walk-in visits: {len(df)} theaters, "
         f"{total_shown} visits in total  |  Query Q6",
         fontsize=13, color=TEXT_SOFT, va="top")

ax = fig.add_axes((0.20, 0.17, 0.74, 0.61))
y = list(range(len(df)))
colors = [BLUE] + [BLUE_SOFT] * (len(df) - 1)
ax.set_xlim(0, df["paid_visits"].max() * 1.25)
ax.set_ylim(len(df) - 0.4, -0.6)   # largest value on top


def rounded_hbar(ax, yc, width, height, color, radius_px=6):
    """Horizontal bar with rounded right corners and a square base."""
    if width <= 0:
        return
    fig.canvas.draw()
    bbox = ax.get_window_extent()
    x_per_px = (ax.get_xlim()[1] - ax.get_xlim()[0]) / bbox.width
    y_per_px = abs(ax.get_ylim()[1] - ax.get_ylim()[0]) / bbox.height
    r = min(radius_px * x_per_px, width / 2)
    aspect = y_per_px / x_per_px
    ax.add_patch(FancyBboxPatch((0, yc - height / 2), width, height,
                                boxstyle=f"round,pad=0,rounding_size={r}",
                                mutation_aspect=aspect, facecolor=color,
                                edgecolor="none", zorder=3))
    ax.add_patch(Rectangle((0, yc - height / 2), min(width, r), height,
                           facecolor=color, edgecolor="none", zorder=3))


for i, (value, color) in enumerate(zip(df["paid_visits"], colors)):
    rounded_hbar(ax, i, value, 0.55, color)
    ax.annotate(f"{value} visit{'s' if value != 1 else ''}", (value, i),
                xytext=(10, 0), textcoords="offset points",
                ha="left", va="center", fontsize=14, fontweight="bold", color=TEXT)

ax.set_yticks(y)
ax.set_yticklabels(df["label"], fontsize=15)
ax.get_yticklabels()[0].set_fontweight("bold")

ax.xaxis.set_major_locator(MaxNLocator(integer=True))   # whole visits only
ax.set_xlabel("Paid walk-in visits", color=TEXT_SOFT, labelpad=10)
ax.xaxis.grid(True, color=GRID, linewidth=1, zorder=0)
ax.set_axisbelow(True)
for side in ("top", "right", "bottom"):
    ax.spines[side].set_visible(False)
ax.spines["left"].set_color("#cfcfcf")
ax.tick_params(axis="both", length=0, pad=10)

fig.text(0.045, 0.025,
         "Source: CineTrack walk_in_visits, screenings, screens and theaters tables, query Q6 "
         f"(GROUP BY theater, HAVING COUNT >= {MIN_VISITS}).",
         fontsize=10.5, color=TEXT_SOFT)

# ---------------------------------------------------------------------------
# 5. Save the PNG for the slides, then show the chart
# ---------------------------------------------------------------------------
OUTPUT_PNG.parent.mkdir(exist_ok=True)
fig.savefig(OUTPUT_PNG, dpi=200, facecolor="white")
print(f"Chart saved to: {OUTPUT_PNG}")
plt.show()
