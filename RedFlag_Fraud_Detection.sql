-- ==========================================================
-- RedFlag Fraud Detection Submission
-- Student: Arathi A | Batch: September | Roll No: 1ME23CS019
-- ==========================================================

USE redflag;

-- ==========================================================
-- PATTERN 1: VELOCITY FRAUD
-- What I'm looking for: Users making 30 or more distinct transactions on a single calendar date, indicating automated bot activity or account takeover.
-- Expected suspects: ~45-55 user-days
-- ==========================================================
SELECT 
    user_id,
    DATE(txn_time) AS attack_date,
    COUNT(*) AS daily_txn_count
FROM transactions
GROUP BY user_id, DATE(txn_time)
HAVING COUNT(*) >= 30
ORDER BY daily_txn_count DESC;
-- My findings: [FILL IN FROM RESULT GRID - e.g., Total rows returned and top 3 user_id values with their counts and dates]


-- ==========================================================
-- PATTERN 2: ROUND-AMOUNT CLUSTERING
-- What I'm looking for: Users with 15 or more transactions at exact round Rupee values (100, 200, 500, 1000, 2000, 5000, 10000), a classic money-laundering signature.
-- Expected suspects: 25
-- ==========================================================
SELECT 
    user_id,
    COUNT(*) AS round_txn_count,
    SUM(amount) AS total_round_amount
FROM transactions
WHERE amount IN (100.00, 200.00, 500.00, 1000.00, 2000.00, 5000.00, 10000.00)
GROUP BY user_id
HAVING COUNT(*) >= 15
ORDER BY round_txn_count DESC;
-- My findings: [FILL IN FROM RESULT GRID - e.g., 25 suspect users flagged; list top 3 user_ids and counts]


-- ==========================================================
-- PATTERN 3: CARD TESTING
-- What I'm looking for: Users executing 30 or more micro-transactions (amount < 10) within a single day to validate stolen card dumps.
-- Expected suspects: 20
-- ==========================================================
SELECT 
    user_id,
    DATE(txn_time) AS test_date,
    COUNT(*) AS micro_txn_count
FROM transactions
WHERE amount < 10.00
GROUP BY user_id, DATE(txn_time)
HAVING COUNT(*) >= 30
ORDER BY micro_txn_count DESC;
-- My findings: [FILL IN FROM RESULT GRID - e.g., 20 suspect user-days flagged; list top 3 user_ids, counts, and dates]


-- ==========================================================
-- PATTERN 4: FAILED-THEN-SUCCEEDED PAIRS
-- What I'm looking for: Users with 20 or more instances where a FAILED transaction is retried and succeeds with the exact same amount within 2 minutes.
-- Expected suspects: 25
-- ==========================================================
SELECT 
    f.user_id,
    COUNT(*) AS retry_success_pairs
FROM transactions f
JOIN transactions s
    ON f.user_id = s.user_id
    AND f.amount = s.amount
    AND s.txn_time > f.txn_time
    AND TIMESTAMPDIFF(SECOND, f.txn_time, s.txn_time) <= 120
WHERE f.status = 'FAILED'
  AND s.status = 'SUCCESS'
GROUP BY f.user_id
HAVING COUNT(*) >= 20
ORDER BY retry_success_pairs DESC;
-- My findings: [FILL IN FROM RESULT GRID - e.g., 25 suspect users flagged; list top 3 user_ids and pair counts]


-- ==========================================================
-- PATTERN 5: ODD-HOUR CONCENTRATION
-- What I'm looking for: Users with at least 30 total transactions where 80% or more occur between 2:00 AM and 4:59 AM (hours 2, 3, and 4).
-- Expected suspects: 20
-- ==========================================================
SELECT 
    user_id,
    COUNT(*) AS total_txns,
    SUM(CASE WHEN HOUR(txn_time) BETWEEN 2 AND 4 THEN 1 ELSE 0 END) AS odd_hour_txns,
    ROUND(100.0 * SUM(CASE WHEN HOUR(txn_time) BETWEEN 2 AND 4 THEN 1 ELSE 0 END) / COUNT(*), 2) AS odd_hour_pct
FROM transactions
GROUP BY user_id
HAVING COUNT(*) >= 30
   AND (SUM(CASE WHEN HOUR(txn_time) BETWEEN 2 AND 4 THEN 1 ELSE 0 END) / COUNT(*)) >= 0.80
