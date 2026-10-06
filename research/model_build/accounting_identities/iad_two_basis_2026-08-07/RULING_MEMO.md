<!-- model-sha1: b4f083160db6bce2014e55f9768dd8cc1163a7b6 (git hash-object, candidate .mod with both switches at 0) | base: 405cb641 | written: 2026-08-07 | state: **ADOPTED same day** (principal's ruling; both switches = 1; see register §1.-16 for the adoption battery) -->

# RULING MEMO — the `iad` two-basis split (1a) and the mining capacity-margin absorber (1b)

Both candidates are **in the tree behind disable switches, default OFF, verified bit-identical
at 0** (`check_bk_var` report byte-identical to HEAD — the chi_xsup house standard). Nothing is
adopted. Accept = flip the switch(es) + the follow-up list at the bottom; reject = revert the
`.mod` hunks (or leave the machinery in place disabled, the ROOT_DISPLACEMENT §4 precedent).

## What was built

**1a — `chi_iad_xag` (two-basis iad export content).** The iad x-leg already re-bases
RESOURCE exports to their own content when the supply-routed flow `dln_x_res_use` moves; farm
exports had no analog and were charged the generic non-resource intensity (absolute
≈ 0.446/$ vs the I-O's like-for-like `imp_xag` = **0.1416/$**, §1.-13 — imports only, not
`leak_xag` 0.164 which is 13.8% net product taxes). At `chi_iad_xag = 1`:

- supply-routed farm exports (`dln_x_ag_use`, Stages I/N) are charged
  `q_iad_xag = imp_xag/(mu_iad_x + mu_iad_e_x)` = 0.5417 relative intensity, i.e.
  **exactly 0.1416/$ absolute** across both twins — the SUPPLY basis;
- generic `dln_x` movements (no VA routing — the "1 − routed VA" demand basis) stay at the
  three-way-renormalised `q_iad_xoth` (1.705 → 1.812 at ON), so the class-weighted average
  intensity stays 1 and the LEVEL calibration (`mu_iad_x`, `chi_iad_x`) is untouched;
- both twins carry the identical term with their own weights — the §1.-6
  both-twins-in-one-commit condition is met inside the single edit.

This is the m_xoth/m_xag Stage-I idiom applied to the import side. It does NOT re-derive the
level on routed-VA-aware needs (`derive_iad_export_calibration.m`); that is post-adoption work
and is flagged in the `.mod` comment.

**1b — `chi_ivmcap` (Stage O-CAP).** `iv_m` keys off `q_m_gap` (utilisation), but §1.-8's
anatomy shows the `eps_pcom` mining response is ALL capacity (`q_m_gap ≡ 0` at the wedge
peak), so the absorber never engages. The capacity leg applies the SAME domestic-share
netting `(w_qn_m − chi_xsup·eta_xm·w_x·w_x_res·mn_xres_c)` — the ~19.7% of mining output sold
domestically (feedstock/refining/gas) — to the de-drifted capacity level `ln_QN_m_cyc`
(stationary, SS = 0). **No new constants**: the coefficient is the existing netting, the
state is an existing variable, one switch. PEER-A comparator: `A15A KSMIN` mining inventories.
Structural claim being made: the domestic slice of a capacity expansion is absorbed
domestically as an inventory/intermediate position rather than vanishing from the
expenditure side. This is NOT the prohibited `sup_rec_E`-into-`ln_Q_div` trick — it is a
falsifiable expenditure claim with an I-O-tied coefficient, and it deliberately does NOT
touch the EC-lag (~0.105 pp) and RER-drag (~0.075 pp) components of the eps_pcom wedge,
which are behavioural (Stage Q territory) and stay honestly open.

## Measured (wedge table, 86 shocks at 1 s.d.; baseline = HEAD = 2.7608 peak / 2.3266 persistent)

| configuration | peak total | persistent total | eps_pcom | eps_cn | eps_q_us | mining group |
|---|---|---|---|---|---|---|
| baseline (both OFF) | 2.7608 | 2.3266 | 0.1891 | 0.0955 | 0.0345 | 0.3190 (13.7%) |
| A: iad split only | 2.7512 (−0.35%) | 2.3172 (−0.40%) | 0.1854 | 0.0935 | 0.0336 | 0.3126 |
| B: capacity absorber only | 2.6970 (−2.31%) | 2.2628 (−2.74%) | 0.1577 (−16.6%) | 0.0795 (−16.8%) | 0.0314, flips to *demand*-dominant | 0.2371 (2 shocks) |
| A+B joint | 2.6895 (−2.58%) | **2.2556 (−3.05%)** | **0.1536 (−18.8%), drops to #2 behind the out-of-scope eps_i drain** | 0.0775 (−18.8%) | 0.0310, *demand*-dominant | **0.2312 (10.2%, −27.5%)** |

Arm A's signature detail: **`eps_ag`'s impact wedge collapses 0.0143 → 0.0012 (−92%)** — the
supply-basis content doing precisely what it claims; its persistent wedge (0.0168, dominant
*demand*) is untouched, correctly, because that part is not a farm-content defect.
Also improved by A alone: `eps_y_ag` −13%, `eps_wdr` −6%, `eps_pcom`/`eps_cn`/`eps_q_us` −2
to −3% each. No shock worsens materially under A (largest adverse detail: `eps_x`'s
impact-only wedge 0.0278 → 0.0337, from the 1.705 → 1.812 renormalisation).

Arm B's one honest cost: **`eps_ib_m` worsens 0.0374 → 0.0417 (+11.5%, +0.004 pp)** — a
mining-capex shock now books domestic absorption of the capacity it builds on top of the
investment demand itself. `eps_q_m` is exactly unchanged (0.0311), as designed — the
utilisation leg is untouched.

## Gates at A+B ON

All three stability gates **PASS at A+B ON**, and the `drift_ok` tripwire **does not even
fire**: VAR PASS (backward, unit-root pinned); HYBRID PASS, max|eig| 1.090203, measured
drift **+1.51e-06 relative** (tripwire tol 1e-5); full-MCE PASS, 2.216589, drift −5.75e-06.
The candidates are spectrum-free to within run noise — consistent with the
ROOT_DISPLACEMENT_RULING reader-class table (import-block reweights measured at −0.0000%,
and `iv_m` has no dynamic readers: it enters only the expenditure/reporting aggregates).
Joint side-effects worth naming: `eps_ib_m` 0.0374 → 0.0423 (+13%, the arm-B cost),
`eps_i` 0.1558 → 0.1568 (+0.6%).

Because the measured drift is inside the tripwire even at ON, adoption needs **no EIG_PIN
re-pin** — the pin history just gains a note that the change was measured at +1.5e-06.

## Judged on structure, not the ranked total (the Stage R rule)

- 1a is a **source-fidelity + architecture-completion** change: the I-O gives 0.1416, the
  model charged ~0.45, and the two-basis structure the register named as "the structurally
  correct answer" (§1.-7/§1.-13) is exactly what was built. The metric barely moves (−0.4%);
  the case does not rest on it.
- 1b is a **structural expenditure claim** whose case IS partly the metric (it exists to give
  capacity-driven mining VA its missing domestic door), comparator-supported (PEER-A KSMIN),
  zero-new-constants, and honest about what it does not absorb. The worklist consequence is
  large: the MINING VA group drops from 13.7% of the persistent total to ~10% under B alone,
  with `eps_q_us` losing its mining-VA character entirely.
- The §1.-14 attribution measured the mining group's non-EC residual at 0.0014 pp — there is
  no second defect behind this door; what 1b absorbs is the whole class of what remains
  there.

## Follow-ups owed on ADOPTION (not before)

1. No EIG_PIN re-pin needed (drift +1.5e-06, inside the 1e-5 tripwire); add a pin-history note.
2. `export_model_object` + `make_appendix_tables.py` + `check_appendix_tables.py` (5 new
   params: `chi_iad_xag`, `imp_xag_io`, `q_iad_xag`, `q_iad_xoth`, `chi_ivmcap`) + glossary
   rows; Appendix B backlog gains nothing (no new equations — `iad`, `iad_e`, `iv_m` edited
   in place; their B_parts entries were rewritten 2026-08-07 and stay correct at chi = 0 —
   on adoption add the two new terms to eq. B.TR.9/B.TR.11 and the iv_m entry).
3. Paper dims 700 → 705 (Check I will list every site; it fires on the staged .tex/.mod).
4. `repin_irf` + `derive_nominal_pins`/`derive_supply_pins` + Check F paper sweep;
   `irf_uncertainty_bands`; `C21_fragility_register_run`; GN; `check_nl`;
   `check_identities`; Tier-3 after commit.
5. Post-adoption calibration follow-up (flagged in the `.mod`): re-derive the x-leg LEVEL
   (`chi_iad_x`, `q_iad_xnr`) on routed-VA-aware needs via `derive_iad_export_calibration.m`
   extended for the ag routing.

## If REJECTED

`git checkout -- dynare/au_pac.mod` removes everything (both candidates live in one file),
or keep the machinery disabled in place (the export-split precedent) — in which case items
2–3 above are still owed because the parameters exist at chi = 0.
