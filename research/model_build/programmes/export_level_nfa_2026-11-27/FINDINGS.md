<!-- model-sha1: 662c5b76bc38205a37187ff101d0d02d4f2f1196 | repo-head: ba23de4 | flags:  | written: 2026-11-27 -->
# Programme XN findings: the exports level and an FRB/US-style NFA term (2026-11-27, register §1.-1213)

Reads only, no model change. R0 in the dev workspace (`~/AUSPAC_devws`, rsync of the live tree), joint 662c5b76bc38. Runs (each judged by
`XN SOLVE: DONE`): `evidence/XE1.txt` (T = 400, the export parts), `evidence/XE2.txt` (T = 1000, the world-demand leg off),
`evidence/XB1.txt` (T = 1000, the FRB/US variants, **VOID for the closure variants**: see B.0), `evidence/XB2.txt` (T = 1000, the
FRB/US variants on gap-form references and the no-closure control). Tools `tools/xn_run.sh`, `tools/xn_solve.m`, `tools/xn_nfx_patch.py`.
Questions as fixed in `DESIGN.md`.

## A. Why exports end at +1.05 to +1.06 % after +1 % world efficiency

**Q-A1, which part.** Not one part. At Q200 (XE1): non-resource exports +1.058, resource exports +1.068, farm exports +1.000 (shares of the
level about 46 / 48 / 5 %). [stated]

**The mechanism: a 0.1 % real depreciation.** The real exchange rate ends +0.107 % at Q200 (+0.094 at Q1000). The excess is 0.06 points on
a 1 % move, so the earlier claim that price competitiveness "cannot add it" was WRONG (it read 0.06 points as 6 %); withdrawn.
- Non-resource: the target moves 1.00 (world demand) + 0.536 x 0.0011 (the import-price competitiveness gap) = +0.0106, the whole excess. [stated]
- Resource: the depreciation raises the AUD commodity price, so mining cash flow (0.5) and investment (1.99 per unit) rise; mining capital
  ends +1.11 % and mining output +1.059 % (0.49 on efficiency + 0.51 on capital). Domestic use of mining output +1.015 %. [stated]

**Why the real exchange rate depreciates under a GLOBAL shock** (XE2, XB2):
- The FEER leg loads world demand NET of home efficiency (`AU_FEER_L`: world demand less `AU_ELS_L`); it is neutral (efficiency alone
  +0.589, world demand alone -0.589). [stated]
- Row UF's world-demand leg (`au_wd_theta` 0.1003 x `AU_FEERW_L`, R479) loads world demand ALONE; on the joint arm it is the whole +0.100
  of the equilibrium rate. [stated]
- With that leg off (XE2) the joint arm still ends +0.05 % depreciated (the leaky integral, `AU_SEI_L` +0.046), exports +1.027 %, and the
  unemployment gap +0.0016 pp at Q1000. [stated]
- With every leg and the integral off (XB2 "no closure", the real exchange rate 0.012 % at Q1000): exports +1.006, business investment 0.981,
  imports 0.988, GDP 0.996, household consumption 1.006, government 0.996; the unemployment gap +0.0034 pp (slack). [stated]

**Q-A2/A5, the root.** At an unchanged real exchange rate the global shock leaves domestic demand short, chiefly business investment
(0.98 of 1 %), a slack of 0.003 pp. The closure answers it with a 0.09 % depreciation: row EM's integral did so exactly (EML2 +0.103), row
UF's leak plus its world-demand leg keep about the same level. Exports carry the result with leverage (export share times the price
elasticity and the mining cash-flow channel). That the investment shortfall is R430's home-only investment composition (non-mining capital
0.925 after home efficiency, accepted) is [inferred], not stripped. **The model's own internal balance asks for the depreciation; the
world-demand leg's gross form is a second, separable non-neutrality.**

