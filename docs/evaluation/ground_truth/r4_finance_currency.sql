-- Report r4: Finance analyst currency and premium review. Requires 00_base_views.sql.

-- turn r4_t01: What is the total incurred loss for claims in GBP, in original currency?
SELECT sum(incurred_total) AS incurred_gbp FROM gt_fin WHERE currency_code = 'GBP';

-- turn r4_t02: And for EUR?
SELECT sum(incurred_total) AS incurred_eur FROM gt_fin WHERE currency_code = 'EUR';

-- turn r4_t03: And for USD-denominated claims?
SELECT sum(incurred_total) AS incurred_usd_native FROM gt_fin WHERE currency_code = 'USD';

-- turn r4_t04: Convert incurred loss to USD and show it by original currency.
SELECT currency_code, sum(incurred_usd) AS incurred_usd FROM gt_fin GROUP BY currency_code ORDER BY currency_code;

-- turn r4_t05: What is the gross written premium by underwriting year?
SELECT uw_year, sum(premium_usd) AS premium_usd FROM gt_policy GROUP BY uw_year ORDER BY uw_year;

-- turn r4_t06: What is the incurred loss ratio for underwriting year 2025?
SELECT (SELECT sum(incurred_usd) FROM gt_fin WHERE uw_year = 2025) / (SELECT sum(premium_usd) FROM gt_policy WHERE uw_year = 2025) AS loss_ratio_2025;

-- turn r4_t07: Which single claim has the largest incurred loss in USD, and how much is it?
SELECT claim_id, sum(incurred_usd) AS incurred_usd FROM gt_fin GROUP BY claim_id ORDER BY incurred_usd DESC LIMIT 1;

-- turn r4_t08: What is the paid loss ratio overall?
SELECT (SELECT sum(paid_usd) FROM gt_fin) / (SELECT sum(premium_usd) FROM gt_policy) AS paid_loss_ratio;
