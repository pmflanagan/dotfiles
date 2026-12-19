---
description: Fan a task out into 2–4 disjoint discovery scopes and reconcile the evidence
subagent: false
---

Decompose the following task into 2–4 disjoint discovery scopes and investigate them in parallel using the `scout` agent from this pack (limited to read, glob, and grep) or other read-only agents you have already configured: $ARGUMENTS

If neither the scout agent nor another suitable read-only agent is configured for a scope, do not select a broader agent just to fan out. Report the gap, and continue sequentially with the read-only tools you are allowed to use yourself if that is feasible. Otherwise stop and report.

This command is opt-in per invocation, not enforcement. It grants no permissions and restricts none. This pack provides a `scout` agent for read-only discovery, along with any other read-only agents your own setup defines that fit the intended read-only restrictions. When you delegate, the child's permissions are its own, inherited independently of yours: your access is not passed down, and the child's limits do not narrow you. Which tools a child may use is decided solely by that child's configured permissions.

Rules:

- Scopes must be disjoint: no two agents should cover the same files, questions, or hypotheses. If the task cannot be split that way, say so and work through it sequentially yourself instead.
- Respect each agent's configured restrictions. Never work around a denied tool, path, or action, and do not grant a child wider access than its own configuration allows, including write access. Do not retry the same call unchanged; a blind retry is not a plan.
- If scopes conflict or no read-only agent fits a scope, do not resolve it by widening access or by reaching for an unrestricted general-purpose agent. Report the conflict, narrow the scope, or work sequentially yourself with the read-only tools you are allowed; otherwise stop and report the gap.
- Gather evidence, not impressions: file and line references, the search terms used, and each agent's stated conclusion. Ask for partial findings if an agent hits its stopping condition.
- Reconcile the results: deduplicate overlapping findings, call out direct conflicts, and record per-scope status (succeeded, partial, failed).
- Keep the successes. A failed or denied scope narrows coverage but does not discard confirmed findings from the scopes that succeeded; report it as a gap instead.
- Title each delegation `Scout · Model — Scope` when the child's model is known, otherwise `Scout — Scope`.
- Final report: merged, deduplicated conclusions first, then per-scope status, then open gaps and what would close them. Whether any scope could write anything is governed by that child's own permissions, not by this command; do not assume either way.
