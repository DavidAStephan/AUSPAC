<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 5ae77150 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-04 -->
<!-- python3 dynare/aux/model_facts.py --stamp: <!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-04 --> -->
# PREREG — **LADDER ROW 3.1: `AU_PV_I` — production's belief-companion VAR-PV literal for the
POLICY-RATE GAP (`au_pac.mod:2821-2825`, `PVMODE_i == 0`), 14 of its 15 regressors PORTED
bit-equal onto the twin's LIVE core states (`piQ` dropped, DATA-absent), `kappa_10 = 0.97`.
`AU_I10Y_GAP` is RE-POINTED to the new state (`AU_I10Y_GAP = AU_PV_I + res_AU_I10Y`), keeping
its name and residual so all eight readers inherit the new law with ZERO textual change.**

<!-- twin BEFORE (battery L29B): endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63 | TOTALGAP 107 / INSIDE 18 | coverage 157/377 | UNADJUDICATED 0 -->
<!-- BEFORE snapshot: equivalence_legs_BEFORE_3_1.csv + biphasic_legs_BEFORE_3_1.csv (copied after L29B, before any edit) -->
<!-- PRE-STAGE FILES: snapshot_pre_3_1/ (financial.mod, financial.m, monetary_irf.m, rkb_channel_probe.m, fragility_probe.m, coverage_map_pin.txt, coverage_pin.txt, equivalence_pin.txt, identity_history_pin.txt, unit_bridges_pin.txt at HEAD 5ae77150) -->

## §1 THIS STAGE'S SPEC FILE

This prereg is built FROM `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_3_1.md` (the analyst's (Opus)
spec, V1-checked by the orchestrator 2026-09-04, every §1 anchor grep-counted = 1). §0–§4 below are
copied VERBATIM from that file; the outcome table (§5) is filled after the landing battery `L31A` /
closing `L31B`.

## §0 THE OBJECT
**PRODUCTION** (`dynare/au_pac.mod`): `:2821-2825` `pv_i` under `PVMODE_i == 0` — a belief-companion VAR-PV literal, deviation form (SS-exact), 15 regressors all at `(-1)`, PERCENT per quarter, SS = `i_ss` (`:3555`) carried by the `+1.000000000000*ibar(-1)` anchor passthrough (`build_pv_var.m:78`). Construction: `h = (1−κ₁₀)·e_{i_gap}'·(I − κ₁₀Φ)^{-1}·Φ`, `κ₁₀ = 0.97`, anchors `{ibar, pibar_au, pibar_us}` zeroed out of `h` then `ibar` added back at exactly 1 (`build_pv_var.m:41, 54, 77-78`); `piQ`/`pi_m` emitted as `(x(-1) − pi_ss_au)` so the literal is SS-exact. `:2833` `i_10y_eh = pv_i + tp + cp_gap + eps_10y`; `:2835` `i_10y` (both `chi` legs 0). The `PVMODE_i != 0` forward form is NOT this stage's object (the twin ships REGIME=0).

