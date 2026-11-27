"""
visualize.py — Generates README charts for the Medicare Part D project.

Connects to MySQL, runs three queries, saves three PNG charts to ../charts/.
Run once: `python visualize.py` from the python/ folder.

Author: Wendell Williams Jr.
"""
import pandas as pd
import matplotlib.pyplot as plt
import mysql.connector

import os
MYSQL_PASSWORD = os.environ["MYSQL_PASSWORD"]   # set first: $env:MYSQL_PASSWORD = "your-password"


def get_connection():
    """Open a fresh MySQL connection. Caller closes it."""
    return mysql.connector.connect(
        host="localhost",
        user="root",
        password=MYSQL_PASSWORD,
        database="medicare_part_d"
    )


def query_to_df(sql):
    """Run a SQL string, return result as a pandas DataFrame."""
    conn = get_connection()
    try:
        return pd.read_sql(sql, conn)
    finally:
        conn.close()


# =====================================================================
# Chart 1: Top 10 drugs by national Medicare Part D spend
# =====================================================================
def chart_top_drugs():
    print("Chart 1: querying top drugs nationally...")
    sql = """
        SELECT gnrc_name, SUM(tot_drug_cst) AS total_spend
        FROM prescriber_drug
        WHERE tot_drug_cst IS NOT NULL
          AND gnrc_name IS NOT NULL
        GROUP BY gnrc_name
        ORDER BY total_spend DESC
        LIMIT 10
    """
    df = query_to_df(sql)
    # Convert raw dollars to billions for readable chart axis
    df["spend_billions"] = df["total_spend"] / 1_000_000_000

    fig, ax = plt.subplots(figsize=(10, 6))
    ax.barh(df["gnrc_name"], df["spend_billions"], color="#1f77b4")
    ax.invert_yaxis()  # Highest spend at top of chart
    ax.set_xlabel("Total Medicare Part D Spend ($ Billions)")
    ax.set_title("Top 10 Drugs by Medicare Part D Spend (2024)")

    # Add dollar value labels at the end of each bar
    for i, value in enumerate(df["spend_billions"]):
        ax.text(value + 0.2, i, f"${value:.1f}B", va="center", fontsize=9)

    plt.tight_layout()
    plt.savefig("../charts/01_top_drugs.png", dpi=150)
    plt.close()
    print("  saved: charts/01_top_drugs.png")


# =====================================================================
# Chart 2: Florida prescribing cost by specialty
# =====================================================================
def chart_florida_specialty():
    print("Chart 2: querying Florida specialty mix...")
    sql = """
        SELECT prscrbr_type, SUM(tot_drug_cst) AS total_cost
        FROM prescriber_drug
        WHERE prscrbr_state_abrvtn = 'FL'
          AND prscrbr_type IS NOT NULL
        GROUP BY prscrbr_type
        ORDER BY total_cost DESC
        LIMIT 10
    """
    df = query_to_df(sql)
    df["cost_millions"] = df["total_cost"] / 1_000_000

    fig, ax = plt.subplots(figsize=(10, 6))
    ax.barh(df["prscrbr_type"], df["cost_millions"], color="#2ca02c")
    ax.invert_yaxis()
    ax.set_xlabel("Total Drug Cost ($ Millions)")
    ax.set_title("Florida: Top 10 Prescriber Specialties by Drug Cost (2024)")

    # Dollar labels at the end of each bar
    for i, value in enumerate(df["cost_millions"]):
        ax.text(value + 40, i, f"${value:,.0f}M", va="center", fontsize=9)

    plt.tight_layout()
    plt.savefig("../charts/02_florida_specialty.png", dpi=150)
    plt.close()
    print("  saved: charts/02_florida_specialty.png")


# =====================================================================
# Chart 3: State ranking by cost per beneficiary
# (Florida highlighted in red, top 15 only)
# =====================================================================
def chart_state_ranking():
    print("Chart 3: querying state-level ranking...")
    sql = """
        SELECT prscrbr_state_abrvtn AS state,
               SUM(tot_drug_cst) / SUM(tot_benes) AS cost_per_bene
        FROM prescriber_drug
        WHERE tot_benes IS NOT NULL
          AND tot_drug_cst IS NOT NULL
          AND prscrbr_state_abrvtn IS NOT NULL
          AND CHAR_LENGTH(prscrbr_state_abrvtn) = 2
        GROUP BY prscrbr_state_abrvtn
        ORDER BY cost_per_bene DESC
        LIMIT 50
    """
    df = query_to_df(sql)
    # Show top 15 + Florida in the chart
    top15 = df.head(15).copy()
    if "FL" not in top15["state"].values:
        fl_row = df[df["state"] == "FL"]
        top15 = pd.concat([top15, fl_row], ignore_index=True)

    # Florida gets a different color so it stands out
    colors = ["#d62728" if s == "FL" else "#1f77b4" for s in top15["state"]]

    fig, ax = plt.subplots(figsize=(11, 6))
    bars = ax.bar(top15["state"], top15["cost_per_bene"], color=colors)
    ax.set_ylabel("Cost per Beneficiary-Drug Combo ($)")
    ax.set_xlabel("State")
    ax.set_title("Medicare Part D Cost per Beneficiary by State\n"
                 "Top 15 + Florida (Florida highlighted in red)")

    # Cost labels above each bar
    for bar, value in zip(bars, top15["cost_per_bene"]):
        ax.text(bar.get_x() + bar.get_width() / 2,
                bar.get_height() + 5,
                f"${value:.0f}",
                ha="center", fontsize=8)

    plt.tight_layout()
    plt.savefig("../charts/03_state_ranking.png", dpi=150)
    plt.close()
    print("  saved: charts/03_state_ranking.png")


# =====================================================================
# Main
# =====================================================================
if __name__ == "__main__":
    print("=" * 60)
    print("Generating Medicare Part D visualizations")
    print("=" * 60)
    chart_top_drugs()
    chart_florida_specialty()
    chart_state_ranking()
    print("=" * 60)
    print("Done. Three PNG files saved to charts/ folder.")