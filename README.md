# RedFlag-Fraud-Detection
SQL-based financial fraud detection analysis on 200,000 transaction records (redflag dataset) identifying velocity spikes, structuring, refund abuse, merchant collusion, dormant account takeovers, and impossible travel using MySQL.

# RedFlag — Financial Fraud Detection Analysis (SQL)

## Project Overview
An end-to-end SQL fraud investigation conducted in MySQL Workbench on the `redflag_transactions` dataset (200,000 transaction records). Using Common Table Expressions (CTEs), window functions (`LAG`), conditional aggregation, and date/time calculations, this project uncovers high-risk behavioral anomalies across user accounts and merchants.

## Fraud Patterns Investigated
1. **Velocity Fraud:** Flagged accounts executing 10 or more distinct transactions within a single calendar day, indicating automated bot activity or account takeover.
2. **Refund Abuse:** Identified users with abnormally high refund-to-transaction ratios.
3. **Merchant Collusion / Wash Trading:** Detected unusually concentrated transaction volumes between specific user-merchant pairs (`merchant_user_vol`).
4. **Structuring (Smurfing):** Isolated repeated transactions structured just below reporting thresholds (`structuring_txn_count`)[cite: 1].
5. **Dormant Account Takeover:** Used `LAG()` window functions to pinpoint sudden high-value activity following extended periods of account inactivity[cite: 1].
6. **Bust-Out / Monthly Spike Detection:** Tracked sudden monthly transaction surges per user (`monthly_counts`)[cite: 1].
7. **Impossible Travel (Geo-Velocity):** Flagged accounts transacting across different cities within physically impossible time gaps (`city_transitions`, `impossible_jump_count`)[cite: 1].

## Tools & SQL Techniques Used
* **Database:** MySQL / MySQL Workbench[cite: 1]
* **Techniques:** CTEs (`WITH`), Window Functions (`LAG() OVER PARTITION BY`), Conditional Aggregation (`CASE WHEN`), Date/Time Formatting (`DATE_FORMAT`), Multi-Criteria Filtering[cite: 1]

## Repository Contents
* `RedFlag_Fraud_Detection.sql` — Clean, documented SQL queries for all fraud detection patterns.
* `screenshots/` — Query execution logs and result grids from MySQL Workbench.
