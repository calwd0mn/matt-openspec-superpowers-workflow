# dev-skills 仓库规则

- `skills/<name>/` 是本机个人开发技能的唯一事实来源，禁止只修改 `%USERPROFILE%/.codex/skills/` 或 `%USERPROFILE%/.gemini/config/skills/` 而不回写本仓库。
- 每次新增、重命名或修改 `skills/` 下的任何文件后，**必须立即运行**：
  `pwsh -NoProfile -ExecutionPolicy Bypass -File scripts/sync.ps1`
  将最新技能同步至 Codex 与 Antigravity 全局目录并完成 SHA256 哈希核对。
- 若重命名或删除技能目录，同步清理上述两个全局目标目录中的旧同名目录。
- Git 提交标题使用 `feat(module): 中文说明`。中文说明用简短的动宾短语概括改动带来的具体变化，例如 `feat(workflow): 支持按批次续接开发`。用「支持」「修复」「统一」等能描述实际变化的动词，避免使用「交付」「完成批次」等流程用语。正文用中文分点描述主要变更，需要追溯时在正文中记录 OpenSpec 变更名和批次编号。
