# NovaRetail Marketing & Sales Analytics — Dataset

All data is synthetic and created for learning. Currency is INR (₹). Date range: 1 Jan–31 Mar 2025.

## Files
- customers.csv: customer profile and signup details
- campaigns.csv: campaign metadata and planned budgets
- leads.csv: marketing leads and their current status
- orders.csv: order headers and statuses
- order_items.csv: products and line-item pricing/discounts
- ad_spend.csv: daily campaign spend, impressions and clicks
- schema_mysql.sql: MySQL 8.0 table creation script

## Suggested import order
1. Run schema_mysql.sql in MySQL Workbench.
2. Import customers.csv and campaigns.csv.
3. Import leads.csv and orders.csv.
4. Import order_items.csv and ad_spend.csv.

## Important metric definitions for this project
- Completed-order revenue: sum of quantity * unit_price_inr * (1 - discount_pct) for orders whose order_status = 'Completed'.
- Lead conversion rate: distinct customers with at least one converted lead / distinct customers represented in leads. We will discuss alternative definitions before using this metric.
- Cost per lead (CPL): ad spend / leads. This is a campaign-level proxy; lead attribution rules must be checked.
- Return on ad spend (ROAS): attributed revenue / ad spend. We do not yet have a reliable order-to-campaign attribution key, so do not claim campaign ROAS from this dataset without stating and justifying an attribution approach.
