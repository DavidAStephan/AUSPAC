<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-06 (python3 dynare/aux/model_facts.py --stamp) -->
<!-- twin state CURRENTLY ON DISK (measured at BUILD time, 2026-09-06): mod_sha1 737d70bf9331ce2db74b1ced8e85d0b3292debca | endo 373 (orig 307, aux 66) | exo 122 | param 738, generated 2026-09-06T11:47:25 (dd_twin/aux/twin_model_object.json:2-16). This is battery L37C's (row 4a-B3 LIVE) in-flight regeneration -- its LAND/REVERT is UNDER ADJUDICATION as this prereg is filed, and is NOT asserted as a stable BEFORE. `git status --porcelain` shows a dirty tree (equivalence_pin.txt, twin_model_object.json, and ~15 *_block_report.txt/mint files under dd_twin/blocks/) from that concurrent battery -- untouched by this build, disclosed here rather than snapshotted (M5 changes no shipped model file; there is no snapshot_pre_M5/ to take, per §0 I below). -->
<!-- BUILD-TIME CORRECTION (repeated from the STAGE SPEC's own header because it governs every probe this prereg licenses): each arm PRINTS its compiled equations (C-M7) and the shipped hash (C-M8) and NAMES the state it measured; NONE of the three MATLAB probe files below is permitted to assume LAND or REVERT of row 4a-B3. ARM S's C-M1 target is RE-READ from the CURRENT dd_twin/parity/equivalence_legs.csv at run time (measured today: eps_ustar/cpi_inflation_qtr_pp = -0.0854235665070924 @Q5, eps_pop_bar/cpi_inflation_qtr_pp = -0.0805694532069801 @Q5 -- BOTH THE VALUE AND THE QUARTER have moved from the STAGE SPEC's quoted -0.095905/-0.090738 @Q6, confirming the drift the spec's own header warned of). ARM S was ALSO found, at build time, to carry NO au_s_rlong leg and to read AU_S_GAP's UIP term directly off AU_I10Y_GAP (not AU_PV_I_UIP) -- the pre-3.1/3.2/3.3 form, matching the STAGE SPEC's own §0 D account of a SHIPPED tree that predates row 3.3's rlong port. ARM L/CF are unaffected: they are built from the FIXED snapshot_pre_3_1_3_2_3_3 + the two apply_3_1_3_2_joint.py/apply_3_3_rlong.py scripts (m4_scratch_build.sh), a reproducible historical state, not this week's moving shipped tree. -->
<!-- P4b (§2), REFRESHED from today's LIVE dd_twin/parity/biphasic_legs.csv rather than the STAGE SPEC's own (now stale) quoted values -- see the REFRESHED P4b block below. -->

# PREREG — ledger row **M5**, a PARKED-PHASE MEASUREMENT (no shipped model change). Tag **M5A**.

Sections §0-§4 below are the STAGE SPEC's own §0-§4, pasted per this build's own governing
convention ("the prereg §0-§4 from the spec ... clause 3 pasted VERBATIM from the spec"). Source:
`research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_M5_TWIN_CPI_PERMANENT.md`. Nothing in §0-§3's prose
was edited to fix the drift the BUILD-TIME CORRECTION above names — the spec's own text is the
record of what was PREDICTED before the data; where a quoted number has since moved (ARM S's
C-M1 target; P4b's biphasic ratios) the coder's probes RE-READ the live value at run time rather
than trusting the literal in this document, and that re-read is itself a control (C-M1, C-M0).

**Deliverable:** why the twin's CPI FALLS ~0.10–0.12 %/q over Q6–Q8 on a PERMANENT supply shock
where production's rises +0.0011, and which of four named mechanisms owns it — measured on BOTH
the shipped twin and the L35B scratch, plus ONE counterfactual arm that adds production's absent
CPI-level ECM leg and re-measures the RER legs. I edit nothing, run nothing, rule nothing.

## §0 THE OBJECT

**A. The two shocks are M4's, unchanged.** `eps_ustar` = NAIRU −1pp (`make_shock_csvs.m:62,104`;
twin `shock_defs.m:34-36` ARM A, PRIMARY); `eps_pop_bar` = population +1 % (`:64,106`; twin ARM B
`shock_defs.m:43-45`, PRIMARY). **ARM A of `eps_pop_bar` has a base expected EXACTLY ZERO by
design and is silently skipped by the normaliser** — M4's T1 fix (`& [S.primary]`) is MANDATORY
here and is control C-M0.

**B. The two CPI objects are DIFFERENT, and conflating them is this stage's first trap.**
- **Certified leg** `cpi_inflation_qtr_pp` = production's **pi_au**, HEADLINE
  (`make_shock_csvs.m:22`) [stated]. The twin's scored counterpart is `AU_PQ` with kind `'inf'`
  (`cutover_package.m:100`), i.e. `100*diff(log(AU_PQ))`, which since row 2.2 **equals `AU_PI_AU`**
  (`prices.mod:1101-1103`, `diff(log(AU_PQ)) = AU_PI_AU/100`) [stated].
- **The rlong bracket input** is `(AU_PI_C − au_pi_ss)`, **CORE** (`AU_RLONG_DIFF`, twin report
  T:27), against production's `pi_c` (`au_pac.mod:3063`), core [stated]. M5 measures **both
  objects on both sides**; a report that prints only one cannot be adjudicated.

**C. The wedge, on the certificate, before M5 runs.** Certified `cpi_inflation_qtr_pp` peaks
`+0.001065 @Q6` (`csv/eps_ustar.csv:7`) and `+0.001010 @Q6` (`csv/eps_pop_bar.csv:7`) [stated]. Twin:

| leg | cert @Q6 | twin SHIPPED | twin L35B | L35B − SHIPPED |
|---|---|---|---|---|
| `eps_ustar/cpi_inflation_qtr_pp` | +0.001065 | −0.095905 @Q6 | −0.116662 @Q6 | **−0.020757** |
| `eps_pop_bar/cpi_inflation_qtr_pp` | +0.001010 | −0.090738 @Q6 | −0.110952 @Q6 | **−0.020214** |

(`equivalence_legs_BEFORE_3_1_3_2_3_3.csv:60,76`; `L35B_reports/equivalence_legs_L35B.csv:60,76`)
[stated]. Both rows are `CERT-NEGLIGIBLE ESCALATED`. **⚠ BUILD-TIME NOTE: the SHIPPED column above
is the spec's own quoted number, now STALE — see the header correction; today's live value is
−0.0854235665070924 @Q5 / −0.0805694532069801 @Q5. ARM S's own probe re-reads it; this table is
left as the spec wrote it because the prose above is the pre-registered prediction, not a live
read.**

**D. WHY BOTH MODELS ARE MEASURED, decided by that arithmetic and not by preference.** The
SHIPPED tree already carries **82 %** of the L35B defect (0.095905/0.116662 = 0.822;
0.090738/0.110952 = 0.818) [stated arithmetic] — so the object is a PRICES-side defect that
predates row 3.3, and a prices row would be built and landed on the SHIPPED tree. The remaining
**18 %** is the FX→prices feedback that row 3.3's rlong leg opens (`AU_S_GAP → AU_PCM_AUD_L/AU_E_L
→ AU_P_M_NE_L/AU_PI_M → AU_PI_C`, and the small `AU_PV_U` loop of §0 G), and it is measurable
**only** on L35B. The RER legs M4 names can only be re-measured where the rlong leg exists. ⇒
**shipped arm = the defect's home; L35B arm = the transmission and the counterfactual.** Neither
alone answers M4 §5.

**E. Production's law and the leg the twin lacks.** `pi_c = rho_pc*pi_c(-1) +
(1-rho_pc)*((1-omega_pc)*(w_c_nm_core*(pQ_level_nm − pQ_level_nm(-1)) + w_c_nmk_core*pi_g) +
omega_pc*pi_m_ne) + b_ECM_pc*(p_C_star_level(-1) − p_C_level(-1)) + alpha_GST*tau_GST_gap + eps_pc`
(`au_pac.mod:3063`), with `p_C_star_level = (1-omega_pc)*pQ_level_nm + omega_pc*p_M_ne_level`
(`:2306`) and `p_C_level = p_C_level(-1) + (pi_c − pibar_au) + pi_ss_au` (`:2299`). Values, from
the `.mod` assignment sites: `rho_pc = 0.6609` (`:3952`), `b_ECM_pc = 0.0300` (`:3953`),
`omega_pc = 0.2162` (`:1376`), `w_c_nm_core = 0.8484` / `w_c_nmk_core = 0.1516` (`:1379-1380`),
`alpha_GST = 0.05` (`:4084`) [stated].
The twin's `AU_PI_C` (`prices.mod:1637-1643`) is that law **with the `b_ECM_pc` term ABSENT**,
disclosed at `prices.mod:1633-1636` and again at `:1057-1068` ("b_ECM_pc = 0.03 is NOT zero, so
this is a real debt"). Twin parameters are production's, read via `pprod` (`prices.m:69-74`):
`au_pc_rho 0.6609, au_pc_omega 0.2162, au_pc_w_nm 0.8484, au_pc_w_nmk 0.1516, au_pc_gst 0.05`
(compiled: `consumption_joint.mod:1480-1482`) [stated] — VERIFIED at build time still current
(read directly off `dd_twin/blocks/prices.mod` today, 2026-09-06).

**F. THE FOUR CANDIDATE MECHANISMS, each with its pre-data arithmetic. None is assumed; all four
are printed.**
1. **The absent CPI-level ECM (M4's own recommendation).** `b_ECM_pc = 0.03` on a level gap is a
   **half-life of ~23 quarters** (`ln0.5/ln(1−0.03)`) [stated arithmetic]. Both sides of the gap
   fall together on this shock (the star is `(1−ω)pQ_level_nm + ω p_M_ne_level`, and it is the VA
   deflator that is falling), so the Q8 gap is a small residue of an already-small cumulated fall.
   **Pre-data expectation: this leg is arithmetically UNABLE to own a Q6–Q8 trough of −0.10, and
   is a candidate only for the Q40 tail** (where the twin is still `−1.606e-02` and production is
   `+2.580e-05`). Stating this before the data is the point: M5 exists to test M4's
   recommendation, not to confirm it.
2. **The wage curve's `u_gap` leg — the largest pre-data candidate.** The twin's
   `unemployment_gap_pp` is a PINNED DEFECT on exactly these two shocks: `eps_ustar` twin
   **+1.0263 @Q1** vs cert +0.277844 @Q4; `eps_pop_bar` twin **+0.98986 @Q1** vs cert
   **−0.219617 @Q3 — OPPOSITE SIGN** (`equivalence_legs_L35B.csv:59,75`; both
   `ATTRIBUTED(unported:employment)`) [stated]. The live wage curve reads
   `− au_w_kappa*AU_PV_U/100` (`consumption_joint.mod:2429`) with `AU_PV_U` carrying
   `+0.063269927274*AU_U_GAP(-1)/100` (`:2438`) and `au_w_kappa = 289.8781` (`:1571`) ⇒ slope on
   `diff(log(AU_W))` = `−289.8781*0.063269927274/1e4 = −1.834e-03` per pp of `AU_U_GAP`, i.e.
   **−0.183 %/q of wage growth per +1 pp** [stated arithmetic]. Through `au_pq_ulc_sr = 0.3488` on
   `AU_PIW_GAP/100` (`prices.mod:991`, `consumption_joint.mod:1509`) that is `−0.064 %/q` of VA
   inflation, and through `AU_PI_C`'s own loading `(1−ρ)(1−ω)w_nm = 0.3391*0.7838*0.8484 = 0.2255`
   it is `−0.0144 %/q` on impact, `×1/(1−0.6609) = 2.949` ⇒ **≈ −0.042 %/q sustained, i.e. 40–56 %
   of the measured −0.075…−0.106** [inferred arithmetic; ignores the `AU_PQ_NM` PAC's own ECM/lag
   amplification, which is why it is a floor not a point estimate]. **⚠ BUILD-TIME NOTE:
   `consumption_joint.mod`'s CURRENT `AU_PV_U` block carries DIFFERENT coefficients from the ones
   quoted here** (read at build time: `-0.002509161331*AU_G_GAP(-1) -
   0.000009974103*(AU_S_GAP(-1)/100) + 0.000119938592*(AU_S_GAP_LAG(-1)/100) -
   0.016875699368*AU_YHAT_NM(-1) - ... + 0.001151323567*AU_I_GAP(-1) -
   0.000092105146*AU_PI_GAP(-1)` and more — no `AU_U_GAP` term is visible in the excerpt read) —
   this is EXACTLY the drift the header correction names; C-M7 prints whatever is actually
   compiled at run time and this paragraph's arithmetic is not re-derived from it.
3. **The `AU_PQ_NM` cost path's other legs** — `au_pq_ygap_sr = −0.001303602058319039` on
   `AU_YHAT_NM_DEM` (a **negative** loading, so a positive demand gap LOWERS VA prices),
   `au_pq_uck_sr = 0.001878` on `diff(AU_RKB_GAP)`, `au_pq_rer = theta_rer` on
   `AU_RER_PQ_GAP(-1)`, `au_ecm_pac_pq = 0.2577` on the target gap, `au_pq_pac_L1`, and
   `pac_expectation(pac_pq)` (`prices.mod:982-1018`) [stated].
4. **The §1.-268 price-block phase defect** — three faithful ports each made the CPI leg WORSE,
   and §1.-272 then measured that the leg was comparing CORE against HEADLINE. §0 B closes the
   object half of that; the PHASE half (twin trough at Q6, cert peak at Q6 but opposite sign) is
   not closed and M5 must report the phase, not only the level.

**G. WHICH MODEL STATE THE MEASUREMENT CITES — stated, because it moved this week.** `AU_PV_U` is
**already LIVE in the shipped joint model** at the object's own stamp
(`dd_twin/model/consumption_joint.mod:2429` reads `−au_w_kappa*AU_PV_U/100`; `:2437-2438` defines
it; `twin_model_object.json` stamp `6d584195df63…`) [stated, read 2026-09-06]. Row 4a-B3 is
nevertheless recorded IN-PROGRESS with a LIVE stage L37A owed (`WORKFLOW_STATUS.md:75`) [stated].
⇒ **M5 never cites "after 4a-B3" as a premise.** Each arm PRINTS its own compiled `AU_WAGE_PC`,
`AU_PV_U`, `AU_PRICE_PAC`, `AU_PI_C`, `AU_PI_AU` equations VERBATIM from the
`consumption_joint.mod` it compiled (control C-M7), and the report names the state it measured.
`AU_PV_U` also reads `AU_S_GAP(-1)/100` at `−0.000009974103` — a live FX→wage→prices→FX loop
whose loading is ~1e-7 per percent; M5 prints its contribution rather than assuming it negligible.
**⚠ ORCHESTRATOR CORRECTION (filed against this exact paragraph, see the STAGE SPEC's own header
comment): the analyst read `consumption_joint.mod` WHILE battery L37C was regenerating it; the
shipped stamp `6d584195df63…` is actually the PRIOR (L36A) model, which carries
`au_w_slack*AU_U_GAP(-1)`, not `AU_PV_U`. The rule this paragraph states is nonetheless exactly
the fix, and this build's probes implement it: PRINT, never assume.**

**H. Bases, units, END dates.** `AU_PI_C`, `AU_PI_AU`, `AU_PI_G`, `AU_PI_M`, `AU_TAU_GST_GAP`,
`AU_PIBAR` are **PERCENT (%/q)**; `diff(log(AU_PQ_NM))` is **FRACTION** and carries a VISIBLE
`*100` inside `AU_PI_C` (`prices.mod:1639`). `AU_P_C_L` is **LAUNCH-ZERO** with **no
error-correction reader in the twin** (`prices.mod:1228`, `prices.m:1634-1639`); `AU_P_QNM_L` is
**LAUNCH-ZERO** and trends at `pi_ss_au` (`prices.mod:1335-1347`); `AU_P_M_NE_L` is **NOT
launch-zero** — it is seeded so *its own* ECM disequilibrium is exactly zero at the launch date
(`prices.mod:1459-1471`, control C1-C3). `(AU_PI_C − au_pi_ss)` is a deviation from the
**CONSTANT** 0.625, not from `AU_PIBAR`. Data ends: `AU_PI_C` and `AU_PQ_NM` last finite
**2025Q4**; `AU_PIBAR` **2026Q1** (twin report T:12-18) [stated]. Every one of these is INSIDE the
OLS ranges of the blocks that estimated them; M5 adds no data regressor.

**I. WHAT M5 DOES NOT CHANGE.** Nothing under `dynare/`, and nothing under the REAL repo's
`dd_twin/` — the counterfactual arm exists only inside `$SCR`. Phase 3 stays PARKED. The R8 block
stays at **0 members** (§1.-323). No closed item is touched (`theta_cost=0`, `lambda_hyst=0`,
`kappa_nfa=0`, `beta_s_tot=0.0003`, `lambda_rw_lvl=0.055`, `theta_dem` LOCKED, `alpha_c_r=0`, the
+1 PV restriction, the insulated belief VAR, the m=1 MCE recursion, `ln_Leff_cyc`, the `s_bar`
base, the `pQ_level` SUBST). **`b_ECM_pc = 0.03` is a PRODUCTION value and is never re-estimated,
re-calibrated or tuned** — the counterfactual reads it through `pprod('b_ECM_pc')`. (No
`snapshot_pre_M5/` is taken by this build for exactly this reason: no shipped file changes, so
there is nothing to snapshot for a before/after real-repo comparison. The four new files this
build adds — two probe/runner pairs, `apply_m5_cf.py`, this prereg — are all either under
`dd_twin/probes/`, entirely new, or under `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/`, also new, so a
BEFORE/AFTER diff of them would be vacuous.)

## §1 THE PROBES

### PART (a) — production, `pi_c` and `pi_au`, two-view decomposition. RUN FIRST. `dynare/`
read-only, one compile.
NEW `dd_twin/probes/m5_prod_cpi_perm_probe.m` + runner, **copied from
`m4_prod_sgap_legs_probe.m`** (same `dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast`,
`assert_ss_resid`, `T=-(J0\Jm1)` / `R=-(J0\Jexo)`, `pval` off `M_.params`, `H=400`, the two `sc`
normalisations of A3 verbatim, targets read from `shock_index.csv`).
- **VIEW A (accounting).** At Q1,2,4,6,8,10,11,12,16,20,30,40,100,200: `pi_c`, `pi_au`, and each
  of `pi_c`'s six realised terms — AR, VA (`w_c_nm_core*(pQ_level_nm − pQ_level_nm(-1))`), `pi_g`,
  `pi_m_ne`, **ECM (`b_ECM_pc*(p_C_star_level(-1) − p_C_level(-1))`)**, GST. Sums to `pi_c` by
  construction (control C-M2).
- **VIEW B (closed-loop, per source).** `m3_propagate_filter(f, b0, b1, denom)` used as-is. LEVEL
  1 for `pi_c` is the AR form with the **ECM pull-back in the HOMOGENEOUS part**: the two-state
  operator `(pi_c, p_C_level)` with `pi_c = rho_pc*pi_c(-1) − b_ECM_pc*p_C_level(-1) + f`,
  `p_C_level = p_C_level(-1) + pi_c − pibar_au`; sources are VA, `pi_g`, `pi_m_ne`, GST,
  `p_C_star_level`, `pibar_au`, `eps_pc`. **This is the whole point of VIEW B: the absent leg is a
  STABILISER, not a forcing term, and only VIEW B shows that.** Disclose that `pibar_au` and
  `p_C_star_level` are themselves endogenous and are taken as given paths — an accounting
  attribution, marked `[accounting]` in the report. (Built as `m5_two_state_pc_filter.m`, the
  two-state generalisation of `m3_propagate_filter.m`'s single-state trick — see the BUILD REPORT.)
- Print `100*s_gap + s_bar` at the certified quarters as M4's A6 did, so M5's production run is
  checkable against M4's (`+0.037799 @Q10`, `+0.032891 @Q11`). **Do not re-use M4's defective
  "P5:" print** (`m4_prod_sgap_legs_report_M4A.txt:110,226`, garbled fprintf) — write the
  certificate line as one `fprintf` per number.

### PART (b) — the twin, THREE ARMS.
**ARM S (SHIPPED).** The real repo's `dd_twin`, compiled as it stands, **no edit**. NEW
`dd_twin/probes/m5_twin_cpi_perm_probe.m` + runner, copied from `m4_twin_sgap_legs_probe.m` (T1's
`& [S.primary]`, T2/T3/T4 re-pointed, `QS = [1 2 4 6 8 10 11 12 16 20 30 40 100 200]`, the
two-pass normaliser, `certVal` READ from `csv/<shock>.csv`, never typed).
**ARM L (L35B scratch).** `zsh research/model_build/dd_twin_port/ecb_ladder_2026-09-02/m4_scratch_build.sh <SCR>` verbatim,
then `run_pilot`, then the same probe. Same probe file, arm selected by an argument, so the two
arms cannot diverge by transcription.
**ARM CF (counterfactual, on a SECOND scratch built from ARM L's recipe — never ARM L's own
tree).** Runs in TWO passes, ARM CF0 then ARM CF1, and CF0 is the null control.

**The CF edit list. Every anchor must grep-count EXACTLY 1 in the scratch before any write; a
miss ⇒ STOP and report, never a widened anchor.**

| # | file (under `$SCR/dd_twin`) | anchor line, verbatim | new |
|---|---|---|---|
| E1 | `blocks/prices.mod` | `          + au_pc_gst*AU_TAU_GST_GAP` | same line, then a new line `          + au_pc_ecm*(AU_P_C_STAR_L(-1) - AU_P_C_L(-1))` |
| E2 | `blocks/prices.mod` | `  [name='AU_PI_C']` | insert ABOVE it the new block `  [name='AU_P_C_STAR_L']` / `  AU_P_C_STAR_L = (1 - au_pc_omega)*AU_P_QNM_L + au_pc_omega*AU_P_M_NE_L;` (au_pac.mod:2306 term for term; residual-free; every term PERCENT, no bridge, and that is a claim control C-M6 tests) |
| E3 | `blocks/prices.mod` | the varlist line `AU_PI_C` (declaration block, `:282`) | add `AU_P_C_STAR_L` on its own line beside it |
| E4 | `blocks/prices.m` | `    'au_pc_gst',    pprod('alpha_GST'));` | `    'au_pc_gst',    pprod('alpha_GST'), ...` + `    'au_pc_ecm',    pprod('b_ECM_pc'));` — READ, never typed |
| E5 | `blocks/prices.m` | `     'AU_PI_IH', 'AU_P_IH_L', 'AU_P_IH_STAR_L', 'AU_P_C_L', ...` | append `'AU_P_C_STAR_L', ` to the same list (RULE 15: the name goes in the cherrypick list in the SAME edit) |
| E6 | `blocks/prices.m` | `pic(1:i0ag) = Bq(i0ag);                 % a PERCENT rate with SS = pibar_au; seeding at 0 would` | add, after it, `pcstar` from its own law on `pqnml`/`pmnel` and the seed `pcl(i0ag) = pcstar(i0ag);` — **the gap is exactly ZERO at the launch date, not the level** (the `prices.mod:1466-1469` cure, control C-M5) |
| E7 | `blocks/prices.m` | `               + pval('au_pc_gst')*gst(t);` | add `+ pval('au_pc_ecm')*(pcstar(t-1) - pcl(t-1))` AND advance `pcl(t) = pcl(t-1) + (pic(t) - Bq(t)) + port_pib.au_piss_au;` inside the SAME loop — the history is a JOINT recursion because `pic` now reads `pcl(-1)` and `pcl` reads `pic` |
| E8 | `blocks/prices.m` | `pcl  = nan(size(Bq)); pcl(i0pc) = 0;` | delete the now-duplicate construction; keep the existing `chk_pc` law-assert at `:1647-1651` as the check that E7's recursion is right |

**⚠ BUILD-TIME ADDENDUM (EX1/EX2), NOT in the spec's own table above, DISCLOSED because the model
does not compile without it:** `au_pc_ecm` is a NEW parameter (E1/E4 both read/assign it) but
E1-E8 never DECLARE it in `prices.mod`'s `parameters` block or give it a placeholder VALUE.
`apply_m5_cf.py` adds EX1 (declaration, beside its four `port_pc` siblings) and EX2 (placeholder
`0.0300` = production's `b_ECM_pc`, PORT, overwritten at runtime by `prices.m`'s existing PQ1-E
`set_param_value` loop) — see the BUILD REPORT for the exact anchors and provenance comment.

**CF rules this edit obeys, each stated because each has bitten before.** The new equation's LHS
is a **bare variable** (§8.7). The additive term is `<one parameter>*<one variable>` — the gap is
written inline in an ORDINARY equation, not a PAC host, so no fold is needed and `AU_PI_C` is not
a `dyn_ols` equation (no substring rule applies); nonetheless the coder greps `au_pc_ecm` **both
ways** against `pnames()` (Check D idiom, `prices.m:1576-1583`) and reports the result —
`au_pmne_ecm`, `au_en_ecm`, `au_food_ecm`, `au_ecm_pac_pq` are the near names and none collides
(VERIFIED at build time by a static two-way substring check over the anchors' own text — see the
BUILD REPORT; the LIVE `pnames()` check, off the compiled `M_.param_names`, runs when the scratch
is actually compiled). `AU_P_C_STAR_L`'s history is generated **by its own law from the launch
quarter and is NaN before** (§8.4), never flat-filled. `AU_P_C_STAR_L` is residual-free ⇒ it is a
**new Check H row that ARM CF OWNS**, and the scratch's `identity_history_pin.txt` gets its entry
in the same edit (a SCRATCH pin; **no pin in the real repo may change**).
- **ARM CF0**: identical tree, `au_pc_ecm` forced to **0** after `set_param_value`. **The null:
  every dv path must reproduce ARM L to the derived floor** — this is what separates "the leg did
  it" from "the rebuild did it", and it can be seen to fail.
- **ARM CF1**: `au_pc_ecm = pprod('b_ECM_pc') = 0.03`. Re-measure, on both shocks: `AU_PI_C`,
  `AU_PI_AU`, `AU_RLONG_DIFF`, `AU_S_GAP + AU_S_BAR` at every `QS`, the six-leg and cumulated
  `AU_S_GAP` decompositions (M4's T8), and the two RER legs at their certified quarters and at Q8.

**The twin's two-view decomposition (both arms).** LEVEL 1, `AU_PI_C`:
`m3_propagate_filter(f_j, 1-au_pc_rho, 0, 1)` per source reproduces `y_t = au_pc_rho*y_{t-1} +
f_{j,t}` exactly [stated algebra: `d_t = −(1−ρ)y_{t−1} + f_t`, `y_t = y_{t−1} + d_t` ⇒
`y_t = ρ y_{t−1} + f_t`]; sources `f_j` = `(1−ρ)(1−ω)w_nm*100*dlog(AU_PQ_NM)`,
`(1−ρ)(1−ω)w_nmk*AU_PI_G`, `(1−ρ)ω*AU_PI_M`, `au_pc_gst*AU_TAU_GST_GAP`, `res_AU_PI_C`, and in ARM
CF1 the ECM in the homogeneous part as in PART (a). LEVEL 2, `100*dlog(AU_PQ_NM)`: the same
function with `b0 = au_ecm_pac_pq`, `b1 = au_pq_pac_L1`, `denom = 1`, sources = `AU_PQ_TARGET`,
`pac_expectation(pac_pq)` `[accounting]`, `au_pq_ulc_sr*AU_PIW_GAP/100`,
`au_pq_rer*AU_RER_PQ_GAP(-1)`, `au_pq_ygap_sr*AU_YHAT_NM_DEM`, `au_pq_uck_sr*diff(AU_RKB_GAP)`,
`res_AU_PQ_NM`. LEVEL 3 (print only, no filter): `AU_PIW_GAP`'s own `AU_PV_U` terms at Q6/Q8, with
the `AU_U_GAP` and `AU_S_GAP` loadings separated.

### CONTROLS (each traceable to the line that computes its verdict; each able to be SEEN TO FAIL;
each sweeps Q1..Q200 / Q1..Q400, never only the range its own loop wrote)
- **C-M0 (liveness).** Both shocks normalised, `err < 1 %`, both non-empty, on EVERY arm. A
  skipped `eps_pop_bar` ARM A prints "base below the 1e-12 floor" and FAILS.
- **C-M1 (reproduction, the licence for skipping the batteries).** ARM L must reproduce
  `AU_S_GAP+AU_S_BAR @Q8 = −0.522801786881509` / `−0.507922319648963` to `1e-6`, and
  `(AU_PI_C−0.625) @Q8 = −7.486e-02` / `−6.910e-02` and `@Q6 = −1.058e-01` / `−1.007e-01` to
  `1e-6` (twin report T:67-68, T:143-144, split from the file, never typed). **ARM S must
  reproduce `cpi_inflation_qtr_pp` against the LIVE `dd_twin/parity/equivalence_legs.csv`,
  RE-READ at run time — NOT the spec's own now-stale `−0.095905 @Q6` / `−0.090738 @Q6` (see the
  header correction).** **FAIL ⇒ STOP.**
- **C-M2 (equation identities, every arm).** `AU_PI_C`, `AU_PI_AU`, `AU_PRICE_PAC`,
  `AU_RLONG_DIFF`, `AU_S_GAP` each reconstructed from compiled coefficients:
  `max|resid| ≤ nfloor = max(2*K*dynatol.f, 1e-12)` with `K` DERIVED
  (`K_pic = au_pc_rho + (1−au_pc_rho)*((1−au_pc_omega)*(100*au_pc_w_nm + au_pc_w_nmk) +
  au_pc_omega) + au_pc_gst + 1 ≈ 24.4 ⇒ nfloor ≈ 4.9e-08`; `K_sgap = 10.625 ⇒ 2.125e-08`;
  `K_rlong = 7 ⇒ 1.400e-08`), never a typed 1e-10. **Self-test: dropping the VA source breaks
  `AU_PI_C` by exactly that source at Q8.**
- **C-M3 (superposition).** The per-source VIEW-B paths sum to the actual dv path at every
  `q ≤ 200` to `nfloor = max(2*(1+au_pc_rho)*dynatol.f, 1e-12) ≈ 3.32e-09` (M4's `K_cum` idiom).
  Fails visibly if `rho` is mis-read or the recursion is off by one.
- **C-M4 (ARM CF0 null).** Every dv path of `AU_PI_C`, `AU_PI_AU`, `AU_RLONG_DIFF`, `AU_S_GAP`
  reproduces ARM L to `nfloor`, whole series. A failure means the REBUILD moved the model and
  nothing in ARM CF1 is attributable to the leg.
- **C-M5 (CF base).** `(AU_P_C_STAR_L − AU_P_C_L)` is **exactly 0** at the launch quarter
  (`< 1e-12`), and its value at the LAST finite history quarter (the PF initial condition) is
  PRINTED as a disclosure. Rejected explicitly: subtracting a constant inside the star definition
  (it would add a term production does not have).
- **C-M6 (CF unit claim).** Every term of `AU_P_C_STAR_L` is PERCENT and no bridge is written —
  asserted STRUCTURALLY by regexp over `prices.mod` (the T9B-C3 idiom), not by reading the number
  it produces.
- **C-M7 (compiled-equation scan, every arm).** `AU_PI_C`, `AU_PI_AU`, `AU_PRICE_PAC`,
  `AU_WAGE_PC`, `AU_PV_U`, `AU_RLONG_DIFF` (where present) grepped from that arm's
  `consumption_joint.mod` and printed VERBATIM; `au_pc_ecm` occurs exactly once in ARM CF and
  **zero times** in ARMs S and L. A missing leg is a visible FAIL, not a silent zero.
- **C-M8 (scope, T10 AS AMENDED).** Verbatim: *"the real repo's `consumption_joint.mod` at the
  shipped hash at START and END, and the porcelain status identical as a set at START and END on
  the symlink-reachable paths `dynare/`, `data/`, `documentation/`; every non-`??` line printed as
  a disclosure."* **M5 PRINTS the shipped hash and asserts START==END; it does NOT assert the
  literal `6d584195df63` prefix** (§0 G). Zero non-`??` lines on the reachable paths is the
  assertion; `dd_twin/` lines are disclosed, not asserted.
- **C-M9 (solver triple).** `options_.dynatol.f = 1e-9; dynatol.x = 1e-12; simul.maxit = 200`
  re-asserted AFTER each compile and again after `twin_baseline`, and **PRINTED** — M4 left this
  unevidenced (adjudication §1) and M5 closes it.
- **C-M10 (dbase pre-flight).** `AU_PI_C, AU_PI_AU, AU_PQ_NM, AU_P_QNM_L, AU_P_M_NE_L, AU_P_C_L,
  AU_PIW_GAP, AU_U_GAP, AU_PV_U` (+ `AU_P_C_STAR_L` in CF) present, tail spread ≤ 1 quarter.
- **C-M11 (CF dimension triple + Check S).** ARM CF's pilot must report ARM L's triple **+1 endo,
  +0 exo, +1 param**, and Check S must show `AU_P_C_STAR_L` ENDOGENOUS in the joint model. A
  dropped cherrypick produces "nothing changed", which is byte-identical to the leg being weak
  (§8.1) — this control is what separates them.

## §2 PREDICTIONS (units: `equivalence_legs.csv` percent-of-RER for RER legs; CPI legs in %/q,
twin PERCENT, production printed with a visible `*100` where it is a fraction)

| # | prediction | what else would produce this number |
|---|---|---|
| **P1** | Production's `pi_c` ECM leg is **small and STABILISING** on both shocks: `\|ECM contribution\| < 15 %` of `\|pi_c\|` at Q6 and Q8, and OPPOSITE in sign to the deviation | a small leg is also what a mis-read `b_ECM_pc = 0` gives — C-M2's drop-the-leg self-test and the printed `M_.params` value separate them |
| **P2** | The twin's `AU_PI_C` fall over Q4–Q12 is owned at LEVEL 1 by the **VA source** (`100*dlog(AU_PQ_NM)`): **≥ 60 %** of the cumulated dv at Q6 and Q8, on both shocks and both arms | `AU_PI_M` could carry it instead (row 2.1 made it live at 21.62 % weight) — outcome C. The two are only separable because LEVEL 1 prints all five sources, not the largest |
| **P3** | At LEVEL 2 the **ULC leg** (`au_pq_ulc_sr*AU_PIW_GAP/100`) is the largest single source of the VA fall at Q6: **≥ 40 %** of the cumulated dv, band **40–90 %** | the `au_pq_ygap_sr` leg has a NEGATIVE loading and the twin's demand gap is positive on these shocks, so it produces a fall too — outcome D. Separated only by printing both |
| **P4** | The twin's `AU_U_GAP` reproduces its pinned leg: **+1.026 @Q1** (`eps_ustar`) and **+0.990 @Q1** (`eps_pop_bar`), against cert +0.278 @Q4 and **−0.220 @Q3** | a different value means the arm is not the model the pin was scored on — C-M1 decides |
| **P5** | Twin `AU_PI_AU` and `AU_PI_C` troughs are **within 0.02 %/q of each other at Q6** and both near −0.10; the twin's trough quarter is **Q6**, the certificate's PEAK quarter is also **Q6** — same phase, opposite sign | if they differ by more, the headline/core aggregate is a second wedge and §0 B's object closure is incomplete |
| **P6** | **ARM CF1 changes little at Q8.** `\|Δ(AU_PI_C−ss) @Q8\| ≤ 0.015` (≤ 20 % of the −0.0749 hole) and `\|Δ(eps_ustar/RER @Q8)\| ≤ 0.10` (≤ 20 % of −0.5228); **the RER legs do NOT change sign** and the certified sign is NOT restored | a small move is byte-identical to the leg not being wired — **C-M11 (triple + Check S), C-M4 (the CF0 null) and the printed non-zero gap series are the three controls that separate them, and none may be skipped** |
| **P7** | **ARM CF1's relative repair is LARGER at Q40 than at Q8**: `\|Δ(AU_PI_C−ss)\|/\|(AU_PI_C−ss)\|` bigger at Q40 (base `−1.606e-02` / `−1.689e-02`) than at Q8 | if the ratio is flat or falls, the leg is not acting as a level anchor and §0 F(1)'s arithmetic is wrong — say so |
| **P8** | ARM L minus ARM S on `cpi_inflation_qtr_pp @Q6` reproduces **−0.020757** (`eps_ustar`) and **−0.020214** (`eps_pop_bar`) to `1e-4`, and this difference is attributable at LEVEL 1 to the import/FX sources, not to the VA source | if it lands on the VA source instead, the FX→prices channel runs through `AU_RER_PQ_GAP`/ULC rather than `AU_PI_M`, which changes 3.3b's object |
| **P9** | ARM CF's pilot reaches **PILOT GATE ALL PASS** and its BGP walls; the triple is ARM L's **+1/+0/+1**; `mod_sha1` of the REAL repo's `consumption_joint.mod` is IDENTICAL at START and END on every arm | "no diff" is also what a probe that never ran produces — P4/C-M1's reproduced numbers are the liveness evidence; a zero-length report is the §8.1 failure mode and C-M0 separates them |

**P4b — the fragile pairs, REFRESHED from TODAY's LIVE `dd_twin/parity/biphasic_legs.csv`
(2026-09-06), rather than the STAGE SPEC's own now-stale quoted values.** Measured today: the
`twin_lobe_ratio` set nearest 0.95 is **`eps_g/unemployment_rate_pp` (0.971905357234878,
`t1b_sign_ok = 1`, `biphasic FRAGILE cert-fragile`, `:115`)** and **`eps_g/unemployment_gap_pp`
(0.971905357234873, `t1b_sign_ok = 1`, `biphasic FRAGILE`, `:116`)** — both DOWN from the spec's
quoted 0.977521152467982 but still in the same FRAGILE class. Nearest others (also moved):
`eps_g/business_investment_pct` **0.824662230257064** (spec quoted 0.856433) `t1b_sign_ok = 1`,
`eps_c/cpi_inflation_yy_pp` **0.966318384939954** (spec quoted 0.773247, a LARGE move — now itself
inside the ≥0.95 fragile band) `t1b_sign_ok = 0`. **Under the refined 3(b) an `INVERTED` label
kills only if `t1b_sign_ok` changes 1 → 0.** Also disclosed because they sit on M5's own shock:
`eps_pop_bar/unemployment_rate_pp` and `eps_pop_bar/unemployment_gap_pp` are ALREADY `T1:INVERTED`
with `t1b_sign_ok = 0` and lobe ratio **0.381894158090144** (spec quoted 0.382399, essentially
unchanged; `:70,71`) — not in the fragile class, and already 0, so they cannot change 1 → 0. M5
changes no shipped model file and runs no equivalence battery on the real tree, so **no leg can
move and no label can flip**; the set is stated so a flip in any later battery cannot be
back-dated to M5. (The fact that several of these ratios MOVED between the spec's filing and
today, on a tree M5 itself never touches, is itself evidence of the concurrent-battery drift the
header correction names — none of these rows is scored or pinned by M5.)

## §3 KILL CLAUSES

1. **PF / gate walls.** ARMs S and L run no PF battery ⇒ clause 1 is **NOT MEASURED against
   `pf_termpe`** and must be reported that way, never as "not tripped". ARM CF runs a pilot: **a
   PF own-rate REFUSAL on any host is clause 1**, and a pilot that does not reach ALL PASS ⇒
   **STOP** (the model measured is not the model intended). ARM L's pilot failing to reach the
   L35B tokens is likewise a STOP.
2. **Check Z growing unadjudicated ⇒ REVERT.** No equivalence battery runs on the real tree and
   no real pin is written, so Check Z cannot move; the digest must **PRINT the shipped `checkZ`
   count unchanged as evidence, not assert it** (M4's disclosure gap, closed here).
3. **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT (on a net-positive count too), with
   these pre-registered qualifications — both sentences VERBATIM:**
   - **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of
     `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry,
     with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every
     state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the
     block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a
     true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from
     the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit.
     `[superseded by §1.-320: the carrier is alpha_s_rlong]`
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned
     OPEN as a lobe-order switch, not a kill. **Refined at §1.-299 (2026-09-03, carried FORWARD
     from row 2.5's revert, not applied backward): a `T1:INVERTED` label is a clause-3(b) kill
     only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label
     whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95),
     is the row 0.7 knife-edge class — pinned OPEN with both lobes' numbers, not a kill.**
   - **R8 STATUS AT THIS STAGE: the block is EMPTY (0 members) and stays empty.** Emptied by
     register entry §1.-323, and **a battery revert does not undo a register entry** (§1.-324 §5);
     only a register entry could refill it and M5 proposes none. ⇒ **the R8 sentence exempts
     nothing here.** Clause 3 is **INAPPLICABLE BY CONSTRUCTION** at M5: no shipped model file
     changes, no leg on the real tree is re-scored (C-M8 is the evidence), and ARM CF's leg
     values are COUNTERFACTUAL — they are never written to `equivalence_legs.csv` and never
     compared to a pin. If any leg value in the shipped tree is found to have moved, that is
     C-M8 failing ⇒ clause 4.

   **Diff of the R8 bullet's tail against `PREREG_1_9_T20_TARGET_LAG.md:40-41` (the shape this
   sentence had two weeks ago, before §1.-320/§1.-323/§1.-324 moved it), pasted here so the
   evolution is visible rather than silently inherited:**
   ```
   PREREG_1_9 (2026-09-03), line 40, tail after "...never a pin edit.":
     "Today the block holds one leg, eps_pibar_au/real_exchange_rate_pct (certified +0.9186 @Q16
     through alpha_s_uip·pv_i_uip; twin ±0.01 in every state measured), carried as Phase 3's
     acceptance test beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed and a
     wrong sign kills."
   STAGE_SPEC_M5 (2026-09-06), same tail, replaced with:
     "[superseded by §1.-320: the carrier is alpha_s_rlong]" -- AND a NEW third bullet added,
     "R8 STATUS AT THIS STAGE: the block is EMPTY (0 members) and stays empty" (quoted in full
     above), which is the CURRENT state and supersedes even the [superseded ...] note: the single
     member PREREG_1_9 described has since been RULED OUT of the block entirely (§1.-323), not
     just re-attributed.
   Line 41 ((b), the LOBE-ORDER/INVERTED refinement) is UNCHANGED, word for word, between the two
   preregs -- pasted above verbatim, not re-diffed.
   ```
