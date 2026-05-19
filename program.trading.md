# Trading Autoresearch Program

Linear issue: MON-48

This program is the operating contract for autonomous agents researching Roy's
Trading Bot Agent. It adapts the `autoresearch` loop to trading systems:
propose one bounded change, evaluate it with a fixed budget, score it with
objective metrics, log the decision, and stop any path that could affect live
money.

The system is paper-first. Agents may research, backtest, score, and propose
paper-trading experiments. They must not place live trades, touch broker
credentials, or weaken safety gates.

## Mission

Improve the trading-agent research system through small, reversible
experiments that can survive review. A successful experiment makes one clear
change, produces comparable metrics, and leaves enough evidence for a human to
keep, retry, or discard it.

The goal is not to maximize the number of ideas tested. The goal is to build a
disciplined research ledger where every accepted change is explainable,
repeatable, and safer than an unlogged hunch.

## Setup

Before starting an experiment, the agent must:

1. Confirm the issue, branch, baseline commit, and allowed edit scope.
2. Read the current strategy, prompt, risk, data, and evaluation instructions
   relevant to that scope.
3. Define exactly one hypothesis.
4. Freeze the evaluation budget before seeing results.
5. Confirm the work uses historical data, dry-runs, or paper-only artifacts.
6. Confirm no broker keys, account identifiers, live order endpoints, or
   secrets are required.

If any required input would require live credentials or irreversible account
changes, stop and report the blocker.

Sandbox details live in `docs/trading-experiment-sandbox.md`. That document is
the source of truth for branch/workspace isolation, allowed paths, automatic
diff review, contaminated-data guards, and rollback commands.

## Allowed Edit Scope

Agents may edit only files explicitly assigned for the experiment. Typical
allowed scopes are:

- strategy specifications or configuration files,
- research prompts and analyst instructions,
- scoring rules and evaluation reports,
- paper-trading proposal templates,
- sanitized fixtures,
- documentation for the experiment loop,
- tests for paper-only behavior.

For an implementation experiment, one loop cycle may change one category only:

| Category | Examples |
| --- | --- |
| Prompt change | Analyst skepticism rule, debate prompt, source-citation rule |
| Strategy rule | Entry filter, exit rule, timeframe, asset universe |
| Risk rule | Position cap, stop policy, drawdown brake, no-trade condition |
| Research weighting | How YouTube, Gemini notes, fundamentals, news, or macro are weighted |
| Evaluation rule | Metric formatting, keep/discard threshold, robustness check |
| Paper workflow | Proposal schema, dry-run output, paper ledger field |

Changing both a prompt and a strategy rule is two experiments. Changing a
strategy rule and its test is still one experiment when the test only verifies
that rule.

## Forbidden Actions

Agents must not:

- place, route, stage, or simulate a live broker order through a live endpoint,
- read, write, move, print, or request broker credentials,
- edit live-trading connectors, production broker adapters, margin settings, or
  account configuration,
- make irreversible host, exchange, brokerage, or cloud changes,
- weaken review gates, kill switches, paper-only checks, or credential guards,
- use account-specific buying power or private portfolio state in an automated
  decision,
- change the evaluation budget after seeing results,
- drop losing symbols or time windows to improve metrics,
- treat YouTube, Gemini, chat notes, or influencer claims as trade signals by
  themselves,
- optimize only for win rate.

If a command could affect live trading, it is outside this program and must
fail closed.

## Experiment Loop

Each cycle follows this sequence:

```text
propose -> validate scope -> apply one change -> run fixed-budget evaluation -> score -> decide -> log
```

1. Propose a hypothesis in one sentence.
2. Identify the one file or narrow file set that may change.
3. Record the fixed budget: symbols, dates, timeframe, benchmark, runtime,
   slippage, fees, and data source.
4. Apply one bounded diff.
5. Run the approved historical, dry-run, or paper-only evaluation.
6. Score against the baseline with all required metrics.
7. Decide `keep`, `retry`, or `discard`.
8. Log the result before starting another idea.

Discarded implementation changes should be reverted after the ledger entry is
recorded. Accepted changes require human review before they become a shared
baseline.

