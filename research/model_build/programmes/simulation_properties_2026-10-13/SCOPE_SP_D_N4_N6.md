<!-- model-sha1: 0b94a2132b132c7b086a3a21e0db281b89e0f399 | repo-head: 3ea9cfb | flags:  | written: 2026-10-27 -->
# SCOPE — batch SP.D rows N4, N5, N6 (R349, register §1.-1038)

Scoping only: no MATLAB run, nothing under `auspac/`, `archive/`, `data/` or the register edited. Source rows: `AUDIT_SP_HISTORY_REAUDIT_2026-10-27.md`
N4–N6. Doctrine R272 (history = actual data; if the model fails on data, re-spec or calibrate, never revert). Tier 0 is offline Python on
`auspac/data/dbase_updated.mat` (dated 2026-10-27 07:15, 1993Q1..2026Q2) and the compiled dd object `auspac/aux/auspac_model_object.json`
(model-sha1 above, FRESH per `model_facts.py --check`).

| row | script | output |
|---|---|---|
| N4 | `tools/sp_d_n4_piw_gap.py` | `evidence/sp_d_t0/sp_d_n4_piw_gap.{txt,csv}` |
| N5 | `tools/sp_d_n5_wnmk.py` | `evidence/sp_d_t0/sp_d_n5_wnmk.{txt,csv}` |
| N6 | `tools/sp_d_n6_core_rents.py` | `evidence/sp_d_t0/sp_d_n6_core_rents.{txt,csv}` |

Each script first rebuilds the CURRENT history from its code path and asserts it against the dbase (all controls 0.0e+00 or ≤ 2e-18). Raw ABS downloads
used only for this Tier 0 sit in `evidence/sp_d_t0/raw_abs/` with `SOURCES.txt` (query URLs). Every ABS code quoted below is read from the ABS
codelist saved beside the data, not typed from memory.

---

## N4 — AU_PIW_GAP as its law defines it

**Now [stated].**
- History, `auspac/data/build_dbase.m:274-279`: `pi_w_q = 100*diff(log(AU_W))`; `AU_PIW_GAP = pi_w_q - mean(pi_w_q)`. That is wage growth less its
  sample mean (C0 reproduces it exactly).
- Live law, `auspac/model/consumption_joint.mod:2597` (generated from `auspac/blocks/prices.mod:871-872`, `AU_PIW_LIVE`, renamed):
  `AU_PIW_GAP = res_AU_PIW_GAP + 100*(diff(log(AU_W)) - diff(AU_PROD_LAB)) - AU_PIBAR`. Production's object is `pi_w - pibar_au` with `dln_lambdaN`
  netted (ROW 11.26).
