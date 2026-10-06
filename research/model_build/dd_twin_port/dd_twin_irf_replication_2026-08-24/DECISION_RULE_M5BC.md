# DECISION RULE — M5 STEP B+C: `yhat_nm_dem`, AND THE TWO STATES THE MILESTONE IS FOR

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: f291f1c96d92 | repo-head: 886f1b98 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Pre-registered under `WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md` **P3.a**, **before any edit**.
Executes `WORKFLOW_dd_twin_M5B_DEMAND_AGGREGATE.md`. Production READ-ONLY, never run, never
written. **Nothing had been edited when this document was written.**

---

## §0 STATE, VERIFIED — and the driver's §0 was stale, as it warned

| | driver §0 said | **measured now** |
|---|---|---|
| repo head | `48fe95d5` | ⚠ **`886f1b98`** (the driver's own commit) |
| tree | CLEAN | ✅ CLEAN |
| twin joint | `endo 162 (aux 55) \| exo 60 \| param 444 \| f291f1c96d92` | ✅ **identical** |
| Check F | 4 frozen; SHARE `ih` 11.52 · `pQ_nm` 10.58 · `c` 4.59 | ✅ **identical**, PASS |
| Check B | MEAN(LIVE) 98.4 %, sign 32/32 | ✅ **identical** |

---

## §1 ⛔ THE TWO GATES — BOTH RULED BY THE PRINCIPAL, AND GATE 1 WAS ABOUT THE WRONG OBJECT

### 1.1 ⭑⭑⭑ GATE 1 — `iad_e` IS NOT A DATA SERIES. IT IS AN EQUATION. **[stated]**

The driver and `SCOPING_M5_STEP_B.md` §3.3 hold the 1.1 % `iad_e` residue open as *"the one place
where a `DATA:` row might genuinely be earned"*, on the ground that **the energy-import VOLUME
series is not in the repo**. I re-ran that search and **it is right about the series**:
`data/abs_6457_mpi_fuels.csv` is `ABS:ITPI_IMP` — an import **price** index, not a volume — and no
`data/*.csv` carries a fuel/petroleum import volume column.

⛔⛔ **But `iad_e` never needed one, and the absence claim is about an object the equation does not
read.** `au_pac.mod:2996`:

```
iad_e = w_iad_e_c*(q_iad_cnr*(dln_c-g_c) + s_crent*(q_iad_crent-q_iad_cnr)*dln_k_dw_use)
      + w_iad_e_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_iad_e_ih*(dln_ih-g_ih)
      + w_iad_e_g*(dln_g-g_g) + w_iad_e_x*(...) + w_iad_e_ig*(dln_ig-g_g)
      + s_iad_e_ibm*w_ib_m*dln_ib_m;
```

It is an **I-O-weighted sum of exactly the demand-growth terms this step already ports**, and every
weight is a **compiled parameter** `[stated: model_facts.py]`:

| | | | |
|---|---:|---|---:|
| `w_iad_e_c` | 0.795634384997 | `mu_iad_e_c` | 0.030144870466 |
| `w_iad_e_ib` | 0.049660676510 | `mu_iad_e_ib` | 0.007960344203 |
| `w_iad_e_ih` | 0.003261795179 | `mu_iad_e_ih` | 0.001132838509 |
| `w_iad_e_g` | 0.078182276670 | `mu_iad_e_g` | 0.008145933962 |
| `w_iad_e_x` | 0.060442619524 | `mu_iad_e_x` | 0.005038089021 |
| `w_iad_e_ig` | 0.012818247119 | `mu_iad_e_ig` | 0.006677766304 |
| `N_iad_e` | 0.020838313513 | `s_iad_e_ibm` | 0.049660676510 |

⭑ **And the twin's own `AU_IAD_L` is built the identical way** — `dd_twin/iad_weights.m` computes
weights from `mu_iad_*` and `w_*` primitives and `build_dbase.m:678` forms
`AU_IAD_L = Σ w_iad_i·log(X_i)`. **No import volume enters anywhere.** The energy twin is the same
line with the energy weight set.

⇒ **No `DATA:` row is earned. P3.b's stop rule does not fire.**
⚠ **This is `SCOPING_M5_STEP_B.md`'s own §3.2 lesson turned back on itself** — *"read the estimator,
not the equation"* became *"read the equation, not the series name"*. The claim
*"the energy-import VOLUME series is NOT in the repo"* is **true and irrelevant**, which is a
failure mode the driver's §6 trap 1 does not cover: not an absence that dissolves under a search,
but **a correct absence about an object nothing needed**.

**⚖ PRINCIPAL'S RULING: port `iad_e` exactly.** The import term then collapses onto `AU_M` by
`:2988` with **no residue at all** — the 1.1 % goes to **0 %**.

### 1.2 ⚖ GATE 2 — THE NON-MARKET BLOCK: **TIER B**

⭑ **A correction that shrank the question first.** `yhat_nmk_gap` (`:2285`) reads **only**
`yhat_us`, `yhat_nm_dem(-1)` and itself — it does **not** read `ln_K_g`. So the milestone's
headline (frozen 4 → 2) lands at the smallest tier regardless; `ln_K_g` is public GFCF's **routes
2+3** (`SCOPING_M5_STEP_B.md` §4.2), which is extra fidelity, not a prerequisite.

**⚖ PRINCIPAL'S RULING: Tier B** — route 1 plus the cheap supply chain, **no new data beyond
`AU_IG`**, and it closes `SCOPING_M5_STEP_B.md` §4.3's second consequence (the fiscal target
reading aggregate potential where production reads non-market at `chi_gnmk = 1`).
⛔ **Tier C is explicitly NOT in scope**: `ln_QN_nmk`, `ln_Q_nmk`, `ln_N_nmk`, `yhat_nmk_dem`
rewrite the GDP and employment identities (production's own comment at `:2497`: *"feeds
ln_n_level at share_n_nmk => NOT IRF-neutral"*).

### 1.3 ⚖ A THIRD RULING — THE `iad` `ig`-FOLD RESTS ON A REFUTED PREMISE

`dd_twin/iad_weights.m` folds the government-investment import weight into the **non-mining
business investment** leg (production's compiled `mu_iad_ig = 0.263295`). Its stated ground,
verbatim in the file: *"§1.-75 established independently that public investment must already sit
inside one of the twin's investment series, because the demand remainder is -0.16 % of GDP and
cannot hold it."*

⛔ **That is the −0.16 % claim `FINDINGS_M5_GOVT_INVESTMENT.md` §2 refuted last session** — the
number was a hardcoded literal, it is wrong (`AU_REST_DEM` is **+4.25 %** of GDP), and **the
inference was backwards**: the twin's investment series **are private GFCF** (gap +1.64 $bn;
**−20.21 $bn** against all sectors). So `mu_iad_ig = 0.263295`, the **highest** import content of the seven
legs, is currently loaded onto a series that does not contain those dollars.

**⚖ PRINCIPAL'S RULING: un-fold onto the real `AU_IG`** now that this step builds the series.
⚠ **This is NOT a no-op and is not pretended to be:** `build_dbase.m` and `imports.mod` are
SHARED files, the full pilot re-runs, and the import block's IRFs will move. **P9 measures it and
the record reports what gets worse.**

---

## §2 ⛔⛔⛔ WITHDRAWN AT IMPLEMENTATION — SEE §2.4. Kept verbatim because the register's
## convention is that a refuted claim stays visible above its refutation.
##
## (as written before the edit) THE FINDING THAT RESHAPES THE STEP — A 100× UNIT SEAM

**Neither the driver nor `SCOPING_M5_STEP_B.md` resolves the unit of `yhat_nm_dem`, and it is the
one thing this step cannot get wrong.** This is the class that killed `AU_G_GAP` (M4 STEP C
refused it on exactly this question) and that M4 STEP B caught one equation before it went live.

### 2.1 PRODUCTION'S SIDE — PERCENT, on two independent confirmations `[stated]`

```
:2353  dln_c = (ln_c_level - ln_c_level(-1)) + g_y + chi_csup*s_crent*(yhat_dw_gap - yhat_dw_gap(-1));
:2590  ln_C  = ln_C_star + ln_c_level + chi_csup*s_crent*yhat_dw_gap;
```
`dln_c` has SS `= g_c = 0.75` (`:3533`) and `ln_C_star` trends at `+g_c` (`:2587`) — **both
PERCENT**. `chi_csup = 1`, `s_crent = 0.2176`. ⇒ **`yhat_dw_gap` is PERCENT**, twice over, from two
different equations.

Then `:2288` `yhat_dw_gap = rho_dw*yhat_dw_gap(-1) + psi_dw*ph_gap(-1) + beta_dw_c*yhat_nm_dem(-1)`
⇒ **`yhat_nm_dem` is PERCENT** ⇒ by `:3156` **`ln_Q_nm_dem` and `ln_QN_nm` are PERCENT** ⇒ by
`:2285` **`yhat_nmk_gap` is PERCENT**.
⭑ **Independently confirmed by the drift arithmetic:** `dln_Q_nm_dem` carries `+w_qn_nm*g_qnm =
0.583 × 0.75 = 0.437`, and `w_qn_nm*ln_QN_nm` trends at `w_qn_nm*g_y = 0.437` through
`ln_K_nm`/`ln_N_eff`'s explicit `+g_y` (`:2466`/`:2468`). **The `g_qnm` term exists precisely so the
two trends cancel in `yhat_nm_dem`** — which only works if both are in the same PERCENT unit.

### 2.2 THE TWIN'S SIDE — FRACTION, declared and constructed `[stated]`

`blocks/belief_core_decl.inc:31-32` declares both `// fraction`. `belief_core_dbase.m:64-66`
constructs `AU_YHAT_NMK_GAP` from `fus = AU_YHAT_US.data/100` (*"AU_YHAT_US is PERCENT, the state
FRACTION"*) and `fy = AU_Y_GAP.data` (**FRACTION**, `build_dbase.m:559`). `AU_QN_NM_L` (M5 STEP A)
is a **FRACTION** log level and, unlike production's, is **not de-drifted**.

### 2.3 ⇒ WHAT THIS MEANS, AND IT IS A FINDING, NOT A NUISANCE

The frozen `h_pac_*` literals the twin carries **are production's own numbers** — Check B reports
`AU_YHAT_DW_GAP` / `AU_YHAT_NMK_GAP` at ratio **1.00** in `ih` and `pQ_nm`, with **no per-state
bridge** `[stated: check_belief_fidelity.py]`. Production's `h` multiplies a **PERCENT** state.
⇒ ⛔ **the twin's FRACTION-scaled history makes those belief channels ~100× too weak today** —
Check J's class (*"wired but weightless"*), living inside the two states this milestone exists to
un-freeze, and invisible to Check J because it is a *history scale*, not a coefficient.

⭑ **THE PORT THEREFORE RE-BASES BOTH STATES TO PRODUCTION'S PERCENT UNIT**, with every bridge
written visibly in the equation per CLAUDE.md's two-unit-class rule. **This is a deliberate,
disclosed 100× change on a live channel and it is the single most likely thing in this step to move
IRFs.** P6/P7 measure it; KILL-4 governs it.

⚠ **STATED LIMIT, and it is why this is pre-registered as a measurement and not asserted as done:**
the derivation above is an inference chain over production's equations, not a production run (which
is forbidden). **P6 is its falsification test.**

### 2.4 ⛔⛔⛔ §2.3 IS **WITHDRAWN**. THE CONCLUSION WAS WRONG; THE DERIVATION WAS NOT.

**§2.1 stands and is correct**: production's `yhat_nm_dem`, `yhat_nmk_gap`, `yhat_dw_gap`,
`ln_Q_nm_dem` and `ln_QN_nm` really are PERCENT, on two independent confirmations. **§2.2 stands**:
the twin's are FRACTION. ⛔ **What does not follow is §2.3's conclusion that the twin's belief
channels are ~100× too weak.** I read the STATE's scale and never checked that its CONSUMERS carry
the same factor. **They do.** `belief_core_eqns.inc:67-68` sums
`bc_w_qn_nmk*AU_YHAT_NMK_GAP(-1)` **inside the same weighted average** as
`(bc_w_qn_nm + bc_w_qn_ag)*AU_Y_GAP(-1)`, and `AU_Y_GAP` is FRACTION `[stated]` — so the two states
are necessarily on `AU_Y_GAP`'s scale, and the whole twin is production divided by 100
**consistently**. Production's equations are linear and homogeneous of degree one in that scaling,
so every ported coefficient carries over **1:1 with no bridge**, and Check B's host-unit ×100 for
`pQ_nm` is exactly this factor, already handled.

⭑ **This is the driver's own §6 trap 6, and I walked into it while quoting it**: *a block-wide
common factor looks exactly like a per-state signal.* Had §2.3 been implemented, it would have
multiplied two live belief channels by 100 and manufactured a compensating pair to fix the damage.
⭑ **It was caught by checking the CONSUMER before writing a single equation** — which is the only
reason this is a withdrawn paragraph and not a defect in the model.

⚠ **P6's THRESHOLD IS THEREFORE MIS-SPECIFIED** and is not silently restated: it was written to
test the PERCENT hypothesis (*"within a factor of 3 of `100*sd(AU_Y_GAP)`"*). The substantive
question it exists to answer — fraction or percent, a factor of **100** apart — is answered
unambiguously by the measurement: `sd(AU_YHAT_NM_DEM) = 0.0343` against `sd(AU_Y_GAP) = 0.0100`, a
ratio of **3.4**, not 100. The literal factor-of-3 wording fails by 0.4; the test it was for
passes decisively. **Recorded rather than re-worded after the fact.**

---

## §3 THE CHANGE, IN FULL — additive except where §1.3 rules otherwise

### D — DATA (`dd_twin/data/build_dbase.m`, `dd_twin/iad_weights.m`)

**D1 `AU_IG`** — `data/abs_rba/abs_5206_vol.csv`, descriptor `General government ;  Gross fixed
capital formation ;`, **Seasonally Adjusted · $ Millions · Quarter** (col 114, 276 obs to 2026Q1).
⛔ **Selected by asserting descriptor + series type + unit**, never by column index — the file also
carries `Trend` (col 33) and `Original` (col 197) blocks of the same descriptor, and picking the
wrong one is this repo's documented Trend-vs-SA bug class (`build_division_gva_splits.m`'s
precedent). ⚠ **Identity check, not a guess:** genGov GFCF / GDP at 2026Q1 = **0.0396** against
production's `w_gi = 0.04`; `Public` (col 115) gives 0.0558 and is **rejected**.

