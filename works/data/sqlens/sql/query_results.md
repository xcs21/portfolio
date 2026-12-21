# SQLens · 24 条 SQL 运行结果（完整库）

数据：Olist 巴西电商公开数据；完整库 99,441 笔订单，其中已完成 96,478 笔（2016-09-15 至 2018-08-29）。所有查询在 `data/olist.sqlite` 实跑。

## Q01 · 月度经营总览：订单、GMV、客单价

**问题**：2017-01 到 2018-08 每月有多少单、多少 GMV、客单价多少？

**语法要点**：JOIN · 先聚合再去重 · 过滤口径 · ROUND

```sql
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
```

**结果（20 行，最多显示 15 行）**

| month | orders | gmv | aov |
| --- | --- | --- | --- |
| 2017-01 | 750 | 127482.37 | 169.98 |
| 2017-02 | 1,653 | 271239.32 | 164.09 |
| 2017-03 | 2,546 | 414330.95 | 162.74 |
| 2017-04 | 2,303 | 390812.4 | 169.7 |
| 2017-05 | 3,546 | 566851.4 | 159.86 |
| 2017-06 | 3,135 | 490050.37 | 156.32 |
| 2017-07 | 3,872 | 566299.08 | 146.25 |
| 2017-08 | 4,193 | 645832.36 | 154.03 |
| 2017-09 | 4,150 | 701077.49 | 168.93 |
| 2017-10 | 4,478 | 751117.01 | 167.73 |
| 2017-11 | 7,289 | 1153364.2 | 158.23 |
| 2017-12 | 5,513 | 843078.29 | 152.93 |
| 2018-01 | 7,069 | 1077887.46 | 152.48 |
| 2018-02 | 6,555 | 966168.41 | 147.39 |
| 2018-03 | 7,003 | 1120598.24 | 160.02 |

其余 5 行见 `data/olist.sqlite` / 在线工作台。

**结论**：GMV 从 2017-01 的 12.75 万增长到 2017-11 的 115.34 万峰值（黑五），2018 年 1–8 月月均 105.64 万，3–5 月稳定在 112–113 万——大促月贡献明显，其余月份在 97–107 万之间波动。

## Q02 · 各州订单量与收入 Top 10

**问题**：哪些州贡献最多订单和收入？头部集中度有多高？

**语法要点**：多表 JOIN · GROUP BY · ORDER BY · LIMIT

```sql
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
```

**结果（10 行，最多显示 15 行）**

| state | orders | customers | gmv | aov |
| --- | --- | --- | --- | --- |
| SP | 40,501 | 39,156 | 5769703.15 | 142.46 |
| RJ | 12,350 | 11,917 | 2055401.57 | 166.43 |
| MG | 11,354 | 11,001 | 1818891.67 | 160.2 |
| RS | 5,345 | 5,168 | 861472.79 | 161.17 |
| PR | 4,923 | 4,769 | 781708.8 | 158.79 |
| SC | 3,546 | 3,449 | 595127.78 | 167.83 |
| BA | 3,256 | 3,158 | 591137.81 | 181.55 |
| DF | 2,080 | 2,019 | 346123.35 | 166.41 |
| GO | 1,957 | 1,895 | 334212.35 | 170.78 |
| ES | 1,995 | 1,928 | 317657.93 | 159.23 |

**结论**：SP 一州 40,501 单、GMV 576.97 万，占 37.4%，但客单价 142.46 元低于 RJ（166.43）、MG（160.20）、BA（181.55）。SP + RJ + MG 合计占 62.5%，前 7 州累计 80.9%——投放和履约要先吃透东南部核心州，同时单独看 SP 的低客单结构。

## Q03 · 品类收入 Top 10 与平均单价

**问题**：哪些品类卖得最好？是走量还是走高价？

**语法要点**：JOIN · GROUP BY · 聚合 · ORDER BY · 收入贡献

```sql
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
```

**结果（10 行，最多显示 15 行）**

| category_en | items_sold | revenue | avg_price | sellers |
| --- | --- | --- | --- | --- |
| health_beauty | 9,465 | 1233131.72 | 130.28 | 479 |
| watches_gifts | 5,859 | 1166176.98 | 199.04 | 95 |
| bed_bath_table | 10,953 | 1023434.76 | 93.44 | 189 |
| sports_leisure | 8,431 | 954852.55 | 113.25 | 466 |
| computers_accessories | 7,644 | 888724.61 | 116.26 | 279 |
| furniture_decor | 8,160 | 711927.69 | 87.25 | 352 |
| housewares | 6,795 | 615628.69 | 90.6 | 452 |
| cool_stuff | 3,718 | 610204.1 | 164.12 | 259 |
| auto | 4,140 | 578966.65 | 139.85 | 371 |
| toys | 4,030 | 471286.48 | 116.94 | 242 |