- On history `res_AU_PIW_GAP` is not on the dbase. `calibrateresiduals` (`auspac/parity/auspac_baseline.m:147`) therefore sets it to CUR − LAW:
  sd 0.64, range −3.76..+4.78 %/q (the audit's 4.78). In projection it is 0, so the series switches from the sample-mean object to the law object at T+1.
- Readers in the joint model: the price host contemporaneously (`:2588`, `au_pq_ulc_sr*AU_PIW_GAP/100`, au_pq_ulc_sr 0.3488); `pe_pq_o`/`pe_pq_hat` at lag 1
  (`:2582`, `:2585`; h 0 and 0.0534, the latter × au_pq_hat_tw 0.01); `AU_PQ_HAT` at lag 1 (`:2600`, a_pQ_w 0.4367; it enters the target only as
  `0.01*AU_PQ_HAT`, `:2594`); `AU_PI_Q_DW` contemporaneously (`:2546`, phi 0.0967); `AU_PIQ_PHIL_REP` (`:2603`, reporting).
- Every input of the law is on the dbase from pilot step 1: AU_W (`build_dbase.m:270`), AU_PIBAR (`:350`), and `AU_PROD_LAB = AU_EFF_L + AU_LSUP_L - AU_NSUP_L`
  (`build_dbase.m:789-791`; the identity is materialised at `auspac/blocks/supply.m:1455` and `joint :3044`).

**Tier 0 [stated, `sp_d_n4_piw_gap.txt`].**

| %/q | CUR (now) | LAW | LAW − CUR |
|---|---|---|---|
| 1995Q1+ mean / sd | +0.027 / 0.802 | +0.010 / 1.088 | −0.017 / 0.643 |
| 1995Q1–2019Q4 mean / sd | −0.008 / 0.781 | −0.063 / 0.807 | −0.056 / 0.339 |
| 1995Q1+ ex 2020Q1–2021Q4 | sd 0.759 | sd 0.781 | corr 0.897 |
| corr(CUR, LAW) 1995Q1+ | | | 0.810 (0.910 pre-2020) |
| trailing 8q mean | +0.256 | +0.347 | |
| launch 2026Q2 | +0.461 | +0.544 | +0.083 |

- Decomposition over the whole sample: 100·dlog AU_W +0.856 − 100·dAU_PROD_LAB 0.270 − AU_PIBAR 0.632 = −0.046 %/q. The law history is close to
  mean zero without demeaning (stated in the `prices.mod:864-867` P50 comment, which measured +0.025 before SP.H7).
- **The outliers are COVID steps in the trend, not wage data.** AU_PROD_LAB carries steps of −3.49 (2020Q2), +5.08 (2020Q4) and −1.37 (2022Q1) %/q
  (trend hours per head −3.07/+1.91, trend efficiency +3.17/−2.36). LAW is therefore +6.67 in 2020Q2, −5.30 in 2020Q4 and +0.36 in 2022Q1 (CUR −1.26).
  Before 2020, LAW − CUR is a level difference only: sd 0.34, range −0.62..+0.21.
- SP.H7 denominator [stated]: AU_W is COE per employee while AU_PROD_LAB is per person employed (`wages.m:310`). The employee share rises 0.835 → 0.912
  (+0.059 %/q). This is the main source of LAW's −0.06 %/q pre-2020 mean. It is the law's own definition: disclose it, do not fix it in N4.
- Downstream constructions, rebuilt here from their own code (each reproduces the dbase exactly from CUR):
  - (a) AU_PQ_HAT (`prices.m:228-243`): sd 0.363 → 0.507, corr 0.776, max 1.19 → 2.88 (the COVID steps), launch +0.106 → +0.167.
  - (b) res_AU_PI_Q_DW: sd 1.0027 → 1.0028. Inert.
  - (c) the price-host fit through the contemporaneous leg: ±0.22 %/q sd shift, −1.31..+1.67 at the COVID quarters.
  - pe_pq_hat: sd 0.07 %/q.
  - (d) AU_PIQ_PHIL_REP: mean 0.638 → 0.621. Reporting only.

**Which estimates can move [stated, with one inference].**
- `prices.m:2201` native PAC NLS (EC, lag, ULC) is printed as a comparator and overwritten by the port.
- `prices.m:2218` conditional NLS of `au_pq_pac_L1` (full sample).
- `prices_xcovid_nls.m` (`prices.m:2224`) decides the lag: it is ESTIMATED only if |t| ≥ 1.96 on the ex-2020Q1..2021Q4 sample, with one dummy per
  quarter. Today it is ported at 0.3037 (ex-COVID t 0.65; `prices_block_report.txt:26`). The 2020 steps fall inside the dummy window. 2022Q1
  (+1.63 in LAW − CUR) does not.
- No `dyn_ols` reads AU_PIW_GAP. The five diagonal AR OLS calls were retired (`prices.m:2151-2154`). The companion law coefficients are typed
  ports (`prices.m:154-167`); rho_pdw and phi_w_pdw are ports.
- h-vectors are minted from companion coefficients, not from data, so they should not move [inferred].

**Identity on history needs no residual [stated].** All three inputs are dbase series, so `res_AU_PIW_GAP ≡ 0` on history by construction. Keep
the residual in the equation for shocks and leave it at zero on history.

**Minimal row SP.D-N4.**
1. In `build_dbase.m`, move the AU_PIW_GAP construction below `:791` and write the law:
   `AU_PIW_GAP = 100*(diff(log(AU_W)) - diff(AU_EFF_L + AU_LSUP_L - AU_NSUP_L)) - AU_PIBAR`, NaN where an input is NaN.
   Mark the old demeaned form `[superseded]`, and update the stale comments at `build_dbase.m:71` and `prices.mod:864-867`.
2. Add a control in `prices.m`, before `:228`: the dbase AU_PIW_GAP satisfies the joint law to 1e-12 against `dbase.AU_PROD_LAB` (after supply), and
   `res_AU_PIW_GAP` is absent or zero. Check H style; it can be seen to fail on the old history.
3. Nothing else changes. AU_PQ_HAT, AU_PI_Q_DW and AU_PIQ_PHIL_REP rebuild from the new series automatically.

**Bars (fixed before the run).**
- **B1** The identity control passes. The in-pilot AU_PIW_GAP equals this Tier 0's LAW column to 1e-10: 1995Q1+ mean +0.0104, sd 1.0884, launch +0.5444.
- **B2** `au_pq_pac_L1`: report the ex-COVID t. If it stays below 1.96 the port 0.3037 stands. If it crosses, rule RI.G applies (estimated) and is
  disclosed as the row's one estimate move. That is not a kill.
- **B3** The R347 landing bar, batch-wide: no new R0 LR FAIL row against `lr_pin`, W3e true, no sign change in an R0 panel cell above 0.05.
- **Prediction, not a bar** (per the memory "predict nothing from one equation"): if B2 keeps the port, the IRF panel moves only through h. h is
  unchanged [inferred], so expect panel cells within rounding. Read every D row regardless.

**Risks.**
- The COVID trend steps enter AU_PQ_HAT and the NLS sample. The remedy if B2/B3 fail is a dummy or calibration (R272), never the demeaned proxy.
- The 2022Q1 trend-efficiency step (−2.36) sits outside the RI.G dummy window.

---

## N5 — AU_PI_W_NMK on the public-sector WPI

**Now [stated].**
- History, `prices.m:1671-1682`: `pwn = rho_wnmk*pwn(-1) + (1-rho_wnmk)*100*dlog(AU_W)` (rho_wnmk 0.1957). `res_AU_PI_W_NMK ≡ 0`
  (`prices.m:1718`, asserted at `:2036`, control T13-C4).
- Law (`joint :2663`, port of `au_pac.mod:2452`): production's `pi_w_nmk` is "Non-market (public) wage inflation … AR(1) follower of pi_w … drives
  pi_g via the Baumol leg" (`archive/au_pac.mod:267`), with `prod_pub = 0` "public-sector productivity growth ~0 (Baumol)" (`:1232`).
- Its only reader is `AU_PI_G = 0.54*(AU_PI_W_NMK - 0) + 0.46*AU_PIBAR + res_AU_PI_G` (`joint :2666`; rho_pg 0).
- AU_PI_G's history is already data: the non-market VA deflator, industries O+P+Q (`data/build_industry_deflators_q.py:56`), SP.H2b,
  `prices.m:1696-1706`. `res_AU_PI_G` is data minus the law, so AU_PI_W_NMK's history only shapes `res_AU_PI_G`, plus the launch state through rho 0.1957.
- Nothing is estimated on it: alpha_pg, rho_pg, prod_pub and rho_wnmk are ports (`prices.m:1646-1655`).

**Data [stated].** `data/abs_6345_wpi_sector_public_private_sa.csv` (ABS:WPI(1.2.0), INDEX THRPEB = total hourly rates of pay excluding bonuses, SA, Australia):
- SECTOR codes from the ABS codelist CL_SECTOR (`raw_abs/abs_wpi_1.2.0_structure.xml`): **1 Private, 2 Public, 7 Private and Public**. The repo file
  holds 2 and 7 only. Check C1: SECTOR 7 equals `data/abs_rba/abs_6345_wpi_total_sa.csv` exactly over 115 quarters, so 7 is the total and **2 is public**.
- Coverage 1997Q3..2026Q1, so growth runs from 1997Q4. The 2026Q2 point exists at the ABS: the fetched file has it, and the repo file differs from
  it by ≤ 0.2 index points (SA revisions).
- **Data gap:** the launch quarter needs a refreshed fetch into `data/`.

**Concept [stated, with a recommendation].** Two candidate data concepts:
- (a) **WPI public**: a composition-fixed wage RATE for public-sector jobs in all industries. It matches production's label "public wage".
- (b) **Compensation per non-market employee**: Labour Account COE for O+P+Q (`data/abs_rba/labour_account_2026q2/DO016-DO018.xlsx`, series
  A85392877J, A85393097L, A85393387K), over LA employed persons × the LFS non-market employee share. This is the SP.H7 construction of AU_W over the
  industries AU_PI_G prices, so it is the closer match to the market wage AU_W and to a ULC law.

Tier 0 favours (a) on the evidence available:

| | (a) WPI public | (b) Labour Account |
|---|---|---|
| quarterly sd (%/q) | 0.25 | 1.39 |
| year-ended corr with the non-market deflator | 0.485 | 0.279 (current history 0.421) |
| AU_PI_G law residual sd, 1997Q4+ (current 0.855) | 0.799 | 0.987 |

(b)'s quarterly industry COE is noisy. Recommend **(a)**, as R349 words it. Disclose:
- the rates-versus-earnings mismatch with AU_W (COE per employee). WPI public runs 0.18 pp/yr below the current history, 5.2 log points over 1997Q4–2026Q2;
- (b) as the rejected alternative, with the reason.

**Tier 0 [stated, `sp_d_n5_wnmk.txt`, 1997Q4+].**

| %/q | current | WPI public | WPI total | LA COE/employee O+P+Q |
|---|---|---|---|---|
| mean | 0.854 | 0.809 | 0.771 | 0.886 |
| sd | 0.647 | 0.252 | 0.213 | 1.388 |
| corr with current | 1 | 0.170 | 0.188 | 0.478 |
| trailing 4q | 1.162 | 0.789 | 0.785 | 0.852 |
| launch 2026Q2 | 1.246 | 0.917 (fetched) | 0.807 | n/a (ends 2026Q1) |
| res_AU_PI_G sd, 1995Q1+ | 0.863 | 0.813 | 0.808 | 0.998 |

- `res_AU_PI_W_NMK` on data lags (WPI public): mean −0.037, sd 0.65.
- Launch effect [inferred from the law]: AU_PI_W_NMK(T) −0.33 gives AU_PI_W_NMK(T+1) −0.064 and AU_PI_G(T+1) −0.035 %/q, decaying at 0.1957.
  That is a permanent non-market price level of about −0.04 %, which reaches the projection only through AU_P_QG_L and the nominal government aggregates.

**Coverage before 1997Q4.** Splice: keep the current law history (smoothed AU_W, residual 0) for 1993Q2–1997Q3, then the data. 11 quarters of the
1995Q1+ window are pre-WPI; disclose this. No earlier ABS public wage-rate series is in the repo.
- [stated] The Labour Account series start in 1994Q3.
- [inferred] It could serve as a splice source for 1994Q4–1997Q3, but it is noisy; not recommended.

**Minimal row SP.D-N5.**
1. Data: fetch ABS:WPI(1.2.0) `1.THRPEB.2+7.TOT.20.AUS.Q` to 2026Q2 into `data/abs_rba/` through a small builder, or extend an existing one, with
   C1 (sector 7 equals the total file) as its control.
2. `prices.m`: after the pwn loop (`:1682`), the SP.H2b overlay pattern. Before 1997Q4 the law history stands; from 1997Q4,
   `res = 100*dlog WPI_pub - (rho*pwn(t-1) + (1-rho)*g13_piw(t))` and `pwn(t) = data`. Store `dbase.res_AU_PI_W_NMK`. `res_AU_PI_G` then
   recomputes against the new pwn, since the `h2b_res_g` loop already reads pwn.
3. Amend T13-C4 (`:2036`) to assert `res_AU_PI_W_NMK` equals the overlay residual exactly, and T13-C1 (row 1's law re-evaluation) to the
   data-overlay form, as SP.H2b did for AU_PI_G.

**Bars.**
- **B1** In-pilot AU_PI_W_NMK equals WPI public growth from 1997Q4 to 1e-10. Mean 0.8085, sd 0.2522 over 1997Q4+. Launch +0.917 if the 2026Q2
  fetch lands; if not, the launch quarter falls back to the law and that is disclosed.
- **B2** `res_AU_PI_G` 1995Q1+ sd within ±0.01 of this Tier 0's 0.813.
- **B3** The batch landing bar (as N4).

**Risk.** Low. No estimate reads it, and the launch effect is −0.035 %/q on the non-market deflator for one quarter, decaying.

---

## N6 — core CPI and the CPI rent leg on CPI components

**Now [stated].**
- CPI aggregate (`joint :2747`, `:2750`, `:2678`):
  - `AU_PI_AU_CORE = AU_PI_C + res_AU_PI_AU_CORE`. The history is AU_PI_C, the HFCE IPD A2303940R since SP.H2c (`prices.m:1810-1822`), with residual ≡ 0 (`:1830`).
  - `AU_PI_AU = 0.17*FOOD + 0.07*EN + 0.065*(AU_PIBAR + AU_PI_Q_DW) + 0.695*CORE`, no residual (`prices.m:1823`).
  - `diff(log(AU_PQ)) = AU_PI_AU/100 + res_AU_PQ_C`. AU_PQ is headline CPI data; the residual bridges it.
  - FOOD and EN are already CPI-component data (SP.H2c, `prices.m:1270-1285`).
- The rent leg `AU_PIBAR + AU_PI_Q_DW` is the dwellings VA deflator (`auspac/blocks/h2b_dwelling_overlay.m`). AU_PI_Q_DW is also the
  ownership-of-dwellings deflator (`AU_P_QDW_LEVEL`, `joint :2549`), so it cannot be overwritten with CPI rents.

**Is AU_PI_AU_CORE live? [stated]** Yes, but only contemporaneously. It feeds AU_PI_AU, which feeds the CPI AU_PQ, and AU_PQ is live (AU_PI_GAP, the
policy rule, wage indexation). The other reader of AU_PI_AU is AU_PI_AU_NONTRAD (`:2660`, reporting). No equation reads a lag of AU_PI_AU,
AU_PI_AU_CORE or the rent leg, and no estimator reads them (the weights are ports, `prices.m:1733`).

Consequence [inferred]:
- The N6 history change moves only residual histories: `res_AU_PQ_C`, `res_AU_PI_AU_CORE`, and the new rent residual. AU_PI_AU_NONTRAD's history
  moves too.
- Under the default `'rebase'` none of these is carried, since the rebase list touches real targets and SP.LD price stars only
  (`auspac_baseline.m:353-` and `:513-516`). So **the no-shock path and every IRF should be bit-identical.**
- Under the non-default `'hosts'` carry, `res_AU_PQ_C` IS carried (`:577-611`) and its trailing mean goes to ~0. Disclose this.

**Data [stated].**
- Neither repo CPI file holds rents or a trimmed mean:
  - `data/abs_6401_cpi_components.csv` (ABS:CPI(1.1.0)): INDEX 10001, 20001, 40055, 40081, 115524 only.
  - `data/abs_rba/abs_6401_cpi_v2_q_raw.csv` (ABS:CPI(2.0.0)): the same five codes.
  - `abs_cpi_components_q.csv` is built from those two.
  - A repo-wide grep found no trimmed-mean or CPI-rents series.
- Downloads needed, codes from the saved ABS codelists:
  - **Rents**: ABS:CPI(2.0.0) INDEX **30014** ("Rents", expenditure class) or **115522** ("Rents", sub-group). Original, REGION 50, 1972Q3..2026Q2.
    The two differ by ≤ 0.023 %/q (rounding).
  - **Trimmed mean**: INDEX **999902** ("Trimmed Mean"); weighted median **999903**. Not in the quarterly CPI(2.0.0). They are in
    **ABS:CPI_Q(1.0.0)**, TSEST 20 (SA), 1982Q1..2026Q2.
  - "All groups CPI excluding food and energy" (131197) is in the codelist, but neither quarterly dataflow returned it.

**The core concept.** The aggregation identity defines core as the CPI excluding food, energy and rents at the model's weights. So the data object
the identity defines is `CORE_IMPL = (100*dlog AU_PQ - 0.17*food - 0.07*energy - 0.065*CPI rents)/0.695`, built from ABS components.
- It makes the CPI identity hold exactly on data: `res_AU_PQ_C ≡ 0`, by construction.
- The trimmed mean is an exclusion statistic of a different kind. Putting it in the identity leaves `res_AU_PQ_C` with sd 0.34 (worse than today's
  0.32). It belongs as a comparator or reporting series, not the core component.
- Recommend CORE_IMPL. Disclose that it carries the fixed-weight approximation and is original, not seasonally adjusted. Its outliers are 2000Q3
  (GST) +3.92 and 2022 (+1.7..+1.9).

**Tier 0 [stated, `sp_d_n6_core_rents.txt`, 1995Q1+].**

| rent leg, %/q | mean | sd |
|---|---|---|
| current (dwellings VA deflator) | 0.991 | 1.012 |
| CPI rents (30014) | 0.753 | 0.562 |

- Correlation 0.447 (year-ended 0.702).
- Data minus current: −0.24 %/q (−0.95 pp/yr), 30 log points over the window.
- Launch: 0.377 now, 0.815 on data.

| core, %/q | mean | sd | corr with current | year-ended corr with current |
|---|---|---|---|---|
| current (HFCE IPD, SA) | 0.601 | 0.407 | 1 | |
| CORE_IMPL | 0.621 | 0.572 | 0.642 | 0.750 |
| trimmed mean (SA) | 0.671 | 0.288 | 0.707 | 0.848 |

Launch values: current core 0.559, CORE_IMPL 0.657, trimmed mean 0.809.

| CPI bridge `res_AU_PQ_C` ×100 / `res_AU_PI_AU_CORE` (sd, %/q) | res_AU_PQ_C | res_AU_PI_AU_CORE |
|---|---|---|
| current | 0.317 | 0 |
| rents on data only | 0.306 | 0 |
| **rents on data + core = CORE_IMPL (proposed)** | **0 by construction** | 0.441 (mean +0.020) |
| rents on data + core = trimmed mean | 0.345 | 0.288 |

**Minimal row SP.D-N6.**
1. Data: add `('rents', '30014')` to `data/build_cpi_components_q.py` COLS. Fetch 30014 in the v2 query; the builder header's URL lists the codes.
   - Rents are absent from the old CPI(1.1.0) file, so the builder must take rents from v2 alone, or re-fetch the old dataflow with 30014.
   - **Data gap:** both repo raw files need a re-fetch.
   - The trimmed mean (CPI_Q 999902) is needed only if the principal wants a reporting series.
2. Model (`prices.mod`, then the generated joint): one new residual-carrying identity, `AU_PI_AU_RENT = AU_PIBAR + AU_PI_Q_DW + res_AU_PI_AU_RENT`.
   AU_PI_AU reads `au_cpi_w_rent*AU_PI_AU_RENT`. With the residual at 0 this is the current equation, so dynamics are identical [inferred].
   - The name goes in the `prices.m:2994` cherrypick list (rule 15 / A-C7).
   - Its history is CPI rents growth; the residual is data minus `(AU_PIBAR + AU_PI_Q_DW)`.
   - The alternative of adding a residual to AU_PI_AU itself is rejected: a named object is the repo's convention.
3. `prices.m:1822-1830`:
   - `picore = CORE_IMPL` on CPI data quarters, `res_AU_PI_AU_CORE = CORE_IMPL - AU_PI_C`.
   - `piau` uses the rent data, so `piau == 100*dlog AU_PQ`.
   - Amend AG-C2 (`:1981`, core = AU_PI_C becomes core = AU_PI_C + res), AG-C3 (rent term), AG-C5 (`:1989`, res_AU_PI_AU_CORE becomes the data gap).
   - Add a control: `res_AU_PQ_C` on history ≤ 1e-12. R26-C2 (`:1942`) holds automatically, because AU_PI_AU_NONTRAD is derived from AU_PI_AU.
4. Hand acts for a new variable at landing: Check T/structure, DICT, DD-DESC/DD-APP, model object export.

**Bars.**
- **B1** `res_AU_PQ_C` on history is 0 to 1e-12. `res_AU_PI_AU_CORE` 1995Q1+ sd 0.441 ± 0.01. The rent residual equals CPI rents growth minus
  (AU_PIBAR + AU_PI_Q_DW) exactly.
- **B2, the inertness control:** under `'rebase'` the R0 no-shock path and the R0 panel are identical to the record within 1e-8. A failure means
  something reads these histories that this scope did not find. Stop and trace it; do not tune.
- **B3** The batch landing bar.

**Risks.** Low for dynamics.
- The real costs are the new variable's hand acts.
- The CORE_IMPL quarterly noise (original series) shows in any core-CPI reporting. If the principal wants an underlying-inflation display, add the
  trimmed mean as a separate reporting series.

---

## Batch notes (all three)
- **Order inside the pilot:**
  - N4 is written at step 1 (`build_dbase.m`). Its trend inputs exist there, and nothing between step 1 and 7a reads AU_PIW_GAP (grep:
    readers are `dwelling_deflator.m`, `dwelling.m`, `prices.m` only).
  - N5 and N6 live in `prices.m` (7c).
  - The rows are independent. N4 reaches N6 only via `AU_PI_Q_DW`, which feeds the old rent leg and, after N6, only the rent residual.
- **Expected screen footprint [inferred]:**
  - N4: the launch and the PAC lag decision.
  - N5: −0.035 %/q on the non-market deflator for one quarter.
  - N6: none, which is the negative control.
  - If the screen fails, bisect N4 first.
- **Downloads needed:**
  - WPI public 2026Q2 (ABS:WPI(1.2.0) SECTOR 2).
  - CPI rents 30014 (ABS:CPI(2.0.0)).
  - Optionally the trimmed mean 999902 (ABS:CPI_Q(1.0.0)).
  - The raw Tier 0 copies are in `evidence/sp_d_t0/raw_abs/`. They are evidence, not the data path.
- **Stale text to correct when these files are touched:**
  - `build_dbase.m:71` (AU_PIW_GAP "demeaned").
  - `prices.mod:864-867` (P50 mean/corr numbers predate SP.H7).
  - `prices.m:1822` comment (`eps_pi = 0`).
