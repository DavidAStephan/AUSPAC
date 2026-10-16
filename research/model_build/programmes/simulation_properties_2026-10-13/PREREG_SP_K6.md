<!-- model-sha1: f1b47f881a563bf4f97c5643e11876894d6a724e | repo-head: 43f6b32e | written: 2026-10-15 -->
# PREREG SP.K6 — the business-investment target's scale: actual output in the target (principal: "ok try the target-scale test")

Written 2026-10-15 before any run. Record f1b47f881a56 (SPK4L1). Both references put ACTUAL output in the investment target at unit elasticity
(FR-BDF eq. 63/44: market value added q_t; ECB-BASE eq. 13: GDP); AUSPAC's target `AU_IB_NM_TARGET = AU_IB_NM_O + σ·RKB(−1)` scales on trend
effective labour supply (AU_ELS_L). Writing q = q̄ + q̂, the row ADDS a cyclical output gap to the target, φ·GAP(−1); the trend part, the
growth-neutrality term and the expectation components are unchanged (the belief component AU_IB_NM_HAT already carries the non-mining gap,
FR-BDF eq. 64's split). SP.K2 (on the earlier record) found the data indifferent (BIC within 0.5, φ −0.93 s.e. 2.05).

## Tier 0 (tool `tools/sp_k6_t0.m`, output `evidence/sp_k/sp_k6_t0.txt`, token `SP_K6 T0: DONE`; the live record, no model change)
The K0b h grid (asserted to the live h), EC profiled with L1 0.33 (R240); legs L2 and the final-demand accelerator (free, on Δdf − its history
mean, R244's fit convention); ex-2020/21 dummies primary, the full sample beside it. Candidates GAP: (a) AU_Y_GAP (GDP vs CES potential, the
ECB-BASE object), (b) AU_YHAT_NM (the model's non-mining gap state), (c) the actual non-mining VA gap AU_YHAT_NM_DEM/w_qn_nm (FR-BDF's object).
For each: history mean and linear drift per quarter (a level target cannot carry a trending object: the record's own comment measures (c)
walking −10.85 pp); the profile with φ = 1 (EC optimum, interval, BIC vs the record) and with φ free (φ = γ/EC, t vs 0 and vs 1).

**Rule (fixed now).** The build candidate is the BIC-best of (a)–(c) at φ = 1 among those whose drift is below 0.01 pp/q in absolute value
(a stationary object). φ is imposed at 1 (theory, both references) unless the free estimate rejects 1 (|t vs 1| ≥ 1.96), in which case the
principal is told. The fit is reported, not required (SP.K2: the data are indifferent): a candidate goes to the clone even if its BIC is not
better, because the principal asked for the theory test.

## Clone (lean; the SP.K4 sequence, with the lesson of §1.-861)
`apply_SP_K6.py --root`: the block's target gains `+ au_binv_qtar*GAP(-1)` with a new parameter `au_binv_qtar` = 1 (IMPOSED, disclosed),
GAP declared where needed. Clone bars: pilot ALL PASS; C1 exactly the parameter `au_binv_qtar` added (and GAP's declaration in the block if
new); P1 the joint target carries the term; Check RC PASS; the BGP check (no-shock R0 path: the term's mean over Q100–200 below 1e-4 in absolute
value); T0: the SP.K knock-out control row on the clone AND the clone with `au_binv_qtar` = 0 (which must reproduce the record's row to 1e-6:
the term is the only change); **the mini runs eps_pibar_au** as well as the default arms, eps_g, eps_i and eps_s (§1.-861's lesson), and shows
no new open row outside the R96 family. The R0 responses are the measurement (investment and GDP on every arm), read against the class bands
as warnings. The result goes to the principal before any live chain.

## Addendum A (2026-10-15, after the clone, BEFORE the combined clone) — R249, R250
The clone (`evidence/sp_k/clone_k6/`): pilot ALL PASS, C1 exactly +au_binv_qtar, P1, Check RC PASS; the BGP bar as written (|mean| < 1e-4)
is NOT met — the mean AU_Y_GAP over Q100–200 is −3.9e-4 on the clone AND on the record (the bar was never calibrated on its control; the
record's own no-shock gap carries it), so the term shifts the target's tail level by about −0.04 % — a disclosure, not a kill, and stated as
such to the principal after an earlier message said 'every bar'; T0 (qtar = 0 reproduces the record's row), and the mini's three failures are R96-family rows (HY AU_IB
−0.0108 vs pinned −0.0116; HY RER −0.0233 vs −0.0229; R0 RER −0.0190 vs the record's −0.0187). R0: investment on +100 bp −1.26 → −1.36, on G +0.72
→ +0.77. The principal ruled **R249** land SP.K6 and **R250** EC CALIBRATED at 0.07 (on the landed specification the AU interval is
0.002..0.070 and 0.096 is rejected, LR 8.5; §1.-863). The two go through ONE combined clone (`apply_SP_K6.py` + `apply_SP_K6b.py`,
`tools/sp_k6b_clone.sh`) with the same bars, plus: P1 au_ecm_pac_binv = 0.07 in the joint; T0's h-grid assertion at EC 0.07 (the clone's minted
h equals the K0b grid's at (0.07, 0.33)); the qtar = 0 run now isolates the EC change (no reproduction bar).

## Addendum B (2026-10-15, after SPK6L1, BEFORE the attribution test) — R251
SPK6L1 (`auspac/ledger/SPK6L1.done`) scored D5 KILL on two walls: the HY monetary exhibit's TIER 1 (voided by C-H7: check_mce_form S5 fails on
`pf_termpe.m` prose that still describes EC 0.096 — 0.0960→0.0700, half-life band 5.722→7.471, survival at 20 q 8.87→15.64 %) and PF wall W3e
(every host root passes, max 0.98896 vs 0.99288; the witness T* 320 vs 380 moved 1.26e-2 against 1e-2; the record 8.56e-3). D0 (6 healed), D1,
D2′, D3 pass; D2 23 / 23 / 22. The principal ruled R251: attribution test first. Test: the PF battery leg (`run_pf_battery.m`, landing tier) on
the SP.K6-ONLY clone (`scratchpad/spk6_clone`, EC 0.096, au_binv_qtar 1). Reading (fixed now): if W3e PASSES there (witness < 1e-2), the EC
change carries the witness miss; if it fails, the target term does. The pf_termpe prose is updated for whichever EC lands (an instrument fix,
the R224 class). Both go to the principal.

## Addendum C (2026-10-16, after the attribution test, BEFORE the EC-only clone) — R252
The attribution test (`evidence/sp_k/clone_k6/pf_battery_k6only.log`; the SP.K6-only clone, EC 0.096): W3e's witness 1.34e-2 (VOID; every root
passes) — the TARGET TERM carries the W3e miss (SP.K6+K6b 1.26e-2; the record 8.56e-3). The principal ruled **R252: drop SP.K6; test EC 0.07
alone**, approving the revert (done: the live tree is the SP.K4 record f1b47f88 again). EC-only clone `tools/sp_k6e_clone.sh`: `apply_SP_K6b.py`
(EC 0.07) + `apply_SP_K6c.py` (pf_termpe prose); bars: pilot ALL PASS; C1 NO declaration change; P1 EC 0.07 in the joint (numeric); Check RC PASS;
**check_mce_form.py exits 0**; T0 (the record and the clone); **the PF battery leg (landing tier): `PF GATES ... ALL WALLS PASS` with W3e true, and
`HYB PARITY ... TIER 1 STRUCTURAL WALLS PASS`**; the mini (with eps_pibar_au) shows no new row outside the R96 family. A bar failure stops the
chain and goes to the principal.

## Addendum D (2026-10-16, after SPK6EL1, BEFORE the T=300 test) — R253
The EC-only clone passed every bar incl. the PF leg (W3e 8.08e-3, HY TIER 1 PASS, Check MF PASS; §1.-868). The live landing battery SPK6EL1 scored
D0 KILL on ONE new row: LR3 eps_pibar_au R0 AU_IB, Q(T) −0.0091 (inside tol 0.01; the record −0.0095) but MOVING (Q(T/2) −0.0156, Q(T−40) −0.0238,
non-monotone; the record's row was CONVERGING). The clone's mini carried the same row as `MOVING HDEP`; the clone script collected only lines
containing FAIL and missed it (a script defect: D0 counts MOVING). The principal ruled R253: T = 300 test first. Test: `MINI_ARMS=eps_pibar_au
MINI_REGIMES=R0 MINI_T=300 run_mini.sh` on the EC-only clone (blob 101ee68e = the live tree's) and on a scratch copy of the record (HEAD's tracked
files over a copy of the tree). Bar (fixed now): the clone's R0 AU_IB inside 0.01 at T = 300 with |Q(T)| < |Q(T−40)| and no MOVING verdict; the
control printed beside it.