**结论**：health_beauty 收入最高（123.31 万，占商品收入 9.3%），均价 130.28 元、卖 9,465 件；watches_gifts 只卖 5,859 件却做到 116.62 万、均价 199.04 元（Top 10 最高）；bed_bath_table 走量 10,953 件、均价 93.44 元。高客单与高频走量是两套打法。

## Q04 · 支付方式与分期结构

**问题**：客户最常用什么方式付款？信用卡分几期？

**语法要点**：GROUP BY · COUNT · SUM · AVG

```sql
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
```

**结果（5 行，最多显示 15 行）**

| payment_type | payments | total_value | avg_installments | value_share_pct |
| --- | --- | --- | --- | --- |
| credit_card | 76,795 | 12542084.19 | 3.51 | 78.3 |
| boleto | 19,784 | 2869361.27 | 1.0 | 17.9 |
| voucher | 5,775 | 379436.87 | 1.0 | 2.4 |
| debit_card | 1,529 | 217989.79 | 1.0 | 1.4 |
| not_defined | 3 | 0.0 | 1.0 | 0.0 |

**结论**：信用卡 76,795 笔支付贡献 1,254.21 万元（78.3%），平均 3.51 期；boleto（巴西银行票据）1.98 万笔、286.94 万元（17.9%），平均 1 期；voucher 与 debit_card 合计不足 4%。分期能力直接影响高客单成交。

## Q05 · 晚到 vs 准时：评分与差评率差多少

**问题**：物流晚到是否伤害评价？差多少？

**语法要点**：多表 JOIN · CASE WHEN · 条件聚合 · 比率

```sql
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
```

**结果（2 行，最多显示 15 行）**

| delivery_flag | reviewed_orders | avg_score | bad_review_pct | five_star_pct |
| --- | --- | --- | --- | --- |
| 准时 | 88,169 | 4.29 | 9.2 | 62.4 |
| 晚到 | 7,655 | 2.57 | 54.0 | 22.3 |

**结论**：晚到订单 7,655 单平均 2.57 分、差评率（1–2 星）54.0%、五星率 22.3%；准时订单 88,169 单平均 4.29 分、差评率 9.2%、五星率 62.4%——晚到订单的差评率约为准时订单的 5.9 倍。

## Q06 · 各州延迟交付率排行（订单量 ≥ 500）

**问题**：哪些州的履约最不稳？

**语法要点**：JOIN · GROUP BY · HAVING · 条件聚合

```sql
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
```

**结果（10 行，最多显示 15 行）**

| state | orders | late_pct | avg_delivery_days |
| --- | --- | --- | --- |
| MA | 717 | 19.67 | 21.6 |
| CE | 1,279 | 15.32 | 21.3 |
| BA | 3,256 | 14.0 | 19.3 |
| RJ | 12,350 | 13.47 | 15.3 |
| PA | 946 | 12.37 | 23.8 |
| ES | 1,995 | 12.23 | 15.8 |
| MS | 701 | 11.55 | 15.6 |
| PB | 517 | 11.03 | 20.4 |
| PE | 1,593 | 10.8 | 18.4 |
| SC | 3,546 | 9.76 | 15.0 |

**结论**：订单量 ≥ 500 的州里，MA 延迟率 19.7% 最高，其次 CE 15.3%、BA 14.0%、RJ 13.5%、PA 12.4%；SP 只有 5.9%、MG 5.6%。AL 延迟率 23.9% 但只有 397 单，样本不足 500 未列入榜单。履约问题集中在东北部与远端州，不是全国性的。

## Q07 · 卖家地域分布：卖家数与收入 Top 10 州

**问题**：供给侧（卖家）是否也集中在东南部？

**语法要点**：JOIN · COUNT DISTINCT · SUM · 条件过滤 · 排序

```sql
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
```

**结果（10 行，最多显示 15 行）**

| state | sellers | items_sold | revenue |
| --- | --- | --- | --- |
| SP | 1,769 | 78,604 | 8509511.46 |
| PR | 335 | 8,487 | 1232096.99 |
| MG | 236 | 8,603 | 977866.31 |
| RJ | 163 | 4,685 | 820611.59 |
| SC | 184 | 4,000 | 613591.65 |
| RS | 125 | 2,169 | 373412.08 |
| BA | 18 | 624 | 277925.51 |
| DF | 30 | 883 | 94840.31 |
| PE | 9 | 445 | 91164.15 |
| GO | 39 | 508 | 64806.59 |