**D2 `AU_IAD_E_L`** — the energy twin of `AU_IAD_L`, `Σ w_iad_e_i·log(X_i)`, weights from the same
`iad_weights()` function extended with production's energy primitives (§1.1's table).

**D3 the `ig` un-fold (§1.3)** — `iad_weights()` gains `w.ig = mu_ig*w_gi/N` and `w.ibnm` loses it.
The `assert(|Σw − 1| < 1e-12)` is unchanged and still binds. ⛔ **`blocks/imports.mod` recomputes
the same weights in Dynare syntax and must be edited in lockstep** — `pilot_gate` WALL 10 inverts
`res_AU_IAD_L` to machine zero and fails if the two sides disagree. **That guard is the acceptance
test for D3.**

**D4 `AU_YHAT_NMK_GAP` / `AU_YHAT_DW_GAP` histories** — re-based to PERCENT (§2.3). These become
**endogenous**, so the histories serve only as the NLS auxiliary and the initial condition.

### S — SUPPLY / DEMAND AGGREGATE (`dd_twin/blocks/supply.mod`, `supply.m`)

`supply.mod` is the host, following M5 STEP A's precedent (`AU_QN_NM_L` lives there) and because
it runs before every block that reads a gap. All inputs resolve from `dbase` at block level
(`AU_QM_GAP`, `AU_QNM_CYC`, `AU_XDD`, `AU_QN_NM_L` are all dbase series `[stated]`) and close
simultaneously in the joint model.

