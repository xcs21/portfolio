# -*- coding: utf-8 -*-
"""ab_stats.py — EXP-046 复算脚本：从 data/experiment_exp046.csv 重新计算报告中的全部统计量。
用法：python analysis/ab_stats.py
"""
import os, math
import pandas as pd
from scipy import stats

HERE = os.path.dirname(os.path.abspath(__file__))
df = pd.read_csv(os.path.join(HERE, "..", "data", "experiment_exp046.csv"))
g = df.groupby("arm")[["n", "conv", "revenue", "revenue_sq", "refunds", "latency_sum", "latency_sq", "new_n", "new_conv", "ret_n", "ret_conv"]].sum()
c, t = g.loc["control"], g.loc["treatment"]
p1, p2 = c.conv / c.n, t.conv / t.n
diff = p2 - p1; se = math.sqrt(p1 * (1 - p1) / c.n + p2 * (1 - p2) / t.n)
z = diff / se; p = 2 * (1 - stats.norm.cdf(abs(z)))
print(f"[主指标] 对照 {c.conv:.0f}/{c.n:.0f}={p1*100:.2f}%  实验 {t.conv:.0f}/{t.n:.0f}={p2*100:.2f}%")
print(f"  diff={diff*100:.2f}pp  rel={diff/p1*100:.1f}%  SE={se*100:.3f}pp  z={z:.3f}  p={p:.4f}  CI=[{(diff-1.96*se)*100:.2f}, {(diff+1.96*se)*100:.2f}]pp  P(T>C)={stats.norm.cdf(diff/se)*100:.1f}%")
chi = (c.n - (c.n + t.n) / 2) ** 2 / ((c.n + t.n) / 2) * 2
print(f"[SRM] chi2={chi:.3f}  p={stats.chi2.sf(chi, 1):.3f}")
for name, n1, x1, n2, x2 in [("新用户", c.new_n, c.new_conv, t.new_n, t.new_conv), ("老用户", c.ret_n, c.ret_conv, t.ret_n, t.ret_conv), ("退款率", c.conv, c.refunds, t.conv, t.refunds)]:
    a, b = x1 / n1, x2 / n2; s = math.sqrt(a * (1 - a) / n1 + b * (1 - b) / n2); pp = 2 * (1 - stats.norm.cdf(abs((b - a) / s)))
    print(f"[{name}] {a*100:.2f}% -> {b*100:.2f}%  rel={(b-a)/a*100:+.1f}%  z={(b-a)/s:.3f}  p={pp:.4f}")
for name, key, key2, count in [("客单价 AOV", "revenue", "revenue_sq", "conv"), ("页面加载时长", "latency_sum", "latency_sq", "n")]:
    m1, m2 = c[key] / c[count], t[key] / t[count]; v1 = c[key2] / c[count] - m1 ** 2; v2 = t[key2] / t[count] - m2 ** 2
    tt, pp = stats.ttest_ind_from_stats(m1, math.sqrt(v1), c[count], m2, math.sqrt(v2), t[count], equal_var=False)
    print(f"[护栏·{name}] {m1:.2f} -> {m2:.2f}  diff={m2-m1:+.2f}  t={tt:.2f}  p={pp:.4g}")
# 逐日累计 p 值（偷看模拟）
cn = cc = tn = tc = 0
for _, r in df.groupby("day"):
    rc, rt = r[r.arm == "control"].iloc[0], r[r.arm == "treatment"].iloc[0]
    cn += rc.n; cc += rc.conv; tn += rt.n; tc += rt.conv
    a, b = cc / cn, tc / tn; s = math.sqrt(a * (1 - a) / cn + b * (1 - b) / tn); zz = (b - a) / s; pp = 2 * (1 - stats.norm.cdf(abs(zz)))
    print(f"[Day {int(rc.day):02d}] n={cn+tn:,.0f}  C={a*100:.2f}%  T={b*100:.2f}%  rel={(b-a)/a*100:+.1f}%  p={pp:.4f}")
