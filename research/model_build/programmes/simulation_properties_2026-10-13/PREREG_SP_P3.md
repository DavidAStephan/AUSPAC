<!-- model-sha1: f81e1a31c3aa34e62c641a381ecfdb2c52ff2236 | repo-head: 9d6e35b | flags:  | written: 2026-10-18 -->
# PREREG SP.P3 — the core price's HISTORY becomes the market GVA deflator (clone; principal R267: "Swap the history first")

Written 2026-10-18 before any run. Record f81e1a31c3aa. **The ruling this touches:** register §1.-245(7) ruled the DFD deflator the PERMANENT substitute
for the non-mining VA deflator (`auspac/data/build_dbase.m:188-207`) on the premise that "no quarterly AU non-mining VA deflator exists to acquire",
and on a test: the non-mining CES σ re-estimated with only the deflator changed (`data/pac_blocks/results_ces_nm_deflator_retest.txt`: DFD σ 0.545,
t 12.9, GATE-1a PASS; GDP IPD 0.12, FAIL). SP.P1d removed the premise (`data/au_industry_deflators_q.csv`, now from 1992Q3). This row carries the
same test; a clone is a measurement — any live change returns to the principal with it.

**Change (clone only, `apply_SP_P3.py`).** `build_dbase.m:224-225`: AU_PQ_NM's history = `defl_market` (the market-sector GVA deflator: GVA less
mining, agriculture, non-market, dwellings; 2023-24 = 100) instead of `dfd_ipd`. Nothing else.

