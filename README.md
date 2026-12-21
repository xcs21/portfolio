# 作品集 · 展示版（按岗位做的 12 件作品）

打开 `index.html` 即可浏览。全站纯静态，无需服务器、联网或 API Key。

这一版是**展示版**：不是简历，也不是文件下载中心，而是把 12 件作品当作 12 个可以翻看的案例——每件先说清楚「为什么做、做出什么、发现了什么、哪里还站不住」，在线工作台一键可开，文件与源数据安静地放在页尾供复核。

## 在线访问（手机 / 电脑直接打开）

- **总入口**：<https://xcs21.github.io/portfolio/>
- 每个项目的主链接**直接打开在线工作台**（手机 / 电脑打开即用，无需再点一次）；工作台顶部有「案例说明」，可查看背景、发现、边界与文件。

| 编号 | 作品 | 方向 | 在线工作台（独立链接，直接打开） | 案例说明 |
|---|---|---|---|---|
| A1 | TicketPilot | AI 产品经理 | <https://xcs21.github.io/portfolio/works/ai-pm/ticketpilot/> | [案例说明](https://xcs21.github.io/portfolio/works/ai-pm/ticketpilot/case.html) |
| A2 | Req2Spec | AI 产品经理 | <https://xcs21.github.io/portfolio/works/ai-pm/req2spec/> | [案例说明](https://xcs21.github.io/portfolio/works/ai-pm/req2spec/case.html) |
| B1 | SPSS Copilot | 用户研究 / 市场调研 | <https://xcs21.github.io/portfolio/works/ux-research/spss-copilot/> | [案例说明](https://xcs21.github.io/portfolio/works/ux-research/spss-copilot/case.html) |
| B2 | VOC Insight | 用户研究 / 市场调研 | <https://xcs21.github.io/portfolio/works/ux-research/voicelens/> | [案例说明](https://xcs21.github.io/portfolio/works/ux-research/voicelens/case.html) |
| B3 | SurveyForge | 用户研究 / 市场调研 | <https://xcs21.github.io/portfolio/works/ux-research/surveyforge/> | [案例说明](https://xcs21.github.io/portfolio/works/ux-research/surveyforge/case.html) |
| C1 | MetricLens | 数据分析 / 数据产品 | <https://xcs21.github.io/portfolio/works/data/metriclens/> | [案例说明](https://xcs21.github.io/portfolio/works/data/metriclens/case.html) |
| C2 | ABLab | 数据分析 / 数据产品 | <https://xcs21.github.io/portfolio/works/data/ablab/> | [案例说明](https://xcs21.github.io/portfolio/works/data/ablab/case.html) |
| C3 | SQLens | 数据分析 / 数据产品 | <https://xcs21.github.io/portfolio/works/data/sqlens/> | [案例说明](https://xcs21.github.io/portfolio/works/data/sqlens/case.html) |
| D1 | GrowthLoop | AI 产品运营 / 增长运营 | <https://xcs21.github.io/portfolio/works/ops/growthloop/> | [案例说明](https://xcs21.github.io/portfolio/works/ops/growthloop/case.html) |
| D2 | ContentOS | AI 产品运营 / 增长运营 | <https://xcs21.github.io/portfolio/works/ops/contentos/> | [案例说明](https://xcs21.github.io/portfolio/works/ops/contentos/case.html) |
| E1 | CampaignCraft | 市场策划 / 品牌营销 | <https://xcs21.github.io/portfolio/works/marketing/campaigncraft/> | [案例说明](https://xcs21.github.io/portfolio/works/marketing/campaigncraft/case.html) |
| E2 | BrandPulse | 市场策划 / 品牌营销 | <https://xcs21.github.io/portfolio/works/marketing/brandpulse/> | [案例说明](https://xcs21.github.io/portfolio/works/marketing/brandpulse/case.html) |

线上版本由 GitHub Pages 托管（公开仓库 `xcs21/portfolio`）；`_build/`、`_archive/` 与根目录旧个人项目不进入公开仓库，招聘研究附件随站发布。

## 页面结构

