#!/usr/bin/env bash
# 用真实 Git 提交覆盖普通与堆叠 PR，不需要远端仓库。
set -euo pipefail
verify="$(cd "$(dirname "$0")" && pwd)/verify_pr_merge.sh"
dir="$(mktemp -d)"
trap 'rm -rf -- "$dir"' EXIT
cd "$dir"
git init -q
git config user.name Fixture
git config user.email fixture@example.invalid
export GITHUB_STEP_SUMMARY="$dir/summary"

empty="$(git mktree </dev/null)"
blob="$(echo extra | git hash-object -w --stdin)"
changed="$(printf '100644 blob %s\tfile\n' "$blob" | git mktree)"
root="$(git commit-tree "$empty" -m root)"
export BASE_SHA HEAD_SHA
BASE_SHA="$(git commit-tree "$empty" -m base -p "$root")"
HEAD_SHA="$(git commit-tree "$changed" -m head -p "$BASE_SHA")"
parent="$(git commit-tree "$empty" -m parent -p "$root" -p "$BASE_SHA")"
diverged="$(git commit-tree "$changed" -m diverged -p "$root" -p "$BASE_SHA")"

check() {
  local expected="$1" name="$2" result=0
  shift 2
  export GITHUB_SHA
  GITHUB_SHA="$(git commit-tree "$changed" -m merge "$@")"
  git update-ref HEAD "$GITHUB_SHA"
  bash "$verify" >log 2>&1 || result=$?
  if [[ "$result" != "$expected" ]]; then
    echo "失败 $name，期望退出 $expected，实际退出 $result"
    cat log
    exit 1
  fi
  echo "通过 $name"
}

check 0 普通合并 -p "$BASE_SHA" -p "$HEAD_SHA"
check 0 堆叠合并 -p "$parent" -p "$HEAD_SHA"
check 1 同树但无目标父提交 -p "$root" -p "$HEAD_SHA"
check 1 上一层引入额外文件 -p "$diverged" -p "$HEAD_SHA"
check 1 当前提交不符 -p "$BASE_SHA" -p "$root"
check 1 单父提交 -p "$HEAD_SHA"
check 1 多余父提交 -p "$BASE_SHA" -p "$HEAD_SHA" -p "$root"
