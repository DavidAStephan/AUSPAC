# Contributing to AUSPAC

**Authorship.** AUSPAC is written and maintained by David Stephan with AI assistance (Anthropic's Claude, run as an agent inside the
repository). Every session's work is recorded in the project register before it is committed, and the human commits; the agents
never commit, push, branch or stash on their own. The register is the audit trail of what was tried, what was measured and what was
ruled, and it is written so that a reader can tell a ruling from a value from a measurement (CLAUDE.md, "Where truth lives").

**The register's role.** `research/open project issues.md` is the single living record: §1 the dated entries (newest first), §2 the
calendar triggers, §3 the standing battery, §4 the parked items, §5 the closed items that are not re-opened. Decisions are numbered
rulings (`research/RULINGS_INDEX.tsv`); open work is the ledger (`research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md`)
and the ten-line `research/OPEN_ITEMS.md`. A change to the model is a row: a pre-registration, an apply script, a mini, a battery, a
verifier's read, a register entry; a change that moves a pin carries the battery token that produced the number (Check PP).

**How to propose a change.** Open it as a ledger row under a workflow in `research/model_build/programmes/`; pre-register what is
measured and the stops before any number exists; build in a scratch clone; run the tiers in `auspac/BATTERY_TIERS.md`; write the
register entry; leave the tree for the human to commit. Comparator bands are warnings; gate walls block.

**Machines.** `auspac/aux/auspac_env.sh` is the one config file (MATLAB, Dynare, the repository root); nothing else carries a machine
path (Check PATHS-LIVE). The guard sweep (`zsh auspac/aux/run_guard_sweep.sh`) must be all-pass before a commit.
