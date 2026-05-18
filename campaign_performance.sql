-- Campaign Performance Metrics
-- Calculates ROAS, CPM, CTR, and CPA by campaign for a given date range.
-- Snowflake-compatible. Uses NULLIF to prevent division by zero.

WITH campaign_spend AS (
    SELECT
        c.campaign_id,
        c.campaign_name,
        c.client_name,
        SUM(d.spend)                                                    AS total_spend,
        SUM(d.impressions)                                              AS total_impressions,
        SUM(d.clicks)                                                   AS total_clicks,
        SUM(d.conversions)                                              AS total_conversions,
        SUM(d.revenue)                                                  AS total_revenue
    FROM campaigns c
    JOIN daily_stats d ON c.campaign_id = d.campaign_id
    WHERE d.date >= CURRENT_DATE - 30
    GROUP BY c.campaign_id, c.campaign_name, c.client_name
)

SELECT
    campaign_id,
    campaign_name,
    client_name,
    total_spend,
    total_impressions,
    total_clicks,
    total_conversions,
    total_revenue,
    -- ROAS: revenue per dollar spent
    ROUND(total_revenue / NULLIF(total_spend, 0), 2)                   AS roas,
    -- CPM: cost per thousand impressions
    ROUND(total_spend / NULLIF(total_impressions, 0) * 1000, 2)        AS cpm,
    -- CTR: click-through rate
    ROUND(total_clicks / NULLIF(total_impressions, 0) * 100, 4)        AS ctr_pct,
    -- CPA: cost per acquisition
    ROUND(total_spend / NULLIF(total_conversions, 0), 2)               AS cpa
FROM campaign_spend
ORDER BY roas DESC;
