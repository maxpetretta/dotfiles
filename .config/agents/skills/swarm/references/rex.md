# Interactive agents in Rex

Use the `rex` skill for layout and [separate sessions](sessions.md) for launch flags and handoffs. Run commands in panes only when Max explicitly authorizes that route for the job. Keep block IDs. Never send input to Max's pane or your own.

Give each visible swarm its own session. Split beside the main pane if it's dedicated to this job. For another job, leave the main tab in place and start a new session. The orchestrator can use native workers alongside visible ones.

```sh
rex split -b "$REX_BLOCK" --split=right -c <repo> --label orchestrator --json -- <launch> <prompt>
rex new <job> -c <repo> --json -- <launch> <prompt>
```

Use native messaging first. To reach an interactive agent without it, send a single line and pause before Enter so Codex doesn't treat it as part of a paste.

```sh
rex send -b <block> 'from orchestrator: <message>' && sleep 1 && rex send-key -b <block> enter
```

## Workers in tabs

Only an orchestrator with its own dedicated Rex pane can receive hook input. For a visible swarm, put it there first. Have each tab worker end its turn when finished or stuck with the result or question as its final message. Tell tab workers to clear `SWARM_PARENT` for nested CLIs (`env -u SWARM_PARENT …`) so descendants cannot report as the worker.

```sh
rex window new <piece> -c <repo> --focus=false --json \
  --env SWARM_PARENT="$REX_BLOCK" --env SWARM_NAME=<piece> --env SWARM_DIR="<absolute-run-dir>" \
  -- <launch> <hook-flag> <prompt>
```

- Claude Code uses `--settings ~/.agents/skills/swarm/claude-hooks.json`.
- Codex uses `-c notify="[\"$HOME/.agents/skills/swarm/swarm-notify\"]"`. This replaces the session's notifier. To preserve it, append its command and arguments as additional array elements.
- agy uses the installed Stop hook in `~/.gemini/config/hooks.json`. No extra flag.

The hook saves `from-<piece>.md` and sends a notice to the orchestrator. A turn can end with background work still running. Read the result before giving that worker another turn, which overwrites it. Use a background wait or a scheduled check for outstanding tabs if available. If a result is overdue, check the file and `notify.log` before inspecting the pane with `rex capture -b <block> --trim | tail -n 100`. Recover finished work before restarting a worker.
