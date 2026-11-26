# 依赖

| 来源 | 导入时的基线 | 使用范围 |
| --- | --- | --- |
| OpenSpec CLI | 本机 `1.16.0` | 项目初始化、Store 管理、产物状态、编写指令、同步与归档 |
| OpenSpec 技能 | `openspec-update-change` 的 `generatedBy` 为 `1.16.0` | 本仓库维护定制的 update-change。提案、探索、同步、归档使用环境生成的 `openspec-propose`、`openspec-explore`、`openspec-sync-specs`、`openspec-archive-change` |
| Superpowers | 本机插件缓存标识 `11c74d6b` | `writing-plans`、`test-driven-development`（`brainstorming` 按需单独使用） |
| Matt Pocock skills | 本机插件 `1.3.2` | `grilling`、`grill-with-docs`、`domain-modeling`、`setup-matt-pocock-skills` |
| Codex 和项目技能 | 取决于运行环境 | 子 agent、原生 review、项目审查技能（如 MHarness 的 `mharness-code-review`）。审查入口与降级方式由总入口定义 |

上游技能由其 CLI 或插件提供。OpenSpec 自带的 `openspec-apply-change` 可独立使用。总入口的开发阶段沿用 Superpowers 实施流程。

升级 OpenSpec 前，在目标项目运行 `openspec update --dry-run --json` 查看生成文件的变更计划。升级后，对照新上游版本检查定制版 `openspec-update-change` 的兼容性和差异，把确认的合并落到本仓库，再同步到使用它的位置。
