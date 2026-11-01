<!-- model-sha1: c4a538696e9d291342b3b898e9c3ddd8de6bc5ee | repo-head: b7eeac7 | flags:  | written: 2026-11-01 -->
# PREREG: does the wage anchor read the target or the belief? (the principal: "ok test the wage reading the target", on §1.-1108)

**Scope.** A test. No live change; nothing lands on this prereg.

**History, in the block's frame.** Estimation frame of `auspac/blocks/wages.m` (ROW SP.W1): the block's own rebuilt AU_PV_U, EC, kappa, rw-gap and spill legs held, lambda 0.14 and gamma 0.14 held, ex-2020Q1-2021Q4, 1995Q1 on, classical s.e. Control: the injected export reproduces the block's printed gamma OLS (+0.1814, t 1.48) to the printed digit.
LHS_T = dlnW - lambda*dlnW(-1) - gamma*pi_CPI(-1)/100 - (1-lambda)*dprod - imp - a*T/100, with a = 0.72 and T the target 0.625. Regress on (A - T)/100. theta = a if the anchor is A; theta = 0 if it is the target.
A = AU_PIBAR, then each RBA G3 measure at a quarterly rate (the annual rate over 4). Report theta, s.e., t against 0 and against 0.72, and the sample.

**Decision rule, set before the estimate.**
H1. theta on AU_PIBAR or on any measure with at least 60 observations, significant and positive (t >= 1.96) on the main sample: history OBJECTS to a constant target anchor.
H2. theta below 0.72 by t <= -1.96 on AU_PIBAR AND not significant above zero: history favours the target over the belief as written.
H3. Otherwise history does not separate them. State the s.e.; a large one is a statement about power, not support.

**Model.** R0, the same 16 arms, the same bars as `belief_gap_rows_2026-11-01/PREREG_T0.md`, not changed. VD (wage anchor alone) and VE (with the rule) are already measured and both miss bar 1. New: VF = wage anchor + row A (the price block nets the target), because VD left CPI at -0.26 with the price block still netting the belief.

## Addendum A (after VF, before VG)

VF met the correlation bar (-0.80) and missed the rate bar (-0.41) and bar 2 by the zero-crossing row. VG = wage anchor + row A + row B, same bars, unchanged.

## Addendum B (after VG passed bars 1-3 in R0, before any clone run)

VG is a residual strip, deviations only, R0 only. Row WT builds it as equations in a clone: the wage anchor reads au_pi_ss + AU_PITAR_DEV; AU_PIW_GAP nets the target, on history too; a new identity AU_PI_GAP_TAR = 100*diff(log(AU_PQ)) - au_pi_ss - AU_PITAR_DEV, which the rule alone reads, one new variable because dyn_ols cannot parse a compound regressor; AU_PI_GAP stays for its other readers. Estimates flow through the blocks as they stand. Nothing touches the live tree.
Bars, PT1's: (1) row screen PASS, W3e on its standing bar; (2) R110 G tail excess within 0.001; (3) YUP within a factor 1.5, no-shock GDP, consumption, imports within 0.5 % through Q80. Reported: rule and wage coefficients as re-estimated, the Taylor wall R387, the trend arms in all three regimes.
A pass opens a ruling on landing; it does not land the row.

## Outcome (2026-11-01, §1.-1109)

History: H3, not separated on AU_PIBAR. VG passes bars 1-3 in R0. Clone WT (blob 1ba018de13bb) passes the screen and PT1's three bars. Nothing landed; a landing needs the principal's word.

## Addendum C (2026-11-01, R401, before the landing chain)

Candidate blob 1ba018de13bb. Bars for the landing, PT1's: (1) the live pilot reproduces the clone's blob; (2) WTL1 NO KILL, a new D0 row is a stop for the principal; (3) every example WALLS PASS; (4) sentinel: on arms other than the two trend arms a cell moving more than 0.05 pp is a finding to read; (5) the full comparator 0 failed rows, 0 EMPTY.

## Outcome (2026-11-02, §1.-1111)

LANDED on WTL1, NO KILL at the close tier, record 1ba018de13bb. Bars 1, 2, 3 and 5 met. Bar 4: 21 sentinel cells above 0.05 pp on one arm, fx_10pct_8q_ruleoff, read as the row's own channel (register). D3 7 standing, three added lobe changes, reported in the register.
