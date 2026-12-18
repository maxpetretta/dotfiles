---
name: swarm
description: Use when Max asks to swarm, orchestrate or coordinate work, or wants a job split across several agents running in parallel, whether that is a hillclimb toward a number or a feature built by parallel implementers. Covers the main session, orchestrator and implementer layers, the Rex layout, how to launch Claude Code, Codex and agy with the right model, effort and permissions, and how the agents message each other.
---

# Swarm

Running a swarm from the session Max talks to is noisy. Implementers and scripts keep starting and finishing, and a request like "add this key to GitHub" scrolls away before Max sees it. So the work is split into three layers. You are the main session, the one Max talks to. Below you, an orchestrator runs the job and takes all of that noise. Below it, implementers each do one piece. Implementer results stop at the orchestrator. You hear from it when Max has to do something, and once more when it has finished.

## Objectives

A swarm needs an objective it can check for itself. Some swarms are hillclimbs, where the objective is a number to hit or a reference to match. Many are feature work, where the point of the swarm is to build the pieces in parallel, and the objective is what to build plus the checks that say it is done.

Good objectives:

- "Make the import benchmark 10x faster than it is on master."
- "Differentially test the Go node against the Rust node and close every gap."
- "Find every implicit state machine in `sync/`, encode its states in the type system, and keep `make check` passing."
- "Build the settings screen in `docs/settings.md`. It's done when every flow listed there works in the simulator and `make check` passes."

Bad objectives:

- "Optimize the importer." It has no number and no baseline.
- "Fix all the bugs." There is nothing to test against.
- "Improve the settings screen." There is no spec and no check.

If Max's request has no objective like the good ones, propose one and get a yes before you start.

## What you do

Brief the orchestrator once with the objective, the repo, the constraints and which models to use. Then leave it alone. Don't poll it and don't relay its progress to Max. Keep talking to Max about whatever else comes up, and if Max has another independent job, start a second swarm for it.

Keep a list of the things orchestrators have asked Max to do, one line each, like "add `DEPLOY_KEY` to the repo's GitHub secrets". Show it whenever Max comes back, until Max says an item is done, and then tell the orchestrator that asked.

When a final report comes in, check it yourself before you tell Max the work is done. Read the diff and measure it against the objective.

## What the orchestrator does

Give the orchestrator this section and every section after it, along with the job.

You get an objective you can check. How you split the work, how many implementers you start and whether they review each other's output are up to you. For feature work, split it so the pieces can be built at the same time. A few things are fixed.

Implementer output stays with you, and none of it goes to the main session. Tell every implementer to leave its changes uncommitted and not to push, open a PR or run a review workflow. Committing, and whatever the repo's instructions require of a finished change, are yours to do once, at the end. Tell implementers that share a checkout which files are theirs, so they stay off each other's.

Keep going until you meet the objective, and check it on the code you hand over, after the last change. If you can't get there, report how far you got and what stopped you.

Sometimes you need Max: for keys or credentials, an approval, a decision with no sensible default, or one of the actions under Permissions. Send the main session one message that says what to do, why, and what it blocks. Send it once and carry on with everything it doesn't block. If it is still open at the end, put it in the final report.

Finish with one report: what was built and where, the objective and what you measured, what's left, and anything still waiting on Max.

## Permissions

Every agent below the main session runs in its harness's auto mode or with full permissions. Almost nothing should stop to ask. Reading files, writing files, most git commands and running scripts never do. Only an action that can't be undone waits for Max, for example:

- Deleting a large number of files that existed before the session. Files you created yourself are fine to delete.
- Sending a message outside this machine as Max or as Max's agent.
- Installing a new, non-trivial dependency in the project or on the machine.
- Reading a credential from 1Password for the first time, unless it already belongs to a service account.

Neither mode reliably stops you on these, so stop yourself in both: don't take the action, and send it up as something Max has to do or approve.

## Rex

Swarms almost always run in Rex. Max asking for a swarm is the go-ahead to start its agents in Rex panes and to send them messages. The `rex` skill has the commands.

