<!-- model-sha1: 1e12cb495806 (L159A + NL4-E1 provisional) | written 2026-09-27, BEFORE any wave-1 build | register §1.-652 onward -->
# Pre-registration: NL4 wave 1 (E3 → E2a → E2d; E4a DEFERRED — see the end), each stacked on NL4-E1

The specs govern:
- `specs/SPEC_NL4-E3_E4.md` (E3, E4a) and `specs/SPEC_NL4-E2.md` (E2a, E2d);
- rulings R114–R116 (§1.-651);
- the Tier 0 BUILD verdicts (§1.-652).

This file adds the order, the per-row gates and the binding W3e risk, all stated before any build.

## Order and why
1. **E3** comes first because it has the largest R0-indicative W3e bound (ε 1.96 %, |Δρ| ≤ 7.8e-4 on HH_COR).
2. **E4a:** no direct W3e bound (GE only).
3. **E2a:** direct via S → FW → WEALTH, small loading.
4. **E2d** comes last because it is the most dangerous: its largest arm ratio is **84 % on eps_tot_perm**, which is W3E-R's own shock, and it reaches HH_COR's target at unit weight.

## Per-row gates (a failed gate STOPS the chain at that row; earlier rows stand)
- apply, then the pilot, judged by its log;
- Check H;
- the row's own control, printed in the pilot log: C-E3 / C-IAD / C-E2a / C-D;
- C-PV, **except E2d**, where only consumption's parameter file may move (au_consumption_tar_const, the drift/AR, h_pac consumption entries);
- **C-HY** (`LR_REGIMES=MCE,HY LR_ARMS=eps_c` lr_probe) true;
- the 16-arm mini: 0 new kill-class rows under R75/R96/R99, and every arm solves;
- **gates-only W3E-R, all hosts PASS.**

**If a row fails W3E-R at its gates-only step, that row is REVERTED at once.** The phase battery then runs on the rows before it (bisection by construction).

## W3E-R, HH_COR (the binding host)

| row | record before | prediction |
|---|---|---|
| E1 | 0.99198 (L159A) | 0.99210 (measured, gates-only) |
| E3 | | within +7.8e-4 of the row before [I, R0-indicative ε]; **a FAIL is plausible and is not re-read** |
| E4a | | within ±5e-4 [I, GE only; not bounded] |
| E2a | | within ±3e-4 [I] |
| E2d | | **no prediction**; the gate decides. A FAIL is the pre-registered expectation of risk |

- ρ̄ = 0.99288; the bar is never restated.
- Other hosts keep margins of 0.0066 or more; each within ±1e-3 [I].

## Disclosures fixed now (not kills)
- **E4a:** the D6 launch rebase is NOT built. `twin_baseline.m` is outside the spec's file list. The residual no-shock Q1 imports-target step equals Δconst, with ecm·Δconst = −2.57e-4 (the T0). **C-YNMD:** the histories of AU_YHAT_NM_DEM / AU_Q_NM_DEM_L move through the M5 fixed point; the spec bounds max|Δ| at 1e-3, and a breach STOPS the row. `probes/bgp_probe.m` (hand-run) will error after E4a because it reads `w_iad_*`; this is disclosed.
- **E2d:** its consumption.m Δconst assert is a literal against the pre-row constant. It may fire spuriously if an earlier wave-1 row moved the consumption OLS inputs; the verifier's read decides.
- **Coverage:** E3 takes yhat_dom/yhat_nm from PORT to PARTIAL (COVERAGE 154 → 152), the principal's relabel at landing. The others do not move the count.

## Amendment (before any build, after the verifier's STOP on the stacked diffs)
- **E4a is DEFERRED from wave 1.** R116 makes the RW1c launch rebase a term of E4a (|ecm·Δconst| = 2.57e-4 ≥ 1e-4), and building it touches `twin_baseline.m`, which is outside E4a's spec file list. The E4a apply script also still needed the `N_iad_tw` removal (a Check X S2 +1 otherwise). E4a returns as its own row with both fixed.
- **E3's C-E3 now applies the history law's `fin()` convention** (the verifier's STOP 2: AU_IB_M ends 2025Q4 while the panel runs to 2026Q1).
- **E2a's arm-L bar is confirmed against HISTORY** (the verifier's flag): u on history ∈ [0, 1.097], 1+u ∈ [1.0, 2.10] (no singularity), and the recursed history wedge peaks at 0.141 ≫ the 1.152e-3 bar. Disclosed: at u ≈ 1.1 the exact form halves the linear transfer response, so it is a material respecification at large fiscal gaps.
- **Order: E3 → E2a → E2d**, one chain per row, adjudicated and committed before the next.
