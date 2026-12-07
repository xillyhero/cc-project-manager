# 首次设置（setup）

目标：在用户自己的电脑上装好两个可选功能，让日常使用少敲命令。可以重复运行：已经装好的跳过，旧版本的更新。

- **自动存档**：用户 `/clear` 或退出 Claude Code 时，把已立项项目里没提交的改动自动 git 提交（开启了 GitHub 备份的顺便推送）。它只保存文件，不更新 `进度.md`。
- **`/pm` 简写**：`/pm done` 等同于 `/project_manager done`。

下文的"本 skill 目录"指 setup.md 所在的目录。

## 1. 先查现状（不问用户）

- 系统是 Windows，还是 Mac / Linux。
- 有没有装 git；`git config --global user.name` 和 `user.email` 有没有设置。
- 自动存档：`~/.claude/settings.json` 的 `hooks.SessionEnd` 里有没有命令包含 `hooks/project_manager/autosave`；`~/.claude/hooks/project_manager/` 下的脚本和本 skill 目录 `scripts/` 下的同名脚本内容是否一致（不一致说明需要更新）。
- `/pm`：`~/.claude/skills/pm/SKILL.md` 是否存在。存在但内容里没有 `project_manager`，说明是用户自己的别的 skill，不要覆盖。

## 2. 一次问完（用提问工具，已经装好的不问）

- **自动存档**：要不要开启？（推荐开启；需要装有 git）
- **`/pm` 简写**：要不要安装？（推荐安装）
- **git 署名**：只在没设置时问，问用什么名字和邮箱（会显示在每次存档记录里）。不要自己编，也不要从账号信息里取。

没装 git 就不问自动存档，告诉用户装好 git（https://git-scm.com）后再运行一次 `/project_manager setup`。

## 3. 安装

### 自动存档

1. 建目录 `~/.claude/hooks/project_manager/`，把对应系统的脚本从本 skill 目录的 `scripts/` **用复制命令**复制过去（不要读出来再重写：Windows 脚本开头的 UTF-8 BOM 不能丢）：
   - Windows：`autosave.ps1`
   - Mac / Linux：`autosave.sh`，复制后 `chmod +x`
2. 修改 `~/.claude/settings.json`：
   - 先复制一份备份 `settings.json.bak`。文件不存在就新建为 `{}`。
   - 在 `hooks.SessionEnd` 里加一项（已有指向 `project_manager/autosave` 的项就替换掉，不要重复添加）。其他已有设置、其他钩子一律原样保留。
     ```json
     { "hooks": [ { "type": "command", "command": "<命令>", "timeout": 60 } ] }
     ```
   - `<命令>`：
     - Windows：`powershell -NoProfile -ExecutionPolicy Bypass -File "<用户主目录>/.claude/hooks/project_manager/autosave.ps1"`，主目录写成正斜杠的绝对路径，如 `C:/Users/张三`
     - Mac / Linux：`bash "$HOME/.claude/hooks/project_manager/autosave.sh"`
   - 改完重新读一遍，确认仍是合法 JSON。
3. 验证：在临时目录建一个带 `进度.md` 的 git 仓库，往脚本的标准输入传 `{"cwd":"<临时目录>","reason":"clear"}` 运行一次，确认产生了一条"自动存档"提交，然后删掉临时目录。

### `/pm` 简写

把本 skill 目录的 `templates/pm-SKILL.md` 复制为 `~/.claude/skills/pm/SKILL.md`。

### git 署名

用户给了名字和邮箱，就运行 `git config --global user.name "<名字>"` 和 `git config --global user.email "<邮箱>"`。

## 4. 汇报

几行话告诉用户：

- 装好了什么、跳过了什么
- 重启 Claude Code 后全部生效（`/pm` 找不到时重启一次即可）
- 怎么撤销：删掉 `~/.claude/settings.json` 里 `SessionEnd` 中指向 autosave 的那一项；删掉 `~/.claude/skills/pm` 文件夹
- skill 更新后可以再运行一次 `/pm setup`，把自动存档脚本也更新到最新
