# DECISION RULE G — step 3a (third pass): B-a, the option rules E and F never tested

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-105. Successor to `DECISION_RULE_F.md`. Probe `dd_twin/probes/target_level_probe.m`.
**Report-only.**

## Why this pass exists — rule F's clause 5 concluded more than rule F measured

Rule F returned **`OPTION C — nothing in the twin's coefficient space closes the level defensibly`**
and that token is broader than the evidence behind it. Rule F tested **brakes** (B-b, B-c) and
**feedback gains** (family F). It never tested **B-a — the target constants**, which is the third
option `FINDINGS_D` §3 names. Clause 5's wording ("nothing in the twin's coefficient space") was
over-stated when I pre-registered it, in the same way rule E's clause 5 was, and I am recording
that rather than editing it. Option C is not drafted until B-a has been measured.

## What rules E and F established — all `[stated]`, L0 control reproduced WALL T7 to 1.8e-06

* **B-b is REFUTED ON SIGN.** `au_w_slack` × {0, 0.5, 1, 2} → mean `Y_GAP` {+0.0485, +0.0544,
  +0.0633, +0.1451}, monotone increasing, with real labour income rising alongside; ×3, ×5, ×25
  do not solve. The wage Phillips slack leg **amplifies** the boom. My own `FINDINGS_D` §3
  recommendation was wrong about the direction and is withdrawn.
* **B-c is refuted as a LEVER, not as a channel.** Rate loadings must go to **×25** to pass T7
  (×2 → +0.0436, ×10 → +0.0152, ×15 → +0.0118, ×25 → +0.0079), and all three are production's own
  ported or imposed numbers.
* **Within the rate family, consumption is the whole brake.** `a_c_i` alone ×25 closes **+4.48 lp**
  of the +5.54 lp the family closes; `sigma_nm_w` ×25 closes **−0.03 lp** and `a_ih_uc_w` ×25
  **+0.04 lp**. The two investment rate channels are **inert on the level**.
* **The §1.-104 feedback loop is NOT the gain (P-F5 refuted).** Killing `a_n_y_w` closes 0.69 lp;
  killing the permanent-income gap legs 0.19 lp; killing consumption's own PV gap legs 0.18 lp.
  The income → employment → consumption loop is real and small.

That last result is what makes this pass necessary: if the level is not a brake and not a loop
gain, the remaining candidate is that **the targets simply sit where their constants and their
drivers' elasticities put them** — B-a, or something adjacent to it that no rule has yet named.

## The legs

`twin_baseline` re-run inside each override leg; every override restored; restoration asserted.
Statistic is WALL T7's throughout.

* **§A — the TARGET LEDGER (no override, one solve).** Per PAC block: the error-correction gap
  `target − log(actual)` at the **launch quarter** and its mean over Q41..200; the O-target's mean
  growth over Q41..200 against potential's; the block's own level against potential at Q200.
  This separates two stories that the +6 % is compatible with and that nothing has yet
  distinguished — *the block is chasing a target that was already above it at launch*, versus
  *the block sits on its target and the target itself walks away from potential*.
* **§B — B-a on the three carriers.** Shift `au_consumption_tar_const`, `au_mining_tar_const`,
  `au_exp_tar_const` each by minus its own launch EC gap, so each target **lands on its block's
  actual level at launch** — `FINDINGS_D` §3's own formulation of B-a. Re-solve, read T7.
* **§C — B-a on every demand block.** The same shift applied to all seven demand-block constants.
  The maximal version of B-a; if this does not close the level, B-a is finished.
* **§D — the DRIVER ELASTICITIES (no override).** Report `au_hh_dir`, `au_emp_scale`,
  `au_binv_scale`, `au_dwl_scale`, `au_x_wdr`, `au_m_abs`, `au_g_share`, `au_ibm_leff` and flag
  any that is not unity. **A non-unit elasticity on a trending driver is a growth wedge, and no
  constant can fix a growth wedge** — it is a different object from B-a and would need its own
  name.

## Predictions — stated before the run, not edited after

* **P-G0** (control) the §A solve reproduces WALL T7's +0.06330 ± 1e-5. Otherwise VOID.
* **P-G1** the three carriers' launch EC gaps are all small, `|·| < 0.05` in logs — the targets are
  **not** already sitting above actual at launch.
* **P-G2** §B does **not** pass T7.
* **P-G3** §C does **not** pass T7.
* **P-G4** at least one O-target's mean growth over Q41..200 differs from potential's by more than
  **0.02 %/q** — a growth wedge a constant cannot fix.

## The rule

1. **P-G2 or P-G3 fails** (a re-basing closes the level) → **B-a is LIVE**; step 3b builds it as
   its own pre-registered pass, and the objection `FINDINGS_D` recorded against it (it overrides
   estimates and freezes the ruled mining transition) is put to the principal with the measurement.
2. **P-G2 ∧ P-G3 hold, and P-G4 holds** → the object is a **GROWTH WEDGE in a target's driver
   elasticity**, not a constant and not a brake. Named **option B-e**, identified per block from
   §A/§D, and **scoped** — it touches imposed elasticities, so it is a design ruling.
3. **P-G2 ∧ P-G3 hold and P-G4 fails** → the full menu is tested and empty: **option C (disclose)**,
   drafted for the principal with all three refutations behind it.
4. **P-G0 fails, or the §A solve fails** → VOID.

A leg that does not solve is reported NON-SOLVING and is not read as a pass or a failure.

## Hard rules carried in

Production untouched. Nothing committed. Judged by the report token. `dynatol` pinned by
`twin_baseline`. `check_twin_claims.py` and `check_provenance.py` re-run after the prose lands.
