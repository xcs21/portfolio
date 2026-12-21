# -*- coding: utf-8 -*-
"""aispss_core.py — AISSPSS 规则引擎（不依赖 SPSS 运行时，可独立测试）。
把中文分析需求映射为可审计的 SPSS 语法，并可在 pandas 中执行等价计算。
"""
import os, re, json, math

VAR_LABELS = {
    "PU_MEAN": "感知有用性均值", "PEOU_MEAN": "感知易用性均值", "TR_MEAN": "信任均值",
    "BI_MEAN": "使用意愿均值", "SAT_MEAN": "满意度均值", "FREQ_GROUP": "使用频率分组（1=高频/0=低频）",
    "SEG": "身份", "CITY": "城市线级", "FREQ": "AI 工具使用频率", "PAY": "付费意愿", "NPS": "NPS 推荐意愿（0–10）",
    "NPS_GROUP": "NPS 分组", "PU1": "PU1", "PU2": "PU2", "PU3": "PU3", "PEOU1": "PEOU1", "PEOU2": "PEOU2", "PEOU3": "PEOU3",
    "TR1": "TR1", "TR2": "TR2", "BI1": "BI1", "BI2": "BI2", "BI3": "BI3", "SAT1": "SAT1", "SAT2": "SAT2",
}

PREP = """* Encoding: UTF-8.
* AISSPSS 自动生成 · 运行前请确认已打开 survey_ai_office_clean.sav（含 FU_MEAN 等构念得分）.
"""

