# LogiTrack: Supply Chain & Logistics Performance Analytics

## Project Objective
The objective of this project is to analyse logistics data to understand delivery performance, find the reasons for delays, and give business recommendations to improve delivery success and customer satisfaction.

## Tools Used
- Python (Pandas, Matplotlib, Seaborn)
- MySQL
- SQLAlchemy and PyMySQL
- Streamlit and Plotly
- VS Code and MySQL Workbench

## Dataset
The dataset has 7 tables:
- warehouses - 15 rows
- drivers - 75 rows
- vehicles - 45 rows
- routes - 150 rows
- shipments - 3000 rows
- deliveries - 3000 rows
- feedback - 3000 rows

Shipments data is from January 2024 to December 2025.

## Project Steps
1. Loaded and understood all 7 CSV files.
2. Checked data quality - null values, duplicates, primary keys, foreign keys, categories and numeric ranges.
3. Cleaned the data - converted 4 date columns from text to datetime.
4. Created MySQL database `logitrack` with 7 tables using primary keys and foreign keys.
5. Loaded cleaned data into MySQL using Python.
6. Did feature engineering and created a master table with 3000 rows and 42 columns.
7. Did EDA to answer 7 business questions.
8. Did statistical analysis - summary statistics, correlation heatmap and t-test.
9. Wrote 10 SQL analysis queries.
10. Built a Streamlit dashboard connected to MySQL with filters, KPI cards and charts.

## Key Findings
- Total shipments: 3000
- Delivery success rate: 74.4%
- On-time rate: only 34.7% of delivered shipments were on time. Delivered means completed, not on time.
- 64.6% of all shipments were delayed.
- Average delay for delayed shipments: 9.91 hours.
- Average customer rating: 3.89 out of 5.
- Express routes had the highest delay rate (69.0%), so Express is not faster than Standard or Economy.
- Hyderabad to Delhi was the worst route with 93.3% delayed shipments, but it had only 15 shipments.
- Driver experience had almost no effect on delays. Correlation between experience and delay was -0.027.
- Bike was the most efficient vehicle type with 63.1% delay rate and 53.9% average load.
- Customer rating was highest for Delivered shipments (4.35) and lowest for Cancelled shipments (1.91).
- Delay and customer rating had a negative correlation of -0.33.
- On-time delivered shipments had average rating 4.58 and late delivered shipments had 4.23. The t-test p-value was very small, so this difference is statistically significant.
- There was no strong seasonal pattern. December had the lowest delay rate (57.0%) and April had the highest (68.9%).
- Warehouse_4 Hyderabad performed best with 60.4% delay rate. Warehouse_12 Kochi performed worst with 68.1%. All warehouses were above 60%, so delays are a system-wide problem.
- High priority shipments were not faster. They had 65.45% delay rate, similar to Medium and Low priority.
- Average vehicle load was only about 47%, so vehicle capacity is not used fully.

## Business Recommendations
1. Fix Express and High priority handling first, because customers expect faster delivery but results show no benefit.
2. Monitor worst routes like Hyderabad to Delhi and Ahmedabad to Kochi separately.
3. Improve the overall delivery process instead of only blaming drivers, because delays are high for all driver experience levels.
4. Reduce cancellations and severe delays, because they give very low customer ratings.
5. Improve vehicle load planning to use capacity better.
6. Track on-time rate separately from delivery success rate in daily reports.

## Limitations
- 252 shipments were assigned to drivers before their join dates. These rows were kept and documented instead of deleting them, because deleting would remove related deliveries and feedback also.
- Some route distances do not match real-world distances, so the dataset looks like sample/synthetic data.
- Cancelled and In-Transit shipments also have feedback ratings, which may not happen in real business data.

## How to Run Dashboard
1. Start MySQL server.
2. Activate virtual environment.
3. Run the Streamlit app:

```bash
streamlit run Dashboard/app.py
```

4. Enter MySQL root password in the sidebar. Password is not saved in the code.

## Conclusion
LogiTrack shows that delivery completion is 74.4%, but on-time performance is weak. Delays are present across routes, warehouses, vehicles and driver experience levels. The main improvement area is the delivery system and priority handling, not only individual drivers.