| 页面 | 路径 | 内容 |
|---|---|---|
| 首页 | `index.html` | 深墨绿封面；3 件代表作大图；12 件全部作品；5 个方向；方法；数据来源逐件声明 |
| 方向页 ×5 | `roles/<role>/index.html` | 把 130+ 条招聘要求翻译成人话：最常被要求的 5 件事（占比 + 含义 + 对应作品）、本方向作品、招聘方原话、完整统计折叠区 |
| 在线工作台 ×12（项目独立入口） | `works/<role>/<project>/index.html`（`app.html` 为同一页面） | 打开即用；纯前端可交互工具，手机 / 电脑均可用；项目主链接直接进入工作台 |
| 案例说明 ×12 | `works/<role>/<project>/case.html` | 背景与问题 → 怎么做的 → 发现了什么 → 翻开看看 → 边界与说明 → 文件与源数据；从工作台顶部「案例说明」进入 |
| 招聘研究 | `research/<role>/{report.md,jds.json,analysis.json}` | 5 个方向、654 条真实招聘启事全文与统计（去重 247 家公司） |

设计语言：墨绿 `#1F3D33` / 象牙纸 `#F3F0E9` / 黄铜细线 `#AD8E5C`；字体：中文统一 MiSans（小米字体），英文与数字统一 Times New Roman（本地字体文件位于 `works/shared/fonts/`，`works/shared/fonts.css` 提供 @font-face，并已安装到本机 Windows 字体）。首页、方向页不依赖 JavaScript；案例页仅有图片放大与外部打开的小脚本。

## 12 件作品

| # | 作品 | 方向 | 一句话 | 核心数字 |
|---|---|---|---|---|
| A1 | TicketPilot | AI 产品经理 | 让 AI 先答，但不让它硬答 | 域内准确率 91.1%；域外召回 16.3% |
| A2 | Req2Spec | AI 产品经理 | 把一段口语需求，写成能评审、能验收的 PRD | 7 个拆解问题；12 项自检；3 份样例 PRD |
| B1 | SPSS Copilot | 用户研究 / 市场调研 | 让 AI 帮你跑 SPSS：一句中文需求，变成可复现的统计结果 | 312 份问卷；α 0.666–0.793；R² 0.432 |
| B2 | VOC Insight | 用户研究 / 市场调研 | 3.3 万条应用商店评论，先修哪一个问题？ | 33,752 条真实评论；崩溃与性能负面率 38.5% |
| B3 | SurveyForge | 用户研究 / 市场调研 | 不用装 SPSS，在浏览器里做完问卷统计 | 4 个视图；3,223 个 Excel 公式复核 |
| C1 | MetricLens | 数据分析 / 数据产品 | 销售额涨了 52%，利润为什么没跟上？ | 9,994 行真实订单；Furniture 2018 利润率 1.4% |
| C2 | ABLab | 数据分析 / 数据产品 | 转化率涨了 7%，为什么结论是「先别全量」？ | 支付转化 +7.1%（p=0.0277）；加载 +18.3ms（p<0.001） |
| C3 | SQLens | 数据分析 / 数据产品 | 用 24 条 SQL，把 9.9 万单电商拆开看 | 24 条 SQL 实跑 99,441 单；GMV 1,541.98 万；晚到差评率 54.0% vs 9.2%；复购 3.0% |
| D1 | GrowthLoop | AI 产品运营 / 增长运营 | 6,000 名用户里，谁在真正赚钱？ | 次周留存 40.2%；13.9% 核心用户贡献 68.4% 付费 |
| D2 | ContentOS | AI 产品运营 / 增长运营 | 曝光最多的渠道，不一定带来最多注册 | 26 条已发布内容；公众号 33.1 vs 抖音 3.5（每万次曝光注册） |
| E1 | CampaignCraft | 市场策划 / 品牌营销 | 500 万预算，怎么把春天装进这一口里 | 预计首购 92,727；成交 1,188 万元；ROAS 2.38 |
| E2 | BrandPulse | 市场策划 / 品牌营销 | 声量涨了，不代表品牌赢了 | SOV 32.2%；W6 57.3% → W12 19.0%；03-09 负面率 26.2% |