| # | twin object | production | note |
|---|---|---|---|
| S1 | `AU_K_DW_G` | `dln_k_dw` `:2525` | PIM in growth from `AU_IH`; `delta_h` live as `au_delta_h` |
| S2 | `AU_K_DW_USE` | `dln_k_dw_use` `:2527` | `+ chi_csup*Δ AU_YHAT_DW_GAP` — **§0.1's loop** |
| S3 | `AU_X_RES_USE` | `dln_x_res_use` `:2979` | `b_xres = 0` ⇒ `Δ AU_QNM_CYC + Δ AU_QM_GAP − AU_XDD/(mn_xres_c·w_x·w_x_res)` |
| S4 | `AU_YHAT_AG_GAP` | `yhat_ag_gap` `:2510` | pure AR(1), `rho_ag = 0.6766`, own shock — **no data** |
| S5 | `AU_X_AG_CAP` | `dln_x_ag_cap` `:2982` | `= eta_xag*(Δ ln_QN_ag − g_y)`; `ln_QN_ag`'s growth is the effective-labour-supply trend, i.e. `Δ AU_ELS_L` **[stated: `:2506`/`:2508` vs `:2491`]** |
| S6 | `AU_X_AG_USE` | `dln_x_ag_use` `:2984` | `chi_xagcap = chi_xag = eta_xag = 1` |
| S7 | `AU_IAD_E` | `iad_e` `:2996` | §1.1 |
| S8 | `AU_Q_NM_DEM_L` | `dln_Q_nm_dem`/`ln_Q_nm_dem` `:3150`/`:3152` | ⭑ **`dln_ib_m` CANCELS EXACTLY** (`phi_mcapex_dom == m_ib = 0.625309159306`, byte-equal) — **written out anyway, present and zero-weighted, so Check J's class is visible not silently dropped** (M5 STEP A's `chi_wdrcap` precedent) |
| S9 | `AU_YHAT_NM_DEM` | `yhat_nm_dem` `:3156` | `kappa_mqc = 0` ⇒ `qn_m_abs` drops; written anyway |
| S10 | `AU_YHAT_NMK_GAP` | `yhat_nmk_gap` `:2285` | **`varexo` → endogenous** |
| S11 | `AU_YHAT_DW_GAP` | `yhat_dw_gap` `:2288` | **`varexo` → endogenous**; `psi_dw = 0` ⇒ `ph_gap` moot, written and zero-weighted |

