<!-- model-sha1: 0b951ee2b478e019127d9e30833159b64aea3b34 | repo-head: 316f287 | flags:  | written: 2026-10-30 -->
# PREREG BC2 — rents on persons per dwelling (R390)

**The live law.** `AU_PI_AU_RENT = AU_PIBAR + AU_PI_Q_DW + res` (consumption_joint.mod:2742). On history its data gap is
res_AU_PI_AU_RENT: mean −0.2165, sd 0.9296 %/q (RVXL3 pilot log, row SP.DN6's print). Rent reaches the policy rule through headline
CPI (weight 0.065).

**Tier 0 on data** (`tools/bc20_tier0.m`), in the prices block's frame (dbase_updated.mat): y = rent inflation − AU_PIBAR.
- M1 y = a + ρy(−1) + g·PI_Q_DW
- M2 = M1 + k·AU_HD_GAP(−1) (the model's own persons-per-dwelling growth-gap state, :3045, which already drives house prices)
- M3 = M1 + k·Δppd(−1)
- M4 = M1 + k·ppd_dev(−1) (the level of 100(POP_L − log KH) less a linear trend, an EC form)

AU_KH's history is the ABS-anchored perpetual inventory (build_dbase.m:646), actual data (R272).

**GATE (R390, fixed now).** IDENTIFIED iff some persons-per-dwelling term (M2, M3 or M4) has t ≥ +1.96 on the full sample AND the same
sign ex-2020-21. If none does, BC2 STOPS here with a disclosure (no calibrated channel).

**If identified,** the spec takes the identified term with the lowest BIC into the rent law, in the identified form:
- `AU_PI_AU_RENT = AU_PIBAR + ρ_r(AU_PI_AU_RENT(−1) − AU_PIBAR) + g·AU_PI_Q_DW + k·X(−1) + res`, with X the identified state.
- The constant `a` is NOT carried (a non-zero mean would break nominal neutrality). If dropping it moves k by more than one s.e., the
  row is reported and not built.

Then the clone row screen and the landing battery BC2L1. Pre-registered reach:
- every shock that moves AU_IH or population (eps_i: dwellings fall, persons per dwelling rise, so rents and CPI rise; a sign risk on
  eps_i CPI, D2′);
- the population arm;
- the LR rows (nominal neutrality: the eps_pibar arms; X is real and must return to 0).

The control is the record's class table and BC0's population and monetary arms.