**Q-A3, row EM.** ABL1 +0.012 % real exchange rate with a +0.004 pp unclosed gap; EML2 +0.103 with the gap closed: row EM's integral
enforced internal balance and so revealed the depreciation [inferred from the records' long-run rows]. **Q-A4:** a level: +1.0598 at Q200,
+1.0506 at Q400, +1.0493 at Q1000 (inside the 0.05 tolerance from about Q400).

**Sensitivity.** The long-run unemployment gap moves about 0.035 pp per 1 % of the real exchange rate on this arm, so a leg calibrated on the
Q1000 unemployment gap (R479) pins the rate weakly: the world-demand leg closes a 0.002 pp gap.

## B. An FRB/US-style NFA term

**B.0, a void run.** XB1 ran the term without gating it off on the baseline's reference pass: there it read the NFA LEVEL (its reference
column still zero), moving the no-shock NFA +9.5 % of quarterly GDP at Q1000; the learning neutral rate learned the launch path's own
standing real-rate gap (-0.78 %/q at Q1000). Fixed in `xn_nfx_patch.py` (both switches gated, the rate learns DEVIATIONS from the
reference path); in XB2 the no-shock path is unchanged under every variant (NFA 0.553 to 0.571, the learned rate below 2e-4, the
equilibrium rate -3.8333 to -3.8335). A first XB2 attempt died on a patch error of mine (a trailing comment commented out row EU's `jru`).

**Q-B1, the term alone** (0.125 % of the real exchange rate per point of NFA shortfall, the legs kept; XB2 "nfx 0.125"), Q1000:

| arm | NFA as built | NFA with the term | u gap as built | u gap with the term |
|---|---|---|---|---|
| public spending 1 % of GDP | -44.9 | -18.2 | -0.00002 | **-0.040** |
| private demand +1 % | -54.2 | -22.9 | -0.00009 | **-0.052** |
| commodity price +10 % (permanent) | -33.3 | -14.4 | +0.00001 | **-0.033** |
| world demand +1 % | +3.39 | +1.42 | -0.00002 | +0.003 |
| global efficiency | +3.18 | +1.34 | -0.0002 | +0.003 |

NFA settles at about 40 % of its as-built level; the unemployment gap opens to -0.03 to -0.05 pp, at the LR probe's 0.05 tolerance. One
instrument, two targets, as predicted in DESIGN.md. Temporary arms: NFA back to 0.0000 at Q1000 (eps_s at Q200 -0.36 against -1.86 as
built). On the global efficiency arm exports end +1.012 (the term appreciates on the accumulated surplus).

**Q-B2, FRB/US's closure as a whole** (the term + a learning neutral rate at 0.05, the four calibrated legs off; XB2):
- After permanent shocks both balances come NEAR closing at Q1000 but are NOT settled: u gap -0.007 / -0.009 / -0.006 pp, NFA +1.7 / -7.3 /
  +2.2 % of quarterly GDP and still moving +0.07 to +0.09 per 20 quarters; the learned neutral rate +0.27 %/q (about +1.1 % a year) after the
  public-spending shift and still rising.
- The real exchange rate ends within about 0.1 % of where the calibrated legs put it (public spending -2.13 against -2.11; commodity
  -3.89 against -4.00), with NFA not yet settled, so this is a Q1000 reading, not a solved long run.
- **Two defects.** A temporary rate shock becomes near-permanent: after eps_i the policy rate is still +0.012 %/q and the u gap +0.002 pp
  at Q1000 (the rate learns the shock). The global efficiency arm drifts: GDP +1.049 %, investment +1.127 % at Q1000 and rising.
- Without row EM's integral as well: similar, NFA closer to settled (moves +0.008 to +0.013), u gap -0.005 to -0.007 pp.

**No-closure control** (legs and integral off): u gap -0.077 / -0.041 / -0.066 pp at Q1000 after the public, private and commodity shifts;
that is what the legs close today.

## Options for the principal (none is a model change until ruled)

- **A1.** Accept exports at +1.05 (inside tolerance from Q400) and disclose the mechanism (internal balance asks for a 0.09 % depreciation
  because business investment under-scales).
- **A2.** Re-specify row UF's world-demand leg on world demand NET of home efficiency, the FEER's form: removes the leg's +0.05 on a global
  shock (exports about +1.027, XE2), leaves the integral's +0.05; needs the leg re-calibrated and a light battery.
- **A3.** Trace the root: why business investment ends 0.98 after a global efficiency rise (strip R430's composition). Reads first.
- **B1.** The FRB/US term alone: NOT recommended at 0.125 (permanent u gap at the tolerance). A small loading (about 0.02 to 0.03) would buy
  most of the temporary-shock NFA return for a u-gap cost of about 0.01 pp [inferred, linear; not run].
- **B2.** FRB/US's closure (a learning neutral rate in place of the legs): NOT recommended as built: slow, it makes temporary policy shocks
  near-permanent, and the efficiency arm drifts. Its value here is as a cross-check: at Q1000 its exchange rates are within about 0.1 % of the legs'.

## After the principal's "Commit then a3 then a2 then b1" (2026-11-27 evening; commit e4561e003 holds everything above)

**A3, traced: the probe's GLOBAL arm was not global** (`evidence/XA1.txt`, `XA2.txt`). With every leg and the integral off, every
investment component the model determines ends at or above +1 % (non-mining +1.015, mining +1.009, dwellings +1.003); business
investment ends 0.98 only because FARM investment `AU_IB_AG` does not move: it is an exogenous level that `auspac_baseline.m` projects at
the efficiency-labour trend, and a level shift of `AU_EFF_L` leaves it on that path. So do `AU_REST_DEM` and `AU_IV_FARM`. Scaling the
three by 1 % with the arm (`mult:`, a new form in `xn_solve.m`) and no closure: the unemployment gap +0.0000 pp, NFA -0.008 % of quarterly
GDP, exports +1.0001, imports, investment, government spending all within 0.0007 of 1. **The model is neutral; the arm was incomplete.**
Alone, rest-of-demand removes about a third of the slack, farm investment about 60 %, farm inventories almost none. The earlier sentence
that R430's composition might be the cause is withdrawn; the investment shortfall is farm investment. **The principal chose the MODEL fix.**

**A2, read before it was built** (`evidence/XA3.txt`; in R0 the leg on the FEER's argument is exactly the world-demand leg switched off with
the FEER loading at 0.5894640 - 0.100268 = 0.4891960). With the three levels scaled: global efficiency u gap +0.00000 pp, NFA -0.003,
exports 1.0000 at Q1000; global population the same (NFA +0.017); home efficiency and home hours alone: the u gap -0.00005 pp (-0.0019 as
built); world demand alone, public spending and the commodity price IDENTICAL to as built. On the probe's arm as it stood (levels not
scaled) A2 gives exports 1.027.

**B1, measured** (`evidence/XB3.txt`, on A2; Q1000):

| loading | u gap, permanent public / private / commodity | NFA, same arms | NFA after eps_s at Q200 |
|---|---|---|---|
| 0 | -0.00002 / -0.00009 / +0.00001 | -44.9 / -54.3 / -33.3 | -1.86 |
| 0.02 | -0.0129 / -0.0162 / -0.0101 | -36.4 / -44.5 / -27.5 | -1.43 |
| 0.03 | -0.0176 / -0.0223 / -0.0140 | -33.2 / -40.8 / -25.3 | -1.25 |
| 0.05 | -0.0250 / -0.0318 / -0.0201 | -28.3 / -35.1 / -21.8 | -0.96 |

The cost is concave in the loading, so the earlier inference ("about 0.01 pp at 0.02 to 0.03") UNDERSTATED it; withdrawn. No loading read
returns the temporary-shock NFA inside the long-run probe's tolerance at Q200. Built at **0.02**, the smallest read, behind its own switch.

**Row XN** (`auspac/model/apply_review_rows.m` ROW XN block and its history lines; `auspac/parity/auspac_baseline.m` the reference's
projection and B1's reference-pass gate; `auspac/model/pf_emref_attach.m` B1's forward gate): A3 `au_gsc_on`, A2 `au_wdn_on`, B1
`au_nfx_on`/`au_nfx_k`. Chain `tools/xn_chain1.sh` (pilot, R0 long-run rows at 200 and 400, forward walls alone).

**Chain XN3** (`evidence/XN3_chain.out`; XN1 aborted on a regex of mine, a bare `(` in a lookahead class that MATLAB matches against
nothing; XN2 on tot_parking's T5b, which enumerates GDP's components and met `AU_GSC`, now in its `REF_EXOG`, zero on that arm). Joint
adce378ee0ca, pilot PASS, launch calibration NOT refreshed (a screen-grade read).
- **Parity.** Cutover package ALL WALLS PASS. Parity 2 WALL FAILURE as on the record (T2, T3, T4 false there too); on its permanent
  commodity arm the unemployment gap at Q398 is -0.0091 pp (record -0.0001) and the CPI level +0.0020 (record -0.0045): B1's measured
  u-gap cost (XB3, -0.0101 at Q1000). [stated]
- **R0 long-run rows** (`evidence/XN3_lr_R0_report.txt`, `XN3_q400_R0_report.txt`). At Q400: 367 PASS, 6 FAIL; the six are the record's
  five `AU_KB_NM` rows and `eps_ustar_B` NFA (UFL1 Q400: the same plus exports on the global efficiency arm, 7 FAIL). **Exports after
  global efficiency +1.0005 at Q400** (UFL1 +1.0506), after global population +0.9972; GDP, investment within 0.0003 of 1; real wage on
  the population arms -0.002 (record -0.025). At Q200: 25 FAIL; new against the record's Q200 rows: `eps_s` RER +0.0179, `eps_pQ_nm` RER
  -0.0187 and exports -0.0147 (B1 holds the rate while NFA returns); healed: global efficiency exports, `eps_pQ_nm` non-mining capital;
  `eps_s` NFA -1.43 (record -1.85). [stated]
- **Forward walls** (`evidence/XN3_pf_gates.txt`, run stamp 19:01:49): W1 and W2 TRUE. **W3e: two hosts FAIL** where the record's six
  all PASS: consumption rho2 1.00000 (record 0.97296), the non-mining price host rho1 = rho2 = 1.00000 with E(M) = E(L1) = E(L2) =
  3.12e-5 (record 0.98780 / 0.99207): a CONSTANT target-growth offset after the permanent shock, i.e. a permanent inflation offset; the
  horizon witness NOT INVARIANT (6.33e-3 against a bar of 5.93e-3; record INVARIANT). [stated] That it is B1 (a permanent unemployment gap
  under a rule without an integral term leaves inflation permanently off target) is [inferred]; strip `tools/xn_w3e_strip.sh`, XS1 (B1 off).

**Strip XS1** (`evidence/XS1_chain.out`, `XS1_pf_gates.txt`, run stamp 19:56:29; dev workspace, the XN3 joint with `au_nfx_on = 0`):
W1 and W2 TRUE; all six W3e hosts PASS at the record's roots to 1e-4 (consumption 0.97585 / 0.97230, the price host 0.98789 / 0.99217);
the witness INVARIANT (6.96e-4 against 1.28e-3); the planted wedges, the truncation control and NC-R read as on the record. W3e prints
false for the record's own reason (R481). **B1 is the cause of XN3's W3e failure** [stated]. B1 is switched OFF in row XN
(`au_nfx_on = 0`, its code kept): a wall blocks it at 0.02, and the measured costs (XB3) say any loading that moves NFA leaves a
permanent unemployment gap that the rule turns into a permanent inflation offset. Landing chain `tools/xn_landing_chain.sh`, light
battery XNL1, with A3 and A2 on.

## Row LG (2026-11-28): the public-absorption and private-demand legs off; register §1.-1215

- The reads that led to it are in `evidence/`: XR1 and XR2 (the rule and the trade parameters are not what separates AUSPAC from ECB-BASE on
  closure), XRD1 and XS2 (no closure at all fails wall W3e), XS3, XRD3 and XR3 (the two legs off: every wall tested passes; the standing gaps),
  XF1 to XF3 (R0 without closure and ECB-(RE)BASE's forward nominal UIP: the horizon witness is not invariant). [stated: each file's token]
- Landed on the light record LGL1 (`evidence/LGL1_chain.out`, `LGL1_pf_gates.txt`, `LGL1_lr_R0_report.txt`, `LGL1_q400_R0_report.txt`,
  `LGL1_tail.out`, `LGL1_sweep3.txt`). The numbers are in the register entry and disclosure line 98; they are not repeated here.
- Open: the integral-only variant; an RBA-style levels regression for the equilibrium rate; the forward anchor of the UIP variant.

## Programme XT (2026-11-28/29): the simpler candidates, and the TRYM / AUS-M forward solve; register §1.-1217

<!-- model-sha1: 1545608db3a9274c2e52474e8f61d981f8c2f802 | repo-head: cb4c9df | flags:  | written: 2026-11-29 -->

All of this is READS in the dev workspace on row LG's joint 1545608db3a9. Nothing in `auspac/` changed. Forward results are MCE only.

### 1. Four simpler equilibrium equations (XR5 in R0, XS6a to XS6d on the forward walls)

Each candidate puts the whole long-run commodity loading of 0.40 on the commodity trend, and switches the slower commodity part and the
world-demand leg off. They differ in what else stays. R0 unemployment gap at Q1000 (pp), `evidence/XR5.txt`:

| candidate | commodity +10 % | world demand +1 % | efficiency +1 % | public spending +1 % of GDP (reported, R491) | forward walls |
|---|---|---|---|---|---|
| as landed (row LG) | +0.0000 | -0.0000 | -0.0001 | -0.037 | W1, W2, W3e true (LGL1) |
| a: trade term + integral | +0.0015 | +0.0018 | -0.0018 | -0.040 | W3e FALSE (AU_PQ_NM rho2 0.99999; planted control does not fire) |
| b: trade term only | +0.0031 | +0.0037 | -0.0038 | -0.081 | W3e FALSE (AU_HH_COR, AU_PQ_NM rho2 1.00000) |
| c: integral only | +0.0015 | -0.0088 | +0.0087 | -0.040 | W3e FALSE, as a |
| d: commodity trend only | +0.0031 | -0.0183 | +0.0181 | -0.081 | W3e FALSE, as b |

W1 and W2 are true in all four. On the wall a is c and b is d: the trade term makes no difference there. XS5 (§1.-1216: the split commodity
loading kept, world-demand leg off) passed, so the failure goes with moving the whole loading onto the trend. [inferred from the pair; the
candidates are parameter switches, screen grade]

### 2. The forward solve as built (tools `xt_mce_patch.py`, `xt_fwd_walls.sh`, `xt_probe*.m`)

- The exchange rate follows forward nominal UIP on the change: the expected depreciation equals the short-rate spread less the premium. No
  commodity, trade, world-demand or integral term in the forward model.
- The equilibrium real rate takes one step at Q1 to a SOLVED value and is then constant. In the last quarter the UIP equation is replaced by
  "the gap equals its no-shock value". This is TRYM's and AUS-M's method (note
  `research/comparators/closure_ecb_frbdf_2026-11-27/AUSTRALIAN_MODELS_EXCHANGE_RATE_CLOSURE.md`).
- The step is solved on the forward model itself: a secant until the unemployment gap's deviation over the last 40 quarters of a 320-quarter
  solve is zero (internal balance). Three to five solves per shock. The value from R0's equation (-3.9955 % for commodity +10 %) is NOT the
  forward model's (-3.873 %): using it gave a boundary layer (XT2).

### 3. Shock by shock (`evidence/XT6_shocks.txt`; solved at Q320, checked at Q380)

| permanent shock | solved step of the real rate | u gap, last 40 q at Q380 (pp) | largest change Q320 vs Q380 (share of peak) |
|---|---|---|---|
| commodity price +10 % | -3.873 % | -0.00002 | 2.5e-04 |
| world demand +1 % | -0.480 % | -0.00014 | 1.0e-03 |
| efficiency +1 % | +0.480 % | +0.00005 | 1.4e-04 |
| public spending +1 % of GDP (reported) | -1.564 % | -0.0039 | 4.2e-03 |

Without the solve (step 0) the unemployment gap ends at -0.032, +0.032 and -0.100 pp for the last three. A temporary +100 bp monetary shock
needs no solve: the real rate jumps -2.55 % and returns to zero; the unemployment gap peaks at +0.278 pp in quarter 4 (landed MCE: +0.1975 at
quarter 5, `auspac/probes/class_table_report.txt`), above the 0.11 to 0.22 comparator band (a warning).

### 4. The forward walls (`evidence/XT4_pf_gates.txt`, reproduced exactly by `XT8_pf_gates.txt`)

- W1 true, W2 true, W3e FALSE. Four hosts pass; AU_HH_COR (rho 0.96610 / 1.00000) and AU_IB_M (0.95987 / 1.00000) fail.
- The horizon witness is 1.53e-03 (option 1's forward UIP without a solved terminal: 3.9e-02 to 6.9e-02; the landed record: 8.18e-04 against
  a bar of 1.65e-03). The wall prints VOID because neither planted wedge fires under this closure (6.7e-10, 2.2e-04), so its bar falls to
  1.10e-04. The planted control would have to be restated for this closure. That is a ruling, not taken here.
- What the two hosts read (`evidence/XT9_dgpath.txt`): not a terminal artefact (the Q320 and Q380 solves agree to Q250). After the first
  adjustment the path has a second, slow swing: the hosts' target growth changes sign near Q130 and Q175 and peaks again near Q230 (consumption
  -9e-07, mining investment +1.5e-06 per quarter, against first peaks of 5e-06 and 9e-06); the unemployment gap is -0.0004 pp at Q205 and
  back to zero by Q320; the real-rate gap sits at -0.015 % from Q135 to Q185 and then closes. W3e's windows (Q96 to Q205) fall on the rising
  half of that swing.
