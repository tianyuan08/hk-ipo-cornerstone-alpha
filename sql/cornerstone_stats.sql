-- sql/cornerstone_stats.sql
-- 目的：按基石投资者类型统计首日与解禁期(180天)的超额收益(Alpha)与破发率

WITH clean_deals AS (
    SELECT
        ticker,
        company_name,
        sector,
        top_cornerstone_type,
        proceeds_hkd_m,
        cornerstone_pct,
        day1_ret,
        day180_ret,
        -- 计算相对恒生指数的 180 天超额收益 (Alpha)
        (day180_ret - hsi_day180_ret) AS alpha_180d,
        CASE WHEN day1_ret < 0 THEN 1 ELSE 0 END AS is_break_day1,
        CASE WHEN day180_ret < 0 THEN 1 ELSE 0 END AS is_break_180d
    FROM ipo_deals
    WHERE offer_price > 0
      AND listing_date >= '2024-01-01'
)
SELECT
    top_cornerstone_type,
    COUNT(*) AS deal_count,
    ROUND(AVG(cornerstone_pct) * 100, 1) AS avg_cornerstone_pct,
    ROUND(AVG(is_break_day1) * 100, 1) AS break_rate_day1_pct,
    ROUND(AVG(is_break_180d) * 100, 1) AS break_rate_180d_pct,
    ROUND(AVG(alpha_180d) * 100, 2) AS avg_alpha_180d_pct
FROM clean_deals
GROUP BY top_cornerstone_type
ORDER BY avg_alpha_180d_pct DESC;