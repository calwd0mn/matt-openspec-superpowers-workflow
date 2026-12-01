---
name: matt-openspec-superpowers-workflow
description: Use when the user explicitly wants this workflow, wants Matt exploration and decision traceability before OpenSpec artifacts, or is confirming or continuing tasks that this workflow already generated.
---

# Matt -> OpenSpec -> Superpowers Workflow

Use this standalone skill when feature delivery should follow a calm but rigorous sequence:

1. Explore and converge with Matt (`grill-me`, `domain-modeling`, and `.scratch/<feature>/map.md` when configured)
2. Lock the confirmed behavior with OpenSpec, review the tasks, and recommend delivery batches for user confirmation
3. For the selected batch, write the implementation plan with Superpowers and pause for approval. Offer an optional independent plan review
4. Implement with TDD, verify, and run two independent read-only code reviews. After review and acceptance, deliver the batch as one target-branch commit when authorized
5. After all batches are delivered, check traceability and archive the OpenSpec change through explicit continuation

This is an explicit opt-in workflow. Do not use it by default. Only use it when the user explicitly asks for it, names `$matt-openspec-superpowers-workflow` or `matt-openspec-superpowers-workflow`, or a repository policy explicitly requires it.

## Runtime adaptation (Codex vs Antigravity)

Adapt skill loading and subagent dispatch to the active host runtime while keeping every approval gate and verification rule identical:

- **Loading referenced skills**. Use the `Skill` tool when available. On Codex without a `Skill` tool, read the matching `SKILL.md` from the available-skills catalog. On Antigravity, use `read_file`. For `grill-me`, use the installed `grill-me` skill or its `grilling` equivalent.
- **Plan review subagent (Step 20)**:
  - Codex: read-only subagent using `gpt-6.2-sol` with reasoning effort `high`.
  - Antigravity: `invoke_subagent` with `TypeName: "research"` (read-only sandbox) and `Model: "inherit"`.
- **TDD development subagent (Step 21)**:
  - Codex: development subagent using `gpt-6.1-terra` with reasoning effort `high`.
  - Antigravity: `invoke_subagent` with `TypeName: "self"` and `Model: "inherit"` (optionally `Workspace: "share"` when isolated worktree execution is chosen).
- **Dual independent read-only code reviews (Step 23)**:
  - Codex: two read-only reviewers using `gpt-6.2-sol` with reasoning effort `high` (project review skill + Codex native review or read-only subagent fallback).
  - Antigravity: two parallel `invoke_subagent` calls with `TypeName: "research"` and `Model: "inherit"` on the same fixed diff snapshot (Reviewer 1 uses the project review skill or project instructions/specs; Reviewer 2 performs an independent general defect, regression, and spec-conformance review). Report the actual runtime entry points used.

If this workflow already produced `tasks.md` for the current request and the next user turn confirms, revises, or continues those tasks, keep this workflow active even if the skill name is not repeated.

If `.superpowers-memory/` exists in the repository, read it at the start and update it before the session ends.

## Inputs by stage

Use these inputs across the skills in each stage. The main agent passes the applicable inputs to subagents, including the same fixed difference to both code reviewers.

| Stage | Read | Use |
| --- | --- | --- |
| Exploration and domain modeling | Relevant glossary and ADRs, existing `.scratch/<feature>/map.md` (if any), current main specs, and code as needed | Align terminology, reuse already-settled decisions and focus on remaining `Fog`, understand existing decisions and their rationale, and distinguish expected behavior from current behavior. |
| OpenSpec proposal and updates | User-confirmed decision list (and `.scratch/<feature>/map.md` if present), current main specs, available artifacts for the change, and relevant ADRs | Identify the behavior changes, their rationale, and the affected tasks. |
| Task review and batch recommendation | Generated task checklist, confirmed delta specs, design, and relevant main specs | Identify missing scenarios, dependencies, migration or failure paths, and acceptance evidence. Group the reviewed tasks into verifiable deliveries. |
| Implementation planning and plan review | Confirmed delta specs, design and selected batch in the task checklist, and relevant code and tests | Check acceptance scenario coverage, design constraints, and whether the proposed tests can be run as described. |
| TDD and code review | Approved implementation plan, specs for the change, and relevant code and tests. Both code reviews also read the same fixed difference. | Use the plan for execution order, the specs for expected behavior, and code and test results as evidence of actual behavior. |

