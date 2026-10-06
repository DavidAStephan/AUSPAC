# I-O Linkages Scoping — "Proper PEER-A-style input-output mapping" for AUSPAC
**Date:** 2026-07-23 · **Method:** 12-agent orchestrated investigation (Haiku/Sonnet scans of au_pac.mod, PEER-A equation listing, peerb.pdf, data inventory, prior internal work → 2× Opus math reviews → Fable design → 3× Opus adversarial skeptics → Fable overall adjudication). ~1.0M subagent tokens.

## Executive summary (post-adjudication)

**Verdict: do NOT do the big rewrite.** At first order with fixed coefficients — the only form this architecture can host — an PEER-A-style I-O quantity system is a linear re-expression of the io_bridge AUSPAC already runs (`au_pac.mod:3174`); marginal aggregate-IRF content is **zero** (triple-verified against the order-1 ceiling proof in `NEXT_PROJECT_nominal_PQ_migration_2026-06-17.md`). Its entire deliverable — industry attribution of shocks — is obtainable at identical first-order fidelity from a ≤0.5-ag-carve report-only satellite. The headline import-content-by-category gain is **already live** (`iad`/`iad_e`). Full PEER-A-style Option C is permanently rejected: its `SFSUP` renormalising closure is the documented ÷share BK-breaker, and **four of five** sectors (mining, dwellings, non-market, agriculture) have no demand equation to route a matrix into.

**The one genuinely new first-order channel** hiding inside "do I-O": an PEER-B-Eq-5b-style intermediate-input **cost index entering the nm-sector price ECM** (cost-push into domestic core inflation, which `piQ_dom`'s ex-mining construction currently suppresses by design). Real but data-gated (ABS 5217 absent from repo) and E1-precedent-risky (AU relative-price elasticities historically land insignificant). Status: **top candidate, pre-test-gated — not "build it".**

**Non-mining-market split:** quantity-side live split (Option B, 5–8 ag-carves) is refuted-by-default — it changes aggregate IRFs only if division adjustment speeds materially differ, which is untested and likely collinear-unidentified (126 obs from 1994Q3). Satellite only. The **price-side goods-vs-services deflator split** is the only split with plausible aggregate payoff (services-inflation persistence — the RBA question), but is pending data: division deflators are unbuildable in-repo (5206 file is chain-volume only) and the 6401 fallback pull carries network-block risk. The split is **orthogonal to I-O linkages** — neither requires the other.

**Recommended path:**
1. **Commit the RDP paper first** (pin-churn hazard for any live IRF-moving change).
2. **Option 0a reporting satellite** (≤0.5 unit, bit-identical; wire into existing `forecast_backtest_industry.m`).
3. **Pre-test battery (~0.5 unit, all in-repo data):** (i) division ECM/AR speed comparison on 5206 gaps → settles Option B permanently; (ii) coarse β-share materiality from in-repo 5209 via `build_io_bridge.m` machinery → decides whether 5217 acquisition is worth anything (~2–3h, highest leverage); (iii) I-O coefficient vintage-drift check.
4. **A1 cost-pass-through only if (ii) passes** — calibrated-small first (no h_pac regen per :2029 doctrine; Tier-3 gate makes even a full re-pin a ~5–7-min batch, so "bundle to save a re-pin cycle" arguments are void).
5. **Option B: never by default. Option C: never.**

**Cost corrections from adjudication:** A1 is ~1–1.5 ag-carves (down from 1.5–2 — regen was mis-budgeted) but add the previously unbudgeted RDP re-pin cascade; Option B's binding cost is belief-companion **re-specification** (composition-change assert in `patch_hpac.m`), not the mechanical re-pin.

**Comparator facts established:** PEER-A's "I-O" is itself reduced-form — fixed `[I−A]⁻¹D` rows from ABS tables allocating 22 final-demand categories to 11 industries + AIDS substitution layer + renormalising `SFSUP` closure + price cascade; intermediate flows are pre-solved into coefficients, not modelled live. PEER-B (Treasury 2021-09) has only **3 industries + dwellings** ("sparing with disaggregation" is stated policy) but does carry a genuine inter-industry price channel (Eq. 5b: β_{j,i} intermediate-input prices in each industry's domestic-production price) — confirming the user's recollection on linkage count, while its Eq. 5b is precisely the A1 channel worth stealing.

Full agent outputs archived below: adjudicated verification report, then the design document (options 0/A/B/C with equation sketches, effort in ag-carve units, BK risks, dead-weight list).

---

## PART 1 — OVERALL VERIFICATION & ADJUDICATION (Fable)

# OVERALL VERIFIER REPORT — I-O linkages for AUSPAC: adjudication, completeness check, final verdict

Spot-checks performed this session against the working tree (`main`, clean): `dynare/au_pac.mod` (:2020–2035, :2150–2170), `dynare/aux/regen_hpac.m`, `dynare/aux/patch_hpac.m`, `dynare/aux/check_belief_sync.m`, `dynare/aux/check_tier3_sync.sh` (exists), `dynare/regen_all_artifacts.m`, `research/comparators/ECBMC_REARCH_SKETCH.md:25–45`, `research/sessions_archive/NEXT_PROJECT_nominal_PQ_migration_2026-06-17.md:150–200`, `documentation/rdp/` (exists, built), `data/abs_rba/abs_5206_industry_gva.xlsx` (exists), `dynare/forecast_*.m` inventory.

---

## 1. Adjudication of disputed claims

### 1.1 Claim 5 (belief-regen trigger for Option A1) — **Skeptic-feasibility WINS; design's claim REFUTED as written; but both parties missed the pipeline's actual cost structure**

