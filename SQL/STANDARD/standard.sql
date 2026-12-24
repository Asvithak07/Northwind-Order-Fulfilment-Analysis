-- =====================================================
-- STANDARD ANALYSIS
-- =====================================================


-- QUESTION 5: Which employees handle the most late orders?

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


-- QUESTION 6: Which products are below reorder level and still active?

SELECT P.PRODUCT_ID, P.PRODUCT_NAME,P.UNITS_IN_STOCK, P.REORDER_LEVEL,
S.COMPANY_NAME AS SUPPLIER_NAME
FROM PRODUCTS P
JOIN SUPPLIERS S
ON P.SUPPLIER_ID = S.SUPPLIER_ID
WHERE P.UNITS_IN_STOCK < P.REORDER_LEVEL AND P.DISCONTINUED = 0
ORDER BY P.UNITS_IN_STOCK ASC;


-- =====================================================


-- QUESTION 7: Which customers order above the average order value?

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
-- VIEW CREATION
-- =====================================================


-- CREATE VIEW: V_ORDER_FULFILMENT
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


-- VERIFY V_ORDER_FULFILMENT
-- Purpose: Check whether the view contains one row per order.

SELECT
    COUNT(*) AS TOTAL_ROWS,
    COUNT(DISTINCT ORDER_ID) AS UNIQUE_ORDERS
FROM V_ORDER_FULFILMENT;

-- =====================================================


-- CREATE VIEW: V_PRODUCT_STOCK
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
-- Use HAVING to show shippers with more than 100 
-- orders and a late rate above 5%.
-- =====================================================


-- 6.1 IDENTIFY SLOW SHIPPERS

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