**Measures.** (M1) `tools/sp_p3_ces_retest.m` — a copy of `data/estimate_ces_nm_deflator_retest.m` with the market GVA deflator added as a fifth
candidate (output `evidence/sp_p/sp_p3_ces_retest.txt`; the original script and its result file untouched): σ_lvl, t, DW, R², σ_FD and the
GATE-1a verdict (σ in [0.4, 0.6] and DW > 1.5 or σ_FD in [0.1, 1.5]). (M2) the clone chain `tools/sp_p3_clone.sh`: pilot ALL PASS (WALL 1
history replication), C1 no declaration change, Check RC PASS, the PF leg (W3e, PF GATES, HY TIER 1) and Check MF, the mini (no new row outside the
pinned-open set and the R96 family); the pilot's block reports beside the record's for the price, wage and CPI blocks (native fits); (M3) SP.P0
re-run on the clone (from the clone's pre-prices snapshot; same grid, forms and rules as PREREG_SP_P0.md).

**Reading.** M1 decides §1.-245(7)'s own question on the new series: GATE-1a PASS → the market GVA deflator meets the test the DFD was chosen by.
M2's walls are bars (a failure stops the chain → the principal). M3 is read by SP.P0's rules. All three go to the principal with the R196 question.

## Addendum A (2026-10-18, after M1's first run, BEFORE reading its market row) — M1's control fails; one repair, then stop
`evidence/sp_p/sp_p3_ces_retest.txt`: every candidate, the DFD included, gives σ ≈ 0.008 (the record's DFD 0.545) — the test no longer reproduces
itself, so NO row of it is read. Cause found: the script fills missing WPI quarters with AWE LEVELS (`log_W(nan_wpi) = awe_lvl`, ~2 log points higher:
WPI 4.2–5.0, AWE 6.3–7.3 in `archive/supply_data_sector.mat`), a level break that dominates the regressor; that archived input was rebuilt on
2026-07-28, after the June test. **M1′ (fixed now):** WPI only (no AWE fill; the sample where WPI exists); control: the DFD row must reproduce σ 0.545
within ±0.05 (and the GDP IPD must FAIL GATE-1a, as recorded). If the control fails, M1 is reported as NOT MEASURABLE on today's data and is not
redesigned again; the market row is read only if the control passes.

## Addendum B (2026-10-18, after M1′) — M1 NOT MEASURABLE on today's data
`evidence/sp_p/sp_p3_ces_retest_wpi.txt`: the control misses its bar — the DFD gives σ 0.472 (t 11.6) against the recorded 0.545 ± 0.05 (off by 0.073);
the GDP IPD FAILS GATE-1a as recorded (0.134). By the rule M1 is not measurable and is not redesigned again; its market row (σ 0.307, t 9.0, outside
the [0.4, 0.6] band; FD σ 0.44) is printed, NOT read as evidence for or against §1.-245(7). [inferred] The archived sector panel was rebuilt after the
June test (2026-07-28), so the June number cannot be reproduced from the current inputs even without the AWE splice.

## Addendum C (2026-10-18, after the clone) — every bar passes; on the VA price the speed IS identified
`evidence/sp_p/clone_p3/` (clone joint blob bd4c3f830b59): pilot ALL PASS (WALL 1 included); C1 no declaration change; Check RC PASS; W3e TRUE (witness
8.27e-3), PF GATES ALL WALLS PASS, HY TIER 1 PASS, Check MF PASS; mini (9 arms incl. eps_pQ_nm): two NEW rows, both R96-family inside the 3× cap —
MCE eps_pibar_au AU_IG −0.0110 and AU_YSTAR_L −0.0108 (disclosures); pinned rows WORSEN (OPEN-KNOWN, disclosure only under check_lr_neutrality's
rule): MCE eps_pibar_au AU_KB_NM −0.0603 (pinned −0.0332), AU_K −0.0314 (−0.0138), K_over_YSTAR −0.0206 (−0.0133), MCE eps_pibar_perm AU_KB_NM +0.0959
(+0.0703); HY eps_pibar_au AU_IB and RER no longer fail. Block native fits: price EC still 0 (NLS), L1 0.11 (was 0.78), ULC leg +0.019 (was −0.121).
**M3 (SP.P0 on the clone, `sp_p3_p0_pacnls.txt`), ex-2020/21:** (R) EC 0.080, 95 % 0.040..0.120 (INTERIOR, excludes zero → IDENTIFIED), L1 0.00
(−0.15..+0.15); the record (0.2577, 0.3037) REJECTED, LR 55; wage-gap 0.221 (t 1.92; 0.3488 NOT rejected, t −1.11), rer −0.0164 (t −2.60, WRONG-signed),
demand −0.0207 (t −1.02; the calibrated 0.1544 rejected), Δ user cost −0.0027 (t −2.39, WRONG-signed); BIC −1073.08. (F) FR-BDF's set: EC 0.05
(0.01..0.10), L1 0.05, BIC −1071.51. Full sample (R): EC 0.04 (0.002..0.08, the lower edge), L1 0.05. By SP.P0's rules: an identified EC candidate 0.08
and L1 0.00 → the principal with an R0 knock-out before a clone; no leg adopted (wage keeps 0.3488; rer and user cost wrong-signed; demand → the
principal, as disclosure 3).

## Addendum D (2026-10-18, BEFORE the knock-out) — R268
The principal ruled **R268**: the history swap and the estimated speeds (EC 0.08, L1 0.00) go through ONE clone; the legs keep their record values
(the wage leg is not rejected; the others are disclosed). First the R0 knock-out on the SP.P3 clone (`tools/sp_p4_knockout.m`, h from the clone's P0
grid `evidence/sp_p/clone_p3/sp_p0_pacnls_H.mat`): the clone's control (ported 0.2577 / 0.3037), the AU estimate (0.08 / 0.00) and FR-BDF 2026
(0.05 / 0.20, diagnostic); arms eps_i, eps_g, eps_pQ_nm, eps_s, eps_pibar_au; measured: the core price level (peak % and at Q40 — the level
round-trip of disclosure 17) and GDP. Then the combined clone (`apply_SP_P3.py` + `apply_SP_P4.py`: prices.m sets 0.08 / 0.00 after the port and
before the re-mint; pf_termpe prose re-derived), Check MF and the PF leg FIRST (the price host is an MCE host), then C1, Check RC, the mini; then the
principal.

## Addendum E (2026-10-18, after the combined clone) — every wall passes; ONE mini row would KILL D0 by the R99 cap
`evidence/sp_p/clone_p4/` (clone blob 192825dc73c1): pilot ALL PASS; C1; P1 (0.08 / 0.00); Check RC PASS; W3e TRUE (8.48e-3), PF GATES ALL WALLS PASS, HY TIER 1
PASS, Check MF PASS (the re-derived prose); the knock-out control row on the combined clone equals the P3-grid row at (0.08, 0.00) to print precision
(the mint check). Mini (9 arms incl. eps_pQ_nm): **R0 eps_pibar_au AU_NFA_GDP +0.3542 (tol 0.05), MOVING** (Q(T/2) 0.647, Q(T−40) 0.645) — an R96-family
object whose R99 cap is the record's own LR_REF +0.347878 (`auspac/aux/lr_pin.txt:135`; the record's verdict CONVERGING: 0.724 → 0.642 → 0.348):
0.3542 > 0.3479 + 1e-6 → under check_lr_neutrality.py's rule a NEW FAILURE, a D0 KILL at the landing battery (worse than the record by 0.006, 1.8 %).
The history-only clone (SP.P3) did not fail it; the slower price speed tips it. Also R96-family new rows inside the cap (MCE eps_pibar_au AU_IG −0.0108,
AU_YSTAR_L −0.0106) and pinned rows worse (MCE AU_KB_NM −0.060, AU_K −0.031, K_over_YSTAR −0.020; eps_pibar_perm KB_NM +0.091) — disclosures.
**The chain stops here (a pre-landing kill); the re-judgement is the principal's.**

## Addendum F (2026-10-18, BEFORE the run) — R269: the T = 300 test
The principal ruled **R269**: the T = 300 test first, then the re-judgement (the R203 / R253 precedent). Test: `MINI_ARMS=eps_pibar_au MINI_REGIMES=R0
MINI_T=300 run_mini.sh` on the combined clone (blob 192825dc73c1) and on a scratch copy of the record (blob f81e1a31c3aa). Bar (fixed now): the clone's
R0 AU_NFA_GDP at T = 300 inside its tolerance (0.05) OR no worse than the record's own T = 300 value, with |Q(T)| < |Q(T−40)| and no MOVING verdict; the
record's row printed beside it.

## Addendum G (2026-10-18, after the T = 300 test) — the bar is met
`evidence/sp_p/clone_p4/t300.log`: R0 eps_pibar_au AU_NFA_GDP at T = 300 — clone +0.0482 (inside tol 0.05), CONVERGING, Q(T−40) +0.1126 → Q(T) +0.0482;
record +0.0503 (just outside), CONVERGING. The clone is no worse than the record (slightly better). AU_K, AU_KB_NM and RER pass at T = 300 on both.
The T = 200 row is a slow-mode row still converging at the horizon (the R203 / R253 class). To the principal for the re-judgement.

## Addendum H (2026-10-18, after SPP4L1, BEFORE the history-only landing) — R271
SPP4L1 (the combined row) was KILLED on D0 (the re-judged NFA row) and D3 (NEW: R0 eps_eff_bar real exchange rate −0.0793 @Q2 vs the class sign +; §1.-897).
The principal ruled **R271**: revert (done: `git checkout -- auspac/`; the record's pilot re-run to rebuild the ignored databases, blob f81e1a31c3aa, gate
ALL PASS, Check RC PASS, the tree clean), then land the HISTORY SWAP ALONE (SP.P3, its clone passed every bar, Addendum C) with the ported price speeds
kept and their rejection on the new history disclosed (LR 55; the AU estimate EC 0.08, 0.04..0.12). Live chain `tools/sp_p3_live.sh`: apply_SP_P3.py →
pilot (blob = the SP.P3 clone's bd4c3f830b59) → export → Check RC → battery SPP3L1. Any kill stops the landing. Its D3 row shows whether the efficiency-shock
RER sign was the speed's doing.

## Addendum I (2026-10-18, AFTER SPP3L1, R272) — the D3 row is fixed on the actual data; diagnosis first
SPP3L1 killed on D3 (R0 eps_eff_bar real exchange rate −0.0968 @Q2; §1.-899). The principal ruled **R272** (§1.-900): the history stays the actual data;
the model is calibrated or re-specified. Diagnosis (no model change): `tools/sp_p5_rer_decomp.m` — the R0 eps_eff_bar response of AU_S_GAP + AU_S_BAR
(the class leg, shock_legs.m:86) decomposed into the drivers of AU_S_GAP's law (consumption_joint.mod:2389: own lag, UIP present value, terms of trade,
the inflation differential au_s_pi·(PI_GAP − PI_US_GAP), NFA) plus AU_S_BAR, on the record (scratch copy, blob f81e1a31c3aa) and the live swap
(bd4c3f830b59). [inferred, to be measured] The early negative lobe is the inflation-differential term (au_s_pi = 1 on the record [superseded]) — a nominal-PPP term in a law
whose history is the nominal TWI (audit H6) — deepened by the larger CPI fall on the VA-price history. The fix is chosen after the measurement.

## Addendum J (2026-10-18, after the decomposition, BEFORE the Tier 0) — the cause, and the actual-data fix (audit H6)
`evidence/sp_p/sp_p5_decomp_{record,swap}.txt` (R0 eps_eff_bar, the class probe's arm): the early negative lobe is ENTIRELY the inflation-differential
term au_s_pi·(PI_GAP − PI_US_GAP) of AU_S_GAP's law (Q1: −0.0302 record, −0.0726 swap; PI_GAP falls more at impact on the VA-price history); the UIP,
terms-of-trade, NFA and S_BAR terms are negligible; the swap's lobe (−0.097 @Q2) exceeds the later positive one (+0.075 @Q8) → the sign flips. That
term is a NOMINAL-PPP term (higher domestic inflation depreciates) in a law whose history is the NOMINAL TWI (audit H6) while the model reads it as the
REAL exchange rate. Under R272 the fix is the actual real-rate history. **Tier 0 SP.P6 (`tools/sp_p6_rer_t0.py`, `evidence/sp_p/sp_p6_rer_t0.txt`;
no model change):** RBA F15 real TWI (`FRERTWI`, downloaded 2026-10-18 to `data/abs_rba/rba_f15_real_exchange.csv`), S_real = −100·(ln FRERTWI − its
panel mean) (the model's sign: negative = appreciation); OLS of S on [S(−1), 100·PV_I_UIP, PCOM − PCOM_BAR, PI_GAP − PI_US_GAP, const], on the real
and (beside it) the current nominal history, 1993Q2–2026Q2, ex-2020/21 dummies primary. **Rule (fixed now):** on the real history a coefficient is
estimated iff |t| ≥ 1.96 (R89); otherwise the ported value is kept unless theory sets it — for a REAL-rate law the direct inflation-differential term
has no theory sign, so an insignificant au_s_pi is set to ZERO (disclosed). The candidate then goes to an R0 knock-out on the live swap (efficiency,
monetary — the fx_ok wall: s_gap < 0 on a tightening —, FX and terms-of-trade arms) before the principal.

## Addendum K (2026-10-18, after the Tier 0, BEFORE the knock-out)
`evidence/sp_p/sp_p6_rer_t0.txt` (corr real vs nominal history 0.93; T 132): on the REAL TWI, ex-2020/21 — rho 0.980 (t vs ported 0.775 +10.7), a_uip
−3.37 (t −2.72, WRONG-signed: a higher rate path would depreciate; never adopted — it would contradict the fx_ok wall), a_tot unidentified (the ToT gap
is zero on history), **a_pi −0.94 (t −1.57: insignificant; the ported +1 rejected, t −3.25) → by the rule a_pi = 0**. The nominal history gives a_pi
−0.53 (t −0.87). Knock-out `tools/sp_p6_knockout.m` on the live swap (bd4c3f830b59): control; a_pi 0; a_pi 0 + rho 0.98 — RER (class leg) peak, lead
lobe, Q12, GDP, PI_GAP on eps_eff_bar, eps_i (fx_ok: the RER must appreciate), eps_s, eps_tot_perm, eps_pibar_au. A diagnostic (the companions are not
re-minted); the principal decides before any clone.

## Addendum L (2026-10-18, after the knock-out) — a_pi = 0 restores the class sign; rho 0.98 is drastic
`evidence/sp_p/sp_p6_knockout.txt` (R0, the live swap): control — eps_eff_bar RER −0.0968 (Q2); eps_i −0.559 (fx_ok holds); eps_pibar_au −0.594.
**a_pi = 0** — eps_eff_bar RER **+0.0241 (Q10), the class sign**; eps_i −0.487 (appreciates: fx_ok holds); eps_tot_perm −2.12 (≈ unchanged); eps_pibar_au
+0.145 @Q32 (was −0.594; NO class band exists for that arm, class_bands.txt:221; MCE and HY already depreciate, +0.48 / +0.53); GDP and PI_GAP ≈ unchanged.
**a_pi = 0 + rho 0.98** — eps_eff_bar +0.0805 (Q30); eps_i −1.131 (twice the control); eps_s still −7.39 at Q12 (no reversion); eps_tot_perm −1.84 at Q1.
By the pre-registered rule rho would be ESTIMATED (0.98, t vs ported +10.7); the knock-out shows it makes the real exchange rate nearly a random walk.
The principal decides (with R272: the S_GAP history should be the actual real TWI too — audit H6).

## Addendum M (2026-10-18, BEFORE the clone) — R273
The principal ruled **R273**: the exchange rate's history becomes the actual REAL TWI (RBA F15), au_s_pi = 0, au_s_rho 0.775 kept (CALIBRATED against the
F15 estimate 0.98, disclosed), au_s_uip kept (its F15 estimate is wrong-signed). `apply_SP_P6.py` on top of SP.P3 (the live tree already holds SP.P3,
uncommitted). Clone `tools/sp_p6_clone.sh` from the live tree: pilot ALL PASS (WALL 1), C1 no declaration change, P1 au_s_pi = 0 in the joint, Check RC,
the PF leg (W3e, PF GATES, HY TIER 1 — its FX legs) and Check MF, the mini (+eps_s, eps_eff_bar is not an LR arm), and the R0 knock-out control row
(tools/sp_p6_knockout.m) on the clone: eps_eff_bar RER with the class sign, eps_i RER appreciating. A bar failure stops the chain → the principal.

## Addendum N (2026-10-18, after the SP.P6 clone) — every bar passes
`evidence/sp_p/clone_p6/` (clone blob 2542ec494c63, on top of SP.P3): pilot ALL PASS; C1; P1 au_s_pi 0; Check RC PASS (YUP −0.0192 → −0.0348); W3e TRUE (8.82e-3),
PF GATES ALL WALLS PASS, HY TIER 1 PASS, Check MF PASS; mini: only pinned-open rows and the two R96 rows inside the cap (MCE eps_pibar_au AU_IG −0.0103, AU_YSTAR_L
−0.0101); no NFA failure. R0 knock-out on the clone (its 'control' row is the clone's own law, a_pi 0): eps_eff_bar RER +0.0247 @Q10 (THE CLASS SIGN), eps_i
−0.488 (fx_ok), eps_pibar_au +0.145 (agreeing with MCE/HY), GDP unchanged. To the principal for the live chain (SP.P3 + SP.P6 together).

## Addendum O (2026-10-18, after SPP6L1, BEFORE the grid) — D3 lost the cost-push RER sign; an a_pi window?
SPP6L1 (`auspac/ledger/SPP6L1.done`): D0 no new failure (R96 rows inside the cap; HEALED HY AU_IB, HY RER, MCE AU_HH_COR, MCE AU_Q_NMK_L), D1, D2′, D5 PASS,
D2 26 / 25 / 25 (+2 / +1 / +2; two NEW beyond-2× cells, eps_tot_perm GDP R0 and MCE, not implausible), **D3 KILL: eps_pQ_nm real exchange rate R0 −0.0179
@Q6 (record +0.4503) and HY −0.0519 (+0.4229)** — class AGREE+ on ONE source (ECB-BASE +0.59, class_bands.txt:136), whose mechanism is a REAL-rate UIP
(higher inflation lowers the real rate → depreciation); the removed a_pi term was AUSPAC's crude stand-in for it. The efficiency shock needs a_pi small,
the cost-push shock needs it positive. **Grid (R0, the live tree, no model change; `tools/sp_p6_apigrid.m`):** a_pi in {0, 0.1, …, 1}: the RER (class
leg) peak and its sign on eps_eff_bar (+0.01 permanent) and eps_pQ_nm (sign-only, any positive impulse). Reading: a window where BOTH peaks are positive in
R0 is a calibration candidate (R272) for the principal; no window → the real-rate UIP re-specification (comparison candidate 6) or a re-judgement.

## Addendum P (2026-10-18, after the grid) — a window exists: a_pi 0.1–0.5 (R0); 0.1–0.2 inside the AU 95 % interval
`evidence/sp_p/sp_p6_apigrid.txt` (R0, the live tree with P3 + P6): eps_eff_bar RER peak positive for a_pi ≤ 0.5 (0.0 +0.0247, 0.2 +0.0340, 0.5 +0.0496;
from 0.6 the negative lead lobe dominates); eps_pQ_nm RER peak positive for a_pi ≥ 0.1 (0.0 −2.00, 0.1 +3.94 per unit impulse). Both class signs hold for
a_pi ∈ [0.1, 0.5]. The F15 estimate −0.94 (s.e. 0.597) has a 95 % interval −2.11 .. +0.23, so a_pi 0.1–0.2 satisfies both the class signs and the data.
HY is not measured by the grid (the battery measures it). To the principal.

## Addendum Q (2026-10-18, BEFORE the landing) — R275: a_pi calibrated at 0.2, straight to the live chain
The principal ruled **R275**: au_s_pi = 0.2, CALIBRATED (disclosed). `apply_SP_P6b.py` on the live tree (which holds P3 + P6, uncommitted). LEAN: no separate
clone — the change is one calibrated parameter inside a measured window, the live tree is uncommitted and revertible, and the landing battery runs every bar a
clone would (pilot gate, PF walls incl. W3e and HY TIER 1, the full LR probe, D2/D3). Live chain `tools/sp_p6b_live.sh` → pilot → export → Check RC → battery
SPP6BL1. Any kill stops it → the principal.