Use the glossary for domain terms, ADRs for enduring architectural decisions and their rationale, and OpenSpec for expected behavior. A confirmed delta spec governs only the main-spec clauses it explicitly changes. The rest of the main spec still applies.

If the plan conflicts with the specs or a proposed approach challenges an existing ADR, the main agent identifies the conflicting sources and uses Decision capture and feedback to reconcile them before resuming the affected step. When actual behavior differs from expected behavior, record the discrepancy and use the same process if the user decides to change the requirement.

## Decision capture and feedback

During exploration and later plan, development, or review discussions, proactively check for design traceability capture at key convergence points (after exploration/grilling converges and before archiving). Use `mattpocock-skills:domain-modeling` when domain terminology or enduring architectural decisions need to be clarified. Follow the repository's domain-document layout and existing glossary and ADR conventions. Record resolved domain terms in the relevant glossary; consider an ADR for a consequential, hard-to-reverse decision that involved real alternatives and would be surprising without its rationale. When the repository configures a local exploration map (such as `.scratch/<feature>/map.md`), record or offer to record settled decisions (with rationale) and remaining `Fog` there before an OpenSpec change exists; once converted into a formal OpenSpec change, note the OpenSpec change path in the map and treat `openspec/` as the single source of truth without duplicating formal specs back into the map. Link the relevant change and avoid duplicating its design or task list.

For each confirmed decision, identify its effects and record it in the appropriate existing artifact: behavioral requirements, constraints, and acceptance scenarios in the change's delta specs; change-specific alternatives and rationale in its design; scope and execution impacts in its proposal and tasks; and implementation details in the implementation plan where relevant. Do not treat every discussion as a specification requirement or duplicate the same rationale across documents.

When a confirmed decision affects existing OpenSpec artifacts, use `openspec-update-change` to propose the concrete revisions and reconcile all affected artifacts. Obtain the user's confirmation before writing those revisions, then check consistency with the implementation plan and any affected domain documents. Pause the dependent plan approval, development, review, or archive step until the affected documents are aligned. If the decision changes implemented behavior, identify the resulting code and verification work for the user; updating artifacts alone does not complete it. Follow applicable project instructions and authorization requirements for all document changes.

## Workflow

1. Explore the repository context before proposing solutions, including existing domain documents relevant to the change and any existing `.scratch/<feature>/` directory (`map.md`, `findings.md`, `issues/`) for the topic.
2. If a matching `.scratch/<feature>/map.md` already exists, reuse its settled `Decisions-so-far` as the initial baseline, briefly report the loaded baseline and remaining `Fog`, and focus exploration on resolving `Fog` rather than repeating already-settled questions. If a prior decision in `map.md` is revised during continuation, mark the earlier entry as superseded with the reason it was dropped rather than silently deleting it.
3. Clarify requirements and design branches. Ask focused questions, compare 2-3 approaches with a recommendation when trade-offs matter, and maintain a cumulative decision list with rationale and rejected alternatives. Use `mattpocock-skills:domain-modeling` when domain terms or enduring decisions need clarification.
   - If the user asks to study another product's implementation first, investigate its behavior and trade-offs. While the direction is open, report the evidence and help the user choose which behavior to adopt.
   - **When the user confirms a direction after reference-product research, explicitly load and apply `grill-me` (or `grilling`) before asking the next design question or presenting a final decision list.** This also applies when confirmation arrived in an earlier turn and the workflow resumes with open design decisions. Load the skill as part of the workflow without waiting for the user to request it separately. Carry confirmed decisions forward and use the skill's questioning format for the remaining project-specific choices.
   - At any point during exploration, accept **`checkpoint-map`** to stop further questioning, incrementally persist confirmed decisions (and any superseded rationale) to `Decisions-so-far` and unresolved frontier items to `Fog` in `.scratch/<feature>/map.md`, report a short checkpoint summary, and pause cleanly without entering OpenSpec.
   - Accept **`continue-explore`** after a `checkpoint-map` pause (or whenever `.scratch/<feature>/map.md` still has unresolved `Fog`) to reload `Decisions-so-far` as the settled baseline, check for any repository baseline changes since the checkpoint, and resume `grill-me` strictly on the remaining `Fog` and newly exposed gaps without advancing into OpenSpec.
