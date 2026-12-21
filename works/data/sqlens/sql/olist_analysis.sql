-- ============================================================
-- SQLens · Olist 电商 SQL 分析（24 条查询，SQLite 3.25+）
-- 数据：Olist Brazilian E-Commerce Public Dataset（Kaggle，CC BY-NC-SA 4.0）
-- 数据库：data/olist.sqlite（99,441 笔订单；已完成 96,478 笔，2016-09-15 至 2018-08-29）
-- 说明：每条 SQL 均在完整库实跑；结果见 sql/query_results.md
-- 数据口径：GMV = SUM(price + freight_value)，仅 order_status='delivered'；
--          评价按订单取最新一条（order_reviews 有 547 个订单多条评价）；
--          延迟 = late_days > 0（实际签收晚于预计签收；8 笔已交付订单缺少签收时间）。
-- ============================================================

-- ============================================================
-- 基础聚合
-- ============================================================

-- Q01 · 月度经营总览：订单、GMV、客单价
-- 问题：2017-01 到 2018-08 每月有多少单、多少 GMV、客单价多少？
-- Q01 月度经营总览（仅已完成订单 delivered；2017-01 至 2018-08 为完整月份）
SELECT
  o.purchase_month                                   AS month,
  COUNT(DISTINCT o.order_id)                         AS orders,
  ROUND(SUM(it.price + it.freight_value), 2)        AS gmv,
  ROUND(SUM(it.price + it.freight_value) / COUNT(DISTINCT o.order_id), 2) AS aov
FROM orders o
JOIN order_items it ON it.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.purchase_month BETWEEN '2017-01' AND '2018-08'
GROUP BY o.purchase_month
ORDER BY month;

-- Q02 · 各州订单量与收入 Top 10
-- 问题：哪些州贡献最多订单和收入？头部集中度有多高？
-- Q02 各州订单量与 GMV（delivered）
SELECT
  c.state,
  COUNT(DISTINCT o.order_id)                  AS orders,
  COUNT(DISTINCT c.customer_unique_id)        AS customers,
  ROUND(SUM(it.price + it.freight_value), 2) AS gmv,
  ROUND(SUM(it.price + it.freight_value) / COUNT(DISTINCT o.order_id), 2) AS aov
FROM orders o
JOIN customers c   ON c.customer_id = o.customer_id
JOIN order_items it ON it.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.state
ORDER BY gmv DESC
LIMIT 10;

-- Q03 · 品类收入 Top 10 与平均单价
-- 问题：哪些品类卖得最好？是走量还是走高价？
-- Q03 品类收入 Top 10（按商品金额 price，不含运费）
SELECT
  p.category_en,
  COUNT(*)                       AS items_sold,
  ROUND(SUM(it.price), 2)        AS revenue,
  ROUND(AVG(it.price), 2)        AS avg_price,
  COUNT(DISTINCT it.seller_id)   AS sellers
FROM order_items it
JOIN orders o   ON o.order_id = it.order_id AND o.order_status = 'delivered'
JOIN products p ON p.product_id = it.product_id
GROUP BY p.category_en
ORDER BY revenue DESC
LIMIT 10;

-- Q04 · 支付方式与分期结构
-- 问题：客户最常用什么方式付款？信用卡分几期？
-- Q04 支付方式结构
SELECT
  payment_type,
  COUNT(*)                            AS payments,
  ROUND(SUM(payment_value), 2)        AS total_value,
  ROUND(AVG(payment_installments), 2) AS avg_installments,
  ROUND(SUM(payment_value) / (SELECT SUM(payment_value) FROM order_payments) * 100, 1) AS value_share_pct
FROM order_payments
GROUP BY payment_type
ORDER BY total_value DESC;

-- ============================================================
-- 多表连接
-- ============================================================

