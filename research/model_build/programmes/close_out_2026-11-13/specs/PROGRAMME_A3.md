# Programme A3: the thirteen findings of audit 3, tested and fixed

<!-- model-sha1: 124cabfbb2df2dee114436db1dadc4d7e4f70f5f | repo-head: 609bb05 | flags:  | written: 2026-11-17 -->

Ruling R448 (the principal, 2026-11-17 evening, register §1.-1184): "implement decision for 1 through 4 as you recommend. then commit
and push. then start implementing the entire list of 13 things in your audit items, dont stop till you have fixed them all. dont pause
for review unless it seems critically necessary".

The findings: `evidence/audit3/SYNTHESIS.md` (ranked table) and the five part reports. The record at the start: joint 124cabfbb2df,
full battery DWF2 (row DW). Sizes in the audit are reviewers' arithmetic; nothing there was run.

## Method (the standing rules, applied to this programme)

1. Each finding: history read (rulings are soft barriers: cite, re-test, record), the reference models' form, a data test where a
   coefficient is in question (decision rule written before the run), then the dev tier (`auspac/run_dev.sh`, R0 and MCE).
2. A candidate the dev tier supports goes to the workspace test (`tools/oi_ws_test.sh`: pilot, no-shock on/off, panel, sector checks,
   the forward walls read HOST BY HOST) and, before a light landing, the R0 long-run mini on ALL the level arms (the lesson of DWF2).
3. One light battery per batch; a full battery at the end of the programme. Every landed row has a switch or a stated way back.
4. A finding the data or a wall rejects is CLOSED BY MEASUREMENT and disclosed with the numbers; nothing is imposed against a
   significant estimate; no tolerance or bar moves.
5. After the consumption and stabiliser batches: row GA's loading re-calibrated by its rule (R435), and the house-price law's rate
   loading searched once for the largest value that passes every wall host (R448 items 3 and 2).

## Batches

| Batch | Findings | Design | Status |
|---|---|---|---|
| F (fiscal) | 5 stabiliser's debt-level term; 8 public-investment law's complex roots; 10 public capital raises only the G target | main session, below | in design |
| INV | 1 output-gap state forgets a level gap; 2 business capital does not rebuild; 3 investment target scales on trend labour | `specs/a3/INV.md` (design agent) | in design |
| CL | 7 consumption's short-run legs read stepping trends; 9 no real-wage term in labour demand; 12 (debt-service and deposit loadings); hours short-run leg | `specs/a3/CL.md` | in design |
| PR | 6 price target's capital term; 12 (GST pass-through); the price state's weight; import-deflator pass-through | `specs/a3/PR.md` | in design |
| TRADE | 4 exports and the exchange rate; 11 stale unit bridge in R0's UIP present value; 12 (US-gap term in exports) | `specs/a3/TRADE.md` | in design |
| (done) | 13 row DW's first form | fixed before landing, §1.-1184 | closed |

## Batch F: the fiscal findings (main session)

