-- Report r3: Claims operations manager reserve and settlement review. Requires 00_base_views.sql.

-- turn r3_t01: How many claims are open and how many are closed?
SELECT claim_status_code, count(DISTINCT claim_id) AS claims FROM gt_claims GROUP BY claim_status_code ORDER BY claim_status_code;

-- turn r3_t02: What is the total outstanding reserve in USD?
SELECT sum(outstanding_usd) AS outstanding_usd FROM gt_fin;

-- turn r3_t03: Split the outstanding reserve by original currency, in that currency.
SELECT currency_code, sum(outstanding_total) AS outstanding_native FROM gt_fin GROUP BY currency_code ORDER BY currency_code;

-- turn r3_t04: Which underwriting years do the open claims belong to?
SELECT uw_year, count(DISTINCT claim_id) AS open_claims FROM gt_claims WHERE claim_status_code = 'Open' GROUP BY uw_year ORDER BY uw_year;

-- turn r3_t05: What is the total paid loss in USD?
SELECT sum(paid_usd) AS paid_usd FROM gt_fin;

-- turn r3_t06: Show paid loss in original currency, by currency.
SELECT currency_code, sum(paid_total) AS paid_native FROM gt_fin GROUP BY currency_code ORDER BY currency_code;

-- turn r3_t07: What is the average number of days from accident date to close date for closed claims?
SELECT avg(datediff(close_date, accident_date)) AS avg_days_to_close FROM gt_claims WHERE claim_status_code = 'Closed' AND close_date IS NOT NULL;

-- turn r3_t08: What share of total incurred loss (USD) has already been paid?
SELECT sum(paid_usd) / sum(incurred_usd) AS paid_share FROM gt_fin;
