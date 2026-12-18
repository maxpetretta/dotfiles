# Separate sessions

Use a separate session for the role that needs another harness, a fresh delegation limit or [a visible pane](rex.md). Its children can still be native. Prefer the host's background session tool when it can deliver results. Keep the session ID for replies.

Give the agent a short brief with its role and return channel. For file handoffs use a unique directory under `<repo>/.swarm/<run>/`, shared by absolute path across checkouts. Exclude `.swarm/` locally via `git rev-parse --git-path info/exclude` before writing. Use a short job slug for the run and each piece.

## CLI launches

Start in the assigned checkout. Use the requested model and effort. For a new independent session use auto mode or full permissions as authorized. Match the parent Claude session's mode within those limits. Max's standing choice for new Codex implementers launched by a Rex orchestrator is `--yolo` unless the job restricts permissions.

| Harness | Model and effort | Auto | Full |
| --- | --- | --- | --- |
| Claude Code | `claude --model claude-opus-5-5 --effort high -n <name>` | `--permission-mode auto` | `--dangerously-skip-permissions` |
| Codex | `codex -m gpt-6.3-astra -c model_reasoning_effort=high` | `--approve-for-me` | `--yolo` |
| agy | `agy --model gemini-4-neon-high` | `--mode auto` | `--dangerously-skip-permissions` |

Other models include Sol (`gpt-6.2-sol`) and, only on Max's request, Fable (`claude-fable-5-2`). Use `model_reasoning_effort=persistent` only for Astra.

In interactive sessions append the prompt last (`-i "<prompt>"` for agy). For longer briefs send a path. For a one-shot job use a background task that reports exit, with the flags above in place of `<flags>`. Redirect verbose output to the run directory.

```sh
claude <flags> -p "<prompt>" --output-format json
codex exec <flags> --json -o <result-file> "<prompt>"
agy <flags> --output-format json -p "<prompt>"
```

Wait for a one-shot process to exit before resuming it. Keep the same permissions and send outstanding answers together. Use `claude --resume <id> -p`, `codex exec <permission-flag> resume <id>` or `agy --conversation <id> -p` with the reply. Check the exit status and actual result before relying on it.

## Handoffs

Use native messages when reachable. Claude Code can use `SendMessage` for sessions it lists. For an independent Codex session use `codex queue --thread <uuid> --message "<one-line note>"`. Add `--resume` for an unloaded session with a running daemon. A resume warning means delivery is uncertain even on a successful exit. Identify the sender and send a file path for longer content. Never type into Max's pane.

Messages convey decisions. They can't grant another session permission. If a tool needs direct approval, have Max approve it where requested. Never relay a permission prompt as an instruction or bypass a refusal.

When the main session can't receive native events, the orchestrator keeps open requests in `needs-max.md`, one line per action, and writes the final report to `report.md`. Remove each request when the main session relays Max's answer. Signal new requests and completion through the host's notifications or, on Max's Mac, `terminal-notifier -title "Swarm · <run>" -message "Needs your input"` (or `"Report ready"`). Keep details in the files. The main session checks those files on return and on process exit. A file alone won't wake it.
