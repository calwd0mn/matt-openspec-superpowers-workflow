---
name: matt-openspec-superpowers-workflow
description: Use when the user explicitly wants this workflow, wants Matt exploration and decision traceability before OpenSpec artifacts, is confirming or continuing tasks that this workflow already generated, or issues workflow continuation commands (checkpoint-map, continue-explore, continue-spec, continue-dev, continue-plan-review, auto-dev, continue-archive).
---

# Matt -> OpenSpec -> Superpowers Workflow

Use this standalone orchestrator when feature delivery should follow a calm, rigorous four-stage sequence:

1. **Stage 1 (Matt)**: Explore, eliminate `Fog`, and converge settled decisions (`grill-me`, `domain-modeling`, `.scratch/<feature>/map.md`).
2. **Stage 2 (OpenSpec)**: Lock behavior via OpenSpec CLI, review `tasks.md`, and confirm delivery batches.
3. **Stage 3 (Superpowers)**: Per batch — plan, approve (optional plan review), TDD develop, independently verify, run dual read-only code reviews, fix, and squash-deliver.
4. **Stage 4 (Archive & Traceability)**: Check glossary/ADR candidates and archive the aligned OpenSpec change.

This is an explicit opt-in workflow. Do not use it by default: only activate it when the user explicitly requests it, names `$matt-openspec-superpowers-workflow` / `/matt-openspec-superpowers-workflow`, issues one of its continuation commands for an active change, or a repository policy requires it. If this workflow already produced `tasks.md` and the next turn confirms, revises, or continues those tasks, keep this workflow active even if the skill name is not repeated.

If `.superpowers-memory/` exists in the repository, read it at the start and update `CURRENT_STATE.md` plus a short session journal entry before finishing.

## Command routing table

| Command | Precondition | Action / Jump to | Pause / Exit state |
| --- | --- | --- | --- |
| `checkpoint-map` | Active Stage 1 exploration | Incrementally save `Decisions-so-far`, `Superseded`, and `Fog` to `.scratch/<feature>/map.md` (per `grill-me`) | Clean pause; do not enter Stage 2 |
| `continue-explore` | Existing `.scratch/<feature>/map.md` with open `Fog` | Reload `Decisions-so-far`, check repo drift, resume `grill-me` on remaining `Fog` | Pause on next round or convergence; do not enter Stage 2 |
| `continue-spec` | Stage 1 exploration converged / confirmed | Lock settled decisions, link change in `map.md` if configured, run **Stage 2** | Pause after `tasks.md` review & batch recommendation |
| `continue-dev` / `continue-dev <batch-id>` (`--native`) | Confirmed `tasks.md` + batch table; batch prerequisites delivered | Start or resume eligible batch in **Stage 3** (branch → `writing-plans`; pass `--native` on Antigravity to force standalone `self` worker instead of Codex CLI) | Pause after writing plan for human approval |
| `continue-plan-review` | Plan written and awaiting approval | Dispatch `Plan Reviewer` against OpenSpec artifacts and `tasks.md` | Remain paused for explicit plan approval (review ≠ approval) |
| `auto-dev` / `auto-dev <batch-id>` (`--native`) | Confirmed Stage 2 artifacts + `tasks.md` batch table; prerequisites delivered | Run **Stage 3 Automated Mode** for one batch (`3.1 → 3.8` with mandatory `Plan Reviewer` gate + bounded Blocker auto-fix; `--native` forces standalone Antigravity worker) | Pause at `3.9` (`ready-to-merge`) on batch branch before target-branch merge, or earlier on circuit breaker |
| `auto-dev --all` (`--native`) | Confirmed Stage 2 artifacts + `tasks.md` batch table | Run **Stage 3 Automated Mode** across all remaining batches onto integration branch `feat/<change-name>` (never touching target branch; `--native` forces standalone Antigravity worker) | Pause before Stage 4 (`main`/target merge + traceability + `continue-archive`), or earlier on circuit breaker |
| `continue-archive` (or `$openspec-archive-change` / `/openspec-archive-change`) | All batches delivered; code, tests, specs aligned; traceability check done | Run **Stage 4** archive and sync main specs | Complete & report archive summary |

