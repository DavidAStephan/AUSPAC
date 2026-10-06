# ROW N1.3 — MCE temporary-shock tails — MEASUREMENT (no model change)

Opened by N1.1's L104A revert (§1.-461). Evidence `research/model_build/programmes/dd_form_production_2026-09-16/N1_3_evidence/` (`n13_mce_paths.m`: the LR probe's
MCE machinery, T = 400, deviations from the no-shock path), run on the model of record (L103A state) and on the same + N1.1.

## Measured
| MCE, Q400 | `eps_c` record | `eps_c` +N1.1 | `eps_tp` record | `eps_tp` +N1.1 | `eps_s` record | `eps_s` +N1.1 |
|---|---|---|---|---|---|---|
| `AU_K` % | −0.0152 | −0.0221 | −0.0087 | −0.0198 | +0.0097 | +0.0129 |
| `AU_KB_NM` % | −0.0317 | −0.0463 | −0.0179 | −0.0417 | +0.0200 | +0.0270 |
| `AU_I_GAP` (%/q) | +1.35e-3 | +1.85e-3 | +7.6e-4 | +1.63e-3 | −8.6e-4 | −1.09e-3 |
| `AU_U_GAP` (pp) | −1.9e-3 | −2.7e-3 | −1.1e-3 | −2.4e-3 | +1.2e-3 | +1.6e-3 |
| `AU_Y_GAP` | −2.2e-5 | +1.5e-5 | −1.2e-5 | +1.5e-5 | +1.4e-5 | −8.2e-6 |

## Findings
1. The MCE temporary-arm "residues" that killed N1.1 twice **exist on the model of record**; N1.1 enlarges them ~40–120 % and pushes
   neighbouring rows (imports, K/Y*) across LR3's absolute floor (1e-4 in log units). They are **not caused** by N1.1.
2. They are **not permanent levels**: every object is still decaying at Q400 (policy-rate gap and capital each shrink ~×0.65 from Q200 to
   Q400). The demand and output gaps are already ~1e-5. This is a **slow forward-regime mode** in the policy/capital/unemployment loop —
   the same family as MCE's unsettled permanent-arm responses at N0 (real wage −1.24 % still moving at Q400).
3. ⇒ N1.3 is re-scoped from "temporary shocks leave levels" to **"the MCE loop's slowest mode"**: identify it (policy rule × user cost ×
   forward wage-slack PV / live employment drive referenced to the drive-OFF path) and whether it is economics or a harness terminal effect
   (T = 400 with PESTAR held from 2T = 400). The LR3 wall at T = 400 cannot distinguish a slow mode from a permanent level; T/2-vs-T is
   the probe's own disclosure, and here the ratio is the mode.

---

## Second pass (2026-09-18) — the eight new failures, scored against the margin they had BEFORE N1.1

Evidence `N1_3_evidence/verdict_diff_record_vs_N1_1.txt` (+ `cmp_lr_verdicts.py`): every PASS/FAIL change between the model of
record's `lr_neutrality_report.txt` (`f45848fc0eca` = L103A) and L104A's. MATLAB-free — both reports were already on disk.

**14 rows go PASS→FAIL.** Six of them the pre-registered rules already adjudicated at L104A (the GDP-object swap, and the nominal-arm
exposure rule on `eps_pibar_au`/`eps_pibar_perm`). The **8 genuinely new** ones split into two kinds, and they are not the same
problem:

| arm | regime | object | tol | record @T | margin used | +N1.1 @T | ×    | kind |
|---|---|---|---|---|---|---|---|---|
| `eps_c`       | MCE | `K_over_YSTAR` | 0.010 | −0.009847 | **98.5 %** | −0.014341 | ×1.46 | slow mode |
| `eps_s`       | MCE | `AU_K`         | 0.010 | +0.009645 | **96.5 %** | +0.012930 | ×1.34 | slow mode |
| `eps_c`       | MCE | `AU_M`         | 0.010 | −0.009345 | **93.4 %** | −0.010999 | ×1.18 | slow mode |
| `eps_tp`      | MCE | `AU_K`         | 0.010 | −0.008723 | **87.2 %** | −0.019809 | ×2.27 | slow mode |
| `eps_ustar_B` | MCE | `AU_G`         | 0.010 | +0.008364 | **83.6 %** | +0.010330 | ×1.24 | slow mode |
| `eps_tp`      | MCE | `K_over_YSTAR` | 0.010 | −0.005641 | 56.4 %     | −0.012819 | ×2.27 | slow mode |
| `eps_c`       | MCE | `cum_B_G`      | 0.010 | +0.005054 | 50.5 %     | +0.212428 | **×42**  | **fiscal** |
| `eps_pibar_au`| HY  | `cum_B_G`      | 0.010 | +0.008173 | 81.7 %     | −1.980342 | **×242** | **fiscal** |

