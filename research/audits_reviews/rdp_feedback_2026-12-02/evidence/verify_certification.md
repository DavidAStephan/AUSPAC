<!-- model-sha1: 547db798bba715a568f42edc3f393555f5fa09b0 | repo-head: 39a2efe | flags:  | written: 2026-12-02 -->

# Verify: certification and comparisons (38 comments)

Area: the scoreboard, long-run neutrality scoring, balanced growth, the class bands, comparator overlays, horizon and shock matching.
Model of record 547db798bba7 (light record IHEL1). Nothing under auspac/, archive/, documentation/ or data/ was edited. No MATLAB was run.

## Sources read (all [stated] unless marked)

| what | file | build |
|---|---|---|
| full LR probe, 3 regimes | `auspac/probes/lr_neutrality_report.txt` (run stamp 2026-11-27 13:20, line 2) | **662c5b76bc38 (UFF1)** |
| R0-only LR probe, T=200 ("DIAGNOSTIC -- NOT SCOREABLE") | `research/model_build/programmes/ecbmc_review_fixes_2026-11-29/evidence/IHEL1_lr_R0_report.txt` | **547db798bba7** |
| R0-only LR probe, T=400 | same folder, `IHEL1_q400_R0_report.txt` | 547db798bba7 |
| class table, 3 regimes | `auspac/probes/class_table_report.txt` (stamp 2026-12-01 19:57, P5 sha 547db798bba7) | 547db798bba7 |
| scoreboard + PF walls on IHEL1 | `.../evidence/MC_chain12.out`; `auspac/gates/pf_gates_auspac_report.txt` (stamp 2026-12-01 20:46) | 547db798bba7 |
| R0 dev-panel record (own argmax, Q1-200) | `evidence/sens/record_547db798bba7_R200_M100_R0_all.csv` | 547db798bba7 |
| R0 record paths Q1..Q80 | `evidence/sens/RFS1_paths.txt` (first block = record) | 547db798bba7 |
| Tier D sensitivity reads (step 2 runner) | `evidence/sens/RFS1.out` .. `RFS8.out` | 547db798bba7 |
| balanced-growth probe | `auspac/probes/bgp_coherence_probe_report.txt` (stamp 2026-11-27 12:39) | UFF1 era, R0 only |
| calibrated-leg exhibit | `auspac/probes/calibrated_leg_sensitivity_report.txt` line 1: "model 662c5b76bc38 \| R0" | UFF1 |
| overlays | `research/comparators/comparator_overlays_2026-09-29/SUMMARY_peaks.md`, `glance_irfs.json` (model 547db798bba7) | 547db798bba7 |

Two certification-instrument facts used throughout:

* **The R0 column of the class table is not one statistic.** `auspac/probes/class_table_probe.m:247-264`: when the archived
  certificate's own peak lies in the last 5 % of its horizon (`ph_un`, PHQ 0.95), the R0 cell is the **Q200 level**
  (`tref = x(end)`, tagged `@Q200(cert-q,horizon)`); otherwise it is AUSPAC's own argmax over the untruncated horizon, printed
  at the **certificate's** quarter (`@Qn(cert-q,auspac-qm)`, :577-581; the value is AUSPAC's at quarter m). PF and HY are argmax
  over Q1-160 (P3 footer). Eighteen R0 cells use the horizon level (eps_pop_barB 6, eps_wdr 5, eps_tot_perm 7), among them
  eps_tot_perm GDP, RER and policy rate and eps_wdr GDP.
* **The commodity arms differ in size.** Class table eps_tot_perm: impulse 0.1, "target=10" on `100*dAU_PCOM_L`
  (class_table_report.txt ARM line; shock_defs.m:70-72), i.e. 10 log points (+10.5 %). LR probe: `log(1.10)` = 9.53 log points
  (lr_probe.m:145). Ratio 1.049; this alone explains R0 GDP 0.462 (class table) against 0.440 (LR probe) at Q200.

---

## 1. Exact-tier neutrality unverified on the published build — TEST-NEEDED (high)

* Table 14/15 rows are UFF1 (662c5b76bc38), three regimes: 1,032 PASS / 87 FAIL (FAIL+MOVING; CONVERGING is accepted by R75,
  lr_probe.m:415-420). [stated]
