---
name: skill-audit
description: Review, trim or benchmark agent skills, check when they trigger, or re-evaluate them after a model change. Use for a brief read-only critique or a blind comparison of how agents actually handle tasks.
---

# Skill audit

A skill earns its context when it improves decisions or preserves a requirement. A model can recite a rule and still fail to apply it.

## Match the request

For a quick review, read the skill and relevant project instructions. Identify conflicts, unnecessary context and decisions the agent might get wrong. Give concrete edits and distinguish predictions from tested behavior. Leave files alone unless asked to change them.

For an edit, snapshot the originals outside the paths the harness loads. Preserve task-specific conventions, permissions, verification and output formats. Remove redundant advice and move infrequent procedures into linked references. Keep the description under 1,024 characters and name the requests that should trigger it. Change one behavior at a time where practical.

To test discovery, install the skill in an isolated test environment. Try matching requests and similar requests outside its scope in fresh sessions. Check whether the harness loads it without supplying its text. Report discovery separately from behavior.

## Test behavior

Use fresh sessions for each skill, case and condition. Compare the same tasks without supplied instructions, with the original and with the proposed revision. If there is no candidate, compare the first two. Use the user's normal model and reasoning settings for that role unless asked otherwise. Keep the harness and available capabilities consistent within comparisons.

Choose realistic decisions, including situations where action is warranted and similar ones where it isn't. Ask what the agent would do without naming the expected behavior. Write the pass criteria before collecting answers. Base them on the user's goal and authoritative requirements. Flag questionable rules instead of scoring obedience to them.

Keep cases independent. Give answerers only their scenario and assigned instructions. Restrict tools to the minimum needed where the harness allows, with no access to labels, other versions, prior answers or the rubric. For hypothetical questions permit only reading the supplied references. Use disposable fixtures for action tests. Check session IDs and available tool logs for contamination. Rerun compromised cases and disclose limits on isolation.

Mask the source of each answer, judge the actual decisions and freeze ratings before revealing labels. Record partial answers, failures and technical errors separately. Repeat consequential or inconsistent cases in fresh sessions within the agreed budget. If a revision loses a required behavior, restore the smallest useful instruction and retest it alongside a similar case. Stop when the evidence supports the change or further trials would require a new decision. Report uncertainty.

## Deliver

Report the skill revision, model and effort, cases, results, meaningful regressions and context cost. Distinguish loaded text from optional references and hypothetical answers from live behavior. Retain the probes, scores and rationale for later comparisons without exposing private fixtures. Reuse valid probes on model changes and add new cases where the task has changed.

When asked to ship, verify references, scripts, installation paths and any trigger changes. Keep unrelated skills separate. Follow the repo's review and release rules.
