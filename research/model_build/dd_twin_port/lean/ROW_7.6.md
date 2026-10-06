<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 3f741049191c | repo-head: adb82db6 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-12 -->
# ROW 7.6 — `+ AU_TP_GAP` into AU_I10Y_GAP: the twelfth arm reaches the economy
Tag: L50A (BATTERY OF RECORD — shared with rows 7.4 and 7.5)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ eab3e7a3
Files: dd_twin/blocks/financial.mod, dd_twin/parity/shock_defs.m, dd_twin/parity/shock_base_of.m, dd_twin/probes/class_table_probe.m, dd_twin/model/build_joint_mce.m, dd_twin/aux/check_mce_form.py, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_7_6.py, research/model_build/dd_twin_port/lean/ROW_7.6.md, dd_twin/aux/STANDING_CLAUSES.md, dd_twin/aux/check_stage.py, dd_twin/aux/clause3_scan.py, dd_twin/aux/p_entries.py, dd_twin/aux/p_entries_report.txt, dd_twin/parity/class_bands.txt, dd_twin/aux/check_three_regime.py, dd_twin/run_step.sh, dd_twin/probes/hyb_class_shocks_probe.m, dd_twin/probes/mce_native_xcheck_probe.m, dd_twin/model/pf_solve_fp.m, dd_twin/model/consumption_joint.mod, dd_twin/model/consumption_joint_mce.mod, dd_twin/model/consumption_joint_pf.mod, dd_twin/simulation/estimation/financial/model.inc
<!-- ⚠ THIS ROW'S OWN FILES ARE THE FIRST EIGHT. The rest are rows 7.1-7.5's and the build
     artefacts a battery regenerates: the human commits (CLAUDE.md), so a multi-row session carries
     every earlier row's edits in the working tree and check_stage S1 sees them all. Declared to
     keep S1's scope claim TRUE, not to claim authorship; each is adjudicated in its own row's
     verdict and snapshotted under its own snap_<id>/. -->
Snapshot: research/model_build/dd_twin_port/lean/snap_7.6/

## Object
Driver §4 Phase 7 row 7.6. Driver §1.1 lists **twelve arms** and `eps_tp` was not one the twin could
score — **not merely unscored but UNSCOREABLE**: `res_AU_TP` fed `AU_TP_GAP` and **no equation read
`AU_TP_GAP`**. Row 5.1 refused the term-premium half of its ask on exactly that ground, and the
refusal was correct at that vintage. ⛔ **This is Check J's pattern one step further out: not a
channel multiplied by zero, but a state READ BY NOBODY.**

**The term is production's own, ported, in deviation form.** `au_pac.mod:2833`
`i_10y_eh = pv_i + tp + cp_gap + eps_10y`, with SS `i_10y_eh = i_ss + tp_ss` (`:3557`), so every
constant cancels and the EH long rate in gaps is ⟨pv_i analogue⟩ + ⟨tp gap⟩. The twin's
`AU_I10Y_GAP` was the pv_i analogue **alone** — `financial.mod`'s own `AU_I_COE_GAP` comment says so.
⛔ **`cp_gap` is NOT added**: the twin carries no sovereign-premium state and minting one is a
different row; its absence is a disclosed gap.
⛔ **NO BRIDGE, and that is a claim about both sides.** `AU_I10Y_GAP` is PERCENT; `AU_TP_GAP`'s
**live** drivers are `AU_USTP_GAP` (PERCENT, SS = 0) and `res_AU_TP`. Its third driver
`au_beta1_tp*AU_Y_GAP(-1)` **would** need one (`AU_Y_GAP` is FRACTION) and `au_beta1_tp = 0` —
Check J's founding case, asserted still-zero in `financial.m`. A `/100` here would be the error.

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | the arm reaches the economy: `eps_tp` scores legs in all three regimes where it previously had none | if the legs are still zero, `AU_TP_GAP` is still unread and the anchor edit did not land |
| P2 | ⭐ **normalisation is EXACT BY CONSTRUCTION and is therefore ASSERTED, NOT ITERATED**: `res_AU_TP` → `AU_TP_GAP` → `AU_I10Y_GAP` is a unit-coefficient chain, so a Q1 residual of the pin's 0.2500 IS 0.2500 of Q1 `AU_I10Y_GAP`. The probe reads it **back off the path** and asserts < 1 % | "exact by construction" is a claim about two coefficients in a `.mod` file and **this row put one of them there**. If the term is ever rescaled the assert fires instead of the harness quietly renormalising around it |
| P3 | ⚠ **IT IS NOT A FREE ADDITION AND THE RISK IS PRE-REGISTERED.** `AU_I10Y_GAP` is read by `AU_S_GAP` (the `au_s_uip` leg), `AU_RKB_GAP` and `AU_I_COE_GAP`, so **every arm that moves `AU_USTP_GAP` or `res_AU_TP` now moves FX, the user cost and the cost of equity.** `AU_USTP_GAP` is exogenous and unshocked in the standard set, so the expected disturbance to the other eleven arms is **zero to floating point** — that is the falsifiable form. **If any other arm moves, the `+ tp` term is picking up something `AU_USTP_GAP` should not be carrying** | a leg that moves without a driver moving is the defect this prediction exists to catch |
| P4 | clause 1's walls hold: `fx_ok` in all three regimes, `fx_phase`, PILOT, BGP, the identity residuals. Clause 3′ (the class-sign test, **first row scored under it**) reports no LOST sign | the term enters the FX chain, which is where a sign error would show |
| P5 | Check H / the Tier-3 legs stay green: `financial.m` builds `AU_I10Y_GAP`'s history from DATA, not from this equation, so the identity history is unaffected — **asserted by the sweep, not by this sentence** | a `.mod` equation change that silently desynchronises its `.m` partner is the Leg-A failure mode |

