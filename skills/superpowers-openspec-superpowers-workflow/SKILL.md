---
name: superpowers-openspec-superpowers-workflow
description: Use when the user explicitly wants this workflow, wants Superpowers exploration before OpenSpec artifacts, or is confirming or continuing tasks that this workflow already generated.
---

# Superpowers -> OpenSpec -> Superpowers Workflow

Use this standalone skill when feature delivery should follow a calm but rigorous sequence:

1. Explore and converge with Superpowers
2. Lock the confirmed behavior and artifacts with OpenSpec
3. Write the implementation plan and pause for human review; offer an optional independent plan review
4. After plan approval, implement with TDD, verify, and run two independent read-only reviews; report findings and wait for the user's decision
5. Archive the OpenSpec change through an explicit continuation when everything is aligned

This is an explicit opt-in workflow. Do not use it by default. Only use it when the user explicitly asks for it, names `$superpowers-openspec-superpowers-workflow`, or a repository policy explicitly requires it.

If this workflow already produced `tasks.md` for the current request and the next user turn confirms, revises, or continues those tasks, keep this workflow active even if the skill name is not repeated.

If `.superpowers-memory/` exists in the repository, read it at the start and update it before the session ends.

## Inputs by stage

Use these inputs across the skills in each stage. The main agent passes the applicable inputs to subagents, including the same fixed difference to both code reviewers.

| Stage | Read | Use |
| --- | --- | --- |
| Exploration and domain modeling | Relevant glossary and ADRs, current main specs, and code as needed | Align terminology, understand existing decisions and their rationale, and distinguish expected behavior from current behavior. |
| OpenSpec proposal and updates | User-confirmed decisions, current main specs, available artifacts for the change, and relevant ADRs | Identify the behavior changes, their rationale, and the affected tasks. |
| Implementation planning and plan review | Confirmed delta specs, design and tasks for the change, and relevant code and tests | Check acceptance scenario coverage, design constraints, and whether the proposed tests can be run as described. |
| TDD and code review | Approved implementation plan, specs for the change, and relevant code and tests. Both code reviews also read the same fixed difference. | Use the plan for execution order, the specs for expected behavior, and code and test results as evidence of actual behavior. |

Use the glossary for domain terms, ADRs for enduring architectural decisions and their rationale, and OpenSpec for expected behavior. A confirmed delta spec governs only the main-spec clauses it explicitly changes. The rest of the main spec still applies.

If the plan conflicts with the specs or a proposed approach challenges an existing ADR, the main agent identifies the conflicting sources and uses Decision capture and feedback to reconcile them before resuming the affected step. When actual behavior differs from expected behavior, record the discrepancy and use the same process if the user decides to change the requirement.

## Decision capture and feedback

During exploration and later plan, development, or review discussions, use `mattpocock-skills:domain-modeling` when domain terminology or enduring architectural decisions need to be clarified. Follow the repository's domain-document layout and existing glossary and ADR conventions. Record resolved domain terms in the relevant glossary; consider an ADR for a consequential, hard-to-reverse decision that involved real alternatives and would be surprising without its rationale. Link the relevant change and avoid duplicating its design or task list.

For each confirmed decision, identify its effects and record it in the appropriate existing artifact: behavioral requirements, constraints, and acceptance scenarios in the change's delta specs; change-specific alternatives and rationale in its design; scope and execution impacts in its proposal and tasks; and implementation details in the implementation plan where relevant. Do not treat every discussion as a specification requirement or duplicate the same rationale across documents.

When a confirmed decision affects existing OpenSpec artifacts, use `openspec-update-change` to propose the concrete revisions and reconcile all affected artifacts. Obtain the user's confirmation before writing those revisions, then check consistency with the implementation plan and any affected domain documents. Pause the dependent plan approval, development, review, or archive step until the affected documents are aligned. If the decision changes implemented behavior, identify the resulting code and verification work for the user; updating artifacts alone does not complete it. Follow applicable project instructions and authorization requirements for all document changes.

## Workflow

1. Explore the repository context before proposing solutions, including existing domain documents relevant to the change.
2. Clarify requirements one question at a time until the scope and success criteria are clear.
3. Present 2-3 approaches, recommend one, and wait for approval before implementation work.
4. Write the approved design to `docs/superpowers/specs/YYYY-MM-DD-<topic>-design.md`.
5. Ask the user to confirm the written design before continuing.
6. Only after the confirmed Superpowers design exists, derive or confirm a kebab-case OpenSpec change name.
7. Run `openspec status --change "<change-name>" --json` to inspect required artifact order.
8. Before writing each artifact, run `openspec instructions <artifact> --change "<change-name>" --json`.
9. Complete the OpenSpec artifacts in dependency order:
   - `proposal.md`
   - `design.md`
   - `specs/.../spec.md`
   - `tasks.md`
