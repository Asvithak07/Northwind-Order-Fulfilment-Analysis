-- ============================================================
-- ADVANCED ANALYSIS
-- ============================================================

-- QUESTION 8: For each category, what is the late rate and its rank?

SELECT
    CATEGORY_NAME,
    TOTAL_SHIPPED_ORDERS,
    TOTAL_LATE_ORDERS,
    LATE_RATE,
    RANK() OVER (ORDER BY LATE_RATE DESC) AS LATE_RATE_RANK
FROM
(
    SELECT
        C.CATEGORY_NAME,

        COUNT(DISTINCT O.ORDER_ID) AS TOTAL_SHIPPED_ORDERS,

        COUNT(DISTINCT CASE
            WHEN O.SHIPPED_DATE > O.REQUIRED_DATE
            THEN O.ORDER_ID
        END) AS TOTAL_LATE_ORDERS,

        ROUND(
            COUNT(DISTINCT CASE
                WHEN O.SHIPPED_DATE > O.REQUIRED_DATE
                THEN O.ORDER_ID
            END) * 100.0
            / COUNT(DISTINCT O.ORDER_ID),
            2
        ) AS LATE_RATE

    FROM CATEGORIES C
    JOIN PRODUCTS P
        ON C.CATEGORY_ID = P.CATEGORY_ID
    JOIN ORDER_DETAILS OD
        ON P.PRODUCT_ID = OD.PRODUCT_ID
    JOIN ORDERS O
        ON OD.ORDER_ID = O.ORDER_ID

    WHERE O.SHIPPED_DATE IS NOT NULL

    GROUP BY C.CATEGORY_NAME
) AS CATEGORY_ANALYSIS

ORDER BY LATE_RATE_RANK;

-- QUESTION 9: Which orders have not shipped yet, 
-- and how many days overdue are they?
-- NOTE: 30 May 1998 is used as an assumed reference date
-- to calculate overdue days for historical unshipped orders.

SELECT
    ORDER_ID,
    ORDER_DATE,
    REQUIRED_DATE,
    DATE '1998-05-30' - REQUIRED_DATE AS DAYS_OVERDUE
FROM ORDERS
WHERE SHIPPED_DATE IS NULL
ORDER BY DAYS_OVERDUE DESC;

-- CREATION OF SLA TARGET TABLE
CREATE TABLE IF NOT EXISTS sla_targets (
    shipper_id INT PRIMARY KEY,
    target_days INT NOT NULL
);

-- INSERT SLA TARGET VALUES
-- The SLA targets below (3, 4 and 5 days) are
-- business assumptions created for this analysis.
-- They are not official Northwind service agreements.

INSERT INTO sla_targets (shipper_id, target_days)
VALUES
    (1, 3),
    (2, 4),
    (3, 5)
ON CONFLICT (shipper_id)
DO UPDATE SET
    target_days = EXCLUDED.target_days;

select * from sla_targets;


-- 7.4 SHIPPER PERFORMANCE AGAINST SLA TARGETS

SELECT
    S.COMPANY_NAME AS SHIPPER_NAME,
    ST.TARGET_DAYS,

    COUNT(V.ORDER_ID) AS TOTAL_SHIPPED_ORDERS,
    COUNT(
        CASE WHEN V.DAYS_TO_SHIP > ST.TARGET_DAYS THEN 1
        END
    ) AS SLA_BREACHED_ORDERS,

    ROUND(
        COUNT(
            CASE WHEN V.DAYS_TO_SHIP > ST.TARGET_DAYS THEN 1
            END
        ) * 100.0 / COUNT(V.ORDER_ID),2) 
        AS SLA_BREACH_RATE
FROM V_ORDER_FULFILMENT V

JOIN ORDERS O
    ON V.ORDER_ID = O.ORDER_ID

JOIN SHIPPERS S
    ON O.SHIP_VIA = S.SHIPPER_ID

JOIN SLA_TARGETS ST
    ON S.SHIPPER_ID = ST.SHIPPER_ID

WHERE V.DAYS_TO_SHIP IS NOT NULL

GROUP BY
    S.SHIPPER_ID,
    S.COMPANY_NAME,
    ST.TARGET_DAYS

ORDER BY SLA_BREACH_RATE DESC;

-- MONTHLY LATE SHIPMENT RATE ANALYSIS FOR EXCEL CHART

SELECT
    DATE_TRUNC('month', O.ORDER_DATE)::DATE AS ORDER_MONTH,

    COUNT(CASE
        WHEN V.LATE_FLAG = TRUE THEN 1
    END) AS LATE_ORDERS,

    COUNT(CASE
        WHEN V.LATE_FLAG IS NOT NULL THEN 1
    END) AS TOTAL_SHIPPED_ORDERS,

    ROUND(
        COUNT(CASE
            WHEN V.LATE_FLAG = TRUE THEN 1
        END) * 100.0
        /
        COUNT(CASE
            WHEN V.LATE_FLAG IS NOT NULL THEN 1
        END),
        2
    ) AS LATE_RATE

FROM ORDERS O
JOIN V_ORDER_FULFILMENT V
    ON O.ORDER_ID = V.ORDER_ID

GROUP BY DATE_TRUNC('month', O.ORDER_DATE)
ORDER BY ORDER_MONTH;