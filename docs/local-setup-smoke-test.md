# Local Setup And Smoke Test

Linear issue: MON-51

This fork is reproducible locally for documentation, experiment-contract work,
and no-GPU smoke checks. The original training workflow still targets a single
NVIDIA GPU, so the smoke path below validates the trading adaptation without
trying to run `train.py` on this Mac.

## Dependency Manager

This repo uses `uv`.

Setup:

```sh
uv sync
```

The upstream `pyproject.toml` pins `torch` from the `pytorch-cu128` index, so
the original training path is CUDA-oriented.

## Original Training Requirement

The upstream autoresearch workflow requires:

- Python 3.10+
- `uv`
- one NVIDIA GPU for the intended training loop

That requirement is confirmed by:

- the upstream `README.md` quick-start requirements,
- the CUDA-specific `torch` source in `pyproject.toml`,
- the project design that assumes 5-minute GPU training experiments.

On this Mac, the practical path is to reuse the experiment-loop pattern and
instruction layer, not the CUDA training code itself.

## Why The Trading Adaptation Reuses The Pattern

Roy's trading adaptation does not need to train LLM weights locally. It needs:

- a bounded experiment loop,
- a paper-only safety contract,
- fixed evaluation budgets,
- keep/retry/discard decisions,
- persistent experiment logs.

Those concerns live in `program.trading.md`,
`docs/trading-experiment-loop.md`, and
`docs/trading-experiment-sandbox.md`. The useful reusable part of autoresearch
is the disciplined experiment orchestration pattern, not the NVIDIA-specific
training implementation in `train.py`.

## No-GPU Smoke Check

Run:

```sh
./scripts/smoke-trading-adaptation.sh
```

The smoke check verifies:

- required files exist,
- `program.md` and `program.trading.md` are readable,
- the trading adaptation docs are present,
- the repo still contains the expected training files,
- the adaptation remains documentation/instruction-driven rather than tied to
  a local GPU run.

## Current Limitations

- `uv run train.py` is not validated here because this machine is not the
  intended NVIDIA/CUDA platform.
- `uv run prepare.py` may be unnecessary for the trading adaptation, since the
  trading project is reusing the experiment pattern rather than the tokenizer
  and dataset pipeline.
- The smoke check does not prove CUDA training works; it proves the local fork
  is in the expected shape for Roy's trading adaptation work.
- If a future fork adds CPU/MPS support, this document should be revised to
  separate training validation from experiment-harness validation.
