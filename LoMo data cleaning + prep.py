import pandas as pd
import numpy as np

# =====================
# LOAD DATA
# =====================

orders = pd.read_csv("006_lomo_orders_dataset.csv")
order_items = pd.read_csv("007_lomo_order_items_dataset.csv")
products = pd.read_csv("004_lomo_products_dataset.csv")
translation = pd.read_csv("005_lomo_product_category_name_translation.csv")
customers = pd.read_csv("001_lomo_customers_dataset.csv")

print("Initial rows:")
print(f"Orders: {len(orders)}")
print(f"Order Items: {len(order_items)}")
print(f"Products: {len(products)}")
print(f"Translation: {len(translation)}")
print(f"Customers: {len(customers)}\n")

# =====================
# CLEAN & PREP
# =====================

# Convert timestamp
orders["order_purchase_timestamp"] = pd.to_datetime(
    orders["order_purchase_timestamp"],
    format="%d/%m/%Y %H:%M",
    errors="coerce"
)
before = len(orders)
orders = orders[orders["order_purchase_timestamp"].notna()]
after = len(orders)
print(f"Timestamps converted: {after} / {before} rows retained ({after/before:.1%})")

# Keep delivered only
before = len(orders)
orders = orders[orders["order_status"] == "delivered"]
after = len(orders)
print(f"Delivered orders retained: {after} / {before} rows ({after/before:.1%})")

orders["year_month"] = orders["order_purchase_timestamp"].dt.to_period("M").astype(str)

# =====================
# MERGE ALL DATA
# =====================

df = (
    order_items
    .merge(orders[["order_id", "customer_id", "year_month"]], on="order_id", how="inner")
    .merge(products[["product_id", "product_category_name"]], on="product_id", how="left")
    .merge(
        translation.rename(columns={
            "product_category_name_portugese": "product_category_name",
            "product_category_name_english": "category"
        }),
        on="product_category_name",
        how="left"
    )
    .merge(customers[["customer_id", "customer_state"]], on="customer_id", how="left")
)

before = len(df)
df = df[df["category"].notna()]
after = len(df)
print(f"Rows with valid category retained: {after} / {before} rows ({after/before:.1%})")

df["revenue"] = df["price"] + df["freight_value"]

print(f"Final cleaned dataset: {len(df)} rows")

# =====================
# SAVE CSVs 
# =====================

category_summary = (
    df.groupby("category")
    .agg(
        total_orders=("order_id", "nunique"),
        total_revenue=("revenue", "sum")
    )
    .reset_index()
)

total_revenue_all = category_summary["total_revenue"].sum()
category_summary["market_share"] = category_summary["total_revenue"] / total_revenue_all
category_summary = category_summary.sort_values("total_revenue", ascending=False)
category_summary.to_csv("category_summary.csv", index=False)

category_monthly = (
    df.groupby(["year_month", "category"])
    .agg(
        order_count=("order_id", "nunique"),
        revenue=("revenue", "sum")
    )
    .reset_index()
)
category_monthly = category_monthly.sort_values(["category", "year_month"])
category_monthly.to_csv("category_monthly.csv", index=False)

state_category_summary = (
    df.groupby(["customer_state", "category"])
    .agg(
        total_orders=("order_id", "nunique"),
        total_revenue=("revenue", "sum")
    )
    .reset_index()
)
state_category_summary.to_csv("state_category_summary.csv", index=False)

print("\nDONE. Created CSVs:")
print("category_summary.csv")
print("category_monthly.csv")
print("state_category_summary.csv")