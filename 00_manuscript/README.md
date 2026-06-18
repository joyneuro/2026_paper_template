# 📄 Quarto 论文写作模板 2026.6.17

> 面向 **ABCD**（青少年脑认知发育研究）和 **UK Biobank**（英国生物银行）数据的 SCI 期刊论文模板。
>
> 基于 Quarto manuscript，支持 **HTML / DOCX / PDF**三种输出格式。
> 学生用 Positron **可视化编辑**，导师直接改 `.qmd`，Git 自动记录修改痕迹。

---

## 📂 项目结构

```
0_manuscript_template/
├── _quarto.yml              # 全局配置（输出格式、引用样式）
├── index.qmd                # 主入口（标题、作者列表、章节组装）
├── authors.yml              # 作者信息数据库
├── references.bib           # 参考文献库（BibTeX）
├── format_table.R           # 三线表格式化（R）
├── ref.docx                 # Word 输出样式参考
│
├── 0_abstract.qmd           # 摘要
├── 1_introduction.qmd       # 引言
├── 2_methods.qmd            # 方法
├── 3_results.qmd            # 结果
├── 4_discussion.qmd         # 讨论
├── 5_conclusion.qmd         # 结论
├── 6_acknowledgments.qmd    # 致谢
│
├── figures/                 # 图片文件夹
├── tables/                  # 表格文件夹
│   ├── table1.md            # 表1：基线特征
│   ├── table2.md            # 表2：主分析结果
│   └── table3.md            # 表3：分层/亚组分析
│
├── .vscode/settings.json    # Positron 自动配置
├── .gitattributes           # Git diff 优化
├── review_diff.py           # 🆕 修改痕迹 → HTML 报告
├── .gitignore
└── README.md
```

---

## 🐙 GitHub 协作流程（零 Git 基础版）

### 导师操作（建仓库 + 加权限）

```
① GitHub 新建私有仓库 → ② 推送模板 → ③ 添加学生为协作者
```

| 步骤                  | 操作                                                                                                         |
| --------------------- | ------------------------------------------------------------------------------------------------------------ |
| **1. 建仓库**   | GitHub → 绿色**New repository** → 填名称 → **Private** → Create                              |
| **2. 推送模板** | 打开终端，按 GitHub 提示的 `git remote add origin ...` 和 `git push -u origin main` 推送                 |
| **3. 加学生**   | 仓库页面 →**Settings** → **Collaborators** → **Add people** → 输入学生的 GitHub 用户名 |

> 🔑 **学生需要提前注册 GitHub 账号**，并把用户名告诉你。

### 学生操作（四步上手，不用记命令）

学生只需要做一次下面的操作，之后写论文就像用 Word 一样：

```
① 装 GitHub Desktop  ──→  ② Clone 仓库  ──→  ③ 在 Positron 打开  ──→  ④ 开始写论文
```

#### 第 1 步：安装 GitHub Desktop

- 下载 https://desktop.github.com/ → 安装 → 用 GitHub 账号登录
- ⏱ 5 分钟，全程下一步

#### 第 2 步：Clone 仓库到本地

- GitHub Desktop → 左上角 **File → Clone repository**
- 选择导师建的仓库 → 选择保存位置（比如 `D:\papers\`）→ **Clone**

#### 第 3 步：在 Positron 中打开

- 打开 Positron
- **File → Open Folder** → 选择刚才 Clone 下来的文件夹
- 左侧文件列表中出现 `0_abstract.qmd` ~ `6_acknowledgments.qmd` 等文件

#### 第 4 步：写论文 + 提交（日常循环）

```mermaid
flowchart LR
    A[Visual 模式写论文] --> B[Render 预览]
    B --> C[满意？]
    C -- 是 --> D[回 GitHub Desktop 提交]
    C -- 否 --> A
    D --> E[写摘要 → Commit → Push]
    E --> A
