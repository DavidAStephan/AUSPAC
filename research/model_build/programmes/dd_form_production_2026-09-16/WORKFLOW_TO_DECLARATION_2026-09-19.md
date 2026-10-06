# WORKFLOW — from the current dd-form twin to the DECLARED THREE-REGIME PRODUCTION MODEL, 2026-09-19
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 8b761e73 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-19
     ⚠ THAT STAMP IS PRODUCTION'S (dynare/au_pac.mod, REGIME=0) — the form CLAUDE.md's investigation
     protocol item 5 asks for. THIS DOCUMENT'S CLAIMS ARE AGAINST THE dd-form TWIN:
     dd_twin/model/consumption_joint.mod 92d3165b07fa. Both are recorded so neither is mistaken for the other. -->

<!-- repo-head: 358a28ca | dd_twin/model/consumption_joint.mod sha1 (plain file): 92d3165b07fa | last SCORED battery: L104R (model f45848fc0eca, D0 356/1041 OPEN at T=400)
     | ledger: research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md, phases W0 · N2 · N1r · N3 · F · E · D (Check O; ids named in SYNTHESIS Addendum A6)
     | charter: prompt.md (§1.-452) | horizon ruling R70: register §1.-468 | supersedes DRIVER.md for PHASES, SEQUENCE AND EXITS (DRIVER.md keeps its instrument table) -->

**Written for:** the session that runs the programme (orchestrator, analyst, coder, verifier). It is the ledger's authority for
what a row must show and in what order rows run. The charter (`prompt.md`) stays the authority for *why*; its §9 working rules
apply verbatim to every row and are cited here, not copied.

---

## 0. The ruling this workflow implements — R70, the horizon (register §1.-468)

**The principal, 2026-09-19:** *"on the horizon, let's make it T=200; if it hasn't converged by then it never will."*

What that changes, stated once:

1. **D0 is scored at T = 200 in every regime.** `lr_probe.m`'s default horizon moves 400 → 200 (row W0.1). The half-horizon
   column is Q100. The charter's §11.9 (T = 400) and STANDING_CLAUSES v6's "at T = 400" are superseded by §1.-468.
2. **Converged by Q200 or failed.** A wall row passes only if it is inside R67's tolerance at Q200 **and settled**: the path may
   not have moved by more than the tolerance over the last 40 quarters, `|x(200) − x(160)| ≤ tol`. A row inside the band but still
   travelling through it is a FAIL, not a disclosure. ⚠ The settlement test is *my* implementing convention for the ruling's
   second clause; it is provisional and reversible by a register entry. HDEP (Q100 outside tolerance) stays a printed disclosure.
3. **A slow mode is a defect, not a horizon problem.** The MCE mode with a ~281-quarter half-life (§1.-462 correction, N1.5) must
   be *shortened* (row N2.2) — no row may propose a longer horizon as its remedy. `LR_T > 200` remains available for **diagnosis
   only**; any run with `LR_T ≠ 200` carries the `DIAGNOSTIC — NOT SCOREABLE` token.
4. **The MCE terminal at T = 200 is part of the model's answer.** A forward solve prices its remaining path off the fixed-point
   terminal; under R70 that pricing is what the model is judged on. Nobody re-litigates a T = 200 verdict with a T = 800 number.
5. **Cost.** A T = 200 forward solve carries half the unknowns of T = 400 (`endo × 200`), and FB.6 measured the ramp at 62.5 s
   against 284 s. That is the reason the exact tier becomes measurable on this machine at all — but it is not yet measured cold
   (§1.-467: a cold `LR_T=200` setup ran 160 min on a swapping machine without finishing). Row W0.2 measures it before any row
   spends a battery.
6. **`lr_pin.txt` is re-pinned at T = 200 by hand** (row W0.2), citing §1.-468. The 356-row OPEN set at T = 400 is history; the
   T = 200 count is the new baseline, and a change in the count between the two is **not** a kill (different instrument).

---

## 1. State at start — verify every line before relying on it (the orchestrator's V0)

