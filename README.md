# 📊 医学研究分析模板

> 基于 Quarto + R 的完整研究模板，覆盖 **数据→分析→论文** 全流程。
>
> 适用于 ABCD / UK Biobank 等公共数据库的医学研究。

---

## 🚀 快速开始

### 环境要求

| 工具                                   | 说明                             |
| -------------------------------------- | -------------------------------- |
| **Positron** / **RStudio** | 推荐 Positron（内置 Quarto + R） |
| **R** ≥ 4.4                     | 数据分析                         |
| **Quarto**                       | 论文撰写与渲染                   |

### 三步开始你的研究

```
① 复制模板 → ② 放入数据 + 改脚本 → ③ 按流水线运行 → ④ 写论文
```

---

## 📁 项目结构速览

| 目录               | 内容                                                           |
| ------------------ | -------------------------------------------------------------- |
| `00_manuscript/` | **论文写作** — Quarto 模板，Visual 编辑，一键 Render    |
| `01_data/`       | **数据** — raw/（原始）、processed/（清洗后）、变量描述 |
| `02_scripts/`    | **分析脚本** — 按编号流水线组织                         |
| `03_results/`    | **输出** — 表格、图片、报告                             |
| `04_docs/`       | **文档** — 使用指南                                     |
| `05_tools/`      | **工具** — 修改痕迹查看、拼图工具                       |

---

## 🔬 分析能力一览

| 分析类型                   | 位置                  | 说明                       |
| -------------------------- | --------------------- | -------------------------- |
| 数据清洗 + Value2NA        | `01_data_prep/`     | 加载、缺失值处理、派生变量 |
| 描述性统计 + Table 1       | `01_data_prep/`     | 分组描述 + SMD             |
| **线性/逻辑回归**    | `02_analysis/`      | 多暴露×多结局循环建模     |
| **生存分析** 🆕      | `02_analysis/`      | Kaplan-Meier + Cox 回归    |
| **中介分析**         | `02_analysis/`      | mediation 包 + lavaan SEM  |
| **分层/交互分析** 🆕 | `02_analysis/`      | 交互检验 + 亚组结果        |
| **敏感性分析** 🆕    | `02_analysis/`      | 多重插补 + 模型变换        |
| **机器学习**         | `03_advanced/`      | GLM / RF / XGBoost 对比    |
| **PCA/因子分析** 🆕  | `03_advanced/`      | 降维 + 可视化              |
| **可视化**           | `04_visualization/` | 分布图、箱线图、森林图     |

---

## 📖 详细指南

见 [`04_docs/01_workflow_guide.md`](04_docs/01_workflow_guide.md)

---

## 🖊 论文写作

见 [`00_manuscript/README.md`](00_manuscript/README.md)

要点：

- 在 Positron 中打开 `.qmd` → 点 **Visual** → 像 Word 一样编辑
- 点 **Render** 生成 DOCX / HTML / PDF
- 导出 DOCX 后导师可用 Word 修订模式批改
- `review_diff.py` 可查看 Git 修改痕迹（绿色=新增，红色=删除）

---

## 🤝 协作流程

```
导师改 .qmd → git commit → git push
                ↓
学生看修改：Positron Source Control / GitHub / review_diff.py
```

---

## 📄 许可证

CC BY 4.0 International
