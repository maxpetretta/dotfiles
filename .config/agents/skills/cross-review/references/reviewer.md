# Running the reviewer

Use a fresh scratch directory `$R` outside the repo. Keep the briefs, diff, ledger and replies there. The commands below use shell variables. Set `$REPO` to the absolute path of the detached review checkout.

## Prepare

Fetch origin and record the merge base of HEAD and the remote default branch as `$BASE`. Save `git diff "$BASE"...HEAD` to `$R/diff.patch`. Use `git worktree add --detach "$R/head" HEAD` for the reviewer. If your checkout has uncommitted changes, run checks in a second clean worktree (`git worktree add --detach "$R/checks" HEAD`). Keep build output out of the review checkout.

## Brief

    Review only. Do not edit, run commands that change anything, commit, push, comment, or start subagents.
    Repo: <abs path>  Base: <sha>  Head: <sha>
    Intent: <1-2 sentences>  Out of scope: <list>  Checks: running while you review; failures and their fixes come in round 2
    Diff: <$R/diff.patch path>. Read the surrounding code and callers.
    Find bugs, broken callers, gaps against the intent, and missing handling the intent requires.
    Skip style unless it hides a bug. Flag code, tests, or guards the intent does not need.
    blocker = the intended case is wrong. should = a real bug callers will hit within the intent. nit = everything else.
    Reply exactly:
    VERDICT: APPROVE or CHANGES
    S1 [blocker|should|nit] <file>:<line> <claim>. Fix: <suggestion>

## Launch

Keep the read-only flags on every call. Global allow lists can grant write access. Give Claude only Read, Grep and Glob and exclude MCP servers. Codex needs a read-only sandbox, user config disabled and Fast tier (`priority`) on every round. Never use Ultrafast for review.

Codex (reviewer = Sol):

    codex exec -m gpt-6.2-sol -c model_reasoning_effort=high -c service_tier='"priority"' -s read-only \
      --ignore-user-config -C "$REPO" --json -o "$R/round1.md" - < "$R/brief.md" > "$R/round1.jsonl"
    # rounds 2 and 3 resume the same session (resume takes no -s or -C; pass the sandbox as config, run it in the repo):
    cd "$REPO" && codex exec resume "$THREAD_ID" -c sandbox_mode='"read-only"' -c model_reasoning_effort=high \
      -c service_tier='"priority"' --ignore-user-config -o "$R/round2.md" - < "$R/followup.md"

Take `$THREAD_ID` from the session-start event in round1.jsonl.

Claude (reviewer = Opus):

    claude -p --model claude-opus-5-5 --effort high --tools "Read,Grep,Glob" --strict-mcp-config \
      --output-format json < "$R/brief.md" > "$R/round1.json"
    # follow-up: same flags plus --resume "$SESSION_ID" (from .session_id in round1.json)

For each follow-up move the review checkout with `git -C "$R/head" checkout --detach <new-head>`. Use the round number in output filenames. Keep the original session, model and effort.

## Escalation

For each disputed regression give Max a concrete choice.

      S2 [should] api/sync.ts:88 — <reviewer's claim>
      Reviewer: <their position, 1-2 lines>
      Implementer: <your position and evidence, 1-2 lines>
      Options: fix as suggested / keep as is / <other>

For a failed round, give the error and retry result instead.

## Cleanup

After marking ready or stopping for escalation or a missing reviewer, trash each scratch worktree by its exact resolved path and run `git worktree prune`. Do this separately from shipping. Leave the original checkout alone.
