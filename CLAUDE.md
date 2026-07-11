# CLAUDE.md — Macro Model Review Project

This project is a multi-industry, polynomial-adjustment-cost macro model of Australia (FRBUS/ECB-Base
style), built primarily in **R**. This file tells Claude Code how to run a structured technical review of
the model using the subagents in `.claude/agents/`.

## How the review is organized

There are **8 subagents** in `.claude/agents/`, each a separate context window with its own model:

| Agent | Model | Job |
|---|---|---|
| `orchestrator` | Fable (fallback: Opus) | Session-wide agent. Runs the review end-to-end: dispatches scanning, then each evaluator, then synthesizes. |
| `codebase-scanner` | Haiku | Cheap, mechanical fact-gathering: what R files/functions/packages exist, what equations appear in comments/docs, what's *not* present. No judgment calls. |
| `eval-theory-consistency` | Sonnet | Long-run structure, expectations mechanism, accounting consistency. |
| `eval-adjustment-cost` | Opus | The polynomial adjustment cost specification itself — the hardest, most consequential judgment call in the review. |
| `eval-industry-disaggregation` | Sonnet | Cross-industry linkages, aggregation, Australia-specific structural realism. |
| `eval-estimation-identification` | Sonnet | Identification strategy, sample length, parameter count vs. data. |
| `eval-solution-computation` | Sonnet | Solution method, stability, R-specific implementation quality. Uses `codebase-scanner`'s output as input rather than re-scanning. |
| `eval-policy-validation` | Sonnet | Fitness for policy use, validation, benchmarking (e.g. vs. RBA's MARTIN model). |

The model tiers reflect task difficulty, not agent importance: `codebase-scanner` does high-volume,
low-judgment lookup work (grep for function definitions, list what packages are loaded, quote what a
docstring says) so it runs on Haiku. `eval-adjustment-cost` requires the deepest domain judgment — assessing
whether a nonlinear functional form is theoretically sound, correctly identified, and safely
simulable — so it runs on Opus. The rest sit in between on Sonnet. The orchestrator itself does the
highest-level synthesis work across all six evaluations, so it's pointed at the strongest available model.

## Running the review

Start the session with the orchestrator as the default agent:

```
claude --agent orchestrator
```

Then just say something like: `Review the adjustment cost model in this repo.`

The orchestrator will:
1. Dispatch `codebase-scanner` first to build a factual inventory of the codebase (files, functions,
   equations, packages, what's documented vs. undocumented).
2. Dispatch each of the six `eval-*` subagents in turn, passing them the scan results plus any relevant
   files it points them to.
3. Merge their output using the shared contract in `.claude/docs/REVIEW_RUBRIC.md`.
4. Produce a final synthesis: top strengths, top weaknesses (severity-ranked), cross-cutting tensions
   between the polynomial adjustment cost spec and the industry disaggregation, a verdict, and what
   evidence would most change that verdict.

If you don't have Fable access, edit `.claude/agents/orchestrator.md`'s frontmatter to `model: opus`
before running.

## About the "Fable" model reference

`claude-fable-5` is the model string for Claude Fable 5, a Mythos-tier model. It's only usable if your
account/org has access to it — check `claude /model` or your Claude Code settings to confirm before
relying on it. If unavailable, the orchestrator agent falls back to Opus, which is the next-strongest
option for the synthesis role.

## General project conventions

- All model code is R. Evaluator subagents should reference R-native tooling (`nleqslv`, `rootSolve`,
  `bvartools`, `nloptr`, `rstan`/`cmdstanr`, etc.) rather than assuming Dynare/MATLAB/EViews conventions.
- Evaluator subagents should distinguish `[stated]` (directly supported by the code/docs), `[inferred]`
  (a reasonable read of what's there), and `[assumed-absent]` (flagged because nothing addresses it) —
  see `.claude/docs/REVIEW_RUBRIC.md`. Do not let any subagent present an inference with the confidence
  of a stated fact.
- If a subagent can't find something it needs (an equation, a data source, an estimation script), it
  should say so explicitly rather than guessing at what "should" be there based on generic FRBUS/ECB-Base
  conventions.