### F — TIER B NON-MARKET SUPPLY CHAIN (`dd_twin/blocks/fiscal.mod`, `fiscal.m`)

| # | twin object | production | note |
|---|---|---|---|
| F1 | `AU_QN_G_TARGET` | `ln_QN_g_target` `:3094` | cumulator on `dln_y_star + (g_g − g_y)` |
| F2 | **`AU_IG` becomes endogenous** | `dln_ig` / `ln_IG` `:3102`/`:3104` | `rho_ig = 0.85`, `b_ig = 0.05`. ⚠ **CORRECTED AT IMPLEMENTATION**: this row first named two new objects (an AU_IG growth/level pair). They were never built — production's `ln_IG` is just the log level of the series, so the faithful port makes the existing `AU_IG` behavioural rather than minting a second copy. **Check R caught the drift** (it names objects that do not exist), and the fix is to rephrase, not to pin. |
| F3 | `AU_K_G_G` | `dln_k_g` `:2429` | `delta_k_g = 0.01229` |
| F4 | `AU_K_G_L` | `ln_K_g` `:2431` | |
| F5 | `AU_NMK_TREND` | `nmk_trend` `:2433` | AR(1), `rho_nt = 0.95` |
| F6 | `AU_YSTAR_NMK_G` | `dln_y_star_nmk` `:2427` | `kappa_qk_g = 0.1079` — ⭑ **route 3** |
| F7 | `AU_QN_G_L` | `ln_QN_g` `:2435` | `n_gi = 0.019175` — ⭑ **route 2** |
| F8 | `AU_QN_GC_TARGET` | `ln_QN_gc_target` `:3095` | ⛔ **the §4.3 repair**: `chi_gnmk = 1` ⇒ reads **F6**, not `AU_YSTAR_L`. Both legs written; the `(1−chi_gnmk)` leg is zero-weighted and visible |