INTENTS = [
    dict(id="descriptives", name="描述统计", title="样本结构与 5 个构念的描述统计",
         kw=[r"描述统计|描述性|均值|概况|样本结构|基本情况"],
         syntax="""FREQUENCIES VARIABLES=SEG CITY FREQ PAY /ORDER=ANALYSIS.
DESCRIPTIVES VARIABLES=PU_MEAN PEOU_MEAN TR_MEAN BI_MEAN SAT_MEAN
  /STATISTICS=MEAN STDDEV MIN MAX.""",
         explain="先看样本结构（身份 / 城市 / 频率 / 付费意愿），再看 5 个构念的均值与标准差。"),
    dict(id="reliability", name="信度分析", title="各构念 Cronbach's α 与题总相关",
         kw=[r"信度|alpha|cronbach|内部一致"],
         syntax="""RELIABILITY /VARIABLES=PU1 PU2 PU3 /SCALE('PU 感知有用性') ALL /MODEL=ALPHA /STATISTICS=DESCRIPTIVE SCALE /SUMMARY=TOTAL.
RELIABILITY /VARIABLES=PEOU1 PEOU2 PEOU3 /SCALE('PEOU 感知易用性') ALL /MODEL=ALPHA /STATISTICS=DESCRIPTIVE SCALE /SUMMARY=TOTAL.
RELIABILITY /VARIABLES=TR1 TR2 /SCALE('TR 信任') ALL /MODEL=ALPHA /STATISTICS=DESCRIPTIVE SCALE /SUMMARY=TOTAL.
RELIABILITY /VARIABLES=BI1 BI2 BI3 /SCALE('BI 使用意愿') ALL /MODEL=ALPHA /STATISTICS=DESCRIPTIVE SCALE /SUMMARY=TOTAL.
RELIABILITY /VARIABLES=SAT1 SAT2 /SCALE('SAT 满意度') ALL /MODEL=ALPHA /STATISTICS=DESCRIPTIVE SCALE /SUMMARY=TOTAL.""",
         explain="α ≥ 0.7 可接受；SAT 仅 2 题（α=0.666）偏低，下一轮补到 3 题。"),
    dict(id="ttest", name="独立样本 t 检验（Welch）", title="高频 vs 低频用户：使用意愿、PU、PEOU、TR、SAT 差异",
         kw=[r"高频|低频|t检验|t 检验|差异|比较.*(用户|组)"],
         syntax="""TTEST GROUPS=FREQ_GROUP(0 1)
  /VARIABLES=BI_MEAN PU_MEAN PEOU_MEAN TR_MEAN SAT_MEAN
  /CRITERIA=CI(.95)
  /MISSING=ANALYSIS.
TTEST GROUPS=FREQ_GROUP(0 1) /VARIABLES=NPS /CRITERIA=CI(.95).""",
         explain="FREQ_GROUP：1=高频（每天/每周数次，n=215），0=低频（n=97）；只看「假定方差齐性」行会低估/高估，建议读 Welch 行。"),
    dict(id="regression", name="多元线性回归", title="使用意愿 BI ~ 感知有用性 PU + 感知易用性 PEOU + 信任 TR",
         kw=[r"回归|预测|影响|驱动|解释|模型"],
         syntax="""REGRESSION
  /MISSING LISTWISE
  /STATISTICS COEFF OUTS CI(95) R ANOVA COLLIN TOL
  /CRITERIA=PIN(.05) POUT(.10)
  /NOORIGIN
  /DEPENDENT BI_MEAN
  /METHOD=ENTER PU_MEAN PEOU_MEAN TR_MEAN.""",
         explain="报告 R²、标准化 β、t、p 与 VIF（<5 通过）；β 比较看标准化系数。"),
    dict(id="correlation", name="相关分析", title="5 个构念的 Pearson 相关矩阵",
         kw=[r"相关|correlat|关联矩阵"],
         syntax="""CORRELATIONS
  /VARIABLES=PU_MEAN PEOU_MEAN TR_MEAN BI_MEAN SAT_MEAN
  /PRINT=TWOTAIL NOSIG
  /MISSING=PAIRWISE.""",
         explain="相关不等于因果；用于区分效度初筛与回归前的共线性预判。"),
    dict(id="chi", name="卡方检验", title="分类变量关联：使用频率 × NPS 分组；付费意愿 × NPS 分组",
         kw=[r"卡方|chi|交叉|列联|关联|比例|nps.*(频率|付费)|频率.*nps"],
         syntax="""CROSSTABS
  /TABLES=FREQ_GROUP BY NPS_GROUP
  /STATISTICS=CHISQ PHI
  /CELLS=COUNT COLUMN EXPECTED.
CROSSTABS
  /TABLES=PAY BY NPS_GROUP
  /STATISTICS=CHISQ PHI
  /CELLS=COUNT COLUMN EXPECTED.""",
         explain="看 χ² 检验 p 值 + Cramér's V 效应量；期望频数 <5 的格子占比过高时需要合并类别。"),
    dict(id="anova", name="单因素方差分析", title="不同身份 / 付费意愿 的使用意愿差异（One-way ANOVA）",
         kw=[r"方差分析|anova|身份|职业|学历"],
         syntax="""ONEWAY BI_MEAN BY SEG
  /STATISTICS DESCRIPTIVES HOMOGENEITY
  /POSTHOC=TUKEY ALPHA(0.05).
ONEWAY BI_MEAN BY PAY
  /STATISTICS DESCRIPTIVES HOMOGENEITY
  /POSTHOC=TUKEY ALPHA(0.05).""",
         explain="先看 Levene 方差齐性；p>0.05 再看 ANOVA；组间显著才看 Tukey 事后比较。"),
    dict(id="factor", name="探索性因子分析", title="结构效度：KMO、Bartlett 球形检验与主成分分析（5 因子）",
         kw=[r"因子|效度|kmo|bartlett|结构效度"],
         syntax="""FACTOR
  /VARIABLES=PU1 PU2 PU3 PEOU1 PEOU2 PEOU3 TR1 TR2 BI1 BI2 BI3 SAT1 SAT2
  /MISSING LISTWISE
  /PRINT INITIAL KMO EXTRACTION ROTATION
  /FORMAT SORT BLANK(.30)
  /CRITERIA FACTORS(5) ITERATE(25)
  /EXTRACTION PC
  /ROTATION VARIMAX
  /METHOD=CORRELATION.""",
         explain="KMO>0.8 良好；Bartlett p<0.05 适合做因子分析；按理论构念限定 5 因子。"),
    dict(id="nps", name="NPS 分析", title="NPS 净推荐值、分组分布及与使用频率的关系",
         kw=[r"nps|净推荐|推荐意愿"],
         syntax="""FREQUENCIES VARIABLES=NPS NPS_GROUP /ORDER=ANALYSIS.
CROSSTABS /TABLES=FREQ_GROUP BY NPS_GROUP /STATISTICS=CHISQ PHI /CELLS=COUNT COLUMN.""",
         explain="NPS = 推荐者占比 − 贬损者占比；推荐者 = 9–10 分，被动者 = 7–8 分，贬损者 = 0–6 分。"),
    dict(id="export", name="导出汇报表格", title="用 OMS / OUTPUT EXPORT 把关键表导出到 Excel",
         kw=[r"导出|汇报|excel|表格|报告"],
         syntax="""OMS /SELECT TABLES /IF COMMANDS=['TTEST','REGRESSION'] SUBTYPES=['Independent Samples Test','Model Summary','Coefficients']
  /DESTINATION FORMAT=OXML OUTFILE='spss_tables_output.xml'.
* …在此运行需要捕获的检验命令….
OMSEND.
OUTPUT EXPORT /CONTENTS EXPORT=VISIBLE LAYERS=PRINTSETTING MODELVIEWS=PRINTSETTING
  /XLSX DOCUMENTFILE='spss_output_for_report.xlsx' OPERATION=CREATEFILE.""",
         explain="OMS 捕获指定表格，OUTPUT EXPORT 导出整份输出为 Excel 供汇报使用。"),
]


def build_syntax(prompt, dataset="survey_ai_office_clean.sav"):
    text = (prompt or "").strip()
    low = text.lower()
    best = None
    for it in INTENTS:
        for pat in it["kw"]:
            if re.search(pat, text, flags=re.I):
                # 加权：越具体的意图优先（ttest / chi / anova / regression 优先于 descriptives）
                score = (3 if it["id"] in ("ttest", "chi", "anova", "regression", "factor", "reliability") else 2)
                if "nps" in low and it["id"] == "nps": score = 4
                if best is None or score > best[0]:
                    best = (score, it, pat)
                break
    if best is None:
        # 兜底：若提到变量名，用描述统计
        best = (0, [i for i in INTENTS if i["id"] == "descriptives"][0], None)
    it = best[1]
    head = "* Encoding: UTF-8.\n* AISSPSS 自动生成 | 意图：%s | 输入：%s\nGET FILE='%s'.\n" % (it["name"], text.replace("\n", " "), dataset)
    code = head + it["syntax"]
    return {"intent_id": it["id"], "intent": it["name"], "title": it["title"], "syntax": code, "explain": it["explain"], "prompt": text}


def list_intents():
    return [{"id": i["id"], "name": i["name"], "title": i["title"], "explain": i["explain"]} for i in INTENTS]
