# Trading Experiment Loop

Linear issue: MON-47

This document translates the useful part of `autoresearch` into Roy's Trading
Bot Agent project: small autonomous experiments, fixed evaluation budgets,
objective metrics, and explicit keep/discard decisions.

The loop is for historical and paper-trading research only. It must not place
live trades, edit broker connectors, touch secrets, or weaken live-readiness
gates.

## Loop Summary

```text
propose -> validate scope -> run fixed-budget evaluation -> score -> keep/discard -> log
```

Each loop cycle tests exactly one candidate change. If an agent wants to change
both a prompt and a risk rule, that becomes two experiments.

## Experiment Unit

An experiment is one isolated, reviewable change in one of these categories:

| Type | Examples | Allowed first version |
| --- | --- | --- |
| Prompt change | Analyst prompt, debate instructions, source skepticism rule | Yes |
| Strategy rule | Entry, exit, stop, filter, timeframe, asset universe | Yes |
| Agent role | Add/remove analyst, change committee order, add critic role | Yes |
| Risk rule | Max position size, stop policy, drawdown brake, no-trade filter | Yes |
| Research-source weighting | Give more/less weight to YouTube, fundamentals, news, macro | Yes |
| Data pipeline change | New market-data provider, normalization rule, missing-data policy | Later |
| Execution change | Broker routing, order type, live trading automation | No |

Each experiment record must include:

- `experiment_id`
- `parent_experiment_id`, if it modifies a prior accepted experiment
- hypothesis
- change type
- exact diff or config patch
- allowed edit scope
- evaluation budget
- metrics
- keep/discard decision
- rollback path

## Fixed Evaluation Budget

The first budget should be boring and repeatable:

| Field | Default |
| --- | --- |
| Symbols | `SPY`, `QQQ`, `AAPL`, `MSFT`, `NVDA`, `TSLA`, `IWM` |
| Benchmarks | `SPY` for equities; `QQQ` for high-beta tech when appropriate |
| Timeframes | Daily first; 1-hour or 5-minute only after data rules are stable |
| Historical window | 2018-01-01 through latest complete market day |
| Walk-forward split | 70% development, 30% holdout |
| Max runtime | 15 minutes per experiment in version 1 |
| Max LLM spend | Dry-run or explicit budget until Roy approves live agent calls |
| Slippage | Minimum 0.05% per side unless a better model is defined |
| Fees | Include realistic commission/fees where applicable |
| Position sizing | Fixed fractional sizing or 1 unit; no compounding in initial tests |

An experiment is invalid if it changes its own budget mid-run, drops losing
symbols, or switches benchmarks after seeing results.

## Objective Metrics

Every scored experiment must report:

- benchmark alpha
- expectancy per trade
- win rate
- average win and average loss
- profit factor
- maximum drawdown
- Sharpe or Sortino when enough samples exist
- number of trades
- exposure time
- turnover
- slippage sensitivity
- out-of-sample performance
- robustness across symbols and time slices

Do not optimize for win rate alone. A high win rate with poor expectancy or
large tail losses should be rejected.

## Keep, Retry, Discard

Use three decisions:

- `keep`: improvement is meaningful, robust, and does not increase risk beyond
  the safety budget.
- `retry`: idea is promising, but the result is under-specified, noisy, or needs
  one bounded follow-up.
- `discard`: result fails metrics, increases risk, is overfit, or cannot be
  reproduced.

Minimum `keep` bar for version 1:

- positive expectancy after fees and slippage,
- profit factor above 1.2 on the holdout split,
- max drawdown no worse than baseline by more than 10%,
- positive or explainably neutral alpha versus benchmark,
- no single ticker accounts for more than 50% of the improvement,
- no safety rule weakened,
- all artifacts logged.

If an experiment improves one metric while materially worsening drawdown,
robustness, or sample size, mark it `retry` or `discard`.

## Rollback Behavior

Every experiment must be reversible:

1. Start from a named baseline commit/config.
2. Apply one diff or config patch.
3. Save generated artifacts under the experiment ID.
4. If decision is `discard`, revert the diff and keep only the ledger record.
5. If decision is `retry`, branch from the same baseline or from a clearly named
   retry parent.
6. If decision is `keep`, merge only after human review of the diff and metrics.

Accepted changes must never overwrite raw data, benchmark definitions, source
notes, or prior ledgers.

## Historical And Paper-Only Guardrail

The experiment loop may use:

- static historical data,
- TradingView replay/backtest exports,
- local Python backtests,
- TradingAgents dry-runs,
- paper-trading ledgers,
- manually reviewed broker-free simulations.

The experiment loop must not use:

- broker API keys,
- live order endpoints,
- automatic live execution,
- margin/leverage changes,
- account-specific buying power,
- secrets or private credentials.

Any command that could place or route an order is outside the allowed edit
scope and must fail closed until Roy explicitly approves a separate live
readiness milestone.

## Experiment Record Template

```json
{
  "schema_version": "0.1",
  "experiment_id": "exp_YYYYMMDD_001",
  "status": "proposed",
  "hypothesis": "Adding a market-regime filter improves SPY swing entries.",
  "change_type": "strategy_rule",
  "allowed_edit_scope": [
    "strategy_specs/regime-filter.yaml"
  ],
  "baseline": {
    "repo": "TradingAgents",
    "commit": null,
    "config_id": "baseline_v0"
  },
  "evaluation_budget": {
    "symbols": ["SPY", "QQQ", "AAPL", "MSFT", "NVDA", "TSLA", "IWM"],
    "start_date": "2018-01-01",
    "end_date": null,
    "timeframe": "1d",
    "max_runtime_minutes": 15,
    "slippage_per_side_pct": 0.05
  },
  "metrics": {
    "benchmark_alpha": null,
    "expectancy": null,
    "profit_factor": null,
    "max_drawdown": null,
    "trade_count": null,
    "robustness": null
  },
  "decision": {
    "outcome": "pending",
    "reason": null,
    "reviewed_by": null
  },
  "artifacts": {
    "diff_path": null,
    "result_json": null,
    "ledger_path": null
  }
}
```

## First Implementation Path

1. Create a versioned experiment ledger schema.
2. Add a dry-run Hermes command that writes a proposed experiment record.
3. Add a fixed-budget backtest adapter with one baseline strategy.
4. Add objective scoring and keep/discard decision output.
5. Add rollback instructions and human approval gate.
6. Only then consider multi-experiment automation.

