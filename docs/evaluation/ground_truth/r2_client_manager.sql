-- Report r2: Client relationship manager account review. Requires 00_base_views.sql.
-- Client premium = premium of the policies linked to the client through its claims (policies without claims have no client).

-- turn r2_t01: How many clients have at least one claim?
SELECT count(DISTINCT client_party_id) AS clients FROM gt_claims;

-- turn r2_t02: Who are the top 5 clients by incurred loss in USD?
SELECT client_party_id, client_name, sum(incurred_usd) AS incurred_usd FROM gt_fin
GROUP BY client_party_id, client_name ORDER BY incurred_usd DESC LIMIT 5;

-- turn r2_t03: What is the incurred loss ratio for each of those top 5 clients?
WITH l AS (SELECT client_party_id, client_name, sum(incurred_usd) AS incurred_usd FROM gt_fin GROUP BY client_party_id, client_name),
     p AS (SELECT cp.client_party_id, sum(p.premium_usd) AS premium_usd FROM gt_client_policy cp JOIN gt_policy p ON p.policy_id = cp.policy_id GROUP BY cp.client_party_id)
SELECT l.client_party_id, l.client_name, l.incurred_usd, p.premium_usd, l.incurred_usd / p.premium_usd AS loss_ratio
FROM l JOIN p ON p.client_party_id = l.client_party_id ORDER BY l.incurred_usd DESC LIMIT 5;

-- turn r2_t04: How many claims does the top client have?
WITH t AS (SELECT client_party_id FROM gt_fin GROUP BY client_party_id ORDER BY sum(incurred_usd) DESC LIMIT 1)
SELECT count(DISTINCT claim_id) AS claims FROM gt_claims WHERE client_party_id IN (SELECT client_party_id FROM t);

-- turn r2_t05: Show that top client's incurred loss in original currency, by currency.
WITH t AS (SELECT client_party_id FROM gt_fin GROUP BY client_party_id ORDER BY sum(incurred_usd) DESC LIMIT 1)
SELECT currency_code, sum(incurred_total) AS incurred_native FROM gt_fin
WHERE client_party_id IN (SELECT client_party_id FROM t) GROUP BY currency_code ORDER BY currency_code;

-- turn r2_t06: How many clients have an incurred loss ratio above 100%?
WITH l AS (SELECT client_party_id, sum(incurred_usd) AS incurred_usd FROM gt_fin GROUP BY client_party_id),
     p AS (SELECT cp.client_party_id, sum(p.premium_usd) AS premium_usd FROM gt_client_policy cp JOIN gt_policy p ON p.policy_id = cp.policy_id GROUP BY cp.client_party_id)
SELECT count(*) AS clients_over_100pct FROM l JOIN p ON p.client_party_id = l.client_party_id WHERE l.incurred_usd / p.premium_usd > 1;

-- turn r2_t07: What is the average claim severity in USD across all claims?
SELECT sum(incurred_usd) / count(DISTINCT claim_id) AS avg_severity_usd FROM gt_fin;

-- turn r2_t08: How many policies have no claims at all?
SELECT count(*) AS policies_without_claims FROM gt_policy p WHERE NOT EXISTS (SELECT 1 FROM gt_claims c WHERE c.policy_id = p.policy_id);
