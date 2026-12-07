# 自动存档：会话结束（/clear、退出）时，如果当前目录属于一个已立项的 git 项目且有改动，就自动提交。
# 由 ~/.claude/settings.json 的 SessionEnd 钩子调用。任何错误都静默跳过，不影响 Claude Code。
$ErrorActionPreference = 'SilentlyContinue'
[Console]::InputEncoding  = [Text.Encoding]::UTF8
[Console]::OutputEncoding = [Text.Encoding]::UTF8
try { $in = [Console]::In.ReadToEnd() | ConvertFrom-Json } catch { $in = $null }
$dir = if ($in -and $in.cwd) { $in.cwd } else { (Get-Location).Path }
$reason = if ($in -and $in.reason) { $in.reason } else { 'end' }

# 往上找放 进度.md 的项目根目录
$root = $null
$d = Get-Item -LiteralPath $dir
while ($d) {
  if (Test-Path -LiteralPath (Join-Path $d.FullName '进度.md')) { $root = $d.FullName; break }
  $d = $d.Parent
}
if (-not $root) { exit 0 }
Set-Location -LiteralPath $root

git rev-parse --is-inside-work-tree 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) { exit 0 }

$changes = @(git -c core.quotepath=false status --porcelain --untracked-files=all)
if ($changes.Count -eq 0) { exit 0 }

# 有超过 50MB 的文件没被忽略时不自动提交，留给收工时处理
foreach ($line in $changes) {
  $p = $line.Substring(3)
  if ($p -match ' -> ') { $p = ($p -split ' -> ')[-1] }
  $f = Join-Path $root $p.Trim('"')
  if ((Test-Path -LiteralPath $f -PathType Leaf) -and ((Get-Item -LiteralPath $f).Length -gt 50MB)) { exit 0 }
}

git add -A
$msgFile = Join-Path $env:TEMP 'claude-autosave-msg.txt'
$msg = "自动存档：$(Get-Date -Format 'yyyy-MM-dd HH:mm')（会话结束：$reason）"
[IO.File]::WriteAllText($msgFile, $msg, (New-Object Text.UTF8Encoding $false))
git commit -q -F $msgFile
$ok = ($LASTEXITCODE -eq 0)
Remove-Item -LiteralPath $msgFile -Force

if ($ok -and (Test-Path -LiteralPath 'CLAUDE.md') -and (Select-String -LiteralPath 'CLAUDE.md' -Pattern 'GitHub 备份：已开启' -SimpleMatch -Quiet -Encoding UTF8)) {
  git push -q
}
exit 0
