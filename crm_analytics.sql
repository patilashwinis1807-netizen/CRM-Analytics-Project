USE crm_db;

SHOW TABLES;
-- 1. Total Leads --
SELECT COUNT(*) AS Total_Leads
FROM `lead`;

-- 2. Converted Leads --
SELECT
    COUNT(*) AS Converted_Leads
FROM `lead`
WHERE Converted = 1;
 
 -- 3.Lead_Conversion_Rate -- 
  SELECT
    CONCAT(
        ROUND(
            COUNT(CASE WHEN Converted = 1 THEN 1 END)
            / COUNT(*) * 100,
            2
        ),
        '%'
    ) AS Lead_Conversion_Rate
FROM `lead`;

-- 4. Converted Accounts --
SELECT
    COUNT(DISTINCT `Converted Account ID`) AS Converted_Accounts
FROM `lead`
WHERE `Converted Account ID` IS NOT NULL;

-- 5. Converted Opportunities --
SELECT
    COUNT(DISTINCT `Converted Opportunity ID`)
    AS Converted_Opportunities
FROM `lead`
WHERE `Converted Opportunity ID` IS NOT NULL;

-- 6. Expected Revenue (Converted) --
SELECT
    CONCAT(
        '$',
        FORMAT(SUM(o.Amount) / 1000000, 2),
        'M'
    ) AS Expected_Revenue
FROM `opportunity` o
JOIN (
    SELECT DISTINCT `Converted Opportunity ID`
    FROM `lead`
    WHERE `Converted Opportunity ID` IS NOT NULL
) l
ON o.`Opportunity ID` = l.`Converted Opportunity ID`;

-- 7. Average Lead Score -------
SELECT
    ROUND(AVG(`Lead Score`), 2) AS Avg_Lead_Score
FROM `lead`
WHERE `Lead Score` IS NOT NULL;

-- 8. Average Age of Open Leads ---
SELECT
    ROUND(
        AVG(DATEDIFF('2021-12-31', `Created Date`)),
        1
    ) AS Avg_Age_Open_Leads
FROM `lead`
WHERE `Converted` = 0;

-- Opportunity Dashboard – KPI 1----

-- 1. Total Opportunities-- 
SELECT
    COUNT(*) AS Total_Opportunities
FROM `opportunity`;

-- 2. Active (Open) Opportunities --- 
SELECT COUNT(*) AS Active_Open_Opportunities
FROM `opportunity`
WHERE `Stage` NOT IN ('Closed Won', 'Closed Lost');

-- 3. Total Won Revenue ---
SELECT
    CONCAT('$', FORMAT(SUM(`Amount`) / 1000000, 2), 'M') AS Total_Won_Revenue
FROM `opportunity`
WHERE `Stage` = 'Closed Won';

-- 4. Win Rate -- 
SELECT
    CONCAT(
        ROUND(
            SUM(CASE WHEN `Stage` = 'Closed Won' THEN 1 ELSE 0 END)
            / NULLIF(
                SUM(CASE WHEN `Stage` IN ('Closed Won', 'Closed Lost') THEN 1 ELSE 0 END),
                0
            ) * 100,
            2
        ),
        '%'
    ) AS Win_Rate
FROM `opportunity`;

-- 5. Loss Rate -- 
SELECT
    CONCAT(
        ROUND(
            SUM(CASE WHEN `Stage` = 'Closed Lost' THEN 1 ELSE 0 END)
            / NULLIF(
                SUM(CASE WHEN `Stage` IN ('Closed Won', 'Closed Lost') THEN 1 ELSE 0 END),
                0
            ) * 100,
            2
        ),
        '%'
    ) AS Loss_Rate
FROM `opportunity`;

-- 6. Opportunity Conversion Rate ---
SELECT
    CONCAT(
        ROUND(
            SUM(CASE WHEN `Stage` = 'Closed Won' THEN 1 ELSE 0 END)
            / COUNT(*) * 100,
            2
        ),
        '%'
    ) AS Opportunity_Conversion_Rate
FROM `opportunity`;

