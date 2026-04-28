#!/usr/bin/env bash
# build.sh — 编译指定 slug 下的所有 .tex
#
# 用法:
#   ./build.sh                          # 列出可用 slug
#   ./build.sh ai-research-institute    # 编译 targeted/ai-research-institute/
#   ./build.sh llm-ml                   # 编译 topics/llm-ml/
#   ./build.sh general                  # 编译 general/
#   ./build.sh all                      # 全部编译
#
# 输出: 每份 .tex 的 PDF 落到 <其所在目录>/build/<name>.pdf

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

# ---------- helpers ----------
list_slugs() {
  echo "可用 slug（targeted/ topics/ general）:"
  for d in targeted/*/ topics/*/ general/; do
    [ -d "$d" ] || continue
    slug=$(basename "$d")
    count=$(find "$d" -maxdepth 1 -name "*.tex" | wc -l | tr -d ' ')
    [ "$count" -gt 0 ] && printf "  %-30s (%s 份 .tex)\n" "$slug" "$count"
  done
}

resolve_dir() {
  local slug="$1"
  for prefix in targeted topics general; do
    if [ "$prefix" = "general" ] && [ "$slug" = "general" ]; then
      echo "general"; return 0
    fi
    if [ -d "$prefix/$slug" ]; then
      echo "$prefix/$slug"; return 0
    fi
  done
  return 1
}

compile_one() {
  local tex="$1"
  local dir
  dir="$(dirname "$tex")"
  local name
  name="$(basename "$tex" .tex)"
  local outdir="$dir/build"

  mkdir -p "$outdir"
  echo ">>> 编译 $tex"

  # 用 xelatex 兜底（中英都能编）。运行两次让 outline / refs 收敛
  for i in 1 2; do
    xelatex -interaction=nonstopmode -halt-on-error \
            -output-directory="$outdir" "$tex" \
      > "$outdir/$name.build.log" 2>&1 || {
        echo "    [失败] 详见 $outdir/$name.build.log"
        return 1
      }
  done
  echo "    [OK] $outdir/$name.pdf"
}

compile_dir() {
  local dir="$1"
  local found=0
  while IFS= read -r tex; do
    found=1
    compile_one "$tex" || true
  done < <(find "$dir" -maxdepth 1 -name "*.tex")
  [ "$found" -eq 1 ] || echo "    （目录下没有 .tex）"
}

# ---------- main ----------
if [ $# -eq 0 ]; then
  list_slugs
  exit 0
fi

target="$1"

if [ "$target" = "all" ]; then
  for d in targeted/*/ topics/*/ general/; do
    [ -d "$d" ] || continue
    compile_dir "$d"
  done
  exit 0
fi

dir="$(resolve_dir "$target")" || {
  echo "找不到 slug: $target"
  echo
  list_slugs
  exit 1
}

compile_dir "$dir"