-- Q05 · 晚到 vs 准时：评分与差评率差多少
-- 问题：物流晚到是否伤害评价？差多少？
-- Q05 晚到订单与准时订单的评价对比（仅 delivered；每条订单只取最新一条评价）
WITH rev AS (
  SELECT order_id, review_score
  FROM order_reviews
  WHERE rowid IN (SELECT MAX(rowid) FROM order_reviews GROUP BY order_id)
)
SELECT
  CASE WHEN o.late_days > 0 THEN '晚到' ELSE '准时' END AS delivery_flag,
  COUNT(*) AS reviewed_orders,
  ROUND(AVG(r.review_score), 2) AS avg_score,
  ROUND(AVG(CASE WHEN r.review_score <= 2 THEN 1.0 ELSE 0 END) * 100, 1) AS bad_review_pct,
  ROUND(AVG(CASE WHEN r.review_score = 5 THEN 1.0 ELSE 0 END) * 100, 1) AS five_star_pct
FROM orders o
JOIN rev r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered' AND o.late_days IS NOT NULL
GROUP BY delivery_flag
ORDER BY delivery_flag;

-- Q06 · 各州延迟交付率排行（订单量 ≥ 500）
-- 问题：哪些州的履约最不稳？
-- Q06 各州延迟交付率（delivered 且订单量 >= 500）
SELECT
  c.state,
  COUNT(*) AS orders,
  ROUND(SUM(CASE WHEN o.late_days > 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS late_pct,
  ROUND(AVG(o.delivery_days), 1) AS avg_delivery_days
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered' AND o.late_days IS NOT NULL
GROUP BY c.state
HAVING COUNT(*) >= 500
ORDER BY late_pct DESC
LIMIT 10;

-- Q07 · 卖家地域分布：卖家数与收入 Top 10 州
-- 问题：供给侧（卖家）是否也集中在东南部？
-- Q07 卖家所在州 Top 10：卖家数、卖出件数、收入
SELECT
  s.state,
  COUNT(DISTINCT s.seller_id)      AS sellers,
  COUNT(*)                         AS items_sold,
  ROUND(SUM(it.price), 2)          AS revenue
FROM order_items it
JOIN orders o   ON o.order_id = it.order_id AND o.order_status = 'delivered'
JOIN sellers s  ON s.seller_id = it.seller_id
GROUP BY s.state
ORDER BY revenue DESC
LIMIT 10;

-- Q08 · 五星好评率最高的品类（订单 ≥ 500）
-- 问题：哪些品类口碑最好？哪些品类差评多？
-- Q08 品类口碑：平均评分、五星率、差评率（按订单去重，订单数 >= 500）
WITH rev AS (
  SELECT order_id, review_score
  FROM order_reviews
  WHERE rowid IN (SELECT MAX(rowid) FROM order_reviews GROUP BY order_id)
),
order_cat AS (
  SELECT DISTINCT o.order_id, p.category_en
  FROM orders o
  JOIN order_items it ON it.order_id = o.order_id
  JOIN products p     ON p.product_id = it.product_id
  WHERE o.order_status = 'delivered'
)
SELECT
  oc.category_en,
  COUNT(*) AS orders,
  ROUND(AVG(r.review_score), 2) AS avg_score,
  ROUND(AVG(CASE WHEN r.review_score = 5 THEN 1.0 ELSE 0 END) * 100, 1) AS five_star_pct,
  ROUND(AVG(CASE WHEN r.review_score <= 2 THEN 1.0 ELSE 0 END) * 100, 1) AS bad_pct
FROM order_cat oc
JOIN rev r ON r.order_id = oc.order_id
GROUP BY oc.category_en
HAVING COUNT(*) >= 500
ORDER BY avg_score DESC, orders DESC
LIMIT 10;

-- ============================================================
-- 子查询与 CTE
-- ============================================================

-- Q09 · 哪些州的客单价高于全站平均？
-- 问题：全站客单价 159.83 元，哪些州更高？
-- Q09 各州客单价 vs 全站平均客单价（标量子查询）
WITH state_aov AS (
  SELECT c.state,
         COUNT(DISTINCT o.order_id)                   AS orders,
         SUM(it.price + it.freight_value)             AS gmv
  FROM orders o
  JOIN customers c    ON c.customer_id = o.customer_id
  JOIN order_items it ON it.order_id = o.order_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.state
),
overall AS (
  SELECT SUM(gmv) / SUM(orders) AS aov_all FROM state_aov
)
SELECT s.state, s.orders, ROUND(s.gmv / s.orders, 2) AS aov,
       ROUND(o.aov_all, 2) AS overall_aov,
       ROUND(s.gmv / s.orders - o.aov_all, 2) AS diff
FROM state_aov s CROSS JOIN overall o
WHERE s.orders >= 300 AND s.gmv / s.orders > o.aov_all
ORDER BY aov DESC
LIMIT 10;

-- Q10 · 复购客户：3.0% 的人贡献多少？
-- 问题：有多少客户买过两次？他们贡献多少 GMV？
-- Q10 复购客户 vs 一次性客户：人数、订单、GMV 与占比
WITH per_customer AS (
  SELECT c.customer_unique_id,
         COUNT(DISTINCT o.order_id)                 AS orders,
         SUM(it.price + it.freight_value)           AS gmv
  FROM orders o
  JOIN customers c    ON c.customer_id = o.customer_id
  JOIN order_items it ON it.order_id = o.order_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_unique_id
)
SELECT
  CASE WHEN orders >= 2 THEN '复购客户（≥2 单）' ELSE '一次性客户' END AS customer_group,
  COUNT(*)                                          AS customers,
  ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM per_customer), 1) AS customer_pct,
  SUM(orders)                                       AS orders,
  ROUND(SUM(gmv), 2)                                AS gmv,
  ROUND(SUM(gmv) * 100.0 / (SELECT SUM(gmv) FROM per_customer), 2) AS gmv_pct,
  ROUND(SUM(gmv) / SUM(orders), 2)                  AS aov
