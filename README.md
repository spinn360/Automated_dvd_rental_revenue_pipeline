# Automated\_dvd\_rental\_revenue\_pipeline

Tracking real-time macro-level revenue rental trends



\# Automated ETL Pipeline for Revenue Reporting 



\## 📌 Project Overview

This project is an automated, end-to-end PostgreSQL database solution designed to extract raw transactional data, transform it into readable formats, and load it into summary tables for executive decision-making. 



Coming from a 13-year background in Quality Assurance and manufacturing process improvement, I built this database system with a focus on \*\*data integrity\*\* and \*\*automation\*\*. The goal was to eliminate manual reporting errors and guarantee that stakeholders always have access to real-time, accurate data.



\## 🏢 The Business Problem

The executive purchasing team for a fictional DVD rental company needed to allocate a monthly budget for new inventory. However, reviewing thousands of individual $2.99 rental transactions to spot trends was inefficient and prone to human error. They required a high-level view of macro trends (e.g., "Which genres generate the most revenue?") to make data-driven purchasing decisions, without overwhelming the database with complex aggregations running continuously.



\## 🛠️ The Solution

I engineered an automated ETL (Extract, Transform, Load) pipeline that:

1\. \*\*Extracts\*\* raw transaction data from six normalized core tables.

2\. \*\*Transforms\*\* cryptic system codes into user-friendly descriptions.

3\. \*\*Loads\*\* the data into a granular reporting table for customer service audits.

4\. \*\*Triggers\*\* an automatic calculation that updates an executive summary table on the fly.

5\. \*\*Refreshes\*\* the entire dataset weekly via a scheduled stored procedure.



\## 💻 Tech Stack

\* \*\*Database Management System:\*\* PostgreSQL

\* \*\*Development Environment:\*\* pgAdmin 4

\* \*\*Job Scheduling:\*\* pgAgent

\* \*\*Languages:\*\* SQL, PL/pgSQL



\## ⚙️ Key Features \& Database Architecture



\### 1. Data Transformation (Custom Function)

Stakeholders outside of IT often struggle with raw system codes. I wrote a procedural SQL (`PL/pgSQL`) function to transform raw MPAA rating acronyms into readable strings.

\* \*\*Input:\*\* `'PG-13'`

\* \*\*Output:\*\* `'Parents Strongly Cautioned'`



\### 2. Live Aggregation (Database Triggers)

To prevent the database from having to calculate total revenue from scratch every time an executive opened the report, I implemented a trigger function.

\* \*\*Action:\*\* Whenever a new rental record is inserted into the `detailed\_revenue\_report` table, the trigger automatically fires.

\* \*\*Result:\*\* It either updates the existing revenue total for that genre in the `summary\_category\_revenue` table or inserts a brand new row if a new genre is introduced. 



\### 3. Automated Refresh (Stored Procedure)

To keep the data fresh without manual intervention, I encapsulated the data refresh process into a single executable block.

\* \*\*Process:\*\* The procedure `TRUNCATE`s the existing tables and runs a massive `JOIN` query to pull the latest week's data. 

\* \*\*Scheduling:\*\* Using pgAgent, this procedure (`CALL refresh\_revenue\_report();`) is scheduled to run automatically every Sunday at midnight.



\## 📊 Database Schema Highlights

The pipeline populates two distinct reporting tables:

\* \*\*`detailed\_revenue\_report`\*\*: A flattened, highly granular table containing specific payment IDs, rental dates, amounts, and transformed rating descriptions. Built for store managers to audit individual discrepancies.

\* \*\*`summary\_category\_revenue`\*\*: A high-level aggregate table containing just three columns: Category Name, Total Rentals, and Total Revenue. Built for executives to instantly spot macro trends and allocate budgets effectively.



\## 🚀 How to Run Locally

1\. Ensure PostgreSQL and pgAdmin 4 are installed on your local machine.

2\. Restore the standard PostgreSQL `dvdrental` sample database.

3\. Open a Query Tool and execute the `revenue\_pipeline.sql` script to generate the functions