每件作品的文字说明在 `_build/showcase_cases.py`，方向页文案在 `_build/showcase_roles.py`。

## 数据：真实与合成，逐件写清

**真实开源数据（4 件）**

- **A1 TicketPilot — CLINC150**（<https://github.com/clinc/oos-eval>）：150 类意图 + 域外；训练 15,100 条、测试 5,500 条（4,500 域内 + 1,000 域外）；本机 TF-IDF + 线性 SVM 训练评测：域内准确率 91.07%、整体 77.47%、域外召回 16.3%、域外精确率 92.61%、Macro-F1 0.8345。
- **B2 VOC Insight — Google Play Store User Reviews**（<https://github.com/Shubhi550/The-Android-App-Market-on-Google-Play>）：原始 64,295 条 → 清洗 33,752 条（862 个应用条目）；主题为关键词规则编码（约 55% 可归入主题）。
- **C1 MetricLens — Sample Superstore**（<https://github.com/leonism/sample-superstore>）：原始 10,800 行 → 去重 9,994 行，2015-01 → 2018-12，48 个月，5,009 个订单。
- **C3 SQLens — Olist Brazilian E-Commerce Public Dataset**（Kaggle，CC BY-NC-SA 4.0）：99,441 笔订单（已完成 96,478 笔，2016-09-15 → 2018-08-29），110,197 条已完成订单明细，7 张原始表 + 2 个视图；24 条 SQLite 查询全部在完整库实跑；浏览器端另内嵌 8,000 单试跑库用于自由练习。

**合成数据（7 件，固定随机种子，页面 / 报告 / 表格均明确标注）**

- **B1 SPSS Copilot / B3 SurveyForge**：同一份 312 份问卷（5 个维度、13 道题、0 缺失）；统计为真实计算；SPSS 扩展包按 IBM 规范编写，本机没有 IBM SPSS，未在 SPSS 内实机执行；离线命令行与扩展包共用同一规则引擎并已运行验证。
- **C2 ABLab**：EXP-046，14 天 × 2 组 × 新老客，41,870 次会话；z 检验、置信区间、Welch t、SRM、偷看模拟为真实计算，Python 脚本、Excel 与报告三方一致。
- **D1 GrowthLoop / D2 ContentOS**：虚构 AI 笔记 App「记灵」，6,000 名用户 × 12 周；38 条内容（26 条已发布）× 5 个渠道。
- **E1 CampaignCraft / E2 BrandPulse**：虚构茶饮品牌「山野茶饮」与春季限定「青岚龙井」；E2 为 84 天 × 5 个品牌、205,057 条提及（自品牌 66,062 条）。

**方法演练（1 件）**

- **A2 Req2Spec**：三份样例 PRD 的业务背景为虚构演练；RICE 数值用于展示排序；需求拆解在浏览器本地完成，输入不上传。

## Excel 工作簿：统一的「摘要」逻辑

12 个工作簿的第一个工作表统一为「摘要」，三段式、纯表格（不再使用并排合并的 KPI 方块）：

1. **一、核心结论**：序号 ｜ 一句话结论 ｜ 关键数字 ｜ 证据与口径（每本 4–6 条）
2. **二、工作表怎么读（按分析顺序）**：序号 ｜ 工作表 ｜ 内容 ｜ 读法 / 逻辑
3. **三、数据与说明**：数据来源、合成声明与使用边界

之后的明细工作表保持「原始数据 → 计算（公式）→ 结论」的顺序，公式使用 SUM / AVERAGE / STDEV / VAR / CORREL / TTEST / COUNTIF / SUMIFS / SUMPRODUCT 等，经 LibreOffice 重算并校验：12 个工作簿全部通过（合计 10,162 个公式，其中 SQLens 2,270 个；0 公式错误、0 缓存缺失）。生成脚本：`_build/clean_xlsx.py`；各工作簿的原生成脚本在 `_build/build_*.py`。

## 2026-12-21 第二轮修正（按反馈）