* On 547db only an **R0** probe exists, labelled diagnostic: T=200 358 PASS / 15 FAIL / 30 CONVERGING; LR1 1, LR2 4, LR3 10,
  LR4 0 failing rows; MCE and HY not run (IHEL1_lr_R0_report.txt summary). Permanent-arm failures: only AU_KB_NM on the five
  home-only arms (0.909-0.959); the eff_wdr export row that UFF1 failed (+1.06) passes. Supply-arm GDP is +1.024 (UFF1 +1.017).
  LR4: CPI +1.0004, GDP +0.0009. At T=400: 5 FAIL, all KB_NM (0.904). [stated]
* So: R0 GDP scaling and target neutrality are reproduced on 547db; nothing is measured in MCE/HY on 547db.
* **Action:** run the full LR probe (three regimes) on 547db, i.e. the full battery `zsh auspac/run_step_fast.sh <TAG>` after pilot +
  run_unconditional + Check RC (memory: the full battery does not recalibrate). Prediction [inferred]: R0 as on IHEL1; MCE/HY
  KB_NM rows near 0.90-0.94; NFA rows the bulk of LR3 failures.

## 7. Long-run figures off the model of record — TEST-NEEDED (high)

Same facts as 1. W1, W2, W3e did run on 547db (pf_gates report stamp 2026-12-01 20:46 after IHEL1's verdict; MC_chain12.out
"WALL W1 : true | WALL W2 : true | WALL W3e : true"). The LR probe (D0), the BGP probe, the calibrated-leg exhibit and the
comparator did not (IHEL1.done: "NOT RUN (R418): the PF gates ..., the LR probe (D0), the sensitivity leg, the examples, the
comparator, the guard sweep"; the PF gates and examples were then run in the landing tail, §1.-1234). The scenario C-RANGE
thresholds' build was not traced here [assumed-absent]. **Action:** full battery on 547db (as 1).

## 8. Finite-horizon tests do not establish exact neutrality — PAPER-ONLY (medium)

The model does what the reviewer infers: tolerance at Q200 + 40-quarter settlement (lr_probe.m); CONVERGING accepted (R75,
§1.-503); temporary arms fail in all regimes on UFF1 (R0 19, MCE 19, HY 32 LR3 rows) and on 547db R0 (10 LR3 rows, 7 of them
NFA/GDP: eps_s −3.81 %GDP, eps_pibar_au −2.21, eps_pQ_nm +1.24, eps_g +0.86, eps_tp +0.74, eps_i +0.10). KB_NM on home-only arms
is persistent under-scaling (0.904 at Q400), not slow reversion. The NFA tail is a ruled design (no NFA leg in the exchange rate,
R489 / row AB2; `kappa_nfa=0` closed). R0 has no eigenvalue test (no steady state). **Action:** paper: "tolerance-based evidence
on the tested paths", separate tested from passing arms, separate under-scaling from slow reversion.

## 24. Neutrality tests need shock-specific scoring rules — PAPER-ONLY (low)

The code already scores shock by shock (lr_probe.m:612-640): AU_N required 0 on hours/efficiency arms and 1 (or 1/(1−u)) on
population/participation/NAIRU; `real_wage` = 100·dlog(AU_W/AU_PQ_NM) (:546, compensation per employee over the market VA
deflator) required +1 on efficiency arms, **report only** (benchmark +1) on the hours arm, 0 on the others; AU_RW_L 0 on all;
AU_HH_COR and AU_M **reported** on home-only arms, walled on the two global arms (:619-624, row XC). LR3 walls real levels,
gaps, RER, AU_X, K/Y* at 0; nominal levels AU_PQ, AU_W are report rows (:610, :645). **Action:** print this table in the paper.

## 27. Balanced growth at the reference drift is not growth neutrality — DESIGN-CHOICE-RULED (medium)

[stated] consumption_joint.mod:2606 (mining) and :2705 (non-mining). Non-mining: 0.33 + 0.11 + h_AUX_DIFF 0.002367 + GN
0.08783 = 0.530; `h_pac_binv_component1_constant` 0.0026012 = (1−0.530)·0.5537/100. Mining: L1 0.19703 + GN 0.26884 = 0.466;
row MC15 set `h_pac_mining_constant` to −0.004982 by the rule (1 − L1 − GN)·g/100 (register §1.-1230), and the mining host
also carries a standing +14 % target gap from `au_km_tgap_c` −3.672 (sample mean, mining.m:387), left to the principal (§1.-1230).
So BGP coherence holds **at the vintage drift** through the expectation constants (and, for mining, a standing gap); the sum is
not one and a different sustained drift would need a standing gap. The reviewer is right about the model; the paper's
"sum to one" sentence is wrong. The reviewer adds a test no ruling had: a drift-change arm.
**Test (not Tier D: there is no drift arm):** in the R0 diagnostic add +0.001 a quarter cumulatively to AU_EFF_L from Q1 and read
host-less-target at Q200/Q400. Predicted [inferred]: non-mining ≈ 0.47·Δg/0.07 ≈ 0.7 % per 0.1 pp/q, mining ≈ 0.534·Δg/0.03 ≈ 1.8 %.

## 28. R0 neutrality results do not reconcile — PAPER-ONLY (medium)

The two R0 accounts are two runs [stated]: the three-regime figures (87; R0 LR3 19) are UFF1; the supply section's ten R0 LR3
failures are exactly the IHEL1 R0 diagnostic's "LR3 R0 failing rows: 10" on 547db; the eff_wdr export failure (+1.06) is UFF1 only
(passes on 547db R0). "Sixteen of eighteen" = 18 arms less the two LR5 report-only arms (lr_probe.m:609). **Action:** cite build
and regime per number; fold into the full LR run of item 1.

## 117. Provenance of the balanced-growth figures — TEST-NEEDED (low)

0.5531/0.5533 come from `bgp_coherence_probe_report.txt` (stamp 2026-11-27 12:39, UFF1's day; R0, res_carry 'none', Q400
window). On 547db only the sector probe exists (IHEL1_sector_probe.log line 4: GDP 0.5535 %/q over the last 40 q to Q200, a
different baseline; dwellings 0.5362, a falling share). MCE: the wedge report is 2026-11-15; MCE omits the R0 GN correction
(disclosure 9). **Action:** re-run `bgp_coherence_probe` on 547db (R0, minutes) and the MCE wedge probe; label regime and build.

## 151. W3e: decay versus small persistent deviation — TEST-NEEDED (medium)

[stated] pf_gates_auspac.m:707-752: E(window) = max |dg| from the window start to Q205 (a tail envelope); rho = (E_{k+1}/E_k)^(1/50);
PASS iff max rho ≤ 0.99288, WARN < 0.999, FAIL ≥ 0.999 unless E(L2) < 1e-4 of the shock (R109, R462, R492). **The size is checked
only for hosts at ≥ 0.999.** The gate also computes an Aitken limit of the window means (`w3c`, :718-721, "N2 c/E(L2)",
**reported, not walled**): IB_M 0.897, PQ_NM 0.790, IB_NM 0.616, IH 0.601. On the instrument's own extrapolation AU_PQ_NM (WARN,
rho 0.99601, E(L2) 2.07e-5) tends to ≈1.6e-5 a quarter, **above** the R492 floor 9.53e-6 [inferred from the printed ratio]. The
consumption host (rho1 1.00000 because its envelope's max lies after Q146; E(L2) 2.7e-7, N2 ill-conditioned) is the reviewer's case.
**Test (PF, not Tier D):** the W3E-R leg at T* = 640 with windows Q296-305 and Q396-405 (or wall N2·E(L2) against the floor).
Prediction [inferred]: at 0.996/q PQ_NM's E reaches ≈9e-6 by Q400 if geometric; a plateau would confirm a persistent deviation.

## 185. The shock score counts unemployment twice — MODEL-DEFECT (certification instrument, low)

class_bands.txt carries banded rows `unemployment_rate_pp` and `unemployment_gap_pp` for eps_i (0.11..0.22) and eps_g
(−0.44..−0.19); the gap row's source text is "as unemployment_rate_pp (same object off the NAIRU)". Neither arm moves AU_UBAR, so
the class table prints identical values (eps_i R0 +0.1156 / MCE +0.1950 / HY +0.1228; eps_g −0.4265 / −0.4689 / −0.4255).
D2 = 20/19/20 of 40; de-duplicated 18/18/18 of 38: the one-cell regime difference is MCE's fiscal miss counted twice. [stated]
**Action:** score one of each pair (keep the gap row as SIGN-only or drop it from D2's count). No model change.

## 215. Which response sign does the scoreboard test? — MODEL-DEFECT (certification instrument, medium)

D3 reads the extremum `val` (argmax |·|) per regime (check_three_regime.py:725-733); a NEW wrong sign is excused if the lead lobe
agrees or it is below the nearer edge (R58b/R59/R77, :796-817); a pinned one (D3_OPEN) passes. Biphasic legs (eps_g consumption
and business investment) are SPLIT and never sign-tested. **The defect:** in R0 the 18 horizon-level cells are sign-tested on
their Q200 level while MCE/HY use peaks. (a) `D3_OPEN | R0 | eps_wdr | gdp_pct` (three_regime_pin.txt:69) is a false
disagreement: R0's Q200 level −0.0238 is tested, but R0's own peak is **+0.0390 @Q4** (dev panel csv), same sign as MCE +0.0436
and HY +0.0386 and the class. (b) A real disagreement is hidden: R0 eps_tot_perm policy rate is scored at −0.0012 @Q200 (below
the negligibility floor; pinned D3_VAL +0.0014 @Q200), while R0's own extremum is **−0.169 @Q18**, the same wrong sign that MCE
and HY carry as D3_OPEN (pin lines 53, 60). **Action:** score R0 on its own argmax (or lead lobe) like the forward regimes, keep
the Q200 level as a separate long-run read. Predicted: D3 R0 loses eps_wdr GDP and gains eps_tot_perm policy rate (count
unchanged, content changes); D2 R0 eps_tot_perm GDP becomes +0.5135 @Q90 (still OUTSIDE).

## 12. Commodity-shock GDP gain as a long-run effect — PAPER-ONLY (major)

[stated] R0 is settled: GDP +0.4396 % at Q200 and +0.4361 at Q400 per 9.53 log points (IHEL1 R0 LR and Q400 reports), i.e. ≈0.46
per 10 log points; RER −3.81 / −3.80. But the R0 class-table cell 0.4619 is the Q200 level by the ph_un rule, while R0's own
peak is **+0.5135 @Q90** (dev panel). Forward cells are peaks: MCE +0.4864 @Q75, HY +0.5271 @Q87; their Q200 values are only
on UFF1 (+0.4465 MCE, +0.4732 HY per 9.53 log points). At five years R0 GDP is **−0.04 %** (record path Q20 −0.0425; trough −0.23
@Q8). The band 0.33-0.35 is RSH and DINGO, temporary shocks (class_bands.txt). **Action:** quote "R0 settles at about 0.46 (Q200
and Q400); peaks 0.49-0.53 at Q75-Q90 in all three regimes"; drop "more than comparable models" (see 18). Forward Q200 on 547db
comes with the full battery.

## 18. Commodity-shock benchmarks are not like for like — TEST-NEEDED (high)

class_bands.txt: eps_tot_perm gdp 0.33..0.35 "RSH, DINGO -- TEMPORARY shocks vs AUSPAC's PERMANENT one (weak comparator)"; RER
−1.5..−1.0 from RSH's +1.5 % appreciation, +1 % at 5 y. The reviewer is right. AUSPAC's own temporary arm reverses the
ordering: `auspac/scenario/out/EXAMPLE_commodity_price/report.txt` (547db, R0, +10 % on the observed price for 8 quarters, trend
untouched): GDP peak **+0.27 @Q32**, below the band; RER −1.28 @Q9; consumption +0.24 @Q34. The peers' shock persistence was
not read here [assumed-absent]. **Test:** a scenario spec with RSH's and DINGO's commodity-price path (`legs: AU_PCOM_L via
res_AU_PCOM, mode delta`) in R0, MCE and HY (`zsh auspac/scenario/run_scenario.sh <spec>`), read at the peers' horizons.

## 56. Commodity shock: peaks versus settled responses — PAPER-ONLY (major)

RER: R0 cell −3.9941 is the Q200 level (ph_un); R0's own extremum −4.0112 @Q126; MCE −4.0657 @Q81, HY −4.0107 @Q145. Settled: R0
−3.81 at Q200 and −3.80 at Q400 per 9.53 log points. The direct equilibrium calculation (au_theta_rer_com 0.214 + au_pcib_theta
0.185552) × 9.53 = 3.81, so in R0 the gap and the relative-supply term net to ≈0 in the long run [stated values; arithmetic].
Impact −2.248 @Q1. GDP as in 12. **Action:** label each figure (Q200 level, Q400 level, peak and quarter).

## 59. Headline table: extremum metric — PAPER-ONLY (major)

Table note "R0's over the whole horizon … still at its extremum at Q200" is wrong for GDP: R0's cell is the Q200 level and R0
peaks at Q90 (+0.5135). Consumption: R0 +1.0147 at auspac-q117, against a 5-year comparator; R0 at Q20 is **+0.086**
(record path), about a third of the comparator's 0.24 (disclosure 77's five-year read, +0.17, is on TGF2, stale). [stated]

