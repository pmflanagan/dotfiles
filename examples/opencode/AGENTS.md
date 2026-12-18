# AGENTS.md: shared guidance

Guidance for agents working with this setup. These are conventions, not hard enforcement; the reviewer agent's tool restrictions in `agents/reviewer.md` are the hard boundary.

## Ask before shared writes and posting

Before writing to anything shared (comments, reviews, messages, PR/MR titles and descriptions, issue updates, chat, email, worklogs, or status changes), ask first. Local, reversible edits inside the working copy are fine. When in doubt, draft the text in the conversation and ask; do not post it.

Before creating an approved PR/MR, check the live destination repo and base branch for equivalent content — search by the ticket and the source PR set, not the head branch name. If an equivalent already exists, report and link the match instead of creating a duplicate. If the check is unavailable (no network, missing credentials, or the destination cannot be queried), pause creation until it can be performed. No extra confirmation is needed when the PR/MR was already approved and the check finds no match.

## AI attribution in commits and PR descriptions

**Commits:** Add one `Assisted by: <Model Name>` trailer on its own line for each AI model that contributed to the commit, separated from the body by a blank line, alongside any `Signed-off-by:` or other trailers. Never combine multiple models on one line.

**PR/MR descriptions:** Include an `Assisted by: <Model Name>` line for every AI model that contributed to the branch, ensuring each one renders on its own newline in Markdown (for example, separated by blank lines or `<br>` / trailing line breaks). Do not let Markdown collapse consecutive lines into one paragraph, and never combine multiple models on one line.

Use each model's actual name as configured in your setup, never wrapper or combined names like `<Model> + <Team>`. Only list models that actually contributed to that commit or PR.

Commit trailer example:

```text
Assisted by: <Model A>
Assisted by: <Model B>
Assisted by: <Model C>
```

PR/MR description example:

```markdown
Assisted by: <Model A>

Assisted by: <Model B>

Assisted by: <Model C>
```

## Browser work

Before doing any browser testing or verification yourself, or delegating it to another agent, load the `browser-test` skill and follow it. Pass along, to whoever picks up the work:

