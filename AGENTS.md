# dev-skills 仓库规则

- `skills/<name>/` 是本机个人开发技能的唯一事实来源，禁止只修改 `%USERPROFILE%/.codex/skills/` 或 `%USERPROFILE%/.gemini/config/skills/` 而不回写本仓库。
- 每次新增、重命名或修改 `skills/` 下的任何文件后，**必须立即运行**：
  `pwsh -NoProfile -ExecutionPolicy Bypass -File scripts/sync.ps1`
  将最新技能同步至 Codex 与 Antigravity 全局目录并完成 SHA256 哈希核对。
- 若重命名或删除技能目录，同步清理上述两个全局目标目录中的旧同名目录。
