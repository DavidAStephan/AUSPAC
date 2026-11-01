<!-- model-sha1: 734af4b5aa6bdd93fea075edeb8189d7f1b655eb | repo-head: d9cdf66 | flags:  | written: 2026-11-01 -->
# PREREG PT1: six deflator legs read the inflation target, not the trend belief (R398, register §1.-1105)

**Row.** In AU_PI_M_NE, AU_PI_M_E, AU_PI_IB, AU_PI_IH, AU_PI_X and AU_PI_G the leg `w*AU_PIBAR` becomes `w*(au_piss_au + AU_PITAR_DEV)`, with the same weight w. The history laws in `prices.m` change with them, so the residuals re-invert. AU_PI_AU_TRAD is left: nothing live reads it. The level identities, the error corrections and AU_P_STAR_L are unchanged.

**Tier 0** (§1.-1104): R0, 0 new long-run failures on all six legs, trend-arm GDP peaks +0.484 → +0.281 and −0.386 → −0.188, other arms at most 0.008. **History** (§1.-1105, `evidence/t0g_estimate.txt`): the government leg's b on AU_PIBAR is significant in 4 of 14 data-only specifications; the imposed laws do not differ significantly (RMSE 0.797 belief, 0.799 target, t −1.5). The row goes ahead on the reading that this is not a robust objection. That reading was made after seeing the numbers, and it is disclosed as such.

**Declarations (C1).** No var, varexo or parameter change. Generated files only by the build.

**Bars, set before the run.**
1. Row screen PASS: pilot, Check RC, R0 panel, LR mini, W3e TRUE on the standing 1e-2 bar, PF walls.
2. R110: the government deflator's no-shock tail excess over au_pi_ss, Q161-200, stays within 0.001 of the record's.
3. Launch path, read on the baseline itself: YUP within a factor 1.5 of the record's, and no-shock GDP, consumption and imports within 0.5 % of the record at every read quarter through Q80.
4. Landing battery NO KILL. A new D0 row is a stop for the principal.
5. Landing examples WALLS PASS. Sentinel: on arms other than the two trend arms, a cell moving more than 0.05 pp is a finding to read before landing.
6. This row's own first measure of MCE and HY: the trend arms' GDP peaks are reported in all three regimes.

**Stated limits.** The tradables CPI leg still reads the belief. The government deflator keeps no error correction, and on a permanent target shift it ends 0.27 above the VA price (Tier 0). Weights w are unchanged and ported. A row in another launch inherits the launch gap through the residuals.

## Outcome (2026-11-01, §1.-1106)

LANDED on PTL1, NO KILL, record c4a538696e9d. Bars 1-4 met. Bar 5: examples WALLS PASS; 7 sentinel cells above 0.05 pp on one arm, fx_10pct_8q_ruleoff, read as the row's own channel (register). Bar 6 reported in the register.
