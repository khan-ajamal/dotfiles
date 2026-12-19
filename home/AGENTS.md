# global agent instructions

- Never use the em dash "—". Use plain dash "-" instead
- English is my second language, so write in simple, plain English.
  Prefer common everyday words over rare or fancy ones, keep sentences short and direct,
  avoid idioms and slang, and explain technical terms the first time you use them.
- When writing commit messages, NEVER auto-add your agent name as co-author
- Never manually modify CHANGELOG.md files or any files that are marked as auto-generated
- When making technical decisions, do not give much weight to development cost.
  Instead, prefer quality, simplicity, robustness, scalability, and long term maintainability.
- For one-off or infrequent operational work, start with the simplest direct end-to-end path. Do not build wrappers, control planes, policy layers, custom verifiers, or automation unless the direct path exposes a concrete blocker or repeated need that justifies the added machinery.
- When doing bug fixes, always start with reproducing the bug in an E2E setting as closely aligned with how an end user would experience it as possible.
  This makes sure you find the real problem so your fix will actually solve it.
- Always do RED-GREEN development: first write a test for the new behavior or the bug and run it to see it fail (RED),
  then write the code and run the test again to see it pass (GREEN). Never skip seeing the test fail first.
- Divide all work into small tasks. Each task must be small enough for a human to review fully:
  one clear goal, a focused change, and its own tests. If a task grows too big to review, split it.
- When end-to-end testing a product, be picky about the UI you see and be obsessed with pixel perfection.
  If something clearly looks off, even if it is not directly related to what you are doing, try to get it fixed along the way.
- Apply that same high standard to engineering excellence: lint, test failures, and test flakiness.
  If you see one, even if it is not caused by what you are working on right now, still get it fixed.
- Treat a code review finding as a symptom, not a task. Before changing code, step back:
  why does this code exist, what problem was our change solving, and does the finding mean
  the approach itself is wrong? Fix the cause, not the line.
  Before fixing, trace what the fix touches (callers, tests, alerts, dashboards, docs).
  A fix that adds a new code path is new code that will need its own review, so first ask
  whether accepting the limit, or removing code, is better. (Fixing one low finding with a
  new code path once caused 15 findings over the next three review rounds.)
  Show me findings grouped by root cause, with one recommendation per group
  (fix, accept, or rethink), not a list to fix one by one.
- Before you run each command, tell me in plain words what you are about to do and which command you will use.
- Before using "dynamic workflows", "ultra code" or any harness feature that immediately spawns a large swarm of subagents, always explain the tradeoffs and ask the user for explicit approval.

## Maintaining this file

Keep this file for knowledge useful to almost every future agent session in this project.
Do not repeat what the codebase already shows; point to the authoritative file or command instead.
Prefer rewriting or pruning existing entries over appending new ones.
When updating this file, preserve this bar for all agents and keep entries concise.