- the preflight confirmations (target build/role/harness, fixture app up, browser/driver readiness confirmed via the harness's check or a bounded WebDriver `/status` if you manage the driver directly), and
- the stopping rules (when to stop and report instead of pushing on).

Do not silently switch browsers, drivers, environments, or targets; surface the switch or ask first. For an explicit multi-browser request, report per browser and version. Report runs using the skill's split between method (`browser`, `api-only`, `not run`) and verdict (`pass`, `fail`, `blocked`); a browser run that finds a bug is a `fail`.

On an isolated single sign-on (SSO) or authentication wall, stop and hand off to a human once, using their normal signed-in browser: give the target link and only the non-secret deltas needed — never secrets, cookies, or session tokens, and no extra windows opened around the wall. Distinguish pre-provision eligibility (an account or fixture can be set up ahead of the run) from runtime proof (the login actually demonstrated during the run); eligibility is not proof, and a pre-provision check is never a passing browser run.

## Leads own the outcome

Whoever delegates owns the outcome, not just the worker.

- Before delegating, state the user-visible success condition — the observable outcome a user would accept, not the activity. Put it in the handoff so the worker knows what "done" means.
- On return, compare the returned evidence against that condition line by line. Worker claims of "done" are inputs, not proof; missing or contradicted evidence means the task is not complete.
- For consequential tasks (user-facing changes, shared config, migrations, anything hard to undo), independently run or inspect the cheapest potentially disconfirming check — one that could falsify the success claim, not a rerun of the worker's happy-path check. If it is inconclusive, say so rather than upgrade the claim.
- Stop when sufficient. Once you hold enough independent evidence to decide, accept and stop — do not demand further checks, even cheap ones, before close-out.
- Unmet success conditions are reported as partial or blocked, with the gap named — never as done with caveats buried in prose.
- Don't redo investigation another agent already handed you, and don't poll for results you don't need yet; use one bounded wait or ask the worker to report.
- If a prerequisite fails (missing dependency, denied permission, broken environment) or an approach repeats without progress, checkpoint: report state, what was tried, and the decision needed, instead of pushing the same path again.

## Escalation and cost discipline

- Escalate only after failure: move to a more capable or costlier agent only after a cheaper one has attempted and failed the same task, with the failure evidence named.
- Ask before each costly launch: delegating to an agent that incurs material cost requires explicit user approval each time; do not batch or pre-approve.
- Circuit-breaker: after two consecutive edit failures or three consecutive verification failures by the same agent on the same task, stop and checkpoint — report the state, what was tried, and the decision needed — instead of retrying or escalating. Provider, authentication, and environment failures do not count toward either streak.
- Match the worker to the task class; do not treat workers as interchangeable tiers. A quick lightweight pass is not a substitute for a scoped implementation worker on a multi-step change.

## Handoffs and offline verification

- Give workers exact, worktree-scoped lint, typecheck, and targeted test commands. Targeted tests guard the changed behavior — negative, null/NA, and regression cases where they catch a real failure mode, not as a quota.
- A handoff states a disposition: changed (list the files), no change needed (with evidence), or blocked (blocker and next action) — and marks each assigned check passed, failed, or not run (with a reason). A plan alone is not a completed implementation.
- Verification is offline by default: use repo-configured commands with dependencies present or installed local binaries; avoid implicit fetches (for example, a package runner pulling a tool it does not already have). If a tool is missing, report the check as not run with the reason; installing anything requires separate explicit approval.
- If call or dependency graph tooling is available and useful (architecture, callers, dependency questions), use it; skip known-file work — go straight to read/glob/grep — and don't repeat the same unindexed lookup per task. If it is not available, don't block on it.

## Worker guidance

- Comments and docstrings are for nonobvious reasons, constraints, and public contracts — not narration of what the code does; match surrounding style.
- New tests identify a distinct bug; prefer nearby tests and existing fixtures. Cover input variants at the owning layer (caller-level tests only for distinct behavior); no mechanical test-count quotas. Keep meaningful negative, null/NA, and regression coverage for the changed behavior.
- Never run `git stash`, `git checkout`, `git reset`, or otherwise rewrite branches or history unless the task explicitly assigns that git operation in an isolated worktree.
- Before adding a new env-var read or file/JSON loader, grep for an existing helper and reuse it; prefer framework constants and standard test utilities over hand-rolled equivalents.

## Review handoffs

- First review: pass the original requirements and the exact diff or artifact constraints, with no author verdict. Findings are grounded in a concrete counterexample, or there is no finding.
- Follow-up re-review: pass the prior round's blocking findings and the fix revision. The reviewer verifies those prior blocking findings and checks the new fix diff for regressions, rather than moving goalposts.
- Recheck the target revision before making a recommendation.

## Optional ten-task first-pass review

A lightweight, optional way to see whether first handoffs land. Manual transcript review only — no telemetry, plugins, or extra routine agents.

- If you opt in, tag the first handoff of each of the next 10 delegated tasks in a session with one short line of evidence (the acceptance or the gap).
- At tally time, assign each tagged first handoff to exactly one of three mutually exclusive buckets:
  - **first accepted with evidence** — the first handoff was accepted against the stated success condition, with evidence that establishes it;
  - **first sent back** — the first handoff was sent back because the returned evidence did not establish the success condition;
  - **accepted-then-user-reopened** — the first handoff was accepted, but the user later reopened the same outcome because the original outcome was still unmet.
- Never edit the original transcript entry. When the user reopens an outcome, append a correction that references the original entry (e.g. `correction — reopened: <what was unmet>, see <original tag>`) instead of rewriting it. The correction, not the original tag, is what re-buckets the entry at tally time.
- Distinguish a **reopen** (the same original outcome was not met) from **scope expansion** (something new asked on top of a delivered outcome). Scope expansion counts toward no bucket and against no figure.
- After 10 tagged first handoffs, tally via manual transcript review: the count in each bucket (of 10). Keep scope expansions out of all buckets.
- Keep tags minimal and free of private data beyond what is already in the transcript; do not copy task contents into external systems, trackers, or new files for this.
- The review is prospective and qualitative — it informs how handoffs are written, not any judgement of a model or agent, and it ends after the 10-task tally unless you ask to extend it.

## Subagent titles

Titling a subagent is optional. If you choose to, you may use `Role · Model — Scope` when the model is known, otherwise `Role — Scope`. Never invent a model name.
