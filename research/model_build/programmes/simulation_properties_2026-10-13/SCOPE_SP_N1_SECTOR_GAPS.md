<!-- model-sha1: 7081edc06668620ebf632719895dbc87e5244a00 | repo-head: cf28ca69 | flags:  | written: 2026-10-27 -->
# SCOPE SP.N1: the sector output gaps carry the measured sector cycle (R351, register §1.-1042)

**Status.** Scoping and Tier 0 only. Nothing under `auspac/`, `archive/`, `data/` or the register was edited, no MATLAB was run and nothing was committed.
**Inputs.** Live model `auspac/model/consumption_joint.mod`, git blob `7081edc06668` (batch SP.D landed). `auspac/data/dbase_updated.mat` md5 `6c15ce25…`,
written 11:40 by the SPDL1 battery's pilot on that blob, 134 quarters 1993Q1–2026Q2. Parameter values are read from the `.mod`'s assignment lines,
because `model_facts.py` is STALE against this blob (its object is stamped `0b94a2132b13`).
**Tools.** `tools/sp_n1_readers.py` (the reader graph) and `tools/sp_n1_t0.py` (C0, T1–T3). **Evidence** is in `evidence/sp_n1_t0/`:
`readers.txt`, `t0.txt`, `t0_series.csv`. Both tools are deterministic: two runs give an identical md5.

## 0. Answer

1. **Design (a) is the only consistent design. It keeps the adding-up exact by construction.** [stated] The sector output levels are ABS data on history.
   `build_sector_layer.m:24-36` derives every add-factor afterwards as `log AU_Q_k − law_k`. So moving the cycle from the add-factor into the gap changes
   neither `AU_Q_k`, `AU_SD` nor `AU_Q_WEDGE` on history. On the projection, `AU_SD` is 0 and the add-factors are held, as now. Design (b) is either
   (a) under another name (for the gap laws that have a residual) or inconsistent:
   - `AU_QM_GAP` has no residual, so re-splitting its history breaks the law and pilot WALL 1.
   - `AU_YHAT_NM_DEM` has no law in the joint model, only the identity `:3254`.
   - Keeping the law histories is what R351 rules out.
2. **The cycle is the two-sided HP(1600) cycle. That is the family's own definition, and the live gap laws were estimated on it.** [stated] The frozen
   reference estimated `rho_qm`/`psi_qm_wd` and the market gap on `100·(log Q − HP1600(log Q))` (`data/pac_blocks/estimate_esat_bvar.m:70-71, :110-111`),
   `rho_nmk` on HP gaps of O+P+Q GVA (`estimate_nmk_gap.m:7-8, :35`), `rho_dw` on HP gaps (`estimate_dwelling_supply.m:135-138`), and `rho_ag` on the HP
   cycle of farm VA (`estimate_farm_gap.m:28-30`). The helper is `data/pac_helpers/hp_filter.m`. But the dd model's history runs those laws with **zero
   innovations**, so the gaps never see the data they were estimated on. Tier 0 re-estimates the AR(1) on the measured cycles and recovers the live
   coefficients to within one standard error: mining 0.636 (live 0.635), dwellings 0.925 (0.945), farm 0.704 (0.677), non-market 0.129 (0.213).
3. **The record gaps are not the measured cycle.** Correlation of each record gap with its HP1600 measured cycle: mining +0.10, market +0.19, non-market
   state −0.09, dwellings +0.05; farm is identically 0. The measured market cycle correlates **+0.79** with `AU_Y_GAP`; the record market gap correlates
   +0.23.
4. **Launch impact is small by arithmetic, but not measured.** With coefficients held, the change in each `pe_*` term at Q1 is at most 3.4e-5/q after its
   host weight. The market add-factor's launch shift (−0.0027) is absorbed one-for-one by a recalibrated MUP (`auspac_baseline.m:1037`). With the N1.6c
   re-normalisation, the carried host residuals move by ≤ 2e-6/q. The things to watch are the re-estimated speeds (imports knife-edge), the mining
   level (−0.9 % in the long run) and the NFA income leg.
