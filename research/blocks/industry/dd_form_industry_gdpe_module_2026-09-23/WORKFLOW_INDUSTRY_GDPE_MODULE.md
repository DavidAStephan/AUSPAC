<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-23 -->
# WORKFLOW — the industry / GDP(E) module for the dd-form model (register §1.-528)
<!-- ⚠ the stamp above is PRODUCTION's. This workflow acts on the dd-form twin, dd_twin/model/consumption_joint.mod md5 1b33f84ecf77 at writing
     (the L116B model, commit c883f1b5). Every "today" claim is a file:line; every design claim about what a goal implies is marked [inferred]. -->

**Written for:** the session that implements this cold. Read §§0–3 before touching anything; §4 is the row ladder; §5 the rules that bind
every row; §6 the records each row writes. The three companion documents are the evidence: `GOALS_QA_AND_WORKFLOW.md` (the principal's goals,
QA'd, with the 2026-09-23 amendment in its §5), `PEERA_CROSSCHECK.md` (the class comparator, row by row), and
`../dd_form_mi7_scope_2026-09-23/MI7_SCOPE.md` (the measurements this workflow starts from).

---

## 0. The principal's decisions (RULED — do not re-litigate)
| id | decision | source |
|---|---|---|
| P-1 | equations for C, G, X, M; employment AND investment decisions come from the industries | goals G1, G2 |
| P-2 | market non-mining is derived from the FOC of profit maximisation | G4 — MET through the wage equation's real-wage ECM and the CES legs; the price FOC (PEER-A's `pg→pst`) is NOT in this workflow (row IG8, unscheduled; ROW 11.14 stays closed) |
| P-3 | mining and agriculture supply-driven: commodity prices → investment → capital, employment → exports | G5 |
| P-4 | non-market tied to public demand in GDP(E): set G and IG, they determine non-market GVA | G6 |
| P-5 | ownership of dwellings: no labour, dwelling capital only: IH → K_DW → OD GVA | G7 |
| P-6 | the IO tables give the exact GVA ↔ GDP(E) mapping | G8 |
| **P-7** | **"GVA = GDP(E) at all times" is WITHDRAWN ("that was a mistake"). The invariant is: in any simulation the STATISTICAL DISCREPANCY is identically zero — `GDP(E) − ΣGVA − Σⱼ tax_j·D_j ≡ 0` — with taxes less subsidies IO-weighted on final demand and unsold supply-driven output carried as INVENTORY investment** | §1.-527 |
| P-8 | reading Q1 of the QA is adopted: **market non-mining GVA is the demand residual** | §1.-525 §4 item 1 (recommended; the principal's "great" on the cross-check is taken as assent — ⚠ confirm in V0) |

## 1. V0 — verify every line before relying on it (the orchestrator's first act)
| item | value at writing | verify with |
|---|---|---|
| model of record | `consumption_joint.mod` **1b33f84ecf77**; `_mce` 3ce73c82b868; `_hyb` 6aa37e5faad7 | `md5 -q dd_twin/model/consumption_joint*.mod` |
| head | **c883f1b5** (`land(dd-form): rows MI6 and MI8 on L116B`); the records of §1.-523…-527 may be uncommitted on top | `git log --oneline -1; git status --short` |
| last SCORED battery | **L116B** (§1.-522). Next tag **L117A** | `ls -t dd_twin/*.done | head -1` |
| D0 | **OPEN — 12 standing rows, no new failure** (all LR3: `eps_i` 4, `eps_pibar_au` 8) | `python3 dd_twin/aux/check_lr_neutrality.py` |
| D1–D5 | PASS on L116B; D2′ PASS | `python3 dd_twin/aux/check_three_regime.py` |
| guards | only **Check Z** and **Check Q** fail, by design | `zsh dd_twin/aux/run_guard_sweep.sh` |
| calibration | `rebase_calibration.txt` stamped for 1b33f84ecf77 | `python3 dd_twin/aux/check_rebase_calibration.py` |
| the machine | `pmset -g \| grep sleep` reads 1 min idle-sleep; a 12-h `caffeinate -dimsu` must be running on AC power before any battery | `pgrep -fl caffeinate` |
| `dynare/` | read-only, untouched | `git status --short dynare/` |
| P-8 | ⚠ confirm with the principal in the first message if not already recorded in a register entry later than §1.-527 | `grep -n "P-8\|market non-mining GVA is the demand residual" "research/open project issues.md"` |

## 2. What exists today (`[stated]`, consumption_joint.mod at 1b33f84ecf77)
**GDP and the wedge.** `AU_YER = C + IB_M + IB_NM + IH + X − M + G + IG + AU_IV_L + AU_REST_DEM + res` (:3085); `AU_Q_WEDGE = AU_YER − ΣAU_Q_i`
(:3115); `AU_REST_DEM` is a **varexo** (grown geometrically on the projection, twin_baseline.m:889). `AU_Y_GAP = log AU_YER − AU_YSTAR_L` (:3091).
**Inventories.** `AU_IV_STOCK = (1−λ)·lag + ψ·AU_Y_GAP(−1)` (:2977), `AU_IV_GAP = ΔAU_IV_STOCK` (:2980), `AU_IV_L = AU_IV_GAP·exp(AU_YSTAR_L)` (:2989) —
**the only inventory object that reaches GDP.** `AU_IV_M` (:2986) and `AU_IV_AG` (:2983) are built with the right coefficients (mining's VA share
minus its exported share; the farm analogue) and are read ONLY by the reporting objects `AU_YHAT_DOM` (:2992) and `AU_Q_DIV_L` — ⛔ **they do
not reach `AU_YER`**. Production is the same: `iv_m`/`iv_ag` enter the diagnostic `ln_Q_E` (au_pac.mod:3126), not the binding `ln_Q` (:2552).
**Sector levels (M1).** `AU_Q_M` :3080, `AU_Q_NM`, `AU_Q_NMK = exp(AU_Q_NMK_L + adj)` :3106, `AU_Q_DW = exp(κ_qh·K_DW(−1) + (1−κ_qh)·ELS + gap + adj)`
:3109 with `au_kappa_qh = 0.95`, `AU_Q_AG` :3112. **Nominal (M2).** `AU_VN_i` :3121–, `AU_GVAN` :3136, `AU_PGVA` :3139, `AU_EN_j` :3157–, `AU_YEN` :3178,
`AU_PGDP` :3181. **Income side:** `AU_COE = AU_W·AU_N` (:3094) and nothing else; household and corporate income reach demand through production's
GAP proxies (`AU_YH_INC_AGG` :2851, `AU_CF_IBM_GAP` :2191).
**Non-market.** `AU_EPS_NMK` (:2878) is a GVA residual derived from `AU_YHAT_NMK_GAP`; `AU_YHAT_NMK_DEM` :2884; `AU_Q_NMK_L` :2887.
**Employment.** ONE PAC host `AU_N` (:2321) with the CES real-wage leg in its target; three Leontief leaves `AU_NLEAF_M/NMK/AG` (:3053–3059) read
sector OUTPUT; market employment is the residual; `AU_N_LEVEL_AGG` → `AU_U_GAP` at `au_nsec = 1`.
**The IO bridge.** `data/io_bridge_coefficients.csv`: 133 rows — `m_*`/`n_*` within-market and non-market VA contents (routed), `w_iad_*`
import contents (routed), `mn_*` / `dw_*` / `ag_*` **identity-closure rows (UNROUTED)**, and **twelve `tax_*` rows** (net product-tax content per
$ of each final-demand category — `tax_c` 0.0136, `tax_ib` 0.0099, `tax_x` 0.0104, `tax_xres` 0.0063, `tax_xag` 0.0227, …).
**Measured (MI7_SCOPE.md):** a +1 % supply gap in farm / dwellings / non-market delivers 39 % / 17 % / ≈0 % to GDP; the wedge absorbs the
rest; the wedge share DRIFTS +0.59 pp of GDP over the no-shock path (6.68 → 7.28 %); the non-market case moves the u-gap −0.079 pp with GDP flat.

## 3. Design principles (they decide every ambiguity below)
1. **The invariant is discrepancy ≡ 0 on the projection** (P-7), never "GVA = GDP(E)". On HISTORY the discrepancy is the ABS data and is
   carried by residuals (the GST step of 2000Q3 sits in the tax rows' history).
2. **Every dollar of value-added change has a named expenditure home.** Mining and farm: exports at their IO coefficient, domestic use at the
   `mn_*`/`ag_*` rows, and the remainder INVENTORIES. Dwellings: the RENT component of consumption. Non-market: G and IG (P-4). Market
   non-mining: the demand residual (P-8).
3. **Export and consumption PAC hosts keep their own speeds.** Nothing here forces contemporaneous delivery; inventories buffer the transition.
   This is PEER-A's closure (stock changes `snn`/`sfm`; `xmin` lagging capacity six quarters).
4. **Coefficients are READ or DERIVED from the bridge, never typed.** The `tax_*`, `mn_*`, `dw_*`, `ag_*` rows are the source; `iad_weights.m`'s
   pattern (one function, two consumers, walled) is the template for any coefficient two files need.
5. **Law and history agree (trap 2).** Every identity gets its history generated by its own law in `build_dbase.m` or the owning block's `.m`;
   `pilot_gate` WALL 1 and Check H are the guards. An identity carrying a residual has that residual zero on every projection.
6. **Two-sided instrument before one-sided fixes.** IG0 builds the wall the whole module is scored on, and it must FAIL on today's model
   (feedback memory: calibrate a bar on its control).
7. **Departures from production and from PEER-A are named in the coverage pin at the row that makes them**, PORT → PARTIAL/DDFORM as
   appropriate, with the ratchet re-based only by a register entry.

## 4. The ladder — rows in dependency order; one Tier 0/1 check per idea, one landing battery per row (~49 min awake)

### W1 — the probe's residual scale floor (INSTRUMENT PREREQUISITE, no model change)
- **Why first.** `pf_resid_twin.m` (:14–) scales each equation's residual by the largest |value| of its own variables and guards only EXACTLY
  zero. An identity whose variables are all NEAR zero — which is what `discrepancy = 0` IS — reads relres ~1e-3 on a solve that is at the
  1e-10 absolute floor, and `pf_phase2_probe.m:259`'s LIVE SEED assert kills the battery. **This is exactly how the `sup_rec_E` port died**
  (fiscal.mod [D5], :1043–). IG0 will hit it on its first battery unless W1 lands first.
- **Build.** A scale FLOOR in `pf_resid_twin.m`: `S = max(S, floor)` with the floor DERIVED from the solve (`options_.dynatol.f × K`, the
  phase_attribution idiom at parity/phase_attribution.m:255–262), never typed; printed beside every equation it binds on. Self-test: the
  `sup_rec_E` case reproduced synthetically (three near-zero variables, absolute residual 1.7e-10) must pass under the floor and a genuine 1e-3
  disagreement on a unit-scale equation must still fail.
- **Exit.** PF phase-2 probe byte-identical on the current model except the printed floor lines; L117A scoreboard unchanged from L116B.
- **Kill.** Any wall verdict changes on the unchanged model.

### IG0 — the discrepancy wall and the leak report (INSTRUMENT, no behaviour change)
- **Build.** (a) In `simulation/identities/model.inc`: `AU_TLS = Σⱼ tax_j·AU_EN_j-or-real-Dⱼ` on the bridge's twelve rows (decide REAL vs NOMINAL
  basis in the spec — the rows are `nominal_basic_price`; the twin's `AU_EN_j` are nominal, so `AU_TLS_N` nominal and `AU_TLS = AU_TLS_N/AU_PGDP`
  real is the consistent pair); `AU_SD = AU_YER − ΣAU_Q_i − AU_TLS` (the statistical discrepancy; today's `AU_Q_WEDGE` minus TLS); `AU_GOS_i =
  AU_VN_i − AU_COE_i − AU_TLS_i` per sector with `AU_COE_i` from the M3 employment split × the sector wage where one exists (mining, non-market)
  and the aggregate wage elsewhere — DISCLOSED; `AU_GDPI_N = ΣAU_COE_i + ΣAU_GOS_i + AU_TLS_N`. (b) A WALL in `pilot_gate.m` and in `lr_probe.m`'s
  REPORT set: `|AU_SD| < 1e-12·AU_YER` on the projection at every quarter of every arm; `AU_GDPI_N = AU_YEN` to 1e-12 (it is an identity by
  construction — the wall is against a future edit breaking it). (c) The LEAK REPORT, printed by `lr_probe.m` and read by `check_lr_neutrality.py`:
  for each sector arm (`res_AU_YHAT_AG_GAP`, `res_AU_YHAT_DW_GAP`, `res_AU_YHAT_NMK_GAP`, and mining via `res_AU_QM_GAP`), the ratio d(GDP)/
  (w_i·d(GVA_i)) at Q1, Q4, Q20 and the share of d(GVA_i) that landed in `AU_SD`; plus the wedge-share drift on the no-shock path. (d) Check SEC
  gains the discrepancy and drift lines. ⚠ `.inc` files: NO square brackets except equation tags (aggregate() reads any `[..]` as a tag).
- **Exit.** The wall FAILS on today's model (drift +0.59 pp; leak 61/83/100 %) — a control the bar must fail. Pilot WALL 1 unchanged (all new
  objects are residual-free identities with histories generated by their laws; `AU_SD`'s history is the ABS discrepancy, which is DATA, so it
  carries `res_AU_SD` zero on the projection). L117B scoreboard: D0–D5 unchanged from L116B except the new REPORT rows.
- **Kill.** Any existing wall moves.

### IG1 (= MI7a) — the sector layer's projection must add up
- **Question.** Why does the wedge share drift +0.59 pp over 200 quarters? Candidates in order: (i) `AU_Q_DW`'s trend `κ_qh·K_DW + (1−κ_qh)·ELS`
  grows slower than `AU_YSTAR_L` (the dwellings-share slide, M2); (ii) `AU_Q_NMK`'s trend (`AU_QN_NMK_L` on `AU_YSTAR_L`'s share) vs G/IG's
  own trend; (iii) the `AU_QADJ_*` add-factors held at launch while the sector trends' drifts differ from GDP's. Measure with IG0's drift line
  per sector (add a per-sector share-drift print to the leak report if (c) does not already show it).
- **Build.** Whatever (i)–(iii) shows: a trend correction in the sector's own capacity law (preferred) or, fallback, a projected wedge-share
  reference (the X_*REF device) DISCLOSED as one.
- **Exit.** Wedge-share drift < 0.01 pp over 200 q on the no-shock path in all three regimes; the two goals (§1.-490) still hold; calibration
  re-stamped; no D0 change.
- **Kill.** Goal 1 or 2 broken; any new D0 row.

### IG2 — the exact IO mapping (P-6, P-8)
- **Build.** (a) `AU_Q_NM_L` (market non-mining GVA) becomes the DEMAND RESIDUAL: `ΣGVA = AU_YER − AU_TLS − AU_SD` with `AU_SD ≡ 0` on the
  projection ⇒ `AU_Q_NM = AU_YER − AU_TLS − AU_Q_M − AU_Q_NMK − AU_Q_DW − AU_Q_AG`. The present `AU_Q_NM = exp(AU_QN_NM_L + AU_YHAT_NM_DEM/w + adj)`
  (M1) becomes the CHECK, not the definition: the gap object `AU_YHAT_NM_DEM` is then DEFINED from the residual GVA (production's `yhat_nm_dem`
  device made exact, :3156 in production). ⚠ This inverts the direction of one M1 equation; `AU_Q_WEDGE` is retired in favour of `AU_TLS + AU_SD`.
  (b) `AU_Q_NMK` from public demand by the `n_*` rows on G, IG (and the small `n_c`, `n_x` legs) — P-4; the present `AU_Q_NMK_DEM_L` accumulator
  already carries these intensities, so this is a LEVEL restatement, not a new leg. (c) The `mn_*`, `dw_*`, `ag_*` rows become the domestic-use
  legs of mining, dwellings, agriculture in the accounting (they are what makes `AU_SD ≡ 0` hold once IG3's buffers are wired).
- **Exit.** `AU_SD ≡ 0` to 1e-12 on every arm and regime; the leak report reads 100 % delivery for every sector (by construction — the residual
  absorbs); LR1/LR2 unchanged; D3 no lost sign. ⚠ The class table WILL move on shocks that changed the wedge before (fiscal, world demand): the
  spec pre-registers the direction of each move and the battery adjudicates.
- **Departure.** From production (`yhat_nm_dem` + diagnostic `ln_Q_E` at θ_E = 0.1) and from PEER-A only in that PEER-A's residual is multiplicative
  across seven market industries (`sfsup`, :1422) where the twin has one. Coverage: `ln_Q | AU_YER` SUBST → DDFORM (the direction is now
  production's, made exact), `sup_rec_E` re-adjudicated (its DESIGN ground was weakened by §1.-524 — it becomes DDFORM: `AU_SD ≡ 0` IS the
  reconciliation).

### IG3 — supply-side delivery with inventory buffers (P-3, P-5, P-7)
- **Build.** (a) **Wire the buffers:** `AU_IV_L` reads `AU_IV_GAP + ΔAU_IV_M + ΔAU_IV_AG` (production's `ln_Q_E` form, :3126) so mining and
  farm output not yet exported or used domestically is inventory investment in `AU_YER` — today they reach only `AU_YHAT_DOM`. (b) Mining's
  export target keeps `au_x_qm_leff`/capacity; the INVENTORY coefficient becomes the bridge's: `w_qn_m − mn_xres·(x_res share) − mn_c·(c
  share) − …` (today `w_qn_m − mn_xres_c·w_x_res·w_x·eta_xm·chi_xsup`, :2986, i.e. exports only). (c) Farm likewise on the `ag_*` rows.
  (d) Dwellings: consumption's rent component. Two options, spec must choose with a Tier-0 measurement: (d1) keep one C host and give the
  rent leg its IO coefficient (`s_crent_val` 0.2176 × the OD GVA change) — small; (d2) split C into `AU_C_RENT = xr·AU_K_DW(−1)` (PEER-A's
  `cre = xrcre·kdw(−1)`, :1576) and `AU_C_NR` the PAC host — the PEER-A form, larger, cleaner. Recommend measuring d1 first; adopt d2 only if
  d1 leaves a material dwellings leak.
- **Exit.** On `res_AU_QM_GAP` +1 %: exports move at the export ECM's speed, inventories carry the rest, `AU_SD` stays 0, and the leak report
  reads 100 % at Q1 with inventories' share printed. On `res_AU_YHAT_DW_GAP` +1 %: C_rent moves, `AU_SD` 0. D0/D3 no new kill.
- **Departure.** From production only in that production's inventory buffers reach the diagnostic GDP(E), not `ln_Q`. Matches PEER-A.

### IG4 — ownership of dwellings, pure capital (P-5)
- **Build.** `au_kappa_qh = 1` (a one-parameter change; production 0.95 with its own comment "~1"; PEER-A exactly 1). The `(1−κ_qh)·AU_ELS_L` leg
  becomes a written-out zero (the repo's convention). If IG3 chose d1, revisit d2 here.
- **Exit.** A dwelling-investment shock moves OD GVA one-for-one with the capital stock and employment not at all; a labour-supply shock
  leaves OD GVA unchanged; LR1 (population +1 %) still scales dwellings +1 % through K_DW (the stock scales with investment) — pre-register
  this: it is the row's real test. Coverage `dln_y_star_dw`/`ln_Q_dw`: PORT → PARTIAL with the reason.
- **Kill.** LR1/LR2 dwellings rows fail.

### IG5 — industry employment: N = Σ Nᵢ (P-1) — A PHASE, its own spec and control model
- **Build.** The three leaves become the sector employment EQUATIONS (they already are Leontief in output); MARKET employment becomes the PAC
  host — the present `AU_N` host re-targeted to market output only, its target the CES FOC on market GVA and the real product wage (the legs
  already there, N1.13/N1.15); aggregate `AU_N = AU_N_MKT + AU_N_M + AU_N_NMK + AU_N_AG` as an identity; `AU_N_LEVEL_AGG`/`au_nsec` retired (the
  composite becomes exact). The employment block's OLS/port machinery (`employment.m`) is re-run on market-sector output. PEER-A is the template
  (`ne<ind>` per industry, :58–, :154–, :835–). Sector wages: mining and non-market exist (`AU_PI_W_M`, `AU_PI_W_NMK`); the others read the
  aggregate wage — DISCLOSED.
- **Exit.** Okun right-signed on every sector arm (the leak report's employment line); `AU_U_GAP` reads the sum with no residual sector; the
  monetary unemployment cell stays inside its class band (+0.11…+0.22 pp; today +0.23); both goals hold; D3 no lost sign.
- **Kill.** A lost class sign; the no-shock u-gap materially worse than the disclosed N2.2g artefact.

### IG6 — the non-market shock re-cast (P-4)
- **Build.** `res_AU_YHAT_NMK_GAP` stops raising non-market GVA (which IG2 pins to G/IG) and becomes a PRODUCTIVITY shock in `AU_NLEAF_NMK`
  (fewer workers per unit of G) — PEER-A's `c1nehuc·Δeffhuc` (:840). `AU_EPS_NMK`'s reader in `AU_YHAT_NMK_DEM` (:2884) goes.
- **Exit.** The shock moves non-market employment and the u-gap, not GVA or GDP, with G fixed — the §1.-524 "incoherence" becomes the
  designed behaviour and the leak report reads 0/0.
- **Departure.** From production (`eps_nmk` raises `ln_Q`).

### IG7 — the income account into behaviour (P-7's last clause) — A PHASE, its own spec, control model and class-band re-adjudication
- **Build.** Household income = `ΣAU_COE_i + distributed GOS + transfers − taxes`; corporate cash flow = retained GOS (mining's `AU_CF_IBM_GAP`
  becomes GOS_m-based); the gap proxies `AU_YH_INC_AGG`, the household income block's PV drivers, retired or re-based on the flows. ⚠ This is
  beyond production, ECB-MC AND PEER-A (PEER-A's `ynz` is wages + benefits; GOS reaches households only via wealth, :1871). The consumption and
  investment IRFs WILL move; the class bands are the judge and the principal re-adjudicates OUTSIDE cells.
- **Exit.** The leak report's income line reads zero on every arm (every dollar of GOS has a recipient); D2′ PASS; D3 no lost sign.
- **Kill.** D2′ implausible cell not adjudicated by the principal; D0 new failure.

### IG8 (UNSCHEDULED) — the price FOC. PEER-A's `pg<ind> → pst<ind>` ECM is the comparator; ROW 11.14's history is the warning. Not in this
workflow; opened only by a principal's ruling.

## 5. Standing rules for every row (in addition to CLAUDE.md and `dd_twin/aux/STANDING_CLAUSES.md` v1–v17)
1. **Tier 0 first, always** — `dd_twin/run_r0_diag.sh` with `R0D_MOD` on a SCRATCH copy of the joint model (22 s) before any block edit; then
   Tier 1 (`run_mini.sh`), Tier 2 (`run_tier2.sh`, ~6 min), Tier 3 (class table, ~14 min) as the row needs; **Tier 4 (`run_step_fast.sh <TAG>`,
   ~49 min awake) at the row's landing only.** One MATLAB at a time; `caffeinate -dimsu` held for the session.
2. **Pre-register** the row's predictions and kill clauses in `ROW_<id>_SPEC.md` BEFORE the build (the N4.2/N4.3 specs are the template).
   Predict WHAT to measure from the algebra, never the outcome (feedback memory).
3. **Apply scripts** (`apply_<row>.py`) with anchors asserted ONCE; whole-line anchors (`^name$`) where a bare name recurs; **never re-run on an
   already-edited tree, never with stderr suppressed** (§1.-522's ten duplicate declarations).
4. **Law = history** (trap 2): every new identity's history generated in `build_dbase.m` / the owning `.m` by the same expression; a residual
   zero on the projection; Check H and pilot WALL 1 are the judges. A variable that becomes endogenous stops being projected in
   `twin_baseline.m` and an assert says so (the MI6 pattern, twin_baseline.m:866–).
5. **`.inc` files carry no square brackets** except equation tags; `SUPERSEDED:` (bare) is the marker there.
6. **Foreign reads are `varexo` in the reading block, `var` in the owning block**; the owning block's `.m` cherrypicks the name in the SAME edit as
   the equation (RULE 15).
7. **Parameters two blocks need** follow the `au_pcom_norm` multi-block pattern with an equality assert; **never a new alias for an existing
   number** (three names for 1 − κ_qk_m already exist).
8. **Provenance:** every new parameter tagged in its block report and `provenance_pin.txt` (DERIVED/READ/IMPOSED); every new absence-claim in
   a comment survives Check T (now reads `.inc` and the reader graph).
9. **Departures are written where they are made**: coverage pin row + register + the standing clauses if a ruling is taken; coverage ratchet
   re-based only by a register entry.
10. **Re-pins are a HAND act after the landing** (`--repin` on lr and three-regime; `freeze_parity_record.py --refreeze --register=`; the RDP
    table; README §6.2 via Check U; sector probe), never inside a battery.
11. **Nothing is committed** unless the principal asks; the tree is left dirty and reported.

## 6. Records each row writes
Register entry (`research/open project issues.md`, next id after the last; heading style of §1.-522); ledger row status in
`research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md` (OPEN → LANDED with the battery tag; Check O demands the `.done` exists); an
addendum in `SYNTHESIS_AND_WORKFLOW.md` for any NEW row id; the coverage pin for any relation change; `STANDING_CLAUSES.md` for any ruling;
memory (`project_dd_form_industry_gdpe_module_2026_09_23.md`, to be created at IG0) with a MEMORY.md pointer.

## 7. What this workflow does not decide
The price FOC (IG8); the RDP nominal-share tables; Phase E re-estimation (needs the principal's design choice, §1.-517's scoping); the
open D0 rows (12, LR3); whether the twin's expectations layer needs a belief state for the new income flows (IG7 will find out).

## 8. Order, cost, and the two places to stop and ask
W1 (½ day) → IG0 (½ day) → IG1 (½–1 day, depends on what the drift is) → IG2 (1 day) → IG3 (1 day) → IG4 (½ day) → **STOP: IG5 is a phase;
spec it, get the principal's read** → IG5 (2–3 days) → IG6 (½ day) → **STOP: IG7 will move the ballpark IRFs; the principal re-adjudicates
class bands** → IG7 (3+ days). Each arrow is a landing battery.
