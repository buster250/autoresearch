# Roy Autoresearch Fork Fit

This document records how Roy's fork of `karpathy/autoresearch` fits into the
Trading Bot Agent project.

Linear issue: MON-46

## Repository Identity

| Item | Value |
| --- | --- |
| Local path | `/Users/roy/Documents/autoresearch` |
| Roy fork | `https://github.com/buster250/autoresearch` |
| Upstream repo | `https://github.com/karpathy/autoresearch` |
| Default branch | `master` |
| Project role | Experiment-loop reference for bounded trading research |

As of 2026-05-19, `origin/master` and `upstream/master` are even at:

```text
228791f Merge pull request #342 from kaizen-38/feat/bug-fix
```

## License Caution

The README contains a `License` section that says `MIT`, but this checkout does
not include a standalone `LICENSE` file. Treat the README statement as useful
context, but verify licensing before copying substantial code into another repo
or distributing a derivative.

For the Trading Bot Agent project, the safest near-term use is to adapt the
architecture pattern and instructions style, not to copy large code sections.

## What This Repo Is

`autoresearch` is a compact autonomous research loop:

1. Give an agent a bounded codebase.
2. Let it make one experimental change.
3. Run a fixed-budget evaluation.
4. Keep or discard the change based on an objective metric.
5. Log progress and repeat.

The original repo applies this to single-GPU language-model training. It is not
a trading bot, broker connector, market-data library, or financial strategy
engine.

## How It Maps To Trading Research

| Autoresearch Concept | Trading Lab Equivalent |
| --- | --- |
| `program.md` | Trading experiment instructions for agents |
| `train.py` as mutable file | Prompt, strategy spec, risk rule, or evaluation config under an allowed edit scope |
| 5-minute training run | Fixed historical/paper evaluation budget |
| `val_bpb` metric | Benchmark alpha, expectancy, drawdown, profit factor, robustness |
| keep/discard loop | Accept, reject, or retry experiment based on logged metrics |
| progress plot/log | Experiment ledger and weekly evaluation report |

The useful idea is the discipline of small experiments with objective scoring.

## What Not To Copy Blindly

Do not blindly copy:

- GPU training assumptions.
- The idea that one mutable file is always best.
- Any workflow that lets an agent edit safety gates, broker paths, secrets, or
  raw historical data.
- Any metric equivalent that optimizes one narrow score while ignoring
  drawdown, slippage, overfitting, and benchmark comparison.
- Overnight autonomous mutation before the experiment sandbox, ledger, and
  rollback procedure exist.

## Remote Policy

The fork should use:

```text
origin   https://github.com/buster250/autoresearch.git
upstream https://github.com/karpathy/autoresearch.git
```

`origin` is used for Roy-owned branches and pushes.

`upstream` is fetch-only locally. Its push URL should remain disabled:

```zsh
git remote set-url --push upstream DISABLED
```

## Upstream Sync Check

Before starting new work:

```zsh
cd "/Users/roy/Documents/autoresearch"
git fetch --all --tags
git rev-list --left-right --count origin/master...upstream/master
git log -1 --format='%h %cd %s' --date=short origin/master
git log -1 --format='%h %cd %s' --date=short upstream/master
```

If Roy's `master` is only behind upstream:

```zsh
git switch master
git merge --ff-only upstream/master
git push origin master
```

If the fork has Roy-specific commits on `master`, review before merging.

## Initial Trading Adaptation Path

Recommended order:

1. MON-47: design autonomous trading experiment loop.
2. MON-48: create trading-specific `program.md` instructions.
3. MON-52: design experiment sandbox and allowed edit scopes.
4. MON-53: implement experiment ledger.
5. MON-49: connect experiments to Python/TradingView backtest feedback.
6. MON-50: add Hermes command for bounded experiment runs.
7. MON-54: define exact boundary with TradingAgents.

## Safety Boundary

Autoresearch-style agents may propose and evaluate experiments. They must not:

- access broker credentials,
- place live trades,
- edit live-readiness gates,
- mutate raw historical data,
- optimize only against one cherry-picked ticker/date range,
- accept changes without a reviewable diff and logged metrics.

The first version should run one bounded experiment at a time and require human
review before any change is kept.

## Trading Experiment Loop

The MON-47 experiment-loop design is stored in:

```text
docs/trading-experiment-loop.md
```