FROM per_customer
GROUP BY customer_group;

-- Q11 · 新客 vs 老客的月度 GMV 拆分
-- 问题：每月 GMV 里多少来自新客首单、多少来自老客复购？
-- Q11 月度 GMV 拆分：新客（当月完成首单） vs 老客（此前已有首单）
WITH order_value AS (
  SELECT o.order_id, o.customer_id, o.purchase_month,
         SUM(it.price + it.freight_value) AS gmv
  FROM orders o JOIN order_items it ON it.order_id = o.order_id
  WHERE o.order_status = 'delivered' AND o.purchase_month BETWEEN '2017-01' AND '2018-08'
  GROUP BY o.order_id
),
first_month AS (
  SELECT customer_unique_id, MIN(purchase_month) AS first_month
  FROM orders o JOIN customers c ON c.customer_id = o.customer_id
  WHERE o.order_status = 'delivered'
  GROUP BY customer_unique_id
)
SELECT
  v.purchase_month AS month,
  ROUND(SUM(CASE WHEN f.first_month = v.purchase_month THEN v.gmv ELSE 0 END), 2) AS new_customer_gmv,
  ROUND(SUM(CASE WHEN f.first_month < v.purchase_month THEN v.gmv ELSE 0 END), 2) AS returning_gmv,
  ROUND(SUM(CASE WHEN f.first_month < v.purchase_month THEN v.gmv ELSE 0 END) * 100.0 / SUM(v.gmv), 1) AS returning_pct
FROM order_value v
JOIN customers c ON c.customer_id = v.customer_id
JOIN first_month f ON f.customer_unique_id = c.customer_unique_id
GROUP BY v.purchase_month
ORDER BY month;

-- Q12 · 高客单价品类：均价高于全站且销量 ≥ 3,000
-- 问题：哪些品类既卖得贵、销量也不小？
-- Q12 均价高于全站平均且销量 >= 3000 的品类
WITH base AS (
  SELECT p.category_en,
         COUNT(*)                    AS items_sold,
         ROUND(SUM(it.price), 2)     AS revenue,
         ROUND(AVG(it.price), 2)     AS avg_price
  FROM order_items it
  JOIN orders o   ON o.order_id = it.order_id AND o.order_status = 'delivered'
  JOIN products p ON p.product_id = it.product_id
  GROUP BY p.category_en
),
overall AS (SELECT AVG(it.price) AS avg_item_price FROM order_items it JOIN orders o ON o.order_id=it.order_id AND o.order_status='delivered')
SELECT b.category_en, b.items_sold, b.revenue, b.avg_price, ROUND(o.avg_item_price, 2) AS market_avg_price,
       ROUND((b.avg_price - o.avg_item_price) / o.avg_item_price * 100, 1) AS premium_pct
FROM base b CROSS JOIN overall o
WHERE b.avg_price > o.avg_item_price AND b.items_sold >= 3000
ORDER BY b.avg_price DESC
LIMIT 10;

