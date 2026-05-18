-- Budget Pacing
-- Identifies campaigns pacing below 70% of expected spend based on
-- days elapsed vs. total campaign length. Flags at-risk campaigns
-- before they miss delivery targets.

WITH campaign_pacing AS (
    SELECT
        c.campaign_id,
        c.campaign_name,
        c.client_name,
        c.total_budget,
        c.start_date,
        c.end_date,
        COALESCE(SUM(d.spend), 0) AS actual_spend,
        -- Fraction of campaign days elapsed
        DATEDIFF('day', c.start_date, CURRENT_DATE)
            / NULLIF(DATEDIFF('day', c.start_date, c.end_date), 0) AS pct_days_elapsed,
        -- Expected spend based on linear pacing
        c.total_budget *
            DATEDIFF('day', c.start_date, CURRENT_DATE)
            / NULLIF(DATEDIFF('day', c.start_date, c.end_date), 0) AS expected_spend
    FROM campaigns c
    LEFT JOIN daily_stats d ON c.campaign_id = d.campaign_id
    WHERE c.start_date <= CURRENT_DATE
      AND c.end_date   >= CURRENT_DATE  -- active campaigns only
    GROUP BY
        c.campaign_id, c.campaign_name, c.client_name,
        c.total_budget, c.start_date, c.end_date
)

SELECT
    campaign_id,
    campaign_name,
    client_name,
    ROUND(actual_spend, 0) AS actual_spend,
    ROUND(expected_spend, 0) AS expected_spend,
    ROUND(actual_spend / NULLIF(expected_spend, 0) * 100, 1) AS pacing_pct,
    ROUND(expected_spend - actual_spend, 0) AS spend_gap,
    CASE
        WHEN actual_spend / NULLIF(expected_spend, 0) < 0.70 THEN 'At Risk'
        WHEN actual_spend / NULLIF(expected_spend, 0) < 0.85 THEN 'Behind'
        ELSE 'On Pace'
    END AS pacing_status
FROM campaign_pacing
WHERE expected_spend > 0
ORDER BY spend_gap DESC;
