# CI workflows

Two tiers, mirroring the review cadence in [`CLAUDE.md`](../../CLAUDE.md). "Rules are requests; hooks and
CI are guarantees."

## Deterministic tier — [`ci.yml`](ci.yml) (no secrets, runs on every PR)
Hard merge gates:
- **Build & test (iOS)** — `xcodegen generate` → `xcodebuild test` on a runner-provided iPhone simulator.
  Runs the unit + UI (XCUITest) layers. Snapshot tests are **skipped** here: their baselines are
  renderer-pinned to the dev simulator (ADR-0004), so a different runner OS would diff them; they run
  locally and in the pre-push gate instead.
- **Lint & format** — `swiftformat --lint .` and `swiftlint --strict`.
- **MCP tool tests** — `node mcp/validate-shop-payload/test.mjs`.

The runner's Xcode is selected as `latest-stable`, and the test job discovers an available iPhone
simulator dynamically (rather than hardcoding a device name) so it is robust across runner images — the
deployment target was lowered to iOS 17 precisely so the project builds on Xcode 16+ (ADR-0005).

## Claude-powered tier — `claude-*.yml` (opt-in, path-filtered)
Runs the project's review skills in CI, each filtered to the paths it cares about:
- [`claude-code-review.yml`](claude-code-review.yml) — `/code-review` on Swift / project changes.
- [`claude-security-review.yml`](claude-security-review.yml) — `/security-review` on the networking /
  parsing / URL / ATS / opener surfaces.
- [`claude-eval.yml`](claude-eval.yml) — `/eval` (golden set + LLM-as-judge) on `.claude/**`, `evals/**`,
  `CLAUDE.md`, `mcp/**` — the prompt-regression gate.

These are **dormant by default**: each job has `if: ${{ vars.CLAUDE_CI == 'true' }}`, so without the
opt-in it is *skipped* (neutral — never blocks a merge). The same reviews are already enforced **locally**
by the evidence-gated `pre-commit` / `pre-push` hooks, so CI is an additional, not the only, line.

### Enable (one-time)
```bash
gh variable set CLAUDE_CI --body true
gh secret set ANTHROPIC_API_KEY        # paste an Anthropic API key
```
On enabling, verify the `anthropics/claude-code-action` input names against its current release.
