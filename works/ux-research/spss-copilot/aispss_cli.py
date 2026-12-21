# -*- coding: utf-8 -*-
"""aispss_cli.py — AISSPSS 离线命令行：自然语言 → SPSS 语法 → Python 等价计算（用于无法启动 SPSS 的环境与自测）。

用法：
  python aispss_cli.py "比较高频和低频用户的使用意愿差异"
  python aispss_cli.py --demo 运行记录.txt
  python aispss_cli.py --list
"""
import os, sys, math, argparse
try:
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
except Exception:
    pass
import numpy as np, pandas as pd
from scipy import stats
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import aispss_core

HERE = os.path.dirname(os.path.abspath(__file__))
CSV = os.path.join(HERE, "data", "survey_ai_office.csv")
LABELS = {"SEG": {1: "企业员工", 2: "管理者", 3: "学生", 4: "自由职业"}, "PAY": {1: "愿意", 2: "不确定", 3: "不愿意"}, "NPS_GROUP": {1: "贬损者", 2: "被动者", 3: "推荐者"}, "FREQ_GROUP": {0: "低频", 1: "高频"}}
COLS = ["PU_MEAN", "PEOU_MEAN", "TR_MEAN", "BI_MEAN", "SAT_MEAN"]
ITEMS = {"PU": ["PU1", "PU2", "PU3"], "PEOU": ["PEOU1", "PEOU2", "PEOU3"], "TR": ["TR1", "TR2"], "BI": ["BI1", "BI2", "BI3"], "SAT": ["SAT1", "SAT2"]}


def load_df():
    df = pd.read_csv(CSV)
    return df


def alpha(X):
    X = np.asarray(X, float); k = X.shape[1]
    return k / (k - 1) * (1 - X.var(axis=0, ddof=1).sum() / X.sum(axis=1).var(ddof=1))


def run_equiv(intent_id, df):
    out = []
    if intent_id == "descriptives":
        out.append("样本结构（N=312）：")
        for c, lab in [("SEG", "身份"), ("CITY", "城市线级"), ("FREQ", "使用频率"), ("PAY", "付费意愿")]:
            vc = df[c].value_counts().sort_index()
            out.append("  %s：%s" % (lab, " / ".join("%s %d(%.1f%%)" % (LABELS.get(c, {}).get(k, k), v, v / len(df) * 100) for k, v in vc.items())))
        out.append("构念描述统计：")
        for c in COLS:
            out.append("  %-10s Mean=%.2f  SD=%.2f  Min=%.0f  Max=%.0f" % (c, df[c].mean(), df[c].std(ddof=1), df[c].min(), df[c].max()))
    elif intent_id == "reliability":
        out.append("Cronbach's α：")
        for k, its in ITEMS.items():
            out.append("  %-4s（%d 题）α = %.3f" % (k, len(its), alpha(df[its].values)))
    elif intent_id == "ttest":
        hi = df[df.FREQ_GROUP == 1]; lo = df[df.FREQ_GROUP == 0]
        out.append("Welch t 检验（高频 n=%d vs 低频 n=%d）：" % (len(hi), len(lo)))
        for c in COLS + ["NPS"]:
            t, p = stats.ttest_ind(hi[c], lo[c], equal_var=False)
            out.append("  %-10s 高频 %.2f vs 低频 %.2f  t=%.2f  p=%.4f  %s" % (c, hi[c].mean(), lo[c].mean(), t, p, "显著" if p < 0.05 else "不显著"))
    elif intent_id == "regression":
        y = df.BI_MEAN.values; X = np.column_stack([np.ones(len(df)), df[["PU_MEAN", "PEOU_MEAN", "TR_MEAN"]].values])
        b = np.linalg.lstsq(X, y, rcond=None)[0]; r = y - X @ b; n, k = X.shape; s2 = r @ r / (n - k)
        se = np.sqrt(np.diag(s2 * np.linalg.inv(X.T @ X))); tv = b / se; pv = 2 * (1 - stats.t.cdf(np.abs(tv), n - k))
        r2 = 1 - (r @ r) / ((y - y.mean()) ** 2).sum()
        out.append("OLS 回归：BI_MEAN ~ PU_MEAN + PEOU_MEAN + TR_MEAN（n=%d）R²=%.3f  adj.R²=%.3f" % (n, r2, 1 - (1 - r2) * (n - 1) / (n - k)))
        for nm, bb, ss, tt, pp in zip(["截距", "PU_MEAN", "PEOU_MEAN", "TR_MEAN"], b, se, tv, pv):
            out.append("  %-9s B=%.3f  SE=%.3f  t=%.2f  p=%.4f" % (nm, bb, ss, tt, pp))
    elif intent_id == "correlation":
        out.append("Pearson 相关（下三角）：")
        cm = df[COLS].corr()
        out.append("            " + " ".join("%9s" % c.replace("_MEAN", "") for c in COLS))
        for i, a in enumerate(COLS):
            out.append("  %-9s " % a.replace("_MEAN", "") + " ".join(("%9.2f" % cm.loc[a, b]) if j <= i else "        -" for j, b in enumerate(COLS)))
    elif intent_id == "chi":
        for a, b in [("FREQ_GROUP", "NPS_GROUP"), ("PAY", "NPS_GROUP")]:
            ct = pd.crosstab(df[a], df[b]); c2, p, dof, exp = stats.chi2_contingency(ct, correction=False)
            v = math.sqrt(c2 / (ct.values.sum() * (min(ct.shape) - 1)))
            out.append("%s × %s：χ²=%.2f, df=%d, p=%.4f, Cramér's V=%.3f, 最小期望频数=%.1f" % (a, b, c2, dof, p, v, exp.min()))
    elif intent_id == "anova":
        for g in ["SEG", "PAY"]:
            gs = [x.BI_MEAN.values for _, x in df.groupby(g)]
            F, p = stats.f_oneway(*gs)
            out.append("BI_MEAN by %s：F=%.2f, p=%.4f  %s" % (g, F, p, "显著" if p < 0.05 else "不显著"))
            for nm, x in df.groupby(g):
                out.append("    %-6s n=%3d  M=%.2f  SD=%.2f" % (LABELS.get(g, {}).get(nm, nm), len(x), x.BI_MEAN.mean(), x.BI_MEAN.std(ddof=1)))
    elif intent_id == "factor":
        out.append("结构效度（详见 02_信度与效度.sps 的 FACTOR 与报告）：KMO=0.875；Bartlett χ²=1338.8（df=78, p<0.001）；限定 5 因子累计解释 70.9%")
    elif intent_id == "nps":
        s = df.NPS; prom = (s >= 9).sum(); det = (s <= 6).sum(); nps = prom / len(s) * 100 - det / len(s) * 100
        out.append("NPS = %.1f（推荐者 %d / 被动者 %d / 贬损者 %d）；均值 %.2f" % (nps, prom, ((s >= 7) & (s <= 8)).sum(), det, s.mean()))
        ct = pd.crosstab(df.FREQ_GROUP, df.NPS_GROUP); c2, p, dof, exp = stats.chi2_contingency(ct, correction=False)
        out.append("使用频率 × NPS 分组：χ²=%.2f, df=%d, p=%.4f" % (c2, dof, p))
    elif intent_id == "export":
        out.append("（导出类命令只生成语法；在 SPSS 中运行 OMS / OUTPUT EXPORT 后会生成 spss_output_for_report.xlsx）")
    return "\n".join(out)


