# RedFlag-Fraud-Detection
SQL-based financial fraud detection analysis on 200,000 transaction records (redflag dataset) identifying velocity spikes, structuring, refund abuse, merchant collusion, dormant account takeovers, and impossible travel using MySQL.

# RedFlag – Financial Fraud Detection Analysis

## 📌 Project Overview

RedFlag is a Data Analytics mini project focused on investigating financial transaction records using SQL to detect suspicious behavioral anomalies and potential fraud.

The project analyzes 200,000 transaction records in MySQL Workbench (`redflag_transactions`)[cite: 1] and identifies high-risk user accounts and merchants across multiple fraud typologies. The results are extracted using Common Table Expressions (CTEs), window functions, and conditional aggregations.

## 🎯 Objectives

- Analyze large-scale financial transaction records (`redflag` database)[cite: 1]
- Detect high-velocity transaction spikes indicating bot activity or account takeover[cite: 1]
- Identify refund abuse and abnormal user-merchant volume concentrations[cite: 1]
- Uncover transaction structuring (smurfing) below reporting thresholds[cite: 1]
- Flag dormant account takeovers and sudden monthly activity surges[cite: 1]
- Detect impossible travel patterns across geographically distant cities[cite: 1]

## 🔍 Key Fraud Patterns Investigated

- **Velocity Fraud:** Users executing 10 or more distinct transactions on a single calendar date[cite: 1]
- **Refund Abuse:** Accounts exhibiting disproportionately high refund counts relative to total transactions[cite: 1]
- **Merchant Collusion:** Concentrated transaction volumes between specific user-merchant pairs[cite: 1]
- **Structuring (Smurfing):** Repeated transactions structured just below monitoring thresholds[cite: 1]
- **Dormant Account Takeover:** Sudden transaction activity following extended inactivity gaps[cite: 1]
- **Monthly Spike / Bust-Out Detection:** Anomalous month-over-month surges in user transaction frequency[cite: 1]
- **Impossible Travel (Geo-Velocity):** Rapid consecutive transactions occurring across different cities within physically implausible timeframes[cite: 1]

## 🛠️ Technologies Used

- MySQL
- MySQL Workbench
- SQL (CTEs, Window Functions `LAG()`, Conditional Aggregation `CASE WHEN`, Date/Time Functions)[cite: 1]

## ⚙️ How It Works

1. Import the `redflag_transactions.sql` dataset into MySQL Workbench under the `redflag` schema[cite: 1].
2. Configure DBMS connection timeout settings to handle queries across 200,000 records.
3. Run structured SQL queries using CTEs and window functions to isolate anomalies for each fraud pattern[cite: 1].
4. Review the result grids and execution logs to verify flagged `user_id` and `merchant_id` records[cite: 1].
5. Document the flagged accounts and behavioral findings for fraud risk assessment.

## 📂 Project File

`RedFlag_Fraud_Detection.sql`

This SQL script contains the complete implementation of the project, including schema selection, comments explaining each pattern, and all fraud detection queries[cite: 1].

## 📊 Expected Output

The project generates query result tables identifying:

- Flagged `user_id` accounts for velocity spikes and structuring[cite: 1]
- Refund-to-transaction metrics per user[cite: 1]
- High-concentration user-merchant transaction volumes[cite: 1]
- Dormant account reactivation timelines[cite: 1]
- Monthly transaction surge counts[cite: 1]
- Impossible city jump counts and minimum time gaps (`min_gap_minutes`)[cite: 1]

## 🚀 How to Run

1. Download or clone this repository.
2. Open MySQL Workbench and connect to your local MySQL server.
3. Ensure the `redflag` database and `redflag_transactions` table are loaded[cite: 1].
4. Open `RedFlag_Fraud_Detection.sql` in a SQL editor tab[cite: 1].
5. Execute the script and inspect the generated Result Grid tabs and Action Output logs[cite: 1].

## 🔒 Privacy & Data Usage

This project uses the synthetic/educational `redflag` dataset provided for coursework analysis[cite: 1]. No real customer financial records or personally identifiable banking information are exposed in this repository.

## 👩‍💻 Project

**Project:** RedFlag – Financial Fraud Detection Analysis  
**Author:** Arthi A[cite: 1]  
**Category:** Data Analytics Minor Project 3  
**Program:** Data Analytics  
**Organization:** Unlox