5. **Rulings.** No closed item and no principal ruling is reopened. The row changes three *built-as* choices that carry no ruling of their own:
   - IG2's "the accumulator is the market gap's history law" (§1.-540; ruling A′ §1.-539 stands: identity + MUP);
   - IG6's residual-free `AU_NMKS` (§1.-555; P-4 stands);
   - the "eps_q_m has no series" disclosure (exports).

   It keeps N1.6c (§1.-490), M1's "add-factor is an exogenous level, not a res_" (§1.-510), IGDW (§1.-552) and Check A's `theta_dem = 0` lock
   (§1.-220). The belief companion, closed as "the insulated belief VAR", is untouched: the h-vectors are minted from `auspac/ported/model_object.json`
   (`auspac/aux/make_belief_core.py` header), not from history.

## 1. The objects

### 1.1 Gap equations (joint `.mod` line), drivers, history today

| gap | live equation | residual | driver | history today (`build_dbase.m`) |
|---|---|---|---|---|
| `AU_QM_GAP` | `:2810` `ρ_qm·g(−1) + ψ_qm·(PCOM_L − PCOM_BAR) + ψ_qm_wd·YHAT_US(−1)/100` | **none** (`exports.mod:203-205`, "eps_q_m has no AUSPAC series") | US output gap only (ψ_qm = 0) | `:1070-1074` the law on `AU_YHAT_US` from 0 |
| `AU_YHAT_NM_DEM` | `:3254` `w_qn_nm·(log AU_Q_NM − AU_QN_NM_L − AU_QADJ_NM)`, an IDENTITY; `AU_Q_NM` (`:3251`) = `YER − TLS − SD − ΣQ_other` (the market residual, IG2) | none (identity) | GDP(E) less the other sectors | `:1159-1260` the M5 demand accumulator (`QDEM`, θ_dem = 0, κ_mqc = 0) − w·QN_NM_L + const, N1.6c launch-window normalised (`:1231-1249`) |
| `AU_YHAT_NMK_GAP` | `:3104` `β_c·YNMD(−1) + ρ_nmk·g(−1) + β_xed·YHAT_US/100 + res` | `res_AU_YHAT_NMK_GAP` | the market gap, the US gap | `:1180`, written `:1428`: the law, residual 0 |
| `AU_YHAT_DW_GAP` | `:3107` `ρ_dw·g(−1) + β_dw_c·YNMD(−1) + res` | `res_AU_YHAT_DW_GAP` | the market gap | `:1181`, `:1428`: the law, residual 0 |
| `AU_YHAT_AG_GAP` | `:3083` `ρ_ag·g(−1) + res` | `res_AU_YHAT_AG_GAP` | the shock only | `:1204` ≡ 0 ("the honest history for a purely shock-driven state") |

Notes on this table:
- C0 [stated, `t0.txt`] reproduces every law on history to ≤ 1.7e-18, with every residual 0. `AU_EPS_NMK`, `AU_NMKS`, `AU_DWS`, `AU_C_RDEV` and
  `AU_EPS_Q` are ≡ 0 on history.
- Live values (`.mod`): ρ_qm 0.6352, ψ_qm_wd 0.1987, ρ_nmk 0.2134, β_nmk_c 0.12, β_nmk_xed 0.08, ρ_dw 0.945, β_dw_c 0.053, ρ_ag 0.6766, w_qn_nm 0.583.

### 1.2 Sector output identities and the add-factors (`:3248-3266`) [stated]

`AU_Q_M = exp(QNM_CYC + QM_TREND + x_leff·(ELS − QM_TREND) + AU_QM_GAP + AU_QADJ_M)`, `AU_Q_NMK = exp(AU_Q_NMK_L + AU_QADJ_NMK)` with
`AU_Q_NMK_L = AU_QN_NMK_L + AU_YHAT_NMK_DEM/w_nmk` (`:3023`), `AU_Q_DW = exp(κ_qh·AU_KDW_L(−1) + (1−κ_qh)·ELS + AU_YHAT_DW_GAP + AU_QADJ_DW)`,
`AU_Q_AG = exp(ELS + AU_YHAT_AG_GAP + AU_QADJ_AG)`. The market sector is the residual, and `AU_Q_WEDGE = YER − ΣQ` (≡ TLS + SD).

