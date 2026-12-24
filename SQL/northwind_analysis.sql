/*
PROJECT: Late Orders and Slow Shippers
DATABASE: Northwind
DBMS: PostgreSQL
LEVEL: ALL

PURPOSE:
Analyse order fulfilment, shipping performance,
freight costs and product inventory.
*/


-- =====================================================
-- SECTION 1: DATABASE INSPECTION
-- =====================================================

-- 1.1 ROW COUNTS: MAIN TABLES
-- Purpose: Check the number of records in each table.

SELECT
    'customers' AS table_name,
    COUNT(*) AS total_rows
FROM customers
UNION ALL
SELECT 'employees', COUNT(*) FROM employees
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_details', COUNT(*) FROM order_details
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'shippers', COUNT(*) FROM shippers
UNION ALL
SELECT 'suppliers', COUNT(*) FROM suppliers
ORDER BY table_name;


-- 1.2 ROW COUNTS: REMAINING TABLES
-- Purpose: Complete the row-count inspection for all 14 tables.

SELECT
    'categories' AS table_name,
    COUNT(*) AS total_rows
FROM categories
UNION ALL
SELECT 'customer_customer_demo', COUNT(*) FROM customer_customer_demo
UNION ALL
SELECT 'customer_demographics', COUNT(*) FROM customer_demographics
UNION ALL
SELECT 'employee_territories', COUNT(*) FROM employee_territories
UNION ALL
SELECT 'region', COUNT(*) FROM region
UNION ALL
SELECT 'territories', COUNT(*) FROM territories
UNION ALL
SELECT 'us_states', COUNT(*) FROM us_states
ORDER BY table_name;


-- =====================================================
-- SECTION 2: DATA QUALITY CHECKS
-- =====================================================

-- Purpose: Identify missing values in important columns.

SELECT
    COUNT(*) AS TOTAL_ORDERS,

    COUNT(CASE
        WHEN CUSTOMER_ID IS NULL THEN 1
    END) AS MISSING_CUSTOMER,

    COUNT(CASE
        WHEN EMPLOYEE_ID IS NULL THEN 1
    END) AS MISSING_EMPLOYEE,

    COUNT(CASE
        WHEN ORDER_DATE IS NULL THEN 1
    END) AS MISSING_ORDER_DATE,

    COUNT(CASE
        WHEN REQUIRED_DATE IS NULL THEN 1
    END) AS MISSING_REQUIRED_DATE,

    COUNT(CASE
        WHEN SHIPPED_DATE IS NULL THEN 1
    END) AS MISSING_SHIPPED_DATE,

    COUNT(CASE
        WHEN SHIP_VIA IS NULL THEN 1
    END) AS MISSING_SHIPPER,

    COUNT(CASE
        WHEN FREIGHT IS NULL THEN 1
    END) AS MISSING_FREIGHT

FROM ORDERS;


-- =====================================================
-- SECTION 3: CORE ANALYSIS
-- =====================================================

-- 3.1 MONTHLY ORDER COUNT AND ORDER VALUE
-- Purpose: Analyse monthly order trends and revenue.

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



-- 3.2 QUESTION 2: SHARE OF SHIPPED ORDERS THAT WERE LATE
-- Purpose: Calculate late and on-time shipment percentages.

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


-- 3.3 QUESTION 3: SHIPPER PERFORMANCE
-- Purpose: Compare shippers based on late rate and average freight.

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


-- 3.4 QUESTION 4: FREIGHT BY COUNTRY
-- Purpose: Identify countries with the highest average freight per order.

SELECT
    ship_country,
    COUNT(order_id) AS total_orders,
    ROUND(SUM(freight)::numeric, 2) AS total_freight,
    ROUND(AVG(freight)::numeric, 2) AS average_freight

FROM orders

WHERE ship_country IS NOT NULL

GROUP BY ship_country

ORDER BY average_freight DESC;



-- =====================================================
-- SECTION 4: STANDARD ANALYSIS
-- =====================================================


-- 4.1 QUESTION 5: EMPLOYEES WITH THE MOST LATE ORDERS
-- Purpose: Identify employees associated with the highest number of late orders.

SELECT e.employee_id, e.first_name, e.last_name,
COUNT(o.order_id) AS total_late_orders
FROM orders o

JOIN employees e
ON o.employee_id = e.employee_id
WHERE o.shipped_date > o.required_date

GROUP BY e.employee_id, e.first_name, e.last_name
HAVING COUNT(o.order_id) > 0
ORDER BY total_late_orders DESC;


