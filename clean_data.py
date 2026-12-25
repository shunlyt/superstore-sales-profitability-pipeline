from pathlib import Path
import pandas as pd

RAW_PATH = Path("data_raw/superstore.csv")
OUT_PATH = Path("data_processed/superstore_clean.csv")

df = pd.read_csv(RAW_PATH, encoding="utf-8-sig")
initial_rows = len(df)

# Normalize column names for SQL/Tableau
df.columns = [c.strip().lower().replace(" ", "_").replace("-", "_") for c in df.columns]

# Drop exact duplicates and rows missing key fields
df = df.drop_duplicates()
df = df.dropna(subset=["order_id", "sales", "profit"])

# Parse dates cleanly
for col in ("order_date", "ship_date"):
    if col in df.columns:
        df[col] = pd.to_datetime(df[col], errors="coerce")

# Business flags
df["profit_margin"] = df["profit"] / df["sales"].replace(0, pd.NA)
df["is_loss_making"] = df["profit"] < 0
if "discount" in df.columns:
    df["is_high_discount"] = df["discount"] >= 0.2

OUT_PATH.parent.mkdir(parents=True, exist_ok=True)
df["profit_margin"] = (df["profit"] / df["sales"].replace(0, pd.NA)).round(4)
df.to_csv(OUT_PATH, index=False)

print(f"Rows before: {initial_rows}")
print(f"Rows after:  {len(df)}")
print(f"Loss-making orders: {int(df['is_loss_making'].sum())}")
print(f"Saved to: {OUT_PATH}")

