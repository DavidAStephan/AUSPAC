<!-- model-sha1: 748c3d2e2144 (DH3 + DH4 + DH5, committed ba4ebd16) | written 2026-09-28 BEFORE the scoring battery L164A | the DH3 Amendment 1 promise -->
# Pre-registration: DH7.1 — the scoring battery L164A for DH1, DH3, DH4 and DH5 (landed provisional)

## The pre-run (the battery's own instrument, run standalone at 10:43 on the same model: `evidence/dh7_pre_class_table_report.txt`,
## scored by `check_three_regime.py` against the L163A pins: `evidence/dh7_pre_scoreboard.txt`)
- **D2 (disclosure):** INSIDE R0 18/40, MCE 23/40, HY 17/40 (pinned 16/20/16); 2×-edge 9 (pinned 11; 0 new; cleared HY eps_wdr/BI, MCE eps_g/BI).
- **D2′:** 0 implausible.
- **D3:** 174 tests, 161 agree, 13 standing (all ratcheted), **11 regained** (R0/MCE/HY eps_g CPI; R0/HY eps_tp CPI; R0/MCE/HY eps_tot_perm
  consumption; HY eps_tot_perm rate; MCE eps_pQ_nm GDP; R0 eps_eff_bar 10y). New sign changes scored by the checker's own rules:
  R0/HY eps_s/unemployment late lobe (−0.617/−0.609 @Q17, was +0.469/+0.463 @Q4) R59 IMMATERIAL; R0/HY eps_tot_perm/dwelling R50
  LOBE-CROSSING (ratio 0.955/0.977), pinned OPEN, adjudication owed. **No D3 kill.**

## Predictions for L164A (NOT STOPs)
- The battery's class table reproduces the pre-run to 1e-4 in every cell (the instrument is deterministic on an unchanged model).
- D0: LR1/LR2/LR4 PASS in every regime (every row's mini passed them); LR3: no NEW failure outside the R96 family; the 32 standing rows
  may move (the recalibrations changed the no-shock path) and are disclosed.
- D1, D4 anticipation, D5 (PILOT, W2, W3a/b/c, W3E-R, E2/E3, tier 1 ×3) PASS; the PF joint is rebuilt by pf_phase0 and must carry both
  the θ_h leg and the trading-gain term (grep after the battery).

## Kill clauses: `dd_twin/aux/STANDING_CLAUSES.md` and the scoreboard's D0–D5. A kill is bisected over the provisional rows DH5 → DH4 → DH3
→ DH1 (the reverse landing order) with a mini per step.

## Hand acts after a NO KILL (the §1.-656 recipe): three-regime and LR re-pins; README §6.2 numbers (Check U); the parity record re-frozen
citing the landing entry (Check W); the regime table (TT); the sector probe (SEC); the twin model object export (model_facts); the
full sweep; then DH6's example scenarios (Check SCN), which need the fresh class table.