**Finding 5, the stabiliser.** `AU_TAU_G_GAP = (1-au_rho_stab_1)*AU_TAU_G_GAP(-1) - au_tauG_ygap*AU_Y_GAP + au_rho_stab_2*AU_B_G +
au_rho_stab_1*au_kappa_wG_stab*AU_W_G_GAP(-1) + res` (joint, name tag `AU_TAU_G_GAP`); values by `model_facts.py` (all ported).
FR-BDF eq (125) has the first three terms and no debt-level term; the register (the fiscal workflow's branch 2, the entry that
retired "ECB-MC's tax-rule form" as already present) records that the debt-level term IS ECB-MC's form, with a measured debt
half-life of 18.9 q in R0 and 42.2 q in HY against the 50 q that form asks for. So the references disagree on the term's presence;
the audit's point is its SIZE: with transfers `tau`, the balance `b = -tau + ...` and debt dilution of about 0.995 a quarter the
two-state system has trace `1.813 - 0.0909*kappa` and determinant 0.814, so its roots are complex for `kappa` above about 0.095
(0.898 +- 0.115i at the landed 0.25) and real below it (0.965 and 0.844 at 0.05; 0.9945 and 0.8185 at zero, FR-BDF's) [inferred,
the reviewer's two-state replica re-derived]. Candidates for the dev tier: 0.05 and 0.09 (ECB-MC's form without the overshoot) and 0
(FR-BDF's form). Decision rule, written before the run: take the LARGEST loading for which transfers after the government-spending
shock return without overshooting their path (no sign change of the transfer gap inside 100 quarters in R0) and the long-run rows on
public debt and net foreign assets do not get worse; zero only if no positive loading meets it. Calibrated (not identified), disclosed.

**Finding 8, public investment.** `diff(log(AU_IG)) = g + au_rho_ig*(...) + au_b_ig*(target - log(AU_IG(-1)))`: roots 0.9 +- 0.2i
[stated: the algebra of the law]. Row F1 (register §1.-587, landed §1.-592) removed the same pair from government consumption on the
data. Data test `tools/a3/fiscal_ig_t0.m` (rule in its header), then `au_rho_ig` at zero in the dev tier.

**Finding 10, public capital.** `AU_QN_GC_TARGET` cumulates `AU_YSTAR_NMK_G`, of which `au_kappa_qk_g` is public-capital growth, so
public investment raises the government-consumption target and nothing else (aggregate potential excludes public capital). The
references tie government consumption to long-run output and carry no public-capital channel. Candidate: `au_chi_gnmk` at zero for
deviations (the target follows aggregate potential), in gap form at landing because the two growth rates differ on the no-shock path.

## Results so far (2026-11-17 evening)

### The data tests (`tools/a3/data_tests.sh`; reports `evidence/a3/<name>.txt`; each rule is in its script's header or the group spec)

| Test | Result [stated: the report] | By the rule |
|---|---|---|
| `fiscal_ig_t0` (finding 8) | public-investment momentum -0.32 (t -4.8; against the ported value t -17.8); error correction 0.079 (t 2.9; against the ported value t +1.1), block sample | The ported momentum is rejected. My rule said "zero unless positive and significant"; the estimate is NEGATIVE AND SIGNIFICANT, so zero would be imposed against a significant estimate. The standing rule overrides mine: the law takes the ESTIMATED pair (roots 0.94 and -0.34, no complex pair) |
| `inv_stock_t0` (finding 2) | pure stock gap -0.058 (t -0.54); q form +0.025 (t +0.79), implied target loading 0.36 (s.e. 0.46); the level gap is BIC-neutral; the scale term with the q term at 0.35 improves BIC by 0.27 | not identified, right-signed: a q-form term may be calibrated at the data's point beside the scale term (row IHK's precedent) |
| `cl_hours_rw_t0` (finding 9) | real-wage term in the hours host -0.27 (t -1.26; against the anchor -0.54 t +1.25) | not identified: neither zero nor the reference value is rejected |
| `cl_consumption_t0` (finding 12) | debt-service leg +0.004 (t +1.0, wrong sign), deposit leg -0.002 (t -0.2, wrong sign) | both loadings go to zero, disclosed |
| `pr_import_deflator_t0` | long-run weight 0.72 (s.e. 0.44; against the ported value t +0.4); the error correction is not identified | closed by measurement; the ported weight stays; disclose the impact pass-through above the long run |
| `pr_gst_t0` (finding 12) | on the raw GST rate the long run is 0.77 (s.e. 0.29; against 1 t -0.8), the impact 0.42 (t 3.7; 0.23 with the two-quarter timing) | long run imposed at 1 inside the level the error correction closes on; impact estimated |
| `tr_exports_t0` (finding 4) | non-resource target with a free elasticity and a share trend: elasticity 0.54 (t 5.8), trend -1.8 % a year (t -6.8), residual ADF -3.85; speed on it 0.18 (t 5.4), 0.11 full sample, 0.20 to 2019 (today's target: 0.050 / 0.016 / 0.014); the US-gap term 0.146 (OLS t 1.88, NW t 2.29); every price term in resource exports wrong-signed or \|t\| below 1.5 | adopt the trend form and re-estimate the speeds; the US-gap term goes to zero (it fails the rule on the OLS t by 0.08: a boundary case, disclosed); resource exports accepted as design, the decomposition disclosed |

### Batch F, the dev tier (`evidence/a3/tierD_A3F.txt`, `F_paths.txt`; four class arms, R0 and MCE; R0 long-run mini on the government-spending and rate arms)

| Variant | Panel (124 cells) | Consumption after government spending, trough R0 / MCE | R0 long-run rows |
|---|---|---|---|
| record (debt-level loading as landed) | | -0.49 / -0.34 % | net foreign assets +0.05 % of GDP at Q200, converging |
| loading at a fifth | 4 sign, 8 move | -0.39 / -0.24 | net foreign assets +0.20, MOVING (+0.43 at Q160) |
| loading at 0.09 | 4 sign, 5 move | -0.42 / -0.28 | net foreign assets +0.12, MOVING |
| loading at zero (FR-BDF's form) | 3 sign, 22 move | -0.34 / -0.18 | 8 failing rows: public debt -3.0 % of GDP at Q200, net foreign assets +0.27 |
| public-investment momentum at zero | 1 sign, 6 move, all government investment | unchanged | no failing row |
| public-capital link off | 0 sign, 0 move | unchanged | no failing row |

**Finding 5 is CLOSED BY MEASUREMENT.** By the rule written before the run, a lower loading had to leave the long-run rows no worse; every
lower loading makes the R0 net-foreign-asset row after government spending fail and keep moving, and the term is not the main cause
of the symptom (with it removed altogether two thirds of the R0 consumption fall remains: FR-BDF's own deficit term does that). The
loading stays; the comparison with FR-BDF's rule and the complex pair are disclosed. At zero the commodity-rise consumption would
read +0.64 / +0.59 % (under the 0.72 bar), at the cost of a public debt that does not return inside 50 years.

### Found while designing (not among the thirteen; recorded so they are not lost)

- **The US policy rule's gap coefficient (trade design, X1).** `AU_I_US` is a quarterly rate (the fed funds rate over four) and since row
  RV2.2 (R354) the rule reads the US output gap in percent at `au_beta_i_us`: per 1 % of gap the rule moves the rate by four times that
  coefficient in annual terms, where Taylor's rule moves the annual rate by 0.5 to 1 [inferred, the design agent's reading; not run]. The
  repair of finding 11 scales with this coefficient, so it is settled first: a data test of the rule in its own form on the US series the
  model carries, then the dev tier.
- **The price state's "weight" is a unit bridge (price design).** `au_pq_hat_tw` converts percent to fraction; the cyclical state's weight
  in the price target is 1. The audit's reading of it as a small weight was wrong; the strip test still stands as a test.
- **Housing wealth nets household income (consumption design, F5).** Recommended: disclose; the reference-form repair is an income term in
  the house-price target (ECB-BASE eq. 64), a row of its own.

### Group INV, first dev-tier round (`evidence/a3/inv_queue.log`, `tierD_INV*.txt`; eight class arms, R0 and MCE, 248 cells; R0 long-run mini on five arms)

| Variant | Panel | Business investment per +100 bp, R0 / MCE (record -0.63 / -0.58; band -3.3..-0.67) | GDP per +100 bp | R0 long-run mini |
|---|---|---|---|---|
| null (`INV0`) | 0 sign, 0 move | | | 91 pass, 1 fail (the record's) |
| level gap in the two investment states (`INVF1`) | 7 sign, 24 move | not a 10 % move in R0 / -0.71 | | 92 pass, 0 fail |
| scale term alone (`INVF3`) | 3 sign, 9 move | | | 1 fail (net foreign assets after the rate shock, +0.066) |
| scale term with the q term at 0.35 (`INVF23a`) | 5 sign, 23 move | -0.93 / -0.83 | -0.23 / -0.24 | 2 fail: non-mining capital after the efficiency and population rises 0.933, 0.921 (record 0.954, 0.947) |
| scale term with the q term at 1 (`INVF23b`) | 10 sign, 52 move | -1.46 / -1.15 | -0.29 / -0.28 | 4 fail: the same two at 0.926, 0.913 |
| all three, q term at 1 (`INVALL`) | 10 sign, 49 move | -1.49 / -1.30 | -0.29 / -0.29 | 4 fail |

Reads [stated: the reports; causes inferred]:
- The scale term with the q term puts business investment after a rate rise INSIDE its comparator band in both regimes for the first
  time, and turns MCE business investment and GDP after a world-demand rise positive (a class sign the record misses).
- At the q term's loading of 1 business investment after government spending changes sign (the later fall, -0.86 % at year 5, leads the
  early rise): the user cost is in the q gap, so the target's response to the user cost more than doubles. Not at 0.35.
- The capital rows on the HOME-ONLY supply arms move further from 1 with the scale term (0.93 against 0.95): the long-run response of
  capital to the user cost is larger, and on a home-only supply rise imported capital goods are dearer for good (R430's family,
  accepted). The global arm is the test; it was not in the first round.
- The level gap alone leaves no long-run row failing and deepens investment after a rate rise in MCE.
- The held user-cost check: the stock response at 100 years is 1.25 times the record's with the scale term alone and 2.16 times with
  the q term at 1, against the design's first-order 1.55 for both; neither path had converged in the first case. A general-equilibrium
  read, not the partial algebra; noted, not a rejection.
A second round (`tools/a3/inv_queue2.sh`) runs the candidate at the data's point (0.35) with and without the level gap, with the global
supply arm in the long-run mini and the capital stock's own path after a rate shock.

### Group CL (consumption and labour), dev-tier queue (`evidence/a3/cl_queue.log`, `tierD_CL*.txt`, `CLW_*.txt`; all class arms, R0 and MCE, 403 cells)

**A harness fact found by the null (recorded so it is not re-found).** A null patch (the patch text at its switch's zero) does NOT reproduce
the record's dev panel cell for cell: the largest difference is 0.005 (consumption after the commodity rise, R0), and the investment group's
null gives the SAME differences to four digits (`CLF7N_exact.txt` against `INV0`). The cause is the launch calibration: any joint whose hash
differs from the record's makes `auspac_baseline` print `rebase_calibration.txt STALE` and the level of the launch moves, which reaches the
differenced responses at second order. A run with no edit at all is exact (the null control after DWF2, zero in every cell). So the exact
control of a patch is the variant against the NULL PATCH, not against the record; and the landing form is exact because the landing
recalibrates.

| Variant | Panel (against the record) | Read |
|---|---|---|
| wage-and-transfer leg net of the trend step, finding 7 (`CLF7W`) | 0 sign, 21 move | temporary arms against the null patch: at most 0.00018 (the dev form shifts the no-shock path; the landing form is exact by construction). R0 consumption at quarter 2 after the population rise -0.27 to -0.08 % (predicted about -0.09), after the participation rise -0.28 to -0.09. Moves are the supply arms' early inflation and rate cells (less disinflation). Long-run mini: the record's three rows, nothing new |
| the same with the output-gap leg on its change (`CLF7WD`) | 8 sign, 101 move | an option, not taken: R380's leg stays |
| hours' short-run leg on the market gap, design item F3 (`CLLM`) | 0 sign, 2 move | R0 unemployment after government spending -0.44 at quarter 5 to -0.40 at quarter 3 (inside its band -0.44..-0.19); quarter 1 -0.32 to -0.24. After the rate rise unchanged (+0.069 to +0.068). No sign change on the efficiency or cost-push arms |
| debt-service and deposit-income legs at zero, finding 12 (`CLF12`) | 0 sign, 4 move | consumption per +100 bp: R0 -0.207 to -0.194 (quarter 1 from -0.019 to zero: the legs were the whole impact response), MCE -0.236 to -0.210 |
| hours target with the real wage at the reference long run, finding 9 (`CLRWH`) | 34 sign, 124 move | the cost push LOWERS unemployment (-0.22 / -0.24 pp; record +0.06 / +0.09): row 3.2a's reason, again. Dwellings after the consumption and spending shocks change sign |
| housing-wealth income netting off (`CLF5S`, a sensitivity) | 1 sign, 4 move | not a candidate |

The wage arm (`CLW_CLW1.txt`, +1 % on the wage residual): on the record unemployment FALLS (-0.03 pp R0, -0.06 MCE at the peak; consumption
+0.2 %), with the reference leg on it rises (+0.14 pp in both).

**Decisions (rules written before the runs).**
- **Finding 7: LAND** the wage-and-transfer leg in gap form (`apply_CW.py`; switch `au_cwg_on`, reference `X_AU_DELSREF`).
- **Design item F3: LAND** the market-gap form of the hours leg (block edit, `au_l_dy` held by the set rule unless its own print passes).
- **Finding 12: LAND** both legs at zero, IMPOSED and disclosed (governing sample: +0.0040, t 1.04 and -0.0018, t -0.23; joint Wald p 0.12;
  neither has the theory sign with |t| above 1.1). Cost, disclosed: R0 loses its first-quarter consumption response to the rate.
- **Finding 9: CLOSED BY MEASUREMENT.** The data do not identify the leg (-0.27, t -1.26 against zero, +1.25 against the reference value),
  and at the reference value the model loses the cost-push unemployment sign that R434 turned the leg off for, with 34 sign changes. The leg
  stays off. The cost is disclosed as a number: a 1 % wage push lowers unemployment by 0.03 pp (R0) and 0.06 pp (MCE) at the peak.

### The US policy rule's gap coefficient, data test (`tools/a3/tr_us_rule_t0.py`, `evidence/a3/tr_us_rule_t0.txt`; no MATLAB)

The rule in its own form (the funds rate over four less its anchor, on the lagged inflation gap and the lagged output gap in percent, no
constant), Newey-West(4), on the series the model carries:

| Sample | Output gap, static form | Output gap, long run of a partial-adjustment rule | Inflation gap, static |
|---|---|---|---|
| 1995Q1 on (126 q) | +0.211 (t 6.8; against the live value t -9.3; against Taylor's 0.125 t +2.8) | +0.238 (s.e. 0.063) | -0.085 (t -0.8) |
| 1995Q1 to 2008Q4 | +0.341 (t 5.6) | +0.561 (s.e. 0.172) | +0.116 (t 0.7) |
| lower-bound quarters dropped | +0.345 (t 6.5) | +0.410 (s.e. 0.105) | -0.122 (t -0.8) |

By the rule written in the script's header before the run: the gap coefficient is re-set to the full-sample static estimate, 0.211 (the
live value is rejected, and so is the reference's effective 0.005 a hundredth of it); the inflation coefficient stays (its estimate is not
positive, so nothing identified replaces it; disclosed). Sensitivity, disclosed: 0.34 without the lower-bound quarters. Row USR does this
in the block (`apply_USR.py`), where the same rule is applied at every vintage; R354 (provisional, RV2.2) set the unit convention and is
not changed. Row UIP's loading is DERIVED from the live coefficients, so the repair of finding 11 follows the rule: -0.0837 per percent of
gap at the estimated coefficient (-0.1919 at the ported one).

### Landing scripts written and dry-run on a scratch copy (not applied to the live tree, not yet run in MATLAB)

| Row | Finding | Script | What it edits |
|---|---|---|---|
| CW | 7 | `apply_CW.py` | gap-form row: consumption's wage-and-transfer leg nets the trend step (`au_cwg_on`, `X_AU_DELSREF`) |
| GK | 10 | `apply_GK.py` | gap-form row: the public-capital link in the government-consumption target (`au_gk_on`, `X_AU_GKREF`) |
| IGE | 8 | `apply_IGE.py` | `fiscal.m`: the government-investment law's two speeds estimated in the block |
| CF0 | 12 | `apply_CF0.py` | `consumption.m`: the debt-service and deposit-income legs imposed at zero |
| LDY | design F3 | `apply_LDY.py` | `employment.mod`: hours' short-run output leg on the market gap |
| XT | 4, 12 | `apply_XT.py` | `exports.mod/.m`: the non-resource target's elasticity and share trend estimated (new exogenous `AU_XNR_TR`, parameter `au_xnr_tau`); the US-gap leg under row 1.7b's rule |
| GST | 12 | `apply_GST.py` | `prices.mod/.m`: the GST gap in the level the error correction closes on (long run imposed 1), impact estimated on the raw rate |
| USR | side | `apply_USR.py` | `financial.m`: the US rule's gap coefficient estimated |
| UIP | 11 | `apply_UIP.py` | gap-form row: R0's exchange-rate present value prices the live US rule (`au_uipus_on`, `X_AU_BSYUSREF`, loading derived) |

### Group PR (prices), first dev-tier queue (`evidence/a3/pr_queue.log`, `tierD_PR*.txt`, `PR*_step.txt`; nine class arms, R0 and MCE, 279 cells)

| Variant | Panel | Read |
|---|---|---|
| capital deepening, null (`PRKD0`) | 0 sign, 0 move | the patch text is clean |
| the record's whole-economy capital at the dual coefficient 1/sigma (`PRKDwd`) | 5 sign, 15 move | inflation after the efficiency and population rises changes SIGN (year-ended CPI -0.21 to +0.19 pp at quarter 13, R0): the coefficient on the wrong capital object is rejected, as the design predicted |
| market capital at 1 and at 1/sigma, and with the investment terms (`PRKDm1`, `PRKDmd`, `PRKDmdINV`) | did not compile | the patch left the reference exogenous unread and Dynare refuses a declared, unused exogenous; patch fixed, re-queued (`pr_queue2.sh`) |
| the price target's cyclical state stripped (`PRHAT0`) | 0 sign, 0 move | no class cell moves by a tenth: the state is inert in every published response |
| GST, record form and level form (`PRGST0/1/2`) | 0 sign, 0 move each | no class arm moves the GST gap, as designed |

The sustained GST step (+1 pp of the rate on consumption, held; R0):

| | Consumer price level Q1 / Q8 / Q40 | Nominal market value added Q1 / Q8 / Q40 | Consumption Q8 |
|---|---|---|---|
| record | +0.05 / +0.35 / +0.72 | -0.91 / -0.62 / -0.16 | -0.02 |
| level form, impact 1 | +1.00 / +0.85 / +0.71 | -0.10 / -0.17 / -0.24 | -0.22 |
| level form, impact 0.42 | +0.42 / +0.57 / +0.76 | -0.59 / -0.42 / -0.16 | -0.10 |

Reads: in the record the tax comes out of market value added at once (-0.9 %) and for years; in the level form only the unpassed part of
the impact does. The design's bar "the price level at 50 years within 0.01 of the tax" is met by NO form, the record included (0.75, 0.65,
0.68): the level the error correction closes on is itself lower, because the rule answers the jump in measured inflation and other prices
fall. That bar tested the wrong object; the object the algebra speaks of is the consumer price level LESS that level, and its read is
queued (`PRGST3_wedge`, `PRGST0_wedge`). The bar is not moved; the row lands only if that read shows the wedge at the tax.

**Decisions.** The price state: inert, so its removal (a change of the price host's expectation structure and a re-mint) is NOT in this
programme; it is recorded as a clean-up row for the phase close, where a re-mint is owed anyway. The deepening term: decided after the
second queue, with the investment candidate.

**A build fact for every later gap-form row:** Dynare refuses a declared exogenous no equation reads. Row UIP's reference exogenous is read
only by the R0 literal that the forward generator replaces, so `apply_UIP.py` also makes `build_joint_mce.m` drop the declaration there
(the precedent of R370's wedge).

### Group TR, dev-tier results (2026-11-18 00:13; `evidence/a3/tr_queue.log`)

| Variant | Panel | Read |
|---|---|---|
| exchange-rate equation's US leg, null and live (`TRX1N`, `TRX1`) | 0 sign, 0 move each | no class arm moves the US gap; the live patch against its null patch (`TRX1_exact_vs_null.txt`) differs by at most 3e-3, the launch level of the non-gap dev form (the landing form is a gap row) |
| the same on a US output-gap rise, with and without the belief copy (`TRX1P`) | probe | see the table below |
| the US leg of non-resource exports at zero (`TRT4`, `TRT4P`) | 0 sign, 0 move | non-resource exports after a 1 % US gap: +0.14 % at the peak (R0) falls to +0.02 %; no class cell moves |
| the world-demand and US arms on the record (`TRT3`) | probe | resource exports fall 0.43 % at 20 years after a permanent 1 % world-demand rise (the exchange-rate trend appreciates 0.59 %): the design, disclosed |
| the non-resource export target in the trend form, speeds at the data's values (`TRG1`; with the US leg at zero `TRG2`) | 6 sign, 39 move; long run 69 PASS, 0 FAIL | exports after world demand +0.15 % at quarter 21 becomes +0.28 % at quarter 16; the six sign changes are all on the world-demand arm and all to the conventional sign (GDP -0.05 late becomes +0.04 at quarter 4, R0 unemployment +0.010 becomes -0.016, MCE policy rate -0.028 becomes +0.019) |

Exchange rate after a 1 % US output-gap rise, belief copy shocked with it (`TRW_TRX1P.txt`; `AU_S_GAP`, percent, + = depreciation):

| | Q2 | Q4 | Q6 | Q8 | Q12 | Q20 |
|---|---|---|---|---|---|---|
| R0, record | +0.05 | +0.09 | +0.04 | -0.03 | -0.12 | -0.12 |
| R0, the US leg restored | +0.41 | +0.96 | +1.04 | +0.91 | +0.54 | +0.10 |
| MCE (unchanged by the row) | +0.49 | +0.64 | +0.52 | +0.32 | +0.04 | -0.10 |

Reads: the record's R0 response is a tenth of MCE's and changes sign at two years; with the US leg the sign agrees with MCE throughout and
the peak is 1.6 times MCE's, two quarters later [stated], because the belief copy of the US gap is more persistent than the live one (AR
0.8954 against 0.8057) [inferred]. The probe was run at the ported US rule; with row USR's estimated gap coefficient the R0 loading is 0.44
of the probe's, and the forward US rate moves by the same factor. The US gap alone, without the belief copy, does not reach the R0 exchange
rate (the belief VAR is insulated: a closed ruling), so no class cell moves.

**Decisions.** Row UIP: LAND (reject rule was "the R0 sign after a US gap rise disagrees with MCE": met in neither direction, it agrees).
Row XT: LAND (reject rule was "a class exports cell changes sign, or an NFA long-run row on a walled arm fails": no exports cell changes
sign, 0 long-run FAIL). The US leg of exports follows row 1.7b's rule inside row XT at the pilot.

### Group INV, second round, and the GST wedge read (2026-11-18 00:50; `evidence/a3/inv_queue2.log`, `pr_queue2.log`)

| Variant | Panel | Business investment per +100 bp, R0 / MCE (record -0.63 / -0.58) | Non-mining capital after +100 bp, Q40 / Q160 / Q200 (R0, %) | R0 long-run mini (six arms, the global efficiency arm in) |
|---|---|---|---|---|
| null (`INV0b`) | 0 sign, 0 move | | -0.258 / -0.030 / -0.012 | 3 fail: capital after the population and participation rises 0.947, 0.947 (home-only arms); the real wage on the global arm +0.051 (the record's row) |
| level gap in both companions (`INVF1b`) | 7 sign, 24 move | -0.64 / -0.71 | -0.272 / -0.030 / -0.012 | 1 fail (the real-wage row); both capital rows pass |
| scale term + q term 0.35 (`INVF23c`) | 5 sign, 23 move | -0.93 / -0.83 | -0.415 / -0.036 / -0.012 | 4 fail: capital on the three HOME-ONLY arms 0.921, 0.922, 0.933; the real-wage row |
| all three, q term 0.35 (`INVA35`) | 6 sign, 25 move | -0.96 / -0.97 | -0.431 / -0.036 / -0.011 | 4 fail: the same, 0.925, 0.926, 0.934 |
| all three, q term 0.6 (`INVA60`) | 7 sign, 37 move | -1.16 / -1.11 | -0.507 / -0.016 / -0.001 | 5 fail: the same three and one more unsettled |

Reads [stated: the reports; causes inferred]:
- **The global arm is the test of the long run, and it passes in every variant:** non-mining capital after the global efficiency rise is
  0.998 (record), 1.004, 1.000, 1.004 against a requirement of 1.
- **The home-only capital rows settle at 0.92 to 0.93, by design.** With the scale on output the long-run response of capital per unit of
  labour to its user cost is sigma/(1 - s_K) = 0.83, the value the model's own CES implies, against 0.54 in the record; on a home-only
  supply rise the real exchange rate is lower for good, so imported capital goods are dearer for good (R430's accepted family). The
  record's 0.947 is the same family at the smaller elasticity (0.54/0.83 of the gap). One row tips over tolerance: capital after the
  home-only efficiency rise, 0.953 to 0.933. The design's rule for the stock term ("the capital rows move toward their requirement") is
  met on the global arm and on the rate shock, and NOT met in its letter on the home-only arms; the rule is not re-written, the rows are
  put to the principal as family rows of R430.
- **The stock term at the data's point (0.35) restores the record's convergence speed; it does not make the stock rebuild faster.** After
  a rate rise the stock's trough is deeper (-0.43 % against -0.26 %) and the path back is the record's (-0.012 % at year 50). At 0.6 the
  stock is back by year 50 (-0.001 %) and investment overshoots after year 15. The data do not tell 0.35 from 0.6 (point 0.36, s.e.
  0.46). The row lands at the data's point, row IHK's precedent; 0.6 is disclosed as the alternative.
- **Dwelling investment after a permanent commodity rise is a two-sided path** (-0.05 % at year 2, +0.07 % at year 6, -0.07 % at year
  20; the class cell is the largest, and the class sign is a fall). With the level gap in the DWELLING companion the late fall shrinks
  to -0.05 % (R0) and -0.02 % (MCE) and the class sign is lost in both: by its pre-registered rule the level gap is REJECTED for the
  dwelling law. With the scale and stock terms alone the R0 cell changes sign by 0.001 (-0.067 against +0.068), inside the dev tier's
  launch-calibration noise (0.005): not decidable here, read again in the workspace test.
- Business investment after a rate rise is inside its comparator band in R0 and MCE with the scale and stock terms (-0.93 / -0.83; band
  from -0.67). GDP and business investment after a world-demand rise turn positive in MCE (the class sign).

**The GST wedge** (`PRGST3_wedge.txt`, `PRGST0_wedge.txt`; +1 pp held, R0): the consumer price level less the level its error correction
closes on is +0.41 / +0.65 / +0.85 / +1.00 / +1.01 % at quarters 1 / 8 / 20 / 80 / 200 in the level form, and +0.05 / +0.37 / +0.64 / +0.85 /
+0.87 % in the record. The level form passes the whole tax and the record 0.87 of it, as the algebra said. Row GST: LAND.

**Decisions.** Rows IKN (scale) and IQ (stock term, q form, 0.35): to the workspace test. Row IY (level gap): the dwelling law rejected;
the business law alone is run next (`tools/a3/a3_queue3.sh`, `INVA35ib`). The market capital-deepening variants failed to compile a
second time (Dynare folds a literal zero weight away, so the reference was still unread); the patch now keeps it read at a zero
parameter and they run in the same queue.

### Third dev-tier round (2026-11-18 01:40; `evidence/a3/a3_queue3.log`, `tierD_PRKDmdINVr0.txt`, `tierD_IGEST.txt`)

| Variant | Panel | Read |
|---|---|---|
| the government-investment law at the block-sample estimates (`IGEST`) | 1 sign, 6 move, all government-investment cells of at most 0.06 % | long run 68 PASS, 1 FAIL (the record's row). Row IGE: LAND |
| scale + q term 0.35 + the level gap in the BUSINESS companion only (`INVA35ib`) | 4 sign, 20 move | business investment per +100 bp -0.96 / -0.97 (R0 / MCE); MCE dwelling investment after the commodity rise keeps its sign; the four long-run fails are `INVA35`'s |
| market capital at the dual coefficient, alone and with the investment rows (`PRKDmd`, `PRKDmdINV`), R0 + MCE | did not finish | the forward terminal-condition classifier refuses the price host (its trend's drift is not sustained across windows: spread 0.337 against the wall 0.30). In the dev form the reference is a constant, so the no-shock path itself drifts; this is the dev form's artefact, not a read of the landing form |
| the same with the investment rows, R0 only (`PRKDmdINVr0`) | 6 sign | year-ended CPI after the efficiency, population and trend-unemployment rises changes SIGN (-0.21 to +0.21, -0.26 to +0.23, -0.29 to +0.23 pp); long run 9 FAIL: the real wage on the GLOBAL efficiency arm 1.063 (requirement 1, tolerance 0.05), on the three home-only labour arms -0.055 |
| market capital at 1 with the investment rows (`PRKDm1INV`) | 5 sign, 41 move | long run 6 FAIL: the real wage on the global efficiency arm 1.055 (record 1.044, passing); R0 consumption after an appreciation changes sign |

**Finding 6 is CLOSED BY MEASUREMENT.** The pre-registered rule: a market form goes forward only with the investment rows and only if every
real-wage row is inside 0.05 at 50 years, and no class sign is lost. Neither coefficient meets it: at 1/sigma the price target answers a
supply rise so weakly that inflation RISES after it (the same failure the whole-economy object showed at that coefficient), and the
global-arm real wage leaves tolerance; at 1 the global-arm real wage leaves tolerance. The record's term (whole-economy potential per
efficiency unit of labour, coefficient 1) stays and is disclosed as a departure from the CES dual: it carries dwellings' and mining's
capital and a coefficient of 1 where the dual gives 1.86 on market capital. `tools/a3/apply_KDM.py` (the landing form that was designed) is
kept, marked not landed, never run.

**Row IY:** the business companion only. With it MCE business investment after a rate rise is -0.97 % against -0.83 % without; the
dwelling companion keeps the demand-growth state (its class sign).

**The batch.** One combined batch, not two: rows CW, GK, IGE, CF0, LDY, XT, GST, USR, UIP, IKN, IQ and IY go to one workspace test
(`tools/a3/a3_ws_test.sh A3ALL1`: pilot, joint diff, one-tree no-shock control, row GA's control arm, R0 + MCE panel, sector / input-output /
current-account checks, forward walls host by host, R0 long-run mini on eleven arms) and, if it holds, to ONE full landing battery after
the two calibrations that follow it (row GA's loading by R435's rule; the house-price loading search).

### The combined workspace test (2026-11-18 02:36; `evidence/a3/ws_A3ALL3.log`, `evidence/a3/ws/A3ALL3_*`): THE FORWARD WALLS FAIL

Two attempts stopped on build facts, both now in the landing scripts: (1) row LDY left the employment block declaring an exogenous no
equation read (`apply_LDY.py` removes the declaration and moves the ex-2020-21 helper's first anchor); (2) the forward generator rightly
drops row UIP's reference, and the forward solver's by-name map then refused the unmatched name (`apply_UIP.py` adds it to
`pf_x_drop.m`, R370's list of legitimate drops).

Third attempt, all twelve rows (CW, GK, IGE, CF0, LDY, XT, GST, USR, UIP, IKN, IQ at 0.35, IY on the business companion):

| Leg | Result |
|---|---|
| workspace pilot | PILOT GATE ALL PASS; estimates: GST impact 0.399 (t 3.58); US rule gap coefficient 0.2108 (t 6.78); export elasticity 0.5357 (t 5.82), trend -0.4413 per 100 quarters (t -6.80), speeds 0.1853 / -0.2213 / 0.3007, US leg imposed 0 (estimate 0.145, t 1.86); public investment -0.3152 (t -3.70) and 0.0722 (t 1.89) |
| one-tree no-shock control (six switches on against off) | largest relative move 8e-4 on the exchange-rate gap near zero; GDP 2.5e-6 (row DW's control gave 9e-6) |
| row GA's control arm at the landed loading | GDP +0.104 % at year 25 (the rule: zero) |
| R0 + MCE panel against the record | 7 sign, 136 move of 403; per +100 bp business investment -0.97 / -0.99, GDP -0.234 / -0.243 |
| sector, input-output, current-account checks | PASS, PASS, PASS |
| R0 long-run mini, eleven arms | 226 PASS, 6 FAIL: non-mining capital on five home-only arms 0.92 to 0.96; the record's real-wage row on the global arm 0.0525 |
| **forward walls** | **W1 true; W2 FALSE (price host late/peak 1.43e-02, bar 1e-2, record 8.43e-03); W3e FALSE on the consumption host (slow root 0.99779, bar 0.99288, record 0.98596) beside the price host the ruling opens (0.99864; record 0.99790); witness 3.43e-03 (bar 3e-3, record 2.54e-03): NOT INVARIANT** |

The walls block. Attribution so far (`evidence/a3/diag/`, `evidence/a3/cal/`):
- R0, the rate shock to year 50 with each group switched back: the late drift of the market price level (quarters 190 to 200) is 2.2e-7
  a quarter with the batch, 1.3e-7 with the three investment rows off, and unchanged by switching the export, consumption or
  public-investment rows back. By the stock term's loading: 0.35 2.2e-7; 0.5 2.0e-7; 0.6 1.7e-7; 0.8 1.3e-7; 1.0 0.7e-7. So W2 is the
  investment rows': the stock term at the data's point deepens the capital trough without speeding the return.
- Forward walls with the three investment rows OFF (`NOINV`): W2 true (8.71e-03); every host but the opened price host passes W3e
  (consumption 0.98770); the witness is 3.05e-03 against 3e-3, on the consumption host, NOT INVARIANT by a hair. So a second, smaller
  breach belongs to the other rows; the export row is tested next (`NOINV_XTB`): in R0 it more than doubles the net-foreign-asset
  response to a permanent commodity rise (+2.6 pp of GDP at year 50 against +1.1), the slow path the witness reads.

**Forward walls by configuration** (workspace, pilot-built, launch calibration not refreshed; `evidence/a3/cal/*_pf_gates_workspace.txt`):

| Configuration | W2 price host (bar 1e-2) | W3e consumption host (bar 0.99288) | dwelling host | witness (bar 3e-3): move / peak envelope |
|---|---|---|---|---|
| record (DWF2) | 8.43e-03 | 0.98596 | 0.98913 | 2.54e-03 = 5.5e-08 / 2.164e-05 |
| base rows (CW, GK, IGE, CF0, LDY, GST, USR, UIP): `NOINV_XTB` | 8.19e-03 | 0.99096 | 0.98898 | 2.90e-03 = 5.7e-08 / 1.969e-05: INVARIANT |
| base + export row: `NOINV` | 8.71e-03 | 0.98770 | 0.98951 | 3.05e-03 = 6.65e-08 / 2.175e-05: NOT INVARIANT |
| base + export + investment rows, stock term 0.35: `A3ALL3` | 1.43e-02 FAIL | 0.99779 FAIL | 0.99047 | 3.43e-03 = 6.8e-08 / 1.982e-05: NOT INVARIANT |
| the same, stock term 0.8: `ALLK08` | 8.96e-03 | 0.96122 | 0.99273 | 3.51e-03 = 6.7e-08 / 1.902e-05: NOT INVARIANT |

Reads [stated]: at a stock-term loading of 0.8 the investment rows pass W2 and every W3e host (the dwelling host by 0.00015), and the one
wall left is the witness, the horizon-invariance check of the W3e read itself, on the consumption host. Its numerator (the move of the
late window between a 320- and a 380-quarter solve) is 5.5e-08 on the record and 5.7 to 6.8e-08 in every configuration; its denominator
(the consumption target's growth response to the commodity rise around year 25) falls by a tenth with the base rows and again with the
investment rows. A smaller mid-horizon response makes the same truncation move a larger share. The bar and the horizons are R407's and
R287's and are not touched here.

Two more configurations (04:22, 04:51):

| Configuration | W2 | consumption host | witness |
|---|---|---|---|
| base rows without the two public-spending rows (`BASE_NOGKIGE`) | 8.62e-03 | 0.98830 | 2.88e-03 = 5.7e-08 / 1.981e-05 |
| base + export + stock term 0.35 + level gap, NO scale row (`ALL_NOKN`) | 7.34e-03 | 1.00000 FAIL (the late windows' envelopes are equal: a late swing) | 3.72e-03: NOT INVARIANT |

**Findings 1, 2 and 3 (rows IY, IQ, IKN): BUILT, TESTED, BLOCKED BY THE FORWARD WALLS. NOT LANDED.** In every configuration tried the
investment rows fail a correctness wall: at the data's stock loading W2 and the consumption host; at 0.8 the witness (3.51e-03); without the
scale row the consumption host and the witness. The walls are not re-judged here. What the tests show for the principal: (a) the rows do what
the audit asked (business investment per +100 bp inside its comparator band in both regimes; capital on the global arm at 1.00); (b) at a
stock loading of 0.8 the two walls that read the MODEL (W2, the W3e host roots) hold; (c) the wall that fails is the horizon-invariance check
of the W3e read, whose numerator hardly moves (5.5e-08 to 6.8e-08) while its denominator, the consumption target's mid-horizon response,
falls as the rows make consumption settle sooner. A ruling on that check (a longer W3e horizon, or a normaliser that does not shrink when a
host settles faster) is the principal's; `tools/a3/apply_INV.py` is ready to land with it (`A3_INV_ROWS`, `A3_INV_PSI`).

**The base rows' own cost of margin** is spread (the two public-spending rows account for 0.02e-03 of it): the consumption host's root rises
from 0.986 to 0.991 and the witness from 2.54e-03 to 2.90e-03 on the workspace model. The workspace over-read the witness by 0.09e-03 at row
DW's landing (2.63e-03 against the battery's 2.54e-03), so the export row's 3.05e-03 is undecided here: it is decided by a pre-check on the
LIVE, freshly calibrated model before the battery (`tools/a3/a3_landing_chain.sh`).

**Row GA4 (R448 item 3).** The control arm (sustained +1 % of GDP of government consumption, R0, `evidence/a3/cal/`): GDP at year 25 is
+0.092 / +0.022 / -0.048 / -0.117 % at loadings 1.0 / 1.5 / 2.0 / 2.5 with the export row in (zero at 1.66) and +0.009 / -0.065 % at 1.5 /
2.0 without it (zero at 1.56). The rule's value to one decimal: 1.7 with the export row, 1.6 without (`tools/a3/apply_GA4.py`).

**Landing attempt A3F1 (05:02):** rows CW, GK, IGE, CF0, LDY, XT, GST, USR, UIP and GA4 at 1.7 applied to the live tree; the chain runs the
live pilot, the export, the recalibration, the forward-wall pre-check and, only if it holds, the full battery.

**A3F1's result (07:18): the pre-check held, the battery was killed by four probes' solver, not by the model.** [stated, `evidence/a3/landing/A3F1_chain.log`, `auspac/ledger/A3F1.done`]
The forward walls on the live, freshly calibrated joint `a541e05e58ab`: W1 true, W2 true, the witness 2.88e-03 (INVARIANT), the consumption
host 0.99095 and the dwelling host 0.98891 (bar 0.99288), the price host open by ruling. So the export row lands with the batch and the
loading of row GA4 stays at 1.7. The class table ran in all three regimes. The scoreboard then printed D1 FAIL, D5 FAIL (the growth-coherence
probe VOID) and D0 NOT MEASURED: `pf_phase0_probe`, `bgp_coherence_probe`, `lr_probe` and `calibrated_leg_sensitivity` all aborted at
quarter 2 of the no-shock launch with Dynare's default trust region (errorcode 4). These four still called the raw `simul_backward_model`;
every production caller goes through `auspac/parity/auspac_simul_bw.m` (R180), which is why the recalibration, the pre-check and the class
table solved the same launch.

**The solution exists and the solvers agree** (`tools/a3/solver_diag.m`, `evidence/a3/diag/solver_diag_A3F1.txt`, 450 variables over 12
quarters). On the live launch the default stops and solvers 9, 0 and 2 converge. Wherever the default converges (three one-change variants
of the launch: the old public-absorption loading, the export trend off, row GK off) solver 2 agrees with it to 1.3e-08 absolute or better,
and solvers 9 and 0 sit 2.9e-06 away on a level of 366. The stall is a knife-edge of the solver's scaling: any one of those three changes
removes it, and three other one-change variants (the GST terms off, row CW off, row UIP off) do not. The model has no kinked function.

**ROW SB (agent-provisional, R449).** The four probes call the production wrapper, with an optional fallback order `[2 9 0]`: the
block-recursive solver first, because `pf_phase0_probe`'s wall demands 1e-6 absolute between the backward and the perfect-foresight solve.
The wrapper's default order is unchanged for every existing caller. `pf_phase0_probe`'s forward leg is the same period-by-period solve
(`sim1_purely_backward`) and stalled at the same quarter, so it retries the same flat guess with the same fallbacks and prints the solver
that ran. Where the default converges every probe's result is the raw call's, bit for bit. No bar, tolerance or wall moved. This is a change
to gate code made after a failed result, so it is the principal's to confirm or reverse.
Pre-test on the live model (`evidence/a3/landing/A3F1FIX_*`): the growth-coherence probe WALLS PASS; phase 0 PASS with a gap of exactly
zero between the two solves (solver 2 in both); the R0 long-run mini on eleven level arms shows the record's four failing rows and no new
one (non-mining capital on the three home-only supply arms at 0.948 / 0.948 / 0.983, the real wage on the world-efficiency arm at 0.0555
against the record's 0.0542).

**Lesson for the chain:** the pre-check read the forward walls but not the R0 long-run mini, which takes a minute and would have shown the
stall before a two-hour battery. `a3_landing_chain.sh` owes that leg.

**Battery A3F2 (started 07:27)** on the unchanged joint, A3F1's pilot and calibration reused (Check RC PASS), with ROW SB.

**A3F2's result (08:59): everything the patched probes reach is measured; the forward battery aborted one probe later.** [stated, `auspac/ledger/A3F2.done`]
Phase 0 PASS, growth coherence WALLS PASS, class table PASS, sensitivity DONE, the long-run probe complete in three regimes (1106 PASS, 13
FAIL, none absent). `pf_phase2_probe` then stopped on the same quarter-2 stall: it, `pf_monetary_irf` and `pf_e2_e3` carry nine more raw
backward calls that my first grep (the four aborted probes only) did not look for. ROW SB now covers every raw backward call on the battery's
path (`grep simul_backward_model(` over `auspac/parity`, `auspac/gates`, `auspac/model`, `auspac/scenario` and the battery's probes returns
only the two retired parity scripts and three probes no battery runs). Battery A3F3 started 09:05 on the same joint.

**D0 on A3F2 (the long-run rows are valid; the joint is A3F3's):** one new failing row, nine healed, three tipped slow-mode siblings disclosed
by the scoreboard's own rule. The new row is business investment in HY on the home-only efficiency arm: 1.0510 at Q200 against a required
1 with tolerance 0.05, so 0.001 outside; the record read 1.0435. The same row reads 1.0426 in R0 and 1.0370 in MCE (record 1.0387 and
1.0243). Non-mining capital on that arm is below 1 and still rising in every regime (HY 0.952 at Q160, 0.965 at Q200; record 0.946 and
0.959), so the flow sits above its long-run value while the stock catches up: the flow side of the home-only capital family accepted under
R430. [inferred: the mechanism is read from the stock and flow rows together, not from a strip of the batch's rows.] A Q400 read in R0 is
owed after the battery.

**A3F3's result (09:00 to 11:32): the whole battery ran; ONE kill, D0, on one new long-run row.** [stated, `auspac/ledger/A3F3.done`,
`evidence/a3/landing/A3F3_chain.log`, `A3F3_pf_gates.txt`, `A3F3_lr_report.txt`, `A3F3_class_table.txt`]
- Stamps: every battery report is the battery's (forward leg 09:00 to 10:25, class table 10:55, long-run probe 11:27, sensitivity 11:32);
  the block and pilot reports are A3F1's by design (pilot reused, joint unchanged). STALE lines 0. Fallback lines in the logs: 13 with
  the block-recursive solver (ROW SB's order), 2 with the whole-system solver (the production wrapper's default order, as before the row).
- D1 PASS (terminal fixed point 1.2e-14). D5 PASS; the walls report read line by line: W1 true (2.8e-13 against 1e-8); W2 true (the price
  expectation 8.59e-03 against 1e-2, consumption's 1.77e-03); W3a to W3c true; W3e false on the price host only (0.99619 / 0.99818), the
  consumption host 0.95251 / 0.99095, the dwelling host 0.96130 / 0.98891, the two business-investment hosts and market hours pass;
  witness 2.88e-03 against 3e-3, INVARIANT; the planted negative control fires. The same numbers as the 06:23 pre-check.
- D3 PASS (14 standing, 4 regained: GDP after world demand in HY, unemployment after world demand in R0 and HY, MCE dwellings after
  the cost push). D4 PASS. D2' NOT MET (commodity-rise consumption +0.9099 / +0.8055 / +0.8664; R442's accepted cell). INSIDE the
  comparator bands 19 / 21 / 20 of 40 (16 / 20 / 18 on DWF2); no cell beyond twice its band edge (one cleared).
- Against the record's class table: 11 sign and 154 move cells of 624 (43 of the moves on the world-demand arm). The sign changes: GDP
  after world demand in MCE and HY and unemployment in R0 and HY (to the class sign); exports after a term-premium shock in all three
  (-0.02 to +0.02 %); government investment after the consumption shock in MCE (0.02 to -0.01 %); and **MCE year-ended CPI after the
  home efficiency rise: +0.132 pp at quarter 13, where the record's largest move was -0.169 pp** (R0 -0.175, HY -0.172, both still
  falls). The scoreboard reads it as a lead-lobe row (the early fall, -0.05 pp, keeps the class sign) and prints "adjudication owed".
  **This was written wrongly in my first note (as an early positive lobe); the early lobe is the fall and the later, larger move is a
  RISE.** A supply rise that raises inflation is the symptom that rejected finding 6's variants in the dev tier, so it is attributed
  before the landing is adjudicated (`evidence/a3/landing/A3F3_cpi_sweep.log`).
- D0: 1,106 pass, 13 fail, none absent. ONE NEW ROW, the kill: `LR2/eps_eff_bar/HY/AU_IB` +1.0510 against +1 (tolerance 0.05). Nine
  pinned rows healed; three R96-family rows tipped and are disclosed by the scoreboard's own rule.
- Guard sweep inside the battery: 32 PASS, 12 non-PASS, the stale set a landing owes (worked through below).

**The new long-run row: read to 100 years and stripped (R0).** [stated, `evidence/a3/landing/A3F3_q400_R0_report.txt`, `A3F3_strip_*`]
My earlier reading ("the flow sits above 1 while the stock catches up") was WRONG as a statement about the long run. In R0 at 100 years
business investment on the home-only efficiency arm reads +1.0458 and has settled (+1.0455 ten years earlier), with non-mining capital at
+0.967 and settled: the row's long-run value is about 1.046, inside tolerance by 0.004 in R0, not a transitional overshoot. It is a
composition row of R430's home-only family (non-mining capital below 1, total business investment above 1). All 118 R0 rows on the five
supply arms pass at 100 years, the global-arm real wage included (+0.0489).

Strips in R0 at 50 years (the dev tier, one change at a time against the null variant, same stale launch calibration; null +1.0421
against the battery's +1.0426):

| Variant | Business investment, home-only efficiency arm | Non-mining capital |
|---|---|---|
| null | +1.0421 | +0.9544 |
| export competitiveness elasticity at the record's value | **+1.0363** | +0.9516 |
| export speeds at the record's values | +1.0422 | +0.9542 |
| public-absorption loading at the record's value | +1.0422 | +0.9549 |
| consumption's trend-step netting off | +1.0425 | +0.9549 |
| public-capital link back on | +1.0422 | +0.9550 |

The move is the export target's estimated elasticity (row XT) and nothing else [stated for R0; inferred for HY, where the probe takes
no parameter override]. Mechanism [inferred, not decomposed]: with exports less price-elastic a home-only supply rise is absorbed more
at home, by investment. The elasticity
is an estimate with a Newey-West t of 5.8, so it is not set back to pass a row.

**The MCE consumer-price sign row: attributed and read on its path; it is a change of which lobe is larger, not a new response.** [stated,
`evidence/a3/landing/A3F3_cpi_sweep.log` (ten one-change variants, R0 and MCE) and `A3F3_cpi_paths.txt` (four variants, paths)]
Year-ended CPI after the home efficiency rise has TWO lobes in every variant and in both regimes: a fall through the first year and a
rise in years 3 to 4, as demand catches up with the higher potential while the policy rate is still below its starting point.

| Variant (dev tier, MCE) | Fall (largest, quarter) | Rise at quarter 12 / 16 | Largest move |
|---|---|---|---|
| the landed model | -0.121 at Q4 (the path is printed on a quarter grid; Q5 is not on it) | +0.126 / +0.119 | **+0.132 at Q13** |
| public-absorption loading at its earlier value | -0.129 at Q5 | +0.120 / +0.114 | -0.129 at Q5 |
| consumption's trend-step netting off (row CW) | -0.162 at Q5 | +0.127 / +0.131 | -0.162 at Q5 |
| both | -0.166 at Q5 | +0.122 / +0.126 | -0.166 at Q5 |
| the record DWF2 (class table) | -0.170 at Q5 | not printed | -0.170 at Q5 |

The rise was already about +0.12 to +0.13 pp before the batch (the "both" variant is the closest to the record: its fall is the record's
to 0.004) [the record's own later lobe is inferred from that variant; its class table prints the largest move only]. What changed is the
FALL: row CW removes the one-quarter consumption dip that the trend step used to cause (MCE consumption at quarter 2 +0.23 % against
+0.04 % without the row; unemployment peak +0.21 pp against +0.25), so the early disinflation is 0.04 pp smaller, and the loading at 1.7
takes another 0.005 to 0.008. The two lobes are now of nearly equal size and the largest-move statistic tips to the later one. R0 has the
same two lobes (-0.175 at Q4, +0.148 at Q16) and keeps the fall as its largest move by 0.03. None of the other eight variants moves the
cell (export elasticity and speeds, row GK, row UIP, the two consumption legs, the US rule coefficient, the public-investment speeds).
The scoreboard's "lead lobe -0.0496" is the quarter-2 value of the same fall.

**Adjudication (R450, agent-recommended and PROVISIONAL).** The row is not a kill by the scoreboard's own rule and is not finding 6's
failure: there the price target answered a supply rise so weakly that inflation rose from the start (-0.21 to +0.21 pp, R0); here the
first-year response is a fall of the class sign in all three regimes and the later rise pre-dates the batch. Row CW is the audit's
finding 7 and row GA4 the principal's item 3 of R448, so neither is taken out to move a peak statistic. The batch stays as battery A3F3
measured it; the cell is disclosed with both lobes. **A property to put to the principal on its own, not from this batch:** in R0 and
MCE alike inflation is 0.12 to 0.15 pp above its starting rate in years 3 to 4 after a permanent home efficiency rise.

**D0 resolved by a pin (R451, agent-recommended and PROVISIONAL; precedent R447).** `python3 auspac/aux/check_lr_neutrality.py --repin`
on the battery's report (the pin before it saved as `evidence/a3/landing/A3F3_lr_pin_before.txt`): 13 open rows of 1,119 (18 before);
the new row carries its owner (R430's family, row XT's estimated elasticity, the R0 read at 100 years); the three tipped slow-mode
siblings are pinned by the scoreboard's own rule. No tolerance moved. The scoreboard re-run reads NO KILL, D0 OPEN
(`evidence/a3/landing/A3F3_scoreboard_after_pin.txt`). The three-regime pin is not re-pinned (the model is provisional, as at DWF2).

**R448 item 2, the house-price law's rate loading, searched on the landed model.** [stated, `tools/a3/a3_phr_live.sh`,
`evidence/a3/cal/PHR_live_0.20_pf_gates_workspace.txt`; the live joint copied into the workspace, the loading set, the forward walls
alone; the launch calibration is the landed model's, not re-run for the changed loading]

| Loading | W1, W2 | Consumption host (bar 0.99288) | Dwelling host | Witness (bar 3e-3) |
|---|---|---|---|---|
| -0.136 (landed; battery A3F3) | true, true (price expectation 8.59e-03) | 0.99095 | 0.98891 | 2.88e-03 |
| -0.20 | true, true (8.12e-03) | 0.99191 | 0.98603 | 2.99e-03, INVARIANT by 0.3 % of the bar |

A straight line through the two reads puts the witness on its bar at about -0.206 and the consumption host on its bar at about -0.26
[inferred]. The largest loading the walls admit is about -0.20; the wall that binds is the witness, the one that blocks findings 1 to 3.
Not landed: no margin, and a recalibration alone could move a read that sits 0.3 % under its bar. For the principal with the witness.

**Landing paperwork (13:53 onwards):** disclosure line 82 (built from `specs/a3/DRAFT_disclosure_82.txt`, which keeps the first
draft's two wrong sentences and is SUPERSEDED by the line in `auspac/scenario/DISCLOSURES.txt`), register §1.-1185, rulings R449 to
R451, the landing tail. Time line in `LOG.md`.

**Row SB after the landing: the comparator probe.** [stated, `research/comparators/comparator_overlays_2026-09-29/batch_logs/glance_r0.log`]
The At a Glance page's R0 batch stopped on the same quarter-2 stall on the record (`comparator_arms_probe.m` line 101). It is a
reporting tool with no pass or fail; its four raw calls now go through the wrapper with the block-recursive solver first, and the batch
completed with 0 failed rows (the fallback ran on 38 calls: on this launch the default stops on every arm). Row SB now covers twenty-one
calls. The programme's copy `tools/comparator_arms_probe_x.m` is unchanged (it ran in the workspace on a stale calibration, where the
default converges). Not changed and likely to stop the same way on this record: `vintage_smoke.m`, `forecast_mode_smoke.m`,
`shock_battery.m`, the exhibit probes.

## The principal's four decisions on the close-out report (2026-11-18, about 16:15) and RULING R452

The principal, on the four items put with the report: "1) change the witness wall to be less strict; 2) ok, implement what you
recommedn, 3) implement you recommendartion, 4) push and commit." Read as: (1) RULING R452, the W3E-R horizon-invariance witness is
loosened; the design is left to me. (2) R449 (row SB, the solver fix) is CONFIRMED. (3) R450 (the landing) and R451 (the long-run pin)
are CONFIRMED. (4) One commit and push is authorised; the evidence logs go in, as the fourteen forward-wall logs already tracked do.

**R452, the design, written before the gate is re-run.** [stated: `auspac/gates/pf_gates_auspac.m`, `tools/a3/apply_R452.py`]
The witness's statistic (v2: the largest move of any host's target-growth envelope between the T* and T*+60 solves, over that host's
peak envelope) was compared with a fixed 3e-3 (R407, taken on the FWVL1 record so that the planted terminal defect, which read
9.64e-03 there, stays above the bar). The new bar is HALF THE LARGER PLANTED WEDGE'S OWN READING IN THE SAME RUN, capped at R109's
original 1 %. The plant's own floor (at least 3e-3) is unchanged.

Why this form and not a larger fixed number. The witness and the plants are the same statistic over the same normaliser, so the ratio
of the two does not depend on that normaliser; the fixed bar did. Across the eight forward-wall runs of this programme the plant read
9.06e-03 to 1.44e-02 and the witness 2.88e-03 to 3.72e-03: the witness was 0.23 to 0.33 of the plant in every one, and it was LOWER
relative to the plant with the investment rows (0.24 at the stock term 0.8) than on the record (0.32). So the fixed bar was failing
configurations whose horizon dependence, measured against a known defect, is no worse than the record's. Under the new rule the bar is
4.5e-03 on the record; it tightens when the plant is weak (1.5e-03 at the plant's floor) and can never pass 1 %.

These readings were known when the rule was chosen (the ruling asks for a looser wall after them); the rule is fixed here before any
further run and is not to be adjusted on what the investment rows then read.

**Prediction for the record (forward walls alone, live tree, joint a541e05e58ab):** witness 2.88e-03 against a bar of 4.53e-03,
INVARIANT; the planted control FIRES (9.06e-03 at least 3e-3); every other number in the report equal to battery A3F3's.

**R452, the result (17:44 to 17:58; `evidence/a3/landing/R452_pf_gates_live.txt`).** [stated] As predicted: against battery A3F3's
report only the run stamp and the two bar texts differ, no number. Witness 2.88e-03 against the bar 4.53e-03, INVARIANT; plants
9.06e-03 / 1.26e-03 FIRE; W1, W2 true; W3e false on the price host only. A first attempt aborted on my syntax error in the report line
after an hour of setup (lesson: `checkcode` a gate file before running it; done before the re-run). A battery is owed on the gate
file (R97); the next landing battery pays it.

**Row SB, confirmed (R452), extended to the two operator smoke tests.** `vintage_smoke.m` (two calls) and `forecast_mode_smoke.m`
(one) now call the wrapper; both PASS and the fallback ran in both, so both would have stopped on the raw call. Twenty-four calls in all.

## Next under R448 and R452: findings 1 to 3 and the house-price loading under the new witness

Fixed before any run, from what the eight earlier wall runs showed. The W2 and W3e host walls are NOT loosened. At the stock term's data
point (0.35) W2 failed on the price host (1.43e-02 against 1e-2) and W3e on the consumption host (0.99779), so that value stays
blocked. At 0.8 (inside one standard error of the unidentified point 0.36, s.e. 0.46; CALIBRATED, disclosed) W1, W2 and every W3e host
held and only the witness failed (3.51e-03; under the new rule the bar in that run was 7.2e-03). The landing form is therefore rows IY,
IQ and IKN with the stock term at 0.8, on the landed model. The house-price loading is tested after it, on the same joint, at -0.20
and at the largest value below -0.26 that every host admits; it lands only with every wall held and at least the record's margin on
the consumption host kept positive. A wall that fails stops the row; nothing is tuned to pass.

**Amendment to the paragraph above, written before any run of this step (18:10).** The two existing reads bracket a narrow window for
the stock term: W2's price-host reading falls with the loading (1.43e-02 at 0.35, 8.96e-03 at 0.8; on a straight line it meets its bar
at about 0.71) and the dwelling host's slow root rises with it (0.99047 at 0.35, 0.99273 at 0.8 against 0.99288; meets its bar at about
0.83). At 0.8 the dwelling host passes by 0.00015, which a recalibration alone could reverse. The stock term is CALIBRATED (not
identified), so its value is taken inside that window by this rule, fixed now: the workspace candidate (the landed model with rows IKN,
IQ and IY, the public-absorption loading as landed) is read at 0.75 and at 0.80; the value landed is the one whose SMALLEST relative
margin over W2's price host (against 1e-2), the consumption host and the dwelling host (each as 1 - root against 1 - 0.99288) is the
larger; if neither passes W1, W2, every W3e host but the opened price host and the witness under R452, the rows stay out. Both values are
within one standard error of the data's point (0.36, s.e. 0.46). Disclosed with the landing as a wall-constrained calibration.
Then, on the chosen candidate: row GA's control at loadings around 1.7 (R435's rule to one decimal), and the house-price loading.

### The candidate in the workspace: the landed model with rows IKN, IQ and IY, stock term 0.80 (`evidence/a3/ws_INV80.log`, `evidence/a3/ws/INV80_*`; 18:03 to 19:00)

[stated; workspace, pilot-built, the launch calibration is the landed model's (one STALE line in the walls log, by construction)]

| Leg | Result |
|---|---|
| workspace pilot | PILOT GATE ALL PASS; every estimate of the landed batch reproduced; joint diff 19 lines |
| one-tree no-shock control (the three switches on against off) | GDP 6.8e-06, consumption 4.6e-06; the largest relative moves are on gaps near zero (exchange-rate gap 1.1e-02, unemployment gap 3.0e-03) |
| row GA's control at the landed loading 1.7 | GDP +0.015 % at year 25 (the rule: zero) |
| R0 + MCE panel against the record | 9 sign, 106 move of 403. Per +100 bp business investment -1.33 / -1.23 % (record -0.65 / -0.60; band -3.3 to -0.67: INSIDE), GDP -0.268 / -0.267 % (record -0.208 / -0.209; band -0.68 to -0.147), consumption -0.221 / -0.239 %, CPI -0.139 / -0.157 pp, unemployment +0.080 / +0.154 pp. After world demand R0 GDP is positive (+0.038, the class sign) and MCE business investment positive (+0.035, the class sign). R0 business investment after government spending: the later fall (-0.78 % at Q20) is now larger than the early rise (+0.77 % at Q3 on the record); the class row is SPLIT (biphasic), not a sign row |
| sector, input-output checks | PASS, PASS |
| **forward walls** | W1 true; W2 true (price expectation 8.76e-03, consumption's 1.77e-03); W3e: consumption host 0.95092 / 0.96198, dwelling host 0.95954 / 0.99239, non-mining business investment 0.98709, mining 0.95423, market hours 0.97511, all PASS; the opened price host 0.99906; witness 3.43e-03 against the bar 6.02e-03 (plants 1.20e-02 / 2.30e-03 FIRE): INVARIANT |
| R0 long-run mini, eleven arms | 221 PASS, 11 FAIL lines. Non-mining capital on the five home-only supply arms 0.914 to 0.948 (record 0.948 to 0.983; two of them, the efficiency and hours arms, pass on the record); the record's real-wage row on the global arm 0.0545; after government spending business investment -0.011 against tolerance 0.01 and net foreign assets +0.057, both still moving |

Smallest relative wall margin at 0.80: the dwelling host, 6.9 % (1 - 0.99239 against 1 - 0.99288); W2's price host 12.4 %.

**A cost read before the landing: the home-only capital rows get DEEPER, not shallower.** With the rows non-mining capital after a home-only
supply rise sits at 0.91 to 0.93 at 50 years in R0, against 0.95 on the record, and two more R0 rows leave tolerance. On the GLOBAL
efficiency arm capital passes. Whether 0.91 is settled or a slow approach is read at 100 years next (`evidence/a3/cal/INV80_q400_R0_*`),
before any mechanism is written.

**The 100-year read, the control and the walls at 0.75 (19:03 to 19:56; `evidence/a3/inv_cal_queue.log`, `evidence/a3/cal/INV80_q400_R0_report.txt`, `INV75_pf_gates_workspace.txt`).** [stated, workspace]
- The home-only capital rows SETTLE; they do not drift. Non-mining capital after the home-only efficiency rise reads 0.9259 at 50
  years, 0.9311 at 90 and 0.9318 at 100 (the record at 100 years: 0.967); after the population and participation rises 0.927, after
  the hours rise 0.932; total business investment on those arms 1.015 to 1.017 (the record's pinned HY row's R0 sibling read 1.046).
  After government spending business investment and net foreign assets are back inside tolerance by year 90 (transients). On the
  GLOBAL efficiency arm capital is 1.014 and the real wage 0.038 at 100 years. So the rows deepen R430's home-only composition effect
  by about 0.035: with a stock term the capital stock answers the user cost, and a home-only supply rise leaves a permanently weaker
  real exchange rate [the mechanism is inferred, not decomposed]. These rows will fail D0 at 50 years and are R430's family.
- Row GA's control on the candidate: GDP at year 25 +0.042 / +0.015 / -0.024 % at loadings 1.5 / 1.7 / 2.0: zero at 1.82. The rule's
  value to one decimal is 1.8.
- Walls at the stock term 0.75: W1 true; W2 true (price expectation 9.28e-03); consumption host 0.96396; dwelling host 0.99214;
  witness 3.41e-03 against 5.95e-03, INVARIANT. Smallest relative margin 7.2 % (W2) against 6.9 % at 0.80 (the dwelling host).
  **By the rule fixed above the stock term is 0.75.**

**The house-price loading on the candidate: the plan amended before any run of it (20:00).** The earlier paragraph took the consumption
host as the binding wall (its bar is reached near -0.26 on the landed model). On the candidate that host reads 0.964 and no longer
binds; the dwelling host and W2 both GAIN margin from a larger house-price loading (the landed model at -0.20: dwelling host 0.98891 to
0.98603, W2 8.59e-03 to 8.12e-03). The principal's own choice is on record: R446, "take -0.47", refused then only by the consumption
host. So the candidate is read ONCE with the loading at -0.47 (with the stock term 0.75 and the absorption loading 1.8): if W1, W2, every
W3e host but the opened price host and the witness hold, -0.47 lands with the batch; if any fails, -0.30 is read the same way, then
-0.20; the largest that holds lands; if none, the loading stays as landed. Also read on that candidate before the live chain: the R0 and
MCE panel against the record, the R0 long-run mini on eleven arms, and row GA's control at 1.7, 1.8 and 2.0.

**The full candidate in the workspace: stock term 0.75, absorption loading 1.8, house-price loading -0.47 (`tools/a3/a3_cand.sh`; `evidence/a3/cand47.log`, `evidence/a3/cal/CAND47_*`; 19:57 to 20:49).** [stated; workspace, the launch calibration is the landed model's]

| Leg | Result |
|---|---|
| forward walls | W1 true; W2 true (price expectation 6.92e-03, consumption's 1.52e-03); W3e: consumption host 0.96031 / 0.95881, dwelling host 0.97726 / 0.97582, non-mining business investment 0.98707, mining 0.95529, market hours 0.97393, all PASS; the opened price host 0.99917; witness 3.47e-03 against the bar 6.37e-03 (plants 1.27e-02 / 2.29e-03 FIRE): INVARIANT |
| R0 + MCE panel against the record | 14 sign, 128 move of 403 |
| per +100 bp (R0 / MCE; record in brackets) | GDP -0.300 / -0.303 % (-0.208 / -0.209); consumption -0.289 / -0.297 % (-0.194 / -0.210); business investment -1.31 / -1.21 % (-0.65 / -0.60; band from -0.67: INSIDE); dwellings -0.99 / -0.95 % (-0.50 / -0.44; band -2.5 to -0.64: INSIDE); year-ended CPI -0.153 / -0.174 pp (-0.119 / -0.136); unemployment +0.089 / +0.172 pp; imports -0.47 / -0.45 % |
| other cells | permanent commodity rise: consumption +0.895 / +0.757 % (record +0.910 / +0.813; the plausibility bar 0.72 still not met). World demand: R0 GDP +0.038 (the class sign, regained), MCE business investment +0.035 (the class sign). Term premium: business investment -1.69 / -1.45 % (record -0.60 / -0.70; the comparators -0.47 to -0.86 per pp: a sign-only row, now two to three times their size) and GDP -0.21 / -0.17 % |
| sign changes to read | MCE dwellings after a cost push +0.46 % at Q5 (record -0.16 at Q16; the class sign AGREE-, regained at IHKL1, is lost again in MCE; R0 keeps it, -0.25): the larger house-price loading answers the fall in the expected real rate, as the -0.52 test showed before R446. Dwellings after the consumption and government-spending shocks end lower (-0.35 to -0.48 % at Q16 to Q19 against the early +0.22 to +0.30). R0 business investment after government spending: the later fall is the larger lobe (a SPLIT row) |
| R0 long-run mini, eleven arms | the same seven failing rows as at 0.80 without the house-price change: non-mining capital on the five home-only arms 0.914 to 0.949, the record's real-wage row on the global arm 0.0524, business investment after government spending -0.0105 against 0.01 and moving |
| row GA's control | GDP at year 25 +0.009 / -0.004 / -0.030 % at 1.7 / 1.8 / 2.0: zero at 1.77; one decimal: 1.8 |

Every wall the plan names holds, so the batch for the live tree is: rows IKN, IQ (0.75) and IY; row GA5 (1.8); row PHR (-0.47, R446).
What the battery is expected to print [predictions, written before it]: D0 KILL on new long-run rows of R430's home-only family
(non-mining capital on the efficiency and hours arms at least, in R0; MCE and HY siblings likely) and possibly the government-spending
business-investment row; D3 one class sign lost again (MCE dwellings after a cost push); D2' NOT MET, nearer its bar; the forward walls
as above within the workspace's usual 3 % of over-read.

## Battery A3F4: the investment batch on the live tree (2026-11-18 20:51 to 2026-11-19 00:26)

<!-- model-sha1: 78f8eede4933cb42e362f067d3f4b17c3f9f7566 | repo-head: 4245f50 | flags:  | written: 2026-11-19 -->

[stated unless marked] Chain `tools/a3/a3_landing_chain.sh A3F4` (`evidence/a3/landing/A3F4_chain.log`): pilot PASS, Check RC PASS,
forward-wall pre-check holds, R0 mini, full battery, 0 STALE lines. Register §1.-1187 carries the record; this section keeps the
prediction check and the reads behind ruling R453.

**Predictions against the battery.**

| Prediction (written before the chain) | Battery | |
|---|---|---|
| forward walls as in the workspace, within about 3 % | W2 6.96e-03 (workspace 6.92e-03); dwelling host 0.97711 (0.97726); witness 3.36e-03 against 6.32e-03 (3.47e-03 against 6.37e-03); the consumption host's second window 0.97509 (0.95881) | met; the consumption host's later window moved more than 3 % and still passes by a wide margin |
| D0 KILL on home-only non-mining capital rows in R0, MCE and HY siblings likely | ten new rows, all three regimes | met |
| possibly business investment after government spending | R0 and HY rows, pinned by the scoreboard's R96 rule | met |
| nothing else at D0 | 22 temporary-shock rows and 3 rows on the global efficiency arm | **missed** |
| D3: the MCE dwelling sign after a cost push lost again | lost, a ratcheted row, D3 PASS | met |
| D2' not met, nearer its bar | +0.889 / +0.750 / +0.817 (0.910 / 0.806 / 0.866) | met |
| R0 GDP after world demand positive (the workspace panel) | the later fall is still the largest move, -0.025 % at Q200 | **missed** |

Why the D0 miss: the workspace long-run mini ran eleven arms in R0 only. The unpredicted rows sit on arms it did not run (consumption,
cost push, term premium, temporary trend unemployment, the anchor) or in the forward regimes. The lesson is the one already in memory
for household-income rows: a row that changes a stock's dynamics needs every long-run arm read before the battery, and the forward
regimes cannot be read cheaply, so the prediction should have said "R0 arms read: eleven of eighteen; forward rows unknown".

**The reads behind R453** (`evidence/a3/landing/`): `A3F4_lr_report.txt` against `A3F3_lr_report.txt`; `A3F4_q400_R0_report.txt`
(R0, all eighteen arms, 400 quarters); `A3F4_strip_{NULL,INV,PHR,GA,IKN,IQ,IY}_lr.txt` (R0, Q200, the dev tier on the live record,
`tools/a3/a3_strips.sh`). The null control reproduces the battery's R0 rows to four decimals and the class table exactly.

R0 rows at Q200 (F fail, M moving through tolerance, c converging):

| Row | A3F3 | A3F4 | investment rows off | house-price loading back | scale row off | stock term off | Q400 |
|---|---|---|---|---|---|---|---|
| population / non-mining capital (req 1, tol 0.05) | 0.9477 F | 0.9143 F | 0.9473 | 0.9145 | 0.9280 | 0.9037 c | 0.9273 |
| efficiency / non-mining capital | 0.9548 | 0.9266 F | 0.9541 | 0.9266 | 0.9377 | 0.9038 c | 0.9339 |
| hours / non-mining capital | 0.9541 | 0.9201 F | 0.9533 | 0.9201 | 0.9324 | 0.9081 c | 0.9337 |
| trend unemployment / non-mining capital (req 1.038) | 0.9831 F | 0.9488 F | 0.9827 | 0.9488 | 0.9632 | 0.9366 c | 0.9640 |
| global efficiency / real wage (req 0, tol 0.05) | 0.0555 F | 0.0560 F | 0.0499 | 0.0545 | 0.0523 | 0.0482 | 0.0473 |
| government spending / business investment (tol 0.01) | -0.0055 | -0.0105 F | -0.0053 | -0.0111 | -0.0086 M | -0.0033 | +0.0001 |
| cost push / non-mining capital | -0.0011 | -0.0104 F | -0.0012 | -0.0105 | -0.0089 | +0.0005 | -0.0002 |
| +100 bp / non-mining capital | -0.0117 c | +0.0014 M | -0.0113 c | +0.0012 M | +0.0032 | -0.0419 c | -0.0004 |
| government spending / dwellings | -0.0028 | -0.0016 M | -0.0006 M | -0.0033 | -0.0016 M | -0.0003 M | -0.0001 |
| exchange rate / dwellings | +0.0007 | -0.0022 M | -0.0027 M | +0.0010 | -0.0022 M | -0.0029 M | +0.0000 |

Reading: the three investment rows off return A3F3's rows; the stock term owns the temporary-shock capital and investment rows (and
without it the scale row alone leaves capital slower than on A3F3); the scale row and the stock term together own the home-only rows;
the house-price loading owns both dwelling rows (each passes with the loading back and still moves with the investment rows off); rows IY and GA5 own
none (their strips equal the null to 0.001 on every row above but the global real wage, 0.0520 and 0.0523).

**What was not read.** The 25 MCE and HY rows at 400 quarters and any forward strip. The mechanism of the deeper home-only shortfall
(user cost through a weaker real exchange rate) is inferred from the form of the stock term, not decomposed.

**For the principal (R453 is provisional).** Confirm the pin, or reverse: the three switches of the investment rows return the record's
long-run rows and put the rate responses back outside their bands. A middle course exists and is NOT tested: the house-price loading and
row GA5 without the investment rows (the earlier model refused the loading at its W3e consumption host, so it would need the walls
re-read).

## ROW DW2: the MCE dwelling real rates are ex-ante (R454 item 2, 2026-11-19)

**Defect** (register §1.-1188, read 3): full MCE's two dwelling real rates (the house-price law and the user-cost trend) read the current quarter's
realised inflation as the inflation expected the quarter before (`build_joint_mce.m`, R370). True in every quarter but the one a surprise lands in.

**Row** (`tools/a3/apply_DW2.py`; MCE only, R0 and HY untouched): one MCE-only state, the expectation formed in quarter t of next quarter's
inflation gap (the lead of the inflation gap); the two laws read its lag. Its initial column is the launch quarter's realised gap, the value R0's
law reads in quarter 1 on its no-shock path (`pf_solve_auspac.m`). After the shock quarter the form is the old one exactly.

**Predictions, written before the workspace test** (`tools/a3/dw2_ws_test.sh`, evidence `evidence/a3/dw2/`):
1. R0: no cell of the dev panel moves (the row does not touch the backward joint).
2. MCE, cost push: dwellings' early rise falls from +0.46 % to about +0.2 % (partial calculation +0.217 %, other paths held) and the later fall
   (about -0.47 %) is the largest move: the class sign is regained. House prices' early rise about halves.
3. MCE, +100 bp: dwellings within 0.03 of the record's (inflation's shock-quarter move is -0.035 pp a year).
4. MCE, believed trend inflation: the inflation gap falls a full point in the shock quarter (the belief rises, prices do not), so this arm's
   dwelling and house-price cells can move visibly; direction: less of a fall in house prices early.
5. Other MCE arms move only where quarter-1 inflation moves (the exchange rate, the commodity arms): small.
6. Forward walls: W1 and W2 hold; W3e's dwelling and consumption hosts within 0.005 of the record's rho; the witness INVARIANT. KILL: a wall that
   held on the record fails; or R0 moves; or the MCE no-shock path does not solve.
**Not predicted / not seen by this test:** HY (not built here; the generator's hybrid mode does not enter the edited block); the 2T ramp and the
class table's own MCE horizon (the dev panel solves 100 quarters with no ramp); the scenario tool's surprise steps.
