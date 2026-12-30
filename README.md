# Retail Sales & Customer Behaviour Analysis

**Author:** Aneke Lawrence Eze  
**Tools:** Python | MySQL | Power BI | DAX | Jupyter Notebook

## 1. Project Overview

This end-to-end data analytics project investigates retail sales performance, customer purchasing behaviour, customer segmentation and retention using historical online retail transaction data.

The project transforms raw transactional data into actionable business insights through data exploration, cleaning, SQL analysis and interactive business intelligence dashboards.

## 2. Business Objectives

- Evaluate overall retail sales performance and revenue trends.
- Identify top-performing products and geographical markets.
- Understand customer purchasing patterns and repeat purchase behaviour.
- Segment customers using RFM (Recency, Frequency and Monetary) analysis.
- Evaluate customer retention through monthly cohort analysis.
- Provide data-driven recommendations to support business growth.

## 3. Dataset Overview

- Original records: 541,909
- Cleaned sales records: 524,878
- Identified customer transaction records: 392,692
- Data retention after cleaning: 96.86%
- Analysis period: December 2010 – December 2011

Transactions without customer identifiers were retained for sales analysis but excluded from customer-specific analysis.

## 4. Tools and Technologies

| Tool | Purpose |
|---|---|
| Python | Data exploration, cleaning and transformation |
| Pandas | Data manipulation and validation |
| Jupyter Notebook | Reproducible analytical workflow |
| MySQL | Database development and business analysis |
| SQL | Aggregations, customer segmentation and cohort analysis |
| Power BI | Interactive dashboards and data visualisation |
| DAX | Business measures and KPI calculations |
| GitHub | Project documentation and portfolio presentation |

## 5. Project Workflow

### Phase 1: Data Exploration

- Examined dataset structure and data types.
- Investigated missing values and duplicate records.
- Evaluated transaction patterns and data quality.

### Phase 2: Data Cleaning and Transformation

- Removed invalid transactions according to defined business rules.
- Handled missing customer identifiers.
- Created calculated revenue and time-based features.
- Exported cleaned datasets for SQL analysis.
- Performed data quality and reproducibility checks.

### Phase 3: SQL Database and Business Analysis

Developed 12 structured SQL scripts covering:

1. Database creation
2. Table creation
3. Data import
4. Executive summary KPIs
5. Sales trends analysis
6. Product performance analysis
7. Geographical sales analysis
8. Customer behaviour analysis
9. RFM customer segmentation
10. Cohort retention analysis
11. Final validation
12. Power BI reporting views

### Phase 4: Power BI Dashboard Development

Developed three business intelligence dashboard pages to communicate sales performance, customer segmentation and customer retention.

## 6. Key Performance Indicators

| Metric | Result |
|---|---:|
| Total Sales Revenue | £10.64 million |
| Total Orders | Approximately 20,000 |
| Identified Customers | 4,338 |
| Total Units Sold | Approximately 6 million |
| Average Order Value | £533.17 |
| Average Units per Order | 279.18 |
| Repeat Customer Rate | 65.58% |
| Revenue per Customer | £2.05K |
| Total Customer Cohorts | 13 |
| Month 1 Retention | 20.6% |
| Month 3 Retention | 23.2% |
| Month 6 Retention | 24.4% |

## 7. Dashboard Previews

### Sales and Performance Overview

![Sales Overview](images/01_sales_overview.png)

Provides an executive overview of revenue, orders, customer behaviour, monthly sales trends, geographical performance and top-performing products.

### Customer Segmentation and RFM Analysis

![Customer Segmentation](images/02_customer_segmentation.png)

Identifies customer segments based on recency, purchase frequency and monetary value to support targeted marketing and customer relationship management.

### Customer Retention and Cohort Analysis

![Customer Retention](images/03_customer_retention.png)

Evaluates repeat purchasing behaviour across monthly customer acquisition cohorts using a retention heatmap and retention trend analysis.

## 8. Key Business Insights

- The business generated approximately £10.64 million in sales revenue from the analysed transactions.
- Repeat customers accounted for 65.58% of identified customers, demonstrating their importance to the business.
- The United Kingdom was the dominant revenue-generating market.
- Monthly revenue peaked in November 2011, indicating a potential seasonal sales opportunity.
- RFM segmentation identified valuable customer groups and customers requiring re-engagement.
- First-month customer retention was only 20.6%, highlighting an opportunity to improve early customer engagement.
- Month 6 retention reached 24.4% among eligible customer cohorts.

