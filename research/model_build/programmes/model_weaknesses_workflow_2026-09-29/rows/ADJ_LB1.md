<!-- battery L169A | model blob 3ccc44b8f675 (joint md5 099270b29439) | written 2026-09-30 after the battery, before LAND/REVERT -->
# Adjudication: LB1 (MW5.1/MW5.2), the employment host's legs on the ex-2020Q1–2021Q4 sample, battery L169A

Pre-registration: `PREREG_LB1.md` + Amendment 1 (verifier read (a) STOP, then PASS). Standing clauses @ 0955470c980d.

## Digest (read from the named artefacts)

**Per-row chain** (`evidence/lb1/lb1_chain.out`):

| gate | result |
|---|---|
| apply | E0 PASS |
| P1 pilot gate | ALL PASS |
| P2 Check H / Check T | PASS / PASS |
| P3 C-PV | PASS: only the 22 allowed names moved (au_n_dy 0.4823 → 0.2316, au_n_pac_L1 0.5571 → 0.7932, 19 h_pac_n literals, the GN correction) |
| P5 C-Q1 | Q1 ΔYER +0.0000 % |
| P4 recalibration | Check RC PASS (YUP −0.0294881, NADD −0.0028797) |
| P6 mini | 0 new kill-class rows, all arms solved (4 arms only; its "healed" line is the known artefact, §1.-706) |
| P7 | pf_phase2 PASS; gates-only ALL WALLS PASS |
| **P-PUR** (`evidence/lb1/pur.txt`) | class statistic argmax\|u\| Q1–160 on eps_g **−0.483 @Q8 ≤ 0.491: PASS** (margin 0.008); Q1 −0.311, Q2 −0.385 (record −0.424 / −0.541) |

**Before recalibration** (C-Q1 table), the no-shock projection moved: AU_N −0.63 % and u-gap +0.55 pp at Q4.

**After recalibration** (`evidence/lb1/noshock_path_LB1.txt`), the launch u-gap is +0.262 at Q1, **peaking at +1.190 pp @Q8** (L168A:
+0.179 → +1.085 @Q9; L167A: +0.03 → +0.87 @Q9).

**Battery L169A** (`dd_twin/L169A.done`, scoreboard of 11:42; every artefact stamped inside the battery):
- **D0 OPEN, no new failure.** 37 standing, each with its owner. LR1/LR2 PASS; LR3 R0 9 / MCE 11 / HY 15; LR4 HY 2 (R143).
  - 4 R96 siblings disclosed at 1.01–1.05× tol: eps_g/HY/NFA_GDP, eps_g/HY/X (moving), eps_pibar_au/HY/YER, eps_pibar_au/MCE/HH_COR.
  - ⚠ [corrected after read (b)] Some standing rows ARE worse than their L168A pins: HY eps_pibar_au AU_G −0.0106 vs −0.0096 (10 %),
    AU_X +0.0020 vs +0.0018 (11 %), AU_Q_NMK_L −0.0143 vs −0.0134 (7 %). No clause fires (OPEN-KNOWN rows carry no worse-than-pin wall),
    but the landing `--repin` ratchets them to these values: a disclosed cost.
- **D1 PASS.** relres 1.34e-14.
- **D2 (disclosure ratchet):**

  | regime | INSIDE before | INSIDE after |
  |---|---|---|
  | R0 | 19 | 19 |
  | MCE | 20 | **24** |
  | HY | 19 | **17** |

  2×-edge: 5 pinned, 0 new.