## Runtime adaptation & sub-skill overrides

Keep every approval gate and verification rule identical across hosts; adapt only tool/subagent mechanics:

- **Skill loading**: Use the `Skill` tool when available; otherwise read the matching `SKILL.md` (`read_file` on Antigravity or catalog lookup on Codex). Support both prefixed and bare names (`grill-me`/`grilling`, `mattpocock-skills:domain-modeling`/`domain-modeling`, `superpowers:writing-plans`/`writing-plans`, `superpowers:test-driven-development`/`test-driven-development`, `superpowers:verification-before-completion`/`verification-before-completion`).
- **Subagent role mapping**:

| Role | Codex | Antigravity (Standalone) | Hybrid (`Antigravity + Codex CLI`, Form A) |
| --- | --- | --- | --- |
| `Plan Reviewer` | Read-only subagent, `gpt-6.2-sol`, reasoning `high` | `invoke_subagent(TypeName="research", Model="inherit")` | `invoke_subagent(TypeName="research", Model="inherit")` (Gemini) |
| `TDD Worker` | Dev subagent, `gpt-6.2-sol`, reasoning `high` | `invoke_subagent(TypeName="self", Model="inherit", Workspace="inherit")` | `codex exec` (`gpt-6.2-sol`, reasoning `high`) via `references/codex-executor.md` |
| `Code Reviewer 1` | Read-only subagent, `gpt-6.2-sol`, reasoning `high` (project review skill, or project instructions + specs) | `invoke_subagent(TypeName="research", Model="inherit")` (project review skill, or project instructions + specs) | `invoke_subagent(TypeName="research", Model="inherit")` (Gemini — project review skill, or project instructions + specs) |
| `Code Reviewer 2` | Codex native review (or read-only `gpt-6.2-sol` `high` fallback) | Parallel `invoke_subagent(TypeName="research", Model="inherit")` (general defects, edge cases, spec conformance) | Parallel `invoke_subagent(TypeName="research", Model="inherit")` (Gemini — general defects, edge cases, spec conformance) |

- **Hybrid Form A rule (Gemini plan → Codex execute → Gemini review)**: On Antigravity, when `codex` CLI is available (auto-discovered from `PATH`, Codex Desktop, or VS Code extension via `scripts/invoke-codex-worker.ps1`), use **Hybrid Form A** by default: Antigravity (Gemini) owns Stage 1/2, Step 3.3 (`writing-plans` + `Plan Reviewer`), Step 3.5 (independent verification), Step 3.6 (fixed-diff dual read-only review), and Stage 4, while Step 3.4 (`TDD Worker`) and Step 3.8 (non-trivial TDD regression fixes) are dispatched non-interactively to `codex exec` (`gpt-6.2-sol`, `model_reasoning_effort="high"`) following `references/codex-executor.md`. Pass **`--native`** (e.g., `continue-dev --native`, `auto-dev --native`, `auto-dev --all --native`) to force the standalone Antigravity `self` subagent path for the current run. If Hybrid execution is explicitly requested and `codex` fails or is unavailable, pause and report the error rather than silently falling back; if not explicitly pinned and no Codex binary is installed, explicitly disclose the fallback to Antigravity `self` subagent.

