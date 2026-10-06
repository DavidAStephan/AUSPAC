# Next-session prompt — the five OPEN belief-companion divergences (register §1.-54)

<!-- model-sha1: 93ed879f6dc8eb98b9476e8f92a18ebcf28c5cce | repo-head: ee0d0f4 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-18 -->

Copy-paste everything below the line into a fresh session.

---

Register §1.-54 (pushed `62c89670`) audited all six PAC blocks after the §1.-53 dwelling defect.
It found no second defect of that class, but it fixed a guard that had been blind to two-thirds of
its own surface, and the newly-visible findings left **five belief-companion divergences pinned
`/!\ OPEN`** in `dynare/aux/satellite_fidelity_pin.txt`. An OPEN pin is **not** a clearance — it
was pinned only so the ratchet keeps failing on the next *new* case. Your job is to adjudicate
them, and to measure the one block where a consequence has already been demonstrated.

**Read first, in this order:**
1. `research/model_build/expectations_pac/pac_audit_2026-08-18/FINDINGS_pac_equation_audit.md` — the whole audit. §3 (employment),
   §4 (the guard fix + the triage of what is benign vs open), §5 (`a_c_y`).
2. `research/open project issues.md` §1.-54, then §1.-53 (the IH defect this all descends from).
3. The `/!\ OPEN` entries in `dynare/aux/satellite_fidelity_pin.txt`, and the `MISSING-OK` block
   just below them.

## The core distinction you must not blur

The six PAC blocks have **two different correctness criteria**:

- `ib`, `ih` use the analytical **kappa form**, where the anchor must equal the target's full AR
  forcing term. Both are correct — **verified at §1.-54; do not re-chase.**
- `c`, `n_nm`, `pQ_nm`, `ib_m` use **frozen h-vectors** minted by a belief companion
  (`dynare/aux/aux_*.mod`). Here the criterion is whether the **companion's target law matches the
  live one**. All five OPEN items are of this second kind.

## The diagnostic that works, and its caveat

**REGIME=1 computes each `pac_expectation` EXACTLY** (it solves the recursion forward); R0/R2
substitute an approximation. Comparing the *same variable* across regimes is what caught the IH
defect and what localised employment. Use `research/model_build/expectations_pac/pac_audit_2026-08-18/pac_expectation_audit.m`.

⚠ **Caveat that decides how much weight to put on it:** R1 also moves the *targets*, so part of any
gap is inherited rather than caused. Business investment is the trap — its target is 2× deeper in
R1, so most of its apparent gap is inherited and means nothing about fidelity. Always report the
target paths alongside the expectation, as §2 of the FINDINGS does.

## Item 1 — EMPLOYMENT (highest value: a consequence is already measured)

`n_hat`'s expectation is **2.1× too large and peaks 7 quarters late** vs R1, on target paths only
13% apart — so almost nothing is inherited. Three candidate causes, none measured:

```
live      n_hat = ρ·n_hat(-1) + a_n_y·(yhat_nm_dem / w_qn_nm) + a_n_pop·dln_pop_bar
                                + a_n_rw·(ln_rw_level/100)
satellite n_hat = ρ·n_hat(-1) + a_n_y·yhat_nm                 + a_n_pop·dln_pop_bar
```

1. **Income object AND scale differ.** Live divides by `w_qn_nm` (effective loading 0.441); the
   satellite uses bare `yhat_nm` (0.257) — 1.72× smaller, and `yhat_nm_dem` is not `yhat_nm`.
2. **`rho_pop` 0.95 (satellite) vs 0.5579 (live)**, on a driver that is unit-loaded in *both*
   laws — the companion propagates population shocks far more persistently than the model does.
3. `ln_rw_level` absent (`a_n_rw` = −0.0159; small, already MISSING-OK).

**Decision object:** does correcting (1) and/or (2) in the companion move the h-vector enough to
close the 2.1×/7-quarter gap against R1? Measure before proposing.

## Item 2 — CONSUMPTION `a_c_y` (largest single divergence)

The companion sets its `a_c_y` to **0.0** against a live **1.0**, and then writes out a full income
aggregation in its `c_hat` that is consequently **multiplied by zero** (`aux_consumption.mod:194`).
So the belief target carries income **solely** through `yh_ratio_hat`, while the live `c_hat`
carries a unit-loaded QN aggregate **plus** `pv_yh` (with `a_c_yh = a_c_pv = 1`, the two
`yh_ratio_hat` terms collapse to exactly `pv_yh`).

This is wired-but-weightless **in a file Check J does not scan** — Check J only sweeps `h_pac_*`
/ `pv_*` vectors inside `au_pac.mod`. The related `MISSING-OK` entries (`c_hat:ln_QN_cyc`,
`:ln_QN_g`, `:ln_QN_m_cyc`, `:pv_yh`) were **batch-adjudicated 2026-08-13 with no measurement**.

