---
name: codex-longrun
description: Run long-horizon autonomous Codex work with durable project state. Use when the user asks for Codex to "run long", run overnight, keep going for hours, act as a managed execution unit, bootstrap a project for long-running work, recover/continue a prior Codex task, or uses Chinese triggers such as 长跑, 跑一整夜, 托管执行, 自动推进, 持续执行.
---

# Codex Longrun

Use this skill to turn broad Codex work into a governed execution loop with project-local memory, verification, stop rules, and handoff notes. Prefer durable files over chat-only memory.

## Modes

Choose the mode from the user's request and project state.

- **Bootstrap**: If `.codex/longrun` is missing, or the user asks to enable/setup longrun, run `scripts/init-longrun.ps1` for the target project.
- **Execute**: If the user gives a task, read project instructions and `.codex/longrun`, then work through the loop below until complete or blocked.
- **Recover**: If resuming after interruption or context compaction, read `.codex/longrun/HANDOFF.md`, then `STATUS.md`, `PLAN.md`, and `OBJECTIVE.md` before doing more work.

## Bootstrap

Run the bundled script from the skill directory.

macOS/Linux:

```bash
bash "$HOME/.codex/skills/codex-longrun/scripts/init-longrun.sh" --project-path . --task "short task description"
```

Windows PowerShell:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.codex\skills\codex-longrun\scripts\init-longrun.ps1" -ProjectPath . -Task "short task description"
```

The script creates project-local files under `.codex/longrun` and appends a compact longrun section to `AGENTS.md` without overwriting existing project instructions.

## Project Files

Use these files as the source of truth during long work:

- `.codex/longrun/OBJECTIVE.md`: goal, non-goals, done criteria, review gates.
- `.codex/longrun/PLAN.md`: milestones, acceptance criteria, validation commands.
- `.codex/longrun/STATUS.md`: current state, last verified result, blockers, next action.
- `.codex/longrun/VERIFY.md`: project-specific commands and evidence to collect.
- `.codex/longrun/DECISIONS.md`: architecture and scope decisions that should survive context loss.
- `.codex/longrun/LOG.md`: concise chronological execution notes.
- `.codex/longrun/HANDOFF.md`: recovery package for the next run.
- `.codex/longrun/STOP_RULES.md`: conditions that require stopping or asking the user.

## Execution Loop

1. Restate the task in `OBJECTIVE.md` with explicit done criteria and non-goals.
2. Inspect the repo and update `PLAN.md` with milestones that each have a validation signal.
3. Work one bounded step at a time. Keep edits scoped to the active milestone.
4. Verify after each meaningful step using the narrowest useful command or inspection.
5. Update `STATUS.md` and `LOG.md` after verification, before risky changes, and before final response.
6. Keep `HANDOFF.md` current enough that another Codex run can resume without rereading the whole repo.
7. Continue until all done criteria pass, a stop rule triggers, or the user redirects the work.

## Verification

Prefer evidence over narrative.

- Run existing tests, lint, typecheck, build, or targeted scripts when available.
- For frontend work, use browser/screenshot checks when the user-visible surface changed.
- If verification cannot run, record the exact command attempted and the blocker in `STATUS.md`.
- Do not claim a milestone is done until its acceptance criteria are checked or explicitly marked unverified.

## Stop Rules

Stop and ask before destructive or high-blast-radius actions: deleting user work, wide refactors, new dependencies, database/schema changes, production deploys, secret handling, irreversible migrations, or changes whose acceptance criteria are unclear.

Stop and summarize if the same validation fails after three materially different fixes, the task appears to exceed the user's stated scope, required credentials are missing, or continuing would hide uncertainty.

## Final/Handoff Format

When ending a longrun turn, report:

- What changed.
- What was verified.
- What remains unverified or blocked.
- The next concrete action, matching `HANDOFF.md`.
