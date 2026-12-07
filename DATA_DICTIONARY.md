# Retail Sales & Profitability — Practice data

All records are synthetic, generated for portfolio practice. No real business or customer information. Currency: INR. Period: January–December 2025. Each sales row represents one single-product order.

- `sales.csv`: order_id (unique), order_date (ISO date), customer_id (repeatable), product_id (foreign key), region, city, channel, quantity, unit_price (before discount), discount_pct (whole number; 10 means 10%), order_status (Completed, Returned, Cancelled).
- `products.csv`: product_id (unique), product_name, category, list_price, unit_cost (assumed constant during period).
- `budget.csv`: one row per month_start, region, category; revenue_target and gross_profit_target in INR.

## Analysis rules
Include Completed orders only for recognized revenue, cost and gross profit. Exclude cancelled and returned orders (simplified assumption: full reversals; no return handling costs). Gross sales = quantity × unit_price; discount = gross sales × discount_pct / 100; net revenue = gross sales − discount; COGS = quantity × unit_cost; gross profit = net revenue − COGS. Gross margin = gross profit / net revenue. Compare targets only at month–region–category grain or higher. Do not sum a repeated target after joining it to individual orders. No operating expenses or taxes are supplied, so do not label gross profit as net profit.

## Suggested deliverables
Excel analysis and pivot tables, MySQL queries, Power BI dashboard, dashboard screenshot, README with method, findings and recommendations.