## 74. Comparable horizons and shock normalisations — PAPER-ONLY (major)

Horizons: as 12, 59, 171. Monetary: eps_i is a one-quarter innovation to the rule's residual (`res_AU_I_GAP`, +0.25 %/q, with
the belief partner), the rate then follows the rule (smoothing 0.92): +1.00 Q1, +0.764 Q4, +0.103 Q16 (glance_r0 report
`mon_100bp`). It is not a one-quarter rate path. The ECB/FR-BDF comparators use the same convention ("+100bp on impact, then the
Taylor rule reacts", glance_irfs.json paper_def). Commodity size: 10 log points (class table) vs log 1.1 (LR probe).

## 131. Appreciation comparisons do not isolate transmission — PAPER-ONLY (major)

eps_s path R0 [stated, record path]: −10.00 Q1, −12.28 Q2, −9.80 Q4, −3.45 Q8, −0.53 Q12, +0.42 Q20. Peers' arms (D §1 table,
`research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/D_cross_model_irf_comparison.md:65`): FR-BDF 10 % held 8 q then
ρ 0.9 (NEER +5.67 at impact); ECB-MC +10 % NEER for 4 years, policy frozen; RSH and DINGO a 10 % **nominal** appreciation. The one
matched arm (`fx_10pct_8q_ruleoff_neerw`, glance_irfs.json, 547db R0): CPI y/y −1.04 against FR-BDF −0.386, GDP −1.36 against
−0.98, on AUSPAC's 10 % against FR-BDF's 5.67 % NEER impact (per point of impact −0.104 vs −0.068) [arithmetic]. **Action:**
describe the gaps as differences between exercises; quote the matched FR-BDF arm.

