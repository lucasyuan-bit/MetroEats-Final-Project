-- Final Project Milestone 3
-- Name: Shuai Yuan
-- MetroEats dimensional model DDL
-- Target platform: Google BigQuery

CREATE TABLE IF NOT EXISTS dim_customer (
    customer_key INT64 NOT NULL,                 -- Surrogate key
    customer_id INT64 NOT NULL,                  -- Natural/source key
    first_name STRING,
    last_name STRING,
    email STRING,
    phone STRING,
    zip_code STRING,
    city STRING,
    state STRING,
    loyalty_tier STRING,
    signup_date DATE,
    effective_date DATE NOT NULL,
    expiration_date DATE NOT NULL,
    is_current BOOL NOT NULL,
    PRIMARY KEY (customer_key) NOT ENFORCED
);

CREATE TABLE IF NOT EXISTS dim_restaurant (
    restaurant_key INT64 NOT NULL,               -- Surrogate key
    restaurant_id INT64 NOT NULL,                -- Natural/source key
    restaurant_name STRING,
    cuisine STRING,
    zip_code STRING,
    city STRING,
    state STRING,
    commission_rate NUMERIC,
    is_active BOOL,
    PRIMARY KEY (restaurant_key) NOT ENFORCED
);

CREATE TABLE IF NOT EXISTS dim_menu_item (
    item_key INT64 NOT NULL,                     -- Surrogate key
    item_id INT64 NOT NULL,                      -- Natural/source key
    item_name STRING,
    item_category STRING,
    base_price NUMERIC,
    price_band STRING,
    source_restaurant_id INT64,
    PRIMARY KEY (item_key) NOT ENFORCED
);

CREATE TABLE IF NOT EXISTS dim_driver (
    driver_key INT64 NOT NULL,                   -- Surrogate key
    driver_id INT64 NOT NULL,                    -- Natural/source key
    driver_name STRING,
    vehicle_type STRING,
    region STRING,
    hire_date DATE,
    status STRING,
    tenure_band STRING,
    PRIMARY KEY (driver_key) NOT ENFORCED
);

CREATE TABLE IF NOT EXISTS dim_date (
    date_key INT64 NOT NULL,
    full_date DATE NOT NULL,
    day_of_week INT64 NOT NULL,
    day_name STRING NOT NULL,
    month_number INT64 NOT NULL,
    month_name STRING NOT NULL,
    quarter_number INT64 NOT NULL,
    year INT64 NOT NULL,
    is_weekend BOOL NOT NULL,
    PRIMARY KEY (date_key) NOT ENFORCED
);

CREATE TABLE IF NOT EXISTS fct_order_line (
    order_line_key INT64 NOT NULL,               -- Surrogate fact-row key
    order_id INT64 NOT NULL,                     -- DD: degenerate transaction identifier
    customer_key INT64 NOT NULL,
    restaurant_key INT64 NOT NULL,
    item_key INT64 NOT NULL,
    driver_key INT64 NOT NULL,
    date_key INT64 NOT NULL,
    order_datetime TIMESTAMP NOT NULL,
    payment_method STRING,
    order_status STRING,
    unit_price NUMERIC NOT NULL,
    quantity INT64 NOT NULL,
    line_total NUMERIC NOT NULL,
    discount_amount NUMERIC,
    tip_amount NUMERIC,
    line_count INT64 NOT NULL,
    is_quantity_outlier BOOL NOT NULL,
    PRIMARY KEY (order_line_key) NOT ENFORCED,
    FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key) NOT ENFORCED,
    FOREIGN KEY (restaurant_key) REFERENCES dim_restaurant(restaurant_key) NOT ENFORCED,
    FOREIGN KEY (item_key) REFERENCES dim_menu_item(item_key) NOT ENFORCED,
    FOREIGN KEY (driver_key) REFERENCES dim_driver(driver_key) NOT ENFORCED,
    FOREIGN KEY (date_key) REFERENCES dim_date(date_key) NOT ENFORCED
);
