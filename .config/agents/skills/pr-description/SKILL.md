---
name: pr-description
description: How to write a GitHub pull request description. Use whenever you create or update a PR body, including the draft PR that cross-review opens.
---

# pr-description

Write for Max skimming a list of PRs. Keep internal notes out of the public description. Only the summary and any risk flag are visible. Always include the exact attribution toggle below, even in drafts. Keep every other detail inside that block.

## Layout

    <1-2 sentences: describe the change in plain words. Include the reason only when supported. Leave unknown details out. No "This PR".>

    > [!WARNING]
    > **High risk: <authentication | security | data schema>.** <what exactly changes, and what breaks if it's wrong>

    <details>
    <summary><i>PR written by <model> on behalf of @maxpetretta</i></summary>

    ### Evidence
    ### Change
    ### Risk
    ### Follow-ups

    </details>

- Leave a blank line after the `<summary>` line and before `</details>`, or the Markdown inside won't render. Markdown doesn't render inside `<summary>`, so the toggle line uses `<i>` for italics.
- Name the model only, such as Claude Opus 5.5 or GPT Sol 6.1, with no reasoning or effort level. Nothing goes after `</details>`.
- Omit empty sections. Show a warning only for a risk flag or missing direct evidence.

## Evidence

Show what you verified in this session against the final change. Separate observed results from predictions.

- UI: one MP4 recording trimmed to the changed interaction (15 s or less), plus before and after screenshots of each changed state, one per distinct flow. Put before and after side by side in a two-column table. See [media](references/media.md) for capture and upload. When Max supplied the original screenshot or recording, show the after alone. A small fix or tweak (cross-review's definition of a small change) shows the after alone, from one capture at sign-off, with a recording only when the change is motion; when nothing visible changed, the test or command evidence below stands alone.
- Behavior and logic: the exact test or command, failing before and passing after, as trimmed output in a `console` block. Add logs when that's where the effect shows.
- Architecture, dependencies, packages: a Mermaid diagram of only the affected part (see [diagrams](references/diagrams.md)).

- No evidence possible: start the section with `No direct evidence: <reason>` and repeat it in the visible warning. Never present mocked tests as proof of UI behavior.

## Risk flags

Add the visible warning when the change touches:

- authentication: sign-in, sessions, tokens, pairing
- security: permissions, secrets, crypto, sandboxing, input crossing a trust boundary
- data schemas: migrations, stored formats, wire protocols, anything persisted

Name the category, the file or area, and what fails if it's wrong. Keep missing evidence distinct from high risk.

## Change

Show how the change works with a small tree sketch, pseudocode or a diagram. Use Mermaid for architecture and package changes. Skip the file inventory.

## Risk

One line: **Rollback:** two-way (revert) or one-way (why). **Blast radius:** who or what is affected.

## Keep it current

Rewrite the body when the change has moved, so the evidence matches the head commit. During a review, do it once, after the last round and before marking the PR ready, not after each round. Declined review nits go in Follow-ups.