## 132. Band comparisons mix horizons — PAPER-ONLY (major)

As 12/59/223. Unemployment after eps_tot_perm in R0: +0.0975 @Q10, gap +0.0002 at Q200 and +0.0025 at Q400 (IHEL1 R0 LR, Q400
report): effectively closed; "still closing at 250 years" is a description of a ≤0.003 pp number.

## 171. Long-window extremum vs horizon-specific bands — DESIGN-CHOICE-RULED (low)

class_bands.txt BIPHASIC RULE (v2, row 7.1/7.3, R50): the band sits on the class's larger lobe (eps_g business investment: the
early +0.58..+1.32), the scored statistic is AUSPAC's argmax |·|, sign SPLIT. R0 record path: +0.593 Q1, **+0.835 Q3** (early peak,
inside), −0.873 Q24 (argmax, scored OUTSIDE); HY −0.9723 @Q21; MCE +0.7023 @Q3. The file itself records the lobe mismatch.
The reviewer adds a lobe-matched score; with it R0 (and, [inferred], HY) eps_g investment is INSIDE. Commodity consumption: 59.

## 217. GDP comparison horizons for LR5 — PAPER-ONLY (low)

R0's own peak is **+0.0390 @Q4** (dev panel), also below the band 0.105..0.21 by 0.066, like MCE +0.0436 and HY +0.0386 @Q4. The
conclusion stands like for like; the R0 cell printed (−0.0238) is the Q200 level by the ph_un rule. See 215 for the D3 consequence.

