# 开启 GitHub 私有仓库备份

目标：在 GitHub 上建一个**私有**仓库，以后每次收工提交后自动推送上去。电脑坏了或文件夹被删，也能从 GitHub 找回所有版本。

前提：项目已经立项，并且是 git 仓库。不是的话，先完成立项里的 git 存档那一步。

每一步出问题就停下，告诉用户原因和解决办法，不要绕过去硬做。

## 1. 检查 gh（GitHub 官方命令行工具）

- 运行 `gh --version`。
- 没装：先征得用户同意，再安装。
  - Windows：`winget install --id GitHub.cli -e --accept-source-agreements --accept-package-agreements`
  - macOS：`brew install gh`
  - 其他系统：让用户按 https://cli.github.com 的说明自己装
- Windows 装完后，当前会话可能还找不到 `gh`（环境变量没刷新）。这时改用完整路径 `C:\Program Files\GitHub CLI\gh.exe`，或者请用户重启 Claude Code。

## 2. 检查登录

- 运行 `gh auth status`。
- 没登录：登录要在浏览器里确认，只能用户自己操作。请用户**另开一个终端窗口**（PowerShell 或"终端"），运行 `gh auth login`，按提示依次选 GitHub.com → HTTPS → 用浏览器登录（Login with a web browser）。还没有 GitHub 账号的话，先去 https://github.com 注册。
- 用户说登录好了，再运行 `gh auth status` 确认。
- 运行 `gh auth setup-git`，让 git 推送时使用 gh 的登录凭据。

## 3. 推送前检查

- **提交者身份**：运行 `git config user.email`。没设置的话，推荐用 GitHub 提供的隐私邮箱，避免真实邮箱出现在提交记录里。用 `gh api user` 查到 `id` 和 `login`，隐私邮箱的格式是 `<id>+<login>@users.noreply.github.com`，名字用 `login`。问用户同意后再设置：只对本项目生效用 `git config`，对所有项目生效加 `--global`。
- **大文件**：GitHub 不接收超过 100MB 的单个文件，超过 50MB 会警告。从已经提交的文件（`git ls-files`）里找出超过 50MB 的，建议加进 `.gitignore`，再用 `git rm --cached` 移出 git（本地文件不删）。如果大文件已经在以前的提交里，推送仍会失败：这时先别推，告诉用户需要清理提交历史。
- **密钥**：确认 `.env`、密钥文件、带密码的配置文件不在 `git ls-files` 的结果里。私有仓库也不应该放密钥。

## 4. 建仓库并推送

- **已经有 origin 远程仓库**（运行 `git remote -v` 查看）：不要覆盖。问用户是沿用它（只开启自动推送），还是另建一个。沿用的话，用 `gh repo view --json visibility` 确认它是私有的；不是私有的，要明确告诉用户。
- **仓库名**只能用英文字母、数字和 `-` `_` `.`。项目名是中文的，就拟一个英文短名（如 `ai-explainer-series`），给用户确认。
- 运行 `gh repo create <仓库名> --private --source=. --remote=origin --push`。
- 运行 `gh repo view --json visibility,url` 确认 visibility 是 `PRIVATE`，并记下网址。

## 5. 打开开关

- 把根目录 CLAUDE.md "工作约定"里以 `**GitHub 备份**` 开头的那一行改成：

  `- **GitHub 备份**：已开启（私有仓库 <网址>）。收工提交后自动 git push。push 失败就告诉用户原因，绝不用 --force。`

  没有这一行就加在"工作约定"的最后。
- 提交这次改动，并推送。
- 告诉用户：
  - 以后每次收工都会自动推送，在 GitHub 网页上能看到所有历史版本
  - 仓库是私有的，只有自己能看
  - 被 `.gitignore` 排除的视频等大文件不在 GitHub 上，仍需另外备份
  - 想关掉，把 CLAUDE.md 里那一行改回"未开启"即可
