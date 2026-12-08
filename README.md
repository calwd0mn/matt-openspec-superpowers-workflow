# dev-skills

个人开发技能的源仓库。使用 `matt-openspec-superpowers-workflow` 统筹 Matt 探索与决策溯源、OpenSpec 正式规格、Superpowers 实施计划审核、TDD、双独立只读审查和归档沉淀。

## 工作流总览

```text
[/grill-me 或 /matt-openspec-superpowers-workflow <feature>]
  │
  ▼
Stage 1: Matt（探索、断点续聊与消雾）
  自动读取已有 .scratch/<feature>/map.md 恢复基线，只追问 Fog（推翻旧决定时保留替代理由）
  ├── (中途暂停存盘) ──▶ 输入 checkpoint-map ──▶ 增量更新 Decisions-so-far 与 Fog 后干净退出
  ├── (继续消解 Fog) ──▶ 输入 continue-explore ──▶ 载入 map.md 基线，围绕剩余 Fog 继续追问
  │
  ▼ 用户确认决策清单 / 输入 continue-spec

Stage 2: OpenSpec（正式规格锁死）
  直接驱动 openspec CLI 按序生成 proposal.md / design.md / specs/ / tasks.md
  评审 tasks.md 的规格覆盖、依赖顺序与验收证据，按 Smart Zone 工作量预算（2–3 任务甜点、垂直切片优先、L 批强制预警）推荐交付批次
  │
  ▼ 用户确认任务与批次，输入 continue-dev / continue-dev <批次 ID>（交互模式）或 auto-dev [批次 ID] / auto-dev --all（自动模式）

Stage 3: Superpowers（逐批开发、验证与交付）
  新批次从最新目标分支开分支（auto-dev --all 使用独立集成总分支 feat/<change-name>，不触碰目标分支），同批续作复用批次分支
  writing-plans (docs/superpowers/plans/)
  ├── (交互模式可选审计划) ──▶ 输入 continue-plan-review ──▶ 独立只读子 Agent 审查计划后暂停审批
  ├── (auto-dev 自动门禁)  ──▶ 强制自动 Plan Review（最多自动修订 1 轮）──▶ 通过即自动进 TDD
  ▼ 计划放行
  子 Agent TDD 开发 → 主 Agent 独立验证 (verification-before-completion) → 固定 diff 快照双独立只读 Code Review
  ├── (交互模式)           ──▶ 暂停由用户决策并完成 TDD 修复闭环，验收通过获授权后逐批 squash 合入目标分支
  ├── (auto-dev 单批)      ──▶ Blocker/High 自动 TDD 修复与复验（上限 2 轮），停在合并前终审（ready-to-merge）
  └── (auto-dev --all)     ──▶ 每批清零 Blocker 后自动 squash 进集成总分支 feat/<change-name>，全部完成后停在 Stage 4 前（遇熔断即停）
  ├── (交互模式还有批次)   ──▶ 输入 continue-dev，从更新后的目标分支启动下一批
  │
  ▼ 所有批次已交付，代码、测试与规格对齐，检查术语和 ADR 溯源

Stage 4: OpenSpec Archive + 长期沉淀
  输入 continue-archive / $openspec-archive-change → 归档（支持无技能时 OpenSpec CLI 兜底）并沉淀 GLOSSARY.md / docs/adr/
```

## 设计思考与取舍

### 1. 为什么不单独使用全套 Superpowers、全套 Matt 或全套 OpenSpec？

把工程研发拆为四个不可缺少的维度——**决策溯源**、**持久规格**、**隔离施工**与**独立门禁**——单用任意一套体系都有明显的结构性盲区：

- **为什么不用“全套 Superpowers”**（`brainstorming → specs → writing-plans → TDD → review`）：
  1. **设计稿是按日期堆积的历史孤岛，缺少持久主规格（Living Spec）**：每次迭代生成一份 `YYYY-MM-DD-*-design.md`，后续变更推翻早期行为时旧稿不会合并更新，仓库中没有任何一份文档能代表“系统当前生效的完整行为契约”；
  2. **缺少跨变更的领域建模与否决溯源**：没有全项目统一的 `GLOSSARY.md` 和 `docs/adr/`，跨会话后新 Agent 容易把已否决方案重新翻出来推荐。
  - **取舍**：砍掉其孤岛式的 `specs/`，**只取下半场最硬核的** `writing-plans`**（面向无上下文子 Agent 的施工图）、强制 RED/GREEN TDD 证据链与双路独立只读审查**。
