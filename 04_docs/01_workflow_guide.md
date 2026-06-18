# 研究模板使用指南

---

## 1. 项目结构

```
research_template/
│
├── 00_manuscript/           # 📝 论文写作（Quarto 模板）
├── 01_data/                 # 📊 数据
│   ├── raw/                 #   原始数据
│   └── processed/           #   清洗后数据
│
├── 02_scripts/              # 💻 分析脚本
│   ├── 00_setup/            #   环境配置
│   ├── 01_data_prep/        #   数据准备
│   ├── 02_analysis/         #   核心分析（11 种方法）
│   ├── 03_advanced/         #   进阶分析
│   ├── 04_visualization/    #   可视化
│   └── _utils/              #   工具函数
│
├── 03_results/              # 📈 结果输出
├── 04_docs/                 # 📖 文档
├── 05_tools/                # 🛠 辅助工具
├── .gitignore
└── README.md
```

---

## 2. 分析流水线

按编号顺序运行：

```
00_setup/
  ├── 00_install_packages.R    安装依赖包（首次运行）
  └── 01_theme_config.R        统一图表主题

01_data_prep/
  ├── 01_load_and_merge.R      加载数据 + Value2NA
  ├── 02_clean_and_derive.R    清洗 + 派生变量
  └── 03_descriptive.R         Table 1 描述性统计

02_analysis/  ← 核心分析（11 种方法，按需选择）
  ├── 01_regression.R          线性 / 逻辑回归
  ├── 02_survival.R            生存分析（KM + Cox）
  ├── 03_mediation.R           中介分析
  ├── 04_subgroup.R            分层 / 交互分析
  ├── 05_sensitivity.R         敏感性分析
  ├── 06_dose_response.R       剂量反应（RCS）           🆕
  ├── 07_longitudinal.R        纵向混合模型（LMM）       🆕
  ├── 08_clustering.R          聚类分析（k-means + LCA）  🆕
  ├── 09_causal_ps.R           因果推断（PSM + IPTW）     🆕
  ├── 10_cca.R                 典型相关分析（CCA）        🆕
  └── 11_sem.R                 结构方程模型（SEM）        🆕

03_advanced/
  ├── 01_machine_learning.R    机器学习
  └── 02_pca_factor.R          PCA / 因子分析

04_visualization/
  ├── 01_basic_plots.R         基础可视化
  └── 02_forest_plot.R         森林图
```

---

## 3. 分析方法速查手册

每条方法按统一格式组织：**场景 → 案例 → 核心步骤 → 输出**

---

### 01_regression.R — 线性 / 逻辑回归

**适用场景：** 任何研究的基础分析。检验暴露 X 与结局 Y 之间的关联。

**案例：** 膳食模式（X）与 BMI（Y_cont）的关联，调整年龄、性别（covariates）

```
暴露: 健康饮食评分 HDS（连续）
结局: BMI（连续）
协变量: age + sex + smoking + income

→ 模型: linear regression
→ 输出: β (95% CI), P-value
→ 解读: HDS 每增加 1 SD，BMI 降低 β 个单位
```

**核心步骤：**
```r
# 修改顶部 CONFIG 区域的变量名
x_vars <- c("exposure1", "exposure2")
y_continuous <- c("outcome_cont1", "outcome_cont2")
y_binary <- c("outcome_bin1")
covariates <- c("age", "sex")
```

**输出：** `03_results/tables/regression_linear.csv` / `regression_logistic.csv`

---

### 02_survival.R — 生存分析

**适用场景：** 追踪时间到事件发生的数据。如死亡、发病、出院。

**案例：** 吸烟（X）与全因死亡风险

```
暴露: smoking_status（二分类）
时间: survival_years（随访年数）
事件: death（0/1）
协变量: age + sex + bmi

→ 模型1: Kaplan-Meier 曲线 + log-rank 检验
→ 模型2: Cox 比例风险模型
→ 输出: HR (95% CI), KM 曲线图
→ 解读: 吸烟组死亡风险是对照组的 HR 倍
```

**何时用：** 有随访时间和事件状态的数据 → 用 Cox

---

### 03_mediation.R — 中介分析

**适用场景：** 研究 X → M → Y 的间接路径。X 通过什么机制影响 Y？

**案例：** 膳食模式 → 炎症指标 → 脑体积

```
X (暴露): diet_score
M (中介): CRP（炎症标志物）
Y (结局): brain_volume
协变量: age + sex

→ 路径 a: diet → CRP
→ 路径 b: CRP → brain_volume（控制 diet）
→ 路径 c': diet → brain_volume（直接效应）
→ 间接效应 = a × b
→ 是否显著？Bootstrap 置信区间不包含 0
```

**输出：** `mediation_mediate.csv`（ACME/ADE/Total Effect）

---

### 04_subgroup.R — 分层 / 交互分析

**适用场景：** 效应在不同人群中是否不同？

**案例：** 膳食模式的健康效应是否受性别影响？

```
X: diet_score
Y: BMI
分层变量: sex（男/女）, age_group（<50/50-69/≥70）
交互检验: diet_score × sex 的交互项 P 值
分层分析: 分别在男/女中估计效应量
```

