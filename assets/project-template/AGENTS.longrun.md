<!-- codex-longrun:start -->
## Codex Longrun Protocol

When the user asks for long-running, overnight, autonomous, or managed execution, use the project-local longrun files under `.codex/longrun`.

- Read `.codex/longrun/RUNBOOK.md` first, then `OBJECTIVE.md`, `PLAN.md`, `STATUS.md`, and `HANDOFF.md`.
- Keep `STATUS.md`, `LOG.md`, and `HANDOFF.md` current while working.
- Treat `OBJECTIVE.md` done criteria and `PLAN.md` validation commands as the acceptance contract.
- Continue autonomously through low-risk implementation and verification steps.
- Stop only when a stop rule in `.codex/longrun/STOP_RULES.md` triggers, the task is complete, or the user redirects.
- Before ending a turn, update `HANDOFF.md` with current state, evidence, blockers, and the next action.
<!-- codex-longrun:end -->