- **The add-factors are exogenous levels, deliberately not a `res_`** (§1.-510: `auspac_baseline` zeroes `res_*` and holds exogenous levels at launch).
  On the projection each `AU_QADJ_k` is held at its launch value. `AU_QADJ_NM` additionally gets `log((Q_NM + SD)/Q_NM)` plus **MUP**
  (`auspac_baseline.m:1035-1040`), with MUP calibrated by `unconditional_close.m` so the no-shock market gap ends closed (Check RC S5).
- ⚠ **The non-market output identity does not carry `AU_YHAT_NMK_GAP`.** It carries `AU_YHAT_NMK_DEM`, the demand-built non-market object
  (`:3020`, a LEVEL per §1.-538: launch +0.079 against its capacity). `AU_YHAT_NMK_GAP` is a quasi-industry state read only by expectations,
  `AU_IH_HAT`, `AU_EPS_NMK` and `AU_NMKS`.
- **What the add-factor does on the projection today** [inferred, arithmetic of the identities]: the full launch deviation of each sector from its
  law, cycle included, is held for ever. Under (a), only the trend part is held, and the measured cycle decays at the gap's ρ.

### 1.3 Readers (`evidence/sp_n1_t0/readers.txt`) [stated]

- **`AU_YHAT_NM_DEM`** (16 readers). Live:
  - employment host `:2561` (`au_l_ygap_sr`·YNMD);
  - price host `:2591` (`au_pq_ygap_sr`·YNMD);
  - import target `:2819` (`chi_m_cyc_w`·YNMD(−1));
  - the NMK/DW gap laws `:3104`/`:3107`, and `AU_NMKS`/`AU_DWS` `:3221`/`:3218`.

  Reporting: `AU_Q_NM_DEM_L`, the tilts and `_REP`. It is in **no** `pe_*` term.
