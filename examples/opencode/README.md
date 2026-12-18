# OpenCode starter pack

A provider-neutral example configuration for OpenCode v2. Copy the pieces you want into `~/.config/opencode/` and bring your own models.

## What's inside

| File | What it is |
| --- | --- |
| `AGENTS.md` | Shared working rules: approval before shared writes, AI attribution, browser-work delegation, lead/worker verification, escalation discipline, review handoffs. |
| `opencode.json` | Template config wired for a local llama.cpp server with placeholder models — adapt before use. |
| `cli.json` | Terminal UI preferences (permission prompting on). |
| `agents/lead.md` | Optional primary lead that plans, delegates, and verifies instead of editing directly. |
| `agents/implementer.md` | Scoped implementation worker: smallest edit, exact commands, verification table. |
| `agents/scout.md` | Read-only discovery worker for fan-out. |
| `agents/reviewer.md` | Read-only adversarial reviewer for diffs and findings. |
| `commands/swarm.md` | Fan a discovery task out to scouts and reconcile the evidence. |
| `skills/browser-test/` | Real-browser verification: preflight, stopping rules, method/verdict reporting. |

## Install

Copy the files into `~/.config/opencode/`, merging rather than overwriting:

- `AGENTS.md`, `agents/`, `commands/`, and `skills/` are additive; merge them with anything you already have.
- Keep your own `cli.json` if you have one; it only holds terminal preferences.
- `opencode.json` is a template, not a drop-in. If you already have an `opencode.json`, do not copy over it — take from the template what you need.

## Using the llama.cpp template

1. Start the server with a model that supports tool calls: `llama-server -m <model>.gguf --port 8080 --jinja`.
2. Export a stub key: `export LLAMA_API_KEY=0` — opencode requires the variable to exist, and `llama-server` ignores its value unless you pass `--api-key`.
3. Replace the placeholder `local-model` and its `context`/`output` limits with your model's real values.
4. To run sessions through the lead agent, set `"default_agent": "lead"` in your `opencode.json`.

This template has not been tested against a live llama.cpp server; treat it as a starting point.

## Attribution

Work done with agent assistance follows the `Assisted by: <Model Name>` convention described in `AGENTS.md`.
