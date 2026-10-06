# Git hooks — belief-VAR / PAC sync gate

Automates the fast half of the belief-sync guard (2026-07-14 machinery audit,
`research/comparators/AUDIT_ECBMC_MACHINERY_COMPARISON_2026-07-14.md` §4, action item 3). The frozen
`h_pac_*` / `pv_*` literals, the `b_*_belief` companion params, and `kappa_c_gn` in
`archive/au_pac.mod` are minted offline from the aux generators; when a source changes
without regeneration they go **silently stale**. This gate catches the cheap-to-detect
desyncs on every commit and reminds you to run the authoritative MATLAB guard for the rest.

## Activate (one-time, per clone)

`core.hooksPath` is a local config, so each clone must opt in once:

```bash
git config core.hooksPath .githooks
```

(Already set in this working copy.)

## What `pre-commit` does

Fires **only when belief-relevant files are staged** (`archive/au_pac.mod`,
`archive/aux/aux_*.mod`, `archive/aux/build_pv_var.m`, `archive/aux/*.inc`); other commits are
untouched. Pure Python 3, no MATLAB, sub-second.

**Blocks the commit** on:
- **A** — a `*_belief` param in `au_pac.mod` ≠ its counterpart in `aux_consumption.mod`
  (e.g. `lambda_pi_belief` vs `lambda_pi`).
- **B** — `kappa_c_gn` in `au_pac.mod` ≠ `kappa_c_gn_regen` in
  `archive/aux/kappa_c_gn_regen.txt`.
- **C** — a `kappa_c_gn` mint-input (`b0_c`, `rho_c_aux`, `b1_c`, `beta_pac`) in
  `au_pac.mod` ≠ the value recorded in `kappa_c_gn_regen.txt` → `kappa_c_gn` is stale,
  re-run `regen_kappa_c_gn`.

**Reminds** (does not block by default) to run the slow Tier-2/3 `h_pac` regen when
`aux_*.mod` / `build_pv_var.m` are staged:

```bash
matlab -sd archive/aux -batch "regen_hpac"
matlab -sd archive/aux -batch "patch_hpac('--write')"
matlab -sd archive/aux -batch "check_belief_sync"   # then: git diff au_pac.mod must be EMPTY
```

Set `AUSPAC_FULL_SYNC=1` (with `matlab` on PATH) to have the hook run the MATLAB
Tier-1/2 guard (`check_belief_sync`) and **block** on its FAIL.

## Bypass

```bash
AUSPAC_SKIP_HOOKS=1 git commit ...     # or
git commit --no-verify ...
```

## Scope / limits

The hook is a **fast subset** of `archive/aux/check_belief_sync.m` (Tier 1a param sync) plus
a `kappa_c_gn` freshness check the MATLAB guard did not have. It does **not** replace the
full Tier-2 PV-vector regen or Tier-3 `h_pac` regen — those remain MATLAB/Dynare steps,
now surfaced as a commit-time reminder instead of tribal knowledge. Self-tested: clean tree
passes; injected mint-input and belief-param desyncs both block.
