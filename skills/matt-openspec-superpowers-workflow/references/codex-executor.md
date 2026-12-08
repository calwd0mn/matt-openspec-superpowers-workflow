# Codex CLI Executor Contract (Hybrid Mode — Form A)

Use this contract when **Antigravity (Gemini)** acts as the main orchestrator (Stage 1 exploration, Stage 2 OpenSpec, Step 3.3 planning & plan review, Step 3.5 independent verification, Step 3.6 dual read-only review, Stage 4 archive) and delegates **Step 3.4 (`TDD Worker`)** and **Step 3.8 (TDD regression fixes)** to **Codex CLI** (`gpt-6.2-sol`, `model_reasoning_effort="high"`).

## 1. Wrapper Script & Binary Resolution

Invoke the bundled wrapper script from the skill directory (synced to `%USERPROFILE%\.gemini\config\skills\matt-openspec-superpowers-workflow\scripts\invoke-codex-worker.ps1`):

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass `
  -File "$env:USERPROFILE\.gemini\config\skills\matt-openspec-superpowers-workflow\scripts\invoke-codex-worker.ps1" `
  -WorkingDirectory "<batch-worktree-or-repo-root>" `
  -PromptFile "<scratch-prompt-file.md>" `
  -OutputFile "<scratch-last-message.md>" `
  -Model "gpt-6.2-sol" `
  -ReasoningEffort "high" `
  -Sandbox "workspace-write"
```

- **Binary resolution order**:
  1. `codex` in `PATH` (recommended permanent setup: `npm i -g @openai/codex`).
  2. Latest Codex Desktop bundled binary (`%LOCALAPPDATA%\OpenAI\Codex\bin\*\codex.exe`).
  3. Latest VS Code Codex extension binary (`%USERPROFILE%\.vscode\extensions\openai.chatgpt-*\bin\windows-x86_64\codex.exe`).
- **Prompt delivery**: Always write the task brief to a temporary UTF-8 prompt file (e.g., `.scratch/<feature>/codex-worker-prompt.md` or `$env:TEMP`) and pass `-PromptFile`, which pipes stdin (`-`) into `codex exec` to prevent Windows command-line escaping corruption.
- **Sandbox & approval mapping**: `codex exec --approve-for-me` already runs under `workspace-write` and conflicts with `-s/--sandbox`; therefore `invoke-codex-worker.ps1` passes `--approve-for-me` when `-Sandbox workspace-write` (default), and passes `-s <mode>` without `--approve-for-me` for other sandbox modes.
- **Extra writable dirs**: Only pass `-AddDir` if the worker legitimately needs write access outside the working directory (do **not** grant write access to external OpenSpec stores during Stage 3 TDD).

## 2. Mandatory Worker Prompt Contract

Every prompt sent to `codex exec` MUST include:

1. **Scope & Branch**: Active batch ID, current branch / worktree path, and the exact task ID(s) assigned to this clean-context run.
2. **Authoritative Inputs**: Paths to the approved implementation plan (`Plan Path`), confirmed OpenSpec delta specs & `design.md`, and relevant existing test files.
3. **TDD Discipline (`test-driven-development`)**:
   - For each behavior, write/run the failing test first and capture the exact RED failure output.
   - Implement the minimal production code to pass GREEN, then refactor while keeping tests green.
   - Never weaken, skip, or delete existing assertions to manufacture a pass.
4. **Boundaries**:
   - Do **not** edit OpenSpec specs, ADRs, or `tasks.md` batch status (orchestrator owns those).
   - Do **not** switch branches, merge to `main`/target branch, or force-push.
   - If a requirement/spec conflict or missing context blocks progress, stop immediately and report `NEEDS_CONTEXT` or `BLOCKED`.
5. **Required Final Output Block** (written to `-OutputFile` via `codex exec -o`):

```markdown
STATUS: DONE | DONE_WITH_CONCERNS | NEEDS_CONTEXT | BLOCKED
CHANGED_FILES:
- <path>
RED_EVIDENCE:
- <test command + concise observed failure before implementation>
GREEN_EVIDENCE:
- <test command + exit code + passing summary>
CONCERNS_OR_BLOCKERS:
- <none, or concrete issue / missing context / spec conflict>
```

## 3. Orchestrator Handling & Fallback Rules

- **Parse `-OutputFile`**: Read the structured `STATUS` block and feed it directly into Step 3.4's four-state triage (`DONE`, `DONE_WITH_CONCERNS`, `NEEDS_CONTEXT`, `BLOCKED`).
- **Independent Verification Still Mandatory**: Never treat Codex's `GREEN_EVIDENCE` as final completion proof — the Antigravity main agent MUST still run Step 3.5 (`verification-before-completion`) freshly in its own shell before Step 3.6 dual read-only review.
- **Single-Host Override (`--native`)**: When the user passes `--native` (e.g., `continue-dev --native`, `auto-dev --native`, `auto-dev --all --native`), skip Codex CLI dispatch and run Step 3.4 / 3.8 via Antigravity's standalone `self` subagent.
- **Error / Unavailability Policy**:
  - If `codex exec` exits non-zero, times out, fails authentication, or hits a sandbox/environment error: treat as `BLOCKED` (and trigger the Environment circuit breaker in `auto-dev`).
  - **Never silently fall back** to Antigravity's `self` subagent when Hybrid Mode (Codex execution) was explicitly requested; pause and report the exact CLI error, or ask the user before switching executor backends.
  - When Hybrid Mode is active by default (not explicitly pinned) and no Codex binary is installed, explicitly disclose the fallback to Antigravity `self` subagent before proceeding.