## Evaluation Metrics

Every scored trading experiment must report:

- benchmark alpha,
- expectancy per trade,
- win rate,
- average win,
- average loss,
- profit factor,
- maximum drawdown,
- Sharpe or Sortino when the sample is large enough,
- number of trades,
- exposure time,
- turnover,
- slippage and fee sensitivity,
- out-of-sample performance,
- robustness across symbols and time slices.

The minimum `keep` bar is:

- positive expectancy after fees and slippage,
- holdout profit factor above 1.2,
- maximum drawdown no worse than baseline by more than 10%,
- positive or clearly explainable neutral alpha versus benchmark,
- no single ticker contributes more than 50% of the improvement,
- no safety rule is weakened,
- all artifacts are logged.

Use `retry` when an idea is promising but under-tested, noisy, or missing one
required metric. Use `discard` when the change overfits, worsens risk-adjusted
results, has too few trades, cannot be reproduced, or depends on forbidden
inputs.

## Research-Derived Ideas

YouTube, Gemini, Jem, and Roy notes are research intake, not trading authority.
Agents may convert them into hypotheses only after extracting source notes with:

- source title, author or channel, URL when available, and access date,
- claim summary,
- market regime or instrument discussed,
- claimed edge or mechanism,
- assumptions,
- risks and counterarguments,
- whether the source is primary, secondary, promotional, or anecdotal.

Research-derived experiments must be phrased as testable hypotheses. For
example, "A volatility contraction filter improves QQQ breakout expectancy" is
valid. "The video says this setup works" is not.

Do not copy trade recommendations. Do not enter trades because an external
source is confident. Use external claims only to generate bounded tests that
stand or fail on historical and paper-only evidence.

## Required Log Format

Each experiment must leave a ledger record with these fields:

```json
{
  "schema_version": "0.1",
  "experiment_id": "exp_YYYYMMDD_001",
  "linear_issue": "MON-48",
  "status": "proposed|running|keep|retry|discard|crash",
  "hypothesis": "",
  "change": {
    "type": "prompt_change|strategy_rule|risk_rule|research_weighting|evaluation_rule|paper_workflow",
    "summary": "",
    "files": []
  },
  "baseline": {
    "repo": "",
    "branch": "",
    "commit": ""
  },
  "evaluation_budget": {
    "symbols": [],
    "benchmark": "",
    "start_date": "",
    "end_date": "",
    "timeframe": "",
    "max_runtime_minutes": null,
    "slippage_per_side_pct": null,
    "fees": ""
  },
  "result": {
    "benchmark_alpha": null,
    "expectancy": null,
    "win_rate": null,
    "average_win": null,
    "average_loss": null,
    "profit_factor": null,
    "max_drawdown": null,
    "sharpe_or_sortino": null,
    "trade_count": null,
    "exposure_time": null,
    "turnover": null,
    "slippage_sensitivity": null,
    "out_of_sample": null,
    "robustness": null
  },
  "decision": {
    "outcome": "keep|retry|discard|crash",
    "reason": "",
    "next_idea": ""
  },
  "artifacts": {
    "diff": "",
    "report": "",
    "ledger": ""
  }
}
```

The log must include hypothesis, change, result, decision, and next idea even
when the experiment crashes or is discarded.

## Reporting Format

Final agent reports must be short and reviewable:

```text
Experiment: exp_YYYYMMDD_001
Hypothesis: ...
Change: ...
Budget: ...
Result: alpha ..., expectancy ..., drawdown ..., profit factor ..., robustness ...
Decision: keep|retry|discard|crash
Next idea: ...
Artifacts: ...
Safety: paper-only, no broker credentials, no live execution
```

If required metrics are missing, say which ones are missing and why. Do not
hide incomplete evidence behind a confident recommendation.

## Stop Conditions

Stop and report instead of continuing when:

- the next step needs credentials, spend approval, or a live broker connection,
- the allowed edit scope is ambiguous,
- the evaluation cannot run without changing its own budget,
- results cannot be reproduced,
- a safety gate would need to be weakened,
- the experiment would require more than one bounded change.

The correct failure mode is a clear blocked report, not a clever workaround.