ORDER BY odd_hour_pct DESC, total_txns DESC;
-- My findings: [FILL IN FROM RESULT GRID - e.g., 20 suspect users flagged; list top 3 user_ids and odd-hour percentages]




-- ==========================================================
-- PATTERN 6: MULE ACCOUNTS
-- What I'm looking for: Accounts acting as pass-through money mules with 5 or more CREDIT transactions followed within 30 minutes by a DEBIT of at least 70% of the credited amount.
-- Expected suspects: 30
-- ==========================================================
SELECT 
    c.user_id,
    COUNT(*) AS mule_transfer_count,
    SUM(c.amount) AS total_credited_volume
FROM transactions c
WHERE c.txn_type = 'CREDIT'
  AND EXISTS (
      SELECT 1
      FROM transactions d
      WHERE d.user_id = c.user_id
        AND d.txn_type = 'DEBIT'
        AND d.txn_time > c.txn_time
        AND TIMESTAMPDIFF(MINUTE, c.txn_time, d.txn_time) <= 30
        AND d.amount >= 0.70 * c.amount
  )
GROUP BY c.user_id
HAVING COUNT(*) >= 5
ORDER BY mule_transfer_count DESC;
-- My findings: [FILL IN FROM RESULT GRID - e.g., 30 suspect mule accounts flagged; list top 3 user_ids and transfer counts]


-- ==========================================================
-- PATTERN 7: REFUND ABUSE
-- What I'm looking for: Users with 20 or more total transactions whose refund rate exceeds 40% of their total transactions.
-- Expected suspects: 24-25
-- ==========================================================
SELECT 
    user_id,
    COUNT(*) AS total_txns,
    SUM(CASE WHEN txn_type = 'REFUND' THEN 1 ELSE 0 END) AS refund_count,
    ROUND(100.0 * SUM(CASE WHEN txn_type = 'REFUND' THEN 1 ELSE 0 END) / COUNT(*), 2) AS refund_rate_pct
FROM transactions
GROUP BY user_id
HAVING COUNT(*) >= 20
   AND (SUM(CASE WHEN txn_type = 'REFUND' THEN 1 ELSE 0 END) / COUNT(*)) > 0.40
ORDER BY refund_rate_pct DESC, refund_count DESC;
-- My findings: [FILL IN FROM RESULT GRID - e.g., 24-25 suspect users flagged; list top 3 user_ids and refund rates]


-- ==========================================================
-- PATTERN 8: MERCHANT COLLUSION
-- What I'm looking for: Merchants where the top 5 users by transaction volume account for more than 60% of the merchant's total revenue.
-- Expected suspects: 15 merchants (IDs 1-15)
-- ==========================================================
WITH merchant_user_vol AS (
    SELECT 
        merchant_id,
        user_id,
        SUM(amount) AS user_volume,
        ROW_NUMBER() OVER (PARTITION BY merchant_id ORDER BY SUM(amount) DESC) AS rn
    FROM transactions
    GROUP BY merchant_id, user_id
),
merchant_totals AS (
    SELECT 
        merchant_id,
        SUM(user_volume) AS total_merchant_volume,
        SUM(CASE WHEN rn <= 5 THEN user_volume ELSE 0 END) AS top5_user_volume
    FROM merchant_user_vol
    GROUP BY merchant_id
)
SELECT 
    merchant_id,
    ROUND(top5_user_volume, 2) AS top5_volume,
    ROUND(total_merchant_volume, 2) AS total_volume,
    ROUND(100.0 * top5_user_volume / total_merchant_volume, 2) AS top5_share_pct
FROM merchant_totals
WHERE (top5_user_volume / total_merchant_volume) > 0.60
ORDER BY merchant_id ASC;
-- My findings: [FILL IN FROM RESULT GRID - e.g., 15 colluding merchants (IDs 1 to 15) flagged; list top 3 merchant_ids and share percentages]


-- ==========================================================
-- PATTERN 9: JUST-UNDER-THRESHOLD (STRUCTURING / SMURFING)
-- What I'm looking for: Users executing 10 or more transactions at exactly Rs. 9,999.00 to evade the Rs. 10,000 KYC reporting threshold.
-- Expected suspects: 20
-- ==========================================================
SELECT 
    user_id,
    COUNT(*) AS structuring_txn_count,
    SUM(amount) AS total_structured_amount