- Net foreign wealth in the consumption target is NOT the cause: with it off (XT7, terminal re-solved) the same two hosts fail (rho1 1.00000)
  and AU_PQ_NM warns (0.99820). [stated]
- Net foreign assets do not settle: -33.6 % of quarterly GDP at Q320 after the commodity shock and still falling 0.03 a quarter. The solve
  imposes internal balance only. TRYM's steady state imposes external balance as well. [inferred: with nothing but the policy rule correcting
  the real rate, the forward model keeps a slow mode that the landed equation's trade term and integral damp]

### 5. What the technique does not cover

- R0 has no terminal condition; it still needs an equation for the equilibrium rate. HY was not built (the patch is on the MCE model only).
- Every permanent shock needs its own solve (3 to 5 forward solves at 320 quarters, about 10 minutes); the scenario and optimal-control
  tools would need the solve as a step.
- The gates' planted control and the comparator tools assume the landed closure.

### 6. Option 3, external balance in the solve (2026-11-29, `evidence/XT10_option3.txt`, `tools/xt_probe4.m`; register §1.-1218)

Commodity +10 %, MCE, dev workspace. The forward solve's data end at Q400, so the long horizon is Q400.

- **(A) External balance arrives by itself, slowly.** With the step solved at Q320 and the path solved to Q400, the quarterly change of net
  foreign assets decays at 0.99361 a quarter (half-life 108 quarters): -0.063 at Q200, -0.029 at Q320, -0.018 at Q400; the level is -35.3 %
  of quarterly GDP at Q400 with about -2.7 still to come. [stated]