-- 7. Expected Pipeline Value -- 
SELECT
    CONCAT('$', FORMAT(SUM(`Expected Amount`) / 1000000, 2), 'M')
    AS Expected_Pipeline_Value
FROM `opportunity`
WHERE `Stage` NOT IN ('Closed Won', 'Closed Lost');

-- 8. Average Deal Size (Won) ---
SELECT
    CONCAT(
        '$',
        FORMAT(
            SUM(CASE WHEN `Won` = 1 THEN `Amount` ELSE 0 END)
            / NULLIF(SUM(CASE WHEN `Won` = 1 THEN 1 ELSE 0 END), 0),
            0
        )
    ) AS Avg_Deal_Size_Won
FROM `opportunity`;

-- 9. Average Days to Close (Won) ---
SELECT
    ROUND(
        AVG(DATEDIFF(`Close Date`, `Created Date`)),
        1
    ) AS Avg_Days_to_Close_Won
FROM `opportunity`
WHERE `Won` = 1
  AND `Close Date` IS NOT NULL
  AND `Created Date` IS NOT NULL;
  
  -- 10. Expected vs Forecast Trend -- 
  SELECT
    DATE_FORMAT(`Close Date`, '%Y-%m') AS Month,
    `Forecast Category`,
    ROUND(SUM(`Expected Amount`), 2) AS Expected_Amount,
    ROUND(SUM(`Amount`), 2) AS Actual_Amount
FROM `opportunity`
WHERE `Close Date` IS NOT NULL
GROUP BY
    DATE_FORMAT(`Close Date`, '%Y-%m'),
    `Forecast Category`
ORDER BY Month;

-- 11. Active vs Total Opportunities Trend --- 
SELECT
    DATE_FORMAT(`Created Date`, '%Y-%m') AS Month,
    SUM(
        CASE
            WHEN `Stage` NOT IN ('Closed Won', 'Closed Lost')
            THEN 1 ELSE 0
        END
    ) AS Active_Opportunities,
    COUNT(*) AS Total_Opportunities
FROM `opportunity`
WHERE `Created Date` IS NOT NULL
GROUP BY DATE_FORMAT(`Created Date`, '%Y-%m')
ORDER BY Month;

-- 12. Closed Won vs Total Opportunities Trend ---
SELECT
    DATE_FORMAT(`Close Date`, '%Y-%m') AS Month,
    SUM(
        CASE
            WHEN `Stage` = 'Closed Won' THEN 1
            ELSE 0
        END
    ) AS Closed_Won_Opportunities,
    COUNT(*) AS Total_Opportunities
FROM `opportunity`
WHERE `Close Date` IS NOT NULL
GROUP BY DATE_FORMAT(`Close Date`, '%Y-%m')
ORDER BY Month;

-- 13. Closed Won vs Total Closed Trend --
select
    DATE_FORMAT(`Close Date`, '%Y-%m') AS Month,
    SUM(
        CASE
            WHEN `Stage` = 'Closed Won' THEN 1
            ELSE 0
        END
    ) AS Closed_Won_Opportunities,
    COUNT(*) AS Total_Opportunities
FROM `opportunity`
WHERE `Close Date` IS NOT NULL
GROUP BY DATE_FORMAT(`Close Date`, '%Y-%m')
ORDER BY Month;

-- 14. Expected Amount by Opportunity Type -- 
SELECT
    COALESCE(`Opportunity Type`, 'Unspecified') AS Opportunity_Type,
    ROUND(SUM(`Expected Amount`), 2) AS Expected_Amount
FROM `opportunity`
GROUP BY COALESCE(`Opportunity Type`, 'Unspecified')
ORDER BY Expected_Amount DESC;

-- 15. Opportunities by Industry ---
SELECT
    COALESCE(a.`Industry`, 'Unspecified') AS Industry,
    COUNT(o.`Opportunity ID`) AS Total_Opportunities
FROM `opportunity` o
LEFT JOIN `account` a
    ON o.`Account ID` = a.`Account ID`
GROUP BY COALESCE(a.`Industry`, 'Unspecified')
ORDER BY Total_Opportunities DESC;


