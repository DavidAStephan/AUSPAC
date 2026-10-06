# DIGEST — ladder row 4a-B3 (AU_PV_U, the full pv_u_gap literal) — battery of record L37C

L37A/L37B ABORTED on the stage's own C-EQ/C-EQ2 walls (see PREREG_4A_B3_PV_U_GAP.md amendment notes);
`dd_twin/L37C.done` is the record. No ABORTED/UNREGENERATED in `dd_twin/L37C.done` or `dd_twin/L37C_*.log`.

## (1) Token diff, L36A.done → L37C.done
- `dd_twin/parity/monetary_irf_report.txt`: TIER-3 comparators outside band 7/7 → 6/7
- `dd_twin/probes/rb3a_probe_report.txt`: "PASS through K6" → "KILL at K0 — option (b) becomes the recorded permanent stance (DECISION_RULE §4)"
- `dd_twin/parity/shock_battery_report.txt`: TIER-1 STRUCTURAL MISS 15→13 legs; TIER-3 outside 88→90 of 92
- compile triple: `endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63` → `endo 373 (aux 66) | exo 122 | param 738 | mod_sha1 737d70bf9331` (endo +1 = AU_PV_U; param unchanged at 738, not 739 as guessed)
- terminal-condition fixed point: 2.328e-10 → 1.455e-11 (both ok=true)
- Check T: PASS → **FAIL**; Check Z: FAIL(43) → **FAIL(44)**; Check U: PASS → **FAIL**
- Check O: `PASS -- 40/73 rows LANDED/RULED, 15 OPEN, 11 BLOCKED` → `PASS -- 44/76 rows LANDED/RULED, 12 OPEN, 12 BLOCKED`
- Check Q: `PASS (0 hard-stale, 19 drift-only, 0 not-in-leg-set)` → **`FAIL (15 hard-stale, 20 drift-only, 0 not-in-leg-set)`**
- PILOT GATE: ALL PASS (unchanged, `dd_twin/L37C.done:14`); BGP COHERENCE PROBE: WALLS PASS economy 0.013/sector 0.022/transition 0.020 %/q (`:15`, unchanged); PF PHASE-0 PASS / PF PHASE-2 PASS (`:22-23`, unchanged)

### Check T FAIL (`python3 dd_twin/aux/check_twin_claims.py`)
10 candidates with no verdict in `twin_claims_pin.txt`, all pre-existing dwelling/wages/imports scope drift, none from this build: `wages.mod:214` AU_DPCOM, `wages.mod:214` AU_QM_GAP, and 8 rows at `probes/mce_xcheck_dwelling_native.mod:48/124/441(×3)/503(×2)`.

### Check U FAIL (`python3 dd_twin/aux/check_twin_irf.py`)
S1 STALE (16 rows, all pre-existing README/RDP prose vs the regenerated numbers, none naming AU_PV_U):
`README 6.2 business inv peak` quoted -1.9874 vs live -2.1422; `README 6.2 GDP peak` -0.3629 vs -0.4252; `README parity-1 business inv %` 167.62 vs 142.29; RDP `twin endo count` 372 vs live 373; `twin declared count` 306 vs 307; `parity T1 pass` 77 vs 79(live, doc says 79 not new)/`T1 miss` 15 vs 13; `T3 outside` 88 vs 90; `twin pop multiplier` 0.81 vs 0.797942; `coherence economy-wide` 0.0005 vs 0.0003; `sector VA` 0.007 vs 0.0079; `transition` 0.007 vs 0.0058; `S11 T1 pass` 77 vs 79; `S11 T3 outside` 88 vs 90; `twin class outside` 23 vs 24; `twin RBA yy` -0.126 vs -0.5143.

### Check Q FAIL — 15 hard-stale (`python3 dd_twin/aux/check_pin_freshness.py`)
eps_c/business_investment_pct, eps_wdr/business_investment_pct, eps_g/policy_rate_ann_pp, eps_i/imports_pct, eps_tot_perm/policy_rate_ann_pp, eps_c/govt_investment_pct, eps_s/govt_investment_pct, eps_wdr/govt_investment_pct, eps_i/govt_investment_pct, eps_g/govt_investment_pct, eps_tot_perm/govt_investment_pct, eps_i/cpi_inflation_yy_pp, eps_g/cpi_inflation_yy_pp, eps_s/business_investment_pct, eps_wdr/dwelling_investment_pct. 20 DRIFT rows (magnitude only, quarter matches). 0 not-in-leg-set.