- **Antigravity workspace rule**: Prefer preparing the batch branch or repo-local worktree in the main agent and running `TDD Worker` with `Workspace="inherit"` so uncommitted specs/plans remain visible and outputs land directly on the batch branch. If `Workspace="share"` is explicitly chosen for isolation, ensure required specs/plans are committed or copied into the shared worktree first, and merge the worker's commits back to the batch branch before Step 3.5 verification.
- **Sub-skill overrides (preventing upstream routing/write conflicts)**:
  - **`domain-modeling`**: Use its term-challenging, concrete edge-case scenarios, and 3-part ADR criteria, but **override** its `CONTEXT.md` default filename and immediate-inline-write habit — always follow the repository's configured domain layout (e.g. `GLOSSARY.md`) and ask user confirmation before writing.
  - **`writing-plans`**: Use its file mapping, bite-sized task breakdown, verification commands, and self-review, but **override** (a) its header `REQUIRED SUB-SKILL` directive and final `Execution Handoff` menu — never route to `subagent-driven-development` or `executing-plans`; always pause at Step 3.3 in interactive mode (or enter the `Plan Reviewer` gate in `auto-dev`) — and (b) its mandate to pre-write full production code in every step: prefer a **thin implementation blueprint** (exact file paths, module/interface boundaries, ordered TDD behavior/test scenarios, and exact test commands; include inline snippets only for subtle algorithms or tricky edge-case contracts) so `TDD Worker` genuinely grows production code via Red-Green-Refactor instead of copy-pasting.
  - **`openspec-update-change`**: When invoked inside this workflow, return control here after updating artifacts instead of suggesting `openspec-apply-change`.

## Inputs by stage

The main agent passes all applicable inputs to subagents, including the **exact same fixed diff snapshot** to both code reviewers.

| Stage | Read | Use |
| --- | --- | --- |
| Stage 1 (Exploration) | Configured glossary & `docs/adr/`, existing `.scratch/<feature>/map.md`, current main specs, relevant code | Align terminology, reuse settled decisions, focus on `Fog`, separate expected vs current behavior. |
| Stage 2 (OpenSpec & Batches) | Confirmed decision list (`map.md` if present), current main specs, change artifacts, relevant ADRs | Capture behavior deltas, rationale, missing scenarios/failure paths, dependencies, and verifiable batches. |
| Stage 3 (Plan & Plan Review) | Confirmed delta specs, design, selected batch in `tasks.md`, relevant code & tests | Verify scenario coverage, design constraints, and runnable test commands. |
| Stage 3 (TDD & Code Review) | Approved plan, change specs, relevant code & tests, plus the fixed batch diff snapshot | Plan = execution order; specs = expected behavior; code/tests = actual evidence. |

Glossary governs domain terms; ADRs govern enduring architectural rationale; OpenSpec governs expected behavior (a confirmed delta spec modifies only the main-spec clauses it explicitly touches).

## Decision capture and feedback

- Check design traceability proactively at two convergence points: when Stage 1 pauses/converges and before Stage 4 archiving.
- Before an OpenSpec change exists, `.scratch/<feature>/map.md` holds `Decisions-so-far`, `Superseded`, and `Fog`. Once the change is created, record the linked change path in `map.md` and treat `openspec/` as the single source of truth — never duplicate formal specs back into `map.md`.
- Map each confirmed decision to its proper artifact without duplicating prose across documents: behavior/scenarios → delta specs; change-specific alternatives & rationale → `design.md`; scope/execution → `proposal.md` & `tasks.md`; file-level steps → implementation plan.
- If a plan, implementation, or review finding conflicts with specs or challenges an ADR, stop and reconcile via `openspec-update-change` (obtaining user confirmation before writing), then re-align the plan and domain docs before resuming. Updating artifacts does not complete resulting code/verification work — flag it explicitly.

## Workflow

### Stage 1: Matt exploration & decision convergence