4. **Any control (C-M0..C-M11) fails ⇒ STOP.** Widening a floor or a tolerance inside the
   measurement is the forbidden move; a derived floor is re-derived from the compiled `K`, never
   raised. **Clause 4 covers M5's OWN CODE**: a probe that mis-reads an arm, silently skips a
   shock, or reports an empty section is a clause-4 stop, not a null result.
5. **Check H / residual-free identities.** ARMs S and L own no identity and write no history.
   **ARM CF owns exactly ONE new residual-free identity, `AU_P_C_STAR_L`**, and must show it
   `CHECK H: PASS` on the scratch. If ARM CF breaks a Check H row it does NOT own, **fix the
   construction, never the pin** — and the pin touched may only ever be the scratch's.

**Comparator warnings — disclose, never clausal:** the `CERT-NEGLIGIBLE` class (a ratio to a
~1e-3 certificate is not a meaningful percentage — report DIFFERENCES on all four CPI rows); the
RER OBJECT MISMATCH (twin nominal TWI gap vs a real certificate); the RBA year-ended band; the
`unemployment_*` object mismatch (`equivalence_legs_L35B.csv:58`). The unresolved "SIGN NOT
LICENSED" why-note on both RER rows against the L35B prereg's sign-LICENSED treatment stands
**open as R18(b)** and is the principal's — I name it and stop.

