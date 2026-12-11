# cc-project-manager

给 Claude Code 用的项目管理 skill。做需要多次对话才能完成的项目时（视频、写作、课程、软件、研究……），它帮你把项目管起来：

- **立项**：问清需求，搭好文件夹结构，写好 `CLAUDE.md`（项目规则）和 `进度.md`（当前进度），用 git 存档
- **接力**：每次开新对话自动加载进度，不用重新交代
- **收工**：做完一个任务自动更新进度、git 存档，并提醒你开新对话
- **体检**：检查进度文件和规则文件是不是太长、有没有漏存档
- **备份**（可选）：每次收工自动推送到你的 GitHub 私有仓库
- **首次设置**（可选）：装上"清空对话或退出时自动存档"和 `/pm` 简写命令，日常基本不用敲命令

## 安装

任选一种，不要重复安装。

### 方法一：插件安装（推荐，能收到更新）

在 Claude Code 里输入：

```
/plugin install cc-project-manager --marketplace xillyhero/cc-project-manager
```

如果提示不认识 `--marketplace`（Claude Code 版本较旧），分两行输入：

```
/plugin marketplace add xillyhero/cc-project-manager
/plugin install cc-project-manager@cc-project-manager
```

### 方法二：让 Claude Code 帮你装

在 Claude Code 里输入：

```
帮我把这个 skill 安装为个人 skill：https://github.com/xillyhero/cc-project-manager
```

### 方法三：下载后双击安装（Windows）

1. 下载压缩包：https://github.com/xillyhero/cc-project-manager/archive/refs/heads/main.zip
2. 完整解压后，双击里面的 `双击安装.bat`

### 方法四：手动安装

把仓库里的 `skills/project_manager` 文件夹复制到：

- Windows：`C:\Users\你的用户名\.claude\skills\`
- Mac / Linux：`~/.claude/skills/`

装好后打开 Claude Code。已经开着的，找不到命令就重启一次。

### 装好后：首次设置（推荐）

在 Claude Code 里输入 `/project_manager setup`，回答两三个问题，它会在你自己的电脑上装好：

- **自动存档**：输入 `/clear` 或退出 Claude Code 时，把已立项项目里没保存的改动自动 git 提交（开启了 GitHub 备份的顺便推送）。只在已立项、用 git 存档的项目里生效
- **`/pm` 简写**：以后 `/pm done` 就等于 `/project_manager done`

不设置也能正常使用。Windows 版已实测；Mac / Linux 版未在真机上实测，遇到问题欢迎提 issue。

## 使用

装了 `/pm` 的，下面的 `/project_manager` 都可以换成 `/pm`。

| 命令 | 作用 |
|---|---|
| `/project_manager setup` | 首次设置：自动存档、`/pm` 简写 |
| `/project_manager init 项目描述` | 立项（建议先按 Shift+Tab 切到 Plan 模式） |
| `/project_manager start 任务` | 开工 |
| `/project_manager done` | 收工：更新进度 + git 存档 |
| `/project_manager status` | 体检 |
| `/project_manager github` | 开启 GitHub 私有仓库备份 |

子命令也可以用中文：设置、立项、开工、收工、体检、备份。

立项之后大部分是自动的：直接说要做什么，进度会自动接上；做完任务自动收工存档；一组相关任务放在同一段对话里接着做，整组做完、换到无关的事或对话太长时，才提醒你 `/clear` 或 `/compact`。

用插件方式安装的，完整命令是 `/cc-project-manager:project_manager`，平时直接输入 `/project_manager` 也可以。

git 存档需要电脑装有 [git](https://git-scm.com)。没有 git 也能用，只是不能存档。

## 更新

- 插件安装：输入 `/plugin`，在 Installed 里选中 cc-project-manager 更新；也可以在 Marketplaces 里给它打开自动更新
- 其他方式：按原来的方法再装一次，会替换旧版本
- 装了自动存档的，更新后再运行一次 `/project_manager setup`，把存档脚本也更新到最新

## 卸载

- 插件安装：输入 `/plugin`，在 Installed 里选中 cc-project-manager 卸载
- 其他方式：删除 `.claude/skills/` 里的 `project_manager` 文件夹
- 做过首次设置的，再删掉 `.claude/skills/pm`、`.claude/hooks/project_manager` 两个文件夹，以及 `.claude/settings.json` 里 `SessionEnd` 中指向 autosave 的那一项

## 给 Claude 的安装步骤

用户让你把这个仓库安装为个人 skill 时，按下面做：

1. 把仓库下载到一个临时目录：有 git 就用 `git clone --depth 1 https://github.com/xillyhero/cc-project-manager.git`；没有 git 就下载并解压 https://github.com/xillyhero/cc-project-manager/archive/refs/heads/main.zip。
2. 把其中的 `skills/project_manager` 文件夹复制到用户主目录下的 `.claude/skills/project_manager`。已经存在就先删掉旧的再复制，这就是更新。
3. 确认 `.claude/skills/project_manager/SKILL.md` 存在，然后删掉临时目录。
4. 告诉用户：安装完成，输入 `/project_manager` 即可使用；找不到命令就重启 Claude Code。推荐先运行一次 `/project_manager setup` 做首次设置。用户如果也用插件方式装过，提醒只保留一种。

## 许可证

[MIT](LICENSE)