## (2) wages_block_report.txt ROW 4a-B3 (`dd_twin/blocks/wages_block_report.txt:63-131`)
14-coefficient table (`:74-87`), Σ|coef| written 99.999876 % (piQ dropped, 0.000124 %). sd(AU_PV_U)=0.000739, sd(AU_U_GAP)=1.0392, sd(AU_YHAT_NM)=0.011992 (`:95`).
C1 launch 1993Q2 PASS; C2 whole-series law sweep PASS; C3 sd-in-band true; C5 scratch recompute max|diff|=4.527e-13 PASS; **C5b** 13-row table, `max|diff| = 0.000e+00` (wall 1e-12) (`:106-120`); C7 piQ ABSENT true, 5 bridges `[1 1 1 1 1]` true (`:121-122`); **C-EQ** pre-compile |d|=2.530e-15 PASS (wall 1e-14) (`:124`); **C-EQ2** post-compile |d|=2.530e-15 true (`:125`); C8 retirement complete (checked by apply_4a_b3.py) (`:126-129`).
F2 disclosure (`:89-94`): 4 of 12 non-b_u_gap terms (AU_G_GAP, AU_QM_GAP, AU_YHAT_US, AU_DPCOM) have sd=0 on every probed shock; movable mass 94.975 %, not the static 97.110 %.

