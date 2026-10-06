<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-05 -->
<!-- ladder row 4a-B3 (Phase 4a: probe P4B3 → conditional LIVE L37A); analyst (Opus) spec, filed VERBATIM by the orchestrator. Shipped twin: endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63. -->
<!-- ORCHESTRATOR V1 (2026-09-05): PASS — wages.mod anchors :78/:85/:101/:117/:158/:164 each once; wages.m :37-38/:94/:104/:118/:123/:182/:247-248 verified; AU_PV_YH precedent consumption.mod:645; build_pv_var.m:40 (anch empty) / :77 (anchors zeroed) verified. TWO ADDITIONAL LIVE READERS of `au_w_slack` the specx27s table omits, both BATTERY scripts that would ABORT if the name is retired without re-pointing (the PREREG_3_1 A2 class): dd_twin/parity/tot_parking.m:406,426 and dd_twin/probes/pf_price_host_rate_probe.m:206 — added to the LIVE stagex27s edit list. coverage_map_pin.txt:102 is the n_hat row, not a rule line — the pi_w-stays-PARTIAL adjudication in P9 is [inferred] and is decided at docs time by reading the pin filex27s rule text, not :102. -->
# STAGE SPEC — LADDER ROW 4a-B3 (Phase 4a): `pv_u_gap` INTO THE WAGE CURVE — PROBE `P4B3` → conditional LIVE `L37A`

<!-- twin BEFORE: endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63 | battery of record L35R | TOTALGAP 107 / INSIDE 18 | coverage 157/377 | R8 block EMPTY (§1.-323) | R10-P in force | Phase 3 PARKED (§1.-324) -->
<!-- This spec pre-registers the PROBE in full (§0b, §3-P, §4, §5). The LIVE stage's §1 edit list and §3-L controls are pre-registered here; its §2 numeric BANDS are FILLED FROM THE PROBE REPORT and the LIVE stage runs under its own prereg (PREREG_4A_B3.md) that copies §0/§1/§3/§4 verbatim. No band is tuned toward; a band written after a measurement is disclosed as such. -->

## §0 THE OBJECT

**PRODUCTION** — `dynare/au_pac.mod:2686-2691`, `pv_u_gap`: the belief-companion VAR-PV of the unemployment gap. Construction `h = (1−β_w)·e_{u_gap}'·(I − β_w Φ)^{-1}·Φ`, `β_w = 0.98` (`:1247`), weight `(1−β_w) = 0.02`, **anchor field EMPTY** (`build_pv_var.m:40` — unlike `pv_i` there is no `ibar` passthrough), anchors `{ibar, pibar_au, pibar_us}` zeroed out of `h` (`:77`), `piQ`/`pi_m` emitted in deviation form (`:87, 95`). **SS = 0 exactly** (every gap 0; `piQ→pi_ss_au`, `pi_m→pi_ss_au`, `dln_pcom→0`). Unit class: `u_gap`'s **FRACTION** (`0.01 = 1pp`); `b_u_gap` FRACTION (CLAUDE.md Conventions). 14 terms, all regressors at `(-1)`; `pv_u_gap` itself is read at `t`.

**Read by** (complete, two sites): `pi_w` `:2705-2708` at `− kappa_w * @{WAGE_PV}`, `WAGE_PV = pv_u_gap` under `REGIME=0` (`:2703`), `kappa_w = 289.8781` (`:1210`), `lambda_w = 0.4979`, `gamma_w = 0` (`:1208-1209`); and `i_10y`'s `chi_i10y_pv` leg (`:2835`) at `chi_i10y_pv = 0` since §1.-57 — **dead** [stated]. `pv_u_gap_mce` (`:2694-2701`, `PVMODE_ugap == 1`) is **row 4b-M6's object, NOT this row's**.

**The 14 coefficients → twin state, unit class, bridge** (bridge authority: the landed `AU_PV_YH` literal, `consumption.mod:645-658`; `Σ|coef| = 0.086829203536`):

| # | production regressor | coefficient | twin state | class (twin) | bridge | % of Σ\|coef\| |
|---|---|---|---|---|---|---|
| 1 | `b_g_gap(-1)` | −0.002509161331 | `AU_G_GAP` | fraction | none | 2.890 (FROZEN varexo — 0 on any IRF) |
| 2 | `b_s_gap(-1)` | −0.000009974103 | `AU_S_GAP` | PERCENT | **/100** | 0.0115 |
| 3 | `b_s_gap_lag(-1)` | +0.000119938592 | `AU_S_GAP_LAG` | PERCENT | **/100** | 0.138 |
| 4 | `b_yhat_nm(-1)` | −0.016875699368 | `AU_YHAT_NM` | fraction | none | **19.436** |
| 5 | `b_q_m_gap(-1)` | −0.000238230171 | `AU_QM_GAP` | fraction | none | 0.274 |
| 6 | `b_yhat_nmk_gap(-1)` | −0.000363464884 | `AU_YHAT_NMK_GAP` | fraction | none | 0.419 |
| 7 | `b_yhat_dw_gap(-1)` | −0.000580137262 | `AU_YHAT_DW_GAP` | fraction | none | 0.668 |
| 8 | `b_i_gap(-1)` | +0.001151323567 | `AU_I_GAP` | PERCENT/q | none (both PERCENT) | 1.326 |
| 9 | `b_pi_au_gap(-1)` | −0.000092105146 | `AU_PI_GAP` | PERCENT/q | none | 0.106 |
| 10 | `b_u_gap(-1)` | +0.063269927274 | `AU_U_GAP` | **pp** | **/100** | **72.867** |
| 11 | `b_yhat_us(-1)` | −0.001616209902 | `AU_YHAT_US` | PERCENT | **/100** (`build_dbase.m:361`) | 1.861 |
| 12 | `(piQ(-1)−pi_ss_au)` | +0.000000108099 | ABSENT (DATA: twin `AU_PQ` is `au_cpi`) | — | **DROPPED** | 0.000124 |
| 13 | `(pi_m(-1)−pi_ss_au)` | −0.000002229259 | `AU_PI_M` (endogenous since row 2.1) | PERCENT/q | deviation `(AU_PI_M(-1) − au_pi_ss)` | 0.00257 |
| 14 | `dln_pcom(-1)` | −0.000000694578 | `AU_DPCOM` | fraction | **\*100** (`build_dbase.m:939`) | 0.000800 |

