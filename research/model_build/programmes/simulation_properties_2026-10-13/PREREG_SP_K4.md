<!-- model-sha1: 88479fdc3db3e0a72fc9573d69543fcb6b8dcc37 | repo-head: 371766d9 | written: 2026-10-15 -->
# PREREG SP.K4 — business investment: FR-BDF 2026's accelerator form, the capital-gap pull off (R242)

Written 2026-10-15 before any run. Ruling R242 (§1.-857): EC stays 0.096; the accelerator moves from `au_binv_ygap·ΔYHAT_NM_DEM(−1)` to
FR-BDF 2026's β3·(Δdf_t − Δdf̄_t), df = ln(C + I_H + G + I_G + X) (final demand excluding business investment, contemporaneous; WP 1044
eq. 46), at the full-sample estimate (0.77 with an HP trend, pandemic quarters included); `au_binv_kacc` → 0. L1 0.33 (R240), L2 0.11 kept.

## Tier 0 (tool `tools/sp_k4_t0.m`, output `evidence/sp_k/sp_k4_t0.txt`, token `SP_K4 T0: DONE`; the live record, no model change)
FR-BDF's df̄ is an HP trend, which a simulation model cannot carry. The model-consistent trend is **potential output growth ΔAU_YSTAR_L**: on
the balanced-growth path every real demand component grows with potential, so the leg is zero there and a permanent supply shift does not
leave a permanent investment-growth bias (the block's own history, §1.-188: a trending demand object in this host becomes a constant bias).
Measured at EC 0.096, L1 0.33, a_k 0, L2 free, the K0b h grid (asserted to the live record):
- the coefficient on (i) Δdf − Δdf̄_HP (the ruling's object), (ii) **Δdf − ΔAU_YSTAR_L (the implemented form)**, (iii) Δdf − mean(Δdf),
  each on the full sample (the ruling's sample) and ex-2020/21 (+ the 2007Q1 dummy, K0c's D7);
- mean and sd of Δdf − ΔAU_YSTAR_L on history (a non-zero history mean is absorbed by the host residual on history and does not enter the
  simulation's balanced-growth path; it is reported).
**Rule (fixed now):** the implemented coefficient is form (ii)'s full-sample estimate. If it lies outside 0.77 ± one standard error of
itself, or is insignificant (|t| < 1.96), the build STOPS and the principal is told before the clone.

## Build (clone chain, lean battery — SP.G's sequence)
`apply_SP_K4.py --root`: in `blocks/business_inv.mod` the host leg `au_binv_ygap*diff(AU_YHAT_NM_DEM(-1))` becomes
`au_binv_df*(diff(log(AU_DF)) - diff(AU_YSTAR_L))`, a new block-level observed AU_DF (its history built in `business_inv.m` from the five
components) and its identity `AU_DF = AU_HH_COR + AU_IH + AU_G + AU_IG + AU_X` (summed chain volumes, disclosed); `au_binv_df` reported under
an ESTIMATED header with its sample; `au_binv_kacc = 0` reported as CALIBRATED (R242; the ported lambda_kacc no longer read); the native
NLS's free parameter list swaps `au_binv_ygap` for `au_binv_df`. Pins and guards repinned as each requires (provenance, structure S2,
host roots, belief fidelity, three-regime).
**Clone bars (R0, the knock-out tool's arms; calibrated on the control = the record):** the clone pilot ALL PASS; C1 shows exactly the
intended declaration changes; Check RC PASS; the R0 no-shock path's mean(Δdf − ΔAU_YSTAR_L) over Q100–200 below 1e-4 in absolute value
(the balanced-growth check, control: the record's same statistic printed); every arm solves; the mini (LR rows) shows no new open row. No IRF
bar: the investment responses are the measurement, read against the class bands as warnings. Then the live chain (pilot, export,
recalibration, one landing battery, landing examples, sector probe, hand acts, guard sweep). A KILL reverts.

## Addendum A (2026-10-15, after the Tier 0, BEFORE the build) — R243
The Tier 0 (`evidence/sp_k/sp_k4_t0.txt`) STOPPED the build by the rule above: form (ii) (potential-growth trend) 0.37, t 0.79. The principal
ruled R243: the CONSTANT trend (form (iii): 0.78, t 2.20), carried in the model at its own balanced-growth rate `au_g_y/100`, so the leg is
zero on the balanced-growth path. Before the build the tool re-runs with form (iv) Δdf − au_g_y/100 (exactly the implemented object); its
full-sample estimate is the implemented `au_binv_df`, under the same rule (inside 0.78 ± its s.e. and |t| ≥ 1.96, else STOP and tell).

## Addendum B (2026-10-15, after the clone chain, BEFORE the T=300 test) — R245
The clone (`evidence/sp_k/clone/clone_chain.log`) passed the pilot, C1, P1, Check RC, the BGP check (−1.5e-5) and T0, and failed ONE bar: the
mini shows a new open row, LR3 MCE eps_g AU_G Q(T) −0.0115 (tol 0.01; the record's row −0.0092 CONVERGING; the clone's path −0.0158 / −0.0202 /
−0.0115 at T/2, T−40, T). Under this prereg that is a KILL of the clone. The principal ruled R245: test at T = 300 first (the R203 precedent),
then re-judge. Test: `MINI_ARMS=eps_g MINI_REGIMES=MCE MINI_T=300 run_mini.sh` on the clone AND on a scratch copy of the record (the control;
a mini rewrites the LR report, so never on the live tree). Bar (fixed now): the clone's row inside 0.01 at T = 300 with |Q(T)| < |Q(T−40)|
(still shrinking, not a level); the control's same statistics printed beside it. Outcome goes to the principal for the re-judgement.

## Addendum C (2026-10-15, after SPK4L1, BEFORE the second T=300 test) — R247
The live landing battery SPK4L1 (`auspac/ledger/SPK4L1.done`) scored D0 KILL on ONE new row outside the R96 family: LR3 eps_pibar_au HY AU_IB,
dev@T −0.0116 (tol 0.01), MOVING (dev@T−40 −0.0272); the clone's mini never ran eps_pibar_au. The revert (`git checkout -- auspac/`) was blocked
as irreversible and is the principal's to approve; the principal ruled R247: test at T = 300 first, then re-judge. Test:
`MINI_ARMS=eps_pibar_au MINI_REGIMES=HY MINI_T=300 run_mini.sh` on the SP.K4 clone (joint blob f1b47f88, identical to the live tree's) and on
the record's scratch copy (control). Bar (fixed now): the clone's AU_IB row inside 0.01 at T = 300 with |Q(T)| < |Q(T−40)|; the control's
AU_IB, and both copies' AU_K / AU_KB_NM rows (the pinned family siblings), printed beside it.
