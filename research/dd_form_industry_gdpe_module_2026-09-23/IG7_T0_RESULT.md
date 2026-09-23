# ROW IG7-T0 — household labour income from the income account: MEASURED, NOT BUILT (register §1.-556)
<!-- 2026-09-24, model of record 4f334aca37d0 (IG6 landed, commit ac11b974). R0, T = 200, one scratch copy with a switch (deleted).
     Scripts make_ig7t0_scratch.py, ig7t0_diag.m; evidence evidence/ig7t0_ig7a_{cpiflow,productflow}.txt. -->

**Written for:** the principal, who re-adjudicates at IG7 (the workflow's second stop point).

**Question.** Can IG7's first leg be built: the ported labour-income proxy replaced by the income-account flow? The proxy is
`AU_WT_H_REAL_GAP` = AR(0.766) on the lagged output gap, a long-run elasticity of 2.1. Each variant's launch constant matches the proxy's
launch-window mean, and each is re-calibrated.

| | no-shock labour-income gap Q4 / Q20 / Q200 | LR4 (+1 pp target) at Q200 | history corr with proxy | monetary consumption extremum |
|---|---|---|---|---|
| proxy (the record) | −1.05 / +0.71 / −0.03 % | 0.00 | — | −0.623 % @Q13 |
| flow, CPI-deflated wage bill | −3.90 / −5.65 / **−9.20 %** (drifts) | **+4.98 %** (not neutral) | 0.26 | −0.634 % @Q13 |
| flow, product-wage bill (`AU_RW_L + AU_N_LEVEL`) | −5.49 / −4.53 / **−4.89 %** (a level) | 0.00 | 0.14 | −0.633 % @Q13 |

**Findings.**
1. **The CPI-deflated flow is not neutral.** A permanent +1 pp inflation target leaves the CPI level about 5 % below wages and the VA
   deflator at Q200. The MCE LR report shows the same: CPI +45.6 %, wages +50.2 %. This is a pre-existing price-level non-neutrality between
   the CPI and the VA deflator; price levels are reported, not walled, so no gate catches it. **Filed.**
2. **The product-wage flow is neutral but inherits the launch real-wage disequilibrium** (§1.-553: `AU_RW_L` is +6 % at launch and closes
   within a year). Matched at launch, real labour income then reads −4.9 % for ever; matched on the whole sample, it would jump +5 % at
   launch. Either way the consumption level is re-based by the calibration (YUP moves −0.0052 → −0.0029).
3. **Measured labour income is a different object from the proxy.** The correlation is 0.14–0.26 and the standard deviation 3–4× larger,
   yet `beta_cl` (0.51) was ported against the proxy.

**Verdict.** Not built. The exit test ("every dollar of GOS has a recipient") needs, first:
- (a) the launch real-wage disequilibrium resolved;
- (b) a stationary real labour-income definition — which deflator — and the CPI/VA-deflator neutrality fixed;
- (c) the consumption block's income legs re-estimated against the flows.

These are the principal's IG7 phase decisions (the workflow's stop point). The monetary consumption response barely moves in either
variant (−0.62 → −0.63 %), so the proxy is not what holds that cell outside its band.
