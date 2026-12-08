# 依赖

| 来源 | 导入时的基线 | 使用范围 |
| --- | --- | --- |
| OpenSpec CLI | 本机 `1.16.0` | 项目初始化、Store 管理、产物状态、编写指令、校验、同步与归档 |
| OpenSpec 技能 | `openspec-update-change` 的 `generatedBy` 为 `1.16.0` | 本仓库维护定制版 `openspec-update-change`。归档优先使用环境中的 `openspec-archive-change` / `openspec-sync-specs`，缺失时由主工作流直接回退至 OpenSpec CLI 归档 |
| Superpowers | 本机插件缓存标识 `11c74d6b` | `writing-plans`、`test-driven-development`、`verification-before-completion`（`brainstorming` 仅按需单独使用） |
| Matt Pocock skills | 本机插件 `1.3.2` | `grilling`、`grill-with-docs`、`domain-modeling`、`setup-matt-pocock-skills` |
| Codex / Antigravity 和项目技能 | 取决于运行环境 | 子 agent、原生 review、项目审查技能（如 MHarness 的 `mharness-code-review`）。审查入口、diff 快照传递与降级方式由总入口定义 |

上游技能由其 CLI 或插件提供。OpenSpec 自带的 `openspec-apply-change` 可独立使用；在 `matt-openspec-superpowers-workflow` 中由 Superpowers 实施流程替代。

## 定制版 `openspec-update-change` 相对上游 `1.16.0` 的增量说明

升级 OpenSpec 前，在目标项目运行 `openspec update --dry-run --json` 查看生成文件的变更计划。升级后对照新上游版本做三方合并时，重点保留以下四处定制逻辑：

1. **Step 3 决策清单提取**：从前置讨论（如 `grill-me`）中提取接口字段语义、类型约束、执行顺序、失败分支与权衡取舍，并将未决事项单独列出。
2. **Step 4 决策→文件/章节映射**：按活动 schema 路径把每条已确认决定映射到具体文件与章节，区分已覆盖、拟修改与因产物缺失而延后的项。
3. **Step 5 表格化写前确认与写后复核**：写入前以 `decision → file/section → proposed wording or coverage status` 呈现供用户确认；写入后重读受影响产物核对覆盖与跨文档一致性。
4. **Step 6 与 Guardrails 工作流感知路由**：在 `matt-openspec-superpowers-workflow` 中被调用时，不再推荐 `$openspec-apply-change`，而是把控制权交回主工作流的决策回流与批次执行流程；独立使用时保留原有提示。

合并确认后回写本仓库 `skills/openspec-update-change/SKILL.md`，再运行 `scripts/sync.ps1` 同步并核对哈希。
