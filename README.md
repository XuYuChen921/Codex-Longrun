# Codex Longrun

Codex Longrun 是一套给 Codex CLI 和 Codex App 使用的长期任务 skill。它把长时间、跨上下文、可恢复的开发任务拆成项目内的状态文件，让 Codex 按目标、计划、验证、停止规则和交接记录持续推进，而不是只依赖聊天上下文。

适合这些场景：

- 让 Codex 长时间推进一个项目任务
- 跑一整夜、托管执行、自动推进
- 中断后恢复上一次任务
- 需要明确验收标准、验证证据和交接记录的代码工作

## 功能

- 项目内持久状态：`.codex/longrun`
- 明确目标、非目标、完成标准和人工确认点
- 里程碑计划和验证命令
- 执行日志、决策记录和恢复交接文件
- Stop Rules，避免 Codex 擅自做高风险操作
- 同时支持 macOS/Linux shell 和 Windows PowerShell 初始化

## 目录结构

```text
codex-longrun/
├── SKILL.md
├── README.md
├── agents/
│   └── openai.yaml
├── scripts/
│   ├── init-longrun.sh
│   └── init-longrun.ps1
└── assets/
    └── project-template/
        ├── AGENTS.longrun.md
        └── .codex/longrun/
            ├── OBJECTIVE.md
            ├── PLAN.md
            ├── STATUS.md
            ├── VERIFY.md
            ├── DECISIONS.md
            ├── LOG.md
            ├── HANDOFF.md
            ├── STOP_RULES.md
            └── RUNBOOK.md
```

## 安装到 Codex CLI

### macOS/Linux

```bash
mkdir -p "$HOME/.codex/skills"
git clone https://github.com/XuYuChen921/Codex-Longrun.git "$HOME/.codex/skills/codex-longrun"
chmod +x "$HOME/.codex/skills/codex-longrun/scripts/init-longrun.sh"
```

如果已经安装过：

```bash
cd "$HOME/.codex/skills/codex-longrun"
git pull
```

### Windows PowerShell

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.codex\skills" | Out-Null
git clone https://github.com/XuYuChen921/Codex-Longrun.git "$env:USERPROFILE\.codex\skills\codex-longrun"
```

如果已经安装过：

```powershell
Set-Location "$env:USERPROFILE\.codex\skills\codex-longrun"
git pull
```

## 安装到 Codex App

Codex App 同样读取本机的 skills 目录。把仓库放到：

```text
~/.codex/skills/codex-longrun
```

macOS 示例：

```bash
mkdir -p "$HOME/.codex/skills"
git clone https://github.com/XuYuChen921/Codex-Longrun.git "$HOME/.codex/skills/codex-longrun"
chmod +x "$HOME/.codex/skills/codex-longrun/scripts/init-longrun.sh"
```

如果你已经把仓库下载到了其他位置，也可以复制进去：

```bash
cp -R /path/to/codex-longrun "$HOME/.codex/skills/codex-longrun"
```

安装后重启 Codex App，或刷新 skill 列表。看到 `codex-longrun` 后即可使用。

## 在项目中初始化 Longrun

进入你的目标项目目录后运行：

```bash
bash "$HOME/.codex/skills/codex-longrun/scripts/init-longrun.sh" \
  --project-path . \
  --task "把这里换成要托管执行的具体任务"
```

Windows PowerShell：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.codex\skills\codex-longrun\scripts\init-longrun.ps1" -ProjectPath . -Task "把这里换成要托管执行的具体任务"
```

初始化会在目标项目写入：

```text
.codex/longrun/
AGENTS.md
```

`AGENTS.md` 中会追加一段受标记管理的 Longrun 协议，不会覆盖原有项目说明。

## Codex CLI 使用方法

在已初始化的项目目录中打开 Codex CLI，然后输入：

```text
Use $codex-longrun and execute the task in .codex/longrun/OBJECTIVE.md.
Continue until done criteria pass or a stop rule triggers.
```

也可以直接说中文：

```text
使用 $codex-longrun 托管执行这个任务，按 .codex/longrun 里的目标、计划、验证和停止规则持续推进。
```

恢复中断任务时：

```text
Use $codex-longrun to recover this task. Read .codex/longrun/HANDOFF.md first, then continue from the next action.
```

## Codex App 使用方法

1. 确认 skill 已安装到 `~/.codex/skills/codex-longrun`
2. 重启 Codex App 或刷新 skills
3. 打开目标项目目录
4. 先初始化 Longrun：

```text
使用 $codex-longrun 初始化当前项目，任务是：把这里换成你的长期任务。
```

5. 初始化后继续执行：

```text
使用 $codex-longrun 执行 .codex/longrun/OBJECTIVE.md 中的任务，直到完成标准通过或触发停止规则。
```

6. 如果上下文被压缩或中断，恢复时说：

```text
使用 $codex-longrun 恢复任务。先读 .codex/longrun/HANDOFF.md，再继续下一步。
```

## Longrun 文件说明

| 文件 | 用途 |
| --- | --- |
| `.codex/longrun/OBJECTIVE.md` | 目标、非目标、完成标准、人工确认点 |
| `.codex/longrun/PLAN.md` | 里程碑、验收标准、验证方式 |
| `.codex/longrun/STATUS.md` | 当前状态、最近验证、阻塞、下一步 |
| `.codex/longrun/VERIFY.md` | 项目验证命令和证据 |
| `.codex/longrun/DECISIONS.md` | 需要长期保留的决策 |
| `.codex/longrun/LOG.md` | 简洁执行日志 |
| `.codex/longrun/HANDOFF.md` | 下一次恢复用的交接信息 |
| `.codex/longrun/STOP_RULES.md` | 必须停止或询问用户的条件 |
| `.codex/longrun/RUNBOOK.md` | 执行循环说明 |

## 推荐工作流

1. 在目标项目初始化 Longrun
2. 补充或确认 `OBJECTIVE.md` 的完成标准
3. 让 Codex 使用 `$codex-longrun` 执行任务
4. Codex 每完成一个有意义步骤后更新状态和验证证据
5. 结束前 Codex 更新 `HANDOFF.md`
6. 下次从 `HANDOFF.md` 恢复

## 注意事项

- 这个 skill 不会替你绕过权限、凭证或人工确认。
- 遇到删除用户工作、生产部署、数据库迁移、密钥处理等高风险动作时，Codex 应按 `STOP_RULES.md` 停止并询问。
- 长任务的质量取决于 `OBJECTIVE.md` 和 `PLAN.md` 是否写清楚，建议先把完成标准写具体。

## License

MIT
