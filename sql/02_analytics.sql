CREATE OR REPLACE VIEW analytics.vw_order_items_base AS
SELECT
    o.order_id,
    i.order_item_id,
    c.customer_unique_id,
    i.product_id,
    i.seller_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    i.price,
    i.freight_value,
    (i.price + i.freight_value) AS gross_item_value
FROM raw.order_items AS i
INNER JOIN raw.orders AS o
    ON i.order_id = o.order_id
INNER JOIN raw.customers AS c
    ON o.customer_id = c.customer_id;


CREATE OR REPLACE VIEW analytics.vw_orders_summary AS
SELECT
    o.order_id,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    COUNT(i.order_item_id) AS items_count,
    COALESCE(SUM(i.price), 0) AS total_products_price,
    COALESCE(SUM(i.freight_value), 0) AS total_freight_value,
    COALESCE(SUM(i.price + i.freight_value), 0) AS total_order_value
FROM raw.orders AS o
INNER JOIN raw.customers AS c
    ON o.customer_id = c.customer_id
LEFT JOIN raw.order_items AS i
    ON o.order_id = i.order_id
GROUP BY
    o.order_id,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date;