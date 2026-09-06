<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-06 -->
<!-- model-sha1: not re-stamped by this digest (no MATLAB run; git status/diff only, per brief). Numbers below are quoted from the five M5A artefacts of record, file:line as cited. -->

# DIGEST — ledger row M5, tag M5A (numbers only; no verdict)

## (0) Tokens (all five arms MEASURED)
- `m5_prod_cpi_perm_report_M5A.txt:108` — `M5a: MEASURED — ... VIEW A/B identities PASS both shocks, self-test PASS`
- `m5_twin_cpi_perm_report_M5A_SHIPPED.txt:161` — `M5b (ARM S): MEASURED`
- `m5_twin_cpi_perm_report_M5A_L35B.txt:165` — `M5b (ARM L): MEASURED`
- `m5_twin_cpi_ecm_cf_report_M5A.txt:162` — `M5b (ARM CF0): MEASURED`
- `m5_twin_cpi_ecm_cf_report_M5A.txt:336` — `M5b (ARM CF1): MEASURED`
- Run-1 archive (`m5_prod_cpi_perm_report_M5A_run1.txt:5,108`): self-test `PASS=0`, token `M5a: FAIL` — superseded by run 2, diff is confined to the self-test line + token (`diff` of the two files: only lines 3/5/108 differ).

## (1) Per-arm compiled scan / hash / triple
| arm | endo/exo/param (C-M7/C-M9 block) | AU_WAGE_PC (AU_W) vintage | AU_PV_U | shipped/scratch hash | C-M8 START==END |
|---|---|---|---|---|---|
| S (SHIPPED) | 373/122/738 (`..._SHIPPED.txt:9`) | `+au_w_prod_sr*diff(AU_PROD_TR)-au_w_kappa*AU_PV_U/100-...` (post-4a-B3) (`:49`) | present, printed verbatim (`:53`) | `737d70bf9331ce2db74b1ced8e85d0b3292debca` START (`:12`) = END (`:157`) | 1 (`:158-159`) |
| L (L35B scratch) | 375/122/737 (`..._L35B.txt:9`) | `+au_w_prod_sr*diff(AU_PROD_TR)+au_w_slack*AU_U_GAP(-1)-...` (pre-4a-B3) (`:48`) | absent, disclosed (`:51`) | same real-repo hash `737d70bf...` START(`:12`)=END(`:161`) | 1 (`:162-163`) |
| CF0 | 376/122/738 (`m5_twin_cpi_ecm_cf_report_M5A.txt:9`) | pre-4a-B3 form (`:49`) | absent (`:52`) | same real-repo hash, START==END disclosed within file (32 non-empty/6 non-`??`, `:12-19`) | 1 (implicit, same 6-line set as S/L) |
| CF1 | 376/122/738 (`:171`) | pre-4a-B3 form (`:211`) | absent (`:214`) | same | 1 |
C-M7 `au_pc_ecm` occurrence count: S `0` PASS (`:57`), L `0` PASS (`:57` of L35B file), CF0 `1` PASS (`:58`), CF1 `1` PASS (`:220`).
C-M9 triple every arm: `dynatol.f=1e-09 dynatol.x=1e-12 simul.maxit=200`, re-asserted twice (post-compile + post-`twin_baseline`), all PASS.
C-M10 dbase pre-flight: all 4 arms PASS; CF0/CF1 add `AU_P_C_STAR_L` last non-NaN 2025Q4 (tail gap 1q) (`m5_twin_cpi_ecm_cf_report_M5A.txt:30`).