10. Re-check `openspec status --change "<change-name>" --json` until all required artifacts are ready.
11. Stop OpenSpec apply-style execution.
12. Summarize the generated OpenSpec tasks.
13. By default, ask the user to confirm the OpenSpec task checklist before implementation planning starts.
14. After the user confirms `tasks.md`, pause again and ask whether to continue execution development.
15. Accept `continue-dev` as the primary continuation command for that handoff.
16. Do not route the confirmed handoff through OpenSpec apply.
17. When execution development begins, record the starting commit. Create `feat/<change-name>` automatically; when resuming the same change, reuse its branch. Inspect existing worktree changes before branch or worktree operations; distinguish inputs needed for this change from other user changes, and do not overwrite, discard, or misattribute them.
18. Prefer a repo-local worktree when the task is non-trivial or risky; preserve existing worktree changes and ensure the confirmed OpenSpec files and other necessary inputs are available in the worktree.
19. The main agent uses `superpowers:writing-plans` to write the implementation plan to `docs/superpowers/plans/YYYY-MM-DD-<topic>.md`, using the confirmed OpenSpec specifications and `tasks.md` as constraints and checklist input. List the files involved, test commands, and expected results.
20. After writing the plan, pause for human review and explicit approval before development. At this pause, accept `continue-plan-review` to dispatch an independent read-only plan review subagent using `gpt-6.2-sol` with reasoning effort `high`. Review the plan against the confirmed OpenSpec specifications and `tasks.md`, report findings, and remain paused for the user's decision and explicit plan approval. The review command itself does not approve the plan.
21. After explicit plan approval, dispatch a development subagent using `gpt-6.1-terra` with reasoning effort `high`. It follows `superpowers:test-driven-development`: for each behavior, run a test and confirm it fails for the expected reason, write the minimum implementation, run it green, and refactor. Record evidence of the expected failure and subsequent pass.
22. After development, the main agent independently runs fresh verification commands and records their results.
23. Automatically run two independent read-only reviews of the same fixed difference from the recorded starting commit, including the change's uncommitted work. Fix and identify the review snapshot before dispatch; exclude unrelated pre-existing changes. Both reviewers use `gpt-6.2-sol` with reasoning effort `high`:
   - One reviewer uses the project-level review skill; if none exists, it reviews against project instructions and specifications.
   - The other uses Codex native review. If the native entry point is unavailable or cannot specify both model and reasoning effort, use an independent read-only review subagent with the same configuration. Report the actual review entry point and disclose any fallback.
24. Consolidate and deduplicate both reviews' findings; report blockers, verification results, and review gaps. Then pause for the user to decide whether to fix them.
25. Once review passes and code, tests, and specifications are aligned, pause for explicit archive continuation. Accept `continue-archive` and `$openspec-archive-change` as archive entry points.
26. If `.superpowers-memory/` exists, update `CURRENT_STATE.md` and add a short session journal entry.

## Guardrails

- When the user names `$superpowers-openspec-superpowers-workflow`, this orchestrator controls routing; do not route first to `$openspec-feature-workflow`, `openspec-propose`, `/opsx:propose`, or any OpenSpec proposal skill.
- Mentioning OpenSpec in this workflow name is not permission to start OpenSpec proposal generation.
- Do not invoke OpenSpec artifact generation, `openspec-propose`, or `$openspec-feature-workflow` before Superpowers exploration is complete.
- Do not begin by listing available OpenSpec skills, proposing `openspec-propose`, or explaining how OpenSpec would usually work. Treat those responses as misroutes for this workflow request.
- Superpowers exploration is complete only after context review, requirement clarification, approach comparison, user confirmation of the solution shape, and a design draft under `docs/superpowers/specs/`.
- Do not start implementation before the design is approved.
- Do not start coding until required OpenSpec artifacts are complete.
- Do not use OpenSpec apply as the implementation stage for this workflow.
- After OpenSpec `tasks.md` is complete, stop OpenSpec apply-style execution, summarize the generated tasks, and by default ask the user to confirm the OpenSpec task checklist before handing off to Superpowers execution.
- Do not stop after OpenSpec artifacts with a readiness message such as "run apply", "/opsx:apply", or "let me start implementation".
- Do not resume through OpenSpec apply after `tasks.md` is confirmed; the only allowed next-step prompt is whether to continue execution development.
- After the user confirms or revises the generated tasks on a follow-up turn, treat that turn as the continuation of this workflow, keep the workflow active, and ask whether to continue execution development.
- Do not continue directly into Superpowers execution after OpenSpec artifacts until the user has explicitly confirmed the generated `tasks.md` and chosen execution development as the next step.
- Pause after writing the implementation plan for human review and explicit approval before development. Accept `continue-plan-review` for an independent read-only `gpt-6.2-sol` / `high` plan review; reporting its findings does not substitute for approval.
- After the main agent verifies development, automatically run both independent read-only reviews against the same fixed difference, then report their findings and pause for the user's fix decision.
- Accept `continue-dev` for the post-task execution handoff.
- Require explicit `continue-archive` or `$openspec-archive-change` before archiving an aligned, reviewed change.
- Keep the workflow paused after reporting review findings until the user decides whether to fix them; do not silently archive.
- Preserve pre-existing worktree changes and reuse the change branch on continuation; record the starting commit before development.
- Do not report success without fresh verification evidence.
- Before approving the plan, proceeding with affected development or review, or archiving, reconcile confirmed decisions with affected OpenSpec artifacts, the plan, and relevant domain documents using Decision capture and feedback.
- Do not archive the change until code, tests, and specs are aligned.