1.1. Inspect repository context before proposing solutions: relevant domain documents (glossary, `docs/adr/`), main specs, and any matching `.scratch/<feature>/` directory (`map.md`, `findings.md`, `issues/`).
1.2. Follow **`grill-me`** as the single source of truth for Stage 1 exploration protocol (loading existing `Decisions-so-far`, reporting baseline vs remaining `Fog`, tracking concrete decisions and `Superseded` rationale, handling `checkpoint-map` / `continue-explore` / `continue-spec`, and running the convergence traceability check). Use `domain-modeling` (with the override above) whenever domain terms or enduring architectural choices need sharpening. Compare 2–3 approaches with a recommendation when trade-offs matter.
   - If the user asks to study another product's implementation first, investigate and report evidence while direction is open. **Once the user confirms a direction after reference-product research (including when confirmation arrived in an earlier turn), explicitly load and apply `grill-me` (or `grilling`) before asking the next design question or presenting a final decision list.**
1.3. Once exploration converges, present the final settled decision list and any remaining `Fog` (offering to update `.scratch/<feature>/map.md` if configured). Do **not** write a duplicate `docs/superpowers/specs/` draft.
1.4. Ask the user to confirm the final decision list before entering Stage 2; accept **`continue-spec`** to lock exploration and proceed.

### Stage 2: OpenSpec formal specification & batch recommendation

2.1. Only after explicit confirmation or `continue-spec`, derive or confirm a kebab-case `<change-name>`. Run `openspec list --json` (append `--store "<id>"` whenever using a registered store, and keep it sticky on all applicable OpenSpec commands). If the change does not exist, scaffold it with `openspec new change "<change-name>"` — never hand-create `openspec/changes/<change-name>/`. If `.scratch/<feature>/map.md` exists, record the linked OpenSpec change location. Drive `openspec` CLI directly in Steps 2.1–2.5; do **not** invoke standalone `openspec-propose`.
2.2. Run `openspec status --change "<change-name>" --json` to inspect artifact order.
2.3. Before writing each artifact, run `openspec instructions <artifact> --change "<change-name>" --json`.
2.4. Complete artifacts in dependency order (`proposal.md` → `design.md` → `specs/.../spec.md` → `tasks.md`).
2.5. Re-run `openspec status --change "<change-name>" --json` until all required planning artifacts are ready. Do **not** enter OpenSpec apply.
2.6. Review `tasks.md` against confirmed delta specs, `design.md`, and applicable main specs: check scenario coverage, affected callers, migration/failure paths, dependency order, and verifiable completion criteria. Report actionable gaps and fix `tasks.md` (using Decision capture and feedback if confirmed artifacts must change).
2.7. Recommend delivery batches from the reviewed checklist with explicit **workload budgeting and vertical slicing**:
   - For each batch, specify ID, `Size` (`S` / `M` / `L` with task count & estimated core files), task IDs, observable outcome, prerequisite batches, and acceptance checks. Keep implementation, regression tests, and review fixes for the same outcome together.
   - **Smart-zone sizing budget**: target **`2–3` tasks and ≤ `5–6` core files** (`M`, recommended sweet spot) so planning, TDD, and dual Code Review stay crisp without context rot or diff blindness; treat **`4` tasks / `8` core files** as the soft upper bound. Tasks involving concurrency/state machines, data migration/persistence atomicity, breaking protocol/interface changes, or cross-module refactors count double (**`1–2` tasks** merit a dedicated batch).
   - **Vertical slicing first**: if a single user-facing outcome exceeds the soft cap, split by thin end-to-end vertical slices (Batch 1 = thin tracer bullet proving the path, subsequent batches = incremental scenarios, edge cases, and recovery) rather than pure horizontal layers; only carve a small shared-contract foundation batch first when unavoidable. Every batch must leave the repository green and independently verifiable.
   - **Oversized-batch warning**: label batches `S` (1–2 tasks, ~1–3 core files), `M` (2–3 tasks, ~3–6 core files), or `L` (exceeds soft cap or mixes multiple high-risk changes). Never silently bundle an `L` batch — explicitly flag it with a proposed split (or justify tight coupling if unsplittable) for the user's decision.
