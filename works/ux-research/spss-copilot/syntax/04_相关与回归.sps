* Encoding: UTF-8.
* ============================================================
* 04 相关分析与多元线性回归（BI ~ PU + PEOU + TR）
* ============================================================.
GET FILE='survey_ai_office_clean.sav'.
DATASET NAME ai_clean WINDOW=FRONT.

* ---- Pearson 相关矩阵 ----.
CORRELATIONS
  /VARIABLES=PU_MEAN PEOU_MEAN TR_MEAN BI_MEAN SAT_MEAN
  /PRINT=TWOTAIL NOSIG
  /MISSING=PAIRWISE.

* ---- 回归：使用意愿 BI 对 PU / PEOU / TR ----
* 输出：模型摘要、ANOVA、系数（含 VIF、置信区间）与标准化系数.
REGRESSION
  /MISSING LISTWISE
  /STATISTICS COEFF OUTS CI(95) R ANOVA COLLIN TOL
  /CRITERIA=PIN(.05) POUT(.10)
  /NOORIGIN
  /DEPENDENT BI_MEAN
  /METHOD=ENTER PU_MEAN PEOU_MEAN TR_MEAN
  /SCATTERPLOT=(*ZRESID ,*ZPRED).

* ---- 补充：加入 PEOU 后 PU 的增量解释（层级回归） ----.
REGRESSION
  /MISSING LISTWISE
  /STATISTICS COEFF OUTS R ANOVA CHANGE
  /CRITERIA=PIN(.05) POUT(.10)
  /NOORIGIN
  /DEPENDENT BI_MEAN
  /METHOD=ENTER PEOU_MEAN
  /METHOD=ENTER PU_MEAN TR_MEAN.
