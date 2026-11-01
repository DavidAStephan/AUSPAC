<!-- model-sha1: c4a538696e9d291342b3b898e9c3ddd8de6bc5ee | repo-head: b7eeac7 | flags:  | written: 2026-11-01 -->
# PREREG Tier 0: the belief in the price block's wage gap and in the rule's inflation gap (the principal: "ok, implement your suggested changes in order with lean tests", on §1.-1107)

**Question.** A trend-belief shock raises wages (anchor 0.72) but the price block nets AU_PIBAR out of wage inflation, and the rule measures inflation against AU_PIBAR, so a belief rise reads as an undershoot and the rate falls. Row A: AU_PIW_GAP nets the target path. Row B: the rule alone reads inflation against the target path; AU_PI_GAP itself, read by consumption, the exchange rate, dwellings and the price target, stays.

**Instrument.** No model change. G = AU_PIBAR - au_piss_au - AU_PITAR_DEV, G0 its no-shock path. A: res_AU_PIW_GAP(t) += G(t) - G0(t). B: res_AU_I_GAP(t) += au_taylor_pi_r*(G(t-1) - G0(t-1)). Fixed point per arm. Same patched long-run probe as PT1's Tier 0.

**Runs.** V0 control. VA row A. VB row B. VC both. All 16 long-run arms, R0, T = 200. Then OLS on history: the rule with each gap, as a measure.

**Controls.**
1. V0 reproduces the committed LR report's R0 rows (0 differ).
2. Every fixed point closes below 1e-5.

**Bars, on VC, the batch, set before the run.**
1. Purpose: on eps_pibar_au over Q1-40, the correlation of unemployment with the output gap turns negative (control +0.89), and the rate no longer falls by more than 0.05 pp annualised at its largest move (control -0.54).
2. Long run: no R0 row newly FAIL against lr_pin.
3. Other shocks: eps_i GDP peak within 0.02 of the record; on every other arm a GDP or unemployment move above 0.05 at any quarter is a finding to read before building.
4. If a row fails a bar alone but the pair passes, the pair goes forward and that is stated.

**Not bars.** The permanent target arm's transition is reported; no class band exists for either trend arm.

## Addendum A (written after V0-VC, before VD-VE)

VC missed bar 1 (correlation +0.62, rate -0.183 pp annualised): neither row moves the real wage. Tier 0 §1.-1107's cfA found the wage's anchor leg carries it. Measure only, no change to the bars, which stay missed for rows A and B.
VD: the wage's anchor leg au_w_anchor*AU_PIBAR/100 reads the target path, res_AU_W(t) += -au_w_anchor*(G(t)-G0(t))/100. VE: VD plus row B. Same 16 arms, same four bars. Any row built on these needs the principal's word: it is outside "your suggested changes".

## Outcome (2026-11-01, §1.-1108)

Controls met (V0 0 of 589 differ; every fixed point below 1e-7). The pair VC misses bar 1 and bar 2, so neither row is built. VD and VE each miss bar 1 too. The model of record is unchanged. `dump.csv` is gzipped; `t0h_make.py` regenerates `t0h_lr.m`.