- [stated] `au_pac.mod:2029` says verbatim: "Belief reads piQ_hat + gaps, NOT pQ_level_nm => no h_pac regen." A1's `theta_cost` leg mirrors the existing `theta_rer*(pcm_aud_level(-1)-pQ_level_nm_cyc(-1))` leg at :2031 — exactly the documented no-regen seam. Skeptic correct.
- [stated] `regen_all_artifacts.m` (read in full through the peaks/charts section) runs Dynare once and writes `saved_irfs_hybrid_writeback.mat`, `paper_irf_peaks.txt`, and chart PNGs to `documentation/paper_artifacts`. It does **not** touch h_pac literals. Design named the wrong tool; skeptic correct.
- [stated] The actual h_pac pipeline is `dynare/aux/regen_hpac.m` (runs 6 aux belief-VAR generators: `aux_consumption`, `aux_housing_inv`, `aux_employment_nm`, `aux_business_inv_nm`, `aux_pQ_nm`, `aux_business_inv_m`) + `patch_hpac('--write')` splicing `pac_*-parameters.inc` values into `au_pac.mod`. Skeptic named `estimate_esat_bvar.m` as "the" re-pin tool — [inferred] that is the companion *estimator*; the derive-and-splice step is regen_hpac/patch_hpac. Skeptic's refutation stands but its tool attribution is itself incomplete.
- **Nuance both sides missed** [stated]: the `h_pac_pQ_nm_*` expansion at :2023 includes `piQ(-1)`, `pi_w_gap(-1)`, `piQ_hat(-1)` as companion *regressors*. So the skeptic's flat assertion "piQ/pi_w are not belief-companion states" is imprecise — they are regressors in the frozen h-vectors. The operative doctrine survives anyway because h_pac literals are minted from the aux generators' *data-estimated* VAR, not from the production model's equations: changing how the model *generates* piQ does not change the historically-estimated coefficients. What triggers a re-pin is (a) changing companion **composition** (`patch_hpac.m` header: "Asserts the parameter-name sets match exactly (companion composition must be unchanged)") or (b) changing PAC **speeds** (`regen_hpac.m` header: "run AFTER syncing speeds/lambda_i/psi_qm to production").
- **Corrected rule**: A1 with *calibrated* `theta_cost` → **no h_pac regen** [stated doctrine, :2029]. A1 with *re-estimated* `b0_pQ/b1_pQ` (adding the EC leg to the pQ_nm regression) → `aux_pQ_nm` re-run and h_pac_pQ_nm re-pin required [inferred from regen_hpac.m header]. Option B (new division `yhat` belief states) → composition change → patch_hpac assert fails → full companion re-specification via `estimate_esat_bvar.m` [inferred; consistent with the agriculture avoidance at :1889–1891 per both skeptics].
- **Cost implication both design AND skeptics missed** [stated]: `check_belief_sync.m` header documents Tier 3 as "automated, slow ... ~5-7 min; gated by AUSPAC_TIER3=1 in gate_all_regimes.sh and pre-commit hook," and `dynare/aux/check_tier3_sync.sh` exists (commit c3933e8 is literally the most recent commit on main: "automate Tier-3 belief-sync as an opt-in gate"). The mechanical 135-literal re-pin is now a ~5–7-minute automated batch, **not** a major cost driver. The design's §4 argument "doing A1 and the price split together saves one full 135-literal re-pin cycle" is budgeting a cost that the latest tooling has collapsed to minutes. The genuinely expensive item is companion **re-specification** (Option B only), not re-pinning.

### 1.2 Claim 3 (Option C blockers / supply-driven trio) — **Skeptic-feasibility WINS on enumeration; blocker is stronger than design stated**

[stated] `research/comparators/ECBMC_REARCH_SKETCH.md:29–34` names the supply-driven sectors as **non-market** (`yhat_nmk_gap = rho_nmk·…`), **mining** (`q_m_gap`, `psi_qm=0`), **dwellings** (`yhat_dw_gap`, `psi_dw=0`) — written when the model had four GDP sectors. Agriculture (also a pure-AR supply satellite per both skeptics, :2415) was carved later. So the design's trio "mining, dwellings, agriculture" mis-cites its source, and the correct current count is **four of five sectors supply-driven with no demand equation** (mining, dwellings, non-market, agriculture; only `yhat_nm` is demand-driven). The Option C rejection is therefore *understated* by the design, not undermined. Renormalisation/BK-break confirmed verbatim at :39–41. Verdict: Option C permanent rejection stands, strengthened.

### 1.3 Claim 2 magnitude (+0.035pp) — **Skeptic-feasibility WINS; skeptic-value's "unverifiable" is resolved**

[stated] `research/sessions_archive/NEXT_PROJECT_nominal_PQ_migration_2026-06-17.md:~190–196` contains the shock table: `eps_tot_perm` (10% perm ToT) → `piQ` gap **+0.0347**, `yhat_au` gap **−1.3e-5**, plus quadratic-scaling verification (`gap10/gap1 = 99.8–100.0`). The value skeptic simply read a window (150–165) that stopped short of the table. Design's number is exact. Claim 2 fully **holds**.

### 1.4 h_pac count (135 vs 139) — **Design was RIGHT; skeptic-feasibility's "factual slip" note is itself the error**

[stated, re-verified this session] `grep -c '^h_pac_.*=' au_pac.mod` = **135** assignments; unique *assigned* symbols = 135; unique symbols *referenced anywhere* = **139**. The design's preamble ("135 assignment literals; 139 unique symbols") is consistent with the referenced-anywhere count; the data-estimation skeptic reconciled it correctly; the feasibility skeptic's `evidence_note` calling it a doc slip used the wrong grep (assigned-only). Immaterial, but the adjudication goes to the design.

### 1.5 Claims 1 & 4 (order-1 linearity; iad already live) — **Undisputed, all three parties + this session concur. HOLD.**

[stated] :3174 fixed-weight bridge, :2980/:2984 `iad`/`iad_e`, :2155–2160 second-order comment all re-verified this session. The central thesis — fixed-coefficient I-O quantity overlay adds zero marginal aggregate content at order 1 — survives adversarial review from every direction, including PEER-A's own overview text (value skeptic's external corroboration; [stated] per that skeptic, not independently re-read this session).

### 1.6 A1's "single highest-value item" billing — **Skeptic-value's demotion PARTIALLY UPHELD**

The *channel* is genuinely new and first-order [stated: `piQ_dom` at :2164–2167 strips only the mining export-price slice; `iad` covers final-demand import content only]. But [stated, data skeptic verified] ABS 5217 is absent from the repo, and [stated] the E1 precedent ("AU rejects every relative-price elasticity") makes `theta_cost` an expected calibrate-small. Adjudication: A1 stays the only aggregate-IRF-moving item in the bundle (design right), but its *realized* value is unproven and data-gated (skeptic right). Corrected framing: "top candidate, pre-test-gated," not "build it." Note the demotion partially *offsets* the §1.1 cost reduction — A1 is cheaper than the design budgeted, but also less certain to be worth building.

### 1.7 Data corrections (skeptic-data-estimation) — **All three upheld; none adjudicated against the design's direction**

(a) [stated per skeptic; file existence re-verified this session] `data/abs_rba/abs_5206_industry_gva.xlsx` contains quarterly SA chain-volume GVA for Construction and all market-services divisions — *better* than the design's hedge; the Option 0a satellite and the division-speed pre-test need **no new data pull**. (b) Division sample = 126 obs from 1994Q3, not "~130 from 1993Q1" — tightens the Option B identification concern. (c) No nominal division GVA in the file → division deflators genuinely unbuildable in-repo → the §3 goods/services split's data caveat is confirmed hard. All accepted.

---

## 2. Completeness check — what BOTH design and skeptics missed