- **D2′ PASS.** 0 implausible.
- **D3 PASS.** 174 tests, 12 standing, 1 REGAINED (R0 eps_eff_bar/cpi). NEW non-kill disagreements:
  - R0/HY eps_s/unemployment: argmax now −0.608 / −0.610 @Q16 (was +0.573 / +0.567 @Q3). **Resolved by read (b):** R59 is CORRECTLY
    applied on its LEAD-LOBE limb. The class table's LEAD for this cell is +0.187 @Q2 (R0) / +0.186 (HY), which keeps the class sign
    (AGREE+), and `check_three_regime.py:803-806` scores the lead lobe (`sv`), with materiality |0.187| < 0.353. The printed sentence
    quotes `val` (−0.608) under the other limb's wording (`:830`), which is a TOOL WORDING DEFECT, filed. Band 0.353 = class_bands.txt:105
    (FR-BDF, one point). Disclosed: the wrong-signed late lobe is 3.2× the lead lobe, exactly R77's stated limit; D2′(a) passes
    (0.61 < 3 × 0.353).
  - R0 eps_tp/cpi: R77 lead lobe agrees.
  - HY eps_tp/cpi: R50 lobe crossing, adjudication owed.
- **D4.** Disclosed (R0 −0.5449 / MCE −0.4487 / HY −0.6713); anticipation PASS.
- **D5 PASS.**
- **Verdict line:** "NO KILL. OPEN: D0 OPEN; D2 INSIDE fell -2 in HY; D4 HY outside the R0/MCE bracket".

**Guard sweep inside the battery** [corrected after read (b)]:
- Check U FAIL, W FAIL, TT FAIL, SEC NOT MEASURED, SCN FAIL (6): the usual landing hand acts.
- **Check B FAIL (1), NEW:** n_nm REPRODUCED weight 99.68 % → 99.65 %. The lag re-mints the market-employment belief vector; hand act:
  re-base with its ground (the L140A precedent).
- **RDP-H FAIL (9 rows), NEW:** the paper's R89 estimates table carries au_n_dy/au_n_pac_L1; hand act: regenerate.
- Everything else PASS.

**The purpose and its costs, from the class table** (R0 / MCE / HY; band):

| cell | L168A | L169A | band |
|---|---|---|---|
| eps_g unemployment | −0.553 / −0.456 / −0.549 | **−0.494 / −0.312 / −0.441** | −0.44..−0.19 (MCE now INSIDE) |
| eps_i unemployment | +0.238 / +0.155 / +0.294 | **+0.294 / +0.134 / +0.364** | 0.11..0.22 (R0 and HY further outside) |
| eps_s unemployment argmax | +0.573 @Q3 / … / +0.567 @Q3 | **−0.608 @Q16 / +0.425 @Q4 / −0.610 @Q16** | 0.353 (a late negative lobe now dominates) |
| eps_i consumption | −0.637 / −0.410 / −0.687 | −0.654 / −0.416 / −0.708 | −0.30..−0.12 |

**D2 cells named** (read (b)'s proxy diff; no L168A class table is kept):
- **HY OUT:** eps_g/policy_rate +0.234 → +0.298 (edge 0.28); eps_s/business_investment −1.86 @Q5 → **+1.77 @Q13** (a SIGN FLIP of the
  argmax in a SPLIT class, so not scored by D3; disclosed).
- **MCE IN:** eps_g/unemployment (rate and gap cells); eps_s/policy_rate −0.282 → −0.250.
- **Instrument note:** the class-table instrument reads the fiscal u cell −0.4941 against its own record −0.5509 (a consistent bar
  would be 0.501); it passes by 0.007, as P-PUR's tool did by 0.008.

## Clause by clause
- Every named per-row STOP passed; P-PUR passed by 0.008.
- D0: no NEW failure; the 4 siblings are inside the 3× cap.
- D1, D2′, D3 (0 newly lost as a kill), D5: PASS. D4: disclosure. D2: ratchet, disclosed.

## Verdict: LAND by the clauses (no kill fired)
⚖ **Put to the principal before the hand acts, as for UC1, because the row trades one over-response for others:**
- **Gains:** the fiscal u over-response shrinks in every regime (MCE enters its band); MCE +4 inside.
- **Costs:**
  - the monetary u response grows in R0 and HY;
  - the exchange-rate-shock u path now has a dominant LATE negative lobe (−0.61 @Q16);
  - the launch swing peak rises about 0.1 pp;
  - HY −2 inside.
- The growth leg's t (2.06) is near 1.96, so a vintage update could impose 0 by the block's own rule.