4. Once exploration converges, present the final settled decision list and any remaining `Fog`. If the repository configures a local exploration map (such as `.scratch/<feature>/map.md`), offer to record or update it. Do not write a duplicate `docs/superpowers/specs/` design draft before OpenSpec.
5. Ask the user to confirm the final decision list before entering OpenSpec; accept **`continue-spec`** as the explicit continuation command for locking the exploration decisions and advancing to Stage 2.
6. Only after the user confirms the settled decision list (or enters `continue-spec`), derive or confirm a kebab-case OpenSpec change name. Check `openspec list --json`; if the change does not exist yet, scaffold it via `openspec new change "<change-name>"` (append `--store "<id>"` when using a store, and never hand-create `openspec/changes/<change-name>/` so `.openspec.yaml` is properly initialized). If a `.scratch/<feature>/map.md` exists, record the linked OpenSpec change location once created. Drive OpenSpec CLI commands directly in steps 6-10 rather than invoking the standalone `openspec-propose` skill, so requirement clarification is not repeated and control does not get steered toward `openspec apply`.
7. Run `openspec status --change "<change-name>" --json` to inspect required artifact order.
8. Before writing each artifact, run `openspec instructions <artifact> --change "<change-name>" --json`.
9. Complete the OpenSpec artifacts in dependency order:
   - `proposal.md`
   - `design.md`
   - `specs/.../spec.md`
   - `tasks.md`
10. Re-check `openspec status --change "<change-name>" --json` until all required artifacts are ready.
11. Stop OpenSpec apply-style execution.
12. Review `tasks.md` against the confirmed delta specs, design, and applicable main specs. Check scenario coverage, affected callers, migration and failure paths where applicable, dependency order, and verifiable completion criteria. Report actionable gaps. Correct the checklist before recommending batches, following Decision capture and feedback when a correction changes confirmed artifacts.
13. Recommend delivery batches from the reviewed checklist. For each batch, identify its ID, task IDs, observable outcome, prerequisite batches, and acceptance checks. Keep implementation, regression tests, and review fixes for the same outcome together. Use one batch when the change has a single verifiable outcome.
14. Ask the user to confirm the reviewed task checklist and batch boundaries together. Record the confirmed grouping in `tasks.md` and pause for the user's choice to start development.
15. Accept `continue-dev` to start the next pending batch in the confirmed order whose prerequisites have been delivered. Accept `continue-dev <batch-id>` to select a specific eligible batch. If the requested batch is blocked, identify the unmet prerequisite and pause.
16. Do not route the confirmed handoff through OpenSpec apply.
17. Inspect existing worktree changes before branch or worktree operations and preserve unrelated changes. For a new batch, branch from the latest target-branch commit, follow repository naming conventions (for example, `feat/<change-name>-<batch-id>`), and record the batch ID, branch, and starting commit. When resuming an in-progress batch, reuse its branch and recorded baseline.
18. Prefer a repo-local worktree when the task is non-trivial or risky (or `Workspace: "share"` on the development subagent in Antigravity); preserve existing worktree changes and ensure the confirmed OpenSpec files and other necessary inputs are available in the worktree.
19. The main agent uses `superpowers:writing-plans` (or `writing-plans`) to write the implementation plan to `docs/superpowers/plans/YYYY-MM-DD-<topic>.md`, scoped to the selected batch and grounded in the confirmed OpenSpec specifications and `tasks.md`. List the files involved, test commands, and expected results.
20. After writing the plan, pause for human review and explicit approval before development. At this pause, accept `continue-plan-review` to dispatch an independent read-only plan review subagent (Codex: `gpt-6.2-sol` with reasoning effort `high`; Antigravity: `invoke_subagent` with `TypeName: "research"`, `Model: "inherit"`). Review the plan against the confirmed OpenSpec specifications and `tasks.md`, report findings, and remain paused for the user's decision and explicit plan approval. The review command itself does not approve the plan.
21. After explicit plan approval, dispatch a development subagent (Codex: `gpt-6.1-terra` with reasoning effort `high`; Antigravity: `invoke_subagent` with `TypeName: "self"`, `Model: "inherit"`). It follows `superpowers:test-driven-development` (`test-driven-development`): for each behavior, run a test and confirm it fails for the expected reason, write the minimum implementation, run it green, and refactor. Record evidence of the expected failure and subsequent pass.
22. After development, the main agent independently runs the batch's acceptance checks and records fresh results.
23. Automatically run two independent read-only reviews of the same fixed batch diff from the recorded starting commit, including the batch's uncommitted work. Fix and identify the review snapshot before dispatch; exclude unrelated pre-existing changes. Use the host's read-only reviewer configuration (Codex: `gpt-6.2-sol` with reasoning effort `high`; Antigravity: `invoke_subagent` with `TypeName: "research"`, `Model: "inherit"`):
   - One reviewer uses the project-level review skill; if none exists, it reviews against project instructions and specifications.
   - The other uses Codex native review when running in Codex, or an independent read-only review subagent with the same configuration when native review is unavailable (including Antigravity), focusing on general defects, edge cases, and spec conformance. Report the actual review entry point and disclose any fallback.
