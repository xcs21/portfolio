* Encoding: UTF-8.
* ============================================================
* 05 把关键输出导出为 Excel（给汇报用），并运行 AISSPSS 扩展命令
* 运行前提：已安装扩展包 AISSPSS.spe（见 spss-extension/安装与使用说明.md）
* ============================================================.
GET FILE='survey_ai_office_clean.sav'.
DATASET NAME ai_clean WINDOW=FRONT.

* ---- 1. OMS 捕获检验与回归表，导出为 SPSS 输出表格 ----.
OMS
  /SELECT TABLES
  /IF COMMANDS=['TTEST', 'REGRESSION'] SUBTYPES=['Independent Samples Test', 'Model Summary', 'Coefficients']
  /DESTINATION FORMAT=OXML OUTFILE='spss_tables_output.xml'.
* 运行 03 / 04 中的检验命令（或 INSERT 语法文件）后执行 OMSEND.
OMSEND.

* ---- 2. 用 AI 扩展命令替代手写语法（自然语言 → 语法 → 输出） ----.
AISSPSS '比较高频和低频用户的使用意愿差异' /OPTIONS MODE=BOTH.
AISSPSS '用感知有用性、易用性和信任预测使用意愿' /OPTIONS MODE=BOTH.
AISSPSS '检验使用频率和 NPS 分组是否有关联' /OPTIONS MODE=BOTH.

* ---- 3. 把当前输出导出为 Excel（供 Word 汇报引用） ----.
OUTPUT EXPORT
  /CONTENTS EXPORT=VISIBLE LAYERS=PRINTSETTING MODELVIEWS=PRINTSETTING
  /XLSX DOCUMENTFILE='spss_output_for_report.xlsx'
  OPERATION=CREATEFILE.
