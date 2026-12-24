# Late Orders and Slow Shippers: Order Fulfilment Analysis in SQL

## 1. Project Overview

### 1.1 Business Problem

Northwind Traders has received complaints from customers about late order deliveries. Delayed shipments can affect customer satisfaction and business operations.

The company needs to understand how well its orders are being delivered and find out where improvements are needed.

### 1.2 Project Objectives

The main objectives of this project are:

- Analyse the overall order fulfilment performance.
- Find out how many orders were delivered late.
- Compare the performance of different shipping companies.
- Analyse late orders handled by employees.
- Study monthly order trends and freight costs.
- Identify products with low stock.
- Find customers with higher average order values.

### 1.3 Tools Used

| Tool       |          Purpose                     |
| ---        |            ---                       |
| PostgreSQL | Database management and SQL analysis |
| pgAdmin 4  | Writing and executing SQL queries    |
| SQL        | Data analysis and reporting          |

---

## 2. Dataset Overview

### 2.1 Data Source

This project uses the Northwind sample database. It contains business information about customers, orders, products, employees, suppliers and shipping companies.

The database was imported into PostgreSQL before starting the analysis.

### 2.2 Database Structure

The database contains 14 tables. The following tables were mainly used in this project:

| Table      | Records | Purpose |
|   ---      |---:|---|
| Orders     | 830 | Order dates, shipping dates and freight details |
| Order_details| 2,155 | Products, quantities, prices and discounts |
| Customers | 91 | Customer information |
| Employees | 9 | Employee information |
| Shippers | 6 | Shipping company details |
| Products | 77 | Product and stock information |
| Suppliers | 29 | Supplier details |

### 2.3 Table Relationships

Before writing the queries, I checked the primary keys and foreign keys to understand how the tables are connected.

For example:

- Orders is connected to Customers using `customer_id`.
- Orders is connected to Employees using `employee_id`.
- Orders is connected to Shippers using `ship_via`.
- Order_details is connected to Orders using `order_id`.
- Order_details is connected to Products using `product_id`.

Understanding these relationships helped me select the correct columns for joining tables and avoid incorrect results.

**Dataset note:** The tables `customer_customer_demo` and `customer_demographics` contained zero records in the imported database. This was recorded during the initial database inspection.

---

## 3. Methodology

### 3.1 SQL Techniques Used

I used different SQL techniques to answer the business questions.

| SQL Technique | How It Was Used |
|      ---      |      ---        |
| JOIN          | Combine information from related tables |
| GROUP BY      | Group data by month, shipper, employee and customer |
| CASE WHEN     | Classify orders based on their shipping status |
| COUNT()       | Count orders and records |
| SUM()         | Calculate total order values and freight |
| AVG()         | Calculate average freight and order values |
| Subqueries    | Compare customer averages with the overall average |
| HAVING        | Filter grouped results |
| DATE_TRUNC()  | Group orders by month |
| CREATE VIEW   | Create reusable order fulfilment and stock views |

### 3.2 Business Definitions and Formulas

The following definitions were used throughout the analysis.

**1. Total Order Value**

Calculated using the product price, quantity and discount.

`SUM(Unit Price × Quantity × (1 − Discount))`

**2. Days to Ship**

The number of days between the order date and shipped date.

`Shipped Date − Order Date`

**3. Late Orders**

An order was considered late when its shipped date was later than its required date.

`Shipped Date > Required Date`

**4. Late Shipment Percentage**

`(Late Orders / Shipped Orders) × 100`

**5. On-Time Shipment Percentage**

`(On-Time Orders / Shipped Orders) × 100`

**6. Average Order Value (AOV)**

`Total Order Value / Number of Orders`

### 3.3 Assumptions

To keep the analysis consistent, I followed these rules:

- Orders with a NULL shipped date were treated as unshipped.
- Unshipped orders were not included when calculating late and on-time percentages.
- Discounts were treated as decimal values.
- Distinct order IDs were used where necessary to avoid counting the same order multiple times.
- Customer average order value was calculated using the customer's total order value divided by their number of distinct orders.
- Freight charges were analysed separately from product order value.

---

## 4. Data Quality Checks

Before analysing the data, I performed a few checks to identify missing values, duplicate orders, incorrect dates and unmatched records.

### 4.1 Missing Values

I checked 830 records in the Orders table.

No missing values were found in the following columns:

- Customer ID
- Employee ID
- Order Date
- Required Date
- Shipper ID
- Freight

However, 21 records had a NULL value in `shipped_date`.

These records were treated as unshipped orders rather than automatically considered data errors.

### 4.2 Duplicate Records

I checked the Orders table for duplicate order IDs using `GROUP BY` and `HAVING`.

**Result:** No duplicate order IDs were found.

### 4.3 Date Consistency

I checked whether any required dates were earlier than order dates or shipped dates were earlier than order dates.

**Result:** No records with these incorrect date sequences were found.

### 4.4 Referential Integrity

I checked whether every order ID in the Order_details table had a matching record in the Orders table.

**Result:** No unmatched order records were found.

### 4.5 Data Quality Summary

The checks performed did not identify duplicate order IDs, incorrect date sequences or unmatched order-detail records.

The 21 orders without a shipped date were handled separately as unshipped orders.

These checks helped me prepare the data for analysis. The validation was limited to the checks described above.

---

## 5. Analysis Results

This section explains the results obtained from the seven SQL queries.

### 5.1 Monthly Order Count and Order Value (Q1)

I analysed the monthly order count and total order value to understand how order activity changed over time.

**Key Results**

- The available order dates range from July 1996 to May 1998.
- April 1998 recorded the highest number of orders, with 74.
- April 1998 also had the highest total order value of **$123,798.68**.
- March 1998 recorded 73 orders with a total value of **$104,854.16**.

**Observation**

Order activity was higher towards the later months of the available dataset. April 1998 was the strongest month in terms of both order count and total order value.

### 5.2 Overall Order Fulfilment Performance (Q2)

I compared the shipped date with the required date to identify late and on-time orders.

**Results**

| Metric | Result |
|---|---:|
| Total Orders | 830 |
| Shipped Orders | 809 |
| Late Orders | 37 |
| On-Time Orders | 772 |
| Late Percentage | 4.57% |
| On-Time Percentage | 95.43% |
| Unshipped Orders | 21 |

**Observation**

Out of 809 shipped orders, 37 were late. This gives a late shipment rate of **4.57%**.

The remaining 772 orders were delivered on time, giving an on-time rate of **95.43%**.

There were also 21 orders without a recorded shipped date. These were treated as unshipped orders and excluded from the percentage calculations.

### 5.3 Shipper Performance Analysis (Q3)

I compared the three shipping companies based on their order counts, late orders, late percentages and average freight.

**Results**

| Shipper | Total Orders | Shipped Orders | Late Orders | Late % | Average Freight |
|---|---:|---:|---:|---:|---:|
| United Package | 326 | 315 | 16 | 5.08% | $86.64 |
| Speedy Express | 249 | 245 | 12 | 4.90% | $65.00 |
| Federal Shipping | 255 | 249 | 9 | 3.61% | $80.44 |

**Observation**

- United Package had the highest late shipment rate at **5.08%**.
- Speedy Express had a late rate of 4.90%.
- Federal Shipping had the lowest late rate at 3.61%.
- United Package also had the highest average freight of $86.64.
- Speedy Express had the lowest average freight of $65.00.

United Package may need further review because it had the highest late shipment rate among the three companies. However, the results alone do not explain why those delays happened.

### 5.4 Freight Analysis by Destination Country (Q4)

I grouped orders by destination country to compare total freight and average freight per order.

**Key Results**

