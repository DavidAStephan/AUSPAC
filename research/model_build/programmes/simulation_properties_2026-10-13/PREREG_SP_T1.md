<!-- model-sha1: 98161965063a4ef5451c9ec98aa4ad6a2fceed04 | repo-head: 6bd25ba4 | written: 2026-10-23 -->
# PREREG SP.T1 — Tier 0: why MCE consumption after a permanent commodity gain sits above the D2′ ceiling

Written 2026-10-23 before any run. A DIAGNOSTIC (Tier 0): no model file changes; nothing lands from it.

## The item
D2′ (R58) is NOT MET on one cell, a disclosed OPEN item since R292 (disclosure 4): MCE `eps_tot_perm` / consumption_pct = +0.7434 @Q34 against
the ceiling 0.72 (3 × the band's 0.24 edge), on record SPM8L1 (98161965063a). R0 +0.6007 @Q91, HY +0.6018 @Q28. Nothing here is tuned toward the
ceiling (CLAUDE.md: never impose a stylised fact against a significant estimate; bands warn). The question is only WHERE MCE's extra 0.14 comes from,
so that a specification defect, if one exists, is named — or the item is shown to be the forward regime's honest response.

## What is measured (`tools/sp_t1_decomp.m`; R0 by `auspac_simul_bw`, MCE by `pf_exhibit_setup` + `pf_solve_auspac`, the class table's own route)
The arm: `res_AU_PCOM_BAR` +0.1 at Q1 (class-table ARM eps_tot_perm). Deviations from each regime's own no-shock path (R9-P), T = 200.
1. The consumption host's Δlog C split term by term (`consumption_joint.mod` AU_HH_COR): error correction ec·(TARGET(−1) − log C(−1)), momentum,
   the output-gap leg, the wage-bill, debt-service, deposit and transfer legs, and the expectation term (R0: the remainder = the belief PAC
   expectation; MCE: PE_MCE_AU_HH_COR, read directly, and the remainder checked); each cumulated to the consumption peak quarter.
2. The target split: AU_PV_YH, AU_HH_OCOR_L (itself: au_hh_ypot·log YPOT(−1), the terms-of-trade-gain term, the import-gain term), the rate and
   inflation-gap terms, the payroll-tax term, the wealth term; each at the peak quarter and at Q34, Q91, Q200.
3. Reported beside it: GDP, AU_YSTAR_L, the output gap, the policy and inflation gaps at the same quarters.

## Bars (fixed now)
- **C0 (control):** the probe's consumption peak reproduces the class table's cell in both regimes — MCE +0.7434 @Q34, R0 +0.6007 @Q91 — to 5e-4.
  A miss ⇒ the probe does not measure the scored object; stop and fix the probe, report nothing else.
- **C1 (identity):** Σ terms = Δlog C to 1e-8 per quarter in R0 (the remainder defines the expectation term there, so C1 binds in MCE, where
  PE_MCE is read and the remainder must be 0 to 1e-8).
- **No outcome is predicted** (feedback: predict nothing from one equation). The read-out names the term(s) that carry MCE − R0 at the peak.

## What follows from it (stated now)
If the excess is the expectation term on a target that both regimes share, the item is the forward regime's response and stays a disclosed open
item (a note to the principal, no row). If a target component differs in a way the specification does not intend (e.g. a term that should be
neutral in the long run is not), that names a candidate row, brought to the principal as a ruling before anything is built.

## Result (2026-10-23; register §1.-972) — evidence/sp_t1/sp_t1_decomp.txt
**C0 PASS** (MCE +0.7434 @Q34, R0 +0.6007 @Q29 = the class table's auspac-q29), **C1 PASS** (MCE identity 1.8e-15; both PF solves relres < 5e-14).
- **Both regimes' targets carry the same terms-of-trade-gain term** (OCOR_TOTGAIN +0.60 @Q8, +0.56 @Q34, +0.59..0.61 @Q200).
- **The target differs by the income-ratio present value AU_PV_YH:** MCE +0.10 @Q8, +0.14 @Q34, +0.29 @Q200; R0 +0.00, +0.01, +0.03. So the MCE target is
  +0.70..0.73 over Q8–Q34 against R0's +0.61..0.63. AU_YH_RATIO reads the output and unemployment gaps; MCE sees the whole future path of a
  PERMANENT positive output gap (Y_GAP +0.19 @Q34, +0.47 @Q200 in MCE; +0.16 / +0.36 in R0) — the LD1 property (§1.-639) — and R0's belief VAR does not.
- **Δlog C, cumulated to Q34, MCE − R0:** expectation term +0.23, error correction −0.12, output-gap leg +0.03, others +0.01: MCE front-loads the
  higher target; consumption overshoots it slightly (gap −0.03 @Q34, −0.10 @Q200).
**Reading (by the line set above):** the excess is not the expectation term on a target both regimes share; a target component, the income-ratio PV,
differs because the long-run output gap is not neutral after a permanent commodity gain. That names a candidate (LD1's causes: mining credited to
potential at the aggregate CES elasticity — the C5/MI7 class — and non-mining crowd-out under a rule with no neutral-rate term), brought to the
principal; nothing is built.