Mass: **WRITTEN 99.999876 %**; **MOVABLE on an IRF 97.110 %** (Check F's F2 distinction). Five bridges, exactly `AU_PV_I`'s five: `/100` on `AU_S_GAP`, `AU_S_GAP_LAG`, `AU_U_GAP`, `AU_YHAT_US`; `*100` on `AU_DPCOM`; plus the one deviation pair. Nine terms carry **no** bridge, asserted.

**⚠ COEFFICIENT MASS IS NOT MATERIALITY ACROSS UNIT CLASSES.** `b_u_gap` holds 72.9 % of `Σ|coef|` but multiplies a state whose IRF units differ from `b_yhat_nm`'s by ~an order of magnitude. Along an Okun-consistent path (`okun_coeff = −0.1143`, `:1216`, `u_gap ≈ okun·ŷ`): the `b_u_gap` term contributes `0.063270 × (−0.1143)·ŷ = −7.232e-3·ŷ` while `b_yhat_nm` alone contributes `−1.6876e-2·ŷ` — **same sign, 2.33× larger** [inferred, arithmetic only]. The pre-stated expectation is therefore that the omission is REINFORCING and larger than the carried term. §0b measures it; nothing here is a measurement.

**TWIN today** — `dd_twin/blocks/wages.mod:158-168`, `[name='AU_WAGE_PC']`, LHS `diff(log(AU_W))` = `pi_w/100` (FRACTION/q). The slack leg is `:164` `+ au_w_slack*AU_U_GAP(-1)`, with `wages.m:94` `'au_w_slack', -kappa_w * pv_bu * 1e-4`, `pv_bu` **parsed** from `:2691`'s `b_u_gap(-1)` coefficient (`wages.m:33-38`, asserted). Value = `−289.8781 × 0.063269927274 × 1e-4 = −1.83405663e-3` [inferred; `wages_block_report.txt` line for `au_w_slack` is the authority].

**THE SUBSTITUTE'S ARITHMETIC — it is EXACTLY one term of the literal, and this is what makes the port surgical.** Production: `−kappa_w·(0.063269927274·b_u_gap(-1))` in a PERCENT equation. Twin LHS is `pi_w/100`; twin `AU_U_GAP` is pp, production `u_gap` is FRACTION, so `u_gap = AU_U_GAP/100`. Hence the ported form of that ONE term is
`−kappa_w · 0.063269927274 · (AU_U_GAP(-1)/100) / 100 = −kappa_w·0.063269927274·1e-4 · AU_U_GAP(-1) = au_w_slack·AU_U_GAP(-1)` — **identically today's leg** [stated, by arithmetic; `wages.m:94`'s two-bridge comment]. Therefore the LIVE port **changes only the presence of the other 13 terms**; the carried term is bit-preserved. Control C-EQ asserts this at 1e-12.

**SS / bases.** `AU_PV_U` SS = 0 (all twin gaps 0, `AU_PI_M → au_pi_ss`, `AU_DPCOM → 0`); today's leg is also 0 at SS. **The stage adds no constant to steady-state wage growth** — unlike D2's mspill leg, no de-drift is needed. Bases: `AU_S_GAP`/`AU_S_GAP_LAG` launch-zero FX gaps; `AU_U_GAP` the supply block's pp gap; `AU_PI_M` a LEVEL with mean `pi_ss_au` (hence the deviation pair); `AU_G_GAP` demeaned cumulate (`belief_core_dbase.m:38-50`); `AU_YHAT_NMK_GAP`/`AU_YHAT_DW_GAP` own-law constructions (`:60-101`).

