# .gitignore 参考

按项目实际会用到的文件类型挑选，不要整份照抄。

原则：体积大的、可以重新生成的、含密码或密钥的，都不进 git。要备份的大文件（视频、素材原片）放网盘或移动硬盘；确实需要版本管理的可以考虑 Git LFS。

## 所有项目
```
# 系统和编辑器垃圾文件
.DS_Store
Thumbs.db
desktop.ini
~$*
*.tmp
*.bak

# 密钥与本地设置
.env
.env.*
*.pem
*.key
.claude/settings.local.json
CLAUDE.local.md
```

## 视频 / 动画 / 音频
```
*.mp4
*.mov
*.mkv
*.avi
*.wav
*.aif
*.aiff
*.flac
# 渲染输出和软件缓存
render/
renders/
cache/
Adobe Premiere Pro Auto-Save/
Media Cache Files/
*.prmdc
```
脚本、分镜表、项目工程文件（如 `.prproj`、`.aep`、`.blend`）体积不大时建议保留；超过 50MB 的再考虑忽略。

## 图片 / 设计（视情况）
```
*.psd
*.psb
# 导出图可以从源文件重新生成时再忽略
export/
```

## 文档 / 写作
一般不用特别忽略。导出的 PDF、Word 如果能从源稿重新生成，可以忽略输出目录。

## 代码
```
# Node
node_modules/
dist/
build/
# Python
__pycache__/
*.pyc
.venv/
venv/
# 通用
*.log
coverage/
```
