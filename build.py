"""改完 skill 后运行：python build.py

做三件事：
1. 把 ~/.claude/skills/project_manager（你平时在用、在改的那份）同步到本仓库的 skills/project_manager
2. 把 双击安装.bat 统一成 CRLF 换行、无 BOM（否则 Windows 可能运行出错）
3. 生成 dist/project_manager.zip，用于网盘、群文件分发

同步完再 git 提交、推送，GitHub 上的版本就更新了。
"""
import pathlib
import shutil
import sys
import zipfile

HERE = pathlib.Path(__file__).resolve().parent
LIVE = pathlib.Path.home() / ".claude" / "skills" / "project_manager"
REPO_SKILL = HERE / "skills" / "project_manager"
BAT = HERE / "双击安装.bat"
README_TXT = HERE / "使用说明.txt"
OUT = HERE / "dist" / "project_manager.zip"
TOP = "project_manager_安装包"
JUNK = {".DS_Store", "Thumbs.db", "desktop.ini", "__pycache__"}


def windows_text(path, bom):
    text = path.read_text(encoding="utf-8-sig").replace("\r\n", "\n").replace("\n", "\r\n")
    return (b"\xef\xbb\xbf" if bom else b"") + text.encode("utf-8")


def main():
    if not (LIVE / "SKILL.md").exists():
        sys.exit(f"找不到 skill：{LIVE}")

    # 1. 同步（整个替换，已删除的文件也会同步删除）
    if REPO_SKILL.exists():
        shutil.rmtree(REPO_SKILL)
    shutil.copytree(LIVE, REPO_SKILL, ignore=shutil.ignore_patterns(*JUNK))
    print(f"已同步：{LIVE} -> {REPO_SKILL}")

    # 2. 安装脚本统一成 CRLF、无 BOM
    BAT.write_bytes(windows_text(BAT, bom=False))

    # 3. 网盘用压缩包
    OUT.parent.mkdir(exist_ok=True)
    count = 0
    with zipfile.ZipFile(OUT, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr(f"{TOP}/双击安装.bat", BAT.read_bytes())
        z.writestr(f"{TOP}/使用说明.txt", windows_text(README_TXT, bom=True))
        for p in sorted(REPO_SKILL.rglob("*")):
            if p.is_file():
                z.write(p, f"{TOP}/skills/project_manager/{p.relative_to(REPO_SKILL).as_posix()}")
                count += 1
    print(f"已打包 {count} 个 skill 文件：{OUT}")


main()