**何时用：** 想知道"对谁更有效/更有害" → 点估计 + 交互 P 值

---

### 05_sensitivity.R — 敏感性分析

**适用场景：** 检验结论是否稳健。

**案例：** 膳食-BMI 关联在不同分析条件下是否一致

```
比较条件：
  完整病例分析  vs  多重插补（MI）
  最小调整模型  vs  完全调整模型
  效应量是否稳定？方向是否一致？
```

**输出：** `sensitivity_models.csv`（多模型效应量对比表）

---

### 06_dose_response.R — 剂量反应分析（RCS） 🆕

**适用场景：** 暴露与结局的关系可能是非线性的。例如：J 型、U 型、L 型。

**案例：** BMI 与全因死亡风险的剂量反应关系

```
暴露: bmi（连续, 15~50）
结局: mortality（时间-事件）
RCS 结点: 3 个（25th, 50th, 75th 百分位数）
参考值: BMI = 22（中位数）

→ 非线性检验 P < 0.05 → 关系是非线性的
→ RCS 曲线图：横轴=BMI，纵轴=HR，带 95% CI

解读（示例）：
  BMI < 22: HR 缓慢下降（保护）
  BMI 22-30: HR 平稳
  BMI > 30: HR 急剧上升（风险）
  → 不是线性关系！BMI 过瘦和过胖都有风险
```

**何时用：** 暴露是连续变量，怀疑非线性关系 → UKB 营养/环境论文必备

**输出：** `figures/dose_response_rcs.pdf`（RCS 曲线图）

---

### 07_longitudinal.R — 纵向混合模型（LMM） 🆕

**适用场景：** 重复测量数据（每个参与者多次随访）。ABCD 4 个波次必用。

**案例（ABCD）：** 认知发展轨迹的性别差异

```
数据：wave 1~4，年龄 9~13 岁
Y: cognitive_score（认知得分，连续）
时间: visit_year（0/2/4 年）
分组: sex（男/女）
随机效应: 随机截距 + 随机斜率（每人一个变化轨迹）
交互: 时间 × 性别 → 发展速度是否不同？

→ 模型: lmer(score ~ visit_year * sex + (1 + visit_year | id))
→ 输出: 固定效应（时间趋势、性别差异、交互）
→ 轨迹图: 男女两组随年龄的变化曲线
```

**案例（UKB）：** BMI 随时间变化，饮食分组

```
数据：基线 + 首次随访 + 影像访视
Y: BMI
时间: visit_years
分组: diet_quality（高/低）
```

**何时用：** 每个人有多次测量 → 必须用 LMM 处理相关性和个体差异

**输出：** `figures/longitudinal_trajectory.pdf`

---

### 08_clustering.R — 聚类分析（k-means + LCA） 🆕

**适用场景：** 无监督发现人群亚型。不知道分组但有模式。

**案例 1（k-means）：** 基于慢性病共病模式识别亚型

```
变量: diabetes, hypertension, heart_disease, stroke, cancer（0/1）
方法: k-means（标准化后聚类）
确定 k: 肘部法 + 轮廓系数
结果: 3 个亚型
  - Cluster 1（健康型）：无慢性病
  - Cluster 2（代谢型）：糖尿病 + 高血压
  - Cluster 3（心血管型）：心脏病 + 中风
→ 每个聚类的特征画像 → 命名亚型
```

**案例 2（LCA）：** 饮食模式分类

```
变量: 各类食物摄入频率（二分类：吃/不吃）
方法: 潜在类别分析（poLCA）
→ BIC/AIC 选择最优类别数
→ 每个类别的食物选择概率
```

**何时用：** 不知道分组但想找到天然的人群分类 → 探索性分析第一步

**输出：** `tables/cluster_profiles.csv`、`figures/clustering_kmeans.pdf`

---

### 09_causal_ps.R — 因果推断（PSM + IPTW） 🆕

**适用场景：** 观察性研究中估计因果效应。无法做 RCT，但想减少混杂。

**案例（PSM）：** 高 BMI 是否增加糖尿病风险？

```
暴露: bmi_cat（≥30 = 高BMI, <30 = 正常）
结局: diabetes（0/1）
协变量: age + sex + smoking + income + education

→ 步骤1: 倾向性评分建模（logistic）
→ 步骤2: 1:1 最近邻匹配（卡钳 0.2）
→ 步骤3: 检查匹配后均衡性（SMD < 0.1）
→ 步骤4: 匹配样本中比较结局

结果:
  匹配前：OR = 2.5 (2.3-2.7) ← 混杂未控制
  匹配后：OR = 1.6 (1.3-1.9) ← 因果效应估计
```

**案例（IPTW）：** 健康饮食对心血管事件的影响

```
暴露: diet_quality（健康/不健康）
方法: 逆概率加权（稳定权重）
检查: 加权后协变量是否均衡（love.plot）
估计: 加权 logistic 回归 → OR
```

**何时用：** 暴露是二分类，想回答"如果...会怎样"的因果问题