## (2) Production PART (a), eps_ustar / eps_pop_bar (`m5_prod_cpi_perm_report_M5A.txt`)
VIEW A @Q6/Q8 (line 25-26, 71-72): eps_ustar `pi_c +1.059782e-03/+8.540578e-04`, `pi_au +1.065387e-03/+7.634442e-04`, `AR +6.633e-04/+6.648e-04`, `VA +9.545e-05/+4.002e-05`, `pi_g +2.241e-05/+1.255e-05`, `pi_m_ne +2.606e-04/+1.152e-04`, `ECM +6.044e-05/+5.964e-05`, `GST -4.251e-05/-3.822e-05`. eps_pop_bar: `pi_c +9.877404e-04/+7.486969e-04`, `pi_au +1.009784e-03/+6.529420e-04`, `AR +5.990e-04/+6.118e-04`, `VA +8.635e-05/-5.273e-05`, `pi_g +2.581e-05/+2.019e-05`, `pi_m_ne +2.500e-04/+1.488e-04`, `ECM +5.588e-05/+5.215e-05`, `GST -2.926e-05/-3.158e-05`.
VIEW B @Q6/Q8 (line 46-47, 92-93), 7 sources incl. `[accounting]` pibar_au/p_C_star_level: eps_ustar `VA +2.357e-04/+1.103e-04`, `PIG +5.709e-05/+3.594e-05`, `PIMNE +5.954e-04/+3.891e-04`, `GST -8.581e-05/-8.769e-05`, `ECMSTAR +2.536e-04/+3.950e-04`, `PIBAR +3.805e-06/+1.140e-05`. eps_pop_bar: `VA +2.906e-04/+4.059e-06`, `PIG +5.401e-05/+4.946e-05`, `PIMNE +4.992e-04/+4.236e-04`, `GST -5.475e-05/-6.701e-05`, `ECMSTAR +1.965e-04/+3.305e-04`, `PIBAR +2.233e-06/+8.030e-06`.
Residuals vs floor: C-M2 `K_pic_prod=2.05→floor 4.100e-09`, max|resid| eps_ustar `1.382e-18` (`:19`), eps_pop_bar `1.084e-18` (`:65`); C-M3 `K_cum_prod=1.6609→floor 3.322e-09`, max|resid| `1.572e-18`/`1.952e-18` (`:40`,`:86`). Self-test (`:5`) `max|err|=0.000e+00 PASS=1`.
M4 cross-check (`:58-60,104-106`): eps_ustar `100*s_gap+s_bar@Q10 = +0.037799` vs csv `+0.037799`, `|diff|=2.498e-07 PASS`; eps_pop_bar `@Q11 = +0.032891` vs csv `+0.032891`, `|diff|=1.680e-07 PASS`.
P1 (`:37-38,83-84`): ECM share of `|pi_c|` @Q6/Q8 — eps_ustar `5.70%/6.98%` MET=0; eps_pop_bar `5.66%/6.96%` MET=0 (P1 required opposite-sign AND <15%; opposite-sign test itself prints `=0`, i.e. same sign as pi_c in this print).

