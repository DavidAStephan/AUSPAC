<!-- model-sha1: 0b94a2132b132c7b086a3a21e0db281b89e0f399 | repo-head: 4a9778d8 | flags:  | written: 2026-10-27 -->
# SCOPE — batch SP.D rows N3 (mining capital on the ABS stock) and N8 (AU_PCOM_GAP) — R349, register §1.-1038

Read-only scope: nothing under `auspac/`, `archive/`, `data/` or the register was edited; no MATLAB was run. Tier 0 is Python on the record's
`auspac/data/dbase_updated.mat` (mtime 2026-10-27 07:15) and the compiled object (`auspac/aux/auspac_model_object.json`, mod_sha1 0b94a213):
`tools/sp_d_n3_t0.py` → `evidence/sp_d_t0/n3_t0.txt` (+ `n3_t0_sidefinding_kb.txt`), `tools/sp_d_n8_t0.py` → `evidence/sp_d_t0/n8_t0.txt`.
Both scripts open with a control C0 that reproduces the record's history exactly (PASS, 0.0 and 2.8e-17), so every number is about the record.

⚠ **Naming.** `PREREG_SP_D1.md … PREREG_SP_D4.md` already exist in this programme (rows SP.D1–SP.D4; e.g. `consumption.m:147` "ROW SP.D1"). The R349
batch rows should carry ids that cannot collide, e.g. **SP.DN3 / SP.DN8** (used below).

---

## N3 — mining capital

### (a) What the objects are [stated unless marked]

| object | history (code) | live equation (`auspac/model/consumption_joint.mod`) | readers in the joint model |
|---|---|---|---|
| `AU_DLN_KM` | `build_dbase.m:1015-1022`: the linearised PIM growth, de-drifted, `x(t) = (1-δ-g)x(t-1) + (δ+g)(Δlog AU_IB_M - g)`, **x(1993Q1) = 0**; δ = `au_delta_k_m` 0.0154, g = `au_g_km`/100 = 0.0055 | `:2314-2315`, **residual-free** (block: `mining.mod:336-339`) | `AU_KM_L` :2294; `AU_PI_W_M` :2675 (`au_theta_wm`); wage host :2756 (`au_wage_mspill`); its 15 lags → `AU_QNM_CYC` |
| `AU_DLN_KM_L1..L15` | `build_dbase.m:1024-1025` (lags) | `:2318…` identities | `AU_QNM_CYC` :2363 |
| `AU_KM_L` | `mining.m:181-184`: `cumsum(AU_DLN_KM + au_g_km/100)` — zero start, a log level with an arbitrary origin | `:2293-2294` `AU_KM_L = g/100 + AU_DLN_KM + AU_KM_L(-1)` | **only** `AU_NLEAF_M` :3203, as `au_a3_nem*(log(AU_IB_M) - AU_KM_L)` |
| `AU_QNM_CYC` | `build_dbase.m:1026-1031`: `cumsum(κ·Σ_j w_ttb(j+3)·DLN_KM(-(j+3)))`, zero start | `:2362-2363` | LEVEL: `AU_HH_YPOT` :2210, `AU_QNM_ABS` :3095, `AU_IV_M` :3113, `AU_Q_M` :3242 (add-factored by `AU_QADJ_M`); CHANGE: `AU_X_RES_USE` :3074 |

History-side consumers: `consumption.m:146-147` (`AU_HH_YPOT` from the QNM_CYC level), `build_dbase.m:1134/:1165` (the M5 fixed point reads the
QNM_CYC level and change — sector-gap histories, N1), `build_sector_layer.m:24` (`AU_QADJ_M` = data − law, includes QNM_CYC) and `:177` (`AU_NADJ_M`
absorbs `-a3·AU_KM_L`), `wages.m:281-300` (C3: asserts DLN_KM is the residual-free PIM to 1e-12) and `:324` (the E1-w/R89 wage-lag OLS regressor),
`prices.m:2052` (`AU_PI_W_M` history), `mining.m:43-58` (BGP2 SEAM: re-runs the recursion, asserts < 1e-9).

### (b) SP.M8 and what "the same anchoring" means here
SP.M8 (`build_dbase.m:632-661`, `pim_stock_end` :1752-1763; `PREREG_SP_M8.md`) anchors each stock at the June quarter of the latest benchmark year to
its own ABS 5204 sector stock and back-casts by the identity's exact inverse. Those stocks carry their own accumulation identities **with residuals**
(`AU_KB` :3022-3023 `+res_AU_KB`, `AU_KB_NM` :3055-3056 `+res_AU_KB_NM`), and their LEVELS are read (CES potential).