- **(A) The slow swing does not die out. This corrects section 4's "zero by Q320".** On the Q400 solve the unemployment gap is -0.0004 pp at
  Q200, crosses zero near Q315 and is +0.0003 pp at Q360; its 40-quarter means are -2.9e-04, -9.5e-05, +2.5e-04 and +5.0e-04 pp from
  Q241-280 to Q361-400 (the last is partly the terminal: +0.0017 at Q400). W3E-R's statistic computed on later windows (a read, not the wall)
  is at or near 1.00000 for every host. The Q320 solve's zero was the secant's own crossing.
- **(B) The solved step depends on the horizon:** -3.872950 % at Q320, -3.865279 % at Q400, a difference of 0.0077 points.
- **(C) Two conditions with two instruments** (unemployment gap zero and net foreign assets flat over Q281-320; the step and a permanent
  premium). Newton converges in two steps (condition number 936): step -3.673 %, premium -0.0098 % a quarter. The cost is what a permanent
  premium implies with a fixed neutral rate: the nominal exchange rate appreciates without end (-4.8 % at Q1, -7.5 % at Q240), the interest
  gap stays at -0.015 and the unemployment gap at +0.02 to +0.03 pp from Q40 to Q240, and the "zero" at the end is a crossing (+0.0013 at
  Q300, -0.0123 at Q320). Not a usable closure. [stated]
