* Encoding: UTF-8.
* ============================================================
* 00 数据导入与清洗 —— AI 办公助手使用意愿调研（n = 312）
* 运行前：把本文件与 survey_ai_office.sav 放在同一目录，
* 或用 FILE HANDLE 修改 /SAV 路径。
* ============================================================.

GET FILE='survey_ai_office.sav'.
DATASET NAME ai_survey WINDOW=FRONT.

* ---- 1. 构念得分：题项均值（缺失按题项均值处理；本数据 0 缺失） ----.
COMPUTE PU_MEAN   = MEAN(PU1, PU2, PU3).
COMPUTE PEOU_MEAN = MEAN(PEOU1, PEOU2, PEOU3).
COMPUTE TR_MEAN   = MEAN(TR1, TR2).
COMPUTE BI_MEAN   = MEAN(BI1, BI2, BI3).
COMPUTE SAT_MEAN  = MEAN(SAT1, SAT2).
VARIABLE LABELS
  PU_MEAN   '感知有用性均值'
  PEOU_MEAN '感知易用性均值'
  TR_MEAN   '信任均值'
  BI_MEAN   '使用意愿均值'
  SAT_MEAN  '满意度均值'.
EXECUTE.

* ---- 2. 分组变量：高频（每天 / 每周数次）= 1，低频 = 0 ----.
RECODE FREQ (1 2 = 1) (3 4 = 0) INTO FREQ_GROUP.
VALUE LABELS FREQ_GROUP 1 '高频用户' 0 '低频用户'.
VARIABLE LABELS FREQ_GROUP '使用频率分组'.
FORMATS FREQ_GROUP (F1.0).

* ---- 3. NPS 分组：0–6 贬损 / 7–8 被动 / 9–10 推荐 ----.
RECODE NPS (0 THRU 6 = 1) (7 8 = 2) (9 THRU 10 = 3) INTO NPS_GROUP.
VALUE LABELS NPS_GROUP 1 '贬损者' 2 '被动者' 3 '推荐者'.
VARIABLE LABELS NPS_GROUP 'NPS 分组'.
FORMATS NPS_GROUP (F1.0).

* ---- 4. 标签与缺失检查 ----.
VALUE LABELS SEG 1 '企业员工' 2 '管理者' 3 '学生' 4 '自由职业'
  / CITY 1 '一线' 2 '新一线' 3 '二线及以下'
  / FREQ 1 '每天' 2 '每周数次' 3 '偶尔' 4 '几乎不用'
  / PAY 1 '愿意' 2 '不确定' 3 '不愿意'.
MISSING VALUES PU_MEAN PEOU_MEAN TR_MEAN BI_MEAN SAT_MEAN (LO THRU HI).
FREQUENCIES VARIABLES=SEG CITY FREQ PAY FREQ_GROUP NPS_GROUP.
DESCRIPTIVES VARIABLES=PU_MEAN PEOU_MEAN TR_MEAN BI_MEAN SAT_MEAN
  /STATISTICS=MEAN STDDEV MIN MAX.
SAVE OUTFILE='survey_ai_office_clean.sav' /COMPRESSED.