⛔ **F8 MODIFIES AN EXISTING EQUATION** (`fiscal.mod:108`). It is the only non-additive model change
and it is the ruled Tier-B content. **It will move the fiscal block's IRFs.** P8 measures it.

### C — COEFFICIENTS
All **READ from `dynare/aux/model_object.json`** through the `pprod` handle (`exports.m:27`'s
pattern), **never typed**, each **asserted equal to production's to 1e-12** in the block report, as
P56–P67 do. ⛔ **No re-estimation** (§1.-136; that is M8).

---

## §4 NUMBERED PREDICTIONS

| # | prediction | instrument |
|---|---|---|
| **P1** | joint model gains the equations §3 names and **no others**; `AU_YHAT_NMK_GAP`/`AU_YHAT_DW_GAP` move `exo → endo` (exo count falls by 2 net of new shocks) | `build_joint` count line |
| **P2** | **Check F's frozen set falls 4 → 2** (`AU_G_GAP`, `AU_PI_M` remain) | Check F |
| **P3** ⭑ | **Check F's SHARE falls on every block that carries these two**: `ih` 11.52 → **≈0.91**, `pQ_nm` 10.58 → **≈0.75**, `c` 4.59 → **≈0.45**, `ib_nm` 1.03 → **≈0.48**, `n_nm` 0.20 → **≈0.20**. ⛔ **Downward ratchet — never edited by hand** | Check F |
| **P4** | every ported coefficient equals production's to **1e-12** | block reports |
| **P5** | `iad_weights()` still sums to 1 to 1e-12 **after** the un-fold, and `pilot_gate` **WALL 10** inverts `res_AU_IAD_L` to machine zero | pilot gate |
| **P6** ⭑⭑⭑ | **THE UNIT TEST.** `AU_YHAT_NM_DEM`'s realised sd over the OLS range is **PERCENT-scale, i.e. within a factor of 3 of `100*sd(AU_Y_GAP)`** — *not* within a factor of 3 of `sd(AU_Y_GAP)`. §2's whole derivation stands or falls here | `supply_block_report.txt` |
| **P7** ⚠ | **IRFs MOVE, and materially.** ⛔ **This step is NOT predicted IRF-neutral** — unlike M5 STEP A. Re-basing two belief states 100× (§2.3), un-folding the government-investment import weight (§1.3) and repointing the fiscal target (F8) are three live changes. **No numerical prediction is made about direction**, deliberately: predicting a direction I cannot derive would be a guess dressed as a pre-registration | `diff_legs.py` |
| **P8** | Check B's **MEAN(LIVE) does not FALL** below its 98.3 pin, and **sign stays 32/32** | Check B |
| **P9** | the thirteen guards end where §0 found them — `B/S/V/C/L/R/T/F` PASS, `U/W/X(2)/Z(32)` FAIL, `Y` 1 hit — **every failure pre-existing**; ⛔ **`TOTALGAP`/`INSIDE` NOT re-pinned either way** | full sweep |
| **P10** | Check C's COVERAGE **rises by exactly the equations §3 names**, and no `DATA:` row is added | Check C |