- **Reading.** Under exact forward UIP the path of the real rate is the terminal value less the sum of future spreads, so no equation for the
  equilibrium can damp a slow mode; only the policy rule can, and it leaves a swing with a period of about 300 quarters. TRYM pins the rate
  to its equilibrium 40 quarters ahead, which is closer to the landed gap law (a discounted sum of spreads around a moving equilibrium) than
  to this build. [inferred]

### 7. Ruling R492 and the re-run (2026-11-29, register §1.-1219)

- Wall W3e now has a materiality floor: a host at or over 0.999 fails only if its late target-growth deviation is at least 1e-4 of the shock
  a quarter (9.5e-06 here). Under it the host reads SMALL.
- The landed model: ALL WALLS PASS, unchanged rates, no host SMALL (`evidence/R492_live_pf_gates.txt`).
- The forward solve (XT11, `evidence/XT11_pf_gates.txt`): W1, W2, W3e TRUE. AU_HH_COR and AU_IB_M SMALL (7.1e-07, 1.2e-06). The planted wedge
  restated for this closure (the R0 equation's terminal in place of the solved one, workspace hook only, provisional) reads 9.13e-01 and fires;
  witness 1.53e-03 against 1e-2.
- Item 6's limits stand: horizon dependence of the solved terminal (0.0077 points), an undamped slow swing, MCE only, no R0 counterpart.

### 8. Row SD landed (2026-11-29, register §1.-1221)

- Battery SDL1 (three switches: the second commodity part immediate, the world-demand correction off, the integral's input zero): converges, all walls pass, D3 KILL. Year-ended CPI falls 0.34 pp after a permanent +10 % commodity rise in all three regimes (record +0.15 in MCE; band +0.01..+0.10). Not a landing. `evidence/SD_chain2.out`, `evidence/SDL1_*`.
- Tier D SDD3 (the slow commodity part back): the record's sign returns. `evidence/SDD3_dev.out`.
- Battery SDL2 (two switches; row AB's slower part kept): converges in R0, MCE and HY; D3 PASS; W1, W2, W3e true, the witness 1.44e-03 under its ordinary bar 2.33e-03; R0 long-run rows not passing 56 -> 40 at Q1000, 12 -> 12 at Q400. LANDED PROVISIONAL, joint 8340e96bf712. `evidence/SD_chain3.out`, `evidence/SDL2_*`.
- Costs, R0 at Q1000: unemployment gap -0.0036 pp (efficiency +1 %), +0.0037 pp (world demand +1 %), -0.0022 pp (commodity +10 %); net foreign assets still moving after five temporary shocks (all pass at Q400).
- Defects found: the landing chain's stop test matched "CONVERGES" inside a D3 KILL verdict (fixed in `tools/sd_chain.sh`); `auspac/aux/battery_key.py` does not hash `apply_review_rows.m` (open).
