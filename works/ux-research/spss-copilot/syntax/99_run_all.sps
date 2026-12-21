* Encoding: UTF-8.
* 一键运行全部语法（把工作目录设置为本项目 syntax 与 data 所在目录）.
* 用法：打开 SPSS → 文件 → 打开 → 语法 → 选择本文件 → 运行 → 全部.
INSERT FILE='00_数据导入与清洗.sps' /ERROR=STOP.
INSERT FILE='01_描述统计与NPS.sps'.
INSERT FILE='02_信度与效度.sps'.
INSERT FILE='03_差异检验_ANOVA.sps'.
INSERT FILE='04_相关与回归.sps'.
* INSERT FILE='05_汇报表格导出.sps'.   * 安装 AISSPSS 扩展后取消注释.