-- =====================================================


-- 4.2 QUESTION 6: ACTIVE PRODUCTS BELOW REORDER LEVEL
-- Purpose: Identify active products that need stock replenishment.

SELECT P.PRODUCT_ID, P.PRODUCT_NAME,P.UNITS_IN_STOCK, P.REORDER_LEVEL,
S.COMPANY_NAME AS SUPPLIER_NAME
FROM PRODUCTS P
JOIN SUPPLIERS S
ON P.SUPPLIER_ID = S.SUPPLIER_ID
WHERE P.UNITS_IN_STOCK < P.REORDER_LEVEL AND P.DISCONTINUED = 0
ORDER BY P.UNITS_IN_STOCK ASC;


-- =====================================================


-- 4.3 QUESTION 7: CUSTOMERS WITH ABOVE-AVERAGE ORDER VALUE
-- Purpose: Identify customers whose average order value is higher than the overall average.

SELECT C.COMPANY_NAME, COUNT(DISTINCT O.ORDER_ID) AS TOTAL_ORDERS,
ROUND( SUM(OD.UNIT_PRICE * OD.QUANTITY * (1 - OD.DISCOUNT))::NUMERIC / 
COUNT(DISTINCT O.ORDER_ID),2) AS AVERAGE_ORDER_VALUE
FROM ORDERS O

JOIN ORDER_DETAILS OD
ON O.ORDER_ID = OD.ORDER_ID

JOIN CUSTOMERS C
ON O.CUSTOMER_ID = C.CUSTOMER_ID

GROUP BY C.CUSTOMER_ID,C.COMPANY_NAME

HAVING SUM(OD.UNIT_PRICE * OD.QUANTITY * (1 - OD.DISCOUNT)) /
COUNT(DISTINCT O.ORDER_ID) >
    ( SELECT AVG(ORDER_VALUE) FROM (
         SELECT O2.ORDER_ID,
                SUM(OD2.UNIT_PRICE * OD2.QUANTITY * (1 - OD2.DISCOUNT)) AS ORDER_VALUE
            FROM ORDERS O2
            JOIN ORDER_DETAILS OD2
            ON O2.ORDER_ID = OD2.ORDER_ID
            GROUP BY O2.ORDER_ID) AS ORDER_TOTALS)
ORDER BY AVERAGE_ORDER_VALUE DESC;


-- =====================================================
-- SECTION 5: VIEW CREATION
-- =====================================================


-- 5.1 CREATE VIEW: V_ORDER_FULFILMENT
-- Purpose: Create a reusable view containing order value,
-- shipping duration, late status, shipper and employee details.


CREATE OR REPLACE VIEW v_order_fulfilment AS
SELECT O.ORDER_ID,

COALESCE( ROUND(
            SUM(OD.UNIT_PRICE * OD.QUANTITY * (1 - OD.DISCOUNT))::NUMERIC,2), 0) 
AS ORDER_VALUE,

O.SHIPPED_DATE - O.ORDER_DATE AS DAYS_TO_SHIP,

CASE
	WHEN O.SHIPPED_DATE IS NULL THEN NULL
	WHEN O.SHIPPED_DATE > O.REQUIRED_DATE THEN TRUE
	ELSE FALSE
END AS LATE_FLAG,

S.COMPANY_NAME AS SHIPPER_NAME,

CONCAT_WS(' ', E.FIRST_NAME, E.LAST_NAME) AS EMPLOYEE_NAME

FROM ORDERS O

LEFT JOIN ORDER_DETAILS OD
ON O.ORDER_ID = OD.ORDER_ID

LEFT JOIN SHIPPERS S
ON O.SHIP_VIA = S.SHIPPER_ID

LEFT JOIN EMPLOYEES E
ON O.EMPLOYEE_ID = E.EMPLOYEE_ID

GROUP BY O.ORDER_ID,O.ORDER_DATE,
O.SHIPPED_DATE, O.REQUIRED_DATE,
S.COMPANY_NAME,E.FIRST_NAME, E.LAST_NAME;

-- 5.2 VERIFY V_ORDER_FULFILMENT
-- Purpose: Check whether the view contains one row per order.
-- 5.2 VERIFY V_ORDER_FULFILMENT
-- Purpose: Check whether the view contains one row per order.

SELECT
    COUNT(*) AS TOTAL_ROWS,
    COUNT(DISTINCT ORDER_ID) AS UNIQUE_ORDERS
FROM V_ORDER_FULFILMENT;