- Austria had the highest average freight at **$184.79**, across 40 orders.
- Ireland was second, with an average freight of **$145.01**, across 19 orders.
- The USA had the highest total freight of **$13,771.30**, across 122 orders.
- Poland had the lowest average freight at **$25.11**, across 7 orders.

**Observation**

Austria had the highest average freight per order, while the USA had the highest total freight.

This shows the difference between total freight and average freight. Total freight depends on the number of orders as well as their charges, while average freight represents the average charge per order.

### 5.5 Employee-wise Late Order Analysis (Q5)

I grouped late orders by employee to find out how many late orders were associated with each person.

**Results**

| Employee | Late Orders |
|---|---:|
| Margaret Peacock | 10 |
| Janet Leverling | 5 |
| Robert King | 4 |
| Laura Callahan | 4 |
| Anne Dodsworth | 4 |
| Andrew Fuller | 4 |
| Michael Suyama | 3 |
| Nancy Davolio | 2 |
| Steven Buchanan | 1 |

**Observation**

- Margaret Peacock was associated with the highest number of late orders, with 10.
- Janet Leverling had 5 late orders.
- Steven Buchanan had the lowest count, with 1.

These numbers show the late order counts for each employee. They should not be treated as a direct measure of employee performance because the total workload of each employee was not compared.

### 5.6 Active Products Below Reorder Level (Q6)

I compared the current stock of active products with their reorder levels to identify products that may need attention.

**Key Results**

- 17 active products had stock levels below their reorder levels.
- Gorgonzola Telino had 0 units in stock against a reorder level of 20.
- Louisiana Hot Spiced Okra had 4 units against a reorder level of 20.
- Sir Rodney's Scones had 3 units against a reorder level of 5.
- Nord-Ost Matjeshering had 10 units against a reorder level of 15, with no incoming stock recorded.

**Observation**

Some products had very low stock compared with their reorder levels.

Before placing new orders, the business should also check the units already on order. Products with low stock and no incoming supply may need more attention.

### 5.7 Customer Average Order Value Analysis (Q7)

I calculated the average order value for each customer and compared it with the overall average order value.

**Overall Average Order Value: $1,525.05**

**Top 5 Customers**

| Customer | Total Orders | Average Order Value |
|---|---:|---:|
| QUICK-Stop | 28 | $3,938.48 |
| Ernst Handel | 30 | $3,495.83 |
| Save-a-lot Markets | 31 | $3,366.51 |
| Rattlesnake Canyon Grocery | 18 | $2,838.77 |
| Hungry Owl All-Night Grocers | 19 | $2,630.52 |

**Key Results**

- 21 customers had an average order value higher than the overall average of $1,525.05.
- QUICK-Stop had the highest average order value at **$3,938.48**.
- Ernst Handel came second at **$3,495.83**.
- Save-a-lot Markets came third at **$3,366.51**.

**Observation**

These customers had higher average order values than the overall average. The business can use this information to understand its high-value customer segment and plan customer retention activities.

### 5.8 Overall Analysis Summary

The analysis showed that 4.57% of shipped orders were late. United Package had the highest late shipment rate among the three shippers.

It also identified 21 unshipped orders and 17 active products below their reorder levels.

The monthly order trends, employee-wise late order counts, country-wise freight and customer average order values provided additional information about Northwind's business operations.

---

## 6. Key Findings

After reviewing all seven SQL queries, I identified the following three important findings.

### Finding 1: Overall Order Fulfilment

Out of 809 shipped orders, 37 were delivered late. This resulted in a late shipment rate of **4.57%**.

Although 95.43% of shipped orders were on time, 21 orders had no recorded shipped date and need separate monitoring.

### Finding 2: United Package Had the Highest Late Shipment Rate

United Package recorded the highest late shipment rate at **5.08%**, followed by Speedy Express at 4.90%.

Federal Shipping had the lowest rate at 3.61%.

This makes United Package an important area for further investigation.

### Finding 3: Some Products Need Inventory Attention