- **字体统一（全部交付物）**：全站（首页 / 方向页 / 案例页）、11 个在线演示（含 ECharts 画布文字）、全部报告 PDF / 汇报 PPTX+PDF / Word 文档、全部图表 PNG 与 12 个 Excel 工作簿，统一为「中文 MiSans + 英文/数字 Times New Roman」；字体文件自带在 `works/shared/fonts/`（离线可用）并已安装到本机；PDF 内嵌 MiSans + TimesNewRoman，Word 采用 Times New Roman（西文）+ MiSans（东亚）。工具链 `reportkit / docxkit / deckkit / chartkit` 已全部切换并重新生成 12 套报告与汇报。
- **SPSS Copilot 重做**（`works/ux-research/spss-copilot/app.html`）：干净工作台；数据视图可翻页查看全部 **312 份 × 27 个变量**（8,424 个数据格，全部居中）；左侧输入一句中文 → 识别 10 类分析意图 → 生成可粘贴到 SPSS 的 `.sps` → 浏览器现场用 312 行数据计算并输出 SPSS 风格结果。内置 **56 条不同说法的语法自检（56/56 通过）**；α、t、R²、KMO、Bartlett、χ²、F 与 Python 复算逐项一致（页内可见）。
- **TicketPilot 重做**（`works/ai-pm/ticketpilot/app.html`）：全文改为平实中文（「范围外问题」不再用 OOS 缩写）；用同配方模型对真实 CLINC150 测试集重新生成 **370 条可逐条浏览的真实样例**（9 个常用意图 × 30 条 + 100 条范围外），可按答对 / 答错 / 范围外被硬答筛选，并带 16 条错例、门槛曲线、PRD 与六步处理流程。
- **图表逐页检查并修复**：MetricLens 的「月度销售额与利润率」双轴图（图例与轴名重叠、平滑曲线过冲）与「瀑布图 · 从基期到目标期的变化拆解」（改为完整 5 柱 + 基期/目标标签，支持正负变化且不再截断）；GrowthLoop 的「激活率与次周留存」（W12 未观测不再画成 0）与「分层规模与付费贡献」（双坐标轴错位）；ContentOS 数据复盘 3 张图（轴名与图例重叠、气泡标签截断）；VoiceLens 主题气泡（标签只标注重点主题，其余悬停查看）；BrandPulse 话题地图标签与周度份额趋势（补全 12 周、只标注 W6 上市周与 W12）。其余 10 个配置与页面（ABLab、SurveyForge、CampaignCraft 等）已逐 tab 截图核查，无重叠/截断。
- **图表基础组件修复**：`chartkit.scatter` 改为按最大气泡归一化面积 + 标签贪心避让（修复 BrandPulse 话题地图、VoiceLens 主题地图、MetricLens 子品类矩阵气泡重叠）；`grouped_bar` 图例移到坐标区上方并留出数值标签空间（修复 GrowthLoop 改版评估图等）；`bar` 自动留顶部空间。全部报告 / 汇报重新生成后，`report_pages` 与 `previews/deck-*.png` 均为新字体与新图表。
- **表格与数值居中**：全站数值列、在线演示数据表、SPSS 数据视图 / 输出表、Excel 摘要表数值统一居中。
- **其他 9 个在线演示顶部介绍**改为平实中文（一句话说明这是什么、能做什么）。

## 2026-12-21 第六轮修正（场景与需求前置）

- 用户反馈打开工作台直接看到数据和工具「很突兀」；12 个在线工作台的最前面统一加「场景与需求」区块：左侧是具体业务场景与要回答的问题（H1 + 2–3 句背景），右侧是三条需求（业务处境 / 要回答 / 要落地）、「从这里开始」操作提示与「完整案例说明 →」。
- 原 KPI、图表、筛选、SQL 编辑器和数据表全部下移到场景区块之后；SPSS Copilot 原先没有介绍区，这次补上完整场景；TicketPilot、Req2Spec 等替换原来的标题说明区。
- 同步刷新 12 个项目的 `previews/app.png`（首页与案例页预览），并重新打包 12 个 ZIP；`index.html` 与 `app.html` 保持同一工作台内容。
- 本地 `verify_site.py` 84 项通过（含 12 个工作台桌面/手机两档 0 横向溢出）；场景卡在 1440px 与 390px 下逐张截图检查通过。