**结论**：SP 聚集 1,769 家卖家（59.6%）、卖出 78,604 件，贡献商品收入 850.95 万元（64.4%）；PR 占 9.3%、MG 7.4%、RJ 6.2%、SC 4.6%——前 5 州拿走约 92% 的收入。卖家与买家高度同处东南部，「远端州运费高、时效慢」是结构性的。

## Q08 · 五星好评率最高的品类（订单 ≥ 500）

**问题**：哪些品类口碑最好？哪些品类差评多？

**语法要点**：JOIN · HAVING · 条件聚合 · 排序

```sql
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
```

**结果（10 行，最多显示 15 行）**

| category_en | orders | avg_score | five_star_pct | bad_pct |
| --- | --- | --- | --- | --- |
| luggage_accessories | 1,015 | 4.37 | 66.0 | 8.2 |
| stationery | 2,251 | 4.29 | 63.3 | 10.1 |
| pet_shop | 1,680 | 4.27 | 63.8 | 10.7 |
| perfumery | 3,076 | 4.26 | 65.4 | 11.8 |
| small_appliances | 604 | 4.25 | 63.1 | 11.6 |
| toys | 3,774 | 4.24 | 63.1 | 11.4 |
| fashion_bags_accessories | 1,811 | 4.24 | 60.6 | 10.2 |
| health_beauty | 8,601 | 4.23 | 62.6 | 11.4 |
| sports_leisure | 7,486 | 4.23 | 61.8 | 11.4 |
| musical_instruments | 605 | 4.23 | 61.8 | 11.7 |

**结论**：按订单去重后，luggage_accessories 平均 4.37 分最高（66.0% 五星、8.2% 差评），stationery 4.29、pet_shop 4.27；垫底的是 office_furniture 3.64 分（40.0% 五星、22.1% 差评）与 bed_bath_table 4.00 分（9,177 单、差评 16.0%）。家具大件与床品体验最差，下单前后要补尺寸与安装预期管理。

## Q09 · 哪些州的客单价高于全站平均？

**问题**：全站客单价 159.83 元，哪些州更高？

**语法要点**：CTE · 标量子查询 · HAVING · JOIN

```sql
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
```

**结果（10 行，最多显示 15 行）**

| state | orders | aov | overall_aov | diff |
| --- | --- | --- | --- | --- |
| PB | 517 | 266.61 | 159.83 | 106.79 |
| AL | 397 | 237.21 | 159.83 | 77.38 |
| PA | 946 | 224.13 | 159.83 | 64.3 |
| PI | 476 | 220.96 | 159.83 | 61.14 |
| RN | 474 | 212.48 | 159.83 | 52.65 |
| SE | 335 | 209.82 | 159.83 | 49.99 |
| CE | 1,279 | 208.32 | 159.83 | 48.49 |
| MA | 717 | 206.14 | 159.83 | 46.31 |
| MT | 886 | 204.54 | 159.83 | 44.72 |
| PE | 1,593 | 193.96 | 159.83 | 34.13 |

**结论**：全站平均客单价 159.83 元；订单量 ≥ 300 的州里，PB 266.61 元（高 106.79）、AL 237.21、PA 224.13、PI 220.96、RN 212.48 领跑。高客单集中在东北部与远端小州，部分来自运费与商品结构；其中 PA、CE、MA 延迟率也偏高——高客单 + 高延迟的组合要单独盯。

## Q10 · 复购客户：3.0% 的人贡献多少？

**问题**：有多少客户买过两次？他们贡献多少 GMV？

**语法要点**：CTE · COUNT DISTINCT · CASE 分桶 · 占比

```sql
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
```

**结果（2 行，最多显示 15 行）**

| customer_group | customers | customer_pct | orders | gmv | gmv_pct | aov |
| --- | --- | --- | --- | --- | --- | --- |
| 一次性客户 | 90,557 | 97.0 | 90,557 | 14555586.29 | 94.4 | 160.73 |
| 复购客户（≥2 单） | 2,801 | 3.0 | 5,921 | 864187.46 | 5.6 | 145.95 |

**结论**：93,358 名去重客户里，复购客户（≥2 单）只有 2,801 人（3.0%），却贡献 5.6% 的 GMV；但他们客单价 145.95 元反而低于一次性客户的 160.73 元——复购多来自低价品类。平台增长引擎是「首单转二次」，不是靠少数高频大客户。

## Q11 · 新客 vs 老客的月度 GMV 拆分

**问题**：每月 GMV 里多少来自新客首单、多少来自老客复购？