24. Consolidate and deduplicate both reviews' findings; report blockers, verification results, and review gaps. Then pause for the user to decide whether to fix them.
25. After the user resolves review findings and the batch meets its acceptance checks, record the outcome in the checklist. With authorization and under repository rules, squash the batch into one commit on the target branch and retain the batch branch and its original commits. Report the delivery commit or the pending merge status. If batches remain, pause for `continue-dev`; start the next batch from the updated target branch once its prerequisites have landed.
26. After all batches have been delivered and code, tests, and specifications are aligned, run an automatic traceability check before archiving: inspect whether the change introduced new shared domain terms or consequential, hard-to-reverse architectural decisions with real trade-offs; if so, list the candidates and ask whether to capture them in the glossary or `docs/adr/` (linking the change without duplicating its design or task list). Then pause for explicit archive continuation. Accept `continue-archive` and `$openspec-archive-change` as archive entry points.
27. If `.superpowers-memory/` exists, update `CURRENT_STATE.md` and add a short session journal entry.

## Guardrails

- When the user names `$matt-openspec-superpowers-workflow`, this orchestrator controls routing; do not route first to `$openspec-feature-workflow`, `openspec-propose`, `/opsx:propose`, or any OpenSpec proposal skill, and do not delegate artifact generation to `openspec-propose` mid-workflow (drive `openspec` CLI directly instead).
- Never hand-create `openspec/changes/<change-name>/`; always scaffold new changes via `openspec new change "<change-name>"` so `.openspec.yaml` metadata is created properly.
- Mentioning OpenSpec in this workflow name is not permission to start OpenSpec proposal generation.
- Do not invoke OpenSpec artifact generation, `openspec-propose`, or `$openspec-feature-workflow` before Matt exploration is complete.
- Do not begin by listing available OpenSpec skills, proposing `openspec-propose`, or explaining how OpenSpec would usually work. Treat those responses as misroutes for this workflow request.
- Matt exploration is complete only after context review (including existing domain docs and any `.scratch/<feature>/map.md`), requirement/branch clarification, trade-off comparison, the required grilling handoff in Step 3 when applicable, and explicit user confirmation of the final settled decision list (or `continue-spec`). Do not require or write a duplicate `docs/superpowers/specs/` draft before OpenSpec.
- Accept `checkpoint-map` at any point during Stage 1 exploration to pause cleanly, incrementally persist confirmed decisions (with superseded-decision rationale when applicable) and unresolved `Fog` to `.scratch/<feature>/map.md`, and stop without creating OpenSpec artifacts.
- Accept `continue-explore` to resume Stage 1 exploration from `.scratch/<feature>/map.md` (`Decisions-so-far` as baseline) and keep grilling on remaining `Fog` without advancing into OpenSpec.
- Accept `continue-spec` to lock confirmed exploration decisions and advance into Stage 2 OpenSpec artifact generation.
- Do not start implementation before the decision list and required OpenSpec artifacts are approved.
- Do not start coding until required OpenSpec artifacts are complete.
- Do not use OpenSpec apply as the implementation stage for this workflow.
- Review the task checklist and obtain confirmation of the checklist and recommended batches before accepting `continue-dev` for a batch. Route the selected batch through Superpowers planning.
- Pause after writing the implementation plan for human review and explicit approval before development. Accept `continue-plan-review` for an independent read-only plan review subagent (per the runtime adaptation mapping); reporting its findings does not substitute for approval.
- After the main agent verifies development, automatically run both independent read-only reviews against the same fixed difference, then report their findings and pause for the user's fix decision.
- Require explicit `continue-archive` or `$openspec-archive-change` before archiving an aligned, reviewed change.
- Keep the workflow paused after reporting review findings until the user decides whether to fix them; do not silently archive.
- Do not report success without fresh verification evidence.
- Before approving the plan, proceeding with affected development or review, or archiving, reconcile confirmed decisions with affected OpenSpec artifacts, the plan, and relevant domain documents using Decision capture and feedback.
- Do not archive the change until code, tests, and specs are aligned.
