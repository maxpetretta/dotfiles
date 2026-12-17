---
name: orchestrator
description: Hands a large, multi-part job to a separate orchestrator so the session Max talks to stays quiet. The orchestrator runs the workers, measures the result against the target, and comes back only with things Max has to do and one final report. Use when Max says "orchestrate", "orchestrator", "swarm" or "main session", or asks for a build big enough to need several parallel workers.
---

# Orchestrator

Running a swarm from the session Max talks to is noisy. Workers and scripts keep starting and finishing, and a request like "add this key to GitHub" scrolls away before Max sees it. So the work is split into three layers. You are the main session, the one Max talks to. Below you, an orchestrator runs the job and takes all of that noise. Below it, workers each do one piece. Worker results stop at the orchestrator. You hear from it when Max has to do something, and once more when it has finished.

## What you do

Brief the orchestrator once with the goal, the repo, the constraints, which models to use, and a target it can measure: a number to hit, a reference to test against, or checks that must pass. "Make the import benchmark 10x faster than it is on master" works and "optimize it" doesn't. If Max's request has no target, propose one and get a yes before you start. Then leave it alone. Don't poll it and don't relay its progress to Max. Keep talking to Max about whatever else comes up, and if Max has another independent task, start a second orchestrator for it.

Keep a list of the things orchestrators have asked Max to do, one line each, like "add `DEPLOY_KEY` to the repo's GitHub secrets". Show it whenever Max comes back, until Max says an item is done, and then tell the orchestrator that asked.

When a final report comes in, check it yourself before you tell Max the work is done. Read the diff and measure it against the target.

## What the orchestrator does

Give the orchestrator this section along with the task.

You get a goal and a target you can measure. How you split the work, how many workers you start and whether workers review each other's output are up to you. A few things are fixed.

Worker output stays with you, and none of it goes to the main session. Tell every worker to leave its changes uncommitted and not to push, open a PR or run a review workflow. Committing, and whatever the repo's instructions require of a finished change, are yours to do once, at the end. Tell workers running at the same time in one checkout which files are theirs, so they stay off each other's.

Keep going until you hit the target, and measure on the code you hand over, after the last change. If you can't get there, report how far you got and what stopped you.

Sometimes you need a person: for keys or credentials, an approval, a decision with no sensible default, or a command that was denied. Send the main session one message that says what to do, why, and what it blocks. Send it once and carry on with everything it doesn't block. If it is still open at the end, put it in the final report.

Finish with one report: what was built and where, the target and what you measured, what's left, and any action items still open.

## Models

Max usually names the model for each layer in the first message. Use those. If the message doesn't, every layer runs on the harness's own model: Opus in Claude Code, GPT-6.3 Astra in Codex, Gemini Neon in agy.

Opus (`claude-opus-5-5`) and Fable (`claude-fable-5-2`) run in Claude Code, Astra (`gpt-6.3-astra`) and Sol (`gpt-6.2-sol`) in Codex, and Neon in agy, where the effort is part of the model name (`gemini-4-neon-low`, `-medium`, `-high`, `-xhigh`). If a layer needs a model your harness doesn't run, start it through that harness's CLI, as described under Wiring.

Set effort by role at launch. The main session runs at low. The orchestrator runs at high, or persistent on GPT-6.3 Astra. Workers run at high, and workers on a hillclimb may use persistent on Astra. Persistent exists only on Astra; any other model uses high where Astra would use persistent.

## Wiring

The orchestrator has to be able to start its own workers and send messages up to the main session.

When the orchestrator runs in your own harness, start it as a child that can start its own workers. If that harness's subagents can't nest, make the orchestrator its own session. Claude Code's subagents can't nest, so in the desktop app start the orchestrator with `start_session` (initiation `user_asked`, context `fresh`, and `use_worktree: true` if it will write code). It sends action items with `SendMessage`, and its end-of-turn note is the final report. Where Claude Code has no `start_session`, start the orchestrator with `claude -p` as below.

When the orchestrator runs on another harness, or there's no session to start, run that harness's CLI from the repo with the orchestrator brief as the prompt, allowed to edit files:

- Claude Code: `claude -p --model claude-opus-5-5 --effort high --permission-mode auto --output-format json`. The JSON has `session_id` and the report in `result`.
- Codex: `codex exec -m gpt-6.3-astra -c model_reasoning_effort=persistent -s workspace-write --json -o <report file>` (`high` on any other model). The session ID is in the `thread.started` event.
- agy: `agy -p --model gemini-4-neon-high --mode auto --output-format json`. The JSON has the conversation ID and the response.

Run it in the background and save its output to a file. If your harness doesn't tell you when a background command exits, have one background subagent wait for it and return the final report. A headless run can't message you while it works, so give each run its own mailbox, `.orchestrator/<run name>/needs-you.md`, keep its session ID with it, and read the mailboxes whenever Max comes back. When Max finishes an item a run needed, hold the answer until that run has exited, then resume it once with everything it's waiting on (`claude -p --resume <id>`, `codex exec resume <id>`, `agy -p --conversation <id>`). The orchestrator starts its own workers through its harness, or through these CLIs when they run on another model.
