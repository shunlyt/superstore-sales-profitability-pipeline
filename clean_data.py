from pathlib import Path
import pandas as pd

RAW_PATH = Path("data_raw/superstore.csv")
OUT_PATH = Path("data_processed/superstore_clean.csv")

REQUIRED_COLS = {"order_id", "sales", "profit"}

df = pd.read_csv(RAW_PATH, encoding="utf-8-sig")
initial_rows = len(df)

# Normalize column names for SQL/Tableau
df.columns = [c.strip().lower().replace(" ", "_").replace("-", "_") for c in df.columns]

# 1. Schema check
missing_cols = sorted(REQUIRED_COLS - set(df.columns))
if missing_cols:
    raise ValueError(f"Missing required columns: {missing_cols}")

# 2. Pre-clean quality metrics
null_key_counts = df[list(REQUIRED_COLS)].isna().sum().to_dict()
duplicate_rows = int(df.duplicated().sum())

# Drop exact duplicates and rows missing key fields
df = df.drop_duplicates().copy()
df = df.dropna(subset=["order_id", "sales", "profit"]).copy()

# Ensure numeric types for measures
for col in ("sales", "profit", "quantity", "discount"):
    if col in df.columns:
        df[col] = pd.to_numeric(df[col], errors="coerce")

df = df.dropna(subset=["sales", "profit"]).copy()

# Parse dates cleanly and track unparsed values
invalid_dates = {}
for col in ("order_date", "ship_date"):
    if col in df.columns:
        raw_series = df[col].astype(str).str.strip()
        parsed = pd.to_datetime(raw_series, format="%m/%d/%Y", errors="coerce")
        if parsed.isna().sum() > df[col].isna().sum():
            fallback = pd.to_datetime(raw_series, format="%Y-%m-%d", errors="coerce")
            parsed = parsed.fillna(fallback)
        invalid_dates[col] = int(parsed.isna().sum() - df[col].isna().sum())
        df[col] = parsed

# 3. Anomaly / business-rule checks (logged, not silently dropped)
negative_sales = int((df["sales"] < 0).sum())
negative_qty = int((df["quantity"] < 0).sum()) if "quantity" in df.columns else 0
invalid_ship_order = 0
if {"order_date", "ship_date"}.issubset(df.columns):
    valid_dates = df["order_date"].notna() & df["ship_date"].notna()
    invalid_ship_order = int((df.loc[valid_dates, "ship_date"] < df.loc[valid_dates, "order_date"]).sum())

# Business flags
df["profit_margin"] = (df["profit"] / df["sales"].replace(0, pd.NA)).round(4)
df["is_loss_making"] = df["profit"] < 0
if "discount" in df.columns:
    df["is_high_discount"] = df["discount"] >= 0.2

# 4. Post-clean assertions
assert len(df) > 0, "Cleaned dataset is empty."
assert df["order_id"].notna().all(), "Null order_id found after cleaning."

OUT_PATH.parent.mkdir(parents=True, exist_ok=True)
df.to_csv(OUT_PATH, index=False)

print("=== ETL Data Quality Report ===")
print(f"Rows before:            {initial_rows}")
print(f"Duplicates removed:     {duplicate_rows}")
print(f"Null keys before drop:  {null_key_counts}")
print(f"Rows after:             {len(df)}")
print(f"Invalid date parses:    {invalid_dates}")
print(f"Negative sales rows:    {negative_sales}")
print(f"Negative quantity rows: {negative_qty}")
print(f"Ship < Order dates:     {invalid_ship_order}")
print(f"Loss-making orders:     {int(df['is_loss_making'].sum())}")
print(f"Saved to:               {OUT_PATH}")