## 223. Commodity consumption comparison horizons — TEST-NEEDED (medium)

At the comparator's horizon (Q20) R0 consumption is **+0.086 %** against 0.24 [stated, record path]; the "about four times" is a
peak-to-5-year ratio. Disclosure 77's five-year figures are on TGF2 (stale). The transfer channel has switches:
**Tier D:** `DEV_MCE=1 DEV_SET="au_trx_on=0"` and `DEV_SET="au_owd_on=0"`; read eps_tot_perm consumption at Q20 and its peak. [superseded] (trial settings, or the record before this review, joint 547db798bba7)
Predicted [inferred from disclosure 77 on TGF2]: the peak falls by roughly a quarter (0.95 → ~0.70 there).

## 231. CPI comparisons use different measures — PAPER-ONLY (major)

class_bands.txt eps_s cpi row: "RSH −0.4 ann., DINGO −0.8 ann. (annualised sources read as y/y)": the band itself mixes an
annualised quarterly figure with year-ended ones; AUSPAC's cell is the year-ended extremum (−0.94 R0, −1.09 MCE, −0.94 HY).
An annualised q/q −0.4 is a q/q −0.10. **Action:** state each source's convention; compare AUSPAC's annualised q/q on impact
(R0 eps_s q/q impact ×4 from the class table) with the DSGE impact figures.