- **为什么不用“全套 Matt”**（`grill-me / wayfinder → write-a-prd → prd-to-issues → tdd`）：
  1. **Issue 是任务流，沉淀不出可持续演进的能力域契约**：垂直切片票据解决即关闭，缺少像 OpenSpec `openspec/specs/<capability>/spec.md` 那样按业务能力域持续汇总 `SHALL + WHEN/THEN Scenario` 的形式化主规格库；
  2. **编码执行与审查缺少重型工程门禁**：没有“冻结细粒度施工图并人工审批 → 上下文隔离的子 Agent 执行 → 固定 diff 快照跑双路高推理只读审查”的防退化机制，面对并发状态机、流式协议或持久化原子性等复杂系统容易漏掉竞态边界。
  - **取舍**：不用其 PRD/Issue 替代正式规格与施工图，**只取不可替代的头尾——前置用** `grill-me + map.md` **消雾追问并记下取舍，全周期用** `domain-modeling` **守住** `GLOSSARY.md` **与** `docs/adr/`。
- **为什么不用“全套 OpenSpec”**（`openspec-explore → openspec-propose → openspec-apply → openspec-archive`）：
  1. **前置探索缺少显式的累计决策单与迷雾追踪**：`openspec-explore` 偏自由发散讨论，不强制维护“已定决策 / 被否决方案及理由 / 剩余 `Fog`”，也没有术语一致性与 ADR 冲突挑战；
  2. `openspec-apply` **执行管控过宽，“既当运动员又当裁判员”**：同一个 Agent 照着粗粒度 `tasks.md` 边想边改、改完自评打勾，缺少前置文件级施工计划、严格 RED/GREEN 证据链与第三方只读审查门禁。
  - **取舍**：明确禁用 `openspec-apply`，**只用 OpenSpec 最核心的中枢能力——管理变更四件套（**`proposal / design / delta specs / tasks`**），并在归档时将增量规格自动合入持久主规格库（**`openspec/specs/`**）**。

| 核心工程诉求                      | 全套 Matt         | 全套 OpenSpec               | 全套 Superpowers | **本仓库组合 (**`Matt -> OpenSpec -> Superpowers`**)**   |
| :-------------------------- | :-------------: | :-----------------------: | :------------: | :-------------------------------------------------- |
| **前置消雾 & 否决理由溯源**           | **强**           | 弱（偏自由讨论）                  | 中（无长期溯源）       | **由 Matt 承担**（`grill-me` + `map.md`）                |
| **统一领域术语 & 长期 ADR**         | **强**           | 无                         | 无              | **由 Matt 承担**（`domain-modeling` + 节点自动提醒）           |
| **持久演进的系统主规格（Living Spec）** | 无（散落在已关闭 Issue） | **强**（Delta 合入 Main Spec） | 无（散落在历史日期文件）   | **由 OpenSpec 承担**（唯一正式规格真相源）                        |
| **细粒度施工图 & 严格 TDD 隔离执行**    | 弱               | 弱（`apply` 粗粒度自评）          | **强**          | **由 Superpowers 承担**（`writing-plans` + TDD 子 Agent） |
| **独立双路只读审查门禁**              | 无               | 无                         | **强**          | **由 Superpowers 承担**（项目审查 + 原生审查）                   |

### 2. 为什么 Stage 1 从 Superpowers `brainstorming` 改为 Matt，并移除 `docs/superpowers/specs/`？

- 早期流程在进入 OpenSpec 前先写一份 `docs/superpowers/specs/` 设计稿，随后再写 `openspec/changes/<name>/design.md` 与 `specs/`，造成**同一套设计重复写两遍**的维护负担。
- 改为 Matt 探索后，前置阶段只产出轻量、高密度的**已定决策清单（含取舍理由与否决方案）和剩余** `Fog`（落盘至 `.scratch/<feature>/map.md` 或对话汇总）。确认后直接生成 OpenSpec 正式产物；若仓库已有该主题的 `map.md`，工作流自动复用既定决策、只聚焦消除剩余 `Fog`，不再从头重复追问。

### 3. 为什么坚持“单向流转、单点真相”？

```text
.scratch/<feature>/map.md  ──▶  openspec/changes/<name>/  ──▶  GLOSSARY.md + docs/adr/
     （未立项探索草稿）              （变更期唯一正式真相源）         （跨变更长期术语与决策）
```