2.8. Ask the user to confirm the reviewed checklist and batch boundaries together. Record the confirmed batch table in `tasks.md` with cross-session tracking fields (`Batch ID | Size | Tasks | Prerequisites | Status | Branch | Base Commit | Plan Path | Delivery Commit`) using explicit resumable states (`pending`, `planning`, `plan-reviewed`, `developing`, `verified`, `reviewing`, `ready-to-merge`, `delivered`, or `paused:<reason>`), and pause for `continue-dev` or `auto-dev`.

### Stage 3: Superpowers per-batch planning, TDD, verification & review

3.1. On **`continue-dev`** (next eligible pending batch) or **`continue-dev <batch-id>`**, verify prerequisites are delivered (if blocked, report the unmet prerequisite and pause). Do not route through OpenSpec apply.
3.2. Inspect existing worktree state and preserve unrelated changes. For a new batch, branch from the latest target-branch commit (e.g., `feat/<change-name>-<batch-id>`) and persist `Branch`, `Base Commit`, and `Status: in-progress` into `tasks.md`'s batch table; when resuming an in-progress batch, reuse its recorded branch and `Base Commit`. Prefer a repo-local worktree for non-trivial/risky batches and ensure confirmed OpenSpec files are accessible there.
3.3. Main agent uses `writing-plans` (with the thin-blueprint and handoff overrides above) to write `docs/superpowers/plans/YYYY-MM-DD-<topic>.md` scoped to the selected batch and grounded in confirmed OpenSpec specs and `tasks.md` (record `Plan Path` in `tasks.md`). Lock exact files, module/interface boundaries, ordered TDD test scenarios, and exact verification commands — without forcing redundant boilerplate production code to be pre-written before TDD. **Pause for human review and explicit plan approval** (in interactive mode).
   - At this pause, accept **`continue-plan-review`** to dispatch `Plan Reviewer` against OpenSpec specs and `tasks.md`, report findings, and remain paused for explicit approval (`continue-plan-review` does not approve the plan).
3.4. After explicit plan approval (or automated `Plan Reviewer` pass in `auto-dev`), dispatch `TDD Worker` following `test-driven-development`: for each behavior, run the test first to confirm expected RED failure, write minimal GREEN implementation, re-run green, and refactor, recording RED/GREEN evidence. For multi-task batches, prefer sequential clean-context `TDD Worker` runs on the same batch branch (one per logical task or tight pair) to prevent context drift and TDD erosion. Require `TDD Worker` to report a structured status (`DONE`, `DONE_WITH_CONCERNS`, `NEEDS_CONTEXT`, or `BLOCKED`) and triage accordingly:
   - **`DONE`**: proceed to Step 3.5 verification.
   - **`DONE_WITH_CONCERNS`**: inspect concerns before proceeding; resolve correctness/scope doubts immediately and carry architectural/maintainability notes into review.
   - **`NEEDS_CONTEXT`**: supply the missing files/contracts and re-dispatch.
   - **`BLOCKED`**: never blindly retry unchanged — if context is missing, provide it; if a task is too large, split it into smaller clean-context sub-tasks; if reasoning is insufficient, escalate capability if available; if the plan/spec is flawed, reconcile or pause for the user (triggering a circuit breaker in `auto-dev`).
3.5. After development finishes, the main agent independently runs the batch's acceptance checks following `verification-before-completion` (fresh command execution, full output inspection, exit code verified).
3.6. Automatically run **two independent read-only reviews** (`Code Reviewer 1` and `Code Reviewer 2`) against the **exact same fixed batch diff snapshot** from the recorded `Base Commit` (including uncommitted batch work, excluding unrelated pre-existing changes):
   - Before dispatch, the main agent generates and pins the diff snapshot (e.g., writing `git diff <Base Commit>` plus any new untracked batch files into a temporary scratch diff file or passing the exact snapshot text) along with changed file paths and OpenSpec paths, so sandboxed read-only reviewers without shell access (such as Antigravity `research`) inspect the identical diff without drift.
   - Report the actual review entry points used and disclose any fallback.