1. **The RDP paper re-pin cascade (biggest omission).** [stated] `documentation/rdp/` exists with build artifacts; memory records it as a 183pp, **uncommitted** paper with its own `make_rdp_*` tooling. Any live IRF-moving change (A1, price split) triggers a *second* documentation cascade beyond `documentation/paper_artifacts` — and doing it while the RDP is uncommitted risks pin churn mid-flight. [inferred] Sequencing prerequisite: **commit the RDP before any live model change.** The design budgeted "paper re-pin cascade" only under Option B; skeptics never mentioned the RDP at all.
2. **Tier-3 gate as both cost-collapser and free verifier.** (§1.1 above.) [stated] The gate is automated, falsification-tested, and hooked into `gate_all_regimes.sh`/pre-commit. Consequence missed by everyone: the skeptic's "A1 needs no regen" claim is *mechanically testable in ~1 hour* — add calibrated `theta_cost` on a branch, run `check_tier3_sync.sh`; empty `git diff au_pac.mod` = claim confirmed.
3. **Forecasting harness interaction.** [stated] `dynare/forecast_backtest_industry.m` exists — there is already industry-level forecast-backtest tooling that neither document mentions; Option 0a/0b satellites should hook into it rather than invent a parallel decomposition path, and a satellite extends the conditional-forecast product (division-level forecast attribution), a *value* item the design never listed. [inferred] A1's new equation is defined entirely from existing model vars (`p_E_level`, `p_M_ne_level`, `p_Qm_level`), so residual-replay jump-off survives, but backtests would shift and need re-validation.
4. **Multi-vintage I-O coefficient drift never assessed.** [stated] The bridge uses a single ABS 5209 2021-22 vintage. [assumed-absent] No repo artifact tests how much `m_c/m_ib/…` (or the proposed `o_d_k` division rows) drift across published I-O vintages. PEER-A handles drift via `upeg` trends; AUSPAC's fixed scalars silently assume stability. A drift check across two ABS vintages bounds the attribution error of *every* option (0a/0b/A1) and is nearly free. Neither design nor any skeptic raised it.
5. **Coarse β-shares from in-repo 5209.** The design notes 5209 "can give a coarser approximation [inferred]" for A1's β shares but the sequencing gates A1 entirely behind 5217 acquisition. Missed implication: recommendation-changer #3 ("if β shares negligible, A1's value collapses") is testable **today** from `data/io_tables_australia.xlsx` via the existing `build_io_bridge.m` parsing machinery — before spending anything on 5217.
6. **Network-block risk on the 6401 fallback.** [stated, memory `project_data_gap_audit_2026_07_10`] Prior ABS pulls (AWE, world-GDP) were network-blocked. The §3 price split's fallback target (fresh 6401 goods/services SDMX pull) may be similarly blocked — [inferred] the split may be *doubly* data-gated (no deflators in-repo AND fallback pull uncertain). No party flagged this.
7. **Minor**: [stated, memory] the ECB-MC machinery audit closed two Opus findings as OVERTURNED ("don't re-chase") on the MCE recursion — any future Option-B belief re-spec discussion should not reopen those. Also the design's "five sectors" phrasing vs. the OTC carve-out ([assumed-absent] whether OTC counts as a sixth VA slice was not checked by anyone, including this session — immaterial to the verdict).

---

## 3. FINAL CORRECTED VERDICT

**What I-O linkages buy.** At order 1 with fixed coefficients — the only form this architecture hosts — an PEER-A-style quantity I-O system is a linear re-expression of the live bridge at `au_pac.mod:3174`: marginal aggregate-IRF content **zero** [stated, triple-verified]. Its entire deliverable is attribution/decomposition, obtainable at identical first-order fidelity from a report-only satellite. The headline import-content gain is already live (`iad`/`iad_e`). The **one** genuinely new first-order aggregate channel is A1's intermediate-cost pass-through into domestic core inflation [stated: absent from `piQ_dom` by construction] — real but data-gated and E1-precedent-risky.

**True cost (amended).** Option 0a: ≤0.5 ag-carve, and cheaper than the design thought (quarterly SA division GVA already in `data/abs_rba/abs_5206_industry_gva.xlsx`; hook into existing `forecast_backtest_industry.m`). Option A1: **~1–1.5 ag-carves, down from 1.5–2** — the h_pac regen budget was mis-charged (no regen for calibrated `theta_cost` per :2029; ~5–7-min automated Tier-3 batch even if speeds are re-estimated) — but **add** the previously unbudgeted RDP re-pin cascade, which applies to *any* live IRF-moving change. Option B: 5–8 ag-carves stands; the binding cost is correctly the belief-companion **re-specification** (composition-change assert in `patch_hpac.m`), and its payoff is refuted-by-default pending the speed pre-test (identification case now *stronger*: 126 obs from 1994Q3). Option C: **permanent rejection, strengthened** — four of five sectors are supply-driven with no demand equation (design said three), renormalisation is the documented BK-breaker, and the distinctive I-O behaviour is provably second-order.

**Non-mining split.** Quantity-side live split: not worth it absent pre-test evidence of materially different division adjustment speeds — satellite only. Price-side goods/services deflator split: still the only split with plausible aggregate payoff, but **demote from "recommended bundle item" to "pending data"**: division deflators are confirmed unbuildable in-repo (chain-volume only, no current-price) and the 6401 fallback pull carries network-block risk.

**Recommended path (amended from design §5):**
1. **Commit the RDP paper first** (new prerequisite — pin-churn hazard).
2. **Option 0a satellite** (≤0.5 unit, bit-identical, gates = check_bk unchanged), wired to the existing industry backtest tooling.
3. **Pre-test battery (~0.5 unit, all from in-repo data)**: (i) division ECM/AR speed comparison on 5206 gaps (decides Option B permanently); (ii) coarse β-share materiality from in-repo 5209 (decides whether 5217 acquisition is worth pursuing at all); (iii) I-O coefficient vintage-drift check (bounds satellite attribution error).
4. **A1 only if (ii) passes**: calibrated-small first (no h_pac regen per :2029), Tier-3 gate + 3-regime BK as verification, single RDP/artifacts re-pin batch. The "bundle with the price split to save a re-pin cycle" argument is void (re-pin is minutes); bundle only if the split's data clears independently.
5. **Option B: never by default** (unchanged). **Option C: never** (unchanged, strengthened).

---

## 4. Confidence and caveats

**Solid (directly verified this session or by ≥2 independent skeptics against the tree):** the order-1 linearity/zero-marginal-content result (Claims 1–2, incl. the +0.0347 magnitude at `NEXT_PROJECT_nominal_PQ_migration_2026-06-17.md:~195`); `iad`/`iad_e` already live; ÷share BK-break and 4-of-5 supply-driven blockers for Option C; the :2029 no-regen doctrine and the regen_hpac/patch_hpac/Tier-3 pipeline; 135/139 h_pac counts; 5217 absent / 5206 division GVA present-but-volume-only.