- **取舍**：放弃在 `map.md` 与 `openspec/` 之间双向同步。一旦正式立项，所有需求与设计调整统一通过 `openspec-update-change` 收口到 `openspec/`，不再回头重复维护 `map.md`；归档时也只抽提**跨变更、难逆转、含真实权衡**的结论进入 `docs/adr/` 与 `GLOSSARY.md`，不复制整份设计或任务清单。这样既保留完整的设计溯源链，又把文档维护成本压到最低。

### 4. 为什么采用“节点自动提醒 + 人工确认”来触发溯源沉淀？

- **不自动提醒**很容易在忙于交付时漏记决策，过几周新会话里的 Agent 又会把已否决的方案重新推一遍；**完全静默自动写入**则容易制造大量无价值的流水账 ADR。
- 因此在两个高价值收敛点——**探索/**`grill-me` **收敛时**与 **OpenSpec 归档前**（配合项目的 `AGENTS.md` 与 `openspec/config.yaml` 的 `operations.archive.guidance`）——自动检查并列出候选项，由人确认后再落盘。

### 5. 为什么 Stage 2 直接调用 `openspec` CLI，而不委托给 `openspec-propose` 技能？

- `openspec-propose` 作为独立端到端技能，开头会重新发起需求澄清，结尾则会把下一步导向 OpenSpec 自带的 `apply` 流程；如果在主编排工作流中途调用它，容易重复提问或劫持路由、偏离后续的 `continue-dev → Superpowers writing-plans + TDD` 门禁。
- 主工作流在 Stage 2 直接执行底层等价的 `openspec` CLI（`new change` → `status` → `instructions` → 按序编写四份产物 → 复查 `status`），既严格遵守 OpenSpec 的 `.openspec.yaml` 元数据与 `config.yaml` 规范，又把控制权牢牢留在主编排器内。

## 迭代历程

### v1（2026-11-25）：`Superpowers -> OpenSpec -> Superpowers` 基线闭环

- 初始化 `dev-skills` 源仓库，建立 `superpowers-openspec-superpowers-workflow`、`grill-me` 与定制版 `openspec-update-change`，串起“Superpowers 探索设计（`docs/superpowers/specs/`）→ OpenSpec 规格 → Superpowers `writing-plans` / TDD / 双路只读审查 → 归档”的端到端交付闭环，并纳入 Matt 的 `domain-modeling` 术语与 ADR 规范。
- **实践中发现的两个摩擦**：
  1. 探索阶段先写 `docs/superpowers/specs/`，进入 OpenSpec 后又要再写一遍 `design.md` 与 `specs/`，文档重复度高；
  2. `.scratch/<feature>/map.md`、`GLOSSARY.md` 与 `docs/adr/` 的设计溯源主要靠人手动触发，长链路开发中容易遗漏。

### v2（2026-11-27）：`Matt -> OpenSpec -> Superpowers` 探索去重与自动溯源

- **前置探索切换并更名为** `matt-openspec-superpowers-workflow`：Stage 1 改为 Matt 体系（`grill-me` + `domain-modeling` + `.scratch/<feature>/map.md`），移除主流程对 `docs/superpowers/specs/` 的前置要求；支持自动复用已有 `map.md` 的 `Decisions-so-far`、仅补聊 `Fog`，确认后直接进入 OpenSpec。
- **建立自动溯源触发机制**：在 `grill-me` 与主工作流的探索收敛节点、OpenSpec 归档前节点增加自动溯源检查，并在 [项目接入说明](docs/project-setup.md) 中补充 `AGENTS.md` 与 `openspec/config.yaml`（`operations.archive.guidance`）的配置规范，实现“未立项进 `map.md` → 已立项归 `openspec/` → 归档沉淀 `GLOSSARY.md` / `docs/adr/`”的单向闭环。
- **补齐断点续聊与全链路对称口令**：`grill-me` 与主工作流开场自动恢复既有 `.scratch/<feature>/map.md` 基线、推翻旧决定时强制保留替代理由，并新增 `checkpoint-map`（中途增量存盘退出）、`continue-explore`（从探索地图继续消雾）与 `continue-spec`（锁定探索进 OpenSpec），与 `continue-dev`、`continue-plan-review`、`continue-archive` 组成六段对称控制口令。

### v3（2026-12-03）：子技能冲突治理、双宿主落地补齐与结构重构

- **封堵子技能路由与落盘冲突**：显式覆盖 `writing-plans` 的 `Execution Handoff` 路由劫持与 `domain-modeling` 的 `CONTEXT.md` 默认路径/即时静默写入行为，并让 `openspec-update-change` 在主工作流内回流控制权而非推荐被禁用的 `openspec-apply-change`。
- **补齐 Antigravity 宿主断层**：主 Agent 在双路只读审查前显式固定并传递 diff 快照（适配无 shell 的 `research` 只读子 Agent）；明确 `TDD Worker` 默认 `Workspace="inherit"` 与 `share` 隔离合回契约；Stage 4 在缺少 `openspec-archive-change` 时提供 `openspec` CLI 归档兜底。
- **完善跨会话状态与修复闭环**：`tasks.md` 固化跨会话批次状态表（`Batch ID / Branch / Base Commit / Plan Path / Delivery Commit` 与细粒度可续跑子状态）；补齐代码审查后的 TDD 回归修复、主 Agent `verification-before-completion` 复验及高危改动复审闭环；将控制口令写入技能 `description` 提升跨会话接力命中率。
- **新增 Stage 3 一键自动化开发口令（`auto-dev` / `auto-dev --all`）**：严格限定在已确认 Stage 2 规格后的 Stage 3 区间运行；以强制 `Plan Reviewer` 门禁（最多自动修订 1 轮）+ 双路 Review Blocker/High 自动 TDD 修复（上限 2 轮）替代中间人工停顿，并设 5 条硬熔断器；`auto-dev` 默认停在合并前终审，`auto-dev --all` 将各批 squash 进集成总分支 `feat/<change-name>` 而不触碰 `main`，全批完成后停在 Stage 4 归档前。
- **补齐批次工作量预算、薄施工图与 Worker 四态分诊**：融合 GSD `2–3` 任务 Smart Zone 预算（软上限 `4` 任务 / `8` 文件、高风险任务加权、`L` 批强制告警并给拆法）、Matt 垂直切片（曳光弹）优先拆分策略、`writing-plans` 薄施工图约定（锁文件与接口边界、把真实编码权还给 TDD）以及 Superpowers `DONE / DONE_WITH_CONCERNS / NEEDS_CONTEXT / BLOCKED` 四态分诊，防止单批过载与上下文退化。
- **支持混合双模型执行拓扑（形态 A：Gemini 方案 → Codex 执行 → Gemini 审查）**：在主工作流内以执行后端方式嵌入 Hybrid 模式——Antigravity（Gemini）默认统筹 Stage 1/2、薄施工图、`Plan Reviewer`、独立验收与双路只读审查，Step 3.4 `TDD Worker` 与 Step 3.8 回归修复通过 `scripts/invoke-codex-worker.ps1` 非交互式调度 `codex exec`（`gpt-6.2-sol`，`model_reasoning_effort="high"`，自动探测 `PATH`、Codex Desktop 或 VS Code 扩展自带的 `codex.exe`）；需要切回纯 Antigravity 单路时可在 `continue-dev` / `auto-dev` / `auto-dev --all` 后附加 `--native`；同时将 Codex 宿主下的 `TDD Worker` 编程模型一并升级为 `gpt-6.2-sol`。
- **结构去重与同步脚本加固**：将 Stage 1 探索协议与 `.scratch/<feature>/map.md` 最小模板收口到 `grill-me` 单一事实源；主工作流重构为“口令路由表 + 角色槽位映射表 + 分 Stage 结构”；`scripts/sync.ps1` 升级为镜像同步 + 文件集合/SHA256 双重校验并自动清理已移除的旧技能目录。

## 技能清单

| 技能 | 用途 |
| --- | --- |
| `matt-openspec-superpowers-workflow` | 串起 Matt 探索、OpenSpec 规格、Superpowers 施工审查与归档溯源，管理口令路由、子技能边界、跨会话状态与决策回流 |
| `grill-me` | Stage 1 探索协议唯一事实源：按轮追问、维护 `map.md` 最小模板与累计决策清单，收敛时自动检查探索地图与领域溯源 |
| `openspec-update-change` | 将已确认决定落实到已有 OpenSpec 规划产物，支持工作流感知路由，并检查覆盖与一致性 |

在 `skills/<name>/SKILL.md` 修改源文件，再按[项目接入说明](docs/project-setup.md)同步到 Codex 与 Antigravity。上游工具与技能版本见[依赖清单](docs/dependencies.md)。