**The 15 regressors → twin core state, unit class, bridge** (authority for each bridge: the LANDED `AU_PV_YH` literal, `consumption.mod:645-658`, Check B's adjudicated `BRIDGE_CONST` set; ⚠ the class column in `belief_core_decl.inc` names PRODUCTION's class, not the twin's — `prices.m:952-958`):

| # | production regressor | coefficient | twin state | bridge |
|---|---|---|---|---|
| 1 | `b_g_gap(-1)` | +0.184840183326 | `AU_G_GAP` | none (FROZEN varexo, `frozen_states_pin.txt:15`; contributes 0 to any IRF) |
| 2 | `b_s_gap(-1)` | +0.002967893292 | `AU_S_GAP` | **/100** (twin PERCENT, production FRACTION) |
| 3 | `b_s_gap_lag(-1)` | −0.024559316990 | `AU_S_GAP_LAG` | **/100** |
| 4 | `b_yhat_nm(-1)` | +1.314594692433 | `AU_YHAT_NM` | none |
| 5 | `b_q_m_gap(-1)` | +0.035919672713 | `AU_QM_GAP` | none |
| 6 | `b_yhat_nmk_gap(-1)` | +0.040829900866 | `AU_YHAT_NMK_GAP` | none |
| 7 | `b_yhat_dw_gap(-1)` | +0.106713367904 | `AU_YHAT_DW_GAP` | none |
| 8 | `b_i_gap(-1)` | +0.206162049959 | `AU_I_GAP` | none (both PERCENT/q) |
| 9 | `b_pi_au_gap(-1)` | +0.019305785109 | `AU_PI_GAP` | none |
| 10 | `b_u_gap(-1)` | −4.589843851045 | `AU_U_GAP` | **/100** (twin pp, production FRACTION) |
| 11 | `b_yhat_us(-1)` | +0.125890785884 | `AU_YHAT_US` | **/100** (`build_dbase.m:361`) |
| 12 | `ibar(-1)` | +1.000000000000 | `AU_IBAR` | deviation `(AU_IBAR(-1) − au_iss_dom)`; `au_iss_dom = 1.0491 = i_ss` |
| 13 | `(piQ(-1) − pi_ss_au)` | −0.000021340868 | ABSENT (DATA; the twin's `AU_PQ` is `au_cpi`) | dropped, 0.00028 % of Σ\|coef\|, ≤ 8.5e-6 pp ann on the leg |
| 14 | `(pi_m(-1) − pi_ss_au)` | +0.000461181849 | `AU_PI_M` | deviation `(AU_PI_M(-1) − au_pi_ss)` |
| 15 | `dln_pcom(-1)` | +0.000143220683 | `AU_DPCOM` | **\*100** (twin FRACTION, `build_dbase.m:939`) |

Mass accounting (Σ\|coef\| = 7.652254): WRITTEN 99.99972 %; MOVABLE on an IRF 84.52 % (`ibar` 13.07 % is an exogenous anchor; `b_g_gap` 2.42 % frozen) — both reported (Check F's F2 distinction).

**TWIN today** (`financial.mod`): `:308-309` `AU_I10Y_GAP = au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res_AU_I10Y;` (T10). `au_i10y_i0/i1` are not estimated: `financial.m:166-183` derives them as the truncated H = 40 average of the perceived policy path (`au_i10y_i1 = 0` exactly, `au_i10y_i0 ≈ 0.5147` [inferred; read the live pair from `financial_block_report.txt:836-837`]). History: `AU_I10Y_GAP` is DATA (`build_dbase.m:885`, demeaned 10y, PERCENT/q); `res_AU_I10Y` inverts on history to the term premium (`financial.m:1111`). **Readers, complete (eight, three blocks):** `AU_S_GAP :377` (`− au_s_uip*AU_I10Y_GAP`, contemporaneous, `au_s_uip = 1.00` ESTIMATED `:289` — row 3.2's object); `AU_RKB_GAP :553`; `AU_I_COE_GAP :633`; `fiscal.mod` `AU_I_F_GAP :468`, `AU_I_G_GAP :471`, `AU_I_H_GAP :474`, `AU_I_N_GAP :477`, `AU_I_DEP_GAP :717`. `AU_TP_GAP` (`:611-615`) and `AU_CP_GAP` exist and are NOT wired into `AU_I10Y_GAP` (`coverage_map_pin.txt:769`) — stays true at this row. Instrument today: `monetary_irf_report.txt:75-77` twin +0.121351 %/q @Q1 = +0.4854 pp ann vs certified +0.0520 %/q @Q2 = +0.2062 pp; `pf_e2_e3_report.txt:41,52,61` front-loading impact/peak 1.000 (R0) / 1.000 (PF).

**NOT CHANGED:** the belief forms (the literal reads LIVE states, not minted h-vectors; mint files stamps-only; Check F's frozen set untouched); `au_s_uip` and the UIP leg (3.2); `AU_TP_GAP`/`AU_CP_GAP` wiring (filed); the credit chain (R-B3); block order; every OLS in `financial.m` (C4); the R-B3(a) forward branch (`FIN_DEFAULT = false`). **INHERITED substitution:** production's `pv_i` reads the insulated `b_*` shadows; the twin carries none (Design II, Check C NC4), so `AU_PV_I` reads the twin's LIVE states of the same name — exactly what `AU_PV_YH` does (`consumption.mod:639-644`, `coverage_map_pin` PARTIAL). New disclosure: production's insulation partly kills the `i_gap → pv → s_gap` resonance (`build_pv_var.m:86`); the twin closes that loop at lag 1 and gain `au_s_uip × 0.002967893292/100 = 2.97e-5`/q — stated with the number; PILOT/BGP walls test it.

## §1 THE CHANGE
**(b) PORT THE LITERAL** (bit-equal coefficients, production's Φ): recomputing over the twin's own Φ needs a companion the twin does not compile (the core is mint-only); ROUTE T (`consumption.mod:593-599`) ran exactly that for `pv_yh` and returned production's literal to 4.9e-13 — a recompute is a probe, not this stage. **(d) NEW STATE `AU_PV_I`, `AU_I10Y_GAP` re-pointed to it:** `AU_I10Y_GAP` keeps its name and residual, so all eight readers inherit the new law with zero textual change (`fiscal.mod` untouched); matches production's object boundary; leaves `res_AU_I10Y` where the inversion expects it; gives Check H a new residual-free row. endo +1. The readers' comments ("the analogue of `pv_i` alone", `financial.mod:628`, `fiscal.mod:649`) become exactly true — restated, not superseded.

### `dd_twin/blocks/financial.mod` (6 edits; every anchor exactly once)
| # | anchor | becomes |
|---|---|---|
| 1 | the bare declaration line `AU_I10Y_GAP` (`:61`, whole line) | that line, then `// ---- LADDER ROW 3.1: production's pv_i (au_pac.mod:2821-2825), the belief-companion VAR-PV of the policy-rate gap over the twin's LIVE core states, PERCENT/q, SS 0 (deviation form); RESIDUAL-FREE.` and `AU_PV_I` |
| 2 | the bare parameter-list lines `au_i10y_i0` and `au_i10y_i1` (whole lines; the coder greps their line numbers) | DELETED (retired) |
| 3 | `au_i10y_i0 = 0.10;` (`:280`) and `au_i10y_i1 = 0.05;` (`:281`) | DELETED |
| 4 | `  AU_I10Y_GAP = au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res_AU_I10Y;` (`:309`) | `  AU_I10Y_GAP = AU_PV_I + res_AU_I10Y;` |
| 5 | the comment block `:306-307` ("Expectations hypothesis: … plus a premium that is the residual.") | `[superseded 2026-09-04, row 3.1]` restatement + the row-3.1 comment block (below) |
| 6 | insert immediately before `  [name='AU_I10Y_GAP']` | `[name='AU_PV_I']` + the 14-term literal |
⚠ `AU_G_GAP` is a frozen varexo — the block must carry it in its `varexo` list if it does not already (trap 35/41; the compile check shows).

**The equation, exactly** (a plain identity — no PAC grammar; LHS bare; every scale factor VISIBLE on the variable):
```
  [name='AU_PV_I']
  AU_PV_I = +0.184840183326*AU_G_GAP(-1)
          + 0.002967893292*(AU_S_GAP(-1)/100)
          - 0.024559316990*(AU_S_GAP_LAG(-1)/100)
          + 1.314594692433*AU_YHAT_NM(-1)
          + 0.035919672713*AU_QM_GAP(-1)
          + 0.040829900866*AU_YHAT_NMK_GAP(-1)
          + 0.106713367904*AU_YHAT_DW_GAP(-1)
          + 0.206162049959*AU_I_GAP(-1)
          + 0.019305785109*AU_PI_GAP(-1)
          - 4.589843851045*(AU_U_GAP(-1)/100)
          + 0.125890785884*(AU_YHAT_US(-1)/100)
          + 1.000000000000*(AU_IBAR(-1) - au_iss_dom)
          + 0.000461181849*(AU_PI_M(-1) - au_pi_ss)
          + 0.000143220683*(100*AU_DPCOM(-1));

  [name='AU_I10Y_GAP']
  AU_I10Y_GAP = AU_PV_I + res_AU_I10Y;
```
Comment block must state: the object and κ₁₀; SS-exact deviation form (`AU_PV_I → 0` at SS: every gap 0, `AU_IBAR → au_iss_dom`, `AU_PI_M → au_pi_ss`, `AU_DPCOM → 0`); the five bridges and the ASSERTED ABSENCE of a bridge on the other nine; `piQ` refused with its mass and DATA ground; the live-vs-belief substitution inherited from `AU_PV_YH`; the `s_gap` resonance disclosure with 2.97e-5; `AU_TP_GAP`/`AU_CP_GAP` still not wired.

### `dd_twin/blocks/financial.m`
| # | anchor | change |
|---|---|---|
| A | `M_.params(strcmp(M_.param_names, 'au_i10y_i0')) = w(1);` / `…'au_i10y_i1')) = w(2);` (`:182-183`) | DELETE both; keep the `Hq`/`A`/`w`/`span40` derivation and its stationarity assert as a REPORT-ONLY comparator (`r31_w0 = w(1); r31_w1 = w(2);`) printed beside the literal's `AU_I_GAP(-1)` loading |
| B | after the `dbase.AU_CG_K = …` block (`:74`) | the `AU_PV_I` history block + C1/C2/C3 |
| C | `ok = find(isfinite(dbase.AU_I10Y_GAP.data) & …` (`:88`) | unchanged; C4 after `rangeOLS = …` (`:90`) asserting `rangeOLS` byte-equal to L29B's printed range |
| D | `for h24b_nm = {'AU_RP_K', …, 'AU_CG_K'}` (`:122`) | add `'AU_PV_I'` |
| E | `:836-837` and `:1099` `pval('au_i10y_i0'/'i1')` report lines | rewrite as the RETIRED comparator using `r31_w0`/`r31_w1`; old sentence `[superseded 2026-09-04, row 3.1]` |
| F | `'AU_RP_K', 'AU_CG_K'}, false);` (`:1191`) | `'AU_RP_K', 'AU_CG_K', 'AU_PV_I'}, false);   % LADDER ROWS 2.4b / 2.4c / 3.1 (RULE 15)` |
| G | new `=== LADDER ROW 3.1 ===` report block | the 14 coefficients as compiled, the mass table, `sd(AU_PV_I)` beside `sd(AU_I10Y_GAP)`, C1–C5 verdicts |

**The history (edit B):** generated by its own law from the launch quarter, NaN wherever any lagged input is NaN (§8.4), never filled:
```matlab
r31_ins = {'AU_G_GAP','AU_S_GAP','AU_S_GAP_LAG','AU_YHAT_NM','AU_QM_GAP','AU_YHAT_NMK_GAP','AU_YHAT_DW_GAP','AU_I_GAP','AU_PI_GAP','AU_U_GAP','AU_YHAT_US','AU_IBAR','AU_PI_M','AU_DPCOM'};
% C1: print first/last finite date of EVERY regressor BEFORE building anything (the L25A/L25B lesson)
h31 = <the 14 terms evaluated at t-1 with the SAME /100, *100 and deviation forms as the .mod, coefficients from ONE table shared with a C5 check>;
h31(~all(isfinite(<the 14 lagged inputs>),2)) = NaN;
dbase.AU_PV_I = dseries(h31, dbase.dates(1), 'AU_PV_I');
```
### Other live files reading the retired names
| file | site | change |
|---|---|---|
| `dd_twin/parity/monetary_irf.m` | `:435-436` `pval('au_i10y_i0')` | rewrite the attribution sentence: `AU_I_GAP → AU_PV_I (+0.206162 at lag 1) → AU_I10Y_GAP → AU_RKB_GAP` (in the battery) |
| `dd_twin/probes/rkb_channel_probe.m` | `:53,56,63` | same substitution (its report is cited in `monetary_irf_report.txt:134`) |
| `dd_twin/probes/fragility_probe.m` | `:100` name list | drop `'au_i10y_i0'` (the `au_okun`/`au_u_rho` precedent `:101-102`) |
| `dd_twin/model/build_joint_mce.m` | `:165` regex, `:49` comment | DO NOT EDIT: `FIN_DEFAULT = false` (`:62`), R-B3(a) CLOSED, the branch is dead; its assert at `:167` is the correct loud failure if flipped. DISCLOSE in the prereg and in `financial.mod`'s comment |
Name collisions (Check D): `AU_PV_I` vs `AU_PV_YH` — neither a substring of the other [stated]. FORWARD HAZARD: row 3.2's `AU_PV_I_UIP` CONTAINS `AU_PV_I` — every regexp written here uses word boundaries; row 3.2 re-checks.

## §2 PREDICTIONS
| # | prediction | what else would produce this number | kill / action |
|---|---|---|---|
| P1 | `endo 372 → 373 (aux 66) \| exo 122 \| param 738 → 736`; `mod_sha1` changes | `param 738` ⇒ the retirements did not reach the list; `exo 123` ⇒ a residual added | a different triple ⇒ Check S first, STOP |
| P2 | compiled `consumption_joint.mod` carries the 14-term `AU_PV_I` law AND `AU_I10Y_GAP = AU_PV_I+res_AU_I10Y`; `au_i10y_i0` appears 0 times | a cherrypick omission — §8.1, byte-identical to "0 of 145 legs" | absent ⇒ STOP |
| P3 | PILOT ALL PASS incl. WALL 1 replication on `AU_I10Y_GAP` and `AU_PV_I`; BGP walls 0.013/0.022/0.020; mint files stamps-only; `rangeOLS`/`rangeRKB` unchanged; `au_s_rho`, `au_rkb_i10y`, `au_rkb_ar_L1` reproduce L29B to 1e-10 | a moved BGP wall also follows from a missing `/100` — C3's sd band separates | a moved range / failed OLS reproduction ⇒ STOP (clause 4) |
| P4 ⭐ | `eps_i`/10y: `+0.0515 %/q @Q2 = +0.206 pp ann`, band [+0.185, +0.215] pp, peak Q2–Q4. Arithmetic: `AU_I_GAP(Q1) = +0.2500` × 0.206162049959 = 0.051541 %/q = +0.2062 pp = the certified number to four figures; the other movable legs at Q1 are second-order. ln-ratio ≤ 0.05 vs the 36 % band — INSIDE by 6×; both class comparators then INSIDE (warnings, never targeted) | a coincidence of two errors (a mis-transcribed 0.206162 plus a compensating bridge) — C5 (1e-12 vs `build_pv_var`'s formula) and C6 (hand evaluation) separate | outside [0.132, 0.280] ⇒ RECORDED, not a kill |
| P4a | `AU_I10Y_GAP(Q1) = 0.000000` exactly; the peak moves Q1 → Q2 (every regressor at (-1)) | a Q1 value of +0.1214 unchanged = the old law survived (= P2's failure) | nonzero Q1 ⇒ STOP |
| P4b | `pf_e2_e3` front-loading ratio (reported): `1.000 → 0.000` in R0 and PF; the report's `:62-64` sentence ("the twin-R0 10y is a truncated perceived-AR sum…") becomes FALSE and is rewritten | ratio staying 1.000 = P4a's failure | DISCLOSED, never a kill |
| P5 | `eps_i`/RER gets WORSE in magnitude, expected: today −0.1268 @Q8 vs cert −1.32; losing the Q1 10y impulse removes the UIP leg's impact term; peak shrinks toward [−0.05, −0.13], 1–2 quarters later. **`fx_ok` must hold in R0 and PF.** Row 3.2 carries the UIP PV that fixes this leg | an improvement here means the 10y is bigger, not smaller — check P4 | `fx_ok` false in any regime ⇒ STOP; a magnitude worsening with sign and phase intact is RECORDED |
| P6 | LIVE: ≥ 100 of 145 legs move (eight readers, three blocks); IB moves on ≥ 8 of 10 shocks | "0 of 145" = §8.1; P2 and C3 separate | < 40 legs ⇒ STOP |
| P7 ⭐ clause 1 | PF every host OWN; `AU_PQ_NM` own 1.5734e-2 ± 1e-3; `AU_IH` 0.173 ± 0.03; `AU_IB_NM` 0.020 → [0.005, 0.08] (its target reads `AU_RKB_GAP` → `AU_I10Y_GAP`; on the no-shock PF path every regressor tends to a constant, so `AU_PV_I` tends to a LEVEL) | a drift past 0.08 says a regressor is not converging — R9's class, recorded | any own-rate REFUSAL ⇒ clause 1 REVERT; the bands are DISCLOSURE bands |
| P8 | Check H: `AU_PV_I` a NEW residual-free row, CLEAN (~1e-15), no pin row; ZIMIC `AU_IB_NM_TARGET` 4.708e-01 UNCHANGED (`AU_RKB_GAP`'s history is DATA) | a non-clean row = `.m` vs `.mod` disagree | H non-clean ⇒ clause 5; ZIMIC moving ⇒ STOP |
| P9 | coverage 157 → 158; `coverage_map_pin` `pv_i` SUBST → PORT (new row); `i_10y_eh` (`:769`) stays SUBST restated; `i_10y` stays PARTIAL (R-B3); SUM 377; Check BR +5 bridge rows (`AU_S_GAP`, `AU_S_GAP_LAG`, `AU_U_GAP`, `AU_YHAT_US`, `AU_DPCOM`) | 159 would mean `i_10y_eh` promoted — it must not be | 157 or 159 ⇒ re-read |
| P10 | TOTALGAP 107 ± 4 / INSIDE 18 ± 3, every move ATTRIBUTED to the 10y chain; Z no unadjudicated growth. ⚠ The compile-to-compile floor (§1.-305) enters only through the phase-unbound Q200 legs — P10's bands carry it as a disclosed uncertainty; a ±1 move is not attributable to this stage. None of P4–P6 is read at Q200 | an unattributable INSIDE fall is clause 2 | clause 2 REVERT |

**P4b — fragile pairs (after L29A):** `eps_g/unemployment_{rate,gap}_pp` 0.978, sign_ok 1 (the only pairs ≥ 0.95); below 0.95 but on this chain: `eps_s/policy_rate_{ann,qtr}` 0.940 sign_ok 1; `eps_g/imports_pct` 0.899 LOBE-ORDER; `eps_tot_perm/unemployment_{rate,gap}` 0.884 sign_ok 0 no label; `eps_c/business_investment_pct` 0.775 LOBE-ORDER OPEN; `eps_s/business_investment_pct` 0.654 LOBE-ORDER; the R8 leg T1:INVERTED sign_ok 0. Under the refined 3(b) an INVERTED label kills only on a 1 → 0 change.

## §3 CONTROLS (each traceable; each can be SEEN TO FAIL)
C1 range: first/last finite date of each of the 14 regressors and `AU_I10Y_GAP` printed BEFORE the build; `assert(r31_launch <= i0_i10y + 4)` — fails on the L25A/L25B class; STOP and re-scope, never a silent shortening. C2 whole-series law sweep: the history satisfies the literal at every finite index to 1e-12, evaluated independently of the generator; NaN pattern = "NaN wherever any lagged input is NaN". C3 unit class: `sd(AU_PV_I) ∈ (0.02, 3)` PERCENT/q beside `sd(AU_I10Y_GAP)`, `sd(AU_I_GAP)`. C4 no OLS moved: `rangeOLS`, `rangeRKB`, `ok` `isequal` to L29B's; `au_s_rho`, `au_rkb_i10y`, `au_rkb_ar_L1` reproduce to 1e-10 (regexp of the previous report). **C5 the literal is production's:** the 14 compiled coefficients asserted to 1e-12 against `h = (1−κ₁₀)e_{i_gap}'(I − κ₁₀Φ)^{-1}Φ` recomputed from `model_object.json`'s companion with anchors zeroed and `ibar` at 1 (`build_pv_var.m:54,77-78`) — the only control that catches a transcription error that happens to reproduce +0.206. C6 hand evaluation at three dates (first finite, mid, last) to 1e-12, with all 14 term contributions printed at one of them. C7 bridges VISIBLE in the compiled model (regexp for the five bridged forms; none on the nine unbridged). C8 retirement complete: `grep -c 'au_i10y_i'` = 0 in `financial.mod`, `consumption_joint.mod`, `monetary_irf.m`, `rkb_channel_probe.m`, `fragility_probe.m`; = 2 in `build_joint_mce.m` (dead branch). C9 the §8.1 compiled grep (both laws present; `check_cherrypick.py`). C10 the three `pf_termpe` lines and the `pf_e2_e3` front-loading line quoted verbatim. C11 `diff_legs.py` vs BEFORE_3_1 with every fragile pair's `t1b_sign_ok` before/after, plus the orchestrator's whole-table 1 → 0 sweep. C12 Check B stamps-only; Check F frozen set unchanged. C13 `assert(pval('au_i_ss') == pval('au_iss_dom'))`.

## §4 KILL CLAUSES — WRITTEN BEFORE THE BATTERY
1. `PILOT GATE` not ALL PASS / any BGP wall / a PF wall set regresses / any PF exhibit ABORTS / an own-rate REFUSAL on ANY host / **`fx_ok` false in any regime** ⇒ REVERT (restore `financial.mod`, `financial.m`, `monetary_irf.m`, both probes from `snapshot_pre_3_1/`; full restore battery). An abort in this stage's OWN instrument code on a non-pinning call is diagnosed and re-run under this prereg with an addendum; an abort in `pf_termpe`'s classification is clause 1.
2. Check Z grows unadjudicated, or TOTALGAP/INSIDE worsens AND is unattributable ⇒ REVERT.
3. ⛔ Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT (on a net-positive count too), with these pre-registered qualifications:
   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. Today the block holds one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through `alpha_s_uip·pv_i_uip`; twin ±0.01 in every state measured), carried as **Phase 3's acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed and a wrong sign kills.
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill. ⚖ **Refined at §1.-299 (2026-09-03, carried FORWARD from row 2.5's revert, not applied backward): a `T1:INVERTED` label is a clause-3(b) kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class — pinned OPEN with both lobes' numbers, not a kill.**
   - **The R8 block IS IN FORCE for this stage and does NOT empty at it.** The channel the R8 leg needs is `alpha_s_uip·pv_i_uip`, which lands at row 3.2 — this row builds `pv_i`, a different object (`financial.mod:323-333` records that confusion costing a build at P65). Only a register entry empties the block.
4. Any control (C1–C13) fails ⇒ STOP.
5. Check H disagrees with any residual-free identity this touches (`AU_PV_I` — new), or the ZIMIC `AU_IB_NM_TARGET` ceiling moves ⇒ fix the construction, never the pin.

**NOT PROPOSED:** `au_s_uip` and the UIP leg (3.2); `alpha_s_rlong`, `s_bar` (3.3); `AU_TP_GAP`/`AU_CP_GAP` into `AU_I10Y_GAP` (would double-count `res_AU_I10Y`, which inverts to exactly `tp + cp_gap`) — filed; the R-B3(a) branch stays OFF; `kappa_10 = 0.97` READ through the literal, never re-fitted; no coefficient tuned toward any band. Battery **`L31A`** (landing) → pins/RDP → **`L31B`** (closing). No ruling needed.

## ADDENDUM A1 (2026-09-04; battery L31A ABORTED on C1 before any model ran — the L25A/L25B class)

**FACT.** `L31A` ABORTED in this stage's own C1 (`dd_twin/L31A_pilot.log:4114-4132`): `financial ROW 3.1
(C1): AU_IBAR is not on the dbase -- AU_PV_I cannot be built` at `financial.m:111`. Cause: `dbase.AU_IBAR
= anch(port_f.au_iss_dom)` and `dbase.AU_IBAR_US` are STEP I anchor series `financial.m` builds ITSELF,
at (pre-fix) `financial.m:422-423` — **after** the row-3.1 history block, which §1's edit B placed
"after the `dbase.AU_CG_K = …` block (`:74`)". The other 13 of 14 regressors were already on the dbase at
that point (the C1 print shows 11 ranges before the abort; `AU_PI_M` comes from `prices.m:732` and
`AU_DPCOM` from `build_dbase.m` — both earlier blocks). §0's regressor table and §1's placement did not
distinguish a regressor this block reads from a regressor this block itself constructs downstream — that
distinction is the whole defect.

**FIX (`apply_3_1.py --fix-a1`, plus the direct edit to `dd_twin/blocks/financial.m`).** The entire
contiguous row-3.1 block (`r31_names`/`r31_coef`/`r31_bridge`, C5's text-parse, C1's range print +
launch assert, the `h31 → dbase.AU_PV_I` history build, C2, C3, C6, C7) is relocated from immediately
after `dbase.AU_CG_K = …` to immediately after `dbase.AU_IBAR_US = anch(port_f.au_iss_us); …
.rename_('AU_IBAR_US');` — i.e. after **both** STEP I anchors it reads. C13
(`assert(pval('au_i_ss') == pval('au_iss_dom'))`), which lived non-contiguously inside STEP H, moves
with it (`pval` reads the live global `M_` by name, so it is order-independent — moving it changes
nothing it checks). The `'AU_PV_I'` entry added to the `for h24b_nm = {...}` finiteness sweep over
`rangeRKB` is removed from that (pre-block) location — it used to run *before* `AU_PV_I` existed on the
dbase, which is exactly this defect's shape one line further down — and the identical assert
(`dbase.AU_PV_I(rangeRKB).data` all finite) is re-added *inside* the moved block, where `rangeRKB`
(defined earlier in execution order, before the old and the new insertion point alike) is already in
scope. Confirmed by grep: nothing between the block's old site and the new site reads `AU_PV_I`,
`r31_coef`, or `h31` outside prose comments. The moved block now runs at `dd_twin/blocks/financial.m`
lines 297–435 (was 75–206 plus the non-contiguous 616–617). **No `.mod` change** — `financial.mod`'s
compiled `AU_PV_I` equation, coefficients and bridges are untouched by this fix; only the `.m`
estimation script's construction ORDER moved. `checkcode` on `financial.m` reports the same three
pre-existing notices as `HEAD` (line-shifted only, e.g. the two `try/catch` alignment notes and the
`isscalar` note) — no new finding. `dynare('financial', ...)` compiles clean (0 errors); its one
preprocessor warning (`au_s_coe_ss not used in the model`) is pre-existing and unrelated (confirmed
against the un-fixed `HEAD` compile). The cherrypick list (`'AU_RP_K', 'AU_CG_K', 'AU_PV_I'}, false);
% LADDER ROWS 2.4b / 2.4c / 3.1 (RULE 15)`) is unchanged and still runs after the (now-relocated) block.

**§0/§1 were wrong on placement, not on the object.** §1's edit B said "after the `dbase.AU_CG_K = …`
block" — correct for *when the row's own upstream regressors are ready* (all 13 non-`AU_IBAR` states are
available well before `AU_CG_K`), but wrong for a regressor (`AU_IBAR`, coefficient #12,
+1.000000000000) that this SAME block constructs further down, at STEP I. Nothing else in §0's table or
§1's edit list changes.

**RECORD, NOT A REVERT.** `L31A` (ABORTED) stays on disk as the record that the C1 control did exactly
its job — caught the ordering defect before any model equation ran, on data alone (the L25A/L25B class,
§1.-292 driver lesson). The landing re-runs as **`L31B`** (closing **`L31C`**). No prediction in §2 and
no clause in §4 changes; C1's own assert text and threshold are unchanged — only the code's execution
order around it moved.

**FROM THE C1 PRINT (before the abort):** two of the 14 regressors end 2025Q4 while the rest reach
2026Q1 — `AU_U_GAP` (printed: `1993Q1 .. 2025Q4`) and `AU_PI_M` (not printed before the abort; confirmed
2025Q4 per the verifier, `prices.m:732`'s composite window). Every regressor enters `AU_PV_I` at `(-1)`,
so the history is finite through **2026Q1** regardless (the launch-quarter control, C1's `r31_launch <=
i0_i10y + 4` assert, reads the regressors' FIRST finite dates, not their last; the last-date shortfall
degrades no observation the family needs).

## ADDENDUM A2 (2026-09-04; battery L31B: model LANDED-CLEAN on every wall, RB3A PROBE ABORTED on build_joint_mce.m's extension regex — a spec premise was wrong)

**FACT.** `L31B` — PILOT ALL PASS, triple 373/122/736, Check S PASS, PF all OWN (`AU_IB_NM 0.032`,
`AU_IH 0.175`, `AU_PQ_NM` own `1.5840e-2`), the 10y leg `+0.2058 pp` INSIDE both class bands, C1–C7
printing clean at `dd_twin/L31B_pilot.log:4117-4150` — but `RB3A PROBE: ABORTED`
(`dd_twin/L31B_rb3a.log:8-13`): `build_joint_mce: expected exactly one perceived-law AU_I10Y_GAP
equation, found 0 — the block shape has moved` at `dd_twin/model/build_joint_mce.m:167`.

**THE SPEC PREMISE WAS WRONG.** §1's table (`:111`) said "DO NOT EDIT `build_joint_mce.m`... the branch
is dead" (R-B3(a), `FIN_DEFAULT = false`). It is not dead: `dd_twin/probes/rb3a_probe.m:52` calls
`build_joint_mce(struct('fin', true))` **every battery**, regardless of the committed default, and that
extension (`:158-172`) regex-matches the OLD perceived-law line
(`AU_I10Y_GAP = au_i10y_i0*AU_I_GAP+au_i10y_i1*AU_I_GAP(-1)+res_AU_I10Y;`). Row 3.1 aggregated that line
away: the compiled form is now `AU_I10Y_GAP =  AU_PV_I+res_AU_I10Y;` (`consumption_joint.mod:2104`), so
the regex's `numel(hit) == 1` assert finds 0 and aborts loudly — exactly the "loud failure if flipped"
the spec table anticipated for the wrong trigger (a row landing, not `FIN_DEFAULT` flipping). The L29B
token line `PASS through K6` is R1's evidence that this probe last ran clean and must not regress.

**FIX (one-line regex, `build_joint_mce.m` only).**
- old: `pat = '^\s*AU_I10Y_GAP\s*=\s*au_i10y_i0\*AU_I_GAP\+au_i10y_i1\*AU_I_GAP\(-1\)\+res_AU_I10Y;\s*$';`
- new: `pat = '^\s*AU_I10Y_GAP\s*=\s*AU_PV_I\+res_AU_I10Y;\s*$';`
- compiled line matched: `consumption_joint.mod:2104` → `\tAU_I10Y_GAP =  AU_PV_I+res_AU_I10Y;`

The replacement `fin.eq` (the explicit-lead EH sum, `H` still read from
`financial_block_report.txt`'s `H = 40 quarters` token) is unchanged; the `numel(hit)==1` assert and its
message are kept, reworded from "perceived-law" to "AU_PV_I-form"; the `~contains(fin.eq, 'au_i10y_')`
guard gained a paired `~contains(fin.eq, 'AU_PV_I')` clause (still true — the EH sum contains neither);
the `:46-52` header comment gained a `[superseded 2026-09-04, row 3.1]` note stating the compiled line
moved and that `AU_PV_I`'s own equation is left in the model, unread under FIN ON, exactly as it
replaced the old inline weights. **No model equation, pin or prediction changes** — this is a probe
harness fix, not a row edit. `checkcode('dd_twin/model/build_joint_mce.m','-string')` reports the same
two pre-existing notices as before the edit (line-shifted only: an `isscalar` note on the unchanged
`numel(hit) == 1` idiom, an unused-assignment note in the untouched `opts.anchor` block) — no new
finding.

**NOTICED, NOT FIXED (out of this fix's scope).** `build_joint_mce.m:222`'s FIN-OFF print —
`"R-B3(a) OFF — the 10y keeps its perceived-law EH weights"` — is now stale prose: under FIN OFF the 10y
law is `AU_I10Y_GAP = AU_PV_I+res_AU_I10Y`, not the retired `au_i10y_i0/i1` inline weights. Left
un-edited because the fix above is scoped to the regex/assert/comment triple the abort implicates; flag
for whoever next touches this file. `grep -n 'au_i10y_i0\|au_i10y_i1\|perceived' build_joint_mce.m`
confirms no other read of the retired law survives outside this print and the now-superseded `:46-52`
header prose.

**MODEL SIDE STANDS; TOKEN RE-RUNS.** L31B's model-side results (triple, PF, PILOT, Check S, the
`+0.2058 pp` 10y leg) are unaffected — the abort was in a probe harness reading a `.mod` this row
correctly changed, not in the row's own build. The landing re-runs as **`L31C`** (closing **`L31D`**) so
the token carries 0 aborts.

**LESSON.** A branch is dead only if no battery leg calls it — grep the probes, not the committed
default. `FIN_DEFAULT = false` says nothing about whether `rb3a_probe.m` exercises the `true` path; it
does, every battery, and a row that touches the text the extension pattern-matches must update that
pattern in the same commit.

## §5 OUTCOME (2026-09-04, battery `L31B`/`L31C`; register §1.-306) — REVERTED on clauses 1 and 3(b)
| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | `endo 373 (aux 66) \| exo 122 \| param 736`; `mod_sha1` changes | `373 (66) \| 122 \| 736`; `6d584195df63 → 0d4e0a83efe9` | HIT (exact) |
| P2 | both laws compiled; `au_i10y_i` 0 times | `consumption_joint.mod:2104` + `:2173` (14 terms, 5 bridges visible); count 0 | HIT |
| P3 | PILOT ALL PASS; ranges/OLS unchanged; mints stamps-only | ALL PASS; C1–C7 + C13 PASS; `rangeOLS 1995Q1..2026Q1`; `au_rkb_i10y`, `au_rkb_ar_L1`, `au_s_rho` byte-identical; Check B/F PASS | HIT |
| P4 ⭐ | 10y +0.206 pp @Q2, band [+0.185, +0.215] | +0.2058 @Q2; INSIDE both class bands; production +0.2080 | HIT to 0.2 % of certified |
| P4a | `AU_I10Y_GAP(Q1) = 0` exactly; peak Q1 → Q2 | impact/peak 0.000; peak @Q2 | HIT |
| P4b | front-loading 1.000 → 0.000 in R0 and PF | 0.000 (R0) vs 0.000 (PF) | HIT |
| P5 | eps_i/RER shallower into [−0.05, −0.13], 1–2 q later; **`fx_ok` holds** | −0.126850 → −0.048329, still @Q8; **`fx_ok` FALSE in R0** | MISS (a WALL assumption welded to a leg prediction — see the P5 lesson below) |
| P6 | ≥ 100 of 145 legs move | 132 | HIT |
| P7 ⭐ | PF every host OWN within bands | OWN: `1.5840e-2`, `0.175`, `0.032` | HIT |
| P8 | Check H: `AU_PV_I` clean, no pin row; ZIMIC unchanged | H PASS; `AU_PV_I` absent from H1/H2; ZIMIC 4.708e-01 = pin | HIT |
| P9 | coverage 158; `pv_i` SUBST → PORT; +5 BR rows | 157; pins not yet written (post-battery work; moot on revert) | MISS (moot on revert) |
| P10 | TOTALGAP 107 ± 4 / INSIDE 18 ± 3, all attributed | TOTALGAP 105, INSIDE 20; 8 moves attributed; one new UNPINNED DEFECT `eps_i/gdp_pct` (disclosed) | HIT |

**Clause 1 — TRIPPED.** `monetary_irf_report.txt:92` `WALL P15 fx_ok … : false` (`:218` TIER 1 STRUCTURAL false). `monetary_irf.m:345` `fx_ok = all(irf_s(1:12) <= 0) && twin_s_peak < 0`; the failure is Q1 alone — every `AU_PV_I` regressor sits at (−1), so `AU_I10Y_GAP(Q1) = 0` exactly (P4a), and `− au_s_uip*AU_I10Y_GAP` (`financial.mod:437`) is the twin's ONLY impact FX channel (before the stage it delivered −1.00 × 0.1214 = −0.121 % at Q1).
**Clause 2 — NOT TRIPPED.** TOTALGAP 107 → 105, INSIDE 18 → 20, Z 43 → 42; the one new unpinned row attributed.
**Clause 3 — TRIPPED on 3(b) as refined at §1.-299.** `eps_g/real_exchange_rate_pct` `t1b_sign_ok 1 → 0`, LOBE-ORDER → INVERTED, `twin_at_cert_peak −0.000651 → +0.005045` against cert −0.127553 @Q17 — AWAY at the certified quarter, a NEW inversion, single-lobe, not R8-exempt. The one reported SIGN FLIP, `eps_c/RER`, is TOWARD.
**Clause 4 — NOT TRIPPED, one control degraded and disclosed:** C5 ran as a text-parse of `au_pac.mod:2825` against `r31_coef` (the same table that wrote the history), so it no longer independently catches a transcription error; the joint stage pre-registers Φ from a MATLAB recompute through `build_pv_var.m`.
**Clause 5 — NOT TRIPPED.** Check H PASS; `AU_PV_I` clean; ZIMIC unchanged.

**VERDICT: REVERT** (clauses 1 and 3(b)). Restore battery `L31R` (bit-identity to BEFORE_3_1 confirmed by the orchestrator).

**Finding:** the literal is correct and the model side is clean, but the twin's FX block has no contemporaneous rate channel once the 10y is production's lagged PV — no coefficient fixes it. Rows 3.1 and 3.2 must land as ONE JOINT stage (the row 2.1 precedent, §1.-285/-289; the mirror image of row 1.3's §1.-280(3)). Correction: production's own `pv_i_uip` has only a foreign contemporaneous term, so production's own `s_gap(Q1)` on a domestic shock is [inferred] ≈ 0 — row 3.2 restores the Q2-onward hump, not an impact appreciation. **RULING R10 FILED:** whether the `fx_ok` Q1 leg is satisfied by an analytic zero or needs a tolerance is a wall question, the principal's. **P5 lesson:** a prediction about a WALL must be derived from the same arithmetic as the predictions about the legs — never asserted beside them; composing P4a with `monetary_irf.m:345` and `financial.mod:437` at spec time would have derived the kill before the battery ran.
