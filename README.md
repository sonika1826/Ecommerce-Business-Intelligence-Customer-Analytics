# E-commerce Business Intelligence & Customer Analytics

## Project Overview

This project focuses on analysing the Brazilian e-commerce business using the **Olist Brazilian E-Commerce Dataset** and MySQL.

The objective is to transform raw e-commerce data into meaningful business insights by analysing sales performance, customer behaviour, product categories, seller performance, payment patterns, and delivery operations.

The project uses SQL techniques ranging from data validation and exploratory analysis to advanced queries using CTEs, window functions, and ranking.

## Business Objectives

- Evaluate overall e-commerce business performance.
- Analyse monthly sales trends and revenue growth.
- Understand customer purchasing and repeat-order behaviour.
- Identify top-performing product categories and sellers.
- Evaluate delivery performance and customer satisfaction.
- Analyse payment methods and instalment preferences.
- Identify geographical sales patterns and operational challenges.

## Dataset

**Source:** [Olist Brazilian E-Commerce Dataset – Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

The dataset contains Brazilian e-commerce order information, including customers, orders, products, sellers, payments, reviews, and geographical data.

The project uses nine main tables:

- Customers
- Orders
- Order Items
- Payments
- Reviews
- Products
- Sellers
- Geolocation
- Category Translation

## Tools & Technologies

- **Database:** MySQL
- **SQL Environment:** MySQL Workbench 8.0.47
- **Analysis:** SQL
- **Version Control:** GitHub

## Project Structure

```text
Ecommerce-Business-Intelligence-Customer-Analytics/
│
├── SQL_Queries/
│   ├── 01_Database_Setup_and_Data_Validation.sql
│   ├── 02_Business_KPI_Analysis.sql
│   ├── 03_Exploratory_Data_Analysis.sql
│   ├── 04_Advanced_SQL_Analysis.sql
│   └── 05_Additional_Business_Analysis.sql
│
├── ER_Diagram/
│   ├── Ecommerce_ER_Diagram.png
│   └── Ecommerce_ER_Diagram.mwb
│
├── Ecommerce_Business_Insights.docx
│
│
└── README.md
```

## SQL Analysis

The project is organised into five SQL files.

### 1. Database Setup and Data Validation

- Database and table setup.
- Dataset loading.
- Record count validation.
- Missing and unmatched ID checks.
- Foreign key relationship verification.

### 2. Business KPI Analysis

- Total orders.
- Unique customers.
- Total products and sellers.
- Product sales revenue.
- Freight charges.
- Total payment value.
- Average order value.
- Monthly sales performance.

### 3. Exploratory Data Analysis

- Order status distribution.
- On-time and late delivery analysis.
- Payment method distribution.
- Customer review score distribution.
- Delivery performance versus customer satisfaction.
- Geographical sales performance.
- Delivery performance across states.
- Sales performance by weekday.
- Customer satisfaction by product category.
- Freight cost analysis.
- Payment instalment behaviour.

### 4. Advanced SQL Analysis

- Month-over-month revenue growth.
- Top products using ranking functions.
- Monthly and cumulative revenue analysis.
- Top product categories by state.

### 5. Additional Business Analysis

- One-time and repeat customer analysis.
- Top product categories by revenue.
- Top sellers by revenue.
- Above-average seller performance.
- Order basket size analysis.
- Seller-level delivery performance.
- Above-average product category revenue.

## Key Business Findings

The following findings were obtained from the SQL analysis.

| Business Metric | Result |
|---|---:|
| Total Orders | 99,441 |
| Unique Customers | 96,096 |
| Total Products | 32,950 |
| Total Sellers | 3,094 |
| Product Sales Revenue | R$13.59 Million |
| Total Freight Charges | R$2.25 Million |
| Total Payment Value | R$16.01 Million |
| Average Order Value | R$137.75 |

*Note: The overall KPI figures include all order statuses. Product sales revenue is calculated using item prices, while total payment value is calculated separately from payment records. Revenue is not profit.*

### Important Insights

**1. Delivery Performance**

- Approximately 91.89% of eligible delivered orders arrived on time or early.
- Approximately 8.11% were delivered late.
- Late deliveries had an average customer review score of 2.57, compared with 4.29 for on-time or early deliveries.

**2. Customer Behaviour**

- Approximately 97% of customers made one delivered purchase.
- Approximately 3% were repeat customers within the available dataset.
- Single-item orders accounted for approximately 90% of delivered orders.

**3. Product Category Performance**

The leading categories by delivered product revenue included:

- Health & Beauty – R$1,233,131.72
- Watches & Gifts – R$1,166,176.98
- Bed Bath Table – R$1,023,434.76
- Sports & Leisure – R$954,852.55
- Computers & Accessories – R$888,724.61

**4. Geographical Performance**

- São Paulo generated approximately 38.33% of delivered product revenue.
- Rio de Janeiro and Minas Gerais were the next two leading states.
- The top three states contributed approximately 63.38% of delivered product revenue.

**5. Customer Satisfaction**

- The overall average review score was 4.09 out of 5.
- Approximately 57.78% of reviews were five-star ratings.
- Delivery delays showed a strong association with lower customer satisfaction.

## Business Recommendations

Based on the analysis:

1. **Improve Delivery Operations:** Investigate states with higher late-delivery percentages and identify opportunities to improve logistics.
2. **Focus on Customer Retention:** Develop loyalty programmes and targeted offers to encourage repeat purchases.
3. **Strengthen Top Categories:** Maintain inventory availability and marketing focus on high-revenue product categories.
4. **Improve Customer Experience:** Investigate the reasons behind low ratings, particularly for late deliveries and lower-rated product categories.
5. **Increase Basket Size:** Explore product bundles, cross-selling, and related-product recommendations to encourage multi-item purchases.
6. **Monitor Seller Performance:** Track seller-level revenue and delivery performance to identify operational improvement opportunities.

## Skills Demonstrated

- SQL querying and data analysis
- Data validation and data quality checks
- Joins and subqueries
- Common Table Expressions (CTEs)
- Aggregate functions
- Window functions
- Ranking functions
- Date and time analysis
- Business KPI analysis
- Exploratory data analysis
- Customer and seller analytics
- Business insight generation

## Conclusion

This project demonstrates how SQL can be used to analyse large-scale e-commerce data and identify meaningful patterns in business performance, customer behaviour, sales, and delivery operations.

The analysis provides actionable insights that can support data-driven business decisions.

---

**Project Type:** Data Analytics | SQL Portfolio Project  
**Database:** MySQL  
**Dataset:** Olist Brazilian E-Commerce Dataset
