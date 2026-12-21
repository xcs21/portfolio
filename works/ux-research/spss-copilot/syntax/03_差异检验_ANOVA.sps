* Encoding: UTF-8.
* ============================================================
* 03 组间差异：独立样本 t 检验、单因素 ANOVA、卡方
* ============================================================.
GET FILE='survey_ai_office_clean.sav'.
DATASET NAME ai_clean WINDOW=FRONT.

* ---- 高频 vs 低频用户：Welch t 检验（不假设方差齐性） ----.
TTEST GROUPS=FREQ_GROUP(0 1)
  /VARIABLES=BI_MEAN PU_MEAN PEOU_MEAN TR_MEAN SAT_MEAN
  /CRITERIA=CI(.95)
  /MISSING=ANALYSIS.

* ---- 高频 vs 低频：NPS 差异 ----.
TTEST GROUPS=FREQ_GROUP(0 1)
  /VARIABLES=NPS
  /CRITERIA=CI(.95).

* ---- 不同身份 / 付费意愿 的使用意愿：单因素 ANOVA ----.
ONEWAY BI_MEAN BY SEG
  /STATISTICS DESCRIPTIVES HOMOGENEITY
  /POSTHOC=TUKEY ALPHA(0.05).

ONEWAY BI_MEAN BY PAY
  /STATISTICS DESCRIPTIVES HOMOGENEITY
  /POSTHOC=TUKEY ALPHA(0.05).

* ---- 交叉分析：使用频率 × NPS 分组；付费意愿 × NPS 分组 ----.
CROSSTABS
  /TABLES=FREQ_GROUP BY NPS_GROUP
  /STATISTICS=CHISQ PHI
  /CELLS=COUNT COLUMN EXPECTED.

CROSSTABS
  /TABLES=PAY BY NPS_GROUP
  /STATISTICS=CHISQ PHI
  /CELLS=COUNT COLUMN EXPECTED.
