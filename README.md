# data-duel-btc-nz
An exploratory data project using SQL and Python to analyze correlations between Bitcoin price trends and New Zealand’s financial sector performance from 2013 to 2021.

Project summary:
This project showcases advanced technical expertise in financial data analysis by integrating and comparing Bitcoin market metrics with New Zealand’s institutional sector balance sheets over 2013–2021. Employing MySQL, I designed and implemented robust data models and complex SQL queries utilizing aggregation, window functions, and joins to extract meaningful year-over-year growth insights from heterogeneous datasets. For data preparation, I automated import and cleaning workflows using Python with the Pandas library, ensuring consistent and efficient pre-processing of large-scale financial and economic time series data. The final datasets were brought into Tableau to develop interactive dashboards that visually articulate comparative trends, correlations, and macroeconomic implications. This end-to-end workflow highlights my proficiency in data modelling, normalization, SQL querying, automation, and visualization, reflecting a comprehensive command of technical skills necessary for sophisticated financial analytics.


📁 Contents
This repository includes:

btc_prices.csv — Daily BTC price data (2013–2021)

nz_balance_sheet.csv — annual institutional sector data from the RBNZ

import_balance_sheets.py — Python script importing data

import_data.py - Python script importing data

queries.sql - queries used for data manipulation 

schema.sql - ER design, table creation, SQL codes used. 

Goals and methods:
To measure and compare the annual growth rates of:
•	Bitcoin’s average market capitalization
•	New Zealand’s institutional balance sheet (total economy excl. rest of world)

Market analysis:
•	Evaluate relative investment performance
•	Detect correlation or decoupling trends
•	Contextualize movements with major global or crypto events

Key Research Questions:
•	Was Bitcoin a stronger investment vehicle than the national economy during this period?
•	Do significant changes in BTC valuation align with or diverge from changes in New Zealand’s economic position?
•	What macro or market events might explain the most significant deltas in performance or direction?



Dataset Summary:
•	BTC_prices (2013-04-29 to 2021-07-06): Daily BTC market data incl. open, close, high, low, market cap, volume
•	NZ balance sheets (2007.03 to 2023.03): NZ institutional sectors with quarterly total asset values
•	Major events (manually inserted): Major disruptors like COVID-19, Bitcoin halving, government bans

Tools & Technologies:
•	MySQL: Data modelling and querying
•	Python: Data cleaning and pre-processing
•	Tableau: Visual storytelling

Expected Deliverables:
•	schema.sql — all table definitions and view structures
•	queries.sql — all key SELECT queries and analytics
•	DESIGN.md — documented scope, relationships, rationale, and limitations
•	Tableau dashboard for interactive presentation of findings

Demonstrated skills:
1.	Utilizing two different sets of data for analgising, demonstrating data normalization skills, data modelling, data processing and data entry.
2.	Manipulation of data, SQL querying, data analytics, trend identification and field knowledge of financial investment.
3.	Tableau data visualization, presentation, reporting, and communications.
 
 

PROJECT PHASES
“Bitcoin vs. the Nation: A Comparative Analysis of BTC Market Growth and New Zealand’s Institutional Balance Sheet (2013–2021)”

PHASE 1: Project Design & Setup
Goal: Define the purpose, create the schema, and set up the environment
Tasks:
•	Confirm datasets (BTC CSV and NZ balance sheet CSV)
•	Design database schema (3 tables: btc_prices, nz_balances, events)
•	Install MySQL and set up local server
•	Create MySQL database and schema tables
•	Choose development environment: VS Code with MySQL & Python extensions

PHASE 2: Data Cleaning & Importing (Python)
Goal: Clean raw CSV files and load them into the MySQL database
Tasks:
•	Use Python (with Pandas) to parse and clean dates (esp. BTC timestamp format)
•	Format financial values (convert strings to numerics, remove symbols)
•	Aggregate BTC data by year (optional for summary table)
•	Insert cleaned data into:
o	btc_prices from BTC CSV
o	nz_balances from Stats NZ CSV
o	events manually as a CSV or hardcoded in Python

PHASE 3: Query Development
Goal: Use SQL to answer key questions
Examples:
•	What was the BTC yearly ROI from 2013 to 2021?
•	Which NZ sectors gained/lost the most assets during Bitcoin booms?
•	Were there correlations between BTC surges and NZ financial trends?





Query titles: 
1. BTC Annual ROI (2013–2021) 
2. NZ Balance Sheet Annual Growth 
3. Compare BTC ROI vs. NZ Growth (Join View) 
3.2. BTC vs NZ Growth Divergence by Year 
4. NZ Sector Growth Over Time 
5. Top 3 Gaining/Losing Sectors Per Year 
6. BTC Monthly Average Market Cap 
7. BTC Best and Worst Years 
8. NZ Balance best and worst years 