Mining differs on both counts:
- **The `AU_KM_L` level is inert [inferred from the code algebra].** Its only reader is `AU_NLEAF_M`; `AU_NADJ_M` is built as LEAF − raw on history
  (`build_sector_layer.m:177-181`, raw contains `-a3·AU_KM_L`) and held at its launch value on the projection. A level shift of `AU_KM_L` moves
  `AU_NADJ_M` by exactly `+a3·shift` and cancels in every projected quarter. Anchoring the level is therefore bookkeeping (it makes the dbase carry
  the data level); only the **path** of `AU_DLN_KM` (and through it `AU_QNM_CYC`) is live.
- **The growth law cannot carry data.** `AU_DLN_KM` is a residual-free LINEARISATION of the PIM at the balanced-path ratio I/K = δ+g = 0.0209. Data
  growth does not satisfy it (residual sd 0.0011/q, below), so any data history needs a residual in that equation (the `res_AU_KB` idiom) or a
  re-spec to the exact level PIM (see "not proposed").
- **Zero start is not the problem.** Starting the law at ABS's 1993-94 growth instead of 0 (candidate A) moves the history by at most 8.9e-4 and
  the launch by 5e-5.

### (c) Tier 0 (`evidence/sp_d_t0/n3_t0.txt`)
- **Annual growth, June years 1994–2025, model `AU_KM_L` vs ABS k_mining:** corr **0.986**; drift **−0.69 pp/yr** (model 4.53 % vs ABS 5.21 %);
  cumulative 1993→2025 **+1.449 vs +1.669 log points**; RMSE 1.8 pp. The sign of the error flips with the cycle: the law **under-accumulates in the
  boom** (2012–13: −5.6 / −5.2 pp/yr; actual I/K reached 0.053 against the 0.0209 the law linearises at) and **over-accumulates since 2015**
  (+0.8 to +1.3 pp/yr in 2016–2025: the law has mining capital growing ~1.5 %/yr at the launch, ABS ~0.2 %/yr).
- **Depreciation.** Given the `AU_IB_M` flows, ABS's implied quarterly δ is 0.0137–0.0166 by year, **mean 0.0154 = `au_delta_k_m`** — the
  model's mining rate is ABS's on average.
- **The SP.M8 single-anchor idiom does not carry over cleanly.** Anchored at 2025Q2 and back-cast at `au_delta_k_m`, the PIM gives 319.6 $bn in
  1993Q1 against ABS 214.5 (the back-cast amplifies a 0.0003/q δ error about 7×; δ = 0.0151 hits 1993). Its growth is therefore not ABS's either.
- **Candidate B2 = the data:** the PIM on `AU_IB_M` through each June year at that year's ABS-implied δ, so the stock equals k_mining at **every**
  benchmark (33 of them, error 0.0) and annual growth equals ABS exactly; after 2025Q2 forward at `au_delta_k_m`. Launch 2026Q2 1145.8 $bn.
- **What B2 changes at the launch (the states R0 reads):** `AU_DLN_KM` −0.00159 → **−0.00364**, its lags L1/L4/L8/L15 −0.0018/−0.0018/−0.0015/−0.0028
  → −0.0039/−0.0049/−0.0046/−0.0057; the capacity pipeline those lags still owe over 16 q −0.0067 → **−0.0172** (mining capacity ~1 pp lower
  four years out); `AU_QNM_CYC` level +0.380 → **+0.493**; launch-window capital growth 1.59 → 0.45 %/yr.
- **The residual the law then needs** (`res_AU_DLN_KM` = data − law): sd 0.0011, mean +0.00002, max 0.0051, launch-window mean +0.00002 — it is
  linearisation error, not a level bias.
- **Knock-ons (magnitudes):** `AU_HH_YPOT`'s mining-slice factor at launch 0.9618 → 0.9474 (−1.5 % on the income base; absorbed at the launch by
  the rebase convention [inferred], the history path moves); `AU_QADJ_M` sd **0.068 → 0.110**, launch −0.455 → −0.568 — ABS capital fed
  through κ_qk_m = 0.51 overshoots measured mining output more than the law did (an R272 disclosure, not a reason to revert); ΔQNM_CYC change
  sd 0.0019 into the M5 resource-export leg; the wage regressor change sd 3.4e-5 (0.4 % of wage-growth sd) — small, but it enters the E1-w/R89 lag
  test that RI.G already called knife-edge; `AU_PI_W_M` leg change sd 5.6e-4 pp/q.