## (3) P4 — dv(pi_w), from `dd_twin/probes/p4b3_pv_u_gap_report.txt` (O column, PE-wage-impact; run stamp 2026-09-06 06:26:44)
Q1 on all five shocks: `O -0.000000e+00`, `PE-wage-impact -0.000000 pp/q` exactly (`:59,108,156,204,252`) — C-Q1 satisfied.
Peaks (O / PE-wage-impact / R(O/C)):
- eps_i Q3: O=-8.416171e-04, impact -0.084162 pp/q, R=+80.6870 (`:67`) — prereg predicted -0.0842 ✓
- eps_g Q3: O=+8.978207e-05, impact +0.008978 pp/q, R=+7.5404 (`:116`) — predicted +0.0090 ✓
- eps_pibar_au Q7: O=+7.957564e-05, impact +0.007958 pp/q, R=+0.9253 (`:164`) — predicted +0.0080 ✓
- eps_tot_perm Q2: O=+5.178645e-05, impact +0.005179 pp/q, R=-147.1275 (`:212`) — predicted +0.0052 ✓
- eps_ustar Q4: O=+4.064187e-04, impact +0.040642 pp/q, R=-0.6046 (`:253`) — predicted +0.0406 ✓
(This probe report predates the L37C compile timestamp; the port's C-EQ/C-EQ2 equality confirms the aggregate host term is bit-identical to the retired substitute, so the O-column dynamics carry through unchanged post-build.)

## (4) diff_legs.py vs equivalence_legs_BEFORE_4a_B3.csv
145 legs before/after; **132 changed, 1 SIGN FLIP** (`python3 dd_twin/aux/diff_legs.py research/model_build/dd_twin_port/ecb_ladder_2026-09-02/equivalence_legs_BEFORE_4a_B3.csv`).

**⛔ SIGN FLIP (clause 3's object):** `eps_wdr/dwelling_investment_pct` +0.023482 @Q5 → -0.026470 @Q25, `DEFECT → ATTRIBUTED(unported:housing) [housing]`.
Certified: -0.016903 @Q53 (`research/comparators/standard_shocks_2026-08-19/csv/eps_wdr.csv`, regime 0, argmax quarter 53, column `dwelling_investment_pct`; matches `equivalence_legs.csv` cert/cert_q both csvs).
Side by side — cert -0.016903 @Q53 | twin BEFORE +0.023482 @Q5 | twin AFTER -0.026470 @Q25.
`biphasic_legs.csv` row (`eps_wdr,dwelling_investment_pct`): BEFORE `t1b_sign_ok=1`, `twin_lobe_ratio=0.894794` (T1:LOBE-ORDER, biphasic FRAGILE ⭑ CROSS-CANDIDATE); AFTER `t1b_sign_ok=1`, `twin_lobe_ratio=0.901865` (biphasic FRAGILE, T1 label empty). `t1b_sign_ok` did NOT flip (1→1) — only the raw `reported` argmax value flipped, because the twin's biphasic hump/tail structure crossed the argmax between the two lobes (hump +0.023870@Q5 / tail -0.026470@Q25 both present in both runs; only which lobe reports larger |.| changed).

INSIDE count: 18 → 22 (before-csv, `checkZ_BEFORE_4a_B3.txt:7`; after-csv `check_equivalence.py` S5). **Entrants (4, 0 leavers):** eps_g/business_investment_pct, eps_i/dwelling_investment_pct, eps_s/govt_consumption_pct, eps_s/govt_investment_pct.
TOTALGAP: `checkZ_BEFORE_4a_B3.txt:6` DEFECT 43 + UNPORTED 64 = **107** (pin 107) → live `check_equivalence.py` DEFECT 41 + UNPORTED 62 = **103** (pin 107). Check Z finding count 43 → 44 (S7 gained one new unpinned knife-edge leg, `eps_c/cpi_inflation_yy_pp` ratio 0.966).

## (5) FX walls
**R0** (`dd_twin/parity/monetary_irf_report.txt`): WALL P15 fx_ok TRUE (`:92-99`, all 5 R10-P predicates: window-form + twin_s_peak<0 + positives confined to Q1 + strict Q1-12≤0 true + pos-quarters-in-Q1..12=[]). FX_Q1_POS_PIN: **HOLDS** — irf_s(1)=-4.124619e-02 within pinned -4.124619e-02 ± tol 2.000e-09 (`:102`). FX_PHASE_PIN: **HOLDS** — fxp_ratio=0.000000 within pin 0.000000 ± tol 2.000e-02; hump=-0.009237 %@Q60, trough=-0.128104 %@Q7 (`:105-111`).
**PF** (`dd_twin/parity/pf_monetary_irf_report.txt`): fx_ok TRUE (same 5 predicates, `:60-66`). FX_Q1_POS_PIN: **RE-PIN candidate** — fx(1)=-4.151208e-02 < pinned -4.125805e-02 (shrunk, not rewritten, `:69`). FX_PHASE_PIN: **HOLDS** (gates on full T=200) — fxp_ratio=0.014258 within pin 0.000000 ± tol 0.02; hump=+0.001854 %@Q118, trough=-0.130055 %@Q8; the printed-only W=1:60 ratio is 0.000000 (`:72-79`) — a hump now exists on the PF path beyond Q60 that did not gate.

## (6) eps_i parity legs (before → after, `diff_legs.py` / `equivalence_legs.csv`)
consumption_pct -1.313086@Q18 → -1.427270@Q15; business_investment_pct -3.615289@Q10 → -3.068874@Q9; dwelling_investment_pct -0.819565@Q6 → -0.901643@Q6 (ATTRIBUTED→INSIDE, entrant); cpi_inflation_yy_pp -0.125996@Q15 → -0.514272@Q13 (DEFECT); real_exchange_rate_pct -0.126850@Q8 → -0.128104@Q7; unemployment_gap_pp +0.158484@Q7 → +0.172315@Q8; policy/10y term structure unaffected (+0.4854 pp ann, `monetary_irf_report.txt:153,233`, driven by AU_I_GAP not wages); gdp_pct -0.779507@Q14 → -0.744539@Q14.

## (7) git status --short (this stage's files only)
```
 M dd_twin/blocks/wages.m
 M dd_twin/blocks/wages.mod
 M dd_twin/blocks/wages_block_report.txt
 M dd_twin/parity/biphasic_legs.csv
 M dd_twin/parity/equivalence_legs.csv
 M dd_twin/simulation/estimation/wages/{endogenous,exogenous,model,parameter-values,parameters}.inc
?? dd_twin/L37A.done / L37B.done / L37C.done
?? research/model_build/dd_twin_port/ecb_ladder_2026-09-02/{biphasic_legs_BEFORE_4a_B3.csv,checkZ_BEFORE_4a_B3.txt,equivalence_legs_BEFORE_4a_B3.csv,snapshot_pre_4a_B3/}
```
No scratch directories from this stage (`m1_scratch`, `m4_scratch_build.sh` are pre-existing, unrelated).
