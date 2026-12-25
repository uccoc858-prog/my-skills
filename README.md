# my-skills

个人 Agent Skills 工具库（严格遵循 `skills/*/SKILL.md` 开放规范），作为本机与多设备之间的唯一事实源（Single Source of Truth）。

## 当前已收录技能

| 技能目录 | 用途 | 本地前置依赖 |
| :--- | :--- | :--- |
| `skills/github-search` | 基于官方 `gh` CLI 的纯只读 GitHub 仓库、代码、Issue/PR 与免克隆源码树检索 | `gh auth login` |
| `skills/x-search` | 基于 `OpenCLI 2.0+` 与浏览器扩展的纯只读 X (`x.com`) 推文、回复串（Thread）、长文与书签检索 | Chrome/Edge 登录 `x.com` + OpenCLI Browser Bridge |

## 日常维护与同步工作流

### 1. 修改现有技能或新增技能后（本机开发）

在本仓库内编辑或新增 `skills/<skill-name>/SKILL.md`：

```powershell
# 规范体检（只校验，不发 Release）
gh skill publish --dry-run

# 提交并推送到远程库
git add .
git commit -m "feat(skills): update skills"
git push

# 一键更新到本机通用 .agents 与 Codex 目录
gh skill update github-search x-search
gh skill update github-search x-search --dir "$HOME\.codex\skills"
```

*(若只想在提交 Git 前快速把本地未提交修改刷进客户端测试，可直接运行 `.\sync-local.ps1`。)*

### 2. 在新电脑或任意环境一键安装全部技能

```powershell
gh skill install uccoc858-prog/my-skills --all --agent universal --scope user --force
gh skill install uccoc858-prog/my-skills --all --dir "$HOME\.codex\skills" --force
```

## 安全红线

- 本仓库遵循**严格零凭据入库原则**：绝不在任何 `SKILL.md`、`references/` 或 `scripts/` 中硬编码 API Key、Token 或浏览器 Cookie。
