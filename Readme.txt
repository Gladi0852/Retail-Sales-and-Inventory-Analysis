1.  Project Overview

Project Name:-	Retail Store Sales & Inventory Analytics System
Objective:-	Build an end-to-end analytics solution to analyze sales performance, customer behavior, product profitability, inventory management.


2. Business Problem Solved

Sales Analytics - Sales trend analysis, Top-performing products, Regional performance
Profit Analytics - Profit margin analysis, Loss-making products, Discount impact
Customer Analytics - Customer segmentation, Top customers, Revenue contribution
Inventory Analytics - Dead stock detection ,Low stock monitoring, Inventory turnover


3. Tools Used

PostgreSQL	-	Data storage and SQL analysis
Excel		-	Initial data inspection
Power BI	-	Dashboarding
GitHub		-	Project hosting


4. Dataset Information

Global Superstore Dataset used for sales, customers, profitability
Inventory Dataset used for inventory analysis and stock monitoring


5. Data Model

Fact Tables:-		fact_sales, fact_inventory
Dimension Tables:-	customers, products, inventory_products, calender_table


6. KPIs Implemented

Sales KPIs		-	Total Sales, Total Profit, Profit Margin, Total Orders, Total Quantity Sold, Average Order Value
Inventory KPIs		-	Total Inventory, Total Sold Units, Total Units Ordered, Low Stock Product, Dead Stock Product 
Customer KPIs		-	Total Customer, Average Revenue per Customer
Product & Profit KPIs	-	Total Products, Average Profit per Product, Unprofitable Product, Most Profited Product	


7. SQL Analysis

Used PostgreSQL to clean the data the used joins, window functions, CTEs, ranking functions to analyse sales, customer, profit and Inventory


8. Business Insights

- Overall Profit Margin is 11.6%, indicating healthy profitability.
- Technology is the highest revenue-generating category (~$4.7M).
- Furniture contributes significant sales (~$4.1M) but delivers the lowest profit (~$0.29M).
- Technology is both the highest sales and highest profit category.
- Corporate customers contribute around ~$4M.
- Smartphone products dominate the top-selling products list.
- Further expansion opportunities can be explored in lower-performing regions.
- Several products are generating negative profits despite being sold frequently.
- Many heavily discounted products remain low-profit or loss-making.
- Several products show losses between approximately -$3K and -$9K.
	- These products should be reviewed for: pricing strategy, discount policy, supplier costs
- Only 9 products are classified as low-stock.
- Categories such as: Movies & Music, Vitamins & Supplements, Musical Instruments are among the fastest-moving categories.

Overall - 
Technology emerged as the most valuable category, generating both the highest revenue and profit. Consumer customers contributed the largest share of sales, while Furniture showed relatively weak profitability despite strong revenue. Inventory analysis revealed healthy stock levels with minimal low-stock risk and no dead stock products.


9. Challenges Faced

- Handling duplicates
- different product ids across datasets
- building separate sales and inventory models


10 Future Enhancements

- Real-time dashboard using APIs
- Forecasting models
- Automated ETL pipelines
