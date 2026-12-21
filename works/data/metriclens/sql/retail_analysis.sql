-- ============================================================
-- MetricLens · Superstore 零售经营分析 SQL（SQLite 3.25+ 语法，可直接运行）
-- 数据：data/superstore_clean.csv → 表 orders（9,994 行，2015-01-03 ~ 2018-12-30）
-- 验证：build 脚本用 Python sqlite3 逐条执行，结果与报告 / Excel 一致
-- ============================================================

-- Q1 · 年度经营总表（销售额、利润、利润率、订单量、客单价）
SELECT year,
       ROUND(SUM(sales), 1)                              AS sales,
       ROUND(SUM(profit), 1)                             AS profit,
       ROUND(SUM(profit) / SUM(sales) * 100, 1)          AS margin_pct,
       COUNT(DISTINCT order_id)                          AS orders,
       ROUND(SUM(sales) / COUNT(DISTINCT order_id), 1)   AS aov
FROM orders
GROUP BY year
ORDER BY year;

-- Q2 · 品类 × 年度：销售额、利润、利润率（加权口径）
SELECT year, category,
       ROUND(SUM(sales), 1)                     AS sales,
       ROUND(SUM(profit), 1)                    AS profit,
       ROUND(SUM(profit) / SUM(sales) * 100, 1) AS margin_pct
FROM orders
GROUP BY year, category
ORDER BY year, category;

-- Q3 · 2018 年各地区利润率（找出「卖得多但不赚钱」的地区）
SELECT region,
       ROUND(SUM(sales), 1)                     AS sales,
       ROUND(SUM(profit), 1)                    AS profit,
       ROUND(SUM(profit) / SUM(sales) * 100, 1) AS margin_pct
FROM orders
WHERE year = 2018
GROUP BY region
ORDER BY margin_pct;

-- Q4 · 月度趋势与环比（窗口函数 LAG）
WITH m AS (
  SELECT ym, SUM(sales) AS s, SUM(profit) AS p
  FROM orders GROUP BY ym
)
SELECT ym,
       ROUND(s, 1)                                        AS sales,
       ROUND(p, 1)                                        AS profit,
       ROUND(s - LAG(s) OVER (ORDER BY ym), 1)            AS mom_delta,
       ROUND((s / LAG(s) OVER (ORDER BY ym) - 1) * 100, 1) AS mom_pct
FROM m
ORDER BY ym;

-- Q5 · 异动归因（2018-11 vs 2018-10，按客户群拆分销售额变化）
WITH t AS (
  SELECT segment,
         SUM(CASE WHEN ym = '2018-11' THEN sales ELSE 0 END) AS cur,
         SUM(CASE WHEN ym = '2018-10' THEN sales ELSE 0 END) AS prev
  FROM orders
  WHERE ym IN ('2018-10', '2018-11')
  GROUP BY segment
)
SELECT segment,
       ROUND(prev, 1)                          AS prev_sales,
       ROUND(cur, 1)                           AS cur_sales,
       ROUND(cur - prev, 1)                    AS delta,
       ROUND((cur - prev) / NULLIF(prev, 0) * 100, 1) AS delta_pct
FROM t
ORDER BY delta DESC;

-- Q6 · 子品类增长：2015 vs 2018 销售额与 4 年增量（CAGR 在 Python / Excel 中计算）
SELECT sub_category,
       ROUND(SUM(CASE WHEN year = 2015 THEN sales END), 1) AS sales_2015,
       ROUND(SUM(CASE WHEN year = 2018 THEN sales END), 1) AS sales_2018,
       ROUND(SUM(CASE WHEN year = 2018 THEN sales END) - SUM(CASE WHEN year = 2015 THEN sales END), 1) AS delta
FROM orders
GROUP BY sub_category
ORDER BY sales_2018 DESC;

-- Q7 · 折扣区间与负利润：折扣越深，亏损订单占比越高？
SELECT CASE
         WHEN discount = 0            THEN '0（无折扣）'
         WHEN discount <= 0.2        THEN '0–20%'
         WHEN discount <= 0.4        THEN '20–40%'
         WHEN discount <= 0.6        THEN '40–60%'
         ELSE '>60%'
       END AS discount_band,
       COUNT(*)                                                   AS rows,
       ROUND(AVG(profit), 1)                                      AS avg_profit,
       ROUND(SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS neg_profit_pct
FROM orders
GROUP BY discount_band
ORDER BY MIN(discount), discount_band;

-- Q8 · 数据质量体检（与 DQ Checklist 对应）
SELECT COUNT(*)                                               AS rows,
       COUNT(DISTINCT row_id)                                AS distinct_row_ids,
       COUNT(DISTINCT order_id)                              AS orders,
       COUNT(DISTINCT customer_id)                           AS customers,
       COUNT(DISTINCT product_id)                            AS products,
       MIN(order_date)                                       AS min_date,
       MAX(order_date)                                       AS max_date,
       SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END)           AS neg_profit_rows,
       ROUND(SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS neg_profit_pct,
       MAX(discount)                                         AS max_discount
FROM orders;
