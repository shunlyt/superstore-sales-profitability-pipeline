USE retail_analytics;
-- 1. Overall Business KPIs (Total Revenue, Total Profit, Profit Margin %, Total Orders)
SELECT 
    COUNT(DISTINCT `Order ID`) AS total_orders,
    ROUND(SUM(Sales), 2) AS total_revenue,
    ROUND(SUM(Profit), 2) AS total_profit,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS profit_margin_pct
FROM superstore_sales;

-- 2. Profitability by Category & Sub-Category (Spotting Loss-Makers)
SELECT 
    Category,
    `Sub-Category`,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS margin_pct
FROM superstore_sales
GROUP BY Category, `Sub-Category`
ORDER BY total_profit ASC;

-- 3. Impact of Discounts on Profit Margin (Actionable Pricing Insight)
SELECT 
    CASE 
        WHEN Discount = 0 THEN '0% (No Discount)'
        WHEN Discount <= 0.20 THEN '1% - 20% Discount'
        ELSE 'Over 20% Discount'
    END AS discount_tier,
    COUNT(*) AS line_items,
    ROUND(AVG(Sales), 2) AS avg_sales,
    ROUND(AVG(Profit), 2) AS avg_profit
FROM superstore_sales
GROUP BY discount_tier
ORDER BY avg_profit DESC;

-- 4. Regional & Customer Segment Performance
SELECT 
    Region,
    Segment,
    COUNT(DISTINCT `Order ID`) AS orders,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit
FROM superstore_sales
GROUP BY Region, Segment
ORDER BY Region, total_profit DESC;

-- 5. Shipping Mode Usage & Volume
SELECT 
    `Ship Mode`,
    COUNT(DISTINCT `Order ID`) AS total_orders,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(AVG(Profit), 2) AS avg_profit_per_item
FROM superstore_sales
GROUP BY `Ship Mode`
ORDER BY total_orders DESC;