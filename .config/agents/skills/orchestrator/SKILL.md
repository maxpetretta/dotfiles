---
name: orchestrator
description: Hands a large, multi-part job to a separate orchestrator so the session Max talks to stays quiet. The orchestrator writes a contract, runs worker subagents in parallel, checks and reviews their work, and comes back only with things Max has to do and one final report. Use when Max says "orchestrate", "orchestrator", "swarm" or "main session", or asks for a build big enough to need several parallel workers.
---

# Orchestrator

Running a swarm from the session Max talks to is noisy. Workers and scripts keep starting and finishing, and a request like "add this key to GitHub" scrolls away before Max sees it. So the work is split into three layers. You are the main session, the one Max talks to. Below you, an orchestrator runs the job and takes all of that noise. Below it, workers each do one piece. Worker results stop at the orchestrator. You hear from it when Max has to do something, and once more when it has finished.

## What you do

Brief the orchestrator once with the goal, the repo, the constraints, what done means and which models to use. Then leave it alone. Don't poll it and don't relay its progress to Max. Keep talking to Max about whatever else comes up, and if Max has another independent task, start a second orchestrator for it.

Keep a list of the things orchestrators have asked Max to do, one line each, like "add `DEPLOY_KEY` to the repo's GitHub secrets". Show it whenever Max comes back, until Max says an item is done, and then tell the orchestrator that asked.

When a final report comes in, check it yourself before you tell Max the work is done. Read the diff and run the tests.

## What the orchestrator does

Give the orchestrator this section along with the task.

Before any worker runs, write a contract file in the repo. It says which worker owns which files, the interfaces and data shapes they share, and the commands that check the work.

Then write one brief per builder. Each builder owns files nobody else touches and works from the contract. Run them in parallel. Their output stays with you, and none of it goes to the main session.

When the builders finish, run typecheck, tests and build yourself. Then start one reviewer per file or area to review against the contract, and keep fixing until everything is clean.

Sometimes you need a person: for keys or credentials, an approval, a decision with no sensible default, or a command that was denied. Send the main session one message that says what to do, why, and what it blocks. Send it once and carry on with everything it doesn't block. If it is still open at the end, put it in the final report.

Finish with one report: what was built and where, which checks you ran and how they came out, what's left, and any action items still open.

## Models

Max usually names the model for each layer in the first message. Use those. If the message doesn't, every layer runs on the harness's own model: Opus in Claude Code, GPT-6.3 Astra in Codex, Gemini Neon in agy. Reviewers use the implementers' model.

Opus (`claude-opus-5-5`) and Fable (`claude-fable-5-2`) run in Claude Code, Astra (`gpt-6.3-astra`) and Sol (`gpt-6.2-sol`) in Codex, and Neon in agy, where the effort is part of the model name (`gemini-4-neon-low`, `-medium`, `-high`, `-xhigh`). If a layer needs a model your harness doesn't run, start it through that harness's CLI, as described under Wiring.

The main session runs at low reasoning effort. The orchestrator runs at high. Implementers run at high for standard features, and at high or persistent for hillclimbs. Persistent exists only on GPT-6.3 Astra, where the orchestrator uses it too. Every other model stays on high.

## Wiring

The orchestrator has to be able to start its own workers and send messages up to the main session.

When the orchestrator runs in your own harness, start it as a child that can start its own workers. If that harness's subagents can't nest, make the orchestrator its own session. Claude Code's subagents can't nest, so in the desktop app start the orchestrator with `start_session` (initiation `user_asked`, context `fresh`, and `use_worktree: true` if it will write code). It sends action items with `SendMessage`, and its end-of-turn note is the final report. Where Claude Code has no `start_session`, run the orchestrator as a `Workflow` if Max invoked this skill by name, and otherwise through `claude -p` as below.

When the orchestrator runs on another harness, start that harness's CLI in the background from the repo, with the orchestrator brief as the prompt:

- Claude Code: `claude -p --model claude-opus-5-5 --effort high`
- Codex: `codex exec -m gpt-6.3-astra -c model_reasoning_effort=persistent` (or `high` on any other model)
- agy: `agy -p --model gemini-4-neon-high`

Its output is the final report. A headless run can't message you while it works, so have it append action items to `.orchestrator/needs-you.md` in the repo as they come up, and read that file whenever Max comes back. The orchestrator starts its workers through its own harness, or through these CLIs when they run on another model.