## 251. Fiscal investment scored on different parts — DESIGN-CHOICE-RULED (low)

As 171: R0 early lobe +0.835 @Q3 inside the band; scored statistic is the late −0.879 (R0) / −0.972 (HY). MCE +0.70 @Q3 inside.

## 274. Class bands inconsistent with the overlay — MODEL-DEFECT (certification artefact, medium)

The eps_i CPI band (−0.157..−0.054) and consumption band (−0.30..−0.12) were transcribed from the 2026-09-02 reads in D §1
(ECB-(RE)BASE CPI "−0.15 / −0.13 / ~−0.10", D_cross_model_irf_comparison.md:136-138). The 2026-09-29 overlay digitisation of the
same ECB-(RE)BASE Figs 2-3 (SUMMARY_peaks.md) reads CPI −0.10 / −0.17 / −0.17 / −0.18 / **−0.22** (Hybrid MCE) and consumption down
to **−0.36** (backward). The band file was never reconciled with the overlay. **Action:** rebuild those two rows from one
digitisation. Predicted D2 [stated values]: with a −0.22 edge R0 −0.196 and HY −0.210 move INSIDE, MCE −0.250 stays OUTSIDE (+1
R0, +1 HY); consumption cells unchanged (all inside).

## 276. Overlay business-investment trough attributed to R0 — PAPER-ONLY (low)