**输出：** `figures/psm_balance.pdf`（均衡性图）、`figures/iptw_balance.pdf`

---

### 10_cca.R — 典型相关分析（CCA） 🆕

**适用场景：** 两组多变量之间的整体关联。脑-行为关联的核心方法。

**案例：** 脑影像指标与认知表现的共享维度

```
X 组（脑）：多个脑区皮质厚度 + 灰质体积 + 白质体积
Y 组（认知）：认知得分 + 记忆得分 + 执行功能得分

→ CCA 找出 X 和 Y 之间最强的线性组合
→ 第一典型变量（CV1）解释 X-Y 最大关联
→ 载荷图：哪些脑区与哪些认知测试最相关

结果:
  CV1: r = 0.45, P < 0.001
  载荷：总体脑体积 + 执行功能贡献最大
  → "脑-认知"共享维度 = 总体脑健康
```

**何时用：** 有两组变量（如多个脑区 vs 多个行为指标），想找出它们的整体共享模式

**正则化 CCA：** 变量多于样本时用（`RCCA`）

**输出：** `figures/cca_loadings.pdf`（载荷图）

---

### 11_sem.R — 结构方程模型（SEM） 🆕

**适用场景：** 复杂路径关系、潜在变量、纵向双向因果。

**案例 1（路径分析）：** 生活方式 → BMI → 脑体积 → 认知

```
模型:
  diet → bmi （路径 a）
  bmi → brain_vol （路径 b）
  brain_vol → cognition （路径 c）
  diet → cognition （直接效应 d）

间接效应: a × b × c（饮食通过"BMI→脑"影响认知）
总效应: 间接 + 直接

模型拟合:
  CFI > 0.95, RMSEA < 0.06 → 模型拟合良好
```

**案例 2（CFA）：** 构建"社会经济地位"潜变量

```
SES =~ income + education + occupation
  → 用三个观测指标估计潜在 SES
  → 后续分析中 SES 作为协变量
```

**案例 3（CLPM 交叉滞后）：** ABCD 纵向双向因果

```
脑_w1 → 脑_w2（自回归，稳定性）
认知_w1 → 认知_w2（自回归，稳定性）
脑_w1 → 认知_w2（脑→认知因果）
认知_w1 → 脑_w2（认知→脑因果）
```

**何时用：**
- **路径分析：** 有明确的理论路径（DAG）
- **CFA：** 有量表/问卷需要验证结构效度
- **CLPM：** ABCD 等纵向数据，检验双向因果关系

**输出：** `figures/sem_path_diagram.pdf`（路径图）

---

## 4. 方法选择速查表

| 研究问题 | 推荐方法 |
|---------|---------|
| X 是否与 Y 相关？ | 01_regression |
| X 与 Y 是非线性关系吗？ | 06_dose_response (RCS) |
| X 对 Y 的效应随时间如何？ | 07_longitudinal (LMM) |
| X → Y 的机制是什么（中介）？ | 03_mediation |
| 效应在不同人群中不同吗？ | 04_subgroup |
| X 是否导致 Y（因果）？ | 09_causal_ps (PSM/IPTW) |
| 哪些人群模式自然存在？ | 08_clustering |
| 脑影像与行为整体关联？ | 10_cca |
| 多条路径的关系验证？ | 11_sem |
| X 影响生存时间？ | 02_survival |
| 结论是否稳健？ | 05_sensitivity |

---

## 5. 图表格式配置

**统一引用 `01_theme_config.R`**，所有图自动适配目标期刊。

### 切换期刊

```r
# 在分析脚本开头
source("02_scripts/00_setup/01_theme_config.R")

# 默认 Nature 格式，切换只需一行：
set_journal("science")   # Science 配色 + 列宽
set_journal("jama")      # JAMA 配色 + 列宽
set_journal("lancet")    # Lancet 配色 + 列宽
```

### 调整字号

编辑 `02_scripts/_utils/plot_config.R` 顶部三行：

```r
BASE_SIZE <- 7        # Nature/Science (规范 5-7pt)
# BASE_SIZE <- 8     # Lancet 投稿时 (规范 7-9pt)
# BASE_SIZE <- 9     # JAMA 投稿时 (规范 8-10pt)
```

### 保存图表

所有脚本统一用 `save_fig()` 替代 `ggsave()`：

```r
save_fig(p, "03_results/figures/fig1.pdf")               # 单栏
save_fig(p, "03_results/figures/fig1.pdf", width="double") # 双栏
save_fig(p, "figure.pdf", aspect=1)                       # 正方形
```

自动输出 PDF、嵌入字体、大小匹配期刊列宽。

---

## 6. 首次使用步骤

```bash
# 1. 复制模板
cp -r research_template/ my_project/

# 2. 放入数据到 01_data/raw/

# 3. 安装依赖包（仅首次）
Rscript 02_scripts/00_setup/00_install_packages.R

# 4. 修改每个脚本顶部的变量名配置

# 5. 按编号依次运行
#    01_data_prep/ → 02_analysis/ → 04_visualization/

# 6. 写论文
#    打开 00_manuscript/ → Visual 编辑 → Render
```