```

| 操作                  | 说明                                                                                                        |
| --------------------- | ----------------------------------------------------------------------------------------------------------- |
| **写论文**      | 在 Positron 中点 `.qmd` → 右上角 **Visual** → 像 Word 一样编辑                                    |
| **Render 预览** | 打开 `index.qmd` → 点 **Render** 按钮 → 看效果                                                    |
| **提交 + 推送** | 切到 GitHub Desktop → 左下角写一句话（如"写完引言"）→**Commit to main** → 点 **Push origin** |
| **看导师修改**  | 每次开始写之前，先在 GitHub Desktop 点**Fetch origin** → **Pull origin** 拉取导师的最新修改    |

> 💡 **GitHub Desktop 只需要 3 个按钮**：Commit（保存快照）、Pull（下载别人改的）、Push（上传自己的）。不用记任何命令。

---

## 🚀 快速开始（Positron 可视化操作）

### 环境要求

| 工具               | 说明                                                                                   |
| ------------------ | -------------------------------------------------------------------------------------- |
| **Positron** | 已内置 Quarto + R，学生机标配                                                          |
| R 包               | `flextable`、`dplyr`、`officer`、`yaml` → 运行 `install.packages(...)` 安装 |

### 三步完成写作

```
① 打开项目 ──→ ② Visual 模式写论文 ──→ ③ 点击 Render → 出稿
```

#### 1️⃣ 打开项目

打开 Positron → 文件 → 打开文件夹 → 选择 `0_manuscript_template`

#### 2️⃣ 编写论文（所见即所得）

- 点击左侧 `.qmd` 文件
- 编辑器右上角点击 **Visual** 按钮 → 界面变得和 **Word 一样**
- 😊 加粗、表格、插入图片、插入引用 `@` 都可用工具栏完成
- 💡 **每个 `.qmd` 文件顶部都有中文写作指引**，告诉你 ABCD/UKB 数据各段写什么

#### 3️⃣ 生成论文

- 打开 `index.qmd` → 点击 **Render** 按钮（或 `Ctrl + Shift + K`）
- 输出在 `_manuscript/index.docx`（Word稿）和 `_manuscript/index.html`（网页预览）

### 各文件填写顺序

| 步骤        | 文件                                           | 操作                                                         |
| ----------- | ---------------------------------------------- | ------------------------------------------------------------ |
| ① 改标题   | `index.qmd`                                  | 修改 `title` 字段                                          |
| ② 配作者   | `authors.yml`                                | 添加单位/作者/邮箱（有中文注释指引）                         |
| ③ 引用作者 | `index.qmd`                                  | 在 `author-list` 按顺序列出                                |
| ④ 写正文   | `0_abstract.qmd` ~ `6_acknowledgments.qmd` | 每个文件有**中文写作指引**+**ABCD/UKB 数据建议** |
| ⑤ 管文献   | `references.bib`                             | 粘贴 BibTeX 条目；Visual 中点 `@` 即可搜索引用             |

---

## ✏️ 写作指引速览

每个 `.qmd` 文件顶部都有详细的 `<!-- 中文注释 -->` 指引，以下是概览：

| 章节           | 核心内容                          | ABCD 特有                | UKB 特有                  |
| -------------- | --------------------------------- | ------------------------ | ------------------------- |
| **摘要** | 结构化摘要（背景/方法/结果/结论） | 青少年发育背景           | 中老年慢性病背景          |
| **引言** | 背景→缺口→本研究目的            | 发育轨迹、多模态脑影像   | 大规模队列、遗传-环境交互 |
| **方法** | 数据来源→测量→统计分析          | 多中心（21站点）、多波次 | 超50万人、影像子队列5万+  |
| **结果** | 基线→主分析→分层→敏感分析      | 发育阶段分组             | 年龄分层、共病分析        |
| **讨论** | 总结→比较→机制→意义→局限      | 青春期发育影响           | 健康志愿者偏倚            |
| **结论** | 核心发现 + 启示                   | 青少年健康建议           | 中老年预防策略            |

---

## 📝 导师批改流程

> 导师直接改 `.qmd` → Git 自动记录 → 学生用任意方式查看修改痕迹

```
导师操作                         学生查看
                          ┌── Positron Source Control（Ctrl+Shift+G）
导师改 .qmd ── git push ─┼── GitHub 网页（点 Commits）
  (commit)               └── python review_diff.py → HTML 报告（绿增红删）
```

### 三种查看痕迹的方式

| 方式                         | 操作                                        | 适合             |
| ---------------------------- | ------------------------------------------- | ---------------- |
| **Positron Git 面板**  | `Ctrl+Shift+G` → 点文件 → 绿/红差异     | 最推荐，零配置   |
| **GitHub 网页**        | 点 Commits → 语法高亮 diff + 可评论        | 有 GitHub 仓库时 |
| **`review_diff.py`** | `python review_diff.py` → 生成 HTML 报告 | 想要独立文档存档 |

```bash
# review_diff.py 用法
python review_diff.py                    # 对比上一次提交
python review_diff.py --ref HEAD~2       # 对比指定版本
python review_diff.py --old a.qmd --new b.qmd  # 直接对比两个文件
```

---

## 🔄 切换输出格式

### 期刊引用样式

编辑 `_quarto.yml`，切换对应的 CSL 行：

```yaml
docx:
  csl: https://www.zotero.org/styles/nature   # 默认
  # csl: https://www.zotero.org/styles/jama
  # csl: https://www.zotero.org/styles/molecular-psychiatry
```

### 中文 PDF

取消 `_quarto.yml` 中 `pdf:` 下的注释：

```yaml
pdf:
  documentclass: ctexart
  papersize: a4
```

---

## ❓ 常见问题

<details>
<summary><b>渲染报 R 错误？</b></summary>

安装所需 R 包：`install.packages(c("flextable", "dplyr", "officer", "yaml"))`。

如果不想运行 R 代码，在 `_quarto.yml` 中设 `freeze: true`。

</details>

<details>
<summary><b>如何改 DOCX 的字体和行距？</b></summary>

不要改 `ref.docx`。正确的做法：新建 `.qmd` → 运行 `quarto pandoc -o ref.docx 新文件.qmd` → 替换。

</details>

<details>
<summary><b>如何加新表格？</b></summary>

1. 在 `tables/` 下建新 `.md` 文件
2. 在 `3_results.qmd` 中调用 `style_table("tables/新表格.md")`

</details>

<details>
<summary><b>PDF 中文乱码？</b></summary>

安装 ctex 宏包：`tlmgr install ctex xecjk`

</details>

---

## 📖 数据引用

### ABCD 研究

```
Casey, B. J., et al. (2018). The Adolescent Brain Cognitive Development
(ABCD) study: Imaging acquisition across 21 sites.
Developmental Cognitive Neuroscience, 32, 43–54.
```

数据获取：https://nda.nih.gov/abcd

### UK Biobank

```
Sudlow, C., et al. (2015). UK Biobank: An open access resource for
identifying the causes of a wide range of complex diseases of middle
and old age. PLoS Medicine, 12(3), e1001779.
```

数据获取：https://www.ukbiobank.ac.uk