- **`AU_QM_GAP`** (18 readers):
  - all 15 `pe_*` terms (lag 1);
  - `AU_IH_HAT` `:2522`;
  - `AU_INC_OUT_GAP` `:2474` (the NFA income leg);
  - `AU_IV_M` `:3119` (into `AU_YHAT_DOM` → `AU_YHAT_NM`, the h-vectors' first slot);
  - `AU_X_RES_USE` (reporting);
  - `AU_Q_M`.
- **`AU_YHAT_DW_GAP`** (20 readers):
  - all `pe_*` terms;
  - `AU_DLN_C` `:2228` (the rent leg → `AU_XDD`, `AU_B_H`, `AU_YHAT_DOM`);
  - `AU_K_DW_USE`, `AU_C_RENT_K` → `AU_Q_NMK_DEM_L` → `AU_YHAT_NMK_DEM` (non-market output);
  - `AU_DWS` → `AU_C_RDEV` → `AU_YER`;
  - `AU_Q_DW`.
- **`AU_YHAT_NMK_GAP`** (16 readers): all `pe_*` terms, `AU_IH_HAT`, `AU_EPS_NMK` (no reader), and `AU_NMKS` → `AU_NLEAF_NMK` → `AU_N_NMK`.
- **`AU_YHAT_AG_GAP`** (4 readers): `AU_X_AG_USE` → `AU_X_NR` (non-resource exports) `:2774`, `AU_IV_AG` → `AU_YHAT_DOM`, `AU_YHAT_NONFARM`
  (no reader), and `AU_Q_AG`.

**Block-side history readers** (the estimates that move):
- `consumption.m:175, :261` (`AU_DLN_C` rent leg; `AU_YH_RATIO` reads the NMK/DW gaps);
- `dwelling.m:92-95` (the `AU_IH_HAT` history);
- `wages.m:54-57` (the `AU_PV_U` history, loadings ≤ 6e-4);
- `fiscal.m:947-1009` (the C-D1 `eps_nmk` inversion, which holds by construction);
- `supply.m` (the M5 history and `AU_YHAT_NM`'s IV/rent legs).

## 2. The design question

### (a) gap history = the measured cycle, gap-law residual = law vs data, add-factor = trend

| gap | consistent with its equations? | what (a) needs |
|---|---|---|
| NM | yes. The identity makes the gap data-implied for ANY add-factor history, so (a) only chooses the split | history = `w·HPc(log Q_NM − QN_NM_L)` + the N1.6c constant; `AU_QADJ_NM` follows from `build_sector_layer` unchanged |
| M | needs a residual | `+ res_AU_QM_GAP` in `exports.mod:203-205` (the joint inherits it). It is production's `eps_q_m`, zero on the projection, not in the host carry list (`auspac_baseline.m:573-610`) |
| DW | yes | `res_AU_YHAT_DW_GAP` carries law vs data; `AU_DWS` stays 0 on history because `res_AU_DWS` exists (`supply.mod:1269-1273`, the IGDW design), so `AU_C_RDEV` = 0 and GDP history are exact |
| AG | yes | `res_AU_YHAT_AG_GAP` carries the innovations |
| NMK (state) | yes for the gap; ⚠ **`AU_NMKS` (`supply.mod:707`) has no residual** | either `AU_NMKS` takes the AR accumulation of the residuals (IG6's efficiency reading, which moves non-market employment at the launch; see §3.3), or `+ res_AU_NMKS` keeps `AU_NMKS` ≡ 0 on history (the DWS pattern) |

- **Adding-up.** Exact under (a) [stated, C0c 2.0e-16]. `AU_Q_k` stays the ABS panel/1000 and `AU_SD` = wedge − TLS (`build_sector_layer.m:252-255`),
  so both are unchanged bit-for-bit. Only the add-factor/gap split moves.
- **The NMK output identity** keeps its own split (`AU_YHAT_NMK_DEM` + `AU_QADJ_NMK`), so this row does **not** make `AU_QADJ_NMK` trend-only.
  That needs `AU_YHAT_NMK_DEM` to become a true gap, which is the "potential by aggregation" upgrade §1.-539 parked for after IG6. It is a separate
  question, not this row.
- **(b) is rejected** for the reasons in §0.1.

### The trend, and why HP1600 on (log Q − capacity)

T1 measures four trend definitions (`t0.txt` §T1).
- **A constant is unusable.** The mining measured-minus-capacity drifts −0.27 %/q. A constant leaves a gap with sd 0.110, launch −0.20, and a law
  residual with AR1 0.80.
- **A linear trend loads the farm launch.** The farm gap at launch is +0.114, so farm output would fall 11 % on the projection on a trend choice.
- **HP1600** gives:
  - law residuals that are white for mining, NMK and farm (AR1 −0.05 / +0.01 / +0.21);
  - OLS ρ equal to the live ρ (§0.2);
  - small launch values;
  - the family's own estimation object.
- **Two objects were compared:**
  - (i) the HP cycle of `log Q_k − capacity_k`, where capacity is the identity's gap-free law (proposed: the add-factor becomes a smooth trend,
    sd(ΔQADJ) M 0.0215 → 0.0020, NM 0.0140 → 0.0010, DW 0.0024 → 0.0013, AG 0.0613 → 0.0050);
  - (ii) the HP cycle of `log Q_k` alone, which is exactly production's object (the alternative arm: corr with (i) 0.87–0.995, launch values within
    0.002, sd(ΔQADJ) 0.0050 / 0.0057 / 0.0015 / 0.0095, because the add-factor then also carries capacity's own HP cycle).

  (i) keeps the identity's meaning (utilisation against the model's capacity) and R351's "add-factor ≈ trend". (ii) is independent of the K
  re-anchoring row that follows (`HPc(capacity)` has sd 0.003–0.0095). That trade is in §6.
- **The N1.6c normalisation is kept on the market gap** (§1.-490: its 12-q launch-window mean equals `AU_Y_GAP`'s). The shift is −0.0042. Without it,
  the price host's carried 12-q residual mean would move by −6.5e-4/q, a permanent −0.065 %/q drift in the market VA price at `res_decay` = 1.0. With
  it, the move is −2e-6/q (T2).

### Estimators that re-estimate (their estimates will move) [stated readers; the size of each move is unmeasured]

- **PAC NLS hosts with gap legs in `pe_*`:** consumption, business investment (non-mining), dwellings, market employment (plus the
  `au_l_ygap_sr`·YNMD leg, ported), and the market VA price (plus `au_pq_ygap_sr`·YNMD, calibrated 0.09/w).
- **Imports:** the target reads `chi_m_cyc_w`·YNMD(−1), IMPOSED. `au_ecm_pac_m` is estimated and has been knife-edge since SPM8L1 (0.1277 → 0.1240).
- **Exports:** `AU_X_NR` reads `AU_X_AG_USE`.
- **Wages:** the `AU_PV_U` history.
- **Dwellings:** the `AU_IH_HAT` history (`au_ih_hat_y`/`rho`).
- **Financial:** `res_AU_INC_OUT_GAP`.

**Not moved:**
- the gap-law coefficients themselves (ported; T3's re-estimates are pointers only);
- the h-vectors (minted from the ported object);
- `au_theta_dem` (Check A).

One coefficient question is raised and not taken. On the measured cycles, the NMK response to the measured market cycle is −0.248 (se 0.106), t vs
the live +0.12 = −3.5. On production's object it is −0.096 (0.083), t −2.6. This is a disclosure or a later row. It is not part of N1, since CLAUDE.md
says "never impose a stylised fact against a significant estimate", and the reverse holds too: do not re-estimate it inside a history row.

## 3. Tier 0 results (`evidence/sp_n1_t0/t0.txt`)

### 3.1 C0: PASS [stated]

- Every add-factor equals `log AU_Q_k − law` to 0.0.
- `AU_Q_NMK_L = AU_QN_NMK_L + AU_YHAT_NMK_DEM/w` to 0.0.
- The gap laws hold with zero residual (≤ 1.7e-18), and `AU_YHAT_AG_GAP`, `AU_NMKS`, `AU_DWS`, `AU_EPS_NMK` and `AU_C_RDEV` ≡ 0.
- Adding-up: `|YER − TLS − SD − ΣQ|/YER` ≤ 2.0e-16, and `AU_Q_WEDGE = TLS + SD` exactly.
- The NMK capacity is reproducible inside `build_dbase` from `AU_K_G_L` and `AU_YSTAR_L` (`AU_NMK_RESID` ≡ 0; law vs `AU_QN_NMK_L` 0.0).
- Record add-factor sd: 0.110 / 0.049 / 0.031 / 0.013 / 0.118. Mining's is up from the audit's 0.068 because SP.DN3 put the ABS mining stock into
  `AU_QNM_CYC`.

### 3.2 T1: HP1600 on (log Q − capacity), the proposal

| sector | gap sd: record → new | corr(new, record) | launch 2026Q2: record → new | add-factor sd(Δ): record → new | law-residual sd (AR1) | corr(new, `AU_Y_GAP`) |
|---|---|---|---|---|---|---|
| M | 0.0085 → 0.0247 | +0.10 | +0.0059 → +0.0152 | 0.0215 → 0.0020 | 0.0193 (−0.05), new `res_AU_QM_GAP` | −0.14 (record +0.32) |
| NM (unweighted; weighted ×0.583) | 0.0254 → 0.0143 | +0.19 | weighted −0.0085 → −0.0069 (N1.6c) | 0.0140 → 0.0010 | (identity) | **+0.79** (record +0.23) |
| NMK state | 0.0032 → 0.0098 | −0.09 | +0.0004 → −0.0148 | (`AU_QADJ_NMK` not this row's) | 0.0101 (+0.01) | +0.18 (record +0.37) |
| DW | 0.0084 → 0.0047 | +0.05 | +0.0001 → −0.0028 | 0.0024 → 0.0013 | 0.0020 (+0.77) | −0.14 |
| AG | 0 → 0.0800 | n/a | 0 → −0.0052 | 0.0613 → 0.0050 | 0.0557 (+0.21) | +0.16 |

DW's residual AR1 of 0.77 says the HP cycle is less persistent than ρ_dw = 0.945 implies on the residual. The OLS ρ is 0.925 (se 0.038), so the
coefficient is fine, and the dynamics sit in the residual's colour. Disclose this; no action.

### 3.3 T2/T3: launch arithmetic (coefficients held, nothing re-estimated: what to WATCH, not predictions)

- **`pe_*` at Q1.** The raw changes are ≤ 5.9e-4 (`pe_pi_gap`). After the host weights the largest is `pe_yh` −3.4e-5/q. `AU_YHAT_NM` moves
  +7e-5 at launch through `AU_IV_M`, `AU_IV_AG` and the rent leg, and `AU_IH_HAT` −0.0016.
- **The market gap's direct legs.** At T: employment −6e-5, prices +2.4e-4 /q, import target +0.0014 (log). With N1.6c, the 12-q means move
  ≤ 2e-6 for employment and prices; the import target's moves −6.4e-4. `AU_QADJ_NM` shifts −0.0027 at launch, and **a recalibrated MUP absorbs it
  one-for-one** [inferred, `auspac_baseline.m:1037`]. The projected market gap is then unchanged apart from the Q1 lag reads.
- **Sector levels on the projection** (add-factor held at its new value; capacity and forcing held):
  - mining dgap +0.0094 → Q4 −0.78 %, long run −0.94 % (−0.69 $bn, −0.10 % of GDP);
  - dwellings −0.0029 → +0.06 % at Q4, +0.29 % long run;
  - farm −0.0052 → +0.41 % at Q4, +0.52 % long run.

  The market residual and MUP take the long run.
- **NFA income leg.** `phi_fo·wqn_m·100·dQM` = +0.077 at launch, decaying at 0.635, so about +0.21 cumulative into `AU_NFA_GDP` [inferred].
- **NMK and `AU_NMKS`.** The launch residual is −0.0130. If `AU_NMKS` carries it (IG6 form), `AU_NMKS(T)` = −0.0155 and the non-market employment
  leaf moves −0.0039 at launch. It decays at 0.21, so non-market employment would fall ~0.4 % (~18k of 4.57m) over Q1–Q2, about +0.1 pp on the u-gap
  [inferred]. With `res_AU_NMKS`, it is 0.

## 4. The row: SP.N1

### 4.1 Code changes

1. **`auspac/data/build_dbase.m`** behind `AUSPAC_N1_GAPS` (default on; `=0` reproduces the record, control C0).
   - Read the five `sector_va_panel.csv` columns before `:1070`. Today the panel is read at `:1329` for mining/farm only.
   - Use `data/pac_helpers/hp_filter.m` (λ 1600, the project convention, byte-identical to the numpy form in `tools/sp_n1_t0.py`).
   - Build the capacities:
     - M = `AU_QNM_CYC + AU_QM_TREND + (1−κ_qk_m)(ELS − QM_TREND)` (`:1061-1068`);
     - NM = `AU_QN_NM_L`;
     - DW = `κ_qh·log AU_KH(−1) + (1−κ_qh)·ELS` (`:646`, `:805`);
     - AG = `ELS`;
     - NMK = the `AU_QN_NMK_L` law on `AU_K_G_L` and `AU_YSTAR_L` (after `:1384`).
   - Replace the histories:
     - `AU_QM_GAP` at `:1070-1074`;
     - inside the M5 loop (`:1159-1260`): `DW`, `AGG` and `YNMD` (`w·HPc` + the N1.6c constant; the fixed point collapses to one pass);
     - `NMK`, assigned at `:1428`.
   - The accumulator `QDEM`, `KDWU`, `XRES`, `XAGU`, `AU_XDD` and `RENTV` keep running on the new `DW`/`AGG`/`dQMG` (`AU_Q_NM_DEM_L` stays the
     reporting object, `theta_dem` 0).
   - A C-DP5-style lock: the five sector series equal `build_sector_layer`'s to 1e-10.
2. **`auspac/blocks/exports.mod:203-205`**: `+ res_AU_QM_GAP` (varexo). Update the disclosure at `exports.m:200-203` (eps_q_m now has a history).
3. **`auspac/blocks/supply.mod:707`**: `+ res_AU_NMKS` (varexo; the DWS pattern, recommended, see §6). `AU_NMKS` history stays 0 (`supply.m:11`).
   The inline form that §1.-555 needed for MCE scale is kept.
4. **`auspac/data/build_sector_layer.m`**: no change. The add-factors follow. Its `:38-45` print of each add-factor's 40-q slope becomes the trend slope.
5. **The joint, MCE and HY models** are regenerated by the pilot / `build_joint_mce.m`, with two new varexo.

### 4.2 Controls

- **C0** (switch off): the dbase equals the record (0.0 on every series). `res_AU_QM_GAP` and `res_AU_NMKS` are ≡ 0, and the pilot reproduces the
  record's estimates.
- **P1** (in `build_dbase` / `build_sector_layer`, with an offline mirror by `tools/sp_n1_t0.py` against the new dbase):
  - (a) each gap equals its HP1600 cycle (NM: `w·`cycle + N1.6c constant) to 1e-10;
  - (b) `AU_Q_k` and `AU_SD` equal the record to 0.0, `AU_Q_WEDGE = TLS + SD` and `|YER − TLS − SD − ΣQ|/YER` ≤ 1e-12 (the **discrepancy ≡ 0
    invariant**; the projection's SD → 0 is unchanged and judged by Check SEC S1);
  - (c) `AU_QADJ_k = log AU_Q_k − law` to 1e-12, with sd(ΔQADJ) within ±10 % of the T1 values;
  - (d) `res_AU_DWS = −res_AU_YHAT_DW_GAP` and `res_AU_NMKS = −res_AU_YHAT_NMK_GAP` exactly; `AU_DWS`, `AU_NMKS` and `AU_C_RDEV` ≡ 0 on history;
    `AU_EPS_NMK = res_AU_YHAT_NMK_GAP` (fiscal C-D1);
  - (e) the minted h-vectors (`*_design2_mint.txt`, `*_block_report.txt`) equal the prior run's to 1e-15.

### 4.3 Bars

- Pilot ALL PASS.
- C1: exactly the declared changes (varexo +`res_AU_QM_GAP`, +`res_AU_NMKS`; two equations changed; `mod_sha1` changes).
- Check H: `AU_QM_GAP` and `AU_NMKS` leave the residual-free set.
- Check SEC S0–S5.
- Check RC with a **fresh recalibration**. Do not set `SCREEN_SKIP_RECAL` unless the clone chain ran it: MUP must absorb the market add-factor shift.
- Screen W3e true.
- **No NEW R0 LR FAIL row against `auspac/aux/lr_pin.txt`.** Diff every FAIL row; watch the R0 NFA row (the income leg) and the R345/R350 open rows.
- No R0 panel cell changing sign above 0.05.
- **Launch trigger (STOP to the principal):** |YUP| above twice the control's, or GDP/consumption levels over Q1–Q4 moving more than 1 pp from the
  C0 control. Also print the Q1–Q12 sector-level paths beside it: the mining, farm and non-market-employment arithmetic of §3.3.

## 5. Risks

1. **The launch carry through re-estimated speeds.** This is unmeasured and the main risk. The imports EC has been knife-edge since SPM8L1, and the
   SP.H2aR5 lesson applies: a YUP doubling is the signal. The arithmetic above holds coefficients fixed.
2. **HP end-point.** At the sample end the two-sided filter is one-sided, so launch cycles are pulled toward 0 and are revised every vintage. The
   quarterly update re-runs `build_dbase`, so this is consistent, but the launch gaps are revisable. Disclose it.
3. **Mining.** The measured cycle is three times the record's sd. Its launch value (+0.015) carries into `pe_*` (h ≤ 0.029), `AU_IV_M` and the NFA
   income leg, and mining output's long-run level moves −0.9 % relative to the record convention.
4. **NMK classification.** `res_AU_NMKS` treats history's measured non-market innovations as not-efficiency. The IG6 form would treat them as
   efficiency (P-4 governs simulated shocks, not history). The u-gap launch effect without the residual is about +0.1 pp. ABS non-market volumes are
   partly input-based [assumed, not checked here], which favours the not-efficiency reading.
5. **The K row (R351's next).** Re-anchoring the capital stocks changes `QN_NM_L`, so under object (i) the gaps move a little (`HPc(capacity)` sd
   0.006 for NM). Object (ii) would not move.
6. **`AU_QADJ_NMK` still carries the non-market cycle**, because the identity's object is `AU_YHAT_NMK_DEM`. Disclose it; it is the post-IG6
   "potential by aggregation" question.
7. **Adjacent and not in scope.** `AU_YHAT_NM`, the h-vectors' first slot, is an expenditure-law history. Production's `yhat_nm` was estimated on the
   HP cycle of market VA (`estimate_esat_bvar.m:70`). The re-audit does not list it, so it is a candidate for a follow-up row.

## 6. For the principal (only if the default is not accepted)

- **(i) or (ii).** (i) is the HP cycle of `log Q − capacity` (default: the add-factor becomes trend-only, the gap is utilisation against the model's
  capacity). (ii) is the HP cycle of `log Q` (production's estimation object, independent of the K row). Launch values agree to 0.002 and the
  ρ re-estimates match the live ρ either way.
- **`res_AU_NMKS`** (default; the DWS pattern) or the IG6 efficiency reading on history.