Two questions, in order: (a) is the companion's zero `a_c_y` deliberate — i.e. is `yh_ratio_hat` intended to carry
all of income in belief space, with the QN aggregation left in place as dead code? (b) either way,
what does the omission do to `h_pac_c`? Note §1.-51 already established that this chain matters:
`rho_yh_aux` feeds both `pv_yh` and the dominant `h_pac_c` loading.

## Item 3 — the three smaller OPEN divergences

- **`w_qn_nm` 0.6043 vs 0.583.** Start here; it is the cheapest. This is a **weight**, so the two
  sides should agree unless the companion deliberately aggregates differently. No `_belief` twin.
  It is read by **every** satellite's model block. Prime suspect: staleness against the 2026-08-03
  weight-closure rescale. If it is stale, this one divergence contaminates all six companions.
- **`rho_wtH` 0.5 vs 0.766** and **`alpha_wtH_u` 0.3 vs 0.0** — both in the companion's
  `wt_H_real_gap` law (`aux_consumption.mod:188`), which feeds the consumption belief VAR. The
  second is a *presence* divergence, not a scale one: the companion's wage-bill gap carries a
  `u_gap` term the live model does not.

## Pre-stated rules

- **Verify before alarming.** An exact **100×** or **0.01×** ratio is a units-bridge tell, not a
  bug — check for a visible `/100` or `*100` in the live equation. A divergence from a *bare* live
  name is often a **`_belief` name collision** — check whether the satellite value matches the live
  `X_belief` twin exactly. Nine of the 40 findings dissolved this way; do the same before proposing
  any change.
- **Do not "fix" a companion to match the live model by reflex.** Satellites are *deliberately*
  simplified so the belief VAR stays small and estimable — that is the documented design. The
  question is never "do they differ" but "does this difference mis-price the expectation", and the
  answer needs a measurement against R1.
- Estimate speeds/short-run dynamics; impose theory targets; calibrate only where unidentified, and
  disclose it. Never impose a stylised fact against a significant estimate.

## Hazards, all hit for real in the §1.-53/§1.-54 sessions

- ⚠ **Changing any satellite means the h-vector must be re-minted.** `regen_hpac.m` →
  `patch_hpac('--write')`, and **Tier-3 Leg A** checks that splice (`bash dynare/aux/check_tier3_sync.sh`,
  which needs a **clean tree** — run it after committing). Leg A verifies the splice, *not* the
  specification; Check N S2 verifies driver **set membership**, not sign or magnitude. Neither
  would catch a wrong-signed loading among states that are all present.
- ⚠ **`DYN_FLAGS` REPLACES the regime flag, it does not add to it.** `check_bk` only defaults to
  `-DREGIME=2` when `DYN_FLAGS` is *empty*. `DYN_FLAGS="-DX=1"` silently compiles REGIME=0 and then
  grades it against the R2 pin, while the report still labels itself HYBRID. Always pass the regime
  explicitly and cross-check the `config flags:` line against the report's regime label. This
  produced a fictitious "structural eigenvalue drift" in the §1.-53 session.
- ⚠ **Running REGIME=1 last leaves MCE build artefacts**; `check_appendix_tables` / `check_appendix_b`
  then fail spuriously. Recompile REGIME=0 before them.
- ⚠ **Use `[A-Za-z_0-9]` in regexes over this codebase.** Lowercase-only classes silently drop
  `aux_pQ_nm.mod`, `rho_wtH`, `alpha_wtH_u`. This cost two false conclusions in one session.
- ⚠ **`aux_housing_inv:b0_ih` is a latent hazard**: satellite 0.2974 vs live 0.5397, benign only
  because `h_pac_ih_*` is dead. §1.-53 made the kappa form load-bearing, so if `h_pac_ih` is ever
  revived it must be synced **first** or the vector is minted at the wrong discount.
- ⚠ Any `au_pac.mod` change — even comment-only — moves `mod_sha1` and needs
  `export_model_object` re-run, then the full §3 battery.

## Do not re-chase

The two kappa blocks (`ib`, `ih`) — verified correct at §1.-54. `beta_phuc = 0`, `alpha_ph_r`
(closed negative — extending the sample through the 2022–24 tightening *weakens* it), `b0_ib`,
`b0_ih` (AU data want it *faster*, not the family's slow value), `c_eg` (vindicated on the data
object at 0.64 vs live 0.5481), and the closed rulings in register §5.

## Also still owed from §1.-53 (separate thread, mention only if it comes up)

The estimate-backed **Δ4 mortgage-rate leg** in the IH PAC equation remains adjudication-gated, and
its **2022–24 episode backtest** — the test that acquitted the dwelling block at §1.-50 and the one
most likely to bind — has not been run.

## Deliverable

`research/<topic>_<date>/` with a `model_facts.py --stamp` header, a register §1.-54 update
recording each of the five as RESOLVED / CLOSED-NEGATIVE / re-pinned-with-reason, and the pin file
updated so no `/!\ OPEN` entry survives without either a fix or a written adjudication. Leave the
tree dirty and report; do not commit unless asked.
