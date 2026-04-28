# 简历生成 · 设计原则与工作流

本文是给 AI 助手（Claude）使用的操作规范。用户给一份新的 JD，助手按本文决策、改写、编译、交付、入库。

---

## 一、设计原则（Design Rules）

### 1. 单一来源：LaTeX 即真相
- **git 里只放 `.tex`**（含 `shared/` 片段、README、脚本）
- **PDF 不入库**，每次投递前本地/CI 编译，交给用户
- **zip 不入库**（Overleaf 导出的包已解压成 `.tex`）

### 2. 版本归 git
- 文件名**不带版本号**（不写 `V3`、`V0317EN`、`VA2`）
- 迭代通过 commit 管理，需要查历史看 `git log`

### 3. 目录按"用途"分，不按"时间"分
- `topics/` — 按职业方向（**通用投递**用，一个方向对应一个长期维护的主版本）
- `targeted/` — 按目标公司（**一次性定制**，保留历史避免重写）
- `general/` — 通用双语 CV（研究型、不指向具体岗位）

### 4. 命名最小约定
- `en.tex` 英文 · `zh.tex` 中文 · `bilingual.tex` 双语
- 同方向下的变体用后缀：`en-short.tex`（精简版）、`en-academic.tex`（学术版）
- 子目录用**英文 kebab-case**（`data-engineer`、`siemens-ct`），避免工具链踩坑

### 4.1 一个 PDF 拼两版：`combined.tex`
- 当用户要"中英拼一份 PDF"时，用 `combined.tex`：preamble + 中文全文 + `\clearpage` + 英文全文
- 中文在前是默认（中文岗 / 校招 / 国企）；英文在前用 `combined-en-first.tex` 并在文件头注明
- 这是**第三种交付形态**（除 `en.tex` / `zh.tex` 外），不替代单语版
- 校招、国企、要求"附一份英文版"的中文岗位优先使用

### 5. 可替换段落（未来扩展）
- 当前各 `.tex` 是自包含的独立文件
- 若未来要做模板化，在 `shared/{en,zh}/` 下放 `\input{}` 片段（education、header、skills），再由各 topic 引用
- **当前不做**，等出现 3+ 份需要同步更新同一段落时再提取

---

## 二、工作流（Pipeline）

用户输入一份 JD，助手按以下五步走：

### Step 1 — 解析 JD
从 JD 里提取：
- **职位名** + 级别（junior / senior / lead / ...）
- **公司**（有则记，无则走通用方向）
- **必备硬技能**（语言、框架、领域工具）
- **领域关键词**（CV、LLM、hardware、infra、embedded...）
- **输出语言**（中文岗 → `zh` 或 `bilingual`；英文岗 → `en`）

### Step 2 — 匹配已有
按以下优先级扫描：
1. **已有 targeted/** — 同一家公司投过？直接复用并增量更新
2. **已有 topics/** — 方向是否命中？对比关键词重叠度
   - 高度匹配（核心关键词 ≥70% 命中）→ 复用 + 微调
   - 部分匹配 → 复用骨架 + 大改内容
   - 不匹配 → 走 Step 3c

### Step 3 — 决策
| 场景 | 动作 | 输出位置 |
|---|---|---|
| a. 同公司重投 | 就地编辑 `targeted/<company>/*.tex` | 原路径 |
| b. 已有方向命中 | 就地编辑 `topics/<topic>/*.tex`（或保留原文件 + 新增 `en-<company>.tex` 给一次性定制） | 原路径或新后缀 |
| c. 新方向 | 从最接近的 topic 拷贝作骨架 → 新建 `topics/<new-slug>/` | 新目录 |
| d. 新公司定制 | 从对应 topic 拷贝 → 新建 `targeted/<company>/` | 新目录 |

**决策前告知用户走哪一条**，用户可以覆盖。

### Step 4 — 生成
- 编辑/新建 `.tex`（只改该 JD 相关的段落：项目排序、技能优先级、bullet 措辞）
- 不动与 JD 无关的事实性内容（教育、发表、工作时间线）
- 本地编译：
  - 纯英文 → `pdflatex <file>.tex`
  - 含中文 → `xelatex <file>.tex`
- PDF 放到 `build/`（gitignore 覆盖），或用户指定路径

### Step 5 — 交付与入库
1. 把 PDF 路径告诉用户（或直接打开）
2. `git add` 改动的 `.tex`
3. commit message 格式：
   ```
   简历: <topic-or-company> - <JD 关键词/公司/岗位>
   ```
   示例：`简历: llm-ml - OpenAI Applied Researcher`
4. 等用户确认后再 `git push`（定制简历可能涉及隐私/草稿，默认不自动推）

---

## 三、给助手的补充规则

- **不主动重构其他 topic 的 .tex**（即使看到可优化）。一次只动本次 JD 需要的文件。
- **联系方式、教育、工作经历的事实部分**被视为只读，除非用户明确要求更新。
- **遇到字体报错**（如 `Microsoft YaHei` 在 Overleaf 不可用）→ 建议换 `Noto Sans CJK SC`，不要擅自改其他字体配置。
- **命令行编译失败时**，报告错误 + 建议修复，不要为了让它过编译就删内容。
- **PDF 不提交**，永远不要 `git add *.pdf`。
