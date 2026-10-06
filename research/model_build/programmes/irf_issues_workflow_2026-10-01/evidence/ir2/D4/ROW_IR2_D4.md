<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | written: 2026-10-06 (IR2.D4: M9, M14; Tier 0; nothing built) -->
# ROW IR2.D4 (M9, M14) — dwelling and investment swings on price shocks

Evidence: `terms_oil_AU_IH.txt`, `terms_costpush_AU_IH.txt` (dumps `evidence/probe/d1_oil`, `b1_base`, R0; residuals ≤ 2.8e-10).
- Finding `[stated]`: fuel 8q dwelling +0.32 @3 → −0.14 @8 (R0); cost-push dwelling +0.56 @3 → −0.50 @8; cost-push business investment +0.24 @14.
- Decomposition `[stated]`: the dwelling spike is carried by the capital-gains term `au_ih_ceg·AU_DLN_PH(−1)` (`au_ih_ceg` 0.548; +0.088/+0.055
  @2/3 on fuel, +0.138/+0.131 on cost-push) with the auxiliary-target expectation; the ECM (−0.10..−0.24 @3–4) and the lag reverse it.
  House-price growth `AU_DLN_PH` responds to the REAL rate `(AU_I_GAP − AU_PI_GAP)` (:2507): with the nominal rate held, the shock's
  HEADLINE inflation lowers that real rate, house prices accelerate (+0.0016 @1), and the capital-gains term turns it into a dwelling spike.
- Classification `[inferred]`: the same family as M5 — real rates reading headline inflation while the nominal rate is held. The business-
  investment late rise on cost-push is the user cost's capital-gains trace that UC1 smoothed (DISCLOSURES line 10, R151/R152).
- Menu: (a) disclose with M5 (recommended); the M5 candidate (b) (real rates on underlying inflation) would reach this channel too, and
  must be scored on it if built.
