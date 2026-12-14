CREATE DATABASE IF NOT EXISTS novaretail_analytics;
USE novaretail_analytics;

CREATE TABLE customers (
  customer_id VARCHAR(10) PRIMARY KEY,
  signup_date DATE,
  city VARCHAR(50),
  state VARCHAR(50),
  gender VARCHAR(30),
  age_group VARCHAR(10)
);

CREATE TABLE campaigns (
  campaign_id INT PRIMARY KEY,
  campaign_name VARCHAR(100),
  platform VARCHAR(50),
  channel VARCHAR(50),
  start_date DATE,
  end_date DATE,
  planned_budget_inr DECIMAL(12,2)
);

CREATE TABLE leads (
  lead_id VARCHAR(10) PRIMARY KEY,
  customer_id VARCHAR(10),
  campaign_id INT,
  lead_date DATE,
  lead_status VARCHAR(20),
  conversion_date DATE NULL,
  lead_type VARCHAR(50),
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  FOREIGN KEY (campaign_id) REFERENCES campaigns(campaign_id)
);

CREATE TABLE orders (
  order_id VARCHAR(10) PRIMARY KEY,
  customer_id VARCHAR(10),
  order_date DATE,
  order_status VARCHAR(20),
  payment_method VARCHAR(30),
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
  order_item_id VARCHAR(12) PRIMARY KEY,
  order_id VARCHAR(10),
  product_name VARCHAR(100),
  quantity INT,
  unit_price_inr DECIMAL(10,2),
  discount_pct DECIMAL(4,2),
  FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

CREATE TABLE ad_spend (
  spend_id VARCHAR(20) PRIMARY KEY,
  campaign_id INT,
  spend_date DATE,
  spend_inr DECIMAL(12,2),
  impressions INT,
  clicks INT,
  FOREIGN KEY (campaign_id) REFERENCES campaigns(campaign_id)
);
