# 项目接入

## 安装个人技能

将本仓库 `skills/<name>/SKILL.md` 同步到 `%USERPROFILE%/.codex/skills/<name>/SKILL.md`。同步前检查目标是否还有未纳入本仓库的修改。同步后回读并用 `Get-FileHash` 比对源文件和目标文件。

若项目也有 `.agents/skills/openspec-update-change/SKILL.md`，检查并同步此副本，例如 MHarness。确认会话调用的入口实际包含决策清单、写前确认和写后覆盖检查。安装上游依赖见[依赖清单](dependencies.md)。

## 规格随代码仓库管理

1. 在目标项目运行 `openspec list --json` 检查 OpenSpec 根目录和已有变更。已有根目录时复用。新项目经确认后可运行 `openspec init --tools codex`，再检查生成技能与定制副本是否一致。
2. 检查 `AGENTS.md` 或 `CLAUDE.md` 和 `docs/agents/`。需要补齐配置时，在目标项目运行 Matt 的 `setup-matt-pocock-skills`，确认 issue tracker、领域文档布局和适用的 triage 规则。
3. 先做一次只读演练。用 `grill-me` 得到已确认的决策清单，再交给 `openspec-update-change`，核对每条决定的目标文件、章节和拟写内容。到达现有写入确认点后结束演练。

MHarness 已有本地 OpenSpec 根和 Matt 的项目配置。术语表、ADR 和项目审查规则由项目维护。

## 规格放在独立 OpenSpec Store

1. 用 `openspec store setup <id> --path <path>` 创建并注册本地 Store，或用 `openspec store register <path> --id <id>` 注册已有 Store。已有 Store 时先用 `openspec store list --json` 核对 id。
2. 同时记录目标代码仓库、Store ID 和 change 名。对适用命令沿用 `--store <id>`，例如 `openspec status --change "<name>" --json --store "<id>"`。从返回的 `changeRoot`、`planningHome` 和 `artifactPaths` 解析产物位置。
3. Store 持有 OpenSpec 规格、变更和归档。代码仓库持有分支、worktree、代码、测试、项目审查规则，以及默认的 Matt 配置、术语表和 ADR。交给子 agent 时提供两边路径。计划的默认落点是代码仓库的 `docs/superpowers/plans/`。
4. 先在测试 Store 验证 `list`、`status`、`instructions` 的作用范围。使用测试 change 验证文档更新和归档，并检查目标代码仓库的规格目录未被误写。

本仓库先管理技能源文件。仅当需要用 OpenSpec 跟踪本仓库自己的变更时，再为本仓库初始化 OpenSpec。
