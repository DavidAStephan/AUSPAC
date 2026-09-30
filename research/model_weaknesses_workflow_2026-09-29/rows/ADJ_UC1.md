<!-- battery L168A | model blob c3891d07eabd | written 2026-09-30 after the battery, before LAND/REVERT -->
# Adjudication: UC1 (MW4.1/MW4.2), au_rho_cg 0.85 → 0.975, battery L168A

Pre-registration: `PREREG_UC1.md` + Amendment 1. Standing clauses `dd_twin/aux/STANDING_CLAUSES.md` @ 0955470c980d.

## Digest (numbers only, read from the named artefacts)

**Per-row chain** (`evidence/uc1/uc1_chain.out`):

| gate | result |
|---|---|
| P1 pilot gate | ALL PASS |
| P2 Check H | PASS |
| Check T | PASS |
| P3 C-PV | PASS: only the seven allowed names moved; 0 of 1040 literals |
| P5 C-Q1 | Q1 ΔYER +0.0000 % |
| P4 recalibration | Check RC PASS (YUP −0.0295032, NADD −0.0064006) |
| P6 mini | 0 new kill-class rows, all arms solved |
| P7 | pf_phase2 PASS; gates-only ALL WALLS PASS |
| P-PUR (`auspac_ddform_uc1pur.csv`) | cost-push lobe 0.000 ≤ 0.294; mon_100bp lobe 0.000 ≤ 0.050: PASS |

Re-estimated in the block (disclosed before the build):

| parameter | before | after |
|---|---|---|
| au_rkb_i10y | 0.6314 | 0.7032 |
| au_rkb_ar_L1 | 0.3108 | 0.2281 |
| au_rkb_cgk | 0.6799 | 0.7616 |
| au_rkb_fisher | 0.6892 | 0.7719 |
| au_rkb_rpk | 1.7049 | 1.9097 |
| au_rkb_cit | 2.4356 | 2.7281 |

**⚠ Correction to the mini's reading (and to register §1.-705).** The mini runs 4 of the 16 LR arms (`eps_eff_bar`, `eps_pibar_perm`,
`eps_pop_bar_B`, `eps_s`). Its "28 HEALED" rows are all on arms it did not run: `mini_score.py` counts an absent pinned row as healed
("row set shrank"). They were NOT healed. §1.-705's heal claim and its `[inferred]` cause are withdrawn.

**Battery L168A** (`dd_twin/L168A.done`, scoreboard of 08:19; every artefact stamped inside the battery):
- **D0 OPEN, no new failure.** 33 standing rows, each with its owner. LR1/LR2 PASS in all regimes. LR3 R0 9 / MCE 10 / HY 12; LR4 HY 2
  (R143).
  - 4 R96 family siblings DISCLOSED at 1.19–1.34× tol, inside the 3× cap: eps_pibar_au/HY/Q_NMK_L, MCE/G, MCE/Q_NMK_L, R0/AU_YER.
  - 1 row HEALED: LR3/eps_pibar_au/R0/AU_IB.
  - ⚠ The standing eps_pibar_au capital rows are about 40 % FURTHER from zero than their pins: R0 AU_KB_NM −0.0937 (pinned −0.0662),
    R0 AU_K −0.0457 (−0.0318), HY AU_KB_NM −0.0967 (−0.0723), MCE AU_KB_NM −0.0805 (−0.0601). This is the slower convergence
    PREREG §Risks named; they stay owned OPEN rows (Phase N2).
  - ⚠ **Added after verifier read (b) STOP:** EVERY standing eps_pibar_au row is further from its pin, not only the capital rows (e.g.
    HY AU_G −0.0096 against −0.0058, +65 %; R0 AU_G −0.0170 against −0.0130). **Both R143 LR4 rows are worse too:**
    HY eps_pibar_perm AU_K +0.0701 against +0.0599 (+17 %), and AU_KB_NM +0.1418 against +0.1216 (+17 %), now **2.84× the 0.05 tol
    against R143's 3× cap** (`lr_neutrality_report.txt:1638-1639`). The landing hand act `check_lr_neutrality.py --repin` rewrites
    their pinned values (and the no-worse-than-record reference) to these worse values. That ratchet move is attributed here to UC1's
    slower capital-gains smoothing.