## 2026-12-21 第五轮修正（公网链接直达工作台）

- 每个项目的独立链接（`works/<role>/<project>/`）现在**直接打开在线工作台**：`index.html` 即工作台，无需再经过案例页中转；`app.html` 保留为同一工作台副本。
- 原案例说明页移至同目录 `case.html`，在工作台顶部导航点「案例说明」即可查看背景、发现、边界与文件；首页与方向页的卡片全部直达工作台。
- 线上复核（Playwright，桌面 1440px + 手机 390px）：首页、5 个方向页、12 个工作台入口、12 个案例说明页共 44 项全部通过；SQLens 工作台在线 SQL 在手机与电脑均实测返回 8 行；`verify_site.py` 本地 42 页 × 2 视口 = 84 项通过。

## 2026-12-21 第三、四轮修正（按反馈）

- **新增 C3 SQLens（独立 SQL 项目）**：基于 Olist 巴西电商 99,441 笔真实订单（已完成 96,478 笔），24 条 SQLite 查询覆盖 5 类语法（基础聚合 / 多表连接 / CTE / 窗口函数 / 递归 CTE），每条含业务问题、SQL、结果与业务判断；交付 17 页分析报告（PDF / Word）、12 页汇报（PPTX / PDF）、11 个工作表 Excel 模型（2,270 个公式，含 11 项复算校验全部通过）、24 条 SQL 文件、运行结果与完整 98 MB SQLite 库。在线工作台 `works/data/sqlens/app.html` 三视图：查询库（24 条完整库结果 + ECharts 图）、SQL 自由查询（浏览器内 sql.js 对 8,000 单试跑库实时运行）、数据与口径。
- **文案清理（去过程性 / 模板式废话）**：SPSS 页提示改为「识别分析意图 → 匹配变量 → 生成 SPSS 语法 → 分析数据 → 整理汇报数据结果」；TicketPilot、Req2Spec、ContentOS 等去掉「演示引擎 / 不调用外部模型 / 前端模板引擎 / 提示：这里只是…」等说明，改为平实的一句话；全站「在线演示」统一为「在线工作台」，「合成演示数据」统一为「合成数据」。
- **图表再修复与全量扫描**：MetricLens「分品类利润率趋势」重排三线标签（2016：20.6 / 18.3；2017：19.1 / 17.6；2018：18.7 / 16.1 均不重叠）、「分地区销售额」去掉 y 轴名并修正图例位置、「17 个子品类规模 vs 增速」气泡图改为逐点标签方位 + 固定 x 轴上限（Copiers / Machines / 储位集群不再裁切或重叠）；SQLens 所有 ECharts 图与 8 张 matplotlib 图逐张核对；对 11 个在线工作台共 41 个图表画布逐页截图检查，无报错、无页面横向溢出。
- **细节核对**：SQLens 修正 Olist 数据坑（评价 547 单多条 → 按订单取最新一条；8 笔缺签收时间不纳入延迟率；同窗口同比只比 1–8 月；9,803 单多行先汇总到订单级；同日拆单从复购间隔中单列；帕累托临界点 45,605 人 / 48.85%）；MetricLens 图表数字与正文逐项对齐；全站页面、文件链接、字体、公式与 ZIP 重新校验。

## 工具链（`_build/`）

