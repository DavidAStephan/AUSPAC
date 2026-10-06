# STAGE SPEC — LADDER ROWS 4b-M8 (S3) + 4b-M9 (S4), TWO PROBES, ONE INSTRUMENT — analyst (Opus), 2026-09-04
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin after L29A: endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63 | written: 2026-09-04 -->
<!-- Working artefact of research/model_build/dd_twin_port/WORKFLOW_dd_twin_ECB_LADDER_TIERED.md stages S3/S4. Both: NO model change, NO full battery, NO kill clauses on legs; each stops on a failed control. twin_baseline.m is NOT edited. -->

Files read: `dd_twin/probes/pf_price_host_rate_probe.m` (in full) and its report; `dd_twin/parity/twin_baseline.m`; `dd_twin/model/pf_termpe.m`, `pf_own_rate.m`, `pf_exhibit_setup.m`, `pf_map_twin.m` (head); `dd_twin/blocks/dwelling.mod:422-457,560-589`; `dd_twin/blocks/prices.mod:1212-1232`; `dd_twin/model/consumption_joint_mce.mod:2095-2171`; register §1.-292/§1.-295; `WORKFLOW_STATUS.md` rows 4b-M5/M8/M9 + §8 R9.

## §0 THE OBJECT

### 0.1 The one instrument both stages inherit `[stated]`
`pf_exhibit_setup(T=200)` (`pf_exhibit_setup.m:59-110`) → `build_joint_mce`, compile backward, `twin_baseline(2T=400)` **at its defaults** (`res_carry=hosts`, `res_window=12`, `res_decay=1`, `trend=true`, `eff_regime=rba`, all five `*_mode=bgp` — the resolved set comes back as `S.bdesc` and is PRINTED, never typed), compile MCE, `pf_map_twin`, ramp T → ramp 2T → `pf_solve_fp` = the converged 2T no-shock PF path `S.oo2T0`. `Y = S.oo2T0.endo_simul(:, S.mlP+(1:Tn))` (`:91`) is Q1..Q400.

**Classifier window, one definition, used by both stages, never re-derived:** `w = round(0.25*Tn):round(0.50*Tn)` = **100:200 on the DIFF index** (`pf_own_rate.m:58`). `gObs = mean(diff(TARGET)(w))`, `gOwn = mean(diff(TREND_HALF)(w))`, `gapdrift = gObs − gOwn`, `dist = |gapdrift|/GAPW`, `GAPW = 0.45*au_pi_ss/100 = 2.8125e-3` at `au_pi_ss = 0.625` (`pf_own_rate.m:54,65-74`). Four normalisations travel in that table and are not interchangeable (`pf_termpe.m:111-115`): `gObs/gOwn/gR/gN` are DRIFTS in log points/q; `p` is a fraction of the TYPED gap; `dist` is the gap-drift over the GAP WALL; `spread` is a RATIO of the trend half's window drifts.

### 0.2 S3's object — the dwelling target, leg by leg `[stated]`
Live target, compiled `consumption_joint_mce.mod:2099` (source `dwelling.mod:456-457`):
`AU_IH_TARGET = AU_IH_O + au_ih_uc*AU_UC_H_GAP(-1) + AU_HD_GAP(-1)*a_ih_hd_w + au_ih_ph*AU_PH_GAP(-1) − au_ih_pnew*(AU_P_IH_L(-1) − AU_P_C_L(-1))/100;`