-- ============================================================
-- 窗口函数
-- ============================================================

-- Q13 · 月度 GMV：环比增长与年内累计（LAG + 累计和）
-- 问题：每月 GMV 的环比涨跌、年内累计是多少？
-- Q13 月度 GMV 环比与累计（2017-01 至 2018-08）
WITH m AS (
  SELECT o.purchase_month AS month,
         SUM(it.price + it.freight_value) AS gmv
  FROM orders o JOIN order_items it ON it.order_id = o.order_id
  WHERE o.order_status = 'delivered' AND o.purchase_month BETWEEN '2017-01' AND '2018-08'
  GROUP BY o.purchase_month
)
SELECT
  month,
  ROUND(gmv, 2) AS gmv,
  ROUND(gmv - LAG(gmv) OVER (ORDER BY month), 2)                             AS mom_change,
  ROUND((gmv / LAG(gmv) OVER (ORDER BY month) - 1) * 100, 1)                 AS mom_pct,
  ROUND(SUM(gmv) OVER (PARTITION BY substr(month, 1, 4) ORDER BY month), 2)  AS ytd_gmv
FROM m
ORDER BY month;

-- Q14 · 同窗口年度同比：2017 vs 2018（1–8 月）
-- 问题：按年汇总，订单、GMV、客单价同比变化如何？
-- Q14 同窗口年度同比：2017 与 2018 均取 1–8 月
WITH base AS (
  SELECT substr(o.purchase_month, 1, 4) AS year,
         COUNT(DISTINCT o.order_id) AS orders,
         SUM(it.price + it.freight_value) AS gmv
  FROM orders o JOIN order_items it ON it.order_id = o.order_id
  WHERE o.order_status = 'delivered'
    AND o.purchase_month BETWEEN '2017-01' AND '2018-08'
    AND substr(o.purchase_month, 6, 2) BETWEEN '01' AND '08'
  GROUP BY substr(o.purchase_month, 1, 4)
)
SELECT year, orders, ROUND(gmv, 2) AS gmv,
       ROUND(gmv / orders, 2) AS aov,
       ROUND((gmv / LAG(gmv) OVER (ORDER BY year) - 1) * 100, 1) AS yoy_pct
FROM base
ORDER BY year;

-- Q15 · 每个州的 Top 3 畅销品类（ROW_NUMBER）
-- 问题：不同州的人最爱买什么？如何用一条 SQL 取每组前三？
-- Q15 每个州 GMV Top 3 品类（直方图分组 Top-N）
WITH state_cat AS (
  SELECT c.state, p.category_en, SUM(it.price) AS rev
  FROM orders o
  JOIN customers c    ON c.customer_id = o.customer_id
  JOIN order_items it ON it.order_id = o.order_id
  JOIN products p     ON p.product_id = it.product_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.state, p.category_en
),
ranked AS (
  SELECT state, category_en, ROUND(rev, 2) AS revenue,
         ROW_NUMBER() OVER (PARTITION BY state ORDER BY rev DESC) AS rn
  FROM state_cat
)
SELECT state, rn, category_en, revenue
FROM ranked
WHERE rn <= 3
ORDER BY state, rn;

-- Q16 · 各州收入排名与全国占比（RANK + 份额窗口）
-- 问题：给出 27 个州的收入排名、累计份额和帕累托临界点。
-- Q16 各州收入排名、份额与累计份额
WITH st AS (
  SELECT c.state, SUM(it.price + it.freight_value) AS gmv
  FROM orders o JOIN customers c ON c.customer_id = o.customer_id
  JOIN order_items it ON it.order_id = o.order_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.state
)
SELECT
  RANK() OVER (ORDER BY gmv DESC) AS rnk,
  state,
  ROUND(gmv, 2) AS gmv,
  ROUND(gmv * 100.0 / SUM(gmv) OVER (), 2) AS share_pct,
  ROUND(SUM(gmv) OVER (ORDER BY gmv DESC) * 100.0 / SUM(gmv) OVER (), 1) AS cum_share_pct
FROM st
ORDER BY gmv DESC;

