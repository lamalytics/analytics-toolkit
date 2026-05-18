-- Top N Per Group
-- Returns the top N campaigns by ROAS for each client.
-- Uses ROW_NUMBER() with PARTITION BY — works in Snowflake, BigQuery, Redshift.
-- QUALIFY is Snowflake-specific and filters window results without a subquery.

-- Standard approach (works in all SQL dialects):
WITH ranked AS (
    SELECT
        client_id,
        client_name,
        campaign_id,
        campaign_name,
        ROUND(SUM(revenue) / NULLIF(SUM(spend), 0), 2) AS roas,
        ROW_NUMBER() OVER (
            PARTITION BY client_id
            ORDER BY SUM(revenue) / NULLIF(SUM(spend), 0) DESC
        ) AS rn
    FROM campaign_performance
    WHERE date >= CURRENT_DATE - 90
    GROUP BY client_id, client_name, campaign_id, campaign_name
)

SELECT
    client_id,
    client_name,
    campaign_id,
    campaign_name,
    roas
FROM ranked
WHERE rn <= 3  -- change to return top N
ORDER BY client_id, roas DESC;


-- Snowflake QUALIFY shorthand:
SELECT
    client_id,
    client_name,
    campaign_id,
    campaign_name,
    ROUND(SUM(revenue) / NULLIF(SUM(spend), 0), 2) AS roas
FROM campaign_performance
WHERE date >= CURRENT_DATE - 90
GROUP BY client_id, client_name, campaign_id, campaign_name
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY client_id
    ORDER BY SUM(revenue) / NULLIF(SUM(spend), 0) DESC
) <= 3
ORDER BY client_id, roas DESC;