-- =====================================================


-- 5.3 CREATE VIEW: V_PRODUCT_STOCK
-- Purpose: Create a reusable view containing product stock,
-- supplier and reorder-level information.

CREATE OR REPLACE VIEW v_product_stock AS

SELECT P.PRODUCT_ID,P.PRODUCT_NAME, S.COMPANY_NAME AS SUPPLIER_NAME,P.UNITS_IN_STOCK,
P.UNITS_ON_ORDER, P.REORDER_LEVEL, P.DISCONTINUED

FROM PRODUCTS P

LEFT JOIN SUPPLIERS S
    ON P.SUPPLIER_ID = S.SUPPLIER_ID;

-- VERIFYING 
SELECT *
FROM v_product_stock;

SELECT *
FROM v_product_stock
WHERE UNITS_IN_STOCK < REORDER_LEVEL
  AND DISCONTINUED = 0
ORDER BY UNITS_IN_STOCK ASC;

-- =====================================================
-- SECTION 6: HAVING ANALYSIS
-- =====================================================


-- 6.1 IDENTIFY SLOW SHIPPERS
-- Purpose: Find shippers handling more than 100 orders
-- with a late shipment rate above 5%.


SELECT S.SHIPPER_ID, S.COMPANY_NAME AS SHIPPER_NAME,
COUNT(O.ORDER_ID) AS TOTAL_ORDERS,

SUM(CASE WHEN O.SHIPPED_DATE IS NOT NULL THEN 1
         ELSE 0
    END) AS SHIPPED_ORDERS,
	
SUM(CASE WHEN O.SHIPPED_DATE > O.REQUIRED_DATE THEN 1
        ELSE 0
    END) AS LATE_ORDERS,

ROUND( ( SUM(CASE
                WHEN O.SHIPPED_DATE > O.REQUIRED_DATE THEN 1
                ELSE 0
            END) * 100.0
            /
            NULLIF(
                SUM(CASE
                    WHEN O.SHIPPED_DATE IS NOT NULL THEN 1
                    ELSE 0
                END), 0))::NUMERIC, 2
    )AS LATE_RATE

FROM ORDERS O

JOIN SHIPPERS S
    ON O.SHIP_VIA = S.SHIPPER_ID

GROUP BY
    S.SHIPPER_ID,
    S.COMPANY_NAME

HAVING
    COUNT(O.ORDER_ID) > 100
    AND
    SUM(CASE
        WHEN O.SHIPPED_DATE > O.REQUIRED_DATE THEN 1
        ELSE 0
    END) * 100.0
    /
    NULLIF(
        SUM(CASE
            WHEN O.SHIPPED_DATE IS NOT NULL THEN 1
            ELSE 0
        END), 0
    ) > 5

ORDER BY LATE_RATE DESC;

-- =====================================================
-- END OF STANDARD ANALYSIS
-- =====================================================

-- ============================================================
-- SECTION 7: ADVANCED ANALYSIS
-- ============================================================

-- 7.1 QUESTION 8: CATEGORY-WISE LATE RATE AND RANK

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

-- 7.2 QUESTION 9: UNSHIPPED ORDERS AND OVERDUE DAYS
-- 30 May 1998 is used as an assumed reference date
-- to calculate overdue days for historical unshipped orders.

SELECT
    ORDER_ID,
    ORDER_DATE,
    REQUIRED_DATE,
    DATE '1998-05-30' - REQUIRED_DATE AS DAYS_OVERDUE
FROM ORDERS
WHERE SHIPPED_DATE IS NULL
ORDER BY DAYS_OVERDUE DESC;

-- 7.3 SLA TARGET TABLE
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

-- 7.4 SHIPPER PERFORMANCE AGAINST SLA TARGETS

SELECT
    S.COMPANY_NAME AS SHIPPER_NAME,
    ST.TARGET_DAYS,

    COUNT(V.ORDER_ID) AS TOTAL_SHIPPED_ORDERS,

    COUNT(
        CASE
            WHEN V.DAYS_TO_SHIP > ST.TARGET_DAYS THEN 1
        END
    ) AS SLA_BREACHED_ORDERS,

    ROUND(
        COUNT(
            CASE
                WHEN V.DAYS_TO_SHIP > ST.TARGET_DAYS THEN 1
            END
        ) * 100.0 / COUNT(V.ORDER_ID),
        2
    ) AS SLA_BREACH_RATE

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

-- 7.5 MONTHLY LATE SHIPMENT RATE ANALYSIS FOR EXCEL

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