-- Q17 · 客户 RFM 分层：NTILE 打分 + 规则分群
-- 问题：用 SQL 把 9 万多名客户按最近购买、复购次数、消费金额分成可运营的群。
-- Q17 客户 RFM 分层（最近购买 R 与消费金额 M 用 NTILE(4)，复购次数 F 按 ≥2 单标记）
WITH snapshot AS (SELECT MAX(purchase_date) AS snap FROM orders),
rfm_raw AS (
  SELECT c.customer_unique_id,
         CAST(julianday(s.snap) - julianday(MAX(o.purchase_date)) AS INTEGER) AS recency_days,
         COUNT(DISTINCT o.order_id) AS frequency,
         SUM(it.price + it.freight_value) AS monetary
  FROM orders o
  JOIN customers c    ON c.customer_id = o.customer_id
  JOIN order_items it ON it.order_id = o.order_id
  CROSS JOIN snapshot s
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_unique_id
),
scored AS (
  SELECT *,
         NTILE(4) OVER (ORDER BY recency_days DESC, customer_unique_id) AS r_score,
         CASE WHEN frequency >= 2 THEN 2 ELSE 1 END AS f_score,
         NTILE(4) OVER (ORDER BY monetary ASC, customer_unique_id) AS m_score
  FROM rfm_raw
)
SELECT
  CASE
    WHEN f_score >= 2 AND m_score >= 3 THEN '重要价值客户（复购 + 高消费）'
    WHEN f_score >= 2 THEN '一般复购客户'
    WHEN r_score >= 4 AND m_score >= 4 THEN '重要发展客户（近期高消费）'
    WHEN r_score >= 4 THEN '新客 / 潜力客户'
    WHEN r_score <= 2 AND m_score >= 4 THEN '重要挽留客户（高消费将流失）'
    ELSE '一般 / 流失客户'
  END AS segment,
  COUNT(*) AS customers,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS customer_pct,
  ROUND(AVG(recency_days), 0) AS avg_recency_days,
  ROUND(AVG(frequency), 2) AS avg_frequency,
  ROUND(AVG(monetary), 1) AS avg_monetary,
  ROUND(SUM(monetary), 0) AS total_monetary,
  ROUND(SUM(monetary) * 100.0 / SUM(SUM(monetary)) OVER (), 1) AS gmv_pct
FROM scored
GROUP BY segment
ORDER BY total_monetary DESC;

-- Q18 · 复购间隔：同日拆单与真正跨期回购
-- 问题：复购客户两次购买间隔多久？有多少只是同一天拆单？
-- Q18 复购间隔：同一客户相邻两单的购买日期间隔（同日拆单记为 0 天）
WITH orders_dedup AS (
  SELECT DISTINCT c.customer_unique_id, o.order_id, date(o.purchase_date) AS purchase_day
  FROM orders o JOIN customers c ON c.customer_id = o.customer_id
  WHERE o.order_status = 'delivered'
),
gaps AS (
  SELECT customer_unique_id, order_id, purchase_day,
         LAG(purchase_day) OVER (PARTITION BY customer_unique_id ORDER BY purchase_day, order_id) AS prev_day
  FROM orders_dedup
),
d AS (
  SELECT julianday(purchase_day) - julianday(prev_day) AS gap_days
  FROM gaps
  WHERE prev_day IS NOT NULL
)
SELECT
  COUNT(*) AS repeat_intervals,
  ROUND(AVG(gap_days), 1) AS avg_gap_days,
  ROUND(AVG(CASE WHEN gap_days > 0 THEN gap_days END), 1) AS avg_positive_gap,
  MIN(gap_days) AS min_gap_days,
  MAX(gap_days) AS max_gap_days,
  SUM(CASE WHEN gap_days = 0 THEN 1 ELSE 0 END) AS same_day_intervals,
  ROUND(SUM(CASE WHEN gap_days = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS same_day_pct,
  SUM(CASE WHEN gap_days <= 30 THEN 1 ELSE 0 END) AS within_30d,
  ROUND(SUM(CASE WHEN gap_days <= 30 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS within_30d_pct
FROM d;

-- Q19 · 客户帕累托：多少人贡献 80% 的 GMV
-- 问题：按客户消费从高到低排序，前多少比例的客户贡献了约 80% 的 GMV？
-- Q19 客户帕累托：累计 GMV 占比 + 达到 80% 的客户数
WITH per_customer AS (
  SELECT c.customer_unique_id, SUM(it.price + it.freight_value) AS gmv
  FROM orders o JOIN customers c ON c.customer_id = o.customer_id
  JOIN order_items it ON it.order_id = o.order_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_unique_id
),
ranked AS (
  SELECT customer_unique_id, gmv,
         ROW_NUMBER() OVER (ORDER BY gmv DESC, customer_unique_id) AS rn,
         SUM(gmv) OVER (ORDER BY gmv DESC, customer_unique_id) AS cum_gmv,
         SUM(gmv) OVER () AS total_gmv,
         COUNT(*) OVER () AS total_n
  FROM per_customer
)
SELECT rn, customer_unique_id, ROUND(gmv, 2) AS gmv,
       ROUND(cum_gmv * 100.0 / total_gmv, 2) AS cum_pct,
       ROUND(rn * 100.0 / total_n, 2) AS customer_pct
FROM ranked
WHERE rn IN (1, 10, 100, 1000, 5000, 10000, 20000, 30000, 40000, 50000)
   OR rn = (SELECT MIN(rn) FROM ranked WHERE cum_gmv >= 0.80 * total_gmv)
ORDER BY rn;

-- ============================================================
-- 高级 SQL
-- ============================================================

-- Q20 · 递归生成连续月份日历并补齐缺失月 GMV
-- 问题：有些月份没有已完成订单，如何补齐为 0 而不是直接丢行？
-- Q20 递归生成 2016-09 到 2018-10 的连续月份，左连接补齐 0
WITH RECURSIVE months(m) AS (
  SELECT '2016-09'
  UNION ALL
  SELECT strftime('%Y-%m', date(m || '-01', '+1 month')) FROM months WHERE m < '2018-10'
),
actual AS (
  SELECT o.purchase_month AS m, SUM(it.price + it.freight_value) AS gmv
  FROM orders o JOIN order_items it ON it.order_id = o.order_id
  WHERE o.order_status = 'delivered'
  GROUP BY o.purchase_month
)
SELECT months.m AS month, ROUND(COALESCE(actual.gmv, 0), 2) AS gmv
FROM months LEFT JOIN actual ON actual.m = months.m
ORDER BY month;

-- Q21 · Cohort 留存：首购月队列的后续月份复购率
-- 问题：不同月份首次购买的客户，后面几个月有多少回来复购？
-- Q21 2017 年首购月队列 × 后续 1–3 个月复购客户数
WITH first_month AS (
  SELECT c.customer_unique_id, MIN(o.purchase_month) AS cohort
  FROM orders o JOIN customers c ON c.customer_id = o.customer_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_unique_id
),
activity AS (
  SELECT DISTINCT c.customer_unique_id, o.purchase_month
  FROM orders o JOIN customers c ON c.customer_id = o.customer_id
  WHERE o.order_status = 'delivered'
),
cohort_data AS (
  SELECT f.cohort,
         COUNT(DISTINCT f.customer_unique_id) AS cohort_size,
         COUNT(DISTINCT CASE WHEN (CAST(substr(a.purchase_month,1,4) AS INT) - CAST(substr(f.cohort,1,4) AS INT)) * 12
                                   + CAST(substr(a.purchase_month,6,2) AS INT) - CAST(substr(f.cohort,6,2) AS INT) = 1
                             THEN a.customer_unique_id END) AS m1,
         COUNT(DISTINCT CASE WHEN (CAST(substr(a.purchase_month,1,4) AS INT) - CAST(substr(f.cohort,1,4) AS INT)) * 12
                                   + CAST(substr(a.purchase_month,6,2) AS INT) - CAST(substr(f.cohort,6,2) AS INT) = 2
                             THEN a.customer_unique_id END) AS m2,
         COUNT(DISTINCT CASE WHEN (CAST(substr(a.purchase_month,1,4) AS INT) - CAST(substr(f.cohort,1,4) AS INT)) * 12
                                   + CAST(substr(a.purchase_month,6,2) AS INT) - CAST(substr(f.cohort,6,2) AS INT) = 3
                             THEN a.customer_unique_id END) AS m3
  FROM first_month f
  JOIN activity a ON a.customer_unique_id = f.customer_unique_id
  WHERE f.cohort BETWEEN '2017-01' AND '2018-05'
  GROUP BY f.cohort
)
SELECT cohort, cohort_size, m1, ROUND(m1 * 100.0 / cohort_size, 2) AS m1_pct,
       m2, ROUND(m2 * 100.0 / cohort_size, 2) AS m2_pct,
       m3, ROUND(m3 * 100.0 / cohort_size, 2) AS m3_pct
FROM cohort_data
ORDER BY cohort;

-- Q22 · 2017 → 2018 各州订单增速排行
-- 问题：哪些州的订单量在一年内增长最快？
-- Q22 各州 2017 vs 2018（1–8 月同窗口）订单增速
WITH base AS (
  SELECT c.state,
         SUM(CASE WHEN substr(o.purchase_month,1,4) = '2017' THEN 1 ELSE 0 END) AS orders_2017,
         SUM(CASE WHEN substr(o.purchase_month,1,4) = '2018' THEN 1 ELSE 0 END) AS orders_2018
  FROM orders o JOIN customers c ON c.customer_id = o.customer_id
  WHERE o.order_status = 'delivered'
    AND o.purchase_month BETWEEN '2017-01' AND '2018-08'
    AND substr(o.purchase_month,6,2) BETWEEN '01' AND '08'
  GROUP BY c.state
)
SELECT state, orders_2017, orders_2018,
       ROUND((orders_2018 * 1.0 / NULLIF(orders_2017, 0) - 1) * 100, 1) AS growth_pct,
       RANK() OVER (ORDER BY (orders_2018 * 1.0 / NULLIF(orders_2017, 0) - 1) DESC) AS growth_rank
FROM base
WHERE orders_2017 >= 200
ORDER BY growth_pct DESC
LIMIT 10;

-- Q23 · 哪些品类依赖单一头部卖家（卖家集中度）
-- 问题：每个品类里 Top 1 卖家占该品类收入的多少？哪些品类最依赖单一卖家？
-- Q23 品类卖家集中度：Top 1 卖家占比（品类收入 >= 10 万）
WITH cat_seller AS (
  SELECT p.category_en, it.seller_id, SUM(it.price) AS rev
  FROM order_items it
  JOIN orders o   ON o.order_id = it.order_id AND o.order_status = 'delivered'
  JOIN products p ON p.product_id = it.product_id
  GROUP BY p.category_en, it.seller_id
),
ranked AS (
  SELECT category_en, seller_id, rev,
         ROW_NUMBER() OVER (PARTITION BY category_en ORDER BY rev DESC, seller_id) AS rn,
         SUM(rev) OVER (PARTITION BY category_en) AS cat_rev
  FROM cat_seller
)
SELECT category_en,
       ROUND(cat_rev, 0) AS category_revenue,
       seller_id AS top_seller_id,
       ROUND(rev, 0) AS top_seller_revenue,
       ROUND(rev * 100.0 / cat_rev, 1) AS top1_share_pct
FROM ranked
WHERE rn = 1 AND cat_rev >= 100000
ORDER BY top1_share_pct DESC
LIMIT 10;

-- Q24 · 差评归因：1–2 星订单里有多少是晚到造成的？
-- 问题：低分评价中「物流晚到」的占比，是整体晚到率的几倍？
-- Q24 差评（1–2 星）vs 中评 vs 好评：晚到订单占比与平均分（每单取最新一条评价）
WITH rev AS (
  SELECT order_id, review_score
  FROM order_reviews
  WHERE rowid IN (SELECT MAX(rowid) FROM order_reviews GROUP BY order_id)
)
SELECT
  CASE WHEN r.review_score <= 2 THEN '差评（1–2 星）'
       WHEN r.review_score = 3 THEN '中评（3 星）'
       ELSE '好评（4–5 星）' END AS review_group,
  COUNT(*) AS orders,
  ROUND(AVG(CASE WHEN o.late_days > 0 THEN 1.0 ELSE 0 END) * 100, 1) AS late_order_pct,
  ROUND(AVG(r.review_score), 2) AS avg_score
FROM orders o
JOIN rev r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered' AND o.late_days IS NOT NULL
GROUP BY review_group
ORDER BY avg_score;
