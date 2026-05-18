-- Week-over-Week Change
-- Calculates WoW revenue and ROAS change per client using LAG().
-- Useful for recurring performance reports and trend monitoring.

WITH weekly_metrics AS (
    SELECT
        client_id,
        client_name,
        DATE_TRUNC('week', date) AS week_start,
        SUM(spend) AS total_spend,
        SUM(revenue) AS total_revenue,
        ROUND(SUM(revenue) / NULLIF(SUM(spend), 0), 2) AS roas
    FROM campaign_performance
    GROUP BY client_id, client_name, DATE_TRUNC('week', date)
)

SELECT
    client_id,
    client_name,
    week_start,
    total_spend,
    total_revenue,
    roas,
    -- Prior week values
    LAG(total_revenue) OVER (
        PARTITION BY client_id
        ORDER BY week_start
    ) AS prior_week_revenue,
    LAG(roas) OVER (
        PARTITION BY client_id
        ORDER BY week_start
    ) AS prior_week_roas,
    -- WoW change calculations
    ROUND(
        (total_revenue - LAG(total_revenue) OVER (PARTITION BY client_id ORDER BY week_start))
        / NULLIF(LAG(total_revenue) OVER (PARTITION BY client_id ORDER BY week_start), 0) * 100
    , 1) AS revenue_wow_pct,
    ROUND(
        (roas - LAG(roas) OVER (PARTITION BY client_id ORDER BY week_start))
        / NULLIF(LAG(roas) OVER (PARTITION BY client_id ORDER BY week_start), 0) * 100
    , 1) AS roas_wow_pct
FROM weekly_metrics
ORDER BY client_id, week_start DESC;