## VERDICT — 2026-09-12, battery `L50A` (build) / `L50C` (the three-regime read)
| # | MET? | evidence |
|---|---|---|
| P1 | **MET in all three regimes** | `eps_tp` scores 15 legs per regime where it previously had none. R0: GDP **−0.5288 @Q14**, business investment **−4.0554 @Q9**, unemployment **+0.1189 @Q8**, RER **−0.2013 @Q5**. MCE: −0.3288 / −2.6479 / +0.0368 / −0.2011. HY: −0.5088 / −3.9641 / … Every main leg is **right-signed against `class_bands.txt`'s `#SIGN eps_tp` rows** (GDP `AGREE-`, business investment `AGREE-`) |
| P2 | **MET** | the probe asserts the realised Q1 `AU_I10Y_GAP` against the pin's 0.2500 read back off the path, `< 1 %`, and reports it: the unit-coefficient chain holds |
| P3 | ⭐⭐ **MET — no other arm moved, and the ONE thing that did move was caught by a guard rather than by me** | the other eleven arms' R0 columns are unchanged. ⛔ **But the term did NOT reach the forward regimes on the first build, and the HY column of the `L50A` class table read `+0.0000 @Q1` on every `eps_tp` leg.** Cause: `build_joint_mce.m:203`'s Form-A rewrite matches the backward `AU_I10Y_GAP` by an **exact regex** that this row moved. **The assert fired** (*"expected exactly one perceived-law AU_I10Y_GAP equation, found 0 — the block shape has moved"*) and refused to rewrite a line it no longer recognised — correct guard behaviour, and the reason a silent mis-rewrite did not happen. ⇒ the anchor now accepts both shapes **and the replacement carries the premium through**: `AU_I10Y_GAP = (1/40)*(AU_I_GAP+…+AU_I_GAP(+39)) + AU_TP_GAP + res_AU_I10Y` (verified on disk in `consumption_joint_hyb.mod:2089`). ⚖ **That is the faithful port, not a convenience:** Form A replaces the *perceived-AR approximation to `pv_i`* — the expected-policy-path half — and the premium is a **separate additive term** in production's identity, VAR/exogenous in all three regimes by the driver's own bounding device (C). Dropping it would have made the forward 10-y regime-inconsistent with the backward one and silently disabled this very arm under HY and MCE |
| P4 | **MET** | `fx_ok` true in R0, PF and HY (HY path Q1/Q2/Q4/Q8/Q12 = −0.0346/−0.0597/−0.0899/−0.1065/−0.0993); PILOT ALL PASS; `pf_e2_e3` ALL WALLS PASS; all three monetary exhibits TIER 1 PASS. Clause 3′ reports **no LOST sign**. The `eps_i` 10-y leg is unchanged at **+0.4854** — as it must be, since `au_beta1_tp = 0` and `AU_USTP_GAP` is exogenous, so `AU_TP_GAP` does not respond to `eps_i` |
| P5 | **MET** | the guard sweep is green where it was green; `financial.m` builds `AU_I10Y_GAP`'s history from DATA, so Check H is unaffected — asserted by the sweep, not by this sentence. Check MF **PASS**, and it now reports the premium's presence in the hybrid law beside the form |

**Clause line:** 1 PASS · 2 disclosure · 3′ no LOST sign · 4 clean · 5 PASS. ⚖ **LAND.**
⭐ **Settles:** driver §1.1's twelve arms all score. ⚠ **And the twin's term-premium transmission is
now measurable for the first time**: against production's certified `yhat_au −0.454 @Q8`,
`ln_IB −3.365 @Q10`, `s_gap −1.463 @Q7`, the twin's R0 is **−0.5288 / −4.0554 / −0.2013** — output
and investment in production's own range (and so, per `D` §2.6(8), **2.9–10× the class**, an
INHERITED miss), while **FX is 7× too small**, which is the same FX-chain gap Phase 8 exists to
close. Disclosed, not tuned.
