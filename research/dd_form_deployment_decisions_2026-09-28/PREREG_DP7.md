<!-- model: joint blob 44b24ff0677f (L164A + DP3 + DP5 landed provisional; DP1/DP2 reverted §1.-680/-681; DP4 parked §1.-684) | written 2026-09-28 BEFORE the scoring battery L165A -->
# Pre-registration: DP7.1 — the scoring battery L165A for DP3 (§1.-682) and DP5 (§1.-683), landed provisional

Clauses: dd_twin/aux/STANDING_CLAUSES.md @ e06c8ded3527. R8 block status: EMPTY (§1.-323/-324).

## The pre-run (the battery's own instrument, run standalone on the same model: `evidence/dp7_pre_class_table_report.txt`, scored by
## `check_three_regime.py` against the L164A pins: `evidence/dp7_pre_scoreboard.txt`)
- **D2 (disclosure ratchet):** INSIDE R0 18/40 (pin 18, +0), MCE 20/40 (pin 23, −3), HY 17/40 (pin 17, +0); 2×-edge 6 (pin 9; NEW 0;
  cleared eps_tot_perm/CPI y/y in R0, MCE and HY — DP3's +0.275 → +0.107). **Every INSIDE change adjudicated here, before the battery:**
  - MCE eps_s/policy_rate −0.2763 → −0.3058 (band −0.28..0; 0.026 past the edge) — the stronger unemployment/wage response on the FX arm
    through DP5's leg [inferred]; an edge crossing, disclosed.
  - MCE eps_i/dwelling −0.6448 → −0.6387 (band −2.5..−0.64; 0.001 short of the edge) — edge crossing, disclosed.
  - MCE eps_i/CPI y/y −0.1569 → −0.1590 (band −0.157..−0.054; 0.002 past) — DP3 deepens monetary disinflation slightly; disclosed.
  - R0 eps_i/exports −0.1605 → −0.1593 (band −0.95..−0.16; 0.0007 short) — edge crossing, disclosed.
  - R0 eps_s/consumption +0.4242 @Q19 → −0.4310 @Q5 (band −0.9..0.3) — a LOBE SWAP (the two lobes were +0.42/−0.41 on L164A), now INSIDE.
  None is a kill (D2 is never an exit; R88). No cell beyond 2× is new.
- **D2′:** PASS, 0 implausible.
- **D3:** 174 tests, 163 agree, 11 standing (all ratcheted, OPEN-KNOWN), **2 regained**: eps_tot_perm/dwelling_investment in R0 and HY
  (DP3's prediction for R0 met; HY also). eps_s/unemployment stays standing (−0.594/−0.582 @Q17; DP5's estimate 0.479 did not reach the
  lobe swap its Tier-0 grid showed at 0.599). **No D3 kill.**
- **D4:** eps_i GDP R0 −0.5294, MCE −0.4335, HY −0.6267 (ordering disclosed); anticipation PASS.

## Predictions for L165A (NOT STOPs)
- The battery's class table reproduces the pre-run to 1e-4 in every cell (deterministic instrument, unchanged model).
- D0: LR1/LR2/LR4 PASS in every regime (both rows' minis passed them); LR3: no NEW failure outside the R96 family; standing rows may move
  and are disclosed. LR5 (eps_tot_perm, REPORT only) moves with DP3 only through CPI.
- D1, D4 anticipation, D5 (PILOT, W2, W3a/b/c, W3E-R, E2/E3, tier 1 ×3, BGP coherence) PASS; the PF joint is rebuilt and must carry
  au_food_omega = 0 and the AU_Q_NM leg (grep after the battery; then Check A turns GREEN).

## Kill clauses: `dd_twin/aux/STANDING_CLAUSES.md` and the scoreboard's D0–D5. A kill is bisected DP5 → DP3 (reverse landing order) with a
mini per step.

## Hand acts after a NO KILL (the §1.-677 recipe): `check_three_regime.py --repin`, `check_lr_neutrality.py --repin`; README §6.2 numbers
(Check U); RDP dimensions only if a count changed (none expected: no parameter added; AU_Q_NM is an existing endogenous); parity record
re-frozen citing the landing entry (Check W); regime table (TT); `make_rdp_estimates_table.py` (RDP-H: au_n_dy's re-estimate); sector
probe (SEC); twin model object export (model_facts); the three DH6 example scenarios re-run (SCN); `dd_twin/scenario/DISCLOSURES.txt`
lines 1–4 and 6 rewritten from the record (each citing its entry); prices.m's au_food_omega report text; pf_gates_twin.m:341 comment;
the sweep 26/26.
