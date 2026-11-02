# Consumer-price laws on the target: Tier 0 prereg (R402, step 2)

Model stamp: `python3 auspac/aux/model_facts.py --stamp` at run time; record 1ba018de13bb. No model file changes in this step.

## Question
Disclosure 26 says the market margin rose on the belief arm (0.35 -> 0.49 % RMS) because "the VA and GDP deflators read the target while the consumer-price components still read the belief". That reading was never measured. Is it true, and does moving the consumer-price laws to the target fix it?

## What the laws say
- AU_PIBAR cancels exactly in the food law (coefficient 1 - rho - (1 - rho) = 0) and in the energy law's anchor terms. Their real reads are elsewhere.
- AU_PI_C reads (AU_PI_AU_EN - AU_PIBAR)*au_pc_en and the food twin, with their rho-weighted lags. AU_PI_AU_CORE reads the same terms with the opposite sign, so core is neutral to them.
- AU_PI_AU_RENT = AU_PIBAR + AU_PI_Q_DW.
No outcome is predicted from this: the algebra chooses the strips.

## Instrument
R0, arms eps_pibar (belief +0.25), eps_pibar_perm (target), eps_i, eps_c, eps_s, eps_tot, eps_pQ, base. B = deviation of AU_PIBAR less the target path.
- cfC: consumption deflator's two gap terms read the target, through res_AU_PI_C, offset in res_AU_PI_AU_CORE.
- cfR: rent reads the target, through res_AU_PI_AU_RENT.
- cfA: both.
Fixed points around one no-shock path.

## Controls
C0: every strip on the no-shock path changes nothing. C1: strips on a shock with B identically small: reported, and the permanent-target arm must show strips proportional to B alone.

## Bars (set before running; cfA on eps_pibar)
1. Purpose: margin RMS over Q1-40 at or below 0.10 % (twice the demand arms' 0.05; cf0 is 0.49).
2. Other arms: GDP, unemployment, year-ended CPI each move at most 0.02 pp.
3. Belief arm does not become less inert: GDP peak at or below +0.10 in R0.
A miss is reported, and the disclosure is corrected to what was measured whichever way it comes out. Nothing is built without a ruling.

## Addendum A (2026-11-02, after cfA missed bar 1, before any dwelling strip)
Result so far: cfA leaves the margin at 0.398 (bar 0.10). Disclosure 26's reading is wrong as a cause: on the belief arm every actual expenditure deflator stays within 0.2 % of base and returns, while the margin holds at -0.55 from Q30.
New reading to test: AU_VN_DW prices dwelling VA at AU_P_QDW_LEVEL + AU_PTREND_L + AU_P_STAR_L. AU_P_QDW_LEVEL does not net AU_PIBAR and AU_PTREND_L is the target path, so AU_P_STAR_L makes dwelling VA inflation AU_PIBAR + AU_PI_Q_DW, the one nominal VA price left on the belief.
New strips: cfD removes AU_P_STAR_L's deviation from AU_VN_DW through AU_PADJ_DW; cfDR adds cfR; cfDA adds cfA. Same bars, unchanged.

## Outcome (register 1.-1112)
Controls: all six strips exact 0.0 on the no-shock path.
Belief arm, margin RMS Q1-40: cf0 0.489; cfA 0.398 (bar 1 MISSED); cfD 0.104 (misses 0.10 by 0.004); cfDR 0.104; cfDA 0.011 (PASS).
cfDA bars: (1) 0.011 PASS; (2) other arms GDP, u, year-ended CPI move at most 0.003 PASS; (3) GDP peak +0.055 PASS.
Reported though no bar was set: target arm margin 0.352 -> 0.118 (cfD), 0.206 (cfDA), so the consumer terms make that arm worse; belief-arm year-ended CPI +0.061 -> -0.033 and rate +0.040 -> -0.013 under cfDA, a sign change that comes from rent (cfR), not from dwellings (cfD leaves both unchanged).
Reading of disclosure 26: wrong as written, corrected. Nothing built; not landed.
