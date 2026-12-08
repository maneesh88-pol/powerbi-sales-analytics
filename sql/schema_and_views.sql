-- Star schema for sales reporting
CREATE TABLE dim_date (
    date_key DATE PRIMARY KEY,
    year INT,
    quarter INT,
    month INT,
    month_name VARCHAR(20)
);

CREATE TABLE dim_product (
    product_id VARCHAR(50) PRIMARY KEY,
    product_name VARCHAR(200),
    category VARCHAR(100)
);

CREATE TABLE dim_customer (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_segment VARCHAR(100),
    region VARCHAR(100)
);

CREATE TABLE fact_sales (
    order_id VARCHAR(50),
    date_key DATE,
    product_id VARCHAR(50),
    customer_id VARCHAR(50),
    quantity INT,
    revenue DECIMAL(12, 2),
    cost DECIMAL(12, 2),
    returned BOOLEAN
);

CREATE VIEW vw_sales_performance AS
SELECT
    d.year,
    d.month,
    d.month_name,
    c.region,
    c.customer_segment,
    p.category,
    SUM(f.revenue) AS revenue,
    SUM(f.revenue - f.cost) AS profit,
    COUNT(DISTINCT f.order_id) AS order_count,
    SUM(CASE WHEN f.returned THEN 1 ELSE 0 END) AS return_count
FROM fact_sales f
JOIN dim_date d ON f.date_key = d.date_key
JOIN dim_product p ON f.product_id = p.product_id
JOIN dim_customer c ON f.customer_id = c.customer_id
GROUP BY d.year, d.month, d.month_name, c.region, c.customer_segment, p.category;
