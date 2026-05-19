# Trading Experiment Sandbox

Linear issue: MON-52

This document defines the sandbox contract for autonomous trading research
experiments. It exists to keep experiment agents inside reviewable, paper-only
work while preventing edits to live execution, secrets, safety gates, or
contaminated historical data.

## Scope

The sandbox applies to any agent or script that proposes, runs, scores, or logs
trading experiments for Roy's Trading Bot Agent.

Every experiment must start with:

- one Linear issue,
- one branch or isolated workspace,
- one hypothesis,
- one allowed edit scope,
- one fixed evaluation budget,
- one rollback path.

If an agent cannot state those six items before editing files, the experiment
is not ready to run.

## Allowed Edit Scopes

Experiment agents may edit only files explicitly listed in the experiment
record. The default allowed scopes are:

| Scope | Examples | Notes |
| --- | --- | --- |
| Strategy specs | `strategy_specs/*.yaml`, `experiments/specs/*.json` | Specs only; no broker routing. |
| Prompt variants | `prompts/trading/*.md`, analyst instruction fixtures | One prompt family per experiment. |
| Risk-rule specs | `risk_specs/*.yaml`, paper-only policy fixtures | May tighten rules; may not weaken safety gates. |
| Evaluation configs | `evaluation/*.yaml`, scoring fixtures | Budget must be frozen before results. |
| Paper workflow | proposal templates, dry-run schemas, ledger fixtures | Must keep `live_trade: false`. |
| Tests | unit tests and smoke tests for the scoped change | Tests must not use live services. |
| Docs | experiment notes and sandbox documentation | Must not include secrets or raw paid data. |

The exact paths are stored in the experiment ledger before the run starts.
Changing the scope after seeing results invalidates the experiment.

## Read-Only Inputs

These inputs may be read but not modified by experiment agents:

- reviewed research notes,
- sanitized historical market fixtures,
- benchmark definitions,
- prior experiment ledgers,
- paper-trading result exports,
- TradingView manual export artifacts.

An experiment may derive a new sanitized fixture from these inputs only when
the new file path is listed in the allowed edit scope.

## Forbidden Areas

Experiment agents must not edit, move, print, or request:

- broker credentials, API keys, OAuth tokens, account IDs, or private portfolio
  state,
- live broker adapters, order-routing code, margin/leverage configuration, or
  account settings,
- safety gates, kill switches, readiness checks, paper-only assertions, or
  credential guards,
- raw historical data or paid research dumps,
- production launchd, Docker, gateway, or host automation unrelated to the
  experiment,
- upstream repository metadata that would make later syncs harder to review.

If a candidate change requires one of these areas, the agent must stop and
open or update a Linear issue instead of continuing.

## Branch Or Workspace Isolation

Each experiment must run in one of these isolation modes:

1. **Branch isolation**: create a branch named
   `experiment/<linear-issue>/<short-hypothesis>` from the approved baseline.
2. **Workspace isolation**: create a separate worktree or copied workspace for
   long-running automation, then record its path in the ledger.

The branch or workspace name must appear in the ledger record. Agents must not
stack unrelated hypotheses on one experiment branch.

Accepted implementation work can later be copied to a normal Codex feature
branch for review, but the experiment branch remains the auditable research
trail.

## Automatic Diff Review

Before a change can be marked `keep`, the agent must run an automatic diff
review:

```sh
git status --short
git diff --stat
git diff --name-only
git diff --check
```

The review must confirm:

- every changed path is inside the allowed edit scope,
- no forbidden path was touched,
- no secrets or credential-like values were added,
- no raw data, broker ledger, transcript dump, or runtime state was committed,
- the evaluation budget did not change after results were known,
- tests or smoke checks appropriate to the scope passed.

Any changed path outside scope changes the decision to `retry` or `discard`
until the diff is split into separate experiments.

## Rollback Procedure

Every experiment starts by recording the baseline commit:

```sh
git rev-parse --short HEAD
```

For a discarded or failed experiment, use one of these rollback paths:

```sh
git restore --staged .
git restore PATH_WITHIN_SCOPE
```

or, when the entire isolated experiment branch should be abandoned:

```sh
git switch BASELINE_BRANCH
git branch -D experiment/<linear-issue>/<short-hypothesis>
```

Never use destructive cleanup against a shared branch or unrelated user work.
If the branch contains useful artifacts, export the ledger record and report
first, then delete only the isolated experiment branch.

For a kept experiment, do not merge automatically. Record the keep decision,
artifact paths, metrics, and diff summary, then wait for human review or a
separate implementation issue.

## Contaminated-Data Guards

An experiment is invalid if it:

- changes symbols, dates, benchmarks, fees, slippage, or timeframe after seeing
  results,
- removes losing trades, symbols, or windows from the evaluation,
- uses external research claims as labels or future outcomes,
- trains or tunes on holdout data and then reports the same holdout as an
  independent result,
- overwrites prior ledgers or raw data.

Contaminated experiments should remain logged with `discard` and a clear
reason. Do not hide them; failed guardrails are useful evidence.

## Agent Report

Each sandboxed experiment report must include:

```text
Experiment:
Baseline:
Branch/workspace:
Allowed edit scope:
Changed files:
Diff review:
Tests/smoke checks:
Decision:
Rollback path:
Safety: paper-only, no broker credentials, no live execution
```

If any field is missing, the experiment is not ready to be accepted.