A total of **17 active products** had stock levels below their reorder levels.

Gorgonzola Telino had no units available in stock, even though its reorder level was 20.

The business should review these products and their incoming stock to avoid possible shortages.

### Additional Finding

April 1998 recorded the highest monthly order count, with 74 orders, and the highest order value of $123,798.68.

This information may help the business understand periods of higher order activity.

---

## 7. Recommendations

Based on the results, I suggest the following actions.

### Recommendation 1: Review Shipper Performance

United Package had the highest late shipment rate at 5.08%.

The business should regularly compare the delivery performance of all shipping companies. It should also review shipment delays, destinations and freight charges to understand where improvements are possible.

### Recommendation 2: Track Unshipped Orders

There were 21 orders without a recorded shipped date.

The business should regularly check pending orders and give priority to orders that are approaching their required delivery dates. This can help identify possible delays earlier.

### Recommendation 3: Improve Stock Monitoring

Seventeen active products had stock levels below their reorder levels.

The business should regularly check product stock, reorder levels and incoming quantities. Products with very low stock and no incoming supply should receive higher priority.

### Additional Recommendations

1. Monitor Grains/Cereals orders to reduce shipment delays.
2. Follow up on unshipped orders, especially those that are overdue.
3. Review shipper performance regularly against the assumed shipping targets.
4. Monitor monthly late shipment rates to identify delays.
5. Investigate Speedy Express because it recorded the highest SLA breach rate against the assumed target.

## 8. Advanced Analysis

### Q8. Category-wise Late Shipment Analysis

- Grains/Cereals recorded the highest late shipment rate at **6.15%** (11 late orders out of 179 shipped orders).
- Meat/Poultry ranked second at **5.10%**.
- Confections recorded the lowest late shipment rate at **3.15%**.
- Beverages had the highest number of late orders (17), but not the highest late rate.

**Finding:** Grains/Cereals had the highest proportion of late shipments among the product categories analysed.

### Q9. Unshipped Orders and Overdue Analysis

- A total of **21 orders** had not been shipped.
- Using May 30, 1998, as the assumed analysis reference date, **10 orders were overdue**, while 11 were not yet overdue.
- Order 11008 was the most overdue, at 24 days.

**Finding:** Unshipped orders should be monitored separately from shipped orders, with overdue orders prioritised for investigation.

### SLA Target Analysis

Illustrative shipping targets were created for the three shippers because the original Northwind dataset does not provide official SLA targets.

| Shipper | Assumed target | SLA breach rate |
|---|---:|---:|
| Speedy Express | 3 days | 82.45% |
| United Package | 4 days | 74.29% |
| Federal Shipping | 5 days | 61.85% |

**Finding:** Speedy Express had the highest breach rate against the assumed target. These results measure order-to-shipment time, not final delivery time. The targets are analytical assumptions, not official service agreements.

### Monthly Late Shipment Trend

A monthly line chart was created in Excel using the exported fulfilment data and monthly SQL analysis.

- November 1997 recorded the highest monthly late shipment rate at **8.82%**.
- September 1996 recorded **8.70%**.
- September 1997 recorded **8.11%**.

**Finding:** Monthly late shipment rates fluctuated over the analysis period. Months with very few shipped orders should be interpreted cautiously.

## 9. Conclusion

In this project, I used PostgreSQL to analyse Northwind's order and business data.

I worked with different tables to study order fulfilment, late shipments, shipping companies, freight costs, employees, product stock and customer order values.

The analysis showed that 37 out of 809 shipped orders were late, giving a late shipment rate of 4.57%. United Package had the highest late shipment rate among the three shippers. I also found 21 unshipped orders and 17 active products below their reorder levels.

Based on these results, I suggested ways to monitor shipping performance, track pending orders and improve stock management.

Through this project, I gained practical experience in using SQL to work with related tables, calculate business metrics, check data quality and understand business problems through data.