- **D1 PASS.** Terminal relres 3.96e-14.
- **D2 (disclosure ratchet):**

  | regime | INSIDE before | INSIDE after |
  |---|---|---|
  | R0 | 21/40 | 19/40 |
  | MCE | 20 | 20 |
  | HY | 19 | 19 |

  The two R0 cells that left their bands (current value against the pinned D3_VAL):
  - eps_wdr/exports_pct +0.3402 → +0.3391 (edge +0.340, out by 0.001);
  - eps_g/policy_rate_ann_pp +0.2794 → +0.2938 (edge +0.280, out by 0.014).

  2×-edge cells: 5 pinned, 0 new. CAUSE coverage complete. Worst OUTSIDE: R0 eps_i/consumption 2.12×.
- **D2′ PASS.** 0 implausible.
- **D3 PASS.** 174 sign tests, 9 standing (ratcheted), 0 newly lost, 1 REGAINED: MCE eps_pQ_nm/gdp_pct.
- **D4.** Ordering disclosed (twin R0 −0.5366 / MCE −0.4468 / HY −0.6570); anticipation PASS.
- **D5 PASS.** Every wall.
- **Verdict line:** "THREE-REGIME SCOREBOARD: NO KILL. OPEN: D0 OPEN; D2 INSIDE fell -2 in R0; D4 HY outside the R0/MCE bracket".

**Guard sweep inside the battery** (expected before the landing hand acts):
- Check U FAIL and Check W FAIL: the IRF pin and sealed parity await the landing re-freeze.
- Check TT FAIL: the regime table must be regenerated.
- Check SEC NOT MEASURED: the sector probe must be re-run.
- Check SCN FAIL (6): the example reports must be regenerated on the new model.
- Every other check PASS, including X, MJ (0 new), PP and RC.

**Outside the D-rows, measured after the battery** (`evidence/uc1/noshock_path_L168A.txt`): the R0 no-shock launch u-gap is +0.179 pp at
Q1, peaking at **+1.085 pp @Q9**. DISCLOSURES line 6 quotes +0.03 → +0.87 @Q9 on L167A, so the peak is about 0.2 pp higher. y-gap
−1.61 % at Q1; GDP growth +1.11 / +2.51 / +2.36 %a at Q1/Q8/Q20.

## Clause by clause (PREREG_UC1 + STANDING_CLAUSES)
- Every named per-row STOP passed; P-PUR passed.
- D0: no NEW failure. The 4 R96 siblings are within 3× tol, so disclosed, not killed.
- D1, D2′, D3 (0 newly lost), D5: PASS. D4: disclosure. D2: a ratchet, disclosed (two cells named above).

**Predictions against measured** (not STOPs):

| prediction | measured | met? |
|---|---|---|
| cost-push trough −0.080 ± 0.03 | −0.0804 | yes |
| cost-push overshoot +0.000 … +0.03 | +0.0000 | yes |
| cost-push IB min/max −0.09 / +0.26 ± 0.15 (IB_NM) | business investment (IB_M + IB_NM) −0.07 / +0.21 | yes |
| eps_i GDP trough −0.539 ± 0.02 | −0.5366 | yes |

LR3: slower convergence, as named in §Risks.

## Verdict: LAND (no kill clause fired)
Disclosed with the landing:
1. Every standing eps_pibar_au LR3 row is further from zero at T = 200 (the capital rows by about 40 %, HY AU_G by 65 %). Both R143
   LR4 rows are 17 % worse, HY AU_KB_NM now 2.84× tol against the 3× cap. All stay owned OPEN rows, and the landing re-pin ratchets
   their references to these values.
2. D2 R0 −2 (two edge cells).
3. The launch u-gap peak is about 0.2 pp higher (+1.09 pp @Q9). ⚖ Routed to the principal as a trade-off they may overturn:
   the row removes a ±1.5 % investment swing on every price shock and regains one class sign, at the cost of a larger launch
   swing and slower capital convergence on the temporary inflation-target shock.
4. The cost-push GDP trough is now −0.08 against FR-BDF's −0.47 (the investment lead lobe carried most of the old −0.21).
