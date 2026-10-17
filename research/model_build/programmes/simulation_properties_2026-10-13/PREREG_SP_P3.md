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