### ⛔ KILL CLAUSES — pre-registered, not editable after the result
1. **KILL-1 — P6 fails.** `AU_YHAT_NM_DEM` lands on the FRACTION scale ⇒ §2's derivation is wrong
   ⇒ **revert, and withdraw §2 in the record.**
2. **KILL-2 — a ported coefficient is not production's to 1e-12** ⇒ the map is wrong ⇒ revert.
3. **KILL-3 — WALL 10 loses machine zero** ⇒ `iad_weights()` and `imports.mod` disagree ⇒ revert D3.
4. **KILL-4 — a leg SIGN FLIPS.** Disclosed **at the top of the record** and adjudicated
   explicitly; **never traded against a tier count.** ⚠ Given P7, sign flips are *possible without
   being defects* — but each one is named, and none is left to a total.
5. **KILL-5 — Check B's MEAN(LIVE) falls, or sign drops below 32/32** ⇒ the re-basing broke the
   belief layer ⇒ revert.
6. **KILL-6 — BK/PF fails to solve, or `pilot_gate` loses a wall** ⇒ revert.
7. **KILL-7 — Check F's frozen set does not fall to 2** ⇒ the step did not deliver its headline
   ⇒ report as a kill, not as a partial landing.

### ⚠ WHAT WOULD **NOT** BE A KILL
`TOTALGAP`/`INSIDE` moving (P9). IRF legs moving (P7) — **that is expected here**, and the record's
job is to attribute each move to one of the three live changes, not to suppress it. `AU_G_GAP` and
`AU_PI_M` staying frozen — out of scope (§2.3 of the driver).

---

## §5 WHAT THIS STEP DOES **NOT** DO
⛔ **Tier C** — `ln_QN_nmk`, `ln_Q_nmk`, `dln_Q_nmk`, `ln_N_nmk`, `yhat_nmk_dem`. Ruled out (§1.2).
⛔ **`AU_G_GAP`** — closed pending a ruling about production (`FINDINGS_M5_SCOPING.md` §4).
⛔ **`AU_PI_M`** — §1.-180's provenance ruling stands.
⛔ **`tau_GST_gap`** — `pQ_nm`'s remaining MISSING state (4.84 %); never scoped, still not.
⛔ **`UP-yhat_nm`** — this step builds `yhat_nm_dem`, which is the object that could eventually
replace `belief_core_decl.inc:20`'s aggregate-for-non-mining substitution. **Not claimed here**;
recorded as newly reachable.
⛔ **No re-estimation** (§1.-136; that is M8). ⛔ **Neither `TOTALGAP` nor `INSIDE` re-pinned.**
⛔ **Production is never run and never written.**

## §6 NON-NEGOTIABLES
Production (`dynare/`) **READ-ONLY, never run, never written**. **No re-estimation.** **No object
substituted for a missing one** — §1.1 is that rule *not* firing, because nothing is missing.
Comparator bands are WARNINGS; gate walls BLOCK. Claims marked `[stated]` / `[inferred]` /
`[assumed-absent]`. **Record a kill as fully as a landing, and report what got WORSE as prominently
as what improved. When a measurement refutes something published here, WITHDRAW IT IN THE RECORD.**
**Never commit, push, branch or stash unless the principal asks.**
