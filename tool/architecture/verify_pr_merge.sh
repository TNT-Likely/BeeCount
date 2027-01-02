#!/usr/bin/env bash
# 普通 PR 直接基于目标分支。堆叠 PR 也可能基于上一层的合并候选。
set -euo pipefail

reject() {
  echo "::error::$1" >&2
  exit 1
}

for sha in "$GITHUB_SHA" "$BASE_SHA" "$HEAD_SHA"; do
  [[ "$sha" =~ ^[0-9a-f]{40}$ ]] || reject '缺少完整的 PR 提交 ID'
done
[[ "$(git rev-parse HEAD)" == "$GITHUB_SHA" ]] || reject '检出的提交与事件不符'
read -r first second extra <<< "$(git log -1 --format=%P HEAD)"
[[ -n "$first" && "$second" == "$HEAD_SHA" && -z "$extra" ]] ||
  reject '合并候选必须有两个父提交，第二个必须是本次 PR 的提交'

if [[ "$first" != "$BASE_SHA" ]]; then
  # fetch-depth 至少为 3。只接受包含本次目标提交、且没有多带任何文件变化的上一层合并。
  read -r previous target extra <<< "$(git log -1 --format=%P "$first")"
  [[ -n "$previous" && "$target" == "$BASE_SHA" && -z "$extra" ]] ||
    reject '上一层合并候选与目标分支不符，请检查提交和检出深度'
  base_tree="$(git rev-parse --verify "$BASE_SHA^{tree}")"
  [[ "$(git rev-parse --verify "$first^{tree}")" == "$base_tree" ]] ||
    reject '上一层合并候选包含目标分支以外的变化，请先同步上游分支'
fi

printf '目标分支 <code>%s</code> · 第一父提交 <code>%s</code> · PR <code>%s</code> · 合并候选 <code>%s</code>\n\n' \
  "$BASE_SHA" "$first" "$HEAD_SHA" "$GITHUB_SHA" >> "$GITHUB_STEP_SUMMARY"
