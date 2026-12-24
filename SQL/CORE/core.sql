--CORE ANALYSIS

--  QUESTION 1: How many orders and how much order value per month?

SELECT
    DATE_TRUNC('month', O.ORDER_DATE)::DATE AS ORDER_MONTH,
    COUNT(DISTINCT O.ORDER_ID) AS TOTAL_ORDERS,
    ROUND(
        SUM(OD.UNIT_PRICE * OD.QUANTITY * (1 - OD.DISCOUNT))::NUMERIC,
        2
    ) AS TOTAL_ORDER_VALUE
FROM ORDERS O
JOIN ORDER_DETAILS OD
    ON O.ORDER_ID = OD.ORDER_ID
GROUP BY DATE_TRUNC('month', O.ORDER_DATE)
ORDER BY ORDER_MONTH;



-- QUESTION 2: What share of shipped orders went out after the required date?

SELECT COUNT(*) AS total_orders,
SUM(CASE
        WHEN shipped_date IS NOT NULL THEN 1
        ELSE 0
    END) AS shipped_orders,
SUM(CASE
        WHEN shipped_date > required_date THEN 1
        ELSE 0
    END) AS late_orders,
SUM(CASE
        WHEN shipped_date <= required_date THEN 1
        ELSE 0
    END) AS on_time_orders,
ROUND( SUM(CASE 
               WHEN shipped_date > required_date THEN 1
               ELSE 0
           END) * 100.0
       /
        NULLIF(
            SUM(CASE
                WHEN shipped_date IS NOT NULL THEN 1
                ELSE 0
            END), 0
        ),
        2
    ) AS late_percentage,

    ROUND(
        SUM(CASE
            WHEN shipped_date <= required_date THEN 1
            ELSE 0
        END) * 100.0
        /
        NULLIF(
            SUM(CASE
                WHEN shipped_date IS NOT NULL THEN 1
                ELSE 0
            END), 0
        ),
        2
    ) AS on_time_percentage,

    SUM(CASE
        WHEN shipped_date IS NULL THEN 1
        ELSE 0
    END) AS unshipped_orders

FROM orders;


-- QUESTION 3:Which shipper has the highest late rate and average freight?

SELECT
    s.shipper_id,
    s.company_name,

    COUNT(o.order_id) AS total_orders,

    SUM(CASE
        WHEN o.shipped_date IS NOT NULL THEN 1
        ELSE 0
    END) AS shipped_orders,

    SUM(CASE
        WHEN o.shipped_date > o.required_date THEN 1
        ELSE 0
    END) AS late_orders,

    ROUND(
        (
            SUM(CASE
                WHEN o.shipped_date > o.required_date THEN 1
                ELSE 0
            END) * 100.0
            /
            NULLIF(
                SUM(CASE
                    WHEN o.shipped_date IS NOT NULL THEN 1
                    ELSE 0
                END), 0
            )
        )::numeric,
        2
    ) AS late_percentage,

    ROUND(AVG(o.freight)::numeric, 2) AS average_freight

FROM orders o
JOIN shippers s
    ON o.ship_via = s.shipper_id

GROUP BY
    s.shipper_id,
    s.company_name

ORDER BY late_percentage DESC;


-- QUESTION 4: Which countries pay the most freight per order?

SELECT
    ship_country,
    COUNT(order_id) AS total_orders,
    ROUND(SUM(freight)::numeric, 2) AS total_freight,
    ROUND(AVG(freight)::numeric, 2) AS average_freight

FROM orders

WHERE ship_country IS NOT NULL

GROUP BY ship_country

ORDER BY average_freight DESC;
