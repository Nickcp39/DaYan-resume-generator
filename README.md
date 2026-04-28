# DaYan Resume Generator

**JD → 定制简历 PDF 的小型流水线。** 给一份岗位描述（中/英），从模板库里挑（或新建）最贴近的，按 JD 重写、编译成 PDF。源码 LaTeX，所有版本走 git。

```
   JD 文本                    PIPELINE.md 决策                 xelatex
─────────────►  解析  ────►   reuse / adapt / new   ────►   build/*.pdf
                                       │
                                       └──► 改写 .tex  ──►  git commit
```

---

## 目录结构

```
.
├── README.md
├── PIPELINE.md             # 给 AI 的决策规则与工作流（核心）
├── build.sh                # 一键编译：./build.sh <slug>
├── .gitignore              # *.pdf / build/ / *.aux ...
│
├── topics/                 # 按职业方向（通用投递）
│   ├── data-engineer/
│   ├── image-cvml/
│   ├── image-hardware/
│   ├── llm-ml/
│   ├── ml-general/
│   ├── management/
│   └── hardware/
├── targeted/               # 按目标公司定制
│   ├── siemens-ct/
│   ├── three-gorges/
│   └── ai-research-institute/
└── general/
    └── bilingual.tex
```

## 现有模板清单

| 路径 | 语言 | 场景 / 备注 |
|---|---|---|
| `topics/data-engineer/en.tex` | EN | 数据工程方向通用 |
| `topics/image-cvml/en.tex` | EN | 医学影像 / CV / ML 主版 |
| `topics/image-cvml/en-short.tex` | EN | 精简版 |
| `topics/image-hardware/en.tex` | EN | 图像 + 硬件 |
| `topics/llm-ml/en.tex` | EN | LLM / ML 研究方向（模板版） |
| `topics/llm-ml/en-short.tex` | EN | 精简版 |
| `topics/ml-general/en.tex` | EN | 通用 ML |
| `topics/management/en.tex` | EN | 管理岗 |
| `topics/hardware/en.tex` | EN | 硬件方向 |
| `targeted/siemens-ct/bilingual.tex` | 中英双语 | 西门子 CT 临床科研支持 |
| `targeted/three-gorges/zh.tex` | 中 | 三峡集团（能源央企） |
| `targeted/ai-research-institute/combined.tex` | 中+英拼 | AI 研究所 五级算法工程师 |
| `general/bilingual.tex` | 中英双语 | 通用研究型 CV |

## 命名约定

- `en.tex` 英文主版 · `zh.tex` 中文 · `bilingual.tex` 中英内联双语
- `combined.tex` 中文 + `\clearpage` + 英文，**一个 PDF 拼两版**（校招/国企常用）
- 同方向下的变体加后缀：`en-short.tex`、`en-academic.tex`
- 子目录用 **英文 kebab-case**（避免编译路径踩坑）

## 编译

一键：

```bash
./build.sh ai-research-institute       # 编译 targeted/ai-research-institute 下的所有 .tex
./build.sh                              # 列出所有可用 slug
```

手动：

```bash
# 纯英文
pdflatex topics/data-engineer/en.tex

# 含中文 / 双语
xelatex targeted/siemens-ct/bilingual.tex
```

> 字体在 Overleaf 上若 `Microsoft YaHei` 不可用，会自动 fallback 到 `Noto Sans CJK SC`（preamble 已写）。

## 用法（人 + AI 协作）

1. **给 AI 一份 JD**（中文或英文）
2. AI 按 [PIPELINE.md](PIPELINE.md) 的规则决策：
   - 复用现有 `targeted/` / `topics/` ？
   - 还是新建一个？
3. AI 改写或新建 `.tex`，告诉你走哪条路线
4. `./build.sh <slug>` 编译出 PDF
5. `git commit` 留痕（`简历: <slug> - <JD 关键词>`）

PDF 不入库；版本与改动历史靠 git。

## 添加新简历

- **新方向** → `topics/<slug>/en.tex`
- **新目标公司** → `targeted/<company>/<lang>.tex`
- 加完记得在上面 *"现有模板清单"* 表里补一行

## 依赖

- LaTeX 发行版（MiKTeX / TeX Live），需 `xelatex`
- 含中文需要：`xeCJK` + 至少一种 CJK 字体（Microsoft YaHei / Noto Sans CJK SC）
