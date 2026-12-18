---
name: swarm
description: Use when Max asks for a swarm or wants work coordinated across parallel agents, including feature work and hillclimbs toward a measurable target.
---

# Swarm

Keep Max's conversation free for decisions and other work. One orchestrator per job owns the result. Implementers report to that orchestrator.

## Main session

Start when Max's outcome is clear and testable. If the outcome is unclear, propose a check and wait for agreement. If the constraints make the goal impossible, explain the conflict and ask which can change. Otherwise flag doubtful assumptions and proceed within scope.

- “Make imports 10× faster than master on the same corpus, preserving output and error behavior.”
- “Build the settings screen in `docs/settings.md`. Exercise each listed flow in the simulator and pass `make check`.”

Give the orchestrator the objective, checks, constraints, repo, model choices and how to reply. Give it the absolute path to [the orchestrator brief](references/orchestrator.md). Pass only the context it needs. Let it work without polling or relaying progress.

Keep one list of open actions across swarms. Surface new requests promptly, show outstanding ones when Max returns and send each answer to the right orchestrator. Check any file handoffs on Max's next turn. Before reporting success, check the diff against the original objective and constraints and confirm every required check passed on the delivered revision. Send gaps back to the orchestrator.

## Choosing agents

Prefer the harness's own background agents, messages and completion events. Use a native orchestrator if it can delegate, stay active while Max does other work and return results privately to this session. Otherwise start a separate session. Choose independently for each implementer.

- In Codex, use `spawn_agent` with `fork_turns: "none"` for a fresh context. Use `send_message` while it's running and `followup_task` after it finishes.
- In Claude Code, use a background `Agent` and `SendMessage`. Give each agent an explicit model.
- In agy, use native subagents when available.

Honor Max's model choices. Defaults are Opus in Claude Code, Astra in Codex and Neon in agy. Keep the main session light. Use high effort for delegated work, with persistent on Astra for hard problems where the agent can measure and improve its own attempts.

Read [separate sessions](references/sessions.md) only when native delegation falls short. For visible workers, ask to run the orchestrator and workers in [Rex panes](references/rex.md) for this job unless Max already authorized it.

## Permissions

Pass these boundaries to every agent. Stay within Max's authorization and the repo's rules, even with full permissions. Ask through the main session before irreversible actions, bulk deletion of pre-existing files, sending messages on Max's behalf, installing substantial dependencies or first access to a non-service-account credential in 1Password, unless Max already authorized that action. Keep secrets out of briefs and reports.