3.7. Consolidate and deduplicate both reviews' findings; report blockers, verification evidence, and review gaps, then **pause** for the user to decide which items to fix.
3.8. **Review fix closure**: For items the user chooses to fix, implement fixes with TDD regression tests (`TDD Worker`, or main agent for trivial one-liners), then have the main agent re-run fresh acceptance verification (`verification-before-completion`). If fixes touch Blocker or architectural logic, run a targeted follow-up review on the updated diff snapshot unless the user explicitly waives re-review.
3.9. Once review findings are resolved and fresh acceptance checks pass, update `tasks.md` checkboxes and batch status. With authorization and under repository commit/merge rules, squash the batch into one commit on the target branch while retaining the batch branch and its original commits; record `Delivery Commit` in `tasks.md`. Report the delivery commit (or pending merge status). If batches remain, pause for `continue-dev` (next batch branches from the updated target branch).

### Stage 3 Automated Mode (`auto-dev` / `auto-dev --all`)

Automated execution applies **strictly inside Stage 3** after Stage 2 OpenSpec artifacts and the `tasks.md` batch table are explicitly confirmed. Never auto-run Stage 1 exploration, Stage 2 specification approval, target-branch merges (`main`), or Stage 4 archiving.

- **Resumability**: Persist substep transitions into `tasks.md`'s batch table (`planning` → `plan-reviewed` → `developing` → `verified` → `reviewing` → `ready-to-merge` → `delivered`, or `paused:<reason>`). Re-issuing `auto-dev` resumes from the recorded substep and branch without redoing already-passed steps.
- **Single-batch mode (`auto-dev` / `auto-dev <batch-id>`)**:
  - Selects the requested or next eligible batch, creates/reuses `feat/<change-name>-<batch-id>` from the target branch, and runs Steps `3.1 → 3.8` automatically.
  - **Stops at `ready-to-merge` (Step 3.9)** without touching the target branch. Presents a consolidated delivery packet (plan review result, fresh verification output, dual code review findings, auto-fixed blockers, and deferred non-blocker notes) for human review and merge authorization.
- **Multi-batch mode (`auto-dev --all`)**:
  - Creates or reuses an integration branch `feat/<change-name>` branched from the latest target branch (never mutating the target branch directly).
  - Iterates eligible batches in topological dependency order: branches `feat/<change-name>-<batch-id>` from `feat/<change-name>`, runs the automated `3.1 → 3.8` loop, and once clean (zero unresolved Blocker/High findings and fresh verification passing), squashes the batch into `feat/<change-name>` (retaining the batch branch and its small commits, recording `Delivery Commit` and `Status: delivered (integration)` in `tasks.md`), then advances to the next eligible batch.
  - After all batches succeed, stops before Stage 4 and reports the full integration branch summary for human review, target-branch merge authorization, traceability check, and explicit `continue-archive`.
- **Automated Stage 3 gates (replacing manual pauses)**:
  1. **Mandatory `Plan Reviewer` gate**: Immediately after Step 3.3 writes the plan, automatically dispatch `Plan Reviewer` against OpenSpec specs and `tasks.md`. If Blocker gaps are strictly plan-level (no spec conflict), revise the plan at most **1 round** and re-verify via `Plan Reviewer`; once clean, mark `plan-reviewed` and auto-advance to Step 3.4 `TDD Worker`.
  2. **Tiered Code Review auto-fix loop**: After Step 3.5 verification and Step 3.6 dual read-only review on the fixed diff snapshot:
     - **Blocker / High findings** (spec violations, functional bugs, data-loss/concurrency risks, missing required tests): automatically apply TDD regression fixes (Step 3.8), re-run main-agent `verification-before-completion`, and re-run targeted follow-up review on the updated diff snapshot — capped at **2 auto-fix rounds** per batch.
     - **Non-blocker / Nitpick / Style / Trade-off suggestions**: do **not** auto-modify specs or churn code; record them in the final summary for the user.