Every one of the 14 carries `HDEP` — the probe's own flag that `dev@T/2` is outside tol, i.e. the row is still moving at the
terminal. And N1.1 **heals** far more than it breaks: `eps_pibar_au` MCE `AU_G`/`AU_IG`/`AU_M`/`AU_YSTAR_L`, HY `AU_IB`/`AU_KB_NM`,
`eps_i` MCE `AU_IB`, and the LR1/LR2 `AU_U`/`AU_U_GAP`/`AU_LFP_GAP`/`AU_HH_COR`/`AU_KB_NM` rows across regimes (section 2 of the diff).

### What that changes
1. **Six of the eight are floor-marginal rows of the pre-existing mode.** Five had already spent 83–98.5 % of the wall on the model
   of record; the amplification that tipped them is ×1.18–×2.27, exactly the 40–120 % of the first pass. The wall did not detect a
   new defect in these rows — it detected that a row already 1.5 % from the floor moved 18 %.
2. **The two `cum_B_G` rows are a different animal: ×42 and ×242**, and the HY one changes sign. That is not the slow mode and not
   marginality. **The cumulated government balance is N1.1's one real new failure.**
3. `cum_B_ROW` is a standing FAIL on every temporary arm already (−1.63 / +0.70 / −1.17 %GDPq on `eps_c`/`eps_s`/`eps_tp` MCE at
   the record) — the NFA stock does not close. Both cumulated-balance objects belong to **Phase N2's declared row** ("NFA stock with
   a stabilising RER response, fiscal debt rule", DRIVER §Phases), and `check_lr_neutrality.py:39` already assigns `LR3` → Phase N2.

### The mode's rate, per arm (from the Q200/Q400 pair, single-exponential, `[inferred]`)
| arm | ratio Q400/Q200 | implied half-life |
|---|---|---|
| `eps_tp` | 0.36–0.51 | ≈ 140–210 q |
| `eps_c`  | 0.65–0.73 | ≈ 320–440 q |
| `eps_s`  | 0.86–0.87 (`AU_K`, `AU_KB_NM`) | ≈ **930–1020 q** |

Within an arm, `AU_K`, `AU_KB_NM`, `AU_I_GAP` and `AU_U_GAP` decay at a **common** rate — one dominant mode in the
policy-rate × user-cost × capital × unemployment loop. Across arms the rate differs by a factor of six, so it is a **mixture of at
least two modes**, and the exchange-rate arm loads almost entirely on the slowest. At a half-life near 1000 quarters, `eps_s`'s
capital residue is not distinguishable from a permanent level by any horizon this harness will run.

### Not a terminal artefact `[stated]`
The probe holds PESTAR from 2T and prints `dev@T/2` beside `dev@T`. If the residue were an artefact of the held terminal it would be
*larger* near T. It is not: on every capital row `|dev@T/2| > |dev@T|` (e.g. `eps_c` MCE `AU_K` −0.0233 → −0.0152). The residue is
decaying *into* the terminal, which is the signature of a slow transient, not of the terminal condition.

### Direction
N1.1's remaining obstacles are **entirely inside Phase N2's scope** — LR3, whose owner `check_lr_neutrality.py` already records as
Phase N2. Nothing here licenses widening the D0 rule after the fact (that is the trap the pre-registered rules exist to avoid). The
clean move is to **re-order the programme: N2 before any third N1.1 attempt**, and to score N1.1 once LR3's fiscal/NFA closure and
the slow mode are owned rather than inherited.