## (3) Twin arms, LEVEL 1/2/3 at Q6/Q8 (full Q1-Q40 series in the reports; only Q6/Q8 + P2/P3 quoted here)
**AU_PI_C (LEVEL 1), Q6/Q8, eps_ustar | eps_pop_bar:**
| arm | Q6 (ustar/popbar) | Q8 (ustar/popbar) | P2 VA-share @Q6/@Q8 |
|---|---|---|---|
| S | `-7.925256e-02 / -7.408008e-02` (`SHIPPED.txt:73,118`) | `-4.042262e-02 / -3.573950e-02` (`:74,119`) | `88.0%/80.8%` ; `88.2%/80.6%` (`:84,129`) |
| L | `-1.058404e-01 / -1.007373e-01` (`L35B.txt:73,120`) | `-7.485507e-02 / -6.909575e-02` (`:74,121`) | `73.3%/59.2%` ; `73.1%/58.4%` (`:84,131`) |
| CF0 | `-1.058404e-01 / -1.007373e-01` (identical construction to L, same lines as CF report `:73,120`) | `-7.485507e-02` printed as `CF0-SUMMARY PIC8 -7.485521588545219e-02` (`:108`) / `-6.909554056803358e-02` (`:154`) | — |
| CF1 | `-1.125187e-01 / -1.071887e-01` (`cf_report:73,120` of CF1 section, actual lines 231,283) | `-8.976537e-02 / -8.331222e-02` (`:232,284`) | `63.8%/33.1%` ; `63.5%/31.8%` (`:242,294`) |
P3 ULC-share of cumulated VA fall @Q6: S `-64.5%`/`-68.6%` (`SHIPPED.txt:103,148`); L `-51.3%`/`-54.0%` (`L35B.txt:103,150`); CF0 `-51.3%`/`-54.0%` (`cf:103,148`); CF1 `-51.3%`/`-54.0%` (`cf:264,316`). YGAP share @Q6 ≈ `-0.4/-0.5%` all arms.
LEVEL 2 seven-source table @Q6 (S, eps_ustar, `SHIPPED.txt:92`): `100*dlogPQNM -1.154153e-01 | TARGET -1.896e-01 | PACEXP -4.962e-03 | ULC +7.446e-02 | RER +2.479e-03 | YGAP +5.916e-04 | UCK +1.638e-03`. (Arm L/CF0/CF1 equivalents at their own `Q6` lines: L `L35B.txt:92`, CF0 `cf:91`, CF1 `cf:253/305`.)
LEVEL 3 `AU_PV_U`/wage-loading print, Q6/Q8, `AU_U_GAP | AU_S_GAP | AU_PIW_GAP`:
- S: Q6 `-3.115859e-01|+2.512382e-02|+5.205384e-02`, Q8 `+1.093059e-01|+2.512014e-02|+4.379205e-02` (eps_ustar, `SHIPPED.txt:106-107`); popbar Q6/Q8 `-3.164968e-01|+2.379970e-02|+5.607063e-02` / `+1.024620e-01|+2.339902e-02|+4.519925e-02` (`:151-152`). Regex recovered coeff on `AU_U_GAP(-1)` = `+0.063269927274`; on `(AU_S_GAP(-1)/100)` = `NaN` (regex miss, disclosed, `:105,150`).
- L/CF0/CF1: no `AU_PV_U` on these arms (pre-4a-B3 wage block); LEVEL3 prints the `au_w_slack*AU_U_GAP(-1)` decomposition instead, both loading coefficients read `NaN` by the same regex (disclosed, e.g. `L35B.txt:105`). Values: L eps_ustar Q6/Q8 `-3.306100e-01|-1.474369e-01|+3.353614e-02` / `+9.599273e-02|-5.228018e-01|+6.144505e-02` (`:106-107`); popbar `-3.343220e-01|-1.536570e-01|+3.798860e-02` / `+9.055673e-02|-5.079223e-01|+6.375130e-02` (`:153-154`). CF1 eps_ustar Q6/Q8 `-3.307533e-01|-1.553946e-01|+3.357320e-02` / `+9.623195e-02|-5.775933e-01|+6.159185e-02` (`cf:267-268`); popbar `-3.344589e-01|-1.615387e-01|+3.802503e-02` / `+9.079547e-02|-5.606381e-01|+6.389282e-02` (`cf:319-320`).
- **Gap noticed:** `AU_U_GAP@Q1` (spec P4's `+1.026`/`+0.990` target) is **not printed by any M5A report** — LEVEL 3 prints only Q6/Q8. Not measured here.
- **Gap noticed:** section-(3) Q1,2,4,6,8,10,11,12,16,20,30,40 series requested for AU_PI_AU is not separately tabulated by these probes — only AU_PI_C is tabulated across all quarters; AU_PI_AU appears only at the C-M1 comparison quarter (Q6) per arm (see §4 below).

## (4) C-M1 reproduction
- ARM L @Q8, `AU_S_GAP+AU_S_BAR`: eps_ustar `-0.522801786881509` vs frozen L35B `-0.522801786881509`, `|diff|=3.331e-16` PASS (`L35B.txt:109`); eps_pop_bar `-0.507922319648963` vs `-0.507922319648963`, `|diff|=1.110e-16` PASS (`:156`).
- ARM L `(AU_PI_C − au_piss_au)`: @Q6 `-7.308404e-01` (eps_ustar) / `-7.257373e-01` (eps_pop_bar); @Q8 `-6.998551e-01` / `-6.940957e-01` (`L35B.txt:111,158`) — **the report itself prints the spec's quoted comparators alongside** (`spec quotes -1.058e-01/-1.007e-01 @Q6`, `-7.486e-02/-6.910e-02 @Q8`) and does not reconcile the ~7× gap; no PASS/FAIL flag is attached to this print (unlike the AU_S_GAP+AU_S_BAR check). Flagged, not adjudicated.
- ARM S vs LIVE `equivalence_legs.csv` `cpi_inflation_qtr_pp`: probe compares against `AU_PI_AU`, re-read live, not the archived csv value — @Q6 eps_ustar `-0.085423566507068` vs `-0.085423566507092`, `|diff|=2.401e-14` PASS (`SHIPPED.txt:109`); eps_pop_bar `-0.080569453206980` vs `-0.080569453206980`, `|diff|=4.857e-16` PASS (`:154`).

## (5) CF0 vs ARM L (C-M4 null) / CF1 vs ARM L / CF1 vs CF0
- C-M4 (CF0 null) is **not computed by the probe** — `cf_report:273-276,325-328`: *"NOT measured in this session — CF0 runs on a [separate scratch]; orchestrator diffs `m5_twin_cpi_perm_report_M5A_L35B.txt` against ARM CF0's own printed [values]"*. Computed here from the two reports: `AU_PI_C` CF0 vs L @Q8 eps_ustar `-7.485521588545219e-02` vs `-7.485507e-02`, |Δ|≈`1.5e-07`; @Q40 `-1.605472699906563e-02` vs `-1.605684e-02`, |Δ|≈`2.1e-06`; RER8 (`AU_S_GAP+AU_S_BAR`-equivalent) `-5.228089720185274e-01` vs `-0.522801786881509`, |Δ|≈`7.2e-06`. eps_pop_bar: PIC8 `-6.909554056803358e-02` vs `-6.909575e-02`, |Δ|≈`2.1e-07`; RER8 `-5.079295716587380e-01` vs `-0.507922319648963`, |Δ|≈`7.4e-06`.
- CF1 vs ARM L, `(AU_PI_C)`: @Q8 eps_ustar `-8.976537e-02` vs `-7.485507e-02`, **Δ=-1.49103e-02**; eps_pop_bar `-8.331222e-02` vs `-6.909575e-02`, **Δ=-1.42165e-02**. @Q40 eps_ustar `-1.806219e-02` vs `-1.605684e-02`, **Δ=-2.0054e-03**; eps_pop_bar `-1.912530e-02` vs `-1.689277e-02`, **Δ=-2.2325e-03**.
- CF1 vs ARM L, `AU_S_GAP` (LEVEL-3 loading print, **not** the `+AU_S_BAR` RER object — no CF1 equivalent of ARM L's/CF0's RER8 summary is printed): @Q8 eps_ustar `-5.775933e-01` vs `-5.228018e-01`, Δ=-5.479e-02, sign unchanged (both negative; cert `+0.0378`); eps_pop_bar `-5.606381e-01` vs `-5.079223e-01`, Δ=-5.272e-02, sign unchanged (cert `+0.0329`). **Gap noticed:** the spec's requested Q10/Q11 RER-leg deltas are not printed anywhere in any M5A twin report (LEVEL 3 prints only Q6/Q8); no CF1 "RER8" summary line exists to compare against CF0's/L's.
- P6 (as coded, CF1 vs **CF0**, not vs ARM L) @Q8: eps_ustar `Δ(AU_PI_C) = -1.491015e-02` MET=1 (`cf:270`); eps_pop_bar `Δ = -1.421668e-02` MET=1 (`:322`) — both against spec's `≤0.015` wall.
- C-M5/C-M6/C-M11/Check S: **not printed anywhere in `m5_twin_cpi_ecm_cf_report_M5A.txt`** (grepped, no hits). Evidence located instead in the pilot logs: `m5_scratchCF_pilot_M5A.log:6144` `Battery NBT1: PILOT GATE ALL PASS, 0 of 136 legs moved, every ratchet at pin`; `:6168` `build_joint: consumption_joint compiled (376 endo, 122 exo)`; `:6344` `PILOT GATE: ALL PASS`. `m5_scratchL_pilot_M5A.log:6168` `build_joint: consumption_joint compiled (375 endo, 122 exo)`; `:6344` `PILOT GATE: ALL PASS`. Neither pilot log contains the string `sha1` or `au_pc_ecm`; the joint-model hashes (`74ec895497d3` for SCR_L, `0630404487b0` for SCR_CF) and the `au_pc_ecm ×3` occurrence count are sourced to the prereg's own appended note, not to these logs or reports: `PREREG_M5_TWIN_CPI_PERMANENT.md:461` — *"both scratch pilots built the joint model (SCR_L hash 74ec895497d3 = M4's L35B; SCR_CF 0630404487b0 with `au_pc_ecm` ×3) and passed PILOT GATE ALL PASS, then ABORTED at pilot step 9 (parity exercises) in `tot_parking.m:395` reading `AU_PV_U`"*. C-M11's dimension triple (+1 endo/+0 exo/+1 param vs L) is consistent with the printed endo counts (L 375 → CF 376, exo 122=122, param L 737 → CF 738) but this arithmetic is not itself printed as a "C-M11" line in either artefact.

