# AGENTS.md: shared guidance

Guidance for agents working with this setup. These are conventions, not hard enforcement; the reviewer agent's tool restrictions in `agents/reviewer.md` are the hard boundary.

## Ask before shared writes and posting

Before writing to anything shared (comments, reviews, messages, PR/MR titles and descriptions, issue updates, chat, email, worklogs, or status changes), ask first. Local, reversible edits inside the working copy are fine. When in doubt, draft the text in the conversation and ask; do not post it.

## Browser work

Before doing any browser testing or verification yourself, or delegating it to another agent, load the `browser-test` skill and follow it. Pass along, to whoever picks up the work:

- the preflight confirmations (target build/role/harness, fixture app up, browser/driver readiness confirmed via the harness's check or a bounded WebDriver `/status` if you manage the driver directly), and
- the stopping rules (when to stop and report instead of pushing on).

Do not silently switch browsers, drivers, environments, or targets; surface the switch or ask first. For an explicit multi-browser request, report per browser and version. Report runs using the skill's split between method (`browser`, `api-only`, `not run`) and verdict (`pass`, `fail`, `blocked`); a browser run that finds a bug is a `fail`.

## Subagent titles

Titling a subagent is optional. If you choose to, you may use `Role · Model: Scope` when the model is known, otherwise `Role: Scope`. Never invent a model name.