## 9. Business Recommendations

- Introduce targeted loyalty and customer reward programmes.
- Develop personalised campaigns for high-value customer segments.
- Implement reactivation campaigns for at-risk and inactive customers.
- Strengthen post-purchase engagement to encourage repeat purchases.
- Optimise inventory planning ahead of peak sales periods.
- Investigate opportunities to expand revenue in international markets.
- Monitor customer retention and purchasing behaviour regularly.

## 10. Repository Structure

```text
retail-customer-behaviour-analysis/
│
├── data/
│   └── processed/
├── images/
│   ├── 01_sales_overview.png
│   ├── 02_customer_segmentation.png
│   └── 03_customer_retention.png
├── notebooks/
│   ├── 01_data_exploration.ipynb
│   └── 02_data_cleaning.ipynb
├── powerbi/
│   └── Retail_Sales_Customer_Behaviour_Analysis.pbix
├── reports/
│   └── Retail_Sales_Customer_Behaviour_Analysis.pdf
├── sql/
│   └── 12 analytical SQL scripts
└── README.md
```

## 11. Project Deliverables

- Python data exploration and cleaning notebooks
- Cleaned retail transaction datasets
- MySQL database and analytical SQL scripts
- Interactive Power BI dashboard
- Dashboard preview images
- PDF business intelligence report
- Business insights and recommendations

[View the PDF Dashboard Report](reports/Retail_Sales_Customer_Behaviour_Analysis.pdf)

## 12. Analytical Limitations

- Transactions without customer identifiers cannot be attributed to individual customers.
- Invalid and cancelled transactions were excluded from the cleaned sales analysis.
- Reported sales revenue does not represent net profit.
- Later customer cohorts have shorter observation periods.
- December 2011 represents an incomplete month and should be interpreted accordingly.
- The analysis reflects historical purchasing behaviour rather than current market conditions.

## 13. Skills Demonstrated

- Exploratory Data Analysis (EDA)
- Data Cleaning and Transformation
- Data Quality Assurance
- SQL Database Development
- Business Intelligence
- KPI Development
- Customer Behaviour Analysis
- RFM Customer Segmentation
- Cohort Retention Analysis
- Power BI Dashboard Development
- DAX Calculations
- Data Storytelling
- Business Recommendations
- Technical Documentation

## 14. Conclusion

This project demonstrates an end-to-end data analytics workflow, from raw data preparation to database development, advanced customer analytics and business intelligence reporting.

It highlights how Python, SQL and Power BI can be combined to transform transactional data into meaningful insights that support customer retention, sales performance and strategic business decisions.

## About the Author

**Aneke Lawrence Eze | Data Analyst | Python, SQL, Excel & Power BI**

Focused on transforming raw data into actionable business insights through data analysis, visualisation, business intelligence and data-driven decision-making.
Aneke Lawrence Eze

## 15. Dataset Source and Attribution

This project uses the Online Retail dataset from the UCI Machine Learning Repository.

- Dataset author: Daqing Chen
- Publication year: 2015
- Original records: 541,909
- Licence: Creative Commons Attribution 4.0 International (CC BY 4.0)
- DOI: 10.24432/C5BW33

Source: https://archive.ics.uci.edu/dataset/352/online-retail

The original dataset was cleaned, transformed and enriched with additional analytical features for this project.

## 16. Reproducing the Project

1. Download the Online Retail dataset from the official UCI repository.
2. Rename the downloaded file to `online_retail.xlsx`.
3. Place the file inside the `data/` directory.
4. Install Python, Pandas, Jupyter Notebook, MySQL and Power BI Desktop.
5. Run the `01_data_exploration.ipynb` notebook.
6. Run the `02_data_cleaning.ipynb` notebook to generate the cleaned datasets.
7. Execute the SQL scripts in numerical order from 01 to 12, adjusting local file paths where necessary.
8. Open the Power BI report and configure the MySQL connection if required.
9. Refresh the reporting data.

## 17. Data Availability

The original and processed datasets are excluded from this GitHub repository to keep the repository lightweight.

The original dataset is publicly available through the official source provided above.

The cleaned datasets can be regenerated using the Python notebooks included in this project.

## Acknowledgements

Credit to Daqing Chen and the UCI Machine Learning Repository for providing the original Online Retail dataset.
