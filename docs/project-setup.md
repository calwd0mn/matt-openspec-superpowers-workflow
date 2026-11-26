# 项目接入

## 安装个人技能

运行 `pwsh -NoProfile -ExecutionPolicy Bypass -File scripts/sync.ps1`，自动将本仓库 `skills/<name>/` 同步到 `%USERPROFILE%/.codex/skills/<name>/`（Codex）以及 `%USERPROFILE%/.gemini/config/skills/<name>/`（Antigravity，使用真实目录以便 `/` 斜杠菜单正常扫描识别），并逐文件校验 SHA256 哈希。本仓库同时配有 `AGENTS.md`（约束 AI 修改后自动执行同步）与 `.git/hooks/post-commit`（手动提交后自动触发同步）；新克隆仓库时若需恢复 Git 钩子，将同一调用写入 `.git/hooks/post-commit` 即可。

首次接入 Antigravity 时，将配套依赖技能整目录复制到 `%USERPROFILE%/.gemini/config/skills/` 下（来自 `~/.codex/skills` 的 `domain-modeling`、`grilling`、`grill-with-docs`，以及来自 `~/.claude/skills` 的 `writing-plans`、`test-driven-development`、`verification-before-completion`）。

若项目也有 `.agents/skills/openspec-update-change/SKILL.md`，检查并同步此副本，例如 MHarness。确认会话调用的入口实际包含决策清单、写前确认和写后覆盖检查。安装上游依赖见[依赖清单](dependencies.md)。

## 新项目初始化

| 依赖 | 入口 | 运行位置与时机 |
| --- | --- | --- |
| Superpowers | Codex App 的 Plugins 中安装 Superpowers，或在 Codex CLI 用 `/plugins` 搜索并安装 | Codex 环境安装一次。已安装时检查 `superpowers:writing-plans` 和 `superpowers:test-driven-development` 可用（`brainstorming` 仅按需单独使用）。实施计划由 `writing-plans` 首次写入时创建，项目无需单独运行 init。 |
| Matt Pocock skills | 在 Codex 安装或启用 Matt Pocock 插件，然后在目标项目会话调用 `setup-matt-pocock-skills` | 插件在 Codex 环境提供，setup 按项目运行。检查已有约定，确认问题跟踪、领域文档布局和适用的 triage 配置后写入。已有配置时复用。 |
| OpenSpec | 先运行 `openspec --version` 和 `openspec list --json`。本地模式未初始化时运行 `openspec init --tools codex` | 在目标项目根目录运行。独立 Store 模式走下方的创建或注册流程。初始化后核对生成的 OpenSpec 技能，再同步本仓库定制的 `openspec-update-change`。 |

三套依赖就绪后，按上面的说明同步个人技能，然后从目标代码仓库调用 `$matt-openspec-superpowers-workflow`。

## 项目文件从哪里来

| 路径 | 来源与创建时机 |
| --- | --- |
| `AGENTS.md` 或 `CLAUDE.md` 的 Agent skills 段落、`docs/agents/` | Matt 的 setup 写入项目约定。包括 `issue-tracker.md`、`domain.md`，以及适用时的 `triage-labels.md`。其他 `docs/` 内容按项目自己的约定维护。 |
| `.scratch/<feature>/` | Matt 的 setup 可选用本地 Markdown 作为 issue tracker，并在 `docs/agents/issue-tracker.md` 记录规则。探索阶段记录 `map.md`（`Decisions-so-far` 与 `Fog`）和按需创建的 issue；转为正式 OpenSpec 变更后标明关联位置，不再重复维护两份正式规格。 |
| `GLOSSARY.md`、`docs/adr/` | Matt setup 确定领域文档布局。按布局使用 `domain-modeling` 记录已确认的术语和长期架构决定，首次有实际内容时创建。 |
| `docs/superpowers/plans/` | Superpowers 的 `writing-plans` 在实施计划阶段写入（探索与决策收敛由 Matt + OpenSpec 承担，主流程不再重复写 `docs/superpowers/specs/`）。 |
| `openspec/` | 本地模式由 `openspec init` 建立根目录，后续 OpenSpec 工作流写入规格和变更。独立模式的规格和变更写入所选 Store。 |

## 规格随代码仓库管理

1. 按上方初始化说明检查 OpenSpec 根目录、已有变更和 Matt 项目配置。已有配置时直接复用。
2. 先做一次只读演练。用 `grill-me` 得到已确认的决策清单，再交给 `openspec-update-change`，核对每条决定的目标文件、章节和拟写内容。到达现有写入确认点后结束演练。

MHarness 已有本地 OpenSpec 根和 Matt 的项目配置。术语表、ADR 和项目审查规则由项目维护。若希望在探索收敛与 OpenSpec 归档时自动触发设计溯源提醒，可在项目 `AGENTS.md` 中配置触发时机，并在 `openspec/config.yaml` 的 `operations.archive.guidance` 中配置归档前术语表/ADR 检查提示。

## 规格放在独立 OpenSpec Store

1. 用 `openspec store setup <id> --path <path>` 创建并注册本地 Store，或用 `openspec store register <path> --id <id>` 注册已有 Store。已有 Store 时先用 `openspec store list --json` 核对 id。
2. 同时记录目标代码仓库、Store ID 和 change 名。对适用命令沿用 `--store <id>`，例如 `openspec status --change "<name>" --json --store "<id>"`。从返回的 `changeRoot`、`planningHome` 和 `artifactPaths` 解析产物位置。
3. Store 持有 OpenSpec 规格、变更和归档。代码仓库持有分支、worktree、代码、测试、项目审查规则，以及默认的 Matt 配置、术语表和 ADR。交给子 agent 时提供两边路径。计划的默认落点是代码仓库的 `docs/superpowers/plans/`。
4. 先在测试 Store 验证 `list`、`status`、`instructions` 的作用范围。使用测试 change 验证文档更新和归档，并检查目标代码仓库的规格目录未被误写。

本仓库先管理技能源文件。仅当需要用 OpenSpec 跟踪本仓库自己的变更时，再为本仓库初始化 OpenSpec。
