---
name: grill-me
description: Run a relentless multi-round design interview and maintain a cumulative decision record with traceability checks. Use when the user invokes grill-me, asks for a structured design interview with decision tracking, or issues Stage 1 exploration commands (checkpoint-map, continue-explore, continue-spec).
---

Follow the `grilling` skill (call the Skill tool with `grilling` when available, or read `grilling/SKILL.md` directly in runtimes such as Antigravity).

## Context load and resume

- Before asking the first round of questions, inspect the repository's domain documents (configured glossary such as `GLOSSARY.md` or `CONTEXT.md`, and `docs/adr/`) and check for any matching `.scratch/<feature>/` directory (`map.md`, `findings.md`, `issues/`).
- When an existing `.scratch/<feature>/map.md` is found, load its `Decisions-so-far` as the initial settled baseline rather than re-asking already-settled questions (unless the user explicitly reopens one or code/ADR inspection reveals a conflict). Open with a brief 3-5 line baseline alignment stating what settled decisions were loaded and which `Fog` items remain, then form the first grilling frontier from `Fog` plus any newly discovered gaps.
- When domain terminology or enduring architectural decisions need sharpening, apply `domain-modeling` (`mattpocock-skills:domain-modeling` or `domain-modeling`) for term challenges, edge-case scenarios, and the 3-part ADR criteria — but **override** its default `CONTEXT.md` filename and immediate-inline-write habit: follow the repository's configured domain-document layout and obtain user confirmation before writing glossary or ADR files.

## Decision record and Stage 1 commands

- At the end of each grilling round, update a cumulative decision list in the conversation. Record only confirmed decisions as settled and keep open questions (`Fog`) separate. Retain concrete details that affect implementation or verification, such as interface fields and their semantics, type shapes and constraints, execution order, and failure behavior.
- When a decision changes (including a prior decision loaded from `.scratch/<feature>/map.md`), do not silently erase the old entry: move or mark the earlier decision as `Superseded` and record the new decision, why the earlier approach or relevant alternatives were dropped, and any trade-offs accepted. Keep the final active decision clear.
- Accept **`checkpoint-map`** at any point during exploration to pause cleanly before everything is resolved: immediately stop asking new grilling rounds, incrementally update `.scratch/<feature>/map.md` (append newly confirmed decisions under `Decisions-so-far`, any replaced decisions with rationale under `Superseded`, and unresolved frontier questions under `Fog`), present a concise checkpoint summary, and stop without entering OpenSpec.
- Accept **`continue-explore`** to resume grilling from an existing `.scratch/<feature>/map.md` (including after a `checkpoint-map` pause): reload `Decisions-so-far` as the settled baseline, check whether repository context changed since the checkpoint, briefly restate loaded baseline and remaining `Fog`, and open the next grilling round strictly on unresolved `Fog` and newly exposed gaps without entering OpenSpec.
- Once the frontier is resolved and the user confirms the shared understanding, present the final list of current decisions and any remaining `Fog`:
  - Accept **`continue-spec`** to lock the settled decision list (updating `.scratch/<feature>/map.md` if configured) and transition directly into `matt-openspec-superpowers-workflow` Stage 2 to generate OpenSpec artifacts via the OpenSpec CLI.
  - For an already-existing OpenSpec change, pass this list as input when the user asks to update the change through `openspec-update-change`. That skill maps decisions to artifacts, obtains confirmation for the proposed revisions, and verifies coverage after writing.
- Automatically check for design traceability capture when a grilling session pauses or converges: if the repository configures a local exploration tracker (such as `.scratch/<feature>/map.md`) or domain documents (glossary and `docs/adr/`), proactively list any settled decisions (with trade-offs/rationale), remaining `Fog`, or enduring architectural/domain candidates and ask whether to record them following the repository's rules and write-confirmation requirements.

## Minimal `.scratch/<feature>/map.md` format

When creating or incrementally updating `.scratch/<feature>/map.md`, keep it concise and structured so future sessions across Codex and Antigravity can resume reliably:

```markdown
# <feature> Exploration Map

- **Linked OpenSpec Change**: <none | openspec/changes/<change-name> (or store:<id>/<change-name>)>

## Decisions-so-far
- **[D1] <Short title>**: <Settled decision, concrete contract/constraints>. _Rationale_: <why chosen; rejected alternatives & trade-offs>.

## Superseded
- **[D0 -> D1] <Old decision>**: Dropped because <reason / trade-off>.

## Fog
- **[F1] <Unresolved question>**: <context or blocked options>.
```