**语法要点**：CTE · 窗口 MIN() OVER · 条件聚合 · LEFT JOIN

```sql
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
```

**结果（20 行，最多显示 15 行）**

| month | new_customer_gmv | returning_gmv | returning_pct |
| --- | --- | --- | --- |
| 2017-01 | 127462.75 | 19.62 | 0.0 |
| 2017-02 | 271128.25 | 111.07 | 0.0 |
| 2017-03 | 413734.57 | 596.38 | 0.1 |
| 2017-04 | 388417.14 | 2395.26 | 0.6 |
| 2017-05 | 561812.3 | 5039.1 | 0.9 |
| 2017-06 | 484122.56 | 5927.81 | 1.2 |
| 2017-07 | 558428.59 | 7870.49 | 1.4 |
| 2017-08 | 635510.2 | 10322.16 | 1.6 |
| 2017-09 | 689733.57 | 11343.92 | 1.6 |
| 2017-10 | 737563.6 | 13553.41 | 1.8 |
| 2017-11 | 1135447.18 | 17917.02 | 1.6 |
| 2017-12 | 824253.26 | 18825.03 | 2.2 |
| 2018-01 | 1057246.69 | 20640.77 | 1.9 |
| 2018-02 | 949944.05 | 16224.36 | 1.7 |
| 2018-03 | 1100941.76 | 19656.48 | 1.8 |

其余 5 行见 `data/olist.sqlite` / 在线工作台。

**结论**：老客贡献从 2017-01 的 0.0% 升到 2017-12 的 2.2%，2018-06 达到峰值 3.0%，2018-08 为 2.3%。每 100 元 GMV 仍有约 97–98 元来自当月首单客户——新客驱动极强，复购仍是短板。

## Q12 · 高客单价品类：均价高于全站且销量 ≥ 3,000

**问题**：哪些品类既卖得贵、销量也不小？

**语法要点**：CTE · 标量子查询 · HAVING · 条件过滤

```sql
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
```

**结果（4 行，最多显示 15 行）**

| category_en | items_sold | revenue | avg_price | market_avg_price | premium_pct |
| --- | --- | --- | --- | --- | --- |
| watches_gifts | 5,859 | 1166176.98 | 199.04 | 119.98 | 65.9 |
| cool_stuff | 3,718 | 610204.1 | 164.12 | 119.98 | 36.8 |
| auto | 4,140 | 578966.65 | 139.85 | 119.98 | 16.6 |
| health_beauty | 9,465 | 1233131.72 | 130.28 | 119.98 | 8.6 |

**结论**：全站商品平均单价 119.98 元；销量 ≥ 3,000 件且均价更高的品类只有 4 个：watches_gifts 199.04 元（高 65.9%）、cool_stuff 164.12 元（+36.8%）、auto 139.85 元（+16.6%）、health_beauty 130.28 元（+8.6%）。其中 health_beauty 销量 9,465 件、收入 123.31 万，兼具规模与溢价。

## Q13 · 月度 GMV：环比增长与年内累计（LAG + 累计和）

**问题**：每月 GMV 的环比涨跌、年内累计是多少？

**语法要点**：窗口函数 LAG() · SUM() OVER · 分区 · 百分比

```sql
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
```

**结果（20 行，最多显示 15 行）**

| month | gmv | mom_change | mom_pct | ytd_gmv |
| --- | --- | --- | --- | --- |
| 2017-01 | 127482.37 | — | — | 127482.37 |
| 2017-02 | 271239.32 | 143756.95 | 112.8 | 398721.69 |
| 2017-03 | 414330.95 | 143091.63 | 52.8 | 813052.64 |
| 2017-04 | 390812.4 | -23518.55 | -5.7 | 1203865.04 |
| 2017-05 | 566851.4 | 176039.0 | 45.0 | 1770716.44 |
| 2017-06 | 490050.37 | -76801.03 | -13.5 | 2260766.81 |
| 2017-07 | 566299.08 | 76248.71 | 15.6 | 2827065.89 |
| 2017-08 | 645832.36 | 79533.28 | 14.0 | 3472898.25 |
| 2017-09 | 701077.49 | 55245.13 | 8.6 | 4173975.74 |
| 2017-10 | 751117.01 | 50039.52 | 7.1 | 4925092.75 |
| 2017-11 | 1153364.2 | 402247.19 | 53.6 | 6078456.95 |
| 2017-12 | 843078.29 | -310285.91 | -26.9 | 6921535.24 |
| 2018-01 | 1077887.46 | 234809.17 | 27.9 | 1077887.46 |
| 2018-02 | 966168.41 | -111719.05 | -10.4 | 2044055.87 |
| 2018-03 | 1120598.24 | 154429.83 | 16.0 | 3164654.11 |