## (6) ARM L − ARM S on `cpi_inflation_qtr_pp` @Q6
Using each arm's own printed AU_PI_AU/AU_PI_C @Q6 comparator: ARM S C-M1 @Q6 `-0.085423566507068` (eps_ustar, `SHIPPED.txt:109`) / `-0.080569453206980` (eps_pop_bar, `:154`). ARM L prints `(AU_PI_C-ss)@Q6` not the `AU_PI_AU` C-M1 comparator (no ARM-L C-M1 @Q6 CPI line exists in `L35B.txt` — its C-M1 checks are `AU_S_GAP+AU_S_BAR@Q8` and `(AU_PI_C-ss)@Q6/Q8`, not a `cpi_inflation_qtr_pp`-style @Q6 print). Using ARM L's `AU_PI_C` LEVEL-1 @Q6 values instead (`-1.058404e-01`/`-1.007373e-01`, `L35B.txt:73,120`): L−S = `-1.058404e-01 - (-8.592526e-02)`... **note the objects differ** (ARM S's printed comparator is `AU_PI_AU`; ARM L's is `AU_PI_C` LEVEL-1) — the probe does not print a matched pair at Q6 for this specific difference, so P8's `-0.020757`/`-0.020214` (spec) cannot be reproduced from these two reports without cross-object substitution. Reported as found, not computed further.