- `showcase_roles.py`、`showcase_cases.py`：方向页与 12 个案例页的全部文案（平实中文）。
- `gen_showcase.py`：生成首页、5 个方向页与 12 个案例说明页（`case.html`）；项目入口 `index.html` 直接是在线工作台（`app.html` 为同一页面），案例说明从工作台顶部「案例说明」进入；`gen_showcase_readmes.py` 同步各作品目录的 `README.md`。
- `clean_xlsx.py`：重建 11 个工作簿的「摘要」工作表并跑重算校验、生成预览图（`previews/xlsx-01.png`）；C3 SQLens 的 Excel 由 `build_sqlens_xlsx.py` 直接生成「摘要」三段式。
- `verify_site.py`：Playwright + 本机 Chrome 全站校验（42 个页面 × 桌面 1440px / 手机 390px = 84 项）：JS 错误、横向溢出、全部本地链接是否存在。
- `build_sqlens_core.py` / `build_sqlens_docs.py` / `build_sqlens_xlsx.py` / `sqlens_queries.py`：C3 SQLens 的 24 条查询、报告、汇报与 Excel 生成。
- 其余 `build_*.py`、`deckkit.py`、`reportkit.py`、`docxkit.py`、`chartkit.py`、`kit.py` 用于生成各作品的报告（PDF / Word）、汇报（PPTX / PDF）、图表与校验；`works/shared/showcase.css` 为展示版样式。

## 目录

```
作品集/
├─ index.html                     # 首页（作品集 · 展示版）
├─ roles/<role>/index.html        # 5 个方向页
├─ works/<role>/<project>/
│    ├─ index.html                # 在线工作台（项目独立入口）
│    ├─ app.html                  # 同一工作台副本
│    ├─ case.html                 # 案例说明（从工作台顶部进入）
│    ├─ README.md                 # 与案例页一致的文字版
│    ├─ deliverables/             # 报告 / 汇报 / Excel / 整套 ZIP
│    ├─ previews/ report_pages/ charts/ …  # 页面与案例页用图
│    └─ data/ syntax/ sql/ analysis/ creative/ spss-extension/ …
├─ research/<role>/               # 654 条招聘启事与分析（report.md / jds.json / analysis.json）
├─ works/shared/showcase.css      # 展示版样式
├─ _build/                        # 生成与校验脚本、数据、测试截图
├─ _archive/personal-portfolio/   # 旧版个人作品集（已归档）
└─ ai-pm-portfolio/ rag-eval-workbench/ jobradar/ biolink-ops/ biomarket-research/ bioagent-workflow/  # 旧个人项目归档
```

## 验证

- `python _build/verify_site.py`：42 个页面（首页 + 5 个方向页 + 12 个工作台入口 + 12 个 app.html + 12 个案例说明页）× 1440px / 390px 两档 = 84 项，0 JS 错误、0 资源加载失败、0 横向溢出、0 死链（2026-12-21 复核通过）。
- 12 个 Excel 工作簿 verify 全部 pass（合计 10,162 个公式，0 错误；SQLens 2,270 个公式，11 项复算校验全部「通过」）；SQLens 的 PDF / DOCX / PPTX 字体核验为 MiSans + Times New Roman；SQLens 工作台在桌面 / 手机端 0 报错、0 横向溢出，在线试跑库 8,000 单可实时执行。
- 11 个旧工作簿由 `python _build/clean_xlsx.py` 重建并校验；C3 SQLens 由 `_build/build_sqlens_xlsx.py` 生成后跑 LibreOffice 重算与 verify。
- 目检截图：首页（桌面 / 手机）、方向页（AI 产品 / 用户研究 / 数据 / 运营 / 市场）、案例页（含 C3 SQLens）、11 个在线工作台共 41 个图表画布逐张截图、SQLens 17 页报告、12 页汇报、Excel 摘要预览。

## 旧版说明与局限

- 旧版个人向材料（v1 岗位作品库、更早的个人作品集）已归档于 `_archive/personal-portfolio/`，根目录旧个人项目目录仅保留归档，不在展示页中出现。
- 招聘样本来自单一招聘平台 2026-12 的实习 / 校招岗位，共 654 条（去重 247 家公司），不代表全市场；关键词规则打标可能存在误判。
- 合成数据不构成真实业绩或投放承诺；改版前后留存对比属相关而非严格因果；E1 的渠道参数与 KPI 目标未经真实投放校准。
- 页面已在 Chrome 桌面与手机视口验证；未做其他浏览器兼容性测试。在线工作台（app.html）统一采用墨绿 / 象牙纸 / 黄铜外观与字体，案例页以同一套展示语言呈现。