- A new swarm gets its own Rex session, named for the job. If your session already holds other work, make a new one (`rex new`), move your tab into it (`rex window move --to`), and close the empty tab it started with.
- When you already run one swarm, leave your tab where it is. Start the next swarm's orchestrator as the first tab of a new session of its own (`rex new <job> -c <repo> --json -- <launch command>`), with its implementers in that session's tabs.
- The orchestrator's pane sits to the right of the main session's: `rex split -b "$REX_BLOCK" --split=right -c <repo> --label orchestrator --json -- <launch command>`.
- Each implementer gets a tab of its own, named for its piece. The orchestrator opens them: `rex window new <piece> -c <repo> --focus=false --json -- <launch command>`.

Keep the block ID each command returns. It is how you message that agent.

Outside Rex, start the orchestrator as its own session if the harness has one (`start_session` in the Claude Code desktop app). Otherwise run its launch command in print mode in the background, with the model, effort and permission flags from the Launching table: `claude -p … --output-format json`, `codex exec … --json -o <report file>`, `agy -p … --output-format json`. Keep the session ID from its output. The orchestrator's implementers are then its own subagents, or print-mode runs of another harness when a piece needs a model its own harness doesn't have.

A print-mode run can't be messaged and can't message you, whatever the harness. Have each one append what it needs to its own file, `.swarm/<run name>/needs-you.md`, and read those files when the run exits and whenever Max comes back. To answer, wait for the run to exit, then resume it once with everything it's waiting on, passing the same permission flag as at launch: `claude -p --resume <id> …`, `codex exec <permission flag> resume <id> …`, `agy -p --conversation <id> …`.

## Launching

Max usually names the model for each layer in the first message. Use those. If the message doesn't, every layer runs on the harness's own model: Opus in Claude Code, GPT-6.3 Astra in Codex, Gemini Neon in agy. Opus (`claude-opus-5-5`) and Fable (`claude-fable-5-2`) run in Claude Code, Astra (`gpt-6.3-astra`) and Sol (`gpt-6.2-sol`) in Codex, and Neon in agy.

Set effort by role. The main session runs at low. The orchestrator runs at high, or persistent on Astra. Implementers run at high, and implementers on a hillclimb may use persistent on Astra. Persistent exists only on Astra; any other model uses high where Astra would use persistent.

| Harness | Auto mode | Full permissions |
| --- | --- | --- |
| Claude Code | `claude --model claude-opus-5-5 --effort high --permission-mode auto -n <name>` | `claude --model claude-opus-5-5 --effort high --dangerously-skip-permissions -n <name>` |
| Codex | `codex -m gpt-6.3-astra -c model_reasoning_effort=high --approve-for-me` | `codex -m gpt-6.3-astra -c model_reasoning_effort=high --yolo` |
| agy | `agy --model gemini-4-neon-high --mode auto` | `agy --model gemini-4-neon-high --dangerously-skip-permissions` |

- Swap in the model and effort for the role. On agy the effort is part of the model name (`gemini-4-neon-low`, `-medium`, `-high`, `-xhigh`).
- For persistent on Astra, use `-c model_reasoning_effort=persistent`.
- Write the brief to a file and pass a one-line prompt that points to it as the last argument: `claude "<prompt>"`, `codex "<prompt>"`, `agy -i "<prompt>"`.
- Start Claude Code sessions with full permissions only when the Claude Code session above them has full permissions too. Otherwise use auto. A session with full permissions holds every message from one without until Max approves it.

## Messaging

Messages go up and down one layer at a time. Implementers talk to the orchestrator, and the orchestrator talks to the main session. Every brief names the agent's parent and how to reach it.

Between two Claude Code sessions, use the harness. Name each session at launch with `-n`, then send to that name with `SendMessage`. `ListAgents` shows the name of a session that was started without one, such as the main session. To hear when a session finishes its turn, set `notify_when_idle` on a message to it. If `ListAgents` doesn't show the other session, go through Rex when both of you are in Rex panes. With neither available, run the lower session in print mode instead, as described under Rex.

For any other pair in Rex, including Codex to Codex, agy to agy, and two different harnesses, go through Rex. Neither Codex nor agy can message another running session of its own. Type into the other agent's pane and press Enter:

```sh
rex send -b <block> 'from orchestrator: <message>' && rex send-key -b <block> enter
```

Say who the message is from, and keep it to one line. Put anything longer in a file and send the path. Give each agent its parent's block ID in its brief so it can report back the same way. Don't send to your own pane.

Only read another agent's pane when it has gone quiet for longer than its piece should take: `rex capture -b <block> --trim | tail -n 100`.

An implementer may use its own harness's subagents for its piece. Their output stays with that implementer.