The overlay R0 is R0 (its GDP −0.3235, consumption −0.268 and CPI −0.1961 equal the class table's R0), but a different aggregate:
the overlay's business investment is `AU_IB_M + AU_IB_NM` (comparator_arms_probe.m:433), −1.3929 at index 14 (=Q15); the class
table's is `AU_IB = AU_IB_M + AU_IB_NM + AU_IB_AG*exp(AU_GSC)` (consumption_joint.mod:3215; shock_legs.m:46, :73), −1.3447. The
match with HY's −1.3927 is a coincidence. **Action:** name the aggregate in the paper.

## 17. Ballpark-tier exit conditions — DESIGN-CHOICE-RULED (medium)

D3 passes when no NEW sign loss appears against the pinned D3_OPEN ratchet (check_three_regime.py:722-824; §1.-405 clause 3′;
R50 lobe, R54 negligibility, R59/R77 lead lobe, R93 first landing). The earlier scoreboard had 8 standing pairs (1/5/2); IHEL1 has
21 standing (three_regime_pin.txt:48-69). D2′ is NOT MET on 547db on one cell (MCE eps_s policy rate −0.9331, 3.33× the far
edge; MC_chain12.out), pinned OPEN under **R483** (provisional; disclosure 95). What the reviewer adds: the ratchet lets the
standing set grow (8 → 21) with no exception ruling per pair, and one R0 standing pair is an instrument artefact (215).
**Action:** list the 21 with their owning rulings; state D3/D2′ rules as the code applies them.

## 122. Basis for the supported use, fiscal GDP — PAPER-ONLY (medium)

[stated] eps_g R0/MCE/HY: GDP +1.2353 / +1.1723 / +1.2354 (band 0.855..1.24, at its top); CPI y/y +0.521 / +0.534 / +0.517
(band ≤ 0.445, outside); policy rate +0.427 / +0.351 / +0.420 (band 0.22..0.28, n=1, outside). Robustness the reviewer asks for,
partly answered on 547db: R0 eps_g GDP moves < 10 % under rule smoothing 0.9435, 0.9615, 0.96 and the price-demand slope ×0.5 / ×2
(no eps_g gdp_pct line in the DIFF lists of RFS1, RFS2, RFS8, which print every cell moving > 10 %). MCE/HY not read.

## 167. No-shock gap closure is tuned — PAPER-ONLY (low)

Three scalars, recalibrated at every change (Check RC): YUP −0.02711 (a uniform shift of every real demand target, log points),
NADD −0.000468 (employment-target add-factor), MUP 0.003387 (market-potential scalar) (`auspac/parity/rebase_calibration.txt`;
`auspac_baseline.m:393-437`). Terminal gaps on 547db: Y +0.0036 %, U +0.0031 pp, YHAT_NM_DEM −0.0030 — calibration targets, not
evidence. Optional test [inferred feasible]: Tier D with `AUSPAC_REBASE_YUP=0` in the environment to see how much IRFs depend on YUP.

## 93. Sensitivity exhibit omits key calibrations — TEST-NEEDED (medium)

The exhibit is UFF1, R0, one at a time; two of six legs are inactive (au_s_uip, au_s_nfa rows identical to SHIPPED); smoothing and
PAC speeds absent. Label error in the instrument: the row "capital-gain smoother" varies `au_rkb_cgk` (0.1078, the loading on
AU_CG_K in AU_RKB_GAP, consumption_joint.mod:2750); the smoother is `au_rho_cg` (AU_CG_K law, :2867). Current-build Tier D reads
exist (RFS1/RFS2/RFS8): eps_i CPI y/y R0 −0.196 → −0.112 / −0.351 at slope ×0.5 / ×2; smoothing 0.9435 / 0.9615 / 0.96 (long-run
responses held): GDP −0.3235 → −0.367 / −0.419 / −0.414, consumption −0.268 → −0.317 / −0.377 / −0.371. **Action:** regenerate
the exhibit on 547db with active legs plus `au_taylor_rho` and fix the label; speeds at the screen (99).

## 174. Simulation checks and calibration sensitivity — TEST-NEEDED (medium)

Calibrations chosen inside wall windows: au_binv_k 0.75 in 0.71-0.83 (disclosure 83), au_pcib_rho (disclosure 92), the stock
propensities 0.0095 (consumption_joint.mod:2448-2450, comments: the RBA 0.035/0.024 "fails wall"). R0 Tier D on 547db:
au_binv_k 0.71 / 0.83: 0 moves; 0.36: 3 sign, 41 moves (RFS3); au_hh_g* ×2: eps_i GDP −0.3235 → −0.3575 (RFS2 v4). The cross-regime
spread needs MCE: **Tier D** `DEV_MCE=1 DEV_SET="au_hh_gn=0.035,au_hh_gi=0.035,au_hh_gh=0.024"` and [superseded] (trial settings, or the record before this review, joint 547db798bba7)
`DEV_MCE=1 DEV_SET="au_hh_gn=0.035,au_hh_gi=0.035,au_hh_gh=0.024,au_binv_k=0.36"`. Predicted [inferred]: R0 trough deepens [superseded] (trial settings, or the record before this review, joint 547db798bba7)
more than MCE's; the forward non-convergence that rejected them needs the PF walls (screen).

## 99. Calibrated PAC speeds lean fast — TEST-NEEDED (high)

Speeds set the minted h-vectors and GN terms, so Tier D cannot answer (TRIAGE B). The one Tier D read without re-mint
(`au_ecm_pac_pq` 0.05 → 0.025, RFS2 v3) takes eps_i CPI y/y R0 −0.196 → −0.219 (further past the class edge −0.157) [stated], but
the loadings were not recomputed. **Test:** the screen (`run_screen.sh` in a clone) with the block speeds at their native fits
(price 0.025; business investment and hours at their block-report estimates), all three regimes; read eps_i CPI and GDP.

## 192. 'No response number typed' — PAPER-ONLY (low)

C-CT checks one cell (the eps_i GDP peak against the class table; scenario_run_fwd.m:50, :132); Check S10T generates two tables
(check_paper_response_tables.py header). Numbers from UFF1 (Table 15, the BGP figures, the sensitivity exhibit) and from
disclosures written on older records (e.g. disclosure 77's five-year reads on TGF2) are not generated. **Action:** narrow the claim.

## 305. W3e: which commodity price defines the elasticity? — PAPER-ONLY (low; the gate's printed gloss is wrong too)

pf_gates_auspac.m:200-201: `dibm(190)/pshk` with pshk the **world** (USD) step 0.0953, against `au_ibm_cf_load*(1-au_s_rent_m)`
= 1.9898×0.5 = 0.9949, an elasticity to the **A$** price: AU_CF_IBM_GAP = AU_PCOM_AUD_L·(1−s) (:2612) and AU_PCOM_AUD_L =
AU_PCOM_L + (AU_S_GAP+AU_S_BAR)/100 + AU_XUSD_W (:3674). With the ≈3.8 % long-run appreciation, 0.9949 × (0.0953 − 0.038)/0.0953
≈ **0.60**, against the printed 0.5942 [arithmetic, inferred]: the reading is mostly the appreciation, not an incomplete
transition. **Action:** fix the gate's text and the paper; divide by the A$ price change.

## 200. Scope of the capital-scaling benchmark — DESIGN-CHOICE-RULED (medium)

On 547db R0 [stated]: AU_KB_NM 0.9098 / 0.9094 / 0.9094 / 0.9593 (req 1.038) / 0.9100 at Q200 on pop / part / hours / NAIRU / eff,
and 0.904 at Q400 (persistent); on the matched world-demand arms 1.0018 and 1.0021 at Q200, 0.9998 and 1.0001 at Q400. Ruled:
R430 (pinned LR_OPEN) and R496 (§1.-1231: the rows stay failing; the cause measured with `au_rkb_rpk=0`, the requirement that
would replace 1.00 not statable). The reviewer's framing (benchmark, not restriction) agrees with R496.

## 213. Two causes given for the non-mining capital shortfall — TEST-NEEDED (low)

Two attributions, two builds: disclosure 83 (A3F4): scale alone 0.904, stock term alone 0.928, both 0.914, neither 0.947
(population arm, 50 years; "neither" still fails 1.00 ± 0.05); register §1.-1228: `au_rkb_rpk=0` → rows pass, AU_K 1.062. The
reviewer is right that AU_RKB_GAP still reaches the target through the expectation (pe_ibnm_o and pe_ibhat load
`AU_RKB_GAP(-1)`, consumption_joint.mod:2699, :2702). **Tier D (R0 LR rows):** `DEV_SET="au_rkb_rpk=0"`; `"au_inv_k_on=0"`; [superseded] (trial settings, or the record before this review, joint 547db798bba7)
`"au_inv_kn_on=0"`; `"au_inv_k_on=0,au_inv_kn_on=0"`. Caveat [inferred]: AU_RP_K is a level, so `au_rkb_rpk=0` moves the no-shock [superseded] (trial settings, or the record before this review, joint 547db798bba7)
path (memory: a parameter switch on a level term needs its constant moved) — compare with its own null.

## 113. The commodity-shock sign claim — TEST-NEEDED (medium)

Step-2 strips on 547db, R0 [stated]: mining investment blind to the direct commodity step (patch `sens_7b_mining_strip`, RFS4):
the GDP extremum turns to **−0.359 @Q10** (record +0.5135 @Q90), exports −0.81 @Q160, business investment +0.63 (2.42). Exchange-rate
legs off: immediate commodity part (`sens_7a`, RFS6) GDP +0.766; both parts (RFS7, plus `au_pcib_theta=0`) GDP +1.059, RER −0.62.
So the sign of the long-run GDP gain depends on the mining-capacity channel; the appreciation subtracts. This is a strip, not an
aggregate model. **Test:** report RFS4's GDP path at Q20/Q40/Q80/Q200 and a contribution split (resource exports, inventories,
non-mining) in R0 and MCE (`DEV_MCE=1 DEV_PATCH=research/audits_reviews/rdp_feedback_2026-12-02/patches/sens_7b_mining_strip.py`).

## 246. 'Monetary unemployment is a lower bound' — PAPER-ONLY (low)

The lower-bound sentence comes from disclosure 1 (auspac/scenario/DISCLOSURES.txt, numbered 1), written when R0 and HY were below
the band (WTL1: +0.067 / +0.114 / +0.071). On 547db: +0.1156 / +0.1950 / +0.1228, all inside 0.11..0.22 [stated]. The basis is
stale; disclosure 1 also needs the update (principal's file).

## 263. Monetary GDP trough timing — PAPER-ONLY (low)

AUSPAC's own trough quarters: R0 Q10 (`auspac-q10`; dev panel 10), MCE Q8, HY Q10 (quarter 1 = impact), so R0 and HY are 9
quarters after impact. The paper's "quarter 9" for R0 is the archived certificate's quarter (`cert-q`). Magnitude claim stands.

## 319. Two dates for the R0 GDP trough — PAPER-ONLY (low)

As 263: `-0.3235 @Q9(cert-q,auspac-q10)`; the value is AUSPAC's at Q10, the Q9 label is the archived model's
(class_table_probe.m:577-581). Table 16 (generated) is right; the prose is typed and wrong.