## §4 OUTCOMES — what each licenses for row 3.3b (BLOCKED on M5 + R18). RECOMMENDATIONS ONLY; no
ruling is taken here.

- **Outcome A — the WAGE/ULC chain owns it (P2 and P3 both hold).** Then M4's recommendation is
  REFUTED as stated: the absent `b_ECM_pc` leg is not the object, and the object is the twin's
  `unemployment_gap_pp` DEFECT (`ATTRIBUTED(unported:employment)`, cert-opposite-signed on
  `eps_pop_bar`) propagating through a correctly-ported wage curve and a correctly-ported cost
  path. I would recommend the principal consider a LABOUR-side row before either 3.3b or a prices
  row, and that 3.3b's two RER legs be carried as OPEN DEFECTS **attributed to employment**, not
  to prices.
- **Outcome B — the ABSENT CPI-LEVEL ECM owns it (P6 falsified: CF1 moves `AU_PI_C @Q8` by more
  than 0.015, or restores a RER sign).** Then M4's recommendation is CONFIRMED and the prices row
  is real and specific: land `AU_P_C_STAR_L` + the `au_pc_ecm` leg on the SHIPPED tree as its own
  ladder row, with §1.-268's revert re-adjudicated (that revert killed on
  `eps_tot_perm/cpi_inflation_qtr_pp`, a different shock and a different host — it is not
  authority against this leg on these shocks, but it is the precedent and must be re-measured,
  not assumed superseded).