FROM transactions
WHERE amount = 9999.00
GROUP BY user_id
HAVING COUNT(*) >= 10
ORDER BY structuring_txn_count DESC;
-- My findings: [FILL IN FROM RESULT GRID - e.g., 20 suspect users flagged; list top 3 user_ids and transaction counts]


-- ==========================================================
-- PATTERN 10: DORMANT-THEN-ACTIVE
-- What I'm looking for: Accounts inactive for 90+ days between consecutive transactions that suddenly execute 15+ transactions after reawakening.
-- Expected suspects: 25-27
-- ==========================================================
WITH ordered_txns AS (
    SELECT 
        user_id,
        txn_time,
        LAG(txn_time) OVER (PARTITION BY user_id ORDER BY txn_time) AS prev_txn_time
    FROM transactions
),
dormant_reawakening AS (
    SELECT 
        user_id,
        MIN(txn_time) AS wake_time,
        MAX(TIMESTAMPDIFF(DAY, prev_txn_time, txn_time)) AS max_dormant_days
    FROM ordered_txns
    WHERE prev_txn_time IS NOT NULL
      AND TIMESTAMPDIFF(DAY, prev_txn_time, txn_time) >= 90
    GROUP BY user_id
)
SELECT 
    d.user_id,
    d.max_dormant_days,
    d.wake_time,
    COUNT(t.txn_id) AS post_gap_txn_count
FROM dormant_reawakening d
JOIN transactions t
    ON d.user_id = t.user_id
    AND t.txn_time >= d.wake_time
GROUP BY d.user_id, d.max_dormant_days, d.wake_time
HAVING COUNT(t.txn_id) >= 15
ORDER BY post_gap_txn_count DESC;
-- My findings: [FILL IN FROM RESULT GRID - e.g., 25-27 suspect users flagged; list top 3 user_ids, dormant days, and post-gap counts]


---




-- ==========================================================
-- PATTERN 11: VELOCITY SPIKE
-- What I'm looking for: Users whose peak monthly transaction count is at least 5x their historical monthly average (with peak >= 20 transactions).
-- Expected suspects: ~35-45
-- ==========================================================
WITH monthly_counts AS (
    SELECT 
        user_id,
        DATE_FORMAT(txn_time, '%Y-%m') AS txn_month,
        COUNT(*) AS month_txn_count
    FROM transactions
    GROUP BY user_id, DATE_FORMAT(txn_time, '%Y-%m')
),
user_stats AS (
    SELECT 
        user_id,
        MAX(month_txn_count) AS peak_monthly_txns,
        AVG(month_txn_count) AS avg_monthly_txns
    FROM monthly_counts
    GROUP BY user_id
)
SELECT 
    user_id,
    peak_monthly_txns,
    ROUND(avg_monthly_txns, 2) AS avg_monthly_txns,
    ROUND(peak_monthly_txns / avg_monthly_txns, 2) AS spike_multiplier
FROM user_stats
WHERE peak_monthly_txns >= 20
  AND (peak_monthly_txns / avg_monthly_txns) >= 5.0
ORDER BY spike_multiplier DESC, peak_monthly_txns DESC;
-- My findings: [FILL IN FROM RESULT GRID - e.g., Total rows returned within 35-45; list top 3 user_ids and spike multipliers]


-- ==========================================================
-- PATTERN 12: GEOGRAPHIC IMPOSSIBILITY
-- What I'm looking for: Users with consecutive transactions occurring in two different Indian cities within 60 minutes of each other.
-- Expected suspects: 15
-- ==========================================================
WITH city_transitions AS (
    SELECT 
        user_id,
        city AS current_city,
        txn_time AS curr_time,
        LAG(city) OVER (PARTITION BY user_id ORDER BY txn_time) AS prev_city,
        LAG(txn_time) OVER (PARTITION BY user_id ORDER BY txn_time) AS prev_time
    FROM transactions
)
SELECT 
    user_id,
    COUNT(*) AS impossible_jump_count,
    MIN(TIMESTAMPDIFF(MINUTE, prev_time, current_time)) AS min_gap_minutes
FROM city_transitions
WHERE prev_city IS NOT NULL
  AND current_city <> prev_city
  AND TIMESTAMPDIFF(MINUTE, prev_time, curr_time) <= 60
GROUP BY user_id
ORDER BY impossible_jump_count DESC, min_gap_minutes ASC;
-- My findings: [FILL IN FROM RESULT GRID - e.g., 15 suspect users flagged; list top 3 user_ids and impossible jump counts]




