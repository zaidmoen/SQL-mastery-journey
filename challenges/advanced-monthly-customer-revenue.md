# Advanced SQL Challenge — Monthly Customer Revenue

## Problem

A company stores its sales in three tables:

- `customers`: one row per customer.
- `orders`: one row per order. Only orders with status `'completed'` count as sales.
- `order_items`: one row per product line in an order. A line's gross amount is `quantity * unit_price`.
- `refunds`: one row per refund transaction. A refund can be partial, and an order can have multiple refunds.

Write a PostgreSQL query that returns, for every month and customer who placed at least **two completed orders** in that month:

1. The number of completed orders.
2. Gross sales before refunds.
3. Total refunds.
4. Net revenue (`gross sales - refunds`).
5. The customer's net revenue in the current month and previous two calendar months.
6. The customer's rank within that month by net revenue.

Include only customers whose **three-month net revenue is greater than 1,000**. Keep ties in the ranking, so two customers with equal net revenue receive the same rank.

Important details:

- Count each order once, even when it contains several item rows or several refund rows.
- Refunds must be assigned to the month in which the original order was placed, not the month in which the refund was issued.
- The rolling calculation must use calendar months. If a customer has no sales in a month, that month contributes zero.
- Return one row per eligible customer per month, ordered by month and rank.

## Assumed schema

```sql
customers (
    customer_id   bigint PRIMARY KEY,
    customer_name text NOT NULL
);

orders (
    order_id     bigint PRIMARY KEY,
    customer_id  bigint NOT NULL REFERENCES customers(customer_id),
    order_date   date NOT NULL,
    status       text NOT NULL
);

order_items (
    order_item_id bigint PRIMARY KEY,
    order_id      bigint NOT NULL REFERENCES orders(order_id),
    quantity      integer NOT NULL,
    unit_price    numeric(12, 2) NOT NULL
);

refunds (
    refund_id   bigint PRIMARY KEY,
    order_id    bigint NOT NULL REFERENCES orders(order_id),
    refund_date date NOT NULL,
    amount      numeric(12, 2) NOT NULL
);
```

## Solution (PostgreSQL)

```sql
WITH completed_orders AS (
    -- Reduce each order to one row before joining items and refunds.
    SELECT
        o.order_id,
        o.customer_id,
        date_trunc('month', o.order_date)::date AS order_month
    FROM orders AS o
    WHERE o.status = 'completed'
),
order_amounts AS (
    -- Aggregate items and refunds separately to prevent join fan-out.
    SELECT
        co.order_id,
        co.customer_id,
        co.order_month,
        COALESCE(items.gross_amount, 0) AS gross_amount,
        COALESCE(refunds.refund_amount, 0) AS refund_amount
    FROM completed_orders AS co
    LEFT JOIN (
        SELECT
            oi.order_id,
            SUM(oi.quantity * oi.unit_price) AS gross_amount
        FROM order_items AS oi
        GROUP BY oi.order_id
    ) AS items
        ON items.order_id = co.order_id
    LEFT JOIN (
        SELECT
            r.order_id,
            SUM(r.amount) AS refund_amount
        FROM refunds AS r
        GROUP BY r.order_id
    ) AS refunds
        ON refunds.order_id = co.order_id
),
monthly_customer_revenue AS (
    SELECT
        customer_id,
        order_month,
        COUNT(*) AS completed_order_count,
        SUM(gross_amount) AS gross_sales,
        SUM(refund_amount) AS total_refunds,
        SUM(gross_amount - refund_amount) AS net_revenue
    FROM order_amounts
    GROUP BY customer_id, order_month
),
customer_months AS (
    -- Create a continuous month series for each customer.
    -- Missing revenue months will be filled with zero.
    SELECT
        c.customer_id,
        m.month_start::date AS order_month
    FROM customers AS c
    CROSS JOIN (
        SELECT generate_series(
            (SELECT MIN(order_month) FROM monthly_customer_revenue),
            (SELECT MAX(order_month) FROM monthly_customer_revenue),
            interval '1 month'
        ) AS month_start
    ) AS m
),
monthly_with_zeros AS (
    SELECT
        cm.customer_id,
        cm.order_month,
        COALESCE(mcr.completed_order_count, 0) AS completed_order_count,
        COALESCE(mcr.gross_sales, 0) AS gross_sales,
        COALESCE(mcr.total_refunds, 0) AS total_refunds,
        COALESCE(mcr.net_revenue, 0) AS net_revenue
    FROM customer_months AS cm
    LEFT JOIN monthly_customer_revenue AS mcr
        ON mcr.customer_id = cm.customer_id
       AND mcr.order_month = cm.order_month
),
rolling_revenue AS (
    SELECT
        customer_id,
        order_month,
        completed_order_count,
        gross_sales,
        total_refunds,
        net_revenue,
        SUM(net_revenue) OVER (
            PARTITION BY customer_id
            ORDER BY order_month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) AS three_month_net_revenue
    FROM monthly_with_zeros
),
ranked_monthly_revenue AS (
    SELECT
        customer_id,
        order_month,
        completed_order_count,
        gross_sales,
        total_refunds,
        net_revenue,
        three_month_net_revenue,
        RANK() OVER (
            PARTITION BY order_month
            ORDER BY net_revenue DESC
        ) AS revenue_rank
    FROM rolling_revenue
    WHERE completed_order_count >= 2
)
SELECT
    c.customer_name,
    r.order_month,
    r.completed_order_count,
    r.gross_sales,
    r.total_refunds,
    r.net_revenue,
    r.three_month_net_revenue,
    r.revenue_rank
FROM ranked_monthly_revenue AS r
JOIN customers AS c
    ON c.customer_id = r.customer_id
WHERE r.three_month_net_revenue > 1000
ORDER BY r.order_month, r.revenue_rank, c.customer_name;
```

## Why this solution works

1. **One row per order first:** Items and refunds are aggregated independently. Joining raw item and refund rows directly could multiply amounts when an order has multiple rows in both tables.
2. **Refund timing:** Refunds are grouped by `order_id`, then attached to the original order. The order's month therefore determines which monthly revenue receives the refund.
3. **Calendar-month window:** A month series is generated for every customer. The window frame of two preceding rows now means the current and previous two calendar months, including zero-revenue months.
4. **Correct filter order:** The rolling total is calculated before filtering to customers with at least two orders in a month. Otherwise, filtering first would remove zero-order months and break the rolling window.
5. **Ties:** `RANK()` gives equal net revenues the same rank and leaves gaps after ties.

## Complexity notes

The query scans and aggregates the order lines and refunds once, then calculates window values over the customer-month grid. The grid can become large for a long-running business with many customers. In production, a calendar table and a customer activity range can reduce the number of generated rows.

Useful indexes include:

```sql
CREATE INDEX ON orders (status, order_date, customer_id);
CREATE INDEX ON order_items (order_id);
CREATE INDEX ON refunds (order_id);
```
