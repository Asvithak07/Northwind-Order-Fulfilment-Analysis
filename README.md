# Late Orders and Slow Shippers: Order Fulfilment Analysis

## Project Overview

This project analyses order fulfilment using the Northwind database and PostgreSQL.

The main objective is to understand late shipments, compare shipping company performance, analyse freight costs and identify products that are below their reorder levels.

## Tools Used

- PostgreSQL
- SQL
- pgAdmin 4
- Visual Studio Code
- Microsoft Excel
- GitHub

## Analysis Performed

1. Monthly order count and order value.
2. Late and on-time shipment analysis.
3. Shipper performance comparison.
4. Freight analysis by country.
5. Employee-wise late order analysis.
6. Identification of active products below reorder level.
7. Customer average order value analysis.
8. Creation of reusable SQL views.
9. Identification of slow shippers using HAVING.
10. Category-wise late shipment analysis.
11. Identification of unshipped and overdue orders.
12. Shipper performance against assumed SLA targets.
13. Monthly late shipment trend analysis using Excel.

## Key Findings

- A total of 830 orders were recorded, of which 809 were shipped.
- 37 shipped orders were late, resulting in a late shipment rate of 4.57%.
- United Package had the highest late shipment rate at 5.08%.
- Austria had the highest average freight per order at $184.79.
- 17 active products were below their reorder levels.
- QUICK-Stop had the highest customer average order value at $3,938.48.
- Grains/Cereals recorded the highest category-wise late shipment rate at 6.15%.
- 21 orders were unshipped; 10 were overdue as of May 30, 1998.
- Speedy Express had the highest breach rate against the illustrative SLA target at 82.45%.

## Recommendations

- Monitor shipping performance, especially for United Package.
- Follow up on overdue and unshipped orders.
- Monitor product stock levels before replenishment.
- Review freight costs across countries.
- Investigate categories and shippers with higher delay rates.

## Project Structure

```text
Northwind_Order_Fulfilment_Analysis/
│
├── README.md
│
├── Database/
│   └── northwind_database_setup.sql
│
├── SQL/
│   ├── CORE/
│   │   └── core.sql
│   │
│   ├── STANDARD/
│   │   └── standard.sql
│   │
│   ├── ADVANCED/
│   │   ├── advanced.sql
│   │   └── order_fulfilment.xlsx
│   │
│   └── northwind_analysis.sql
│
└── Results/
    ├── results_and_findings.md
    └── results_and_findings.pdf
```
│


## Conclusion

This project uses SQL and Excel to analyse order fulfilment, shipping performance, freight costs and product inventory. The findings help identify areas where shipping operations and inventory management can be improved.
