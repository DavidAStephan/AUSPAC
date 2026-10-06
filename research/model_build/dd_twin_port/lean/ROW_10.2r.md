<!-- repo-head: 5b59a3c8 | base: 7.5(i) + 10.4 (battery L92A in flight) | scratch only; no battery spent | written: 2026-09-15 -->
# ROW 10.2 (re-attempt) — forward wage-slack PV under MCE, with the parked-gap treatment ruled first

Scripts: `apply_10_2.py` (re-anchored below row 9.2's block, which had made its anchor count 0) and **`apply_10_2r.py`** (the adjudicated
treatment). Both were measured on scratch clone `c102` (7.5(i) + 10.4 + 10.2 + 10.2r) and **never applied to the tree**.
Evidence: `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_10_2r/`.

## ⚖ The decision point: which treatment of the parked baseline gap (provisional ruling R62)

| candidate | state before this row | taken? |
|---|---|---|
| (a) production's slow anchor as is (`rho_pv_anchor` 0.995) | MEASURED NEGATIVE twice: `pf_termpe` refusal (§1.-334) and a 2T nominal spiral (§1.-427) | no |
| (c) adaptive/fast anchor (ρ 0.90) | cleared the spread wall at §1.-339, but it is a 15× half-life divergence on a coefficient, returned to the principal | no: it moves a production coefficient |
| **(b) slack referenced to the no-shock path** | new | **measured** |

**(b) as built.** Under MCE, `AU_PV_U = (1−β_w)·(au_pvu_live·(AU_U_GAP − X_AU_UREF)/100 − AU_PV_ANCHOR_U) + β_w·AU_PV_U(+1)`, with the anchor
reading the same referenced slack.
- `X_AU_UREF` is the no-shock path solved once with the drive off (`pf_uref_twin.m`, cached). Along that path the drive is identically
  zero, so it is also an exact solution of the drive-on model.
- No coefficient moves, and `theta_dem`, `res_carry` and the anchor's ρ are untouched.
- Ground: production is solved around its steady state, so its `u_gap` *is* the deviation from the no-shock path; the twin's −0.8 pp parked
  level is a disclosed add-factor artefact (§1.-428).

Compiled `.mod` verified (`ROW_10_2r/consumption_joint_mce_10_2r.mod:1806,1947,2318,2615`): the visible `/100` FRACTION bridge is on both
equations.

## Two harness defects found on the way (both real, both in `apply_10_2r.py`)
1. **A floor is a stall.** With target 0, `pf_solve_pereq` labels NON-CONVERGED any run whose relres jitters at the double-precision floor
   (measured 1.49e-15 and 9.24e-16 at 2T = 400), because jitter exceeds the 0.1 % stall band. The ramp then truncates the path
   (rampfail 325/400).
   - Rule added: three consecutive bursts below 1e-14 count as STALLED.
   - It does not bite on the landed model, whose ramps STALL normally, so it is filed rather than landed.
2. A lazy solve inside `pf_solve_twin` must run **before** `perfect_foresight_setup`, because nested solves overwrite `options_.periods`.

## Measured (scratch, `smoke102_summary.txt`, `diag102_summary.txt`)
- **The drive-off model is bounded** (`diag102`): CPI 0.48–0.73 %/q, wage growth 0.72–0.90 %/q at 2T. ⚠ The §1.-427 "spiral" does not recur on
  the 7.5(i)+10.4 base even with the unreferenced PV (live=1, uref=0): wage growth is 2.7 %/q at Q1 and decays to 0.66. The ramp refusal there
  was defect 1, not economics. [stated, measured on one base]
- **10.2r walls:**
  - 2T no-shock max CPI 0.73 %/q and wage growth 0.90 %/q (the §1.-427 draft reached 7.8 %/q).
  - Reference reproduced by the no-shock T=200 solve to 7.4e-06 over Q1–100.
  - PF phase 2 PASS; PF gates ALL WALLS PASS (W1 1.16e-13, W3e True, NC1–NC3 fire); PF monetary TIER 1 PASS.

## ⛔ Why it reverts: the wage response to a tightening turns the WRONG WAY (`wageirf_summary.txt`, same base with and without 10.2r)

| PF `eps_i`, deviation | Q4 | Q8 | Q12 | Q20 | Q40 |
|---|---|---|---|---|---|
| U_GAP (pp), VAR wage PV | +0.052 | +0.048 | −0.011 | −0.028 | −0.009 |
| U_GAP (pp), forward wage PV | +0.049 | +0.042 | −0.010 | −0.023 | −0.011 |
| AU_PV_U, VAR | +3.2e-4 | +2.7e-4 | +1.7e-4 | +1.1e-4 | +5.5e-5 |
| AU_PV_U, **forward** | −1.8e-5 | −6.5e-5 | −8.7e-5 | −6.3e-5 | −1.7e-5 |
| wage level %, VAR | −0.377 | −0.955 | −1.19 | −0.959 | −0.473 |
| wage level %, **forward** | +0.010 | +0.051 | +0.146 | **+0.251** | +0.055 |
| AU_PI_C, VAR | −0.056 | −0.021 | +0.025 | +0.016 | 0.000 |
| AU_PI_C, **forward** | −0.016 | +0.004 | +0.014 | +0.001 | −0.001 |

**Cause (arithmetic, verified against the printed paths).**
- The twin's PF unemployment response is small and biphasic: +0.05 pp over Q3–8, then an undershoot of about −0.02 pp that lasts ~30 quarters.
  Production REGIME=1 pins **+0.288 pp @Q10** (`CURRENT_IRF_PINS.txt:200`), six times larger.
- The forward PV weights the whole future path at (1−β_w) = 0.02, so the long undershoot cancels the early rise and the PV nets slightly
  *negative*. κ_w = 289.9 × (−6.5e-5)/100 ≈ +1.9e-4 in `diff(log AU_W)`, i.e. about +0.02 %/q, which is the measured dlnW.
- The reference choice does not cause it: to first order the reference cancels in a differenced IRF, so the unreferenced PV reads the same
  deviation.

**Verdict (R58, the principal's "economically sensible" standard).** A 100 bp tightening that *raises* the nominal wage level and nearly
removes the CPI response is not sensible, even though no banded cell or wall is certain to catch it (the class table has no wage leg).
⇒ **REVERTED under the stop rule**: one build (§1.-427) plus one adjudicated fix (10.2r). No battery was spent, because the walls it would test
already pass on scratch and the defect is the economics.

**Owner.** The forward wage PV can be carried only once the twin's monetary unemployment response has production's scale and persistence. That
is the labour/Okun object of rows 11.1 and 11.18 (§1.-425: the twin's unemployment gap moves about a third as much as production's). Filed as a
dependency of 10.2, not a new row. `apply_10_2r.py` stays as the ready treatment for the parked level.
**MCE of record:** wage expectations stay VAR-based (the R60 deviation, now with a measured cause instead of "not required").

Tree state: no file of this row was applied; `apply_10_2.py` is modified only by its re-anchor.