**HISTORY / DATES.** All 13 twin regressors already carry dbase histories BEFORE wages runs (PILOT 7e): `build_dbase.m:890-907` ships `AU_I_GAP`, `AU_S_GAP`, `AU_PI_GAP`, `AU_YHAT_US`, `AU_U_GAP`, `AU_DPCOM`, `AU_QM_GAP`, `AU_YHAT_NM`; `belief_core_dbase.m` (called at consumption:243, business_inv:75, dwelling:53, employment:86, prices:1904) ships `AU_S_GAP_LAG`, `AU_G_GAP`, `AU_YHAT_NMK_GAP`, `AU_YHAT_DW_GAP`, `AU_PI_M`; `financial.m:23` re-derives `AU_S_GAP_LAG`; `prices.m:732` re-derives `AU_PI_M`. **`wages.m` itself constructs NONE of the 13** (it writes only `AU_W_tmp`, `AU_RW_L`, `res_AU_W`) — so the PREREG_3_1 **ADDENDUM A1 ordering defect cannot recur here**, and C1 asserts it rather than assuming it. `AU_U_GAP` and `AU_PI_M` end **2025Q4**; the rest reach **2026Q1**; every regressor enters at `(-1)`, so `AU_PV_U` is finite through 2026Q1 [inferred from PREREG_3_1 A1's C1 print; C1 re-prints it here].

**THE OLS QUESTION — the A4 lesson does NOT bind, and that is checked, not assumed.** `AU_WAGE_PC` is **not** a `dyn_ols` host: `wages.m:108-112` estimates only `au_wage_tar_const` (on `AU_WAGE_TARGET`) and `au_w_o_drift`/`au_w_o_ar_L1` (on `AU_W_O`); every wage-curve coefficient is `set_param_value`'d from `port_w` (`:115`). The block is not a PAC host either (`wages.mod:5-13, 158-159`; `coverage_map_pin.txt:153`) — no `pac_expectation`, no GN term — so the PAC grammar's "one parameter × one variable" refusal does not bind; the form below satisfies it anyway. `rangeOLS` (`wages.m:20-23`) is computed from `AU_W`, `AU_PQ_NM`, `AU_U_GAP`, `AU_PROD_TR`, `AU_PIBAR` only — **the 13 must NOT be added to `ok`**, or the range moves and clause 4 fires.

**THE MCE VARIANT.** `dd_twin/model/build_joint_mce.m` contains **no** `AU_WAGE`/`au_w_`/`WAGE_PV` reference [stated: grep returns one comment line, `:67`]. Under the fin-OFF PF/MCE build the wage curve is whatever `wages.mod` compiles — the backward literal. `pv_u_gap_mce` stays row 4b-M6's, OPEN, untouched.

**NOT CHANGED:** `kappa_w`, `lambda_w`, `lambda_rw`, `lambda_rw_lvl`, `au_wage_mspill`, `au_g_km` and the D2 lockstep (C1/C2/C3/C4/C5/C5b survive verbatim); `AU_RW_L`'s deflator and `AU_W_O`; the belief forms (mint files stamps-only, Check F frozen set); block order; `chi_i10y_pv = 0` (nothing here touches `i_10y`); every closed item. **INHERITED substitution:** production's `pv_u_gap` reads the insulated `b_*` shadows and the twin carries none (Design II, Check C NC4), so `AU_PV_U` reads the twin's LIVE states of the same name — **exactly** `AU_PV_YH` (`consumption.mod:639-644`), which `coverage_map_pin` adjudicates PARTIAL. Inherited, not introduced.

## §0b THE PROBE `P4B3` (pre-stage, read-only, MEASURES the omission)

Object: on the **shipped** model (`mod_sha1 6d584195df63`, no edit), the 13 omitted terms' contribution to the wage equation, against the carried term, on the twin's own IRF paths.

**Idiom of record:** `dd_twin/probes/cq16_sgap_legs_probe.m` — a SCRIPT run by `run_p4b3_probe.m` with CWD = `dd_twin/model/`, the model recompiled by the runner, `options_.dynatol.f = 1e-9 / .x = 1e-12 / simul.maxit = 200` **re-asserted after the compile** (§1.-305), `twin_baseline(200)`, `shock_defs('equivalence')`, `equivalence_battery.m:110-155`'s step-down-then-iterate normalisation transcribed (`cq_run_norm_arm`), run 1 and run 0 computed separately then differenced, floors DERIVED (`nfloor = max(2·K·dynatol.f, 1e-12)`).

**Shocks:** `eps_i`, `eps_g`, `eps_pibar_au`, `eps_tot_perm`, `eps_ustar` (minimum), plus `eps_s`, `eps_c` if the run budget allows. **Horizon** 200; report at Q1,4,8,12,16,17,20,26 and at each shock's argmax over Q1..40.

**Computed per shock** (all in the wage equation's own FRACTION/q units; deviation constants cancel in a run1−run0 difference — stated, not assumed):
- `C(q) = au_w_slack · dv(AU_U_GAP)(q−1)` — the carried term (`pval('au_w_slack')`, never typed).
- `O(q) = −kappa_w/100 · Σ_{j ∈ 12 non-u, non-piQ} coef_j · bridged_dv_j(q−1)`, bridges exactly §0's column (the `AU_G_GAP` term is included and must measure **identically 0** — a frozen varexo; that is control NC-F, a control that can be seen to fail).
- `N(q) = C(q) + O(q)`; `R(q) = O(q)/C(q)` **with sign** (REINFORCING if `R > 0`).
- **PE wage bound** (disclosed as partial-equilibrium): impact `100·O(q)` pp/q, and the own-lag-cumulated `100·O(q)/(1 − au_w_pac_L1)` pp/q, `au_w_pac_L1` read by `pval`.
- **PE CPI bound** (INFORMATIONAL): the PE wage bound × the price host's ULC loading, READ from `prices_block_report.txt` (`au_pq_ulc_sr`), with the `/100` on `AU_PIW_GAP` written out. Never typed.
- The per-term table at the argmax quarter (13 rows), so the driver of `O` is named, not inferred.

**PRE-STATED MATERIALITY BAND (written before the run).** **LIVE** if EITHER: (i) `max_q |O(q)| ≥ 0.10 · |C(q)|` at the certified quarter `cert_q` of ANY scored leg the wage curve reaches (`cpi_inflation_qtr_pp`, `cpi_inflation_yy_pp`, `consumption_pct`, `unemployment_rate_pp`, `unemployment_gap_pp`) on ANY probed shock; OR (ii) the cumulated PE wage bound `≥ 0.01 pp/q` at any `q ≤ 40` on any probed shock. Otherwise **MEASURED OMISSION**: no LIVE stage, the omission is disclosed with its numbers, `coverage_map_pin.txt:762` and `:153` are rewritten from "recorded, not licensed" to "**MEASURED**, magnitude X", the ledger row closes by disclosure, and 4b-M6 stays OPEN.

## §1 THE CHANGE (LIVE, conditional on §0b)

### `dd_twin/blocks/wages.mod` (7 edits; the coder grep-counts each anchor = 1 before editing)
| # | anchor (verbatim, whole line) | becomes |
|---|---|---|
| 1 | `AU_RW_L` (in the `var` list, `:78`) | that line, then `AU_PV_U` |
| 2 | `AU_U_GAP` (in the `varexo` list, `:85`) | that line, then the 12 new foreign reads: `AU_G_GAP AU_S_GAP AU_S_GAP_LAG AU_YHAT_NM AU_QM_GAP AU_YHAT_NMK_GAP AU_YHAT_DW_GAP AU_I_GAP AU_PI_GAP AU_YHAT_US AU_PI_M AU_DPCOM` (one per line) |
| 3 | `au_w_slack` (in the `parameters` list, `:101`) | `au_w_kappa` and `au_pi_ss` |
| 4 | `au_w_slack   = -0.0018;` (`:117`) | `au_w_kappa  = 289.8781;` and `au_pi_ss    = 0.625;`   *(placeholders; both OVERWRITTEN by `wages.m`)* |
| 5 | `  + au_w_slack*AU_U_GAP(-1)` (`:164`) | `  - au_w_kappa*(AU_PV_U/100)` |
| 6 | insert immediately before `  // PRODUCTION'S WAGE PHILLIPS CURVE (au_pac.mod:2707), fraction/q. Not a PAC host: no` (`:158`) | the `[name='AU_PV_U']` comment block + equation (below) |
| 7 | header lines `:30-32` (the `au_w_slack` map entry and "the other eleven belief loadings are the belief-architecture row") | `[superseded 2026-09-05, row 4a-B3]` restatement + the new map line |

**The equation, exactly** (plain identity, no PAC grammar; LHS a bare variable; every scale factor VISIBLE on the variable; `AU_PV_U` read at **t** by the host because production reads `pv_u_gap` at **t**, while every regressor inside sits at `(-1)` because production's do):
```
  [name='AU_PV_U']
  AU_PV_U = -0.002509161331*AU_G_GAP(-1)
          - 0.000009974103*(AU_S_GAP(-1)/100)
          + 0.000119938592*(AU_S_GAP_LAG(-1)/100)
          - 0.016875699368*AU_YHAT_NM(-1)
          - 0.000238230171*AU_QM_GAP(-1)
          - 0.000363464884*AU_YHAT_NMK_GAP(-1)
          - 0.000580137262*AU_YHAT_DW_GAP(-1)
          + 0.001151323567*AU_I_GAP(-1)
          - 0.000092105146*AU_PI_GAP(-1)
          + 0.063269927274*(AU_U_GAP(-1)/100)
          - 0.001616209902*(AU_YHAT_US(-1)/100)
          - 0.000002229259*(AU_PI_M(-1) - au_pi_ss)
          - 0.000000694578*(100*AU_DPCOM(-1));
```
Comment block must state: the object, `β_w = 0.98`, weight 0.02, **no anchor passthrough**; SS-exact deviation form (`AU_PV_U → 0` at SS); the five bridges and the ASSERTED ABSENCE of a bridge on the other eight; `piQ` refused with its mass (0.000124 %) and DATA ground; the live-vs-belief substitution INHERITED from `AU_PV_YH`; that the `b_u_gap` term reproduces the retired `au_w_slack*AU_U_GAP(-1)` **exactly** (with the arithmetic); that `pv_u_gap_mce` is row 4b-M6's and untouched; that `chi_i10y_pv = 0` so `i_10y` is unaffected.

### `dd_twin/blocks/wages.m`
| # | anchor | change |
|---|---|---|
| A | after `pv_bu = str2double(pv_tok{1});` / its assert (`:37-38`) | parse **all 14** coefficients from `pv_line` into ONE table `r4b3_names/r4b3_coef/r4b3_bridge`; assert `numel == 14`, that `piQ` is the only unmapped name, and that the parsed `b_u_gap` value `== pv_bu` (so the retired map and the new literal cannot disagree) |
| B | immediately after edit A (still **before** `dynare('wages',…)` at `:104`) | the contiguous row-4a-B3 block: C1 (first/last finite date of all 13, printed BEFORE anything is built, + launch assert), the `h4b3 → dbase.AU_PV_U` history, C2 (whole-series law sweep), C3 (sd), C6 (hand evaluation at 3 dates), C-EQ. Uses `pprod('pi_ss_au')`, never `pval` (pre-compile) |
| C | `'au_w_slack',  -kappa_w * pv_bu * 1e-4, ...` (`:94`) | `'au_w_kappa',  kappa_w, ...        % 1:1; the /100 is VISIBLE in wages.mod` |
| D | after `set_param_value('au_g_km', …)` (`:118`) | `set_param_value('au_pi_ss', pprod('pi_ss_au'));` |
| E | `slack_ok = pval('au_w_slack') < 0;` (`:123`) | `slack_ok = pval('au_w_kappa') > 0;` + C-EQ2: the compiled `b_u_gap` loading × `−au_w_kappa/100/100` equals the OLD `au_w_slack` to 1e-15 |
| F | report lines `:182`, `:216-219`, `:224-225` | rewritten; the "DISCLOSED LIMIT … own-state PV coefficient only" paragraph becomes `[superseded 2026-09-05, row 4a-B3]` + the new `=== LADDER ROW 4a-B3 ===` block (14 coefficients as compiled, mass table, `sd(AU_PV_U)` beside `sd(AU_U_GAP)`, C1–C8 verdicts, the probe's measured `R` re-quoted) |
| G | `cherrypick('wages', …, {'AU_WAGE_PC', 'AU_RW_L', 'AU_WAGE_TARGET', 'AU_W_O'}, false);` (`:247-248`) | add `'AU_PV_U'` (RULE 15 — a new equation's name goes in the cherrypick list in the SAME edit) |

**The history (edit B)** — generated by its own law from the launch quarter, **NaN wherever any lagged input is NaN**, never flat-filled, never carried:
```matlab
h4b3 = <the 13 terms evaluated at t-1 with the SAME /100, *100 and deviation forms as the .mod,
        coefficients from r4b3_coef — ONE table shared with the .mod-vs-table check C5b>;
h4b3(~all(isfinite(<the 13 lagged inputs>),2)) = NaN;
dbase.AU_PV_U = dseries(h4b3, dbase.dates(1), 'AU_PV_U');
```

### Other live files reading the retired name (**the A2 lesson: grep the probes, not the committed default**)
| file | site | change |
|---|---|---|
| `dd_twin/gates/pf_gates_twin.m` | `:256` comment, `:282` `pv_('au_w_slack')*dev(iUG)` | **MUST** be re-pointed to `pv_('au_w_kappa')*dev(iPVU)/100` with `iPVU` the `AU_PV_U` index — this file runs in `run_pf_battery.m:27`; left unedited it ABORTS the PF battery (clause 1) |
| `dd_twin/probes/fragility_probe.m` | `:107` name list | `'au_w_slack'` → `'au_w_kappa'` |
| `dd_twin/probes/brake_loop_probe.m` | `:34, :41, :56-59, :108, :124` | `SLACK = {'au_w_slack'}` → `{'au_w_kappa'}`; the multiplier family's meaning is preserved (it scales the whole slack channel, which is now the PV) — restate in the header, do not re-argue rule E/F |
| `dd_twin/probes/brake_strength_probe.m` | `:46` | same |
| `dd_twin/model/build_joint_mce.m` | — | **no `au_w_`/`AU_WAGE` reference** [stated, grep]; no edit. Disclose in `wages.mod`'s comment that the MCE build inherits the backward literal and that `pv_u_gap_mce` is 4b-M6's |

**Name collisions (Check D, both ways).** `AU_PV_U`: the shipped joint model carries exactly one `AU_PV_*` name, `AU_PV_YH` (`consumption_joint.mod`, 4 occurrences) — neither is a substring of the other [stated]. `AU_PV_U` is **not** a substring of `AU_U_GAP` and `AU_U_GAP` is not a substring of `AU_PV_U` [stated]. FORWARD HAZARD: row 3.2's `AU_PV_I_UIP` and row 3.1's `AU_PV_I` (both currently absent — Phase 3 PARKED) do not contain `AU_PV_U`; every regexp written here uses word boundaries. `au_w_kappa`: no `au_w_*` parameter in `wages.mod:94-111` is a substring of it and it is a substring of none — the coder re-runs the both-ways check against the **whole joint parameter list**, not just this block. `au_pi_ss` is already declared in `policy.mod:119`, `financial.mod:197`, `fiscal.mod:208` at 0.625 and `build_joint` dedupes (param 738 today) — if it refuses a fourth declaration, the fallback name is `au_w_pi_ss` (substring-safe both ways; `au_pi_ss` is not contiguous inside it). ⚠ `prices.mod:615-616` records why `au_piss_au` exists — do not reuse that name.

## §2 PREDICTIONS (LIVE stage; bands marked ⧗ are FILLED FROM THE PROBE before the LIVE prereg is signed)

| # | prediction | what else would produce this number | kill / action |
|---|---|---|---|
| P1 | `endo 372 → 373 (aux 66) \| exo 122 \| param 738 → 738`; `mod_sha1` changes | `param 737` ⇒ `au_pi_ss` did not dedupe; `param 739` ⇒ `au_w_slack` not retired; `exo 123` ⇒ a new residual or `AU_G_GAP` was not already an exo | a different triple ⇒ Check S first, STOP |
| P2 | compiled `consumption_joint.mod` carries the 13-term `AU_PV_U` law AND `- au_w_kappa*(AU_PV_U/100)` inside `AU_WAGE_PC`; `au_w_slack` appears **0** times | a cherrypick omission — §8.1, **byte-identical to a "0 of 145 legs" outcome**; C-Q (the compiled grep) and C3 (`sd(AU_PV_U) > 0`) are the controls that separate them | absent ⇒ STOP |
| P3 | PILOT ALL PASS; BGP walls 0.013/0.022/0.020; mint files **stamps-only**; `rangeOLS` byte-equal to L35R; `au_wage_tar_const`, `au_w_o_drift`, `au_w_o_ar_L1` reproduce to 1e-10; D2's C1–C5b all PASS | a moved BGP wall also follows from a missing `/100` — C3's sd band and C6 separate | a moved range / failed OLS reproduction ⇒ STOP (clause 4) |
| P4 ⭐ | the wage-inflation path moves by the probe's measured `O(q)` to within the PE bound's own slack: impact ⧗, peak quarter ⧗, band ⧗ (from `P4B3`, ±3× the PE bound, disclosed as a PE-derived band) | a move far outside the PE bound means a general-equilibrium loop (wage→ULC→price→policy→demand→u_gap) is amplifying — that is expected and is DISCLOSED with its sign, not a kill | outside 10× the PE bound ⇒ RECORDED + re-verified, not a kill |
| P5 | **no scored leg is a wage leg** — `equivalence_legs.csv` has 16 legs × 9 shocks + `eps_ibar_us`, and the 16th is `gdp_deflator_inflation_qtr_pp` (NULL) [stated]. Every move reaches the scored legs through ULC→`AU_PQ_NM`→CPI→policy and through `AU_RW_L`→employment/consumption. Named legs expected to move most: `cpi_inflation_qtr_pp`, `cpi_inflation_yy_pp`, `policy_rate_*`, `consumption_pct`, `unemployment_*` on every shock | a CPI move with the unemployment legs frozen would mean the wage→price hop fired but the price→demand hop did not — read `AU_PIW_GAP` in the report | — |
| P6 | LIVE: **≥ 100 of 145 legs move** | "0 of 145" = §8.1 (P2's failure) | < 40 legs ⇒ STOP |
| P7 ⭐ clause 1 | PF every host **OWN**; `AU_PQ_NM` own ≈ 1.58e-2 ± 1e-3; `AU_IH` 0.175 ± 0.03; `AU_IB_NM` ∈ [0.005, 0.08]. Mechanism: `AU_PV_U` → a LEVEL on the no-shock PF path (every regressor tends to a constant), SS 0, no new drift | a drift past the band says a regressor is not converging — R9's class, recorded | any own-rate **REFUSAL** on ANY host ⇒ clause 1 REVERT |
| P8 | Check H: `AU_PV_U` a NEW residual-free row, CLEAN (~1e-15), no pin row; ZIMIC ceilings UNCHANGED | a non-clean row = `wages.m`'s table and `wages.mod` disagree (C5b's job) | H non-clean ⇒ clause 5 (fix the construction, never the pin) |
| P9 | coverage **157 → 158**; `coverage_map_pin.txt:762` `pv_u_gap` ABSENT → **PARTIAL** (inheriting `AU_PV_YH`'s live-vs-belief adjudication) or PORT — **either way +1**; `:153` `pi_w` **STAYS PARTIAL** with its ground REWRITTEN: the two grounds it names both close (D2 closed the mspill, this closes the PV), and two DIFFERENT grounds remain — `dln_prod` SUBST (`:760`) and `ln_rw_level`/`AU_RW_L` SUBST (`:154`), both read DIRECTLY by `AU_WAGE_PC`, which `:102`'s rule demotes [inferred from the pin file's own rule; **this is a pin adjudication, not a model claim** — if the orchestrator reads `:102` otherwise, record it, never tune]. SUM 377. Check BR **+5** bridge rows (`AU_S_GAP`, `AU_S_GAP_LAG`, `AU_U_GAP`, `AU_YHAT_US`, `AU_DPCOM`) | 159 would mean `pi_w` was promoted — it must not be | 157 or 159 ⇒ re-read the pin rule before writing |
| P10 | TOTALGAP 107 ± 5 / INSIDE 18 ± 4, every move ATTRIBUTED to the wage→ULC→price chain or to `AU_RW_L`; Check Z no unadjudicated growth. ⚠ the compile-to-compile floor (§1.-305) enters only through phase-unbound Q200 legs; a ±1 move there is not attributable to this stage | an unattributable INSIDE fall is clause 2 | clause 2 REVERT |

**P4b — THE FRAGILE PAIRS, STATED BEFORE THE DATA** (from today's `dd_twin/parity/biphasic_legs.csv`, L35R vintage). Pairs with lobe ratio **≥ 0.95** — **exactly one pair, both members**:
- `eps_g/unemployment_rate_pp` ratio **0.977521**, `t1b_sign_ok = 1`, label (none), `twin_at_cert_peak −0.123106` vs cert `−0.31466 @Q5`.
- `eps_g/unemployment_gap_pp` ratio **0.977521**, `t1b_sign_ok = 1`, label (none), `twin_at_cert_peak −0.112044` vs cert `−0.384994 @Q6`.

Watched, below 0.95 but on this chain (ratio, `t1b_sign_ok`, label): `eps_s/policy_rate_ann_pp` and `_qtr_pp` 0.940128, **1**, T1:LOBE-ORDER; `eps_ustar/consumption_pct` 0.914808, **1**; `eps_g/imports_pct` 0.899308, **1**, T1:LOBE-ORDER; `eps_wdr/dwelling_investment_pct` 0.894794, **1**, T1:LOBE-ORDER; `eps_g/consumption_pct` 0.890676, **0**; `eps_c/real_exchange_rate_pct` 0.882043, **1**, T1:LOBE-ORDER; `eps_tot_perm/unemployment_rate_pp` and `_gap_pp` 0.883796, **0**; `eps_g/exports_pct` 0.811287, **0**; `eps_pop_bar/consumption_pct` 0.869669, **0**. The former R8 leg `eps_pibar_au/real_exchange_rate_pct` is `t1b_sign_ok 0`, label T1:INVERTED, lobe ratio NaN — **the R8 block is EMPTY (§1.-323)**, so it is now scored like any other leg.

**Under the refined 3(b) an `INVERTED` label kills only if `t1b_sign_ok` changes 1 → 0.** Every pair listed with `t1b_sign_ok = 0` today therefore cannot be killed by a NEW `INVERTED` label; every pair with `1` can be, and the two `eps_g/unemployment_*` rows are the ones this stage most directly loads (the wage curve's slack term is the chain that sets them).

## §3 CONTROLS (each traceable to the line that computes its verdict; each able to be SEEN TO FAIL)

**Probe `P4B3`.** **PC0** dbase pre-flight (`cq16:44-73` idiom): the 13 regressors present, tail spread ≤ 1 quarter; ABORT otherwise. **PC1** compiled-equation scan: the shipped `AU_WAGE_PC` printed VERBATIM from `consumption_joint.mod` and `au_w_slack` matched by word boundary — a missing leg is a visible FAIL, not a silent zero. **PC2** wage-equation identity: reconstruct `dv(diff(log(AU_W)))` from its seven compiled legs on each shock; `max|resid| ≤ nfloor` with `K` derived from the compiled coefficients. **PC3** NC-F: the `AU_G_GAP` term measures **identically 0** (frozen varexo) — a nonzero value means the frozen set moved. **PC4** self-test: dropping the `b_yhat_nm` term breaks `O` by exactly that term (the `cq16:169-174` idiom). **PC5** bridge unit check: `sd` of each bridged input printed, and the 13 terms' contributions printed at the argmax so the driver is NAMED. **PC6** scope: `git status --short dynare` empty and `dd_twin/model` unchanged by the run.

**LIVE `L37A`.** **C1** ranges: first/last finite date of all 13 regressors printed **before** anything is built, plus `assert(r4b3_launch <= <the wage host's own first finite index> + 4)` — fails on the L25A/L25B class; STOP and re-scope, never a silent shortening. **C2** whole-series law sweep: the history satisfies the literal at **every** finite index to 1e-12, evaluated independently of the generator, over the **whole series** — not the range the build loop wrote; NaN pattern asserted = "NaN wherever any lagged input is NaN". **C3** unit class: `sd(AU_PV_U)` printed beside `sd(AU_U_GAP)` and `sd(AU_YHAT_NM)`, asserted `> 1e-8` (dead-channel guard, Check J class) and `< 1` (a 100× bridge error). **C4** no OLS moved: `ok`, `rangeOLS` `isequal` to L35R's; the three estimated values reproduce to 1e-10 by regexp of the previous report. **C5 (the owed C5 control, PREREG_3_1 §5 clause 4's debt):** the 14 coefficients recomputed in MATLAB from `dynare/aux/build_pv_var.m`'s own formula — `h = (1−β_w)·e_{u_gap}'(I − β_w Φ)^{-1}Φ`, `Φ` from the `esat_consumption` companion, anchors zeroed (`:77`), **no anchor add-back** (`objs` row `'pv_u_gap'` has `anch = ''`) — asserted equal to the compiled literal to 1e-12, with the parser keying the deviation-form pairs (`piQ`, `pi_m`) by `devss` name, not by position. This is the only control that catches a transcription error that happens to reproduce the right sign. **C5b** the `.m` table vs the compiled `.mod`: `r4b3_coef` asserted 1e-12 against the coefficients parsed back out of `consumption_joint.mod`. **C6** hand evaluation at three dates (first finite, mid, last) to 1e-12 with all 13 contributions printed at one. **C7** bridges VISIBLE in the compiled model: regexp for the five bridged forms and the deviation pair; asserted ABSENT on the other eight. **C-EQ** the equality of the carried term: `−au_w_kappa·0.063269927274·(1/100)·(1/100)` equals the retired `au_w_slack` to 1e-15, and the shipped model's `au_w_slack` value is read from `wages_block_report.txt` (L35R) rather than typed. **C8** retirement complete: `grep -c 'au_w_slack'` = 0 in `wages.mod`, `wages.m`, `consumption_joint.mod`, `pf_gates_twin.m`, `fragility_probe.m`, `brake_loop_probe.m`, `brake_strength_probe.m`. **C-Q** the §8.1 compiled grep (both the law and the host term present; `check_cherrypick.py`). **C-W** the wage leg's values at the certified quarters of the five wage-reachable scored legs printed BEFORE and AFTER, from the reports, not from memory. **C-D2** D2's C1–C5b re-print unchanged. **C-F** Check B stamps-only; Check F frozen set unchanged. **C-BR** the five bridge rows registered. **C11** `diff_legs.py` vs `BEFORE_4_B3` with every fragile pair's `t1b_sign_ok` before/after **plus the orchestrator's whole-table 1 → 0 sweep** (not just the listed pairs).

## §4 KILL CLAUSES — WRITTEN BEFORE THE BATTERY

1. `PILOT GATE` not ALL PASS / any BGP wall / a PF wall set regresses / any PF exhibit ABORTS / **an own-rate REFUSAL on ANY host** / `fx_ok` false in any regime (R10-P's wall form, in force) ⇒ REVERT (restore `wages.mod`, `wages.m`, `pf_gates_twin.m`, the three probes from `snapshot_pre_4a_B3/`; full restore battery). An abort in this stage's OWN instrument code on a non-pinning call is diagnosed and re-run under this prereg with an addendum; an abort in `pf_termpe`'s classification is clause 1.
2. Check Z grows unadjudicated, or TOTALGAP/INSIDE worsens AND is unattributable ⇒ REVERT.
3. ⛔ Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT (on a net-positive count too), with these pre-registered qualifications:
   - ⚖ **R8 (§1.-288):** *"a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit."*
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill. ⚖ **Refined at §1.-299 (2026-09-03, carried FORWARD from row 2.5's revert, not applied backward): a `T1:INVERTED` label is a clause-3(b) kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class — pinned OPEN with both lobes' numbers, not a kill.**
   - **THE R8 BLOCK IS EMPTY AT THIS STAGE (§1.-323).** It does not empty *at* this row — it was already emptied by register entry. The R8 sentence is pasted above because clause 3 carries it verbatim, but **it exempts no leg here**: `eps_pibar_au/real_exchange_rate_pct` is scored like any other leg, and its protection now comes only from 3(b) (its `t1b_sign_ok` is already 0, so a 1 → 0 change is impossible; its lobe ratio is NaN, so whether the FRAGILE path applies is an adjudication for §5, not a licence granted here).
4. Any control (probe PC0–PC6, live C1–C11) fails ⇒ **STOP**.
5. Check H disagrees with any residual-free identity this stage touches (`AU_PV_U` — new), or a ZIMIC ceiling moves ⇒ **fix the construction, never the pin**.

**NOT PROPOSED:** `pv_u_gap_mce` (row 4b-M6, stays OPEN); `chi_i10y_pv` (0 since §1.-57 — not re-opened); `kappa_w`, `lambda_w`, `beta_w`, `lambda_rw_lvl = 0.055`, `gamma_w = 0` (all READ, never re-fitted); the `b_*` insulation (Design II); the `AU_RW_L` deflator (PQ1); `dln_prod`'s substitution; block order; any coefficient tuned toward any band. **`kappa_w`'s own derivation (`289.8781 = 34.32 / λ_companion`, `:1210-1214`) rests on the companion's `pv_u_gap`-on-`u_gap` slope — porting the full literal does NOT re-open that calibration and this stage does not touch it; whether it SHOULD be revisited once the other 12 loadings are live is a question for the principal (it would be ruling R15) and this spec stops there.**

## §5 APPLY LIST
1. **PROBE first**, tag `P4B3`: `dd_twin/probes/p4b3_pv_u_gap_probe.m` + `run_p4b3_probe.m` (new, read-only), report `dd_twin/probes/p4b3_pv_u_gap_report.txt`. Verdict token `P4B3: MEASURED — LIVE` or `P4B3: MEASURED — OMISSION IMMATERIAL`.
2. If LIVE: `snapshot_pre_4a_B3/` (`wages.mod`, `wages.m`, `pf_gates_twin.m`, `fragility_probe.m`, `brake_loop_probe.m`, `brake_strength_probe.m`, `coverage_map_pin.txt`, `coverage_pin.txt`, `equivalence_pin.txt`, `identity_history_pin.txt`, `unit_bridges_pin.txt`) at HEAD; **BEFORE csvs** `equivalence_legs_BEFORE_4_B3.csv` + `biphasic_legs_BEFORE_4_B3.csv` copied after L35R, before any edit.
3. Landing battery **`L37A`** → pins/RDP → closing **`L37B`**.

## §6 DOCS
Register §1.-327 (the probe's measurement, or the landing/revert). Ledger row **4a-B3** closed by DISCLOSURE (probe-only path) or LANDED/REVERTED. Addendum **A1.27**. `coverage_map_pin.txt:762` and `:153` rewritten in the same commit as the model edit. Row **4b-M6** (`pv_u_gap_mce`) stays **OPEN** as the MCE analogue and is named as such in both files.

---

**Files read for this spec (absolute paths):** `/Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/wages.mod`, `/Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/wages.m`, `/Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/belief_core_dbase.m`, `/Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/consumption.mod`, `/Users/davidstephan/Documents/AUSPAC/dd_twin/run_pilot.m`, `/Users/davidstephan/Documents/AUSPAC/dynare/au_pac.mod`, `/Users/davidstephan/Documents/AUSPAC/dynare/aux/build_pv_var.m`, `/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_3_1_AU_PV_I.md`, `/Users/davidstephan/Documents/AUSPAC/dd_twin/probes/cq16_sgap_legs_probe.m`, `/Users/davidstephan/Documents/AUSPAC/dd_twin/aux/coverage_map_pin.txt`, `/Users/davidstephan/Documents/AUSPAC/dd_twin/parity/biphasic_legs.csv`, `/Users/davidstephan/Documents/AUSPAC/dd_twin/parity/equivalence_legs.csv`.

**Two findings the coder must not skip.** (1) `dd_twin/gates/pf_gates_twin.m:282` reads `pv_('au_w_slack')` and runs inside `run_pf_battery.m:27` — retiring the name without editing that line ABORTS the PF battery, which is the PREREG_3_1 ADDENDUM A2 failure shape exactly. (2) `wages.m` constructs **none** of the 13 regressors, so the ADDENDUM A1 ordering defect cannot recur — but C1 asserts it rather than trusting this sentence.