- **Outcome C — the IMPORT/FX source owns it (`AU_PI_M` ≥ the VA source at Q6, P2 falsified).**
  Then the object is row 2.1's live composite and the FX→prices loop, 3.3b is circular with it,
  and the two must be sequenced — I would name an import-price row and stop.
- **Outcome D — no single source ≥ 40 % at Q6.** Then the twin's CPI fall is the joint product of
  a defective labour input and a faithful cost path, and the re-land condition is a LABOUR-side
  measurement, not a prices-side spec change. Name it; do not repair it here.
- **In every outcome:** if P7 holds, disclose that the absent ECM is a **real but SLOW** debt
  that matters at Q40+ and not at the trough — that is a finding either way and it is what makes
  M5 worth running even under Outcome A.

## §5 OUTCOME

**NOT YET RUN.** This build produced the probes, the CF edit script, and this prereg only — no
MATLAB battery, pilot, or equivalence run has executed under this build (constraint: "NO MATLAB
beyond checkcode"). §5 is left for the orchestrator to fill in after launching the four sessions
named in the BUILD REPORT (PART (a); ARM S; ARM L on `$SCR_L`; ARM CF0 then CF1 on `$SCR_CF`).

---
*(§5 ARTEFACTS/TAG and §6 WHAT M5 DOES NOT DECIDE are unchanged from the STAGE SPEC and are not
repeated here — see `STAGE_SPEC_M5_TWIN_CPI_PERMANENT.md` §5-§6 for the artefact list, the ledger
note, and the six things this stage explicitly does not decide.)*

## INSTRUMENT AMENDMENT after PART (a) run 1 (orchestrator, 2026-09-06; appended)

PART (a) run 1 (archived `m5_prod_cpi_perm_report_M5A_run1.txt`) printed `SELF-TEST (m5_two_state_pc_filter, bECM=0 collapse …): max|err| = 8.271e-01 -- PASS=0` and the token `M5a: FAIL`. Reproduced in isolation: the FILTER is correct; the self-test's REFERENCE recursion in both probes assigned `yRef(1) = fSelf(1)` AFTER its loop, so the t = 2 step read 0 for the initial value and the discrepancy propagated at ρ = 0.6609. Fixed in `m5_prod_cpi_perm_probe.m` and `m5_twin_cpi_perm_probe.m` (initial value before the loop); nothing else changed. Own-instrument-code path (clause 4). Every other number in run 1 (VIEW A/B tables, the M4 cross-check `+0.032891` at |diff| 1.680e-07) was computed by unaffected code; run 2 is the run of record.

**Scratch-state note (orchestrator, 2026-09-06):** the M5 scratches are built by `m4_scratch_build.sh` from the CURRENT `dd_twin` tree, which after L37C carries row 4a-B3's wages block (AU_PV_U). M4's L35B state was measured BEFORE 4a-B3, so to reproduce it (C-M1) each scratch has `blocks/wages.mod`, `blocks/wages.m` and the frozen `wages_block_report.txt` overlaid from `snapshot_pre_4a_B3/` after the build; the joint-stage apply scripts touch none of those three (their targets: financial.mod/.m, build_joint_mce.m, fragility_probe.m, monetary_irf.m, two probes). ARM L/CF therefore measure L35B = the joint stage on the pre-4a-B3 tree, exactly M4's object; ARM S measures the real repo's shipped state as it stands (post-L37C), printed per C-M7/C-M8. SCR_L's first build raced battery L37D's regeneration of the compiled block folders and was discarded; rebuilt after L37D.

## INSTRUMENT AMENDMENT after twin run 1 (orchestrator, 2026-09-06; appended)

ARM S aborted at C-M7 (`AU_PRICE_PAC not found`): `build_joint` names the pQ PAC host by its LHS variable, `[name='AU_PQ_NM']` (`consumption_joint.mod:2260`), not by the block's `AU_PRICE_PAC` label — regex re-pointed. ARM L aborted at C-M10 (`dbase truncated (missing=AU_PV_U)`): by the scratch-state note ARM L/CF carry the pre-4a-B3 wage block, which has no `AU_PV_U`; the sentinel, the C-M7 assert and LEVEL 3 are now conditional on the compiled model declaring it (ARM S, post-L37C, has it; ARM L/CF print the `au_w_slack` form). LEVEL 3's `AU_U_GAP` coefficient regex admits the bridged `(AU_U_GAP(-1)/100)` form. The SCR_L pilot reproduced M4's L35B hash `74ec895497d3` exactly (PILOT GATE ALL PASS). Own-instrument-code path; run 2 of the twin arms follows.

**Twin runs 2–3 (orchestrator, 2026-09-06):** run 2 aborted on the orchestrator's own sentinel edit (`dbase.name` for `c0dbase.name`); run 3 aborted at C-M7 on the wage host — the joint model tags every equation by its LHS variable (`[name='AU_W']` :2428, `[name='AU_PQ_NM']` :2260, `[name='AU_PI_C']` :2416), not by the block labels the spec's prose uses (`AU_WAGE_PC`, `AU_PRICE_PAC`); both regexes re-pointed. Three consecutive own-instrument aborts on the equation scan — the lesson is that C-M7's tags should have been READ from the compiled file at build time, not transcribed from the block. Run 4 follows.

**CF pilot run 1 + twin run 4 (orchestrator, 2026-09-06):** the twin probe aborted at LEVEL 1 (`last` is a dates object used as an integer index into `.data`) — replaced by a date-sliced dseries difference. The SCR_CF pilot aborted in `prices.m`'s own AG-C1 control (`AU_PI_C does not satisfy its own law (max 5.883e-02)`): the law check re-evaluates AU_PI_C from history WITHOUT the new ECM leg, so the spec's E-table (and the coder's EX1/EX2) missed a THIRD site — the control that verifies the equation. Patched in the scratch and recorded as EX3 in `apply_m5_cf.py`. Both are own-instrument defects; the real repo's `prices.m` is untouched. Run 5 (S, L) then the CF pilot again follow.

**Twin run 5 (orchestrator, 2026-09-06):** both arms reached LEVEL 1 and STOPPED on C-M3 (superposition) at 3.094e-08 / 3.606e-08 against a 3.322e-09 floor, with C-M2 (the identity) PASSING at 2.238e-08 inside its 4.875e-08 floor. The C-M3 floor was mis-DERIVED, not too tight by chance: the per-source paths are propagated by the exact recursion while the simulated dv path satisfies the equation only to C-M2's per-period residual, which the recursion sums geometrically — the floor is nfloorPic/(1−ρ) = 1.44e-07 (M4's K_cum idiom bounded a sum of SIMULATED series, a different object). Re-derived in code with the reasoning; the measured 3.1e-08 sits well inside it. Run 6 follows.

**Twin run 6 (orchestrator, 2026-09-06):** C-M2 and C-M3 both PASS on both arms (C-M3 3.094e-08 / 3.606e-08 inside the re-derived 1.438e-07); the probe then aborted on a MATLAB idiom — a ternary helper evaluates BOTH arguments, and `pic_ECMSTAR`/`pic_PIBAR` exist only on the CF arm — now defined (NaN) on every arm. Run 7 follows. Seven consecutive own-instrument aborts on an untested 900-line probe; the lesson for the driver: a probe of this size must get ONE smoke run on the real repo before its scratch arms are built, and the coder's checkcode is not that run.

**Twin runs 7–9 (orchestrator, 2026-09-06):** run 7 completed end to end on both arms with two control failures: C-M1 (ARM S) compared the probe's Q6 value to the csv's twin value at the twin's OWN argmax (Q5) — now compared at the csv's quarter, |diff| 2.4e-14 / 4.9e-16 (ARM S reproduces the L37C shipped legs bit-for-bit); C-M2/C-M3 at LEVEL 2 failed at 5.5e-03 because `m3_propagate_filter` returns the accumulated STATE (the log LEVEL — M3 used it on a level) while the coder compared its output to the FLOW `diff(log(AU_PQ_NM))`; the DIAG2 print showed the filter output equal to `cumsum(d)` to every digit and superposition exact at 1.7e-18. Fixed by taking each source's flow (first difference of its level path, y(0)=0). ARM L's C-M1 reproduced M4's L35B values in run 7 (its token carried only the LEVEL-2 failure). Run 10 follows.

**Runs 10 (S, L) and CF0/CF1 — all five arms MEASURED (orchestrator, 2026-09-06).** Tokens `M5a: MEASURED`, `M5b (ARM S/L/CF0/CF1): MEASURED`. Scratch disclosure: both scratch pilots built the joint model (SCR_L hash 74ec895497d3 = M4's L35B; SCR_CF 0630404487b0 with `au_pc_ecm` ×3) and passed PILOT GATE ALL PASS, then ABORTED at pilot step 9 (parity exercises) in `tot_parking.m:395` reading `AU_PV_U` — the post-4a-B3 parity script was copied into a scratch whose WAGES block was overlaid to the pre-4a-B3 state (the orchestrator's scratch construction, not a model finding); the arms never run step 9, and each arm's C-M7/C-M10 print the compiled model and dbase they used. The archived logs carry the abort line.

## §5 OUTCOME (2026-09-06, M5A; register §1.-332) — MEASURED, OUTCOME A

### (1) CONTROLS, per arm, with the deciding line

| control | S | L | CF0 | CF1 | deciding line |
|---|---|---|---|---|---|
| C-M0 liveness | PASS | PASS | PASS | PASS | `err 0.000 %`, both shocks, all four (`SHIPPED:66-67,111-112`; `L35B:66-67,113-114`; `cf:227-228,279-280`) |
| C-M1 reproduction | PASS 2.401e-14 / 4.857e-16 | PASS 3.331e-16 / 1.110e-16 (S_GAP) + CPI exact | n/a | n/a | `SHIPPED:109,154`; `L35B:109,156` |
| C-M2 identity | **PASS on the two identities printed (`AU_PI_C` 2.238e-08 / 2.207e-08 vs floor 4.875e-08; `AU_PQ_NM` 7.589e-19 / 8.132e-19 vs floor 3.840e-09); the `AU_PI_AU`, `AU_RLONG_DIFF` and `AU_S_GAP` identities and the drop-the-VA self-test are UNPRINTED** [verifier-(b) addendum correction (3), restating the body's PASS-only row] | PASS 2.251e-08 < 5.075e-08 | PASS 2.130e-08 < 5.087e-08 | `:69,114` / `:69,116` / `cf:114,230,282` |
| C-M3 superposition | PASS 3.094/3.120e-08 | PASS 3.606/3.733e-08 | PASS | PASS | floor 1.438e-07 (1.500e-07 CF) |
| C-M4 CF0 null | n/a | n/a | **NOT RUN** | n/a | `cf:273-276,325-329` — probe declines; digest computes 1.5e-07…7.4e-06 post hoc |
| C-M5 CF launch-zero | n/a | n/a | **NOT PRINTED** | **NOT PRINTED** | no hit in `cf` |
| C-M6 CF unit claim | n/a | n/a | **NOT PRINTED** | **NOT PRINTED** | no hit |
| C-M7 equation scan | PASS, post-4a-B3 wage host, `AU_PV_U` verbatim | PASS, pre-4a-B3, no `AU_PV_U` | PASS ×1 | PASS ×1 | as cited |
| C-M8 scope | PASS `737d70bf…` START==END | PASS | PASS | PASS | four independent prints |
| C-M9 triple | PASS ×2 | PASS ×2 | PASS ×2 | PASS ×2 | 1e-09/1e-12/200 |
| C-M10 dbase | PASS | PASS | PASS | PASS | `cf:30` |
| C-M11 triple+Check S | n/a | n/a | **NO C-M11 LINE, NO Check S** | idem | non-zero `ECMSTAR` from Q2 (`cf:232`) |

### (2) §5 OUTCOME TABLE

| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | prod ECM <15 % of \|pi_c\| and opposite-signed @Q6/Q8 | VIEW A 5.70/6.98 % same sign; VIEW B 23.9 %/46.2 %, peaking 128 % @Q10 | MISSED on both clauses |
| P2 | VA ≥60 % of L1 dv @Q6 and Q8, both arms | S 88.0/80.8, L 73.3/59.2, CF1 63.8/33.1 | MET @Q6 all arms; MISSED @Q8 on L and CF1 |
| P3 | ULC ≥40 % of the VA fall, band 40–90 | −51.3…−68.6 — magnitude in band, sign opposite: ULC is the largest OFFSET | MISSED |
| P4 | `AU_U_GAP` +1.026/+0.990 @Q1 | not printed by any M5A report | NOT MEASURED |
| P5 | `AU_PI_AU`/`AU_PI_C` within 0.02 @Q6 | S 0.0062/0.0065 apart; trough Q6 all arms | MET on S; NOT MEASURED on L/CF |
| P6 | \|Δ(AU_PI_C)@Q8\|≤0.015, RER no sign change | −1.491e-02/−1.421e-02, RER still negative both sides | MET |
| P7 | relative repair larger @Q40 than @Q8 | 0.199→0.125 / 0.206→0.132 (denominator re-derived, §0a bug corrected) | MISSED, robust to the bug |
| P8 | L−S = −0.020757/−0.020214, import/FX-attributable | cert-leg pair NOT MEASURABLE; matched object L−S=−2.659e-02/−2.666e-02, PIMNE 65.4 %/63.9 % | level MISSED/NOT MEASURED; attribution MET |
| P9 | CF pilot ALL PASS, triple, hash identical | PILOT GATE ALL PASS, triple confirmed, hash identical | MET, step-9 abort disclosed |

### (7) Prereg §5 lines
`§5 OUTCOME: P1 MISSED (both clauses) · P2 MET @Q6 all arms, MISSED @Q8 on L/CF1 · P3 MISSED (sign) · P4 NOT MEASURED · P5 MET on S, NOT MEASURED on L/CF · P6 MET · P7 MISSED · P8 level NOT MEASURED, attribution clause MET (PIMNE 65.4 %/63.9 %) · P9 MET. Clauses: 1 NOT MEASURED (S/L) / NOT TRIPPED (CF pilot) · 2 NOT TRIPPED, checkZ count unprinted · 3 INAPPLICABLE BY CONSTRUCTION, R8 EMPTY · 4 TRIPPED on ARM CF (now six unprinted items, per verifier-(b) addendum correction (3): C-M4, C-M5, C-M6, C-M11/Check S, C-M1's unflagged CPI print, C-M2's three unprinted identities + self-test) · 5 NOT TRIPPED, Check H unevidenced on CF. OUTCOME LETTER A (P3 amended per verifier-(b) addendum correction (1): the AU_PQ_TARGET fall splits between AU_PQ_O (nominal-ULC level) and 0.01*AU_PQ_HAT — split UNMEASURED, both candidates labour-side). VERDICT LAND as a measurement; ARM CF NOT CERTIFIED. Pin edits: none.`