其余 5 行见 `data/olist.sqlite` / 在线工作台。

**结论**：2017-11 黑五 GMV 环比 +53.6% 至 115.34 万，2017-12 回落 -26.9%；2018 年只有 3 月（+16.0%）、4 月（+1.1%）、7 月（+1.6%）环比为正，2 月 -10.4%、6 月 -10.3%、8 月 -4.1%——大促依赖明显，2018 年 3–5 月稳定在 112–113 万后回落。

## Q14 · 同窗口年度同比：2017 vs 2018（1–8 月）

**问题**：按年汇总，订单、GMV、客单价同比变化如何？

**语法要点**：CTE · 年度聚合 · 窗口 LAG() · 同比

```sql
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
```

**结果（2 行，最多显示 15 行）**

| year | orders | gmv | aov | yoy_pct |
| --- | --- | --- | --- | --- |
| 2017 | 21,998 | 3472898.25 | 157.87 | — |
| 2018 | 52,783 | 8451584.77 | 160.12 | 143.4 |

**结论**：同口径 1–8 月：2018 年 52,783 单、GMV 845.16 万，较 2017 年（21,998 单、347.29 万）增长 143.4%；客单价从 157.87 元升到 160.12 元（+1.4%）。增长几乎全部来自订单量（+139.9%），不是提价。

## Q15 · 每个州的 Top 3 畅销品类（ROW_NUMBER）

**问题**：不同州的人最爱买什么？如何用一条 SQL 取每组前三？

**语法要点**：CTE 聚合 · ROW_NUMBER() OVER (PARTITION BY ... ORDER BY ...)

```sql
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
```

**结果（81 行，最多显示 15 行）**

| state | rn | category_en | revenue |
| --- | --- | --- | --- |
| AC | 1 | sports_leisure | 1677.46 |
| AC | 2 | watches_gifts | 1389.6 |
| AC | 3 | health_beauty | 1386.58 |
| AL | 1 | health_beauty | 12681.26 |
| AL | 2 | watches_gifts | 11605.02 |
| AL | 3 | computers_accessories | 7605.61 |
| AM | 1 | health_beauty | 2776.03 |
| AM | 2 | garden_tools | 1980.88 |
| AM | 3 | computers_accessories | 1815.74 |
| AP | 1 | computers_accessories | 2050.03 |
| AP | 2 | watches_gifts | 1639.8 |
| AP | 3 | computers | 1437.0 |
| BA | 1 | health_beauty | 49955.12 |
| BA | 2 | watches_gifts | 45631.52 |
| BA | 3 | sports_leisure | 37010.06 |

其余 66 行见 `data/olist.sqlite` / 在线工作台。

**结论**：SP 的 Top 3 品类是 bed_bath_table（47.22 万）、health_beauty（45.39 万）、watches_gifts（42.15 万）；RJ 第 1 是 watches_gifts（17.49 万），MG 第 1 是 health_beauty（15.43 万）。SP 的床品更强，RJ 与 MG 的礼品/美妆更强——全国一个主推榜单不够用。

## Q16 · 各州收入排名与全国占比（RANK + 份额窗口）

**问题**：给出 27 个州的收入排名、累计份额和帕累托临界点。

**语法要点**：窗口函数 RANK() · SUM() OVER () · 累计和

```sql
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
```

**结果（27 行，最多显示 15 行）**

| rnk | state | gmv | share_pct | cum_share_pct |
| --- | --- | --- | --- | --- |
| 1 | SP | 5769703.15 | 37.42 | 37.4 |
| 2 | RJ | 2055401.57 | 13.33 | 50.7 |
| 3 | MG | 1818891.67 | 11.8 | 62.5 |
| 4 | RS | 861472.79 | 5.59 | 68.1 |
| 5 | PR | 781708.8 | 5.07 | 73.2 |
| 6 | SC | 595127.78 | 3.86 | 77.1 |
| 7 | BA | 591137.81 | 3.83 | 80.9 |
| 8 | DF | 346123.35 | 2.24 | 83.1 |
| 9 | GO | 334212.35 | 2.17 | 85.3 |
| 10 | ES | 317657.93 | 2.06 | 87.4 |
| 11 | PE | 308972.05 | 2.0 | 89.4 |
| 12 | CE | 266436.77 | 1.73 | 91.1 |
| 13 | PA | 212023.57 | 1.38 | 92.5 |
| 14 | MT | 181224.42 | 1.18 | 93.6 |
| 15 | MA | 147803.55 | 0.96 | 94.6 |

