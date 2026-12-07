@echo off
chcp 65001 >nul
setlocal
set "SRC=%~dp0skills\project_manager"
set "DEST=%USERPROFILE%\.claude\skills\project_manager"

echo.
echo  正在安装 project_manager（Claude Code 项目管理 skill）...
echo.

if not exist "%SRC%\SKILL.md" (
  echo  [出错] 没找到 skills\project_manager 文件夹。
  echo  请先把压缩包完整解压，再双击解压出来的"双击安装.bat"。
  echo  不要在压缩包里直接双击运行。
  goto :end
)

if not exist "%USERPROFILE%\.claude" (
  echo  [提示] 没检测到 Claude Code 的配置文件夹，可能还没安装或还没运行过 Claude Code。
  echo  skill 仍会装好，装好 Claude Code 后就能用。
  echo.
)

if exist "%DEST%" (
  echo  检测到已安装的旧版本，正在替换为新版本...
  rmdir /s /q "%DEST%"
)

xcopy "%SRC%" "%DEST%\" /e /i /q /y >nul
if errorlevel 1 (
  echo  [出错] 复制文件失败。请把这个窗口截图，发给分享给你的人。
  goto :end
)

echo  安装成功！
echo  位置：%DEST%
echo.
echo  打开 Claude Code，输入 /project_manager 就能使用。
echo  推荐先输入 /project_manager setup 做一次首次设置（自动存档、/pm 简写）。
echo  如果 Claude Code 已经开着却找不到这个命令，重启一次即可。

:end
echo.
pause
