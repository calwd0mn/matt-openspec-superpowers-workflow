---
name: grill-me
description: Run a relentless multi-round design interview and maintain a cumulative decision record with traceability checks. Use when the user invokes grill-me or asks for a structured design interview with decision tracking.
---

Follow the `grilling` skill (call the Skill tool with `grilling` when available, or read `grilling/SKILL.md` directly in runtimes such as Antigravity).

## Decision record

- At the end of each grilling round, update a cumulative decision list in the conversation. Record only confirmed decisions as settled and keep open questions separate. Retain concrete details that affect implementation or verification, such as interface fields and their semantics, type shapes and constraints, execution order, and failure behavior.
- When a decision changes, mark the earlier decision as superseded and record the new decision, why the earlier approach or relevant alternatives were dropped, and any trade-offs accepted. Keep the final decision clear.
- Once the user confirms the shared understanding, present the final list of current decisions and any remaining open questions. For an existing OpenSpec change, pass this list as input when the user asks to update the change through openspec-update-change. That skill maps decisions to artifacts, obtains confirmation for the proposed revisions, and verifies coverage after writing.
- Automatically check for design traceability capture when a grilling session converges: if the repository configures a local exploration tracker (such as `.scratch/<feature>/map.md`) or domain documents (glossary and `docs/adr/`), proactively list any settled decisions (with trade-offs/rationale), remaining open questions, or enduring architectural/domain candidates and ask whether to record them following the repository's rules and write-confirmation requirements.
