-- =========================================
-- Projeto SQL 1 — Criação das tabelas Olist
-- =========================================
CREATE SCHEMA IF NOT EXISTS olist;

CREATE TABLE olist.customers (
    customer_id               VARCHAR(32) PRIMARY KEY,
    customer_unique_id        VARCHAR(32),
    customer_zip_code_prefix  VARCHAR(5),
    customer_city             VARCHAR(100),
    customer_state            CHAR(2)
);

CREATE TABLE olist.orders (
    order_id                       VARCHAR(32) PRIMARY KEY,
    customer_id                    VARCHAR(32),
    order_status                   VARCHAR(20),
    order_purchase_timestamp       TIMESTAMP,
    order_approved_at              TIMESTAMP,
    order_delivered_carrier_date   TIMESTAMP,
    order_delivered_customer_date  TIMESTAMP,
    order_estimated_delivery_date  TIMESTAMP
);

CREATE TABLE olist.order_items (
    order_id             VARCHAR(32),
    order_item_id        INT,
    product_id           VARCHAR(32),
    seller_id            VARCHAR(32),
    shipping_limit_date  TIMESTAMP,
    price                NUMERIC(10,2),
    freight_value        NUMERIC(10,2),
    PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE olist.order_payments (
    order_id              VARCHAR(32),
    payment_sequential    INT,
    payment_type          VARCHAR(20),
    payment_installments  INT,
    payment_value         NUMERIC(10,2),
    PRIMARY KEY (order_id, payment_sequential)
);

CREATE TABLE olist.order_reviews (
    review_id                VARCHAR(32),
    order_id                 VARCHAR(32),
    review_score             INT,
    review_comment_title     TEXT,
    review_comment_message   TEXT,
    review_creation_date     TIMESTAMP,
    review_answer_timestamp  TIMESTAMP
);

CREATE TABLE olist.products (
    product_id                  VARCHAR(32) PRIMARY KEY,
    product_category_name       VARCHAR(100),
    product_name_lenght         INT,
    product_description_lenght  INT,
    product_photos_qty          INT,
    product_weight_g            INT,
    product_length_cm           INT,
    product_height_cm           INT,
    product_width_cm            INT
);

CREATE TABLE olist.sellers (
    seller_id               VARCHAR(32) PRIMARY KEY,
    seller_zip_code_prefix  VARCHAR(5),
    seller_city             VARCHAR(100),
    seller_state            CHAR(2)
);

CREATE TABLE olist.geolocation (
    geolocation_zip_code_prefix  VARCHAR(5),
    geolocation_lat              NUMERIC(18,15),
    geolocation_lng              NUMERIC(18,15),
    geolocation_city             VARCHAR(100),
    geolocation_state            CHAR(2)
);

CREATE TABLE olist.category_translation (
    product_category_name          VARCHAR(100) PRIMARY KEY,
    product_category_name_english  VARCHAR(100)
);

-- =========================================
-- Carga dos dados (COPY lê o CSV direto para a tabela)
-- =========================================
COPY olist.customers            FROM 'C:/dados/olist/olist_customers_dataset.csv'        WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
COPY olist.orders               FROM 'C:/dados/olist/olist_orders_dataset.csv'           WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
COPY olist.order_items          FROM 'C:/dados/olist/olist_order_items_dataset.csv'      WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
COPY olist.order_payments       FROM 'C:/dados/olist/olist_order_payments_dataset.csv'   WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
COPY olist.order_reviews        FROM 'C:/dados/olist/olist_order_reviews_dataset.csv'    WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
COPY olist.products             FROM 'C:/dados/olist/olist_products_dataset.csv'         WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
COPY olist.sellers              FROM 'C:/dados/olist/olist_sellers_dataset.csv'          WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
COPY olist.geolocation          FROM 'C:/dados/olist/olist_geolocation_dataset.csv'      WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
COPY olist.category_translation FROM 'C:/dados/olist/product_category_name_translation.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');