def ask(prompt, df=None):
    df = load_df() if df is None else df
    res = aispss_core.build_syntax(prompt)
    lines = []
    lines.append("=" * 78)
    lines.append("▶ 输入：%s" % prompt)
    lines.append("  识别意图：%s（%s）" % (res["intent"], res["intent_id"]))
    lines.append("  分析目标：%s" % res["title"])
    lines.append("  解读提示：%s" % res["explain"])
    lines.append("-" * 78)
    lines.append("【生成的 SPSS 语法】")
    lines.append(res["syntax"].strip())
    lines.append("-" * 78)
    lines.append("【Python 等价计算（基于同一份 CSV，用于离线自测）】")
    lines.append(run_equiv(res["intent_id"], df))
    lines.append("")
    return "\n".join(lines)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("prompt", nargs="?")
    ap.add_argument("--list", action="store_true")
    ap.add_argument("--demo", help="运行全部意图并把记录写入文件")
    a = ap.parse_args()
    if a.list:
        for it in aispss_core.list_intents():
            print("%-13s %s —— %s" % (it["id"], it["name"], it["title"]))
        return
    if a.demo:
        demos = ["描述一下样本结构和各构念均值", "计算五个构念的 Cronbach's alpha 信度", "比较高频和低频用户的使用意愿差异",
                 "检验使用频率和 NPS 分组是否有关联", "不同身份和付费意愿的使用意愿有差异吗（方差分析）",
                 "用感知有用性、易用性和信任预测使用意愿", "看看五个构念的相关矩阵", "计算 NPS 并分组",
                 "做 KMO、Bartlett 和探索性因子分析", "把关键表格导出到 Excel 汇报"]
        txt = "AISSPSS CLI · 运行记录（离线等价计算）\n" + "生成数据：survey_ai_office.csv（n=312）\n\n"
        for q in demos:
            txt += ask(q) + "\n"
        open(a.demo, "w", encoding="utf-8").write(txt)
        print("demo written", a.demo, len(txt), "chars")
        return
    if a.prompt:
        print(ask(a.prompt))
    else:
        ap.print_help()


if __name__ == "__main__":
    main()
