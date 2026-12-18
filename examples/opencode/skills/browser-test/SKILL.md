---
name: browser-test
description: Verify web behavior in a real browser (browser-agnostic; Safari, Firefox, Chrome recipes); preflight, bounded status checks, evidence-based reporting, one retry, cleanup
---

# browser-test

Use this skill before any browser-based testing or verification work, whether you do it yourself or delegate it. The directory name and skill ID are case-sensitive: `browser-test`.

## Target first

Before touching a browser, confirm exactly what you are verifying:

- **Build**: which build, commit, or environment under test.
- **Role**: which user/persona, permissions, and preconditions.
- **Harness**: which test runner, fixture app, or manual setup is driving the flow.
- **Browser**: which browser the harness targets, or the browser the user explicitly asked for.

If any of these is unknown, ask. The fixture app under test is started and owned by the harness; it stays up for the whole run. Do not stop or restart it unless explicitly asked.

Prefer the project's existing harness (test runner, fixtures, configured browser channel) over hand-driving a driver. Honor an explicit browser request; otherwise use the browser the project's harness supports. Never silently substitute one browser for another (see below). For an explicit multi-browser test, run each requested browser and report per browser, with versions.

## Browser options (short recipes)

| Browser | Driver / path | Notes |
| --- | --- | --- |
| Safari (macOS only) | `safaridriver`, included with Safari on macOS | Automation must be enabled by the operator, never by the agent; see [Apple's Safari WebDriver setup guide](https://developer.apple.com/documentation/webkit/testing-with-webdriver-in-safari). Setup is operator-only. |
| Firefox | `geckodriver`; see [MDN geckodriver docs](https://firefox-source-docs.mozilla.org/testing/geckodriver/) | Actual Firefox. |
| Google Chrome | ChromeDriver; see [Chrome for Testing / ChromeDriver docs](https://developer.chrome.com/docs/chromedriver/), or the project's Playwright `chrome` channel | Actual branded Chrome. |

Playwright notes: Playwright's WebKit is not Safari, Playwright's bundled Firefox is Playwright's own build (not branded Firefox), and Playwright's Chromium is not branded Chrome. See the official [Playwright browsers documentation](https://playwright.dev/docs/browsers). If the project standardizes on Playwright, use its channel options (for example `chrome` for branded Chrome) rather than assuming bundled browsers match branded ones.

No browser or driver is installed by this skill; installation and setup are operator decisions, not agent actions.

## Preflight confirmations

1. Fixture app is up and reachable (curl the health endpoint or the harness's own check).
2. Browser and driver are available and permitted (see browser options above). Prefer the harness's own readiness check. If you are directly managing a WebDriver, confirm it with a bounded `GET /status` using a short read timeout (about 2-5s) and at most ~5 attempts with brief backoff; treat "ready" as the success signal. If you start a driver yourself, bind it to an explicit unused local port and keep its logs to a file or discard them; do not pipe unbounded logs into the session.
3. Scope is agreed: flows to exercise, evidence required, and what "done" means.

If a preflight check fails, stop and report; do not improvise a different target.

## Isolated SSO walls: one handoff

On an isolated single sign-on (SSO) or authentication wall, stop and hand off to a human once, using their normal signed-in browser. Give the target link and only the non-secret deltas needed — never secrets, cookies, or session tokens, and never extra windows opened around the wall. Do not improvise credentials, bypass the wall, or switch browsers to get past it.

Distinguish pre-provision eligibility from runtime proof. Eligibility — checking ahead of the run that an account, group membership, or fixture can be set up for the test — is a precondition check, not verification. Runtime proof — the flow actually exercised through the login during the run — is the only evidence that verifies the flow. A green pre-provision check is never a passing browser run; if only eligibility could be established because the wall blocked the run, report `blocked` and name what is needed to unblock.

## Stopping rules

Stop and report instead of pushing on when:

- The fixture app is down or unreachable.
- The browser/driver readiness check fails its bounded attempts (harness check, or bounded WebDriver `/status` if you manage the driver).
- Permission prompts, unexpected sign-in walls, or missing fixtures block the flow.
- A second consecutive failure of the same step after your one evidence-based retry.
- Verification would require writes, credentials, or scope you were not given.

## One evidence-based retry: no silent switches

On failure, gather evidence (screenshot, URL, status code, console/network summary if available), form a hypothesis, and retry once with a changed approach. Do not retry unchanged. Do not silently switch browser, driver, build, role, harness, or environment; if the original target is unworkable, say so and ask.

## Verification checks

Three checks complement the retry rules above. Apply them whenever they fit the flow under test.

- **DOM diagnosis**: when a step fails or a page looks wrong, inspect the DOM and accessible state (element text, attributes, visibility, console errors) to name the actual cause before retrying. A screenshot alone is not a diagnosis, and a guess is not evidence.
- **Reload and verify writes**: after any action that writes data (create, update, delete), reload the page or re-fetch the resource and confirm the change persisted. A success toast or a transient UI state is not proof of a write.
- **Independent cleanup**: after the run, confirm independently that the browser session and any driver or process you started are actually gone (for example by listing sessions or checking the process), rather than assuming the close call worked. Clean up only sessions and processes you own.
- **Role-gated flows**: when a flow depends on a role or permission, distinguish three outcomes — **UI omission** (the control is absent or hidden in the UI), **server denial** (the control is present but the server rejects the action), and **untested** (neither was checked). Report which one was observed.
- **Input realism**: distinguish native pointer/input testing (real clicks and typing through the driver) from synthetic or programmatic events; state which was used and record any fallback method.

## Reporting

Report two separate fields per run, one line each. For a multi-browser run, report one Method/Verdict pair per browser, with versions where known.

- **Method**: how the verification ran. Exactly one of:
  - `browser`: the flow was exercised in a real browser; name the actual browser and driver or channel used, with version where known (for example, Safari via `safaridriver`, Firefox via `geckodriver`, Chrome via ChromeDriver or the Playwright `chrome` channel, or whatever the harness drove).
  - `api-only`: only API/HTTP-level checks ran; the browser was not exercised.
  - `not run`: no verification executed.
- **Verdict**: `pass`, `fail`, or `blocked`.

Rules:

- An `api-only` pass is an API pass. Never report it as browser verification, and never set Method to `browser` unless the browser step really ran.
- A `browser` run that finds a bug is a `fail`, even if the flow mostly worked. Never report a bug-finding browser run as `pass`.
- Cite the evidence that backs the verdict (screenshot paths, final URL, key responses, status codes).
- For a `blocked` verdict, state what stopped you, what you tried, and what is needed to unblock.

## Cleanup

Close browser sessions and drivers you started, using the harness's teardown or the driver's own session deletion (for example, WebDriver `DELETE /session/{id}`). Clean up only sessions and processes you own; leave sessions owned by the harness or others alone. Remove temporary files you created. Leave the fixture app up.