| item | value at writing | verify with |
|---|---|---|
| HEAD | `358a28ca` (N1.0b option (A) landed, committed by the principal) | `git log --oneline -1` |
| tree | clean except 4 untracked `FB2_smoke/*.mat` | `git status --short` |
| model of record | `dd_twin/model/consumption_joint.mod`, plain sha1 `92d3165b07fa`; ⚠ the T = 100 probe of 12:46 stamped `e96abd6e68d8` — reconcile at V0 (the probe's stamp may normalise) | `sha1sum dd_twin/model/consumption_joint.mod` |
| last scored battery | `L104R` (model `f45848fc0eca`): D1–D5 PASS, D0 356/1041 OPEN at T = 400 | `dd_twin/L104R.done`; `python3 dd_twin/aux/check_three_regime.py` |
| N1.0b(A) on the landed build | PILOT ALL PASS, Check H PASS, WALL 12 machine zero; R0/MCE/HY solve at `LR_T=100`; **no battery** | §1.-466 / §1.-467 |
| `lr_neutrality_report.txt` on disk | a one-arm `LR_T=100` diagnostic — D0 reads NOT MEASURED | `python3 dd_twin/aux/check_lr_neutrality.py` |
| guards | Z 55 / Q 30 stale / TT stale (all by design until N0.3 and the next re-pin); every other guard PASS | `zsh dd_twin/aux/run_guard_sweep.sh` |
| next battery tag | **`L106A`** (`L105A` was spent on a stopped run, §1.-462; its logs exist, no token) | `ls dd_twin/*.done \| sort -V \| tail -1` |
| machine | 8 GB, swapping; one T = 400 ramp peaked at 3.3 GB RSS (FB.6) | `vm_stat`, `sysctl vm.swapusage` |
| production gates | `check_bk_var` / `check_bk` / REGIME=1 reports dated 2026-08-20 — a month stale | re-run before quoting (CLAUDE.md) |

If any line disagrees with the tree, the first deliverable of the session is the corrected table, not a row.

---

## 2. The finished state (charter §13, with R70)

A declaration written from a battery token that states, per regime (R0, HY, MCE):

1. **D0 PASS at T = 200** — LR1, LR2, LR3, LR4 at R67's tolerances, every row settled (§0.2), Q100 printed beside Q200;
2. **D2′ and D3 PASS**, D4 anticipation PASS in HY/MCE, every harness wall green, the inside-band count and every OUTSIDE cell's
   cause disclosed;
3. **the feature list closed** — every `au_pac.mod` feature present in ECB-MC form, or absent on a DATA-BLOCKED / OUT-OF-CHARTER
   ground named in the ledger (Check C re-based to features, ratchet `ABSENT-live features with no ground = 0`);
4. the cutover ruling recorded; `dynare/au_pac.mod` banner-marked as the feature reference; the RDP §11 twin table regenerated
   (Checks TT/U/I/P PASS); forecast mode (row 12.2) verified on the dd-form model.

The exit token stays `EXIT CONDITION MET (charter §13) -- D0-D5 PASS`.

---

## 3. The ladder

⚡⚖ **THE CADENCE, amended 2026-09-19 by R71 (register §1.-470, STANDING_CLAUSES v10).** Every row is checked on **every
iteration** with the **mini battery** — `zsh dd_twin/run_mini.sh [label]`, one LR arm per wall (`eps_pop_bar_B` · `eps_eff_bar` ·
`eps_s` · `eps_pibar_perm`), all three regimes, T = 200, **~10 min**. `run_step_fast.sh` runs **only before a LANDING or when a
re-pin is due** (~64 min). ⛔ The mini battery is a **DIAGNOSTIC and cannot become D0**: `LR_ARMS` downgrades the probe's token,
`check_lr_neutrality.py` reads NOT MEASURED and exits 2, no pin moves, and `run_mini.sh` writes no `.done`. ⚠ A mini run does
**not** measure the 10 arms outside the set (most of LR2, **seven of eight LR3 arms**) or **D1–D5 at all** — a row's prereg must
say which of those its claim needs. ⚠ N2.3 must add its own arm (`MINI_ARMS=…,eps_c,eps_pibar_au`); `cum_B_G`'s ×42/×242
failures are not in the default set.

Every row: one build, one adjudicated fix, land or revert (prompt §9 stop rule). Every row is **scored on D0 first**. Kill clauses
common to every row: a NEW D0 failure (`check_lr_neutrality.py`), a LOST class sign (D3, clause 3′), any harness wall (D5), a
shrinking row set, and R70's settlement clause on any row the change reaches. Ratchets kill on a NEW failure only.

Estimated battery count to declaration: **25–35 landing batteries plus reverts** — but under R71 most iterations are **mini runs at
~10 min**, and a full battery is spent only at a landing or a re-pin. [superseded 2026-09-19] "at the unswapped cost W0.2 measures.
If W0.2 measures a T = 200 fast battery above ~90 min, the hardware recommendation of FB.6 stands and is the first thing to
report." — **the hardware question is ANSWERED and the stop does NOT fire**: all three regimes set up and solved at T = 200 in
**3 m 08 s on a SWAPPING machine** (residuals 1.125e-15 MCE, 2.129e-15 HY; §1.-470). §1.-467's 160-minute failure was a **cold**
`pf_setup_cache`. FB.6 still governs the full battery; it does not govern a mini run.

### Phase W0 — the horizon instrument and the machine (no model change)

| row | object | exit | kill / stop |
|---|---|---|---|
| **W0.1** | **R70 in the instrument.** `lr_probe.m`: default `T = 200` (line 41); `LR_T` stays a diagnostic override and the token downgrade at line 376 fires on `T ≠ 200`, not on `LR_T` being set; a 12th printed field `dev@T-40` on every `LRROW`; the verdict word gains `MOVING` when `\|x(T) − x(T−40)\| > tol`, and a MOVING row is FAIL. `check_lr_neutrality.py`: parse the 12th field, recompute SETTLED from the printed numbers, **refuse to score an 11-field report as D0** (cannot read → exit 2), self-test extended (S10 a MOVING row inside band → FAIL; S11 an old-format report → cannot read). `AU_W_G_GAP` and the future NFA stock added to the printed REPORT list so N2.1b/N2.3 can be measured MATLAB-free. STANDING_CLAUSES v9 written (done with this workflow). | self-tests PASS; a one-arm smoke `LR_ARMS=eps_eff_bar LR_REGIMES=R0` prints the new column; `check_three_regime.py --selftest` 22/22 | any parser that reads `LRROW` breaks (grep them first: `check_lr_neutrality.py`, `check_three_regime.py`, `cmp_lr_verdicts.py`) |
| **W0.2** | ✅⚡ **SPLIT BY R71 (§1.-470). Leg (a), the hardware question, is DISCHARGED** — measured 2026-09-19 at **3 m 08 s for all three regimes at T = 200 on a swapping machine**, MCE/HY no-shock references at 1.1e-15 / 2.1e-15. The ≥ 16 GB stop does **not** fire and **the ladder is no longer blocked on a reboot**. **Leg (b), the first T = 200 `lr_pin.txt`, is still OWED** — it needs a full 14-arm battery (`run_step_fast.sh L106A`) and the reboot conditions below, but it **no longer blocks** the rows behind it: they iterate on the mini battery and land against a full battery when each is ready. Original text follows. —— **The unswapped T = 200 baseline, and the first T = 200 pin.** Before launch: reboot; exclude `dd_twin/` from Spotlight; close Chrome and the Claude desktop app; confirm swap used < 1 GB and free pages > 1 GB. Run `memprobe.sh` beside `zsh dd_twin/run_step_fast.sh L106A` on the model of record. Record per leg: wall clock, peak RSS, swap growth. Then `python3 dd_twin/aux/check_lr_neutrality.py --repin` and `check_three_regime.py --repin` **by hand, citing §1.-468**. | every leg completes; the LR leg solves 14 arms × 3 regimes at T = 200; `lr_pin.txt` re-pinned with `T=200` in its header; the D0 count per wall × regime recorded in the register as the new baseline; one memory line with the wall clock as the denominator | the LR leg cannot set up MCE/HY at T = 200 unswapped ⇒ **the programme stops here with a hardware recommendation** (≥ 16 GB); FB.6's ⛔ holds — no solver-performance row is opened instead |
| **N0.3** | Retire the production-parity shock battery, the equivalence battery and Check Z's DEFECT object from `run_step*.sh` and the sweep (charter §5/§10). ⚠ Not a deletion: `class_table_probe.m` P2 and its INHERITED/TWIN-OWN split, and Check U's `cb` source, read `equivalence_report.txt`'s CLASS BANDS block. Freeze that block once from `L104R` into `dd_twin/parity/production_class_column.txt` (production is frozen anyway) and point both readers at it. Re-adjudicate Check Q's 30 hard-stale pins. | battery `L107A` runs without the two legs; class table P2 PASS against the frozen column; Check Z removed from the sweep; Q PASS or every survivor adjudicated; wall clock saved recorded | the class table loses its P2 control, or D2/D3 read STALE |

### Phase N2 — LR3: temporary shocks leave no level or stock ratio (runs before N1.1's third attempt — R68, §1.-462)

| row | object and ECB-MC form | pre-registered acceptance | kill |
|---|---|---|---|
| **N2.1b** *(first, MATLAB-free, principal-visible)* | **What LR3 walls.** Today `cum_B_G`/`cum_B_ROW` are integrals of flows (`lr_probe.m:355`); ECB-MC and FR-BDF stabilise **stocks** (government debt ratio, net foreign assets) and the charter's words are "every LEVEL and STOCK RATIO". Proposal: wall the stock ratios — `AU_W_G_GAP` now, the N2.1 NFA stock when it exists — and demote the two integrals to REPORT. Argued from the convention, written **before** N2.1's battery so it cannot be read as making a row pass. | the register entry states the object and the ground; `lr_probe.m` wall list changed in the same commit as N2.1's prereg | a stock object that has no reader (a wall on a reporting series is not a wall) |
| **N2.1** | **The NFA stock-flow closure** (old row 8.1 in ECB-MC / FR-BDF form). (i) `AU_NFA` accumulates the current account: `AU_NFA = AU_NFA(−1)·(1 + i_f/100)/(1 + (AU_G_QNM + π)/100) + AU_B_ROW` in the fraction class, with the income balance `r_f·AU_NFA(−1)` folded into `AU_B_ROW` (production's `inc_out_gap`, ABSENT in the twin). (ii) The stabilising RER: `AU_S_BAR = −100·au_theta_rer_com·(AU_PCOM_BAR − au_pcom_norm) − 100·au_kappa_nfa·(AU_NFA − nfa_target)` with `au_kappa_nfa > 0` — cites register §5's `kappa_nfa = 0` as a production ruling this charter's §11.4 says cannot survive LR3. Every bridge visible. `AU_NFA_BAR` (commodity-trend only, zero readers) retired or made the target. | **Reach:** every arm moves `AU_B_ROW`, so every one of the 14 LR arms and 10 class arms is pre-registered with a sign — the FX arm (`eps_s`) first, it loads on the slowest mode. Predictions: `cum_B_ROW` and the NFA stock inside LR3's floor on `eps_c`/`eps_s`/`eps_tp` **in R0 at T = 200**; MCE may wait on N2.2 and says so beforehand; RER moves ≤ 0.3 % on the monetary arm; D2 FX cells stay inside their bands in all three regimes (the 8.4 landing). Read rows 8.1 (three reverts), 8.3 (HY baseline unsolvable), 3.7 (the FEER carrier measured at 50/63 % of cert) before writing the form. **Two attempts.** | a lost D3 sign; HY no-shock baseline fails to solve; `fx_phase_pin` / `fx_q1_pos_pin` move without the R25 licence; W3 walls; any new D0 failure outside LR3's own rows |
| **N2.3** | **The debt rule.** Measure `AU_W_G_GAP` at Q200 on every temporary arm × 3 regimes from `L106A`'s report (printed by W0.1). If it returns and settles: RULED, no change, the existing stabiliser (`au_rho_stab_2 = 0.1` on the flow, `au_kappa_wG_stab` on the stock) is the rule. If not: ECB-MC's tax-rule form — the tax gap reacts to the debt-ratio gap with a speed that gives a half-life < 50 q, pre-registered with its `/100` bridges. | `AU_W_G_GAP` settled inside tolerance on every temporary arm in every regime | D3; a fiscal-arm class cell leaving its band on the wrong side |
| **N2.2a** *(measure, no battery)* | **The slow forward-regime mode, attributed.** From `L106A`'s MCE rows: the Q100/Q200 ratio per object on `eps_s`/`eps_tp`/`eps_c`. Then scratch-clone channel switches at T = 200 with the `n13_mce_paths.m` warm-start idiom: (1) user cost → `AU_IB_NM_TARGET`; (2) capital in potential (`AU_QN_NM_L` reads `AU_KB_NM`); (3) the Taylor rule's u-gap leg; (4) Okun `au_phi_lfp`. One switch at a time, the ratio re-measured, the loop named. | one register entry naming the loop and the ratio each switch moves; N2.2b's candidate list ordered by that measurement | a candidate proposed without the measurement |
| **N2.2b** | **Shorten it, in ECB-MC form.** First candidate **N1.4** (the consol 10-y, already built and smoked: P1 met, endo 435 → 398; re-pre-registered at T = 200 with the ratio acceptance, its P2 memory rationale dropped); second, whatever N2.2a names (the user-cost elasticity of the investment target, or the capital accumulator's speed), imposed from FR-BDF / ECB-MC with the source cited, never tuned to the wall. | on `eps_s` MCE `AU_K`/`AU_KB_NM`: SETTLED at Q200 and Q100/Q200 ratio ≤ 0.5 (half-life ≤ 100 q); D0 gains no NEW failure; R0 byte-identical where the change is FIN-ON only | D3; a wall; a change that only passes by widening a floor |

**Phase N2 exit:** LR3 PASS on every temporary arm in all three regimes at T = 200, settled; D2′/D3/D4/D5 hold.

### Phase N1r — LR1/LR2 remainder: supply moves output one-for-one

| row | object | pre-registered acceptance | kill |
|---|---|---|---|
| **N1.1** *(third attempt, only after N2 exit)* | R66's GDP: `AU_Y_GAP` = VA-weighted sector-gap sum, `AU_Q_L = AU_YSTAR_L + AU_Y_GAP`, the LR GDP wall and `gdp_pct` on `AU_Q_L`; `apply_N1_1.py` kept. Scored on the rules registered at L104A (GDP-object swap, nominal-arm exposure). | population +1 % → GDP +0.92 / +0.91 / +1.00 (R0/HY/MCE, L104A) or better; the 8 L104A failures absent because N2 owns them | any of the 8 reappears; D3 (`eps_wdr` MCE unemployment at the window edge — re-read with the R50 lobe rule) |
| **N1.7** | Capital overbuild on the supply arms: `AU_KB_NM` +1.05 … +1.12 against +1.00 (the corporate-tax gap lowers the user cost). Port production's treatment of the tax gap as a *gap* (zero in the long run); measure which read moves it. | `AU_K`, `AU_KB_NM`, `K_over_YSTAR` inside ±0.05 on `eps_pop_bar`/`eps_part_bar`/`eps_hours_bar`/`eps_eff_bar` | D3 on the investment cells |
| **N1.8** | The hours gap parked at −0.19 pp on every supply arm (`AU_H_GAP` error-corrects to `AU_H_STAR_GAP`; something reads the level). | `AU_H_GAP`, `AU_Y_GAP`, `AU_YHAT_NM_DEM` inside ±0.05 pp on the LR1/LR2 arms | D3 on the employment cells |
| **N1.9** | Consumption's level target nets mining income and government spending (`AU_HH_COR` +0.85 … +0.89): re-derive the target homogeneous of degree one in permanent income (charter §7.1), source cited. | `AU_HH_COR` inside ±0.05; `eps_c`/`eps_i` consumption cells not degraded | D3; the consumption D2 cell moving further outside |
| **N1.6** | The unconditional baseline (pure model, `res_decay 0.95`): `AU_U_GAP` read −0.05 … −0.08 pp *falling* after N1.0b(A) (§1.-466). Measure at T = 200 with W0.1's instrument in all three regimes; if inside ±0.05 and settled, RULED closed; else the adding-up (§1.-220), never `theta_dem > 0` (R60 stands, v7). | `AU_Y_GAP`, `AU_U_GAP`, `AU_H_GAP`, `AU_S_GAP` inside tolerance on the no-shock path, all regimes | any proposal of `theta_dem > 0` |

**Phase N1r exit:** LR1 and LR2 PASS at ±0.05 in all three regimes at T = 200, settled; D2′/D3 not degraded.

### Phase N3 — LR4: monetary superneutrality

| row | object | acceptance | kill |
|---|---|---|---|
| **N3.1** | The Fisher intercept, ECB-BASE eq.(48): `AU_IBAR = (au_iss_dom − au_pi_ss) + AU_PIBAR`, so a permanent target change moves the nominal anchor one-for-one; the R0 `AU_PV_I` literal reads `AU_IBAR`, so R0 is reached. Pre-register every arm that moves `AU_PIBAR`. | `AU_I_AU` +1.00 pp ann. and the real policy rate 0 on the LR4 arm in all three regimes; D4 anticipation holds | E2/E3; D3 on the nominal cells; `nom` walls (`pi_au < 0.15`, `pi_w < 0.50`) |
| **N3.2** *(principal-visible)* | **What LR4 requires.** With `au_omega_pibar = 0.30` the arm moves `AU_PIBAR` by +0.816, not +1 (N0's disclosed arm-delivery limit). Either the wall's required value is the realised `AU_PIBAR` change (inflation = its own anchor in the long run), or the arm holds `ω = 0` while it runs. Argued from ECB-BASE's anchoring, recorded before N3.1's battery. | `cpi_infl`, `AU_PI_AU` equal to the pinned anchor change within ±0.05 pp, settled, all regimes | a definition chosen after the number is known |

**Phase N3 exit:** LR4 PASS; D2′/D3, E2/E3, D4 hold.

### Phase F — the feature port (every row scored on D0 first)

Re-read `coverage_inventory.csv` as **features**: 61 production equations are ABSENT; group them and give each feature one row with an
owner, a form and a status. Absence needs DATA-BLOCKED or OUT-OF-CHARTER (a principal ruling), never "expensive".

| row | feature (production names) | form | note |
|---|---|---|---|
| **F.1** | Check C re-based to features: `coverage_inventory.csv` gains `feature`, `ground` columns; ratchet becomes `ABSENT-live features with no ground = 0` | instrument | first; it is the exit test of the phase |
| **F.2** | external block reporting: `tb_gap`, `ca_gap`, `nfa_gdp`, `gni_gap`, `inc_out_gap`, `tbn_gdp` | delivered by N2.1; ledger closes them | verify each has a reader or is declared report-only |
| **F.3** | energy / non-energy import volumes: `ln_m_e_level`, `ln_m_e_eq`, `m_e_gap`, `dln_m_e` | FR-BDF eqs 88–91; the twin already carries the energy import *deflator* `AU_PI_M_E` | data exists (production builds it) |
| **F.4** | the per-industry template: sector employment leaves `ln_N_m`, `ln_N_nmk`, `ln_N_ag`; sector output levels `ln_Q_m`, `ln_Q_ag`, `ln_QN_dw`, `ln_Q_dw`; one CES per market industry with **trend labour supply and actual capital** (charter §6) | the largest row; split by industry, one battery each | mining's time-to-build, non-market's public-capital trend and dwellings' accumulator are kept where production keeps them |
| **F.5** | the nominal P×Q overlay and the 15 nominal shares; non-farm measures; `pi_au_trim` | reporting layer for the RDP tables and forecast mode | candidate OUT-OF-CHARTER if the principal rules it — filed for ruling, not assumed |
| **F.6** | rate levels `i_LB_firms`, `i_BBB` from the spread gaps the twin already carries (`AU_S_LB_GAP`, `AU_S_BBB_GAP`) | one identity each | small |
| **F.7** | `pv_r_lh_gap`, `dln_c_star_bar`, `dln_ih_star_bar` (the real-rate Euler channel) | **OUT-OF-CHARTER by bounding device B** (`alpha_c_r = 0`, CLAUDE.md load-bearing) | ledgered with the ground; no build |
| **F.8** | `dln_x_res` / `dln_x_nonres` export split; `ln_wdr` (varexo in the twin) | verify the twin's `AU_X_O` resource/non-resource legs cover them; else one row | probably closes by adjudication |

**Phase F exit:** F.1's ratchet at zero; every F row landed or grounded; D0 still PASS in all three regimes.

### Phase E — estimation and the ballpark

| row | object | acceptance |
|---|---|---|
| **E.1** *(principal-visible)* | Speeds and short-run dynamics re-estimated block by block on the final structure (`pac.estimate.nls`), companions re-minted after. ⚠ Row 12.4 left estimation **RULED at production's speeds** (R-CUT-1/2/3); charter §11.7 says re-estimate. This row asks the principal to lift R-CUT for the dd-form model before any block runs; one block per row; AU rejections disclosed, never imposed against a significant estimate. | each block's D0 unchanged or improved; D2′/D3 hold |
| **E.2** | Class bands for the LR arms' *transitions* (`eps_part_bar`, `eps_hours_bar`, `eps_eff_bar`, permanent `eps_pibar_au`), transcribed with `[vec]/[read]/[stated]` provenance into `D_cross_model_irf_comparison.md` and `class_bands.txt` v3; `NA` where the class publishes nothing | bands present with provenance; `check_three_regime.py` reads them |
| **E.3** | The ballpark disclosure: the full D2/D3 table in all three regimes, every OUTSIDE cell's cause (twin-own only — the INHERITED split is moot once production is not the benchmark), the R41 magnitude ratchet printed; the HY monetary GDP trough outside its band (−0.74 vs −0.68 … −0.15) and consumption outside in all regimes disclosed with their mechanism | D2′ and D3 PASS; every guard PASS or by-design |

**Phase E exit:** D0 PASS; D2′/D3 PASS in all three regimes; OUTSIDE causes disclosed; guard sweep PASS or by-design.

### Phase D — declaration and cutover

| row | object |
|---|---|
| **D.1** | `PRODUCTION_READY_DECLARATION_v3.md` written from the exit battery's token: the six D-lines per regime, the D0 table at T = 200 with Q100 beside Q200, the feature ledger closed, the OUTSIDE disclosures. RDP §11 twin table regenerated (`make_twin_regime_table.py`, Checks TT/U/I/P PASS). Check W re-frozen with the citation. |
| **D.2** | The cutover ruling (charter §11.6) recorded; `dynare/au_pac.mod` banner-marked as the read-only feature reference; `export_model_object` / `model_facts.py` pointed at the dd-form model (or its twin exporter promoted); forecast mode (row 12.2) verified on it; register §3's standing battery rewritten for the dd-form model; memory updated. |

---

## 4. Standing rules for every row (prompt §9 applies verbatim; these are the additions)

- **The machine rule (FB.6), as amended by R71.** No **full** battery launches while the machine is swapping: check
  `sysctl vm.swapusage` and free pages first. A **mini battery** is exempt — measured at 3 m 08 s for three regimes while
  swapping (§1.-470). No solver-performance row opens before W0.2(b)'s unswapped denominator exists.
- **Check on the mini battery, land on the full one.** `zsh dd_twin/run_mini.sh <label>` on every iteration; a row that is about
  to LAND, or that owes a re-pin, runs `zsh dd_twin/run_step_fast.sh <TAG>` first. A claim about anything a mini run does not
  measure (the other 10 arms, D1–D5) is **`[unverified]` until the full battery runs** — never inferred from a mini pass.
- **One MATLAB at a time. Tags continue from `L106A`.** Delete the tokens a battery will write before launching it. Wait on
  `dd_twin/<TAG>.done`, never on a sleep.
- **Horizon.** T = 200 is the only scoreable horizon. `LR_T` set to anything else is diagnosis and the report says so.
- **Pre-register the reach.** A row that adds a READ of a variable lists every arm that moves it and predicts the sign on each
  (row 12.7's lesson). N2.1 reaches everything; say so.
- **Snapshots and apply scripts.** `research/model_build/dd_twin_port/lean/snap_<row>/` first; `apply_<row>.py --root <path>` with every anchor asserted
  once; smoke on a scratch clone; verify the change reached `dd_twin/model/consumption_joint*.mod`.
- **Records per row.** `research/model_build/dd_twin_port/lean/ROW_<id>.md` (prediction before, adjudication after); one register entry (next number after
  §1.-468); the ledger row with tag and §; SYNTHESIS Addendum A6 names any new id; evidence under
  `research/model_build/programmes/dd_form_production_2026-09-16/ROW_<id>_<TAG>/`.
- **After a landing, pay the re-pins:** `check_lr_neutrality.py --repin` (hand, cited), `check_three_regime.py --repin`,
  `repin_check_u.py --apply`, `make_twin_regime_table.py` + `check_twin_regime_table.py`, `freeze_parity_record.py --refreeze
  --register=…`, then the sweep.
- **Stop rule.** One build plus one adjudicated fix per row, then REVERT from the snapshot (verify bytes) and disclose the
  measured cause. Net-positive does not excuse a ratchet loss.
- **`dynare/` is read-only**, except for a REGIME=0 compile a probe restores. **Nothing is committed** unless the principal asks.

---

## 5. Roles and how a session runs a row (the tiered ladder, `WORKFLOW_dd_twin_ECB_LADDER_TIERED.md` §3, unchanged)

1. **Orchestrator** (this file's V0, §1) picks the next OPEN row in §3 order, confirms its dependencies are LANDED/RULED, and briefs
   the analyst with the `file:line` excerpts the row names.
2. **Analyst (Opus)** writes `ROW_<id>.md`: the object read leg by leg, the algebra with visible bridges, the reach list, the
   predictions with bands, the controls, the kill clauses — nothing built.
3. **Verifier (Fable), read (a):** prereg + `git diff` before any battery. STOP ⇒ fix first.
4. **Coder (Sonnet)** builds `apply_<row>.py`, snapshots, smokes on a clone, runs the pilot; the orchestrator launches the
   battery.
5. **Coder DIGEST** (numbers only) → **Analyst ADJUDICATION** (prediction vs measured, clause by clause, one verdict) →
   **Verifier read (b)** → orchestrator decides LAND / REVERT.
6. **Coder DOCS**: pins, register entry, ledger row, addendum, memory line. Sweep PASS or by-design. Tree left dirty.

A row that needs a **principal ruling** (marked *principal-visible* above: N2.1b, N3.2, E.1, F.5's ground, and W0.2's hardware
stop) proceeds under a PROVISIONAL ruling recorded in the register (`feedback_autonomous_ladder_provisional_rulings`) and flags it
in the session report; it does not pause.

---

## 6. What this workflow does not decide

- Whether 8 GB is enough. W0.2 measures it; if the T = 200 forward setup cannot complete unswapped, the report says "hardware" and
  nothing else is attempted on the exact tier.
- Whether LR3 walls stocks or flow integrals (N2.1b), what LR4's required value is (N3.2), whether R-CUT is lifted (E.1), and whether
  the nominal overlay is in charter (F.5). Each is argued from the ECB-MC / FR-BDF convention and recorded provisionally.
- Any re-estimation implied by R69's blast radius (§1.-464's last sentence stands until E.1).

---

## 7. Records this workflow writes at adoption (2026-09-19)

- register **§1.-468** — R70 and this workflow; `STANDING_CLAUSES.md` **v9**; ledger rows W0.1, W0.2, N2.1b, N2.2a, N2.2b, N2.3,
  N1.7, N1.8, N1.9, N3.1, N3.2, F.1–F.8, E.1–E.3, D.1–D.2 (OPEN) with SYNTHESIS Addendum A6 naming the new ids; `DRIVER.md`
  banner-marked as superseded for phases and exits; one memory file.
- No code, pin or model changed. W0.1 is the first row a session runs.


---

## 8. AMENDMENT 2026-09-21 — the tiered cadence and the stage order (R73–R75, register §1.-495)

Supersedes §3's cadence paragraph and its "25–35 landing batteries". The rows of §3 keep their ids; this section orders them.

| tier | what | cost | when |
|---|---|---|---|
| 0 | R0 diagnostic (`r0_supply_diag`), one arm | 22 s | every idea |
| 1 | mini (`run_mini.sh`, `MINI_ARMS=` what the row needs) | ~6 min | every build |
| 2 | LR probe alone, all arms, three regimes (row W0.4) | ~15–20 min, to be measured | end of each stage — the real D0 count |
| 3 | class table alone | ~35–60 min, to be measured | when short-run dynamics are touched |
| 4 | `run_step_fast.sh` | overnight | **phase exits only** — about four to declaration |

| stage | content | exit |
|---|---|---|
| **A** measure | N2.4: the seven temporary-shock arms in R0, then one Tier 2; every open row sorted by cause (artefact gone / slow forward mode / genuine / CONVERGING under R75) | the table |
| **B** speed | ✅ ANSWERED 2026-09-21 (§1.-505): [superseded] "why forward solves are ~4× slower on the closed baseline" -- they are NOT; the machine was ASLEEP (idle-sleep timer 1 min, 35 sleep events during L111A; solver time 24 min vs 9). Every runner now holds `caffeinate`. | re-time Tier 4 awake at exit #1 |
| **C** LR3 by family | one cause per row, R0 first | Tier 2 |
| **D** forward convergence | N2.2g (if its mini holds), N1.14, W0.5 | Tier 2 |
| **E** the two goals | N3.4, the u-gap hump, the three parked level normalisations | **Tier 4 #1** — lands everything since N1.6d, pays the re-pins |
| **F** features | Phase F, adjudication pass first | **Tier 4 #2** |
| **G** estimation | Phase E, block by block, companions re-minted | **Tier 4 #3** |
| **H** declaration | Phase D | **Tier 4 #4**, the exit token |
