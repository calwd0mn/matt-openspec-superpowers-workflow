---
name: grill-me
description: A relentless interview to sharpen a plan or design.
disable-model-invocation: true
---

Call the Skill tool with "grilling".

## Decision record

- At the end of each grilling round, update a cumulative decision list in the conversation. Record only confirmed decisions as settled and keep open questions separate. Retain concrete details that affect implementation or verification, such as interface fields and their semantics, type shapes and constraints, execution order, and failure behavior.
- When a decision changes, mark the earlier decision as superseded and record the new decision, why the earlier approach or relevant alternatives were dropped, and any trade-offs accepted. Keep the final decision clear.
- Once the user confirms the shared understanding, present the final list of current decisions and any remaining open questions. For an existing OpenSpec change, pass this list as input when the user asks to update the change through openspec-update-change. That skill maps decisions to artifacts, obtains confirmation for the proposed revisions, and verifies coverage after writing.
