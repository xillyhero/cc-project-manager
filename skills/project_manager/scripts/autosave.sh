#!/bin/bash
# 自动存档（Mac / Linux）：会话结束（/clear、退出）时，如果当前目录属于一个已立项的 git 项目且有改动，就自动提交。
# 由 ~/.claude/settings.json 的 SessionEnd 钩子调用。任何错误都静默跳过，不影响 Claude Code。
input=$(cat)
json_field() { printf '%s' "$input" | sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p" | head -n 1; }
dir=$(json_field cwd)
reason=$(json_field reason)
[ -z "$dir" ] && dir=$PWD
[ -z "$reason" ] && reason=end

# 往上找放 进度.md 的项目根目录
root=""
d=$dir
while [ -n "$d" ]; do
  if [ -f "$d/进度.md" ]; then root=$d; break; fi
  parent=$(dirname "$d")
  [ "$parent" = "$d" ] && break
  d=$parent
done
[ -z "$root" ] && exit 0
cd "$root" 2>/dev/null || exit 0

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0
[ -z "$(git status --porcelain --untracked-files=all 2>/dev/null)" ] && exit 0

# 有超过 50MB 的文件没被忽略时不自动提交，留给收工时处理
while IFS= read -r -d '' f; do
  if [ -f "$f" ] && [ "$(wc -c < "$f" | tr -d ' ')" -gt 52428800 ]; then exit 0; fi
done < <(git ls-files -z -m -o --exclude-standard 2>/dev/null)

git add -A >/dev/null 2>&1
if printf '自动存档：%s（会话结束：%s）\n' "$(date '+%Y-%m-%d %H:%M')" "$reason" | git commit -q -F - >/dev/null 2>&1; then
  if [ -f CLAUDE.md ] && grep -qF 'GitHub 备份：已开启' CLAUDE.md; then
    git push -q >/dev/null 2>&1
  fi
fi
exit 0