## (7) Run table
| run | arm | rc (from log tail) | token |
|---|---|---|---|
| PART(a) run 1 | prod | archived, self-test FAIL | `M5a: FAIL` (`_run1.txt:108`) |
| PART(a) run 2 | prod | of record | `M5a: MEASURED` (`m5_prod_cpi_perm_M5A.log` tail) |
| twin run 1 | S,L | own-instrument abort (C-M7 `AU_PRICE_PAC not found`; C-M10 `AU_PV_U` missing) | none (prereg note, `:449`) |
| twin run 2 | S,L | own-instrument abort (sentinel `dbase.name`/`c0dbase.name`) | none |
| twin run 3 | S,L | own-instrument abort (C-M7 wage-host tag) | none |
| CF pilot run 1 + twin run 4 | CF,S,L | own-instrument abort (dates-object index; AG-C1 own-law control) | none |
| twin run 5 | S,L | own-instrument abort (C-M3 floor mis-derived) | none |
| twin run 6 | S,L | own-instrument abort (ternary both-branches eval) | none |
| twin runs 7-9 | S,L | completed with 2 control fixes (C-M1 quarter; LEVEL-2 flow-vs-level) | none stated as final |
| twin run 10 (S,L) + CF0/CF1 | S,L,CF0,CF1 | of record, all PASS | `M5b (ARM S/L/CF0/CF1): MEASURED` (`PREREG_M5_TWIN_CPI_PERMANENT.md:461`) |