其余 12 行见 `data/olist.sqlite` / 在线工作台。

**结论**：SP 占 37.42%、RJ 13.33%、MG 11.80%，前 3 州累计 62.5%；加 RS、PR、SC 后前 6 州累计 77.1%，前 7 州（含 BA）到 80.9%。区域集中度很高，但 SP 的份额（37.4%）明显高于其人口/客户份额，是绝对基本盘。

## Q17 · 客户 RFM 分层：NTILE 打分 + 规则分群

**问题**：用 SQL 把 9 万多名客户按最近购买、复购次数、消费金额分成可运营的群。

**语法要点**：CTE · NTILE(4) · 窗口分区 · CASE 分群

```sql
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
```

**结果（6 行，最多显示 15 行）**

| segment | customers | customer_pct | avg_recency_days | avg_frequency | avg_monetary | total_monetary | gmv_pct |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 一般 / 流失客户 | 57,310 | 61.4 | 335.0 | 1.0 | 116.0 | 6648493.0 | 43.1 |
| 重要挽留客户（高消费将流失） | 10,693 | 11.5 | 414.0 | 1.0 | 392.2 | 4193959.0 | 27.2 |
| 重要发展客户（近期高消费） | 5,460 | 5.8 | 107.0 | 1.0 | 399.8 | 2182841.0 | 14.2 |
| 新客 / 潜力客户 | 17,094 | 18.3 | 106.0 | 1.0 | 89.5 | 1530294.0 | 9.9 |
| 重要价值客户（复购 + 高消费） | 2,467 | 2.6 | 266.0 | 2.13 | 339.1 | 836632.0 | 5.4 |
| 一般复购客户 | 334 | 0.4 | 289.0 | 2.02 | 82.5 | 27555.0 | 0.2 |

**结论**：按最近购买、复购次数与消费金额分层：重要挽留客户 10,693 人（11.5%）平均已 414 天没买，却贡献 27.2% GMV；重要发展客户 5,460 人（5.8%）近期买过且高消费，贡献 14.2%——两类合计 17.3% 的人贡献 41.4% GMV。最大群体「一般 / 流失」57,310 人（61.4%）贡献 43.1%，应先救高价值流失，而不是全量发券。

## Q18 · 复购间隔：同日拆单与真正跨期回购

**问题**：复购客户两次购买间隔多久？有多少只是同一天拆单？

**语法要点**：窗口函数 LAG() OVER (PARTITION BY ...) · julianday 差 · 条件聚合

```sql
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
```

**结果（1 行，最多显示 15 行）**

| repeat_intervals | avg_gap_days | avg_positive_gap | min_gap_days | max_gap_days | same_day_intervals | same_day_pct | within_30d | within_30d_pct |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 3,120 | 79.1 | 110.7 | 0.0 | 609.0 | 890 | 28.5 | 1,568 | 50.3 |

**结论**：3,120 次复购间隔均值 79.1 天；其中 890 次（28.5%）是同一天拆单或连买（间隔 0 天）。剔除同日拆单后正间隔均值 110.7 天，最长 609 天；跨 1–30 天只占 21.7%，超过 30 天占 49.7%。召回节奏应按 30 / 60 / 90 天分档，并先把同日拆单从复购率口径里剔除。

## Q19 · 客户帕累托：多少人贡献 80% 的 GMV

**问题**：按客户消费从高到低排序，前多少比例的客户贡献了约 80% 的 GMV？

**语法要点**：窗口 SUM() OVER (ORDER BY ...) · 累计占比 · 定位 80% 临界点

```sql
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
```

**结果（11 行，最多显示 15 行）**

| rn | customer_unique_id | gmv | cum_pct | customer_pct |
| --- | --- | --- | --- | --- |
| 1 | 0a0a92112bd4c708ca5fde585afaa872 | 13664.08 | 0.09 | 0.0 |
| 10 | c8460e4251689ba205045f3ea17884a1 | 4655.88 | 0.45 | 0.01 |
| 100 | 6963ee67570e4454bf00b3e5fe52f734 | 2337.4 | 2.2 | 0.11 |
| 1,000 | 345759b8cb3d30586551de1ca6905df0 | 1056.12 | 10.81 | 1.07 |
| 5,000 | c5308291f146809a790673898d804524 | 450.0 | 27.79 | 5.36 |
| 10,000 | ca4a283fddc866a53908a24399a7c711 | 307.5 | 39.6 | 10.71 |
| 20,000 | d4e5ada242c876e58b2dbbcfaa80d977 | 199.87 | 55.29 | 21.42 |
| 30,000 | 39a2f936ce8890dc3112d7869c18200f | 155.76 | 66.69 | 32.13 |
| 40,000 | 0dc92904fc9eb06bf706f2b953d51276 | 124.6 | 75.74 | 42.85 |
| 45,605 | c8d3f0c43a77afcc2f604d689ed2bec0 | 110.59 | 80.0 | 48.85 |
| 50,000 | e14b02e4cd8aca2d19d7fac116ea5347 | 100.34 | 83.0 | 53.56 |

