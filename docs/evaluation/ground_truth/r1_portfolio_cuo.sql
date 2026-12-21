-- Report r1: Chief Underwriting Officer portfolio review. Requires 00_base_views.sql.

-- turn r1_t01: What is the total gross written premium in USD across all policies?
SELECT sum(premium_usd) AS premium_usd FROM gt_policy;

-- turn r1_t02: And what is the total gross incurred loss in USD?
SELECT sum(incurred_usd) AS incurred_usd FROM gt_fin;

-- turn r1_t03: So what is the overall incurred loss ratio?
SELECT (SELECT sum(incurred_usd) FROM gt_fin) / (SELECT sum(premium_usd) FROM gt_policy) AS loss_ratio;

-- turn r1_t04: Break the incurred loss ratio down by underwriting year.
WITH p AS (SELECT uw_year, sum(premium_usd) AS premium_usd FROM gt_policy GROUP BY uw_year),
     l AS (SELECT uw_year, sum(incurred_usd) AS incurred_usd FROM gt_fin GROUP BY uw_year)
SELECT p.uw_year, p.premium_usd, coalesce(l.incurred_usd, 0) AS incurred_usd, coalesce(l.incurred_usd, 0) / p.premium_usd AS loss_ratio
FROM p LEFT JOIN l ON l.uw_year = p.uw_year ORDER BY p.uw_year;

-- turn r1_t05: Which underwriting year has the highest loss ratio?
WITH p AS (SELECT uw_year, sum(premium_usd) AS premium_usd FROM gt_policy GROUP BY uw_year),
     l AS (SELECT uw_year, sum(incurred_usd) AS incurred_usd FROM gt_fin GROUP BY uw_year)
SELECT p.uw_year, coalesce(l.incurred_usd, 0) / p.premium_usd AS loss_ratio
FROM p LEFT JOIN l ON l.uw_year = p.uw_year ORDER BY loss_ratio DESC LIMIT 1;

-- turn r1_t06: How many claims were there in each underwriting year?
SELECT uw_year, count(DISTINCT claim_id) AS claims FROM gt_claims GROUP BY uw_year ORDER BY uw_year;

-- turn r1_t07: What is the claim frequency per policy for each underwriting year?
WITH p AS (SELECT uw_year, count(*) AS policies FROM gt_policy GROUP BY uw_year),
     c AS (SELECT uw_year, count(DISTINCT claim_id) AS claims FROM gt_claims GROUP BY uw_year)
SELECT p.uw_year, coalesce(c.claims, 0) / p.policies AS claims_per_policy
FROM p LEFT JOIN c ON c.uw_year = p.uw_year ORDER BY p.uw_year;

-- turn r1_t08: Is the loss ratio net of recoveries any different? Give me the net loss ratio overall.
SELECT (SELECT sum(net_incurred_usd) FROM gt_fin) / (SELECT sum(premium_usd) FROM gt_policy) AS net_loss_ratio;