| leg | unit class | base convention | steady state | drift on a nominally coherent path |
|---|---|---|---|---|
| `AU_IH_O = res_AU_IH_O + au_dwl_tar_const + au_dwl_scale*AU_ELS_L(-1)` (`:2097`) | FRACTION (log level) | the host's TREND HALF (`pf_termpe.m:59-63`) | drifts at `au_dwl_scale*gR`; measured `gOwn = 5.5602e-3 = gR` ⇒ `au_dwl_scale = 1` `[inferred, probe asserts]` | `gR` |
| `au_ih_uc*AU_UC_H_GAP(-1)` (`dwelling.mod:586-589`; two `/100` bridges, production's own) | FRACTION | gap, SS 0 | 0 | 0 |
| `a_ih_hd_w*AU_HD_GAP(-1)` (`supply.mod:414`) | FRACTION | gap, SS 0 | 0 | 0 |
| `au_ih_ph*AU_PH_GAP(-1)` (`dwelling.mod:575`, reverted by `−au_lambda_ph` in `:565`) | FRACTION | gap, SS 0 | 0 | 0 |
| `−au_ih_pnew*(AU_P_IH_L(-1) − AU_P_C_L(-1))/100`, `au_ih_pnew = 0.1735616` READ `[stated §1.-295(2)]` | PERCENT levels → `/100` = the ONE visible bridge → FRACTION | `AU_P_IH_L` ECM-ZERO-AT-LAUNCH (`prices.mod:1219-1222`); `AU_P_C_L` LAUNCH-ZERO (`:1227-1232`) | both SS 0 in production | **NOT zero unless `pi_ih = pi_c`** |

**The exact arithmetic of the regressor** `[stated from the two compiled laws]`: `AU_P_IH_L = au_piss_au + AU_P_IH_L(-1) + AU_PI_IH − AU_PIBAR` (`:2167`), `AU_P_C_L = au_piss_au + AU_P_C_L(-1) + AU_PI_C − AU_PIBAR` (`:2171`). Differencing, **`au_piss_au` and `AU_PIBAR` cancel exactly**: `d(AU_P_IH_L − AU_P_C_L) = AU_PI_IH − AU_PI_C` (PERCENT/q) ⇒ leg drift `= −au_ih_pnew*(AU_PI_IH − AU_PI_C)/100` per quarter.

**Today's margin `[stated, L29A]`:** `pf_termpe: AU_IH (AU_IH_TARGET) gObs +5.0738e-03 own +5.5602e-03 [AU_IH_O] -> OWN (gap-drift 0.173 of the wall)`. So `gapdrift = −4.864e-4`, `|gapdrift|/2.8125e-3 = 0.173`. **Before row 2.3b the same number was `−5.8556e-6` (0.002)** (`pf_price_host_rate_probe_report.txt:29`).

**Data regressors / OLS ranges:** none. `AU_PI_IH`'s own ECM anchors `AU_P_IH_L` to `AU_P_IH_STAR_L = au_pih_wq*AU_P_QNM_L + (1−au_pih_wq)*AU_P_M_L` (`prices.mod:1226`) — **not** to `AU_P_C_L`, which is why the differential can carry a permanent drift.

**What S3 does not change:** nothing. Row 2.3b is LANDED (§1.-295); `a_ih_pnew` is production's leg at its RAW value. S3 measures and writes one sentence.

### 0.3 S4's object — the `res_carry='hosts'` carry set `[stated]`
`twin_baseline.m:276-314` names the eleven explicitly; `X0(:, startsWith(exon,'res_')) = 0` first (`:117`), then only these eleven columns are filled with `mean(trailing 12 quarters) * res_decay^k` (`:344-347`). **Every other `res_*` is already exactly zero under `'hosts'`, and zeroing all eleven IS `res_carry='none'`.** `'hosts_real'` = the same list minus `{res_AU_W, res_AU_PQ_NM}` (`:329`).

Constants at the L23B vintage (`report:82-92`, re-measured every run, never typed): `res_AU_HH_COR −6.7376e-3`, `res_AU_IB_M −8.1055e-2`, `res_AU_IB_NM −1.7284e-3`, `res_AU_IH −8.9559e-2`, `res_AU_X −6.6938e-2`, `res_AU_M +1.9836e-2`, `res_AU_G +7.1492e-3`, `res_AU_N +2.5237e-3`, `res_AU_PQ_NM −7.8453e-3`, `res_AU_W +1.8339e-3`, `res_AU_PQ_C −9.2944e-4`.

**The stale-vintage warning, load-bearing.** The report's A5 numbers (default excess `+7.2587e-3`, `hosts_real +6.7017e-3` = 7.7 %, `none +1.2352e-3` = 83.0 %) were measured on the **L23B** model with `AU_PQ_NM` own `1.3509e-2`. At L29A the price host's own rate is **`1.5734e-2`** ⇒ current excess over `gP = 6.25e-3` is ≈ **`9.484e-3`** `[inferred]`. **The stale numbers are comparators to disclose, never controls.**

## §1 THE CHANGE — two probe scripts, nothing else

**No file under `dd_twin/blocks/`, `dd_twin/model/*.mod`, `dd_twin/parity/` is edited. `twin_baseline.m` is NOT edited** — the leave-one-out is built probe-side by post-processing the innovation MATRIX the baseline returns (`pf_exhibit_setup.m:85-86` builds `Xall(2T × nx)` from `S.innov0`; `pf_map_twin.m:41` stores it as `a.Xall`, and the PF solve reads nothing else exogenous).

### 1.1 S3 — `dd_twin/probes/pf_ih_regressor_drift_probe.m` (+ `run_pf_ih_regressor_drift_probe.m`, report `pf_ih_regressor_drift_probe_report.txt`)
Idioms by line of `pf_price_host_rate_probe.m`: CWD assert `:32`; `global M_ options_ oo_` `:33`; `root/report/fid/frep` `:34-37`; windows `:42-48`; `S = pf_exhibit_setup(T, [])` `:56` (**no `bwfn`**); `Y` `:91`; `pv`/`getP`/`hasP` `:97-99`; the term-by-term block `:196-217`; `drift_stats` `:420-427`; `fclose`+`type` `:416-417`. Wrapper in the `run_pf_pereq_probe.m:1-14` shape, one `try/catch` printing `PF IH REGRESSOR DRIFT PROBE: ABORTED`.

**B1 — reproduce the classified row.** Print `S.d2T0.termpe_tbl` verbatim (the `:73-78` loop). `kIH = find(strcmp(S.binfo.hosts,'AU_IH'),1)`.
**B2 — the decomposition (the A3 idiom on `AU_IH_TARGET`).** Transcribe the five terms **from the live compiled line `consumption_joint_mce.mod:2099`**, not from this table. With `tt` the path columns matching the diff window (`:197` idiom), form per-quarter leg series `Lj(t)`, take `dLj = mean(diff(Lj)(w))` on the SAME `w`, and report per leg: `dLj`, its share of `gapdrift`, its four-window drift profile, its LEVEL at the four midpoints.
**B3 — the sustained rates.** `mean(AU_PI_IH(w))`, `mean(AU_PI_C(w))`, their difference, beside `AU_PIBAR`, `au_piss_au`, `100*dlog(AU_PQ_NM)`, `AU_PI_M`, `AU_P_IH_STAR_L`'s own drift (all `%/q`, `wstat` `:428-439`).
**B4 — the wall arithmetic.** Print `GAPW`; `|gapdrift|/GAPW`; the factor `GAPW/|gapdrift|`; the differential at which the pnew leg ALONE reaches the wall, `100*GAPW/au_ih_pnew` `%/q` — computed, never typed.

### 1.2 S4 — `dd_twin/probes/pf_hosts_loo_probe.m` (+ `run_pf_hosts_loo_probe.m`, report `pf_hosts_loo_probe_report.txt`)
One `pf_exhibit_setup(200, [])`; then `mlB = M_.maximum_lag` (safe: `pf_exhibit_setup.m:91` asserts the two models share it), `Binit` by the `:353-355` idiom, `Xall0` by the `:356` idiom. **Per row:** copy `Xall0`, zero the ONE named column, `a = pf_map_twin(S.enames, S.xnames, S.init, S.last, Binit, Xk, S.ishk, S.shock)`, then the A5 chain verbatim (`:309-324`): `pf_solve_ramp(T,...)` → `pf_solve_ramp(Tn,...)` → `pf_solve_fp(Tn, a, struct(...,'guess',oo_seed.endo_simul), S.binfo, 1e-4, 40)` inside `try/catch`; on a `pf_termpe` REFUSAL print the message verbatim (`:329`) and fall back to the ramp-seed drift (`:338-339`), labelling the row `REFUSED`. **No recompile per row.**

**Rows, in this order** (each `fprintf`-ed to stdout and to the report as it completes): `ALL` · `NONE-11` · `PAIR` (`res_AU_W`+`res_AU_PQ_NM`) · the eleven singles `res_AU_N, res_AU_HH_COR, res_AU_W, res_AU_PQ_NM, res_AU_IB_M, res_AU_IH, res_AU_X, res_AU_M, res_AU_G, res_AU_IB_NM, res_AU_PQ_C`. A probe-local `opts.only = {…}` subset option is permitted (`ALL` in every run).

**Columns per row:** dropped constant · `AU_PQ_TARGET gObs` · excess over `gP` · **share of the default excess removed** `= (gObs_ALL − gObs_row)/(gObs_ALL − gP)` (the `:340-341` normalisation) · CPI inflation `%/q` (`:321`) · anchor `mean(AU_PIBAR(w))` (`:322`) · `AU_IH` gap-drift from that row's `termpe_tbl` · `relres` · `OK/REFUSED/NOCONV`.

## §2 PREDICTIONS (stated before the run)

**S3** — drifts in log points/q, rates in `%/q`, `dist` as a fraction of the 2.8125e-3 wall.

| # | prediction | band | what else would produce this number |
|---|---|---|---|
| M8-P1 | the row reproduces: `gObs +5.0738e-3`, `gOwn +5.5602e-3`, `dist 0.173` | within 1e-5 / 0.005 | a different `res_carry` or `T` (C1 prints `S.bdesc`); a stale build |
| M8-P2 | **the pnew leg carries essentially all of the gap-drift** | **85 – 105 %**, central 98 % | the other three legs cancelling — C3's per-leg table separates; the pre-2.3b `−5.86e-6` (1.2 %) is the prior |
| M8-P3 | the three gap legs together | `\|Σ\| ≤ 6 %` of `gapdrift` (`≤ 3e-5`/q) | a gap not yet past the launch transient — the four-window profile decays |
| M8-P4 | `AU_PI_IH − AU_PI_C` sustained, **positive** | **+0.20 to +0.36 `%/q`**, central `100*4.864e-4/0.1735616 = +0.280` | reading `AU_PI_AU`/`AU_PQ` instead of `AU_PI_C` — C4 separates |
| M8-P5 | the identity `d(P_IH_L − P_C_L) = PI_IH − PI_C` | `< 1e-12` | a failure means the compiled laws are not the ones read |
| M8-P6 | `AU_PI_IH` sits near `AU_P_IH_STAR_L`'s own drift, NOT near `pi_ss` | within 0.10 `%/q` of the star's drift; ≥ 0.5 `%/q` above `au_pi_ss` | disclosed either way — the R9 mechanism |
| M8-P7 | **no leg is a LEVEL offset**: the pnew leg's drift is sustained across all four windows | spread/\|mean\| `< 0.30` | a leg still converging — the `cg_k` class (row 2.4c) |
| M8-P8 | the wall is **5.5 – 6.0×** today's gap-drift away, reached only if the differential grows to ≈ **1.62 `%/q`** | `GAPW/\|gapdrift\| ∈ [5.5, 6.0]` | the margin is a RATE, not an accumulation |

**S4** — shares in % of the CURRENT default excess.

| # | prediction | band | what else would produce this number |
|---|---|---|---|
| M9-P1 | `ALL` reproduces the setup's own default | `= S.d2T0.termpe_tbl(kPQ).gObs` to 1e-10; `gObs ≈ 1.5734e-2 ± 1e-4` | quoting the stale report (`1.3509e-2`) — C1 forbids |
| M9-P2 | `NONE-11` removes most of the excess | **72 – 92 %** (L23B comparator 83.0 %) | wrong columns zeroed — C2 pins against `twin_baseline('none')` |
| M9-P3 | `PAIR` removes little | **2 – 15 %** (comparator 7.7 %) | C2 pins against `'hosts_real'` |
| M9-P4 | the **largest single** share is a REAL-side residual (`res_AU_N` or `res_AU_HH_COR`), per §1.-292(4) | largest single ≥ **20 %**; both together ≥ 30 % | the LARGEST constant (`res_AU_IH`) is not the largest effect — the table prints both |
| M9-P5 | **non-additivity**: `Σ(11 singles) ≠ NONE-11` | `\|Σ − NONE-11\| ≥ 5 pp` | a linear system (`< 1 pp`) is itself the finding; a probe applying the same drop each row is byte-identical to perfect additivity — **C3 separates** |
| M9-P6 | at least one row hits a `pf_termpe` REFUSAL or a spread-wall profile | 0 – 3 rows | the refusal text is printed verbatim |
| M9-P7 | `AU_IH`'s gap-drift moves on the rows that move CPI (the S3 link) | reported, no band | — |

`mod_sha1` unchanged; no mint file; no Check H row; no leg CSV written; no pin re-pinned. **Do not report "0 of 145 legs"** for either row — nothing is scored, and the control that separates that from §8.1's failure mode is that neither probe opens the battery at all.

**P4b — fragile pairs: not applicable, stated so.** Neither probe scores a leg or writes `biphasic_legs.csv`; clause-3 machinery does not run.

## §3 CONTROLS (each traceable to the line that computes its verdict; each able to be SEEN TO FAIL)

**S3**
| id | assertion | computed at | seen to fail by |
|---|---|---|---|
| **M8-C1** | the baseline is the shipped one: `S.bdesc` printed field by field (`:60-70`) and `res_carry=hosts`, `res_window=12`, `trend=true` asserted | after setup | pass `struct('res_carry','none')` → fails |
| **M8-C2** | **the sum control**: `max_t \|Σ legs − diff(AU_IH_TARGET)\| < 1e-10` over the WHOLE 400-quarter path | the `:216-217` idiom | drop one leg / omit the `/100` → fails |
| **M8-C3** | the legs' window drifts sum to `gapdrift` to `1e-12`; `gObs`/`gOwn` recomputed by `pf_own_rate(dT,dR,Tn,pss)` equal the shipped `termpe_tbl` row to `1e-12` | `pf_own_rate` called directly | a hand-derived window → fails |
| **M8-C4** | `max_t \|d(P_IH_L−P_C_L) − (PI_IH − PI_C)\| < 1e-12`, whole series | the two compiled laws | substitute `AU_PI_AU` for `AU_PI_C` → fails |
| **M8-C5** | every parameter READ with `pv` and PRINTED (`au_ih_pnew`, `au_ih_uc`, `a_ih_hd_w`, `au_ih_ph`, `au_dwl_scale`, `au_pi_ss`); `au_ih_pnew > 0` | before B2 | a typed value diverges on the next port |
| **M8-C6** | `au_dwl_scale*gR = gOwn` to `1e-12` | B2 | a future `AU_IH_O` leg → fails, correctly |
| **M8-C7** | nothing written outside `dd_twin/probes/`: `consumption_joint.mod` sha1 identical before/after | start and end | any `.mod` write → fails |

**S4**
| id | assertion | computed at | seen to fail by |
|---|---|---|---|
| **M9-C1** | `ALL` row `gObs` = `S.d2T0.termpe_tbl(kPQ).gObs` to `1e-10` — a fresh default run, not the stale report | first row | reuse the report's `1.3509e-2` → fails |
| **M9-C2** | **probe-side construction equals the shipped option**: `Xall0` with all eleven zeroed is EXACTLY (`max\|Δ\| == 0`) the `Xall` from `twin_baseline(Tn, struct('res_carry','none'))`, and with the pair zeroed EXACTLY `'hosts_real'`'s | two extra `twin_baseline` calls (`:290` idiom) at the top | zero one wrong column → fails |
| **M9-C3** | each row's `Xk` differs from `Xall0` in **exactly** the intended column set, those columns exactly 0, every other column bit-identical | per row, before `pf_map_twin` | apply the same drop twice → fails |
| **M9-C4** | the carry set is DISCOVERED, not typed: the `res_*` columns with any non-zero entry in `Xall0` number exactly 11 and equal the named list | after setup | a future host residual → fails, correctly |
| **M9-C5** | per row `d.relres < 1e-10` (the §1.-95 correctness test); a failing row is `NOCONV` and **its share is not quoted** | solver returns | `maxit=1` → fails |
| **M9-C6** | the classifier statistic is `pf_own_rate`'s from `d.termpe_tbl`, never re-derived | per row | a different window breaks C1 |
| **M9-C7** | no model file written; no `set_param_value`; no `build_joint_mce` override; both `.mod` sha1 identical before/after | start and end | any edit → fails |

## §4 KILL CLAUSES, STOP CONDITIONS, R8 STATUS

**A probe has no kill clauses on legs. Clauses 1–5 do not apply**: no leg is scored; no PF line is a wall here (S4 *deliberately induces* off-baseline PF paths — a `pf_termpe` REFUSAL on a counterfactual baseline is **the measurement**, not clause 1); no Check Z/H/identity is touched. **The R8 block is UNTOUCHED** — neither in force for these stages nor emptied at them.

**STOP conditions.** Any control FAIL ⇒ token `FAIL`, **no number quoted**. M8-C2/C3 fail ⇒ the decomposition is void; M8-C4 ⇒ the rate attribution is void; M9-C1/C2/C3 ⇒ every share is void; M9-C5 on a row ⇒ `NOCONV`, omitted from the additivity sum (reported as incomplete). Compile/solve abort ⇒ the wrapper's `catch` prints `…: ABORTED`. **Judge by the report token, never the exit code** (§1.-66).

**S3's decide statement, written before the run:** if the pnew leg accounts for **≥ 50 %** of the gap-drift **and** its sustained rate differential is R9's class (the nominal side under PF), then *the term is R9's object and needs no separate anchor until R9 rules*; if **< 50 %**, the report NAMES the leg that does. Either way the sentence has the form **"the term needs / does not need its own anchor before the margin is reached, because …"**, carrying the wall factor (M8-P8) and the differential at which the wall would be reached.

**S4 rules nothing.** It is R9's next measurement (§1.-292(4)). It does not propose a `res_carry` change, does not re-open the `'hosts'` default (§1.-118/§1.-120), does not touch `res_decay`. Comparator bands (the stale 83 %/7.7 %/17 %) are **WARNINGS to disclose, never a clause**.

**Report token grammar — the LAST line of each report:**
```
PF IH REGRESSOR DRIFT PROBE: MEASURED — AU_IH gap-drift <g>/q (<d> of the wall); pnew leg <s>% (pi_ih <a> - pi_c <b> = <c> %/q), uc <u>% hd <h>% ph <p>%; wall at <f>x today's, i.e. a differential of <w> %/q; VERDICT: <NEEDS|DOES NOT NEED> its own anchor
PF IH REGRESSOR DRIFT PROBE: FAIL — <C-id>: <what failed, with the number>   [no share is quoted]
PF HOSTS LOO PROBE: MEASURED — default excess <e>; largest single <name> <s1>%; NONE-11 <s0>%; PAIR <s2>%; sum of singles <ss>% (additivity gap <ag> pp); <n> REFUSED/<m> NOCONV rows
PF HOSTS LOO PROBE: FAIL — <C-id>: <what failed, with the number>   [no share is quoted]
```

## §5 LEDGER / REGISTER CONSEQUENCES
- **Row 4b-M8 → LANDED** with the sentence and the numbers; evidence `dd_twin/probes/pf_ih_regressor_drift_probe_report.txt`. §1.-295(5)'s "the margin the next CPI-chain stage must read" gains an owner and a number.
- **Row 4b-M9 → LANDED as a measurement feeding R9** (it does not rule it); evidence `dd_twin/probes/pf_hosts_loo_probe_report.txt`. **R9's §8 note gains the pointer** (largest single carrier, its share, the additivity gap); **R9 stays OPEN**.
- **No SYNTHESIS §7 row is added** (both rows exist, A1.5). A SYNTHESIS addendum SENTENCE per row is owed.
- Two register entries at the next free `§1.-30n` (verify at write time).
- Run order: **S3 first** (cheaper; its `AU_IH` column is then a cross-check inside S4's table). S4 pays ~14 PF chains `[inferred ≈ 7× the price-host probe's A5 cost]` — if the session cannot hold it, split by `opts.only`, repeating `ALL` in each part.
