AISSPSS 扩展包 · 安装与使用说明
================================

1. 安装
   - 打开 IBM SPSS Statistics（建议 26 及以上，启用 Python 3 集成插件 Python Essentials）。
   - 菜单：扩展 / 实用程序 → 安装本地扩展包（Install Local Extension Bundle）→ 选择 AISSPSS.spe。
   - 安装后无需重启即可在新的语法窗口使用；若提示找不到命令，重启 SPSS。

2. 使用
   AISSPSS '比较高频和低频用户的使用意愿差异' /OPTIONS MODE=BOTH.
   AISSPSS '用感知有用性、易用性和信任预测使用意愿' /OPTIONS MODE=SYNTAX.
   - PROMPT：中文分析需求（引号内任意文本）
   - MODE=BOTH（默认）：输出生成的语法并提交执行；MODE=SYNTAX：只输出语法不执行

3. 运行前提
   当前数据集中已有构念均值与分组变量（由 00_数据导入与清洗.sps 生成）：
   PU_MEAN / PEOU_MEAN / TR_MEAN / BI_MEAN / SAT_MEAN / FREQ_GROUP / NPS_GROUP

4. 离线自测（不需要 SPSS）
   python aispss_cli.py "比较高频和低频用户的使用意愿差异"

5. 包内文件
   AISSPSS.xml      扩展命令语法规范（Command / Subcommand / Parameter）
   AISSPSS.py       Run() 入口与 processcmd 调用（spss.Submit 执行生成语法）
   aispss_core.py   规则引擎：关键词 → 意图 → SPSS 语法（与 CLI 共用）
   AISSPSS.html     扩展帮助
