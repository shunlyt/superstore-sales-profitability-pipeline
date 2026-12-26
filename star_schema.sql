CREATE DATABASE IF NOT EXISTS superstore_dw;
USE superstore_dw;

-- Dimension tables
CREATE TABLE IF NOT EXISTS dim_date (
    date_key INT PRIMARY KEY,
    full_date DATE NOT NULL UNIQUE,
    year INT NOT NULL,
    quarter TINYINT NOT NULL,
    month TINYINT NOT NULL,
    month_name VARCHAR(15) NOT NULL,
    day_of_month TINYINT NOT NULL
);

CREATE TABLE IF NOT EXISTS dim_customer (
    customer_key INT AUTO_INCREMENT PRIMARY KEY,
    customer_id VARCHAR(50) NOT NULL UNIQUE,
    customer_name VARCHAR(150),
    segment VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS dim_product (
    product_key INT AUTO_INCREMENT PRIMARY KEY,
    product_id VARCHAR(50) NOT NULL UNIQUE,
    product_name VARCHAR(255),
    category VARCHAR(100),
    sub_category VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS dim_location (
    location_key INT AUTO_INCREMENT PRIMARY KEY,
    country VARCHAR(100),
    region VARCHAR(50),
    state VARCHAR(100),
    city VARCHAR(100),
    postal_code VARCHAR(20),
    UNIQUE KEY uq_location (country, region, state, city, postal_code)
);

-- Fact table
CREATE TABLE IF NOT EXISTS fact_sales (
    sales_key BIGINT AUTO_INCREMENT PRIMARY KEY,
    row_id INT,
    order_id VARCHAR(50) NOT NULL,
    order_date_key INT NOT NULL,
    ship_date_key INT,
    customer_key INT NOT NULL,
    product_key INT NOT NULL,
    location_key INT NOT NULL,
    ship_mode VARCHAR(50),
    sales DECIMAL(12, 2) NOT NULL,
    quantity INT NOT NULL,
    discount DECIMAL(5, 4) NOT NULL DEFAULT 0,
    profit DECIMAL(12, 2) NOT NULL,
    profit_margin DECIMAL(8, 4),
    is_loss_making BOOLEAN NOT NULL DEFAULT FALSE,
    is_high_discount BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_fact_order_date FOREIGN KEY (order_date_key) REFERENCES dim_date(date_key),
    CONSTRAINT fk_fact_ship_date FOREIGN KEY (ship_date_key) REFERENCES dim_date(date_key),
    CONSTRAINT fk_fact_customer FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key),
    CONSTRAINT fk_fact_product FOREIGN KEY (product_key) REFERENCES dim_product(product_key),
    CONSTRAINT fk_fact_location FOREIGN KEY (location_key) REFERENCES dim_location(location_key)
);