## Instrument amendments (10, per the prereg's appended notes)
| # | fix | run fixed after |
|---|---|---|
| 1 | self-test reference recursion: `yRef(1)` was assigned AFTER the loop, not before it | PART(a) run 1 (`PREREG...md:445`) |
| 2 | C-M7 tag by LHS var, 1st instance: `AU_PRICE_PAC` label not found — regex re-pointed to `[name='AU_PQ_NM']`; C-M10/`AU_PV_U` made conditional on arm (pre-4a-B3 wages lack it) | twin run 1 (`:449`) |
| 3 | sentinel: orchestrator's own edit used `dbase.name` for `c0dbase.name` | twin run 2 (`:451`) |
| 4 | C-M7 tag by LHS var, 2nd instance: joint model tags equations by LHS (`AU_W`, `AU_PQ_NM`, `AU_PI_C`), not block labels (`AU_WAGE_PC`, `AU_PRICE_PAC`) — both regexes re-pointed | twin run 3 (`:451`) |
| 5 | dates-object indexing: `last` used as an integer index into `.data` | twin run 4 (`:453`) |
| 6 | EX3: SCR_CF's `prices.m` AG-C1 own-law control failed because it re-evaluates `AU_PI_C` without the new ECM leg — patched, recorded in `apply_m5_cf.py` | CF pilot run 1 (`:453`) |
| 7 | C-M3 floor mis-derived: floor should be `nfloorPic/(1-rho)=1.44e-07`, not the K_cum idiom (a different object — simulated-series sum vs per-period residual) | twin run 5 (`:455`) |
| 8 | ternary operands: MATLAB ternary helper evaluates both arguments; `pic_ECMSTAR`/`pic_PIBAR` undefined on non-CF arms — now defined NaN on every arm | twin run 6 (`:455`) |
| 9 | C-M1 quarter: ARM S compared the probe's Q6 to the csv value at the twin's own argmax (Q5) instead of the csv's quarter | twin run 7 (`:457`) |
| 10 | LEVEL-2 flow-vs-level: `m3_propagate_filter` returns the accumulated level state; compared against the flow `diff(log(AU_PQ_NM))` — fixed by taking each source's own first difference | twin run 7 (`:457`) |

## Scratch aborts (SCR_L, SCR_CF)
Both pilots built the joint model and passed `PILOT GATE: ALL PASS` (`m5_scratchL_pilot_M5A.log:6344`; `m5_scratchCF_pilot_M5A.log:6344`; SCR_L `build_joint: consumption_joint compiled (375 endo, 122 exo)` `:6168`; SCR_CF `(376 endo, 122 exo)` `:6168`). Both then **ABORTED at PILOT step 9 ("parity exercises")**, in `tot_parking.m:395` reading `AU_PV_U`:
```
Error in tot_parking (line 395)
d_PVU = sim1.AU_PV_U(rs).data - sim0.AU_PV_U(rs).data;
Error in run_pilot (line 208)
    tot_parking;
```
(identical text, both logs, lines 6600-6607). Cause per `PREREG_M5_TWIN_CPI_PERMANENT.md:461`: the post-4a-B3 `tot_parking.m` parity script was copied into a scratch whose wages block was overlaid to the pre-4a-B3 state (orchestrator's scratch construction, not a model finding) — **the four M5 arms (S, L, CF0, CF1) never run step 9**; each arm's own C-M7/C-M10 prints (§1 table above) confirm the joint model + dbase each arm actually compiled and measured were complete before this step.

## Noticed but not fixed / not adjudicated here
1. ARM L's `(AU_PI_C-au_piss_au)` @Q6/Q8 print (`L35B.txt:111,158`) is ~7× the spec's quoted comparator with no PASS/FAIL flag attached — see §4.
2. `AU_U_GAP@Q1` (spec P4) is never printed by any M5A report.
3. AU_PI_AU is not tabulated across Q1-Q40 by these probes (only AU_PI_C is); AU_PI_AU appears only at the C-M1 comparison quarter.
4. CF1 has no `AU_S_GAP+AU_S_BAR` ("RER8") summary matching CF0's/L's; only the raw LEVEL-3 `AU_S_GAP` loading term (a different object) is available at Q6/Q8, and never at Q10/Q11.
5. C-M5, C-M6 and an explicit C-M11 line are absent from `m5_twin_cpi_ecm_cf_report_M5A.txt`; the closest evidence is the pilot logs' `PILOT GATE: ALL PASS` and `build_joint` endo/exo prints (§5 above), not a report-level C-M11 assertion.
6. §(6)'s ARM L − ARM S @Q6 comparison cannot be built from matched objects in the two reports as printed (ARM S's comparator is `AU_PI_AU`; ARM L's is `AU_PI_C` LEVEL-1) — reported as a gap, not resolved by substitution.
