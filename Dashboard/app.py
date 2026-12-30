import streamlit as st
import pandas as pd
import plotly.express as px
from sqlalchemy import create_engine
from urllib.parse import quote_plus

st.set_page_config(page_title="LogiTrack Dashboard", layout="wide")
st.title("LogiTrack Dashboard")
st.write("Supply Chain and Logistics Performance Analytics")

# take mysql password from sidebar
password = st.sidebar.text_input("MySQL root password", type="password")

if password == "":
    st.write("Please enter MySQL password in sidebar")
    st.stop()

# connect to mysql
# quote_plus is needed because password has special characters
engine = create_engine("mysql+pymysql://root:" + quote_plus(password) + "@localhost:3306/logitrack")

# join all tables
query = """
SELECT s.shipment_id, s.shipment_dt, s.weight_kg, s.priority,
w.name as warehouse_name, w.city as warehouse_city,
dr.name as driver_name, dr.experience,
v.vehicle_type, v.fuel_type, v.capacity_kg,
r.origin_city, r.dest_city, r.distance_km, r.route_type,
d.status as delivery_status, d.delay_hours,
f.rating as customer_rating
FROM shipments s
JOIN warehouses w ON s.warehouse_id = w.warehouse_id
JOIN drivers dr ON s.driver_id = dr.driver_id
JOIN vehicles v ON s.vehicle_id = v.vehicle_id
JOIN routes r ON s.route_id = r.route_id
JOIN deliveries d ON s.shipment_id = d.shipment_id
JOIN feedback f ON d.delivery_id = f.delivery_id
"""

df = pd.read_sql(query, engine)

# extra columns
df["shipment_dt"] = pd.to_datetime(df["shipment_dt"])
df["is_delayed"] = (df["delay_hours"] > 0).astype(int)
df["month"] = df["shipment_dt"].dt.month
df["month_name"] = df["shipment_dt"].dt.month_name()
df["vehicle_load_pct"] = df["weight_kg"] / df["capacity_kg"] * 100

# sidebar filters
st.sidebar.header("Filters")

months = st.sidebar.multiselect("Month", df["month_name"].unique(), default=df["month_name"].unique())
status = st.sidebar.multiselect("Delivery Status", df["delivery_status"].unique(), default=df["delivery_status"].unique())
warehouses = st.sidebar.multiselect("Warehouse", df["warehouse_name"].unique(), default=df["warehouse_name"].unique())
route_types = st.sidebar.multiselect("Route Type", df["route_type"].unique(), default=df["route_type"].unique())
vehicle_types = st.sidebar.multiselect("Vehicle Type", df["vehicle_type"].unique(), default=df["vehicle_type"].unique())
driver = st.sidebar.selectbox("Driver", ["All"] + sorted(df["driver_name"].unique()))

# apply filters
fdf = df[df["month_name"].isin(months)]
fdf = fdf[fdf["delivery_status"].isin(status)]
fdf = fdf[fdf["warehouse_name"].isin(warehouses)]
fdf = fdf[fdf["route_type"].isin(route_types)]
fdf = fdf[fdf["vehicle_type"].isin(vehicle_types)]

if driver != "All":
    fdf = fdf[fdf["driver_name"] == driver]

if len(fdf) == 0:
    st.warning("No data for selected filters")
    st.stop()

# kpi calculations
total = len(fdf)
delivered = len(fdf[fdf["delivery_status"] == "Delivered"])
success_rate = delivered / total * 100
delay_rate = fdf["is_delayed"].mean() * 100
avg_delay = fdf["delay_hours"].mean()
avg_rating = fdf["customer_rating"].mean()

# kpi cards
col1, col2, col3, col4, col5 = st.columns(5)
col1.metric("Total Shipments", total)
col2.metric("Success Rate %", round(success_rate, 2))
col3.metric("Delay Rate %", round(delay_rate, 2))
col4.metric("Avg Delay Hours", round(avg_delay, 2))
col5.metric("Avg Rating", round(avg_rating, 2))

# chart 1 - delivery status
st.subheader("Delivery Status Distribution")
status_data = fdf["delivery_status"].value_counts().reset_index()
status_data.columns = ["delivery_status", "shipments"]
fig1 = px.bar(status_data, x="delivery_status", y="shipments")
st.plotly_chart(fig1)

# chart 2 - delay rate by route type
st.subheader("Delay Rate by Route Type")
route_data = fdf.groupby("route_type")["is_delayed"].mean().reset_index()
route_data["delay_rate"] = route_data["is_delayed"] * 100
fig2 = px.bar(route_data, x="route_type", y="delay_rate")
st.plotly_chart(fig2)

# chart 3 - delay rate by warehouse
st.subheader("Delay Rate by Warehouse")
warehouse_data = fdf.groupby("warehouse_name")["is_delayed"].mean().reset_index()
warehouse_data["delay_rate"] = warehouse_data["is_delayed"] * 100
warehouse_data = warehouse_data.sort_values("delay_rate")
fig3 = px.bar(warehouse_data, x="warehouse_name", y="delay_rate")
st.plotly_chart(fig3)

# chart 4 - monthly delay trend
st.subheader("Monthly Delay Trend")
monthly_data = fdf.groupby(["month", "month_name"])["is_delayed"].mean().reset_index()
monthly_data = monthly_data.sort_values("month")
monthly_data["delay_rate"] = monthly_data["is_delayed"] * 100
fig4 = px.line(monthly_data, x="month_name", y="delay_rate", markers=True)
st.plotly_chart(fig4)

# chart 5 - avg rating by delivery status
st.subheader("Avg Customer Rating by Delivery Status")
rating_data = fdf.groupby("delivery_status")["customer_rating"].mean().reset_index()
fig5 = px.bar(rating_data, x="delivery_status", y="customer_rating")
st.plotly_chart(fig5)

# chart 6 - delay rate by vehicle type
st.subheader("Delay Rate by Vehicle Type")
vehicle_data = fdf.groupby("vehicle_type")["is_delayed"].mean().reset_index()
vehicle_data["delay_rate"] = vehicle_data["is_delayed"] * 100
fig6 = px.bar(vehicle_data, x="vehicle_type", y="delay_rate")
st.plotly_chart(fig6)

# chart 7 - delay rate by priority
st.subheader("Delay Rate by Priority")
priority_data = fdf.groupby("priority")["is_delayed"].mean().reset_index()
priority_data["delay_rate"] = priority_data["is_delayed"] * 100
fig7 = px.bar(priority_data, x="priority", y="delay_rate")
st.plotly_chart(fig7)

# top drivers table
st.subheader("Top Drivers by Customer Rating")
driver_data = fdf.groupby("driver_name").agg(
    shipments=("shipment_id", "count"),
    delay_rate=("is_delayed", "mean"),
    avg_rating=("customer_rating", "mean")
).reset_index()
driver_data = driver_data[driver_data["shipments"] >= 20]
driver_data["delay_rate"] = driver_data["delay_rate"] * 100
driver_data = driver_data.sort_values("avg_rating", ascending=False).head(10)
st.dataframe(driver_data)

# filtered data table
st.subheader("Filtered Data")
st.dataframe(fdf.head(20))