**结论**：Top 1%（934 人）贡献 10.35% GMV；前 10%（9,336 人）贡献 38.25%；要到 80% GMV 需 45,605 人，占客户数 48.85%——客户消费是长尾型，不是二八分布。运营不能只盯头部，要把中间 40% 的人往上推。

## Q20 · 递归生成连续月份日历并补齐缺失月 GMV

**问题**：有些月份没有已完成订单，如何补齐为 0 而不是直接丢行？

**语法要点**：WITH RECURSIVE 递归 CTE · LEFT JOIN · 补零

```sql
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
```

**结果（26 行，最多显示 15 行）**

| month | gmv |
| --- | --- |
| 2016-09 | 143.46 |
| 2016-10 | 46490.66 |
| 2016-11 | 0.0 |
| 2016-12 | 19.62 |
| 2017-01 | 127482.37 |
| 2017-02 | 271239.32 |
| 2017-03 | 414330.95 |
| 2017-04 | 390812.4 |
| 2017-05 | 566851.4 |
| 2017-06 | 490050.37 |
| 2017-07 | 566299.08 |
| 2017-08 | 645832.36 |
| 2017-09 | 701077.49 |
| 2017-10 | 751117.01 |
| 2017-11 | 1153364.2 |

其余 11 行见 `data/olist.sqlite` / 在线工作台。

**结论**：2016-09 到 2018-10 共 26 个月，其中 2016-11、2018-09、2018-10 三个月没有已完成订单；递归日历 + LEFT JOIN + COALESCE 把三个月补成 0.00，避免趋势图直接跳过空月造成误读。2017-11 仍是最高峰（115.34 万）。

## Q21 · Cohort 留存：首购月队列的后续月份复购率

**问题**：不同月份首次购买的客户，后面几个月有多少回来复购？

**语法要点**：CTE 首购月 · 自连接 · 月份差 · 条件聚合

```sql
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
```

**结果（17 行，最多显示 15 行）**

| cohort | cohort_size | m1 | m1_pct | m2 | m2_pct | m3 | m3_pct |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2017-01 | 717 | 2 | 0.28 | 2 | 0.28 | 1 | 0.14 |
| 2017-02 | 1,628 | 3 | 0.18 | 5 | 0.31 | 2 | 0.12 |
| 2017-03 | 2,503 | 11 | 0.44 | 9 | 0.36 | 10 | 0.4 |
| 2017-04 | 2,256 | 14 | 0.62 | 5 | 0.22 | 4 | 0.18 |
| 2017-05 | 3,451 | 16 | 0.46 | 16 | 0.46 | 10 | 0.29 |
| 2017-06 | 3,037 | 15 | 0.49 | 12 | 0.4 | 13 | 0.43 |
| 2017-07 | 3,752 | 20 | 0.53 | 13 | 0.35 | 9 | 0.24 |
| 2017-08 | 4,057 | 28 | 0.69 | 14 | 0.35 | 11 | 0.27 |
| 2017-09 | 4,004 | 28 | 0.7 | 22 | 0.55 | 11 | 0.27 |
| 2017-10 | 4,328 | 31 | 0.72 | 11 | 0.25 | 4 | 0.09 |
| 2017-11 | 7,060 | 40 | 0.57 | 26 | 0.37 | 12 | 0.17 |
| 2017-12 | 5,338 | 11 | 0.21 | 15 | 0.28 | 18 | 0.34 |
| 2018-01 | 6,842 | 23 | 0.34 | 25 | 0.37 | 20 | 0.29 |
| 2018-02 | 6,288 | 22 | 0.35 | 25 | 0.4 | 19 | 0.3 |
| 2018-03 | 6,774 | 27 | 0.4 | 20 | 0.3 | 20 | 0.3 |

其余 2 行见 `data/olist.sqlite` / 在线工作台。

**结论**：2017-01 至 2018-05 的 17 个首购月队列，次月复购率只有 0.18%–0.72%（均值 0.48%），第 2 月 0.22%–0.55%，第 3 月 0.09%–0.43%（均值 0.25%）；最高次月复购是 2017-10 队列（31 / 4,328 = 0.72%）。自然回购极低，复购运营必须从首单后 30 天内主动触达开始。

## Q22 · 2017 → 2018 各州订单增速排行

**问题**：哪些州的订单量在一年内增长最快？

**语法要点**：CTE 条件聚合 · FILTER/SUM CASE · 自连接 · 增速与排名

```sql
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
```

**结果（10 行，最多显示 15 行）**

| state | orders_2017 | orders_2018 | growth_pct | growth_rank |
| --- | --- | --- | --- | --- |
| DF | 409 | 1,193 | 191.7 | 1 |
| SP | 8,578 | 23,335 | 172.0 | 2 |
| PE | 358 | 852 | 138.0 | 3 |
| MT | 203 | 476 | 134.5 | 4 |
| MG | 2,614 | 6,079 | 132.6 | 5 |
| GO | 449 | 1,033 | 130.1 | 6 |
| PR | 1,193 | 2,711 | 127.2 | 7 |
| BA | 771 | 1,726 | 123.9 | 8 |
| SC | 846 | 1,884 | 122.7 | 9 |
| ES | 476 | 1,047 | 120.0 | 10 |

**结论**：同口径 1–8 月，订单增速前 10 全部翻倍以上：DF +191.7%、SP +172.0%、PE +138.0%、MT +134.5%、MG +132.6%、GO +130.1%、PR +127.2%、BA +123.9%、SC +122.7%、ES +120.0%。东南部大州 SP、MG、PR 也在榜内——增长不是小州低基数效应，而是全国性放量。

## Q23 · 哪些品类依赖单一头部卖家（卖家集中度）

**问题**：每个品类里 Top 1 卖家占该品类收入的多少？哪些品类最依赖单一卖家？

**语法要点**：多级 CTE · ROW_NUMBER · 窗口 SUM() OVER (PARTITION BY) · 占比

```sql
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
```

**结果（10 行，最多显示 15 行）**

| category_en | category_revenue | top_seller_id | top_seller_revenue | top1_share_pct |
| --- | --- | --- | --- | --- |
| computers | 218684.0 | 53243585a1d6dc2643021fd1853d8905 | 163323.0 | 74.7 |
| office_furniture | 268154.0 | 7c67e1448b00f6e969d365cea6b010ab | 171606.0 | 64.0 |
| home_appliances_2 | 107954.0 | e882b2a25a10b9c057cc49695f222c19 | 38341.0 | 35.5 |
| stationery | 223789.0 | 3d871de0142ce09b7081e2b9d1733cb1 | 78895.0 | 35.3 |
| unknown | 170727.0 | c826c40d7b19f62a09e2d7c5e7295ee2 | 44542.0 | 26.1 |
| consoles_games | 148003.0 | 522620dcb18a6b31cd7bdf73665113a9 | 36251.0 | 24.5 |
| cool_stuff | 610204.0 | 7a67c85e85bb2ce8582c35f2203ad736 | 133409.0 | 21.9 |
| garden_tools | 470495.0 | 1f50f920176fa81dab994f9023523100 | 102850.0 | 21.9 |
| luggage_accessories | 138702.0 | 5dceca129747e92ff8ef7a997dc4f8ca | 30387.0 | 21.9 |
| musical_instruments | 184316.0 | f5a590cf36251cf1162ea35bef76fe84 | 37681.0 | 20.4 |

**结论**：品类收入 ≥ 10 万的品类里，computers 对单一头部卖家依赖最高（74.7%，品类收入 21.87 万中 16.33 万来自同一卖家）、office_furniture 次之（64.0%）；第 3 名 home_appliances_2 降到 35.5%，stationery 35.3%。前两名一旦断货或涨价，GMV 立刻受冲击，应优先引入第二供应商。

## Q24 · 差评归因：1–2 星订单里有多少是晚到造成的？

**问题**：低分评价中「物流晚到」的占比，是整体晚到率的几倍？

**语法要点**：CTE 分组聚合 · 条件占比 · 对比基线

```sql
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
```

**结果（3 行，最多显示 15 行）**

| review_group | orders | late_order_pct | avg_score |
| --- | --- | --- | --- |
| 差评（1–2 星） | 12,268 | 33.7 | 1.24 |
| 中评（3 星） | 7,913 | 11.0 | 3.0 |
| 好评（4–5 星） | 75,643 | 3.5 | 4.75 |

**结论**：差评（1–2 星）订单中 33.7% 是晚到订单，是好评订单（3.5%）的 9.6 倍；中评订单晚到占比 11.0%。但差评里仍有 66.3% 不是晚到造成的——物流是最大可识别因素之一，却解释不了全部，还要查品类质量、描述不符与客服处理。