**Resting on unverified assumptions:** (a) that a *re-estimated* `b0_pQ` is the only extra regen trigger for A1 — [inferred] from script headers, not executed; (b) β-share materiality (never computed, even coarsely); (c) division speeds ≈ aggregate (the load-bearing default for rejecting Option B — plausible, E1-precedent-consistent, but the test has never been run); (d) ABS 6401 goods/services pull feasibility under the network block; (e) the PEER-A overview quote (value skeptic's citation, not re-read this session); (f) whether `aux_pQ_nm.mod` would need the `theta_cost` term added to keep the PV cross-check (`verify_pac_chi_pv.m`) green — [assumed-absent] nothing read this session addresses it.

**Cheapest uncertainty-killers (<1 day each, ranked by decision leverage):**
1. **Coarse β-shares from in-repo 5209** (~2–3 h): reuse `data/build_io_bridge.m` parsing to compute intermediate-input cost shares of the nm sector. If small → A1 (the only affirmative build) collapses and the whole program reduces to the 0a satellite. Highest leverage per hour.
2. **Division-speed pre-test on in-repo 5206** (~half day): extract construction/market-services chain-volume GVA, Hamilton gaps, fit speeds vs aggregate. Permanently settles Option B and calibrates satellite persistence.
3. **Tier-3 falsification of the A1 no-regen claim** (~1 h): branch, add calibrated `theta_cost=ε`, run `dynare/aux/check_tier3_sync.sh` + 3-regime `check_bk`; empty h_pac diff empirically closes the one adjudicated dispute (§1.1) before any effort budgeting is finalized.
---

## PART 2 — DESIGN DOCUMENT (Fable, pre-adjudication; read Part 1 corrections first)

# DESIGN DOCUMENT — "Proper I-O linkages like PEER-A" for AUSPAC: options, costs, recommendation

Prepared by DESIGN lead. Evidence base: Scans A–E + two Opus math reviews (treated as ground truth); load-bearing line numbers re-verified this session against `/Users/davidstephan/Documents/AUSPAC/dynare/au_pac.mod` (4,279 lines): closure comment at :1376–1378, `m_c=0.535742` at :1379, `w_qn_nm=0.5830` at :1390, `dln_Q_nm_dem` at :3174, `iad` at :2980, and exactly **135** `h_pac_*` assignment literals (grep `^h_pac_.*=` = 135; 139 unique symbols). Tags: [stated] / [inferred] / [assumed-absent] per REVIEW_RUBRIC conventions.

---

## 1. What "proper I-O like PEER-A" means mechanically, and the honest first-order constraint

### 1.1 The PEER-A mechanism, precisely

[stated, Scan B] PEER-A's I-O machinery is four coupled pieces:

1. **B1 demand terms**: a fixed matrix (rows of the Leontief inverse `[I−A]⁻¹D`, from ABS I-O tables) maps 22 final-demand categories onto each of 11 industries' output demand terms `EG<ind>` (`PEER-A Doc - Equation Listing EV.txt:1038–1163`). Coefficients are fixed base-period parameters; slow drift only via stochastic `upeg` trends.
2. **B3 dynamic demand system**: each industry's output ECMs toward its I-O demand norm, with an AIDS-style relative-price substitution layer weighted by `a0g` (EQ:1179–1418).
3. **B4 supply-pool closure**: a **renormalising** scale factor `SFSUP = supply pool ÷ Σ industry outputs` forces market clearing (EQ:1421–1435).
4. **E6/E7 price cascade**: the same coefficient matrix aggregates industry VA prices into supply prices per expenditure category, which expenditure deflators ECM toward, closed by the `PSF` rescaling (EQ:2569–2923).

[stated, Scan B §3] Intermediate flows are **not** modelled explicitly even in PEER-A — they are pre-solved into the reduced-form coefficients. "Proper I-O" in the PEER-A sense = fixed-coefficient allocation of final demand to industry VA + a fixed-coefficient price cascade + renormalising closure, **not** a live inter-industry transactions matrix.

### 1.2 What AUSPAC already has of this

[stated] AUSPAC already runs a **one-directional, additive, partial** version of piece (1): the io_bridge scalars `m_c/m_ib/m_ih/m_g/m_x` (au_pac.mod:1379–1384, derived from ABS 5209 via `data/build_io_bridge.m`, B = V̂(I−A)⁻¹) route final demand into market-VA demand `dln_Q_nm_dem` (au_pac.mod:3174) and non-market contents `n_i` into `dln_Q_nmk_dem` (:3190), under the load-bearing closure `Σ w_i·m_i ≈ w_qn_nm` (:1376–1378). Category-differentiated **import content is already live**: `iad` with `w_iad_ne_c=0.193 … w_iad_ne_x=0.337` (:2980, :1538–1542) plus energy split `iad_e` (:2984) and mining-capex leakage `omega_m_imp=0.174` (:1443). What is absent: piece (3) renormalisation [stated, deliberately — Scan E §4.1], piece (4) the inter-sector price cascade [stated absent, Scan E §1.4], and any within-market industry split [assumed-absent, Scan A §1.2].

### 1.3 The honest first-order-perturbation constraint (the central fact of this document)

[stated, repo-proven] AUSPAC is solved at first order, and the repo has an airtight prior proof (`NEXT_PROJECT_nominal_PQ_migration_2026-06-17.md:159–160`, verified with `dynare/solve_backward_nl.m`) that endogenous-share reweighting is **identically zero at order 1**: the Divisia `piQ` correction (au_pac.mod:2158–2160) is a product of two SS-zero deviations, so its Jacobian entry at steady state is zero. Measured nonlinear magnitude: +0.035pp `piQ` on a 10% permanent ToT; real-output effect ~1e-5.

[inferred, high-confidence — Math review 1 §1.1] Consequence for I-O: with **fixed** coefficients, the map from final-demand log-deviations to VA log-deviations is a **constant matrix**; summed at VA weights it is a fixed linear combination of the same demand deviations — i.e. algebraically the object au_pac.mod:3174 already implements. Therefore, at first order:

- A fixed-coefficient I-O **quantity** overlay adds **zero marginal aggregate dynamic content** over the current bridge. Its value is attribution/decomposition only.
- The things that would make I-O move aggregate dynamics — time-varying coefficients, CES/AIDS substitution, double-deflation — are **≥2nd-order effects**, and the model cannot go to order 2 (`stoch_simul(order=2)` fails with `hessian_eq_zero` [stated, Scan E §2.3]); the only route is the nonlinear backward solver, which FR-BDF/ECB-MC use but AUSPAC uses only as a diagnostic.
- The **one genuinely new first-order channel** an I-O structure offers is the inter-sector **price cross-term** (intermediate-input cost in each sector's deflator, PEER-B Eq. 5b form) — because AUSPAC's price side is currently additive fixed-weight with no cost cascade [stated, au_pac.mod:1904; Scan E §1.4]. That channel can move aggregate **inflation** IRFs [inferred, Math review 2 §1(b)].

A split of the non-mining market into divisions moves the **aggregate** IRF only through one mechanism: if the divisions have materially **different adjustment speeds/persistence** (different PAC/ECM coefficients), the fixed-weight sum of their responses differs from the single-block response [inferred, Math review 2 §1(a)]. Otherwise it is pure decomposition.

---

## 2. Design options

Effort unit: **1 ag-carve** = the documented agriculture carve-out (Phase 0–3: 1 estimator, io_bridge re-derivation, ~7 au_pac.mod edit points, full gate battery, no new PAC block, no h_pac regen; 2 sessions) [stated, Scan E §3].

---

### Option 0 — Do nothing live / build a reporting **bridge satellite**

**Mechanics.** Keep the live model bit-identical. Add an attribution layer that allocates the aggregate market gap and final demand to divisions using fixed ABS 5209/5206 shares. Two sub-variants:

- **0a (inside Dynare, report-only):** ~10–15 new endogenous vars in the established "Feeds nothing live" pattern (exactly like `share_*_nom`, au_pac.mod:2457–2474). E.g. per division d ∈ {cst, svc, gds}:
  ```
  // report-only division demand term (fixed IOIG row weights o_d_*)
  dln_EG_cst = o_cst_c*(dln_c-g_c) + o_cst_ih*(dln_ih-g_ih) + o_cst_ib*((dln_ib-g_ib)-w_ib_m*dln_ib_m)
             + o_cst_g*(dln_g-g_g) + o_cst_ig*(dln_ig-g_g) + o_cst_x*(dln_x-g_x) + w_qd_cst*g_qnm;
  yhat_cst_rep = rho_cst_rep*yhat_cst_rep(-1) + (dln_EG_cst - w_qd_cst*dln_y_star_nm);   // reporting gap, no feedback
  ```
  with adding-up trap `Σ_d o_d_k = m_k` per demand category k (the division rows must sum back to the existing bridge scalars).
- **0b (outside Dynare):** a post-processing R/MATLAB script that multiplies simulated final-demand IRF paths by a fixed division-content matrix and emits division IRFs/decompositions. Zero model risk at all.

**Data:** ABS 5209 already in repo (`data/io_tables_australia.xlsx`); optionally ABS 5206 quarterly division GVA (available, not yet extracted [stated, Scan D §11]) to sanity-check the satellite against history.
**Estimation plan:** none — pure imposed structure (policy-compliant: coefficients are theory/accounting impositions [stated, Scan E §4.4]). Optional per-division reporting AR persistence fitted by OLS on ABS 5206 division gaps.
**Effort:** 0a ≈ **0.5 ag-carve** (simpler than ag: no weight re-partition of the live closure if divisions read the *existing* `m_k` rows). 0b ≈ **0.25 ag-carve**. One PR each.
**BK/regime risk:** 0a bit-identical by construction (no leads, no feedback; gate = check_bk unchanged); 0b zero.
**Newly answers:** "which industries absorb shock X" (fiscal incidence by division, construction share of a rate-hike GDP hit, services share of a consumption shock) — the PEER-A headline deliverable — at first-order fidelity equal to a live split [inferred from §1.3].
**Doesn't answer:** anything requiring the divisions to feed back (nothing does at order 1 with fixed coefficients anyway).

---

### Option A — Targeted new channels only: intermediate-cost pass-through (+ optional fixed factor). No matrix, no split.

**Rationale.** [inferred, both math reviews concur] The only content of "do I-O" that changes aggregate IRFs at first order is the price cascade's cost cross-term. Import-content-by-category, the other headline gain, is **already live** (`iad`/`iad_e`, :2980/:2984) — no action.

**A1 — Intermediate-input cost index into sector deflator ECMs (PEER-B Eq. 5b form).** Sketch in repo notation, respecting the two hard doctrines (level/EC infrastructure only — never I(1) into a stationary gap [stated doctrine, Scan E §4.2]; additive, calibrated-small):
```
// intermediate-cost index for the nm-market sector (fixed ABS 5217 shares beta_*; SS=0 de-drifted levels)
pcost_nm_level = beta_egw_nm*p_E_level + beta_m_nm*p_M_ne_level + beta_qm_nm*(p_Qm_level - pcm_drift_offset);
// new EC leg in the pQ_level_nm PAC/ECM, mirroring the existing theta_rer*(pcm_aud_level(-1) - pQ_level_nm_cyc(-1)) pattern (au_pac.mod:2031):
...
+ theta_cost*(pcost_nm_level(-1) - pQ_level_nm_cyc(-1))
```
The mining-price leg must ride the **level** infrastructure (`pcm_aud_level` precedent, :2031) because `p_Qm_level` tracks I(1) `pcom_bar` [stated, Math review 1 §3.2].

**A2 (optional, not really I-O) — fixed factor in mining/agriculture supply** (PEER-B-style rent term flattening long-run export supply) [stated as PEER-B mechanism, Scan C §6.A]. Note the roadmap already logged "PEER-B fixed-factor accounting" as a Tier-1 DONE item [stated, Scan E §1.2]; scope here is only whatever residual (live rent term in `ln_QN_m`) remains — verify before building [inferred; I did not re-verify the Tier-1 item's exact content].

**Data required:** the β shares need **ABS 5217 supply-use tables — currently absent from the repo** [stated, Scan D §11]; acquisition + a `build_intermediate_cost_shares.m` builder is a prerequisite. (ABS 5209 in-repo can give a coarser approximation [inferred].)
**Estimation plan (policy-compliant):** β shares **imposed** from ABS 5217; `theta_cost` speed nominally estimable by adding the EC leg to the existing `pQ_nm` ECM regression, but the strong repo precedent is that AU relative-price/cross-price elasticities land insignificant or wrong-signed (`AU_DOMESTIC_MODELS_GAP_AUDIT:E1` [stated]) — expect **calibrate-small-with-disclosure**, satellite-first, then promotion vote.
**Effort:** **1.5–2 ag-carves** total: data acquisition + builder (~0.5), reporting satellite + gates (~0.5), live promotion (~0.5–1, **including a full h_pac/pv regen batch iff the term feeds `pQ_level_nm`/`piQ`/`pi_w`** — it does, since the point is core inflation, so budget the regen: `regen_all_artifacts.m` + re-pin of the 135 frozen literals [stated regen doctrine, Scan E §4.6]). 2–3 PRs.
**BK/regime risks:** (i) price–wage–price resonance if the coefficient is large and the wage feedback un-damped (repo analogue: `rho_ynm`→1 gave max|eig|=1.0146 [stated, Scan E §2.5]) — mitigated by calibrated-small + EC-level form; (ii) I(1)-into-gap if routed wrongly — mitigated by the level pattern; (iii) belief-regen invalidation if regen skipped — hard gate. All three per-regime (VAR/HYBRID/MCE) BK checks required.
**Newly answers:** energy/imported-intermediate/commodity **cost-push into domestic core inflation** — a channel `piQ_dom`'s ex-mining construction currently suppresses by design [stated, au_pac.mod:2164–2167]; carbon-price/energy-shock scenarios; AUD-depreciation pass-through via intermediates rather than only final import prices. This is the single highest-value item in the whole "do I-O" bundle [inferred, both math reviews].

---

### Option B — Fixed-coefficient I-O overlay + live split of non-mining market into 2–3 divisions

**Mechanics.** Split `w_qn_nm=0.5830` into e.g. construction (`w_qn_cst≈0.08`), market services (`w_qn_svc≈0.38`), goods-producing ex-construction (`w_qn_gds≈0.12`) [shares indicative, must be re-derived from ABS 5206/5209 — [inferred], not repo-verified]. Each division gets the full FR-BDF market template: CES/trend potential, demand accumulator with its own io_bridge row (`dln_Q_cst_dem = Σ_k o_cst_k*(dln_k − g_k) − theta_dem_cst*yhat_cst_resid(-1) + w_qn_cst*g_qcst`), demand residual, belief proxy, VA-price PAC, employment PAC, investment PAC. Aggregation stays **additive at fixed weights** (never ÷share): `ln_Q = … + w_qn_cst*ln_QN_cst + yhat_cst_resid + …`, with per-division closures `Σ_k w_k·o_d_k ≈ w_qn_d` (three closure traps instead of one).

**Data required:** ABS 5206 quarterly division GVA (available, unextracted [stated, Scan D §12.1]); division deflators — **quarterly nominal GVA by division needed for implicit price deflators is not confirmed available in-repo or in ABS quarterly form; sector/market VA deflators were explicitly DEFERRED in the 2026-07-10 data-gap audit** [stated, memory `project_data_gap_audit_2026_07_10`; availability of quarterly division deflators is [assumed-absent] until verified]; division labour — quarterly labour-by-detailed-industry beyond mining/O+P+Q is absent from the repo [stated, Scan D §8/§11]; per-division quarterly investment would need the 15-column annual GFCF Denton file re-cut (partially available [stated, Scan D §7]).
**Estimation plan:** weights/contents imposed (ABS 5206/5209); PAC speeds, deflator ECM speeds, employment elasticities estimated per division (~6–10 coefficients each, ~20–30 total on ~130 obs from 1993Q1) — estimable per-equation but **jointly weakly identified**: AU division cycles (construction, services) are near-collinear with the aggregate cycle [inferred, flagged as general AU knowledge in Math review 2 §2.3; no cross-division correlation evidence exists in-repo], the same pattern that killed every relative-price elasticity [stated, E1]. **Mandatory pre-test before any build:** per-division cointegration of demand-content with the candidate potential anchor (DF-GLS/Johansen) — division PAC targets are otherwise **ill-defined** (construction is stock-adjustment-driven, not aggregate-income-driven) [inferred, Math review 2 §2.4; test [assumed-absent] from repo].
**Effort:** **≈5–8 ag-carves**. Cost drivers beyond the ag template [stated/inferred, Math review 1 §2.b]: +30–100 endogenous vars, +12–20 shocks, ~3× PAC machinery (+9-ish PAC blocks, +200–300 new h_pac literals), and — the binding item — **mandatory joint belief-VAR re-specification and full re-pin of all 135 existing frozen h_pac literals** (each division `yhat` becomes a belief state; agriculture avoided this only by staying a no-feedback AR satellite [stated, Scan E §4.6/§3.2]). Plus 3-regime BK re-verification, moments, identities, paper re-pin cascade. 6–10 PRs across many sessions.
**BK/regime risks:** high. More forward-looking PAC leads = larger BK knife-edge surface; three closure wedges instead of one; belief-regen coordination; `rho_y*` damping must be re-tuned per division (the aggregate needed rho_ynm=0.30 to stay stable [stated]).
**Newly answers over Option 0:** **only** division-specific *endogenous dynamics* — i.e. aggregate IRFs change only insofar as estimated division speeds genuinely differ (§1.3). If the pre-test/estimation lands division speeds ≈ aggregate (the likely outcome given collinearity), Option B delivers exactly what Option 0 delivers, at ~10–15× the cost and with live BK risk [inferred].

---

### Option C — Full PEER-A-style gross-output I-O (B1–B4 + E6–E7 equivalents)

**Mechanics:** full demand-vector → 11-ish industry allocation, supply-pool renormalisation, price cascade with PSF-style closure, all sectors demand-determined in the short run.
**Verdict: not buildable in this architecture; recommend permanent rejection.** Three independent, documented blockers [all stated]:
1. **Renormalisation breaks BK.** PEER-A's `SFSUP` (EQ:1421–1435) divides by the supply pool; the repo's own finding is that ÷share amplifies gap→demand feedback ("6th-root blow-up") and breaks BK — the exact resonance `rho_ynm` damping suppresses (`ECBMC_REARCH_SKETCH.md:39`; Scan E §4.1). Additive-only is hard doctrine.
2. **Three of five sectors are supply-driven with no demand equation** (mining, dwellings, agriculture) [stated, Scan A §2]; routing all final demand through a matrix requires converting them to demand form — a ground-up rebuild — and the one tested I-O demand leg for mining was **data-rejected** (psi_dom=−0.026, t=−0.1; `MODEL_HISTORY_AND_FINDINGS.md:702` [stated]).
3. **The distinctive behaviour of a full I-O system (double-deflation, moving shares) is second-order** and hence invisible at the model's solution order (§1.3); making it visible means abandoning first-order perturbation for the nonlinear backward solver as the primary production solver — a different model.
**Effort if attempted anyway:** [inferred] 15–25 ag-carves / an effective rewrite, for first-order marginal aggregate content ≈ 0.
**Prior recorded answer:** already rejected (`ECBMC_REARCH_SKETCH.md:29–44`; Scan E §5.1). The math reviews confirm the rejection is mathematically sound, not just architectural preference.

---

## 3. The non-mining-market split: specific recommendation

**Recommended split, if any is ever taken live: a PRICE-side two-way split of the market VA deflator into market-goods vs market-services** (`pQ_level_nm → w_pg*pQ_level_nm_g + w_ps*pQ_level_nm_s`, two ECMs with separately estimated speeds/anchors, quantity side untouched). Reasoning [inferred, Math review 2 §4.1(ii)]:
- It is the **only** split with a plausible aggregate-IRF payoff at first order, because it changes the **persistence composition of core inflation** (services stickier/ULC-driven vs goods import/AUD-driven) — directly the RBA services-inflation question. AUSPAC's core CPI currently blends market/non-market (0.8484/0.1516, au_pac.mod:1325–1326) and splits food/energy/rent (:2108) but has **no market goods-vs-services distinction** [assumed-absent].
- Two deflator ECM speeds on ~130 obs is a far easier identification problem than 3 division PAC blocks, and it partially overlaps with Option A1 (imported-intermediate content differs sharply goods vs services), so the two reinforce.
- **Data caveat (must verify first):** quarterly market-services vs goods VA deflators are not in the repo, and sector VA deflators were explicitly deferred in the data-gap audit [stated]; the fallback estimation target is ABS 6401 CPI market-services vs goods components (available quarterly [inferred, standard ABS release — not repo-verified]).

**Quantity-side splits (construction carve, etc.): reporting satellite only (Option 0), not live.** Construction/housing rate transmission is already carried on the demand side (ih PAC, house-price ECM, DSR, Tobin-Q, dwellings quasi-industry [stated, Scan A §2.5 + memory]); a live construction VA block adds aggregate content only via a distinct estimated speed, which is untested and likely unidentified (§2 Option B).

**I-O dependency: the split is orthogonal to I-O linkages.** [inferred, firm] The price split needs no allocation matrix (it re-partitions an existing deflator); the quantity satellite reuses the existing bridge scalars; neither requires, nor is required by, Option A's cost-pass-through. The only touchpoint is bookkeeping: any weight re-derivation must re-pin the `Σ w_i·m_i = w_qn_nm` closure (:1376–1378).

---

## 4. Interaction & sequencing (if the user eventually wants "both")

Order:
1. **Option 0a satellite** first (0.5 ag-carve, zero risk) — this alone answers most of the "like PEER-A" industry-attribution demand and generates the evidence base (division gap histories from ABS 5206) for every later decision.
2. **Pre-tests, before committing to anything live:** (i) division cointegration tests (§2 Option B); (ii) division-speed difference test (do construction/services ECM speeds on ABS 5206 gaps differ significantly from the aggregate?); (iii) ABS 5217 acquisition + β-share build for A1. These are ~0.5 ag-carve of pure analysis and are the decision gates.
3. **Option A1** (cost pass-through) if and only if β shares are material and the calibrated-small channel survives the satellite stage — bundle its belief regen with any other belief-touching change in ONE regen batch [stated doctrine, Scan E §4.6].
4. **Price-side goods/services split** (§3) — can share the same regen batch as A1 (both touch `pQ_level_nm`/`piQ`); doing them together saves one full 135-literal re-pin cycle.
5. **Option B live quantity split**: only if pre-test (ii) shows genuinely different identified speeds. Otherwise never.

**Dead-weight list — do NOT build regardless of path** (order-1 ceiling / BK doctrine make these inert or destructive, all previously proven or rejected [stated]):
- Endogenous shares / Divisia reweighting as a dynamic channel (order-1 zero; proven).
- CES/AIDS demand substitution between industries (exceeds FR-BDF/ECB-MC fidelity; AU elasticities unidentifiable; ≥2nd order).
- `SFSUP`/PSF-style renormalising closures (÷share BK-break).
- Mining domestic-demand I-O leg (data-rejected, t=−0.1).
- Cross-sector labour reallocation / market-clearing layer (rejected: architecture lacks the layer).
- Full Option C.

---

## 5. RECOMMENDATION

**Do not do the big rewrite.** [inferred conclusion from stated evidence] At first order with fixed coefficients — the only form this codebase can host — an PEER-A-style I-O quantity system is a linear re-expression of the bridge AUSPAC already runs: **its marginal aggregate-IRF content is zero**, its distinctive behaviours are provably second-order, and its closure mechanism is the one operation (renormalisation) the architecture demonstrably cannot survive. The full rewrite would cost 15–25 ag-carve units and re-open all 135 belief literals to buy a decomposition that a 0.5-unit reporting satellite delivers with identical first-order fidelity.

**Do instead, in order:** (1) Option 0a satellite now; (2) the ~0.5-unit pre-test battery; (3) Option A1 intermediate-cost pass-through + the goods/services deflator split as one bundled belief-regen batch (~2–2.5 ag-carves total) — these two are the only items in the entire "proper I-O" bundle that can change aggregate IRFs, they answer the genuinely new policy questions (cost-push inflation, services-inflation persistence), and they follow every established doctrine (additive, level/EC for I(1), impose-shares/estimate-speeds, satellite-first).

**Evidence that would change this recommendation:**
1. If the division-speed pre-test shows construction/market-services adjustment speeds are **significantly and robustly different** from the aggregate (and division PAC targets cointegrate with their anchors), Option B's live split acquires real aggregate content → upgrade B from "never by default" to "considered, 5–8 units".
2. If the project ever migrates its production solver to the nonlinear backward solve (`solve_backward_nl.m`) as FR-BDF itself does, the order-1 ceiling lifts and endogenous-share/double-deflation machinery becomes live content → re-open the Option C question from scratch.
3. If ABS 5217 β shares turn out negligible (intermediate cross-content of non-mining sectors small), A1's value collapses → recommendation reduces to Option 0a only.
4. If a future ABS vintage delivers quarterly division deflators, the goods/services split's data caveat clears and its priority rises.

---

## 6. Five most load-bearing claims (for adversarial verification)

1. **At first order with fixed coefficients, an I-O quantity allocation is a constant linear map from final-demand deviations to VA deviations and therefore adds zero marginal aggregate dynamic content over the existing fixed-weight bridge at au_pac.mod:3174** [inferred from stated repo proof; Math review 1 §1.1].
2. **Endogenous-share/Divisia reweighting is identically zero at order 1 in this model — the `piQ` Divisia term (au_pac.mod:2158–2160) is a product of two SS-zero deviations, proven in `NEXT_PROJECT_nominal_PQ_migration_2026-06-17.md:159–160` with measured nonlinear magnitude +0.035pp on a 10% permanent ToT** [stated].
3. **A full PEER-A-style system is blocked because its `SFSUP`-style renormalising closure is the ÷share operation the repo documented as BK-breaking (`ECBMC_REARCH_SKETCH.md:39`), and three of AUSPAC's five sectors (mining, dwellings, agriculture) have no demand equation to route a demand matrix into** [stated].
4. **Category-differentiated import content of final demand is already live in AUSPAC via `iad`/`iad_e` (au_pac.mod:2980, 2984; weights :1538–1548), so that headline I-O gain requires no action** [stated].
5. **Any live change feeding the belief-touching states (`piQ`, `pQ_level_nm`, `pi_w`, `yhat_*`) — which includes both the recommended cost-pass-through and any live nm-market split — invalidates the 135 frozen `h_pac_*` literals (verified count: 135 assignments in au_pac.mod) and mandates a full `regen_all_artifacts.m` re-pin batch** [stated doctrine + verified count].
---

# IMPLEMENTATION ADDENDUM — recommended sequence executed 2026-07-23 (same day)

All five steps of the recommended path were implemented and verified the same day (commits deb67bd, aae969d).

## Step 1 — RDP prerequisite: already satisfied
`documentation/rdp/` was committed in 929854f before this work began; the pin-churn hazard was closed at the outset.

## Step 2 — Option 0a division satellite: BUILT, VERIFIED, COMMITTED (aae969d)
- `data/build_io_division_rows.m` computes division rows o_d_k (cst = construction IOIG 3001–3201; gds = manufacturing 1101–2502 + utilities 2601–2901; svc = market-services rest) from the same B = V̂(I−A)⁻¹ pass as the live bridge. **Adding-up asserted in-builder**: Σ_d o_d_k = m_k to 1e-12 and recomputed m_k match the au_pac.mod pins to 5e-7.
- Satellite formulation (au_pac.mod, after `yhat_nm_resid`): per-division composition **tilt recursion** `tilt_d = (1−θ_dem)·tilt_d(−1) + (DDL_d − s_d·DDL_agg)` with `yhat_d_rep = s_d·yhat_nm_resid + tilt_d`, svc parameters pinned as exact residuals. Σ tilts obeys a zero recursion ⇒ **exact adding-up by construction**; no leads, no new unit roots (+3 stable roots at 0.95).
- **Verification**: trap var `yhat_sat_sum_rep` max |IRF| = 1.4e-18 across all 92 shocks × 200 quarters; max |IRF diff| vs the pre-edit baseline over all 12,665 pre-existing IRF fields = 3.8e-12 (QZ refactorization noise); `gate_all_regimes.sh` 3/3 PASS with **committed report pins byte-identical** (VAR −0.3388@Q7 / HYBRID −0.3861 / MCE −0.3783 unchanged).
- Division monetary IRFs are economically sensible (svc absorbs most of the market gap; cst −0.29% sector-units @Q8).
- **Backtest** (`forecast_backtest_divisions.m`, additive C6 clone; actuals = `data/division_gva_splits.csv` from ABS 5206 Tab 6 SA CVM, builder `build_division_gva_splits.m` with 3-way SA/unit/descriptor asserts): division growth beats RW at h≥2–8 (m/RW 0.58–0.93), ≈AR(1) at h≥4, both windows (2015–23, 2003–12) — the attribution layer does not degrade forecast fidelity relative to the aggregate market row. h=1 division noise is unforecastable from aggregate shocks, as expected. Report: `dynare/backtest_divisions_report.txt`.

## Step 3 — pre-test battery: ALL THREE RUN
- **(i) β-share materiality (decides A1): MATERIAL.** External intermediate inputs of the market-ex-ag sector (ABS 5209 2021-22 IxI, user-side columns): imports 14.2% of gross output (38.8% of VA), mining 2.1%, elec/gas 1.4%, petroleum products 0.9% ⇒ A1 base = **18.5% of GO = 50.5% of market VA**. Not negligible ⇒ A1 built (Step 4). Own-market intermediates 43.4% of GO (net out of a sector index).
- **(ii) division speeds (decides Option B): REJECT, permanently.** `dynare/pretest_division_speeds.m` (Hamilton h=8/p=4 gaps on 5206 SA CVM; ECM speed λ and gap-AR ρ per division vs aggregate, HAC(4)): λ = 0.031/0.080/0.067 (cst/gds/svc) vs aggregate 0.051 in the estimation sample — all |z| ≤ 0.98 in BOTH samples; ρ range 0.79–0.89 everywhere. Pre-registered rule ⇒ **Option B stays "never"**; the satellite is the terminal deliverable for quantity-side division detail.
- **(iii) vintage drift (bounds attribution error): SMALL.** ABS 5209 2018-19 raw Tables 2+7 (downloaded; network available): max |drift| over all m_k and o_d_k = **0.031** (m_x, ToT/COVID export composition; ≤0.017 on division rows), division VA shares drift ≤0.006, β-base 0.180 vs 0.185 (stable AND material in both vintages). One classification change: 2018-19 has a single dwellings code 6701 vs 2021-22's 6700+6701 imputed/actual split (handled). Fixed-coefficient attribution error is bounded at a few percent of the attributed contribution.

## Step 4 — A1 intermediate-cost pass-through: WIRED DEFAULT-OFF; promotion evidence produced; PROMOTION IS THE ONE OPEN DECISION
- Implementation: report var `pcost_nm_rel` = external-input cost RELATIVE to the own VA price (imports composite `w_m_ne·p_M_ne_level + w_m_e·p_M_e_level` weight 0.8725; mining `pcm_aud_level` weight 0.1275 — normalized 5209 GO shares; elec/gas + petrol have no model price, excluded and documented) + EC leg `theta_cost·pcost_nm_rel(−1)` in `pQ_level_nm`, mirroring the `theta_rer` level-EC pattern (I(1)-safe). **`theta_cost = 0` default ⇒ bit-identical, all pins intact.**
- **Tier-3 falsification of the no-regen claim: PASS** (`check_tier3_sync.sh` on the committed A1 tree: h_pac regen + patch ⇒ empty `git diff au_pac.mod`; 6 OK / 0 FAIL). The adjudication §1.1 corrected rule is now empirically closed: calibrated θ_cost needs NO belief re-pin.
- **θ_cost = 0.02 in-memory diagnostic** (C6 phi-off pattern, no .mod change; stability preserved, max|eig| = 1.0 exactly): the channel is live, correctly signed, and **potent** — unit eps_pm_ne: pQ_level_nm peak +433% (0.025→0.136), piQ +19%, pi_w +117%; unit eps_s (FX): pQ_level_nm +167%, pi_w +88%; eps_i: piQ +3%. Headline pi_au Q1 peaks unchanged (mechanical import-price peak; A1 lifts the domestic price-level tail).
- **Promotion recommendation (NOT taken autonomously — user decision):** the diagnostic says θ_cost = 0.02 is already *large* (wage-price amplification is the binding constraint, exactly the resonance risk flagged in the design); a promoted value should be **θ ≤ 0.01**, ideally preceded by an estimation attempt of the EC leg in the pQ_nm regression (NOTE: re-estimating b0_pQ alongside triggers the aux_pQ_nm re-pin per the verifier's §1.1 corrected rule). Promotion also triggers the artifacts/RDP re-pin batch (single batch; Tier-3 makes the mechanical re-pin minutes). Until promoted, AUSPAC carries the channel at zero cost and pins are untouched.

## Residual open items
1. **θ_cost promotion vote** (above) — the only substantive open decision.
2. ABS 5217 supply-use acquisition would refine the β split (imports-vs-domestic by source industry) — optional; the 5209 coarse base is material and vintage-stable, so this is no longer a gate.
3. Goods/services **price-side** split remains data-blocked (no nominal division GVA in-repo; 6401 fallback untested) — unchanged from the main report.
4. `data/DATA_DICTIONARY.md` rows for the two new CSVs (io_division_rows.csv, division_gva_splits.csv) — housekeeping.

---

# ADDENDUM 2 — theta_cost promotion decided by estimation (2026-07-23, same day)

Open item 1 is CLOSED. Per the recommendation, theta_cost was put to the data before any calibration:
`data/pac_blocks/estimate_theta_cost_ecm.m` (marginal EC-leg design cloning `estimate_va_price_rer_ecm.m`,
the script that estimated theta_rer itself; b0_pQ/b1_pQ NOT re-estimated, so no aux_pQ_nm re-pin).
Empirical index: 0.8725·log(p_M IPD) + 0.1275·log(RBA I02 A$), vs the VA deflator; sample 1982Q3–2025Q4.

**Result (pre-registered rule: promote iff headline t≥1.96 AND robust): DO NOT PROMOTE.**
- (a) headline (+RER control, full sample): θ = +0.0215, HAC t = +1.80 — short of 5%.
- (b) no RER control: θ = +0.0055, t = +1.87 — lands on theta_rer's 0.0067 scale.
- (c) imports-only gap: θ = +0.0197, t = +1.62.
- (d) **estimation window 1993Q2+: θ = +0.0038, t = +0.24 — zero.** The full-sample near-significance
  is entirely pre-inflation-targeting. No cointegration (EG ADF −1.93 vs −3.4).

**Standing verdict: θ_cost = 0 is now an estimated result, not a default.** The intermediate-cost
pass-through channel is structurally present (wired, zero-cost, Tier-3-clean) and empirically dormant
in inflation-targeting-era AU data — the third consecutive time this equation class has returned this
answer (theta_rer 0.0067; E1 precedent). RDP-ready sentence: the model carries an PEER-B-Eq-5b
intermediate-cost channel whose EC speed estimates insignificantly different from zero post-1993.
Don't re-chase without new data or an explicit pre-1993/energy-scenario question; if ever calibrated
for scenario work, θ ≤ 0.01 + the artifacts/RDP re-pin batch (documented in the .mod param block).