- **Hard Circuit Breakers (immediate pause)**: If any condition below triggers, immediately persist `Status: paused:<reason>` in `tasks.md`, preserve the batch branch, and pause with a clear diagnostic report:
  1. **Spec / ADR conflict**: Plan Review, TDD, or Code Review reveals a requirement ambiguity (`Fog`), conflict with confirmed OpenSpec specs, or challenge to an existing ADR (never silently edit OpenSpec specs or ADRs during `auto-dev`).
  2. **Plan Review exhausted**: `Plan Reviewer` still reports Blocker findings after **1** automatic plan revision round.
  3. **Fix loop exhausted**: Acceptance verification fails or dual Code Review still reports Blocker/High findings after **2** automatic fix rounds.
  4. **Test integrity violation**: Any attempted fix weakens, skips, or deletes existing tests/assertions to manufacture a pass.
  5. **Environment / workspace block**: Unrelated dirty worktree conflicts that cannot be safely isolated, missing runtime dependencies/credentials, or destructive git operations.

### Stage 4: Traceability check & OpenSpec archive

4.1. After all batches are delivered and code, tests, and specs are aligned, run an automatic pre-archive traceability check: evaluate whether the change introduced shared domain terms or consequential, hard-to-reverse architectural decisions with real trade-offs (`domain-modeling` 3-part ADR criteria). List candidates and ask before writing to the configured glossary or `docs/adr/` (linking the change without duplicating its design or tasks). Pause for explicit archive continuation.
4.2. On explicit **`continue-archive`** (or `$openspec-archive-change` / `/openspec-archive-change`), execute archive while preserving `--store "<id>"` if applicable:
   - If the `openspec-archive-change` skill (and `openspec-sync-specs`) is installed in the host or repository, load and follow it.
   - Otherwise (for example, Antigravity without OpenSpec skills installed), drive the OpenSpec CLI directly:
     1. Run `openspec instructions archive --change "<name>" --json` (advisory & non-blocking: apply relevant `context` and compatible `operationGuidance`; ignore cleanly if unsupported).
     2. Check completion via `openspec status --change "<name>" --json` and `openspec list --json` (warn and confirm if any artifacts/tasks remain incomplete).
     3. Validate via `openspec validate "<name>"`.
     4. Archive and sync main specs via `openspec archive "<name>" -y` (only after explicit user archive confirmation).
   - Report the archive location, main-spec sync status, and any warnings.
4.3. If `.superpowers-memory/` exists, update `CURRENT_STATE.md` and add a short session journal entry.

## Guardrails

- **Routing ownership**: When this workflow is requested, it owns routing. Never start by listing OpenSpec skills, explaining normal OpenSpec usage, or routing to `$openspec-feature-workflow`, `openspec-propose`, `/opsx:propose`, or `openspec-apply`.
- **Stage gates**: Never generate OpenSpec artifacts before Stage 1 confirmation (`continue-spec`), never code before OpenSpec artifacts + batch table + implementation plan are explicitly approved, and never archive before code/tests/specs are aligned and explicit `continue-archive` is given.
- **CLI hygiene**: Never hand-create `openspec/changes/<change-name>/`; always scaffold via `openspec new change`. Never write a duplicate `docs/superpowers/specs/` draft.
- **No silent advancement**: In interactive `continue-dev`, always pause after writing the plan and after reporting code review findings. In `auto-dev` / `auto-dev --all`, automated gates replace only those intermediate Stage 3 pauses — never merge into the target branch (`main`), never edit OpenSpec specs/ADRs silently, and never archive without explicit human confirmation.
- **Evidence before claims**: Never report verification or completion success without fresh command execution evidence (`verification-before-completion`).
- **Continuous alignment**: Reconcile confirmed requirement/design changes across OpenSpec artifacts, plans, and domain docs via Decision capture and feedback before continuing dependent steps.
