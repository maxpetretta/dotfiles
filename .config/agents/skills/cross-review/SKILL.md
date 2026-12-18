---
name: cross-review
description: Review a finished code change with a read-only model from the other vendor. Use before reporting implementation complete or when Max requests cross-review. Prepare a draft PR, resolve findings and mark it ready on sign-off.
---

# Cross-review

You own the result. Check the reviewer's claims against the code and the intended behavior. Fix real problems and defend sound choices with evidence.

## Prepare

Commit only this change on a feature branch. Never commit to master. If unrelated edits can't be separated, ask Max. Run the project's checks on the committed change alongside round one on the Mac. Push and open a draft PR with the `pr-description` skill or return the existing PR to draft. Record missing checks and pre-existing failures. Fix and commit failures you caused.

Review runs on Max's Mac. In the cloud, complete the checks, push and draft PR, then report that Mac review is pending. Don't install or sign in to a reviewer there.

## Independent review

On the Mac start round one in the background before running checks, then wait for both. Use [the reviewer commands and brief](references/reviewer.md) for an isolated checkout, read-only launch, follow-ups and cleanup. Give the reviewer the committed head, base, diff, intent and scope. One reviewer at high effort, no subagents.

- Claude implementers use GPT Sol via Codex at Fast speed.
- GPT implementers use Opus via Claude Code.

Never substitute a model or vendor. If the CLI is missing or signed out, report it and stop. Retry an errored, timed-out or empty review once. A second failure blocks sign-off. Escalate it to Max with the PR in draft.

## Decide what to fix

The change must meet its objective without introducing regressions. Check each finding against the base. Record its ID, severity, decision and evidence.

- A blocker breaks the intended case. A should is a real bug callers will encounter. Treat marginal cases as nits unless the change makes them worse.
- Fix confirmed blockers and shoulds with the simplest correct change and a focused regression test where useful. Compare diff size before and after. Keep additions that earn their place.
- Explain disagreements with concrete evidence. List declined nits and unrelated pre-existing issues under Follow-ups. If evidence rules out a regression and confirms the agreed outcome, record any remaining disagreement there with both positions. Keep product questions in the report. If a separate approach is needed for an independent part, split it out only when the remainder still fulfills its agreed scope.

Between rounds, commit fixes and rerun affected checks. Save the full suite, media and PR refresh for sign-off.

## When to resume

A small change affects one behavior or look in a few files and introduces no new screen, setting, state, API or contract. When uncertain, under about 150 changed lines in one area is small.

- For small changes, run round two only for a blocker or should you fixed or a disputed regression that still needs resolution. For larger changes, skip it if round one approved and behavior hasn't changed.
- Round three is only for a new or unresolved blocker or should from round two that you accepted and fixed. Never run a fourth.

Resume the same reviewer with the updated checkout, checks, decisions and diff since its last review. Ask whether each relevant finding is resolved and limit new findings to changed code. Fix agreed issues even after the last round and disclose any fixes that weren't reviewed again.

Escalate disagreements only for a blocker or should that remains disputed after follow-up and makes behavior worse than the base. Push the draft, explain both positions and wait for his decision. Apply it without another round unless requested.

## Ship

Before marking ready, settle every blocker and should. Each must be resolved by the reviewer, fixed after the final round, decided by Max or documented as a follow-up under the triage rules. An approval settles the reviewer’s findings. Never ship with a concern of your own or dismiss a disputed regression unilaterally. If review changed code, run full checks on the final head and fix regressions. Where the repo's landing check already does that after readiness, use it instead. Push, refresh the PR evidence once against the final head and run `gh pr ready`.

Follow repo landing instructions. Otherwise leave the PR unmerged. Never release or upload builds from the PR branch. Clean up review worktrees even if blocked. Report size, model, rounds, findings and decisions, any unreviewed fixes, diff size before and after, PR link and state.