**Side finding (not N3's object; `n3_t0_sidefinding_kb.txt`).** The landed SP.M8 stocks equal ABS only at 2025: `AU_KB`/k_market is 0.93 (1993),
0.86 (2003), 0.91 (2013); `AU_KB_NM`/k_nonmining_market is **1.23** (1993), 0.96, 0.93. Because `AU_KB` accumulates mining flows at
`au_delta_k` 0.0134 instead of ABS's ~0.0154, the mining stock it implies (`AU_KB − AU_KB_NM`, exact by linearity) is **negative from 1993Q1 to
2001Q2** (−269.6 $bn in 1993Q1). The "anchored at 2025, back-cast" idiom reproduces ABS at the anchor only. Whether the B2 idiom (every
benchmark) should extend to `AU_KB`/`AU_KH`/`AU_KB_NM` (their residuals already exist) is a question for the principal, outside this row.

### (d) Proposed row SP.DN3 (minimal)
1. **`auspac/blocks/mining.mod:339`** — append `+ res_AU_DLN_KM` to the `AU_DLN_KM` equation and declare `res_AU_DLN_KM` in its varexo list
   (`:84-100`). The equation stays linear; in projection the residual is zero (`auspac_baseline.m:156` zeroes every `res_*`; `'rebase'` carries none).
   `build_joint.m` regenerates `consumption_joint.mod` :2315; `build_joint_mce.m` the MCE/HY files.
2. **`auspac/data/build_dbase.m:1005-1031`**, behind a switch (default ON after landing; OFF reproduces the record): read k_mining from
   `data/market_sector_capital.csv` (`m8_C`, already loaded at :636), build K_M by B2 (a `pim_stock_bench` helper beside `pim_stock_end`),
   `AU_DLN_KM = Δlog K_M − g_km/100` (first quarter 0), lags and `AU_QNM_CYC` by the existing code, and save `AU_KM_ABS` (the stock, $bn) for
   mining.m. Do **not** write a `res_AU_DLN_KM` history into the dbase (calibrateresiduals must solve for it), or add it to the delete list at
   `auspac_baseline.m:88-108` beside `res_AU_KB`.
3. **`auspac/blocks/mining.m:181-184`** — `AU_KM_L = log(AU_KM_ABS)` (the anchored level; satisfies :2294 exactly because DLN_KM + g = Δlog K_M).
   Optional: leaving the cumsum is equally inert; the log level is what "anchored" means.
4. **Controls that assert the residual-free law must change, in the same apply:** `mining.m:43-58` (BGP2 SEAM) becomes "the dbase DLN_KM equals the
   B2 growth to 1e-12, and the law's residual is reported" (OFF: the old assert); `wages.m:281-300` C3 (bracket ≡ ((1−a)/a)·ΔDLN_KM) holds only for
   a residual-free history — restate it as bracket − ((1−a)/a)·ΔDLN_KM = −res/a … or report-only under the switch; the wages C5 regex
   (`wages.m:120-122`) and mining 8b-C5 (`mining.m:190-201`) must still match after the `+ res_AU_DLN_KM` edit (C5 matches the de-drift text, not
   the end of the line — re-check its `^\s*AU_DLN_KM\s*=[^;]*;` pattern on the edited line).
5. Check H: `AU_DLN_KM` leaves the residual-free set (one fewer evaluated row; nothing pinned on it); `AU_KM_L`, the 15 lags and `AU_QNM_CYC` stay
   residual-free and must be clean.

**Control C0 (switch OFF, offline):** the rebuilt `AU_DLN_KM`, `AU_DLN_KM_L1..15`, `AU_KM_L`, `AU_QNM_CYC` equal the record to 0.0 (C0 of
`sp_d_n3_t0.py` already reproduces them at 0.0 from `AU_IB_M`).
**P1 (switch ON, offline, `sp_d_n3_p1.py` to be written):** K_M at each June benchmark = k_mining/1000 to 1e-9 (33 years); annual Q2–Q2 growth of
`AU_KM_L` = ABS to 1e-12; `AU_KM_L(t) − AU_KM_L(t−1) − AU_DLN_KM(t) − g/100 = 0` and the QNM_CYC identity to 1e-12; `AU_NADJ_M_new − AU_NADJ_M_old =
a3·(AU_KM_L_new − AU_KM_L_old)` and `AU_NLEAF_M` unchanged to 1e-12 (the level-inertness proof); REPORTED: the launch states of (c), the
res_AU_DLN_KM moments (expect sd ≈ 0.0011), `AU_QADJ_M` sd.
**Bars (the batch's, R347/H5F-b form):** pilot ALL PASS; C1 no declaration change other than the one new varexo; Check H clean; Check RC PASS;
screen: W3e true, no NEW R0 LR FAIL row against `auspac/aux/lr_pin.txt` (diff every FAIL row — memory: the M8 screen), no sign change in an R0
panel cell above 0.05. **Launch-path trigger:** YUP above double the control, or the launch GDP/consumption path (Q1–Q4) moving > 1 pp → STOP to
the principal. REPORTED: the wage-lag (E1-w) estimate and whether its R89 adoption flips (knife-edge); the consumption fits that read
`AU_HH_YPOT`; the M5 sector-gap histories' sds; `AU_QADJ_M`.
Predicted: nothing about outcomes (memory: predict nothing from one equation); IRFs in R0 cannot change through this equation's own map (linear
law, zero residual in projection), but the launch states and the M5 histories do.

**Not proposed (needs a ruling):** replacing the linear law by the exact level PIM (`K_M = (1−δ)K_M(−1) + IB_M`, `DLN_KM = Δlog K_M − g`). It
would make the history residual-free at a constant δ but changes model properties — the capital response to an investment shock would run at the
actual I/K (0.0173 at the launch) instead of 0.0209.

**Risks.** (i) `AU_QADJ_M` grows (0.068 → 0.110 sd): the capacity map overshoots output on data — disclose; any κ_qk_m re-calibration is a separate
row. (ii) The wage-lag adoption is knife-edge (RI.G). (iii) The M5 fixed point re-solves on a different QNM_CYC path; its convergence is
exercised by the pilot. (iv) Three guards encode "AU_DLN_KM is residual-free" (mining SEAM, wages C3, Check H) — missing one costs a pilot.

---

## N8 — AU_PCOM_GAP

### (a) Live equation and history [stated]
- **Live:** `consumption_joint.mod:2311-2312` `AU_PCOM_GAP = AU_PCOM_L − AU_PCOM_BAR` (residual-free; block `mining.mod:261-262`, Zimic rename
  `AU_PCOM_GAP_tmp->AU_PCOM_GAP`). Read by `pac_expectation_pac_mining` :2282 with `h_pac_mining_var_AU_PCOM_GAP_lag_1` = +0.0812 (:1376).
- **Belief law (mint only):** `mining.mod:255-256` `AU_PCOM_GAP = au_rho_pcomgap·AU_PCOM_GAP(-1) + AU_DPCOM(-1) − res_AU_PCOM_BAR`, in the
  `esat_mining` var_model (:227); ρ = 1 − `au_lambda_pcom` = 0.90 (`mining.m:371`).
- **History:** `mining.m:375-392`: `g(t) = 0.9·g(t−1) + AU_DPCOM(t−1)`, g(i0) = 0, demeaned; asserts std > 0. **Without** the belief law's
  `−res_AU_PCOM_BAR` term.
- **Convention:** `build_dbase.m:1032-1033` `AU_PCOM_BAR = AU_PCOM_L` ("history convention: bar = level (gap zero)"), `AU_DPCOM = ΔAU_PCOM_L`.

### (b) Data concept, and why the AR history exists
The data concept is the live identity applied to the data: under the bar = level convention it is **zero**. The AR history was chosen because
"PAC's NLS reads a series for every var_model member … a constant series mints a loading of exactly zero" (`mining.m:375-379`). Register: §1.-214
(Check H, 2026-08-30) found the tension and pinned it **CONVENTION, deliberately not resolved** ("belongs to whoever owns the mining PAC estimator";
`auspac/aux/identity_history_pin.txt:58-64`). No ruling chooses the AR history over the identity [stated: grep of the register for AU_PCOM_GAP].

Three facts settle it:
1. **The joint model already uses the identity.** `auspac_baseline.m:113` runs `equation.evaluate(dbase, pe_eval_names())`, and `pe_eval_names.m:29`
   lists `AU_PCOM_GAP` ("DEFINITIONAL in the joint model", :19) ahead of `pac_expectation_pac_mining`. The inversion, the launch state and
   `res_AU_IB_M` are computed on the zero gap; `pilot_gate.m`, `run_shock_battery.m`, `run_phase_attribution.m` do the same. **The audit's "live —
   mining PAC expectation" is true of the equation, not of the AR history: no joint-model run reads it [inferred, high confidence].**
2. **The mint does not read data.** Dynare's `+pac/+update/expectation.m` has no data reference; the h-vector comes from the companion's parameters
   (all ported). The "mints a loading of exactly zero" rationale conflates the mint with the NLS fit [inferred]. The AR history feeds only the NLS
   native fit (`mining.m:398`), which is a comparator: the landed speeds are ported over it unconditionally (`mining.m:403-405`), with the DB2.2
   anchor tests printed (`mining_block_report.txt:20-25`).
3. **The AR history is not the block's own law on data either.** Applying `mining.mod:256` with its `−res_AU_PCOM_BAR` term under the convention
   (`res = ΔBAR = ΔL`) gives a different series (candidate B, corr with the record 0.165) — the record omits that term, the R292 double-count class
   (total change counted in DPCOM, never removed through BAR).

### (c) Tier 0 (`evidence/sp_d_t0/n8_t0.txt`)
C0 reproduces the record to 2.8e-17; `max|BAR − L| = max|DPCOM − ΔL| = 0`.

| history | sd | range | launch 2026Q2 | h·g(−1) sd | launch-quarter term h·g |
|---|---|---|---|---|---|
| record (AR on DPCOM, demeaned) | 0.198 | −0.495 … +0.485 | −0.0497 | 0.0161 | −0.0040 |
| **I: identity L − BAR** | **0** | 0 | **0** | 0 | 0 |
| B: belief law incl. −res_AU_PCOM_BAR | 0.062 | −0.190 … +0.176 | −0.0139 | 0.0051 | −0.0011 |

The record carries up to ±1.6 pp/q of quarterly mining-investment growth through the h-term on history (sd), in a model whose own joint runs set it
to zero. Estimators that read it: **only the mining PAC NLS native fit** (`pac.estimate.nls('AU_MINING_PAC', …)`, `mining.m:398`; comparator) and
its DB2.2 anchor tests. No `dyn_ols` reads `AU_PCOM_GAP` (the mining target `dyn_ols` at `mining.m:351-352` reads `AU_MINING_TARGET`'s own
regressors, not the gap) [stated].

### (d) Proposed row SP.DN8 (minimal)
1. **`auspac/blocks/mining.m:375-392`** — under the batch switch, `dbase.AU_PCOM_GAP = AU_PCOM_L − AU_PCOM_BAR` (≡ 0, the identity on the data);
   drop the `std > 0` assert (:391-392) in favour of an assert that the history equals the identity to 0.0; rewrite the comment at :375-379
   (its "mints a loading of exactly zero" claim).
2. **`auspac/aux/identity_history_pin.txt:58-64`** — retire the CONVENTION row as a hand act (it will read 0.0 against its 4.826e-01 ceiling, so H2
   passes; the row is stale, not failing).
3. Nothing in the `.mod` changes.

**C0 (switch OFF):** dbase `AU_PCOM_GAP` equal to the record (C0 of `sp_d_n8_t0.py`, 2.8e-17). **P1 (ON):** `AU_PCOM_GAP == AU_PCOM_L − AU_PCOM_BAR`
exactly (0.0) over the panel; **P2 (tests fact 2):** the minted `h_pac_mining_*` vector in `mining_block_report.txt` unchanged to 1e-15 and Check J
unchanged; **P3 (tests fact 1):** the baseline's evaluated `AU_PCOM_GAP` and `res_AU_IB_M` (dbase_full) identical to the control's — an N8-alone R0
launch path that is bit-identical would be the full proof, but in the lean batch it is read off the evaluated history instead. REPORTED: the mining
NLS native fit and the three DB2.2 anchor tests before/after (they will move; they are comparators).
**Bars:** the batch bars above; N8 adds none of its own beyond P1–P3 (any movement of the R0 launch path attributable to N8 would refute fact 1 → STOP).

**Risks.** Low. The native NLS may fit worse without the regressor; it gates nothing. If P2 fails, fact 2 is wrong and the row stops.
**Not proposed:** a non-zero data gap (level minus a filtered trend) — it would replace the bar = level history convention for `AU_PCOM_BAR`,
which `AU_PCOM_L`'s EC term and the h-vector's BAR slot (+0.126) both read; that is a ruling, not this row.
