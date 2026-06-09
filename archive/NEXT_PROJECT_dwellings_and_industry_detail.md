# NEXT_PROJECT — Dwellings quasi-industry + multi-industry detail (peer AU models mining)

*Drafted 2026-06-04 from a 10-agent research workflow (`wf_3c5b4ad0-81e`) over PEER-B (Treasury, 2021), PEER-A (Outlook
Economics / Murphy), the live `dynare/au_pac.mod`, and FR-BDF. Source-fidelity critic verdict: **accurate**. AUSPAC-feasibility
critic verdict: **feasible-with-changes** (no blockers on the core dwellings upgrade). House style follows
`next_session.md` (Why / Data / Model recipe / Phased rollout with gates / Effort / Risks). Supersedes nothing — this is the
spec for the work AFTER the mining split, picking up the `next_session.md §6` "Deferred to later rounds — Finer industry
splits" item and the user's specific interest in the **ownership-of-dwellings quasi-industry**.*

> Converted reference text used by the workflow lives in `.scratch_refs/` (gitignored: `peerb.txt`, `peera_equations.txt`,
> `peera_database.txt`, regenerated from `references/peerb.pdf` and the two PEER-A `.docx`). Delete when done.

---

## 0. TL;DR

1. **peer AU models are both genuine multi-industry models** and both bracket the design space for AUSPAC's next move:
   - **PEER-B (Treasury)** = **3 producing industries (agriculture, mining, non-commodities) + 1 quasi-industry (ownership of
     dwellings)**. Each commodity industry **and** dwellings carries an **industry-specific fixed factor** (agricultural land,
     mineral resources, housing land `F_OOD`), CES with σ≈0.5 (<1).
   - **PEER-A (Murphy/Outlook)** = **~11 ANZSIC-composite producing industries + dwellings + a tax wedge**, an I-O
     weighted-demand + AIDS price-substitution demand system, **no fixed factor anywhere** (decreasing returns via CES + augmenting
     efficiencies).
2. **Ownership of dwellings (the focal question):**
   - **PEER-B** = a CES quasi-industry in dwelling capital + housing-land fixed factor `F_OOD` (no labour, no corporate tax);
     output supply-determined short-run, **rental price clears the market**; Tobin-q housing investment with a **direct
     cash-minus-10y monetary spread**; a distinct **housing-wealth term `VW^H`** in consumption.
   - **PEER-A** = radically simpler, **no fixed factor**: **"Production of Rent" `cre = xrcre·kdw(-1)`** (rental-services output
     is a fixed yield on lagged dwelling capital), capital accumulates by PIM (`kdw = kdw(-1)(1-rkddw)+idw`), **two Tobin-Q
     ratios** (one for investment `qdwi`, one for wealth `qdw`), established house prices `PKDWE`, and a **housing-wealth +
     relative-price effect on consumption**.
   - **AUSPAC today** = ownership of dwellings is a **dead placeholder**: `dln_y_star_dw = eps_y_dw` (stderr 0.001), gap
     `yhat_dw_gap = yhat_nm` (a literal clone of non-mining), `w_qn_dw = 0.0928`. No rent, no dwelling capital, no price, no
     wealth channel. Residential **construction** lives in a *separate, disconnected* housing-investment PAC (`dln_ih`,
     `ph_gap`). This faithfully copies FR-BDF, which excludes housing-services capital from its CES and omits housing wealth
     from consumption.
3. **Recommended next move: upgrade ownership of dwellings to a real quasi-industry the PEER-A way** (Production-of-Rent +
   capacity ratchet), **NOT the PEER-B fixed-factor way** — AU data does not identify a housing-land fixed factor (the L1/L2/L3
   mining fixed-factor levers were already rejected), and the PEER-A route is a **near-line-for-line clone of the already-verified
   mining supply block** (BK-safe by construction: no PAC, no FOC, no forward jumper, no belief-VAR regen).
4. **The bigger programme** (this doc's roadmap): **Milestone A — Dwellings quasi-industry** → **Milestone B — Agriculture as a
   2nd commodity price-taker (clone mining)** → **Milestone C — hard decision gate (default: STAY COARSE; do NOT import the
   PEER-A I-O/AIDS demand system) + paper**. ~10–16 sessions. Convert ~28% of GVA (dwellings 9.3% + non-market-public 18.5%) from
   "cloned-from-non-mining" placeholders into real branches at low BK risk.

---

## 1. Reference comparison — FR-BDF / peer AU models / AUSPAC-now

| Dimension | FR-BDF (wp736) | PEER-B (Treasury 2021) | PEER-A (Murphy/Outlook) | AUSPAC now |
|---|---|---|---|---|
| **# industries** | 0 (single market CES; housing/ag/non-market capital excluded) | **3 + 1 quasi** (ag, mining, non-comm; + dwellings) | **~11 ANZSIC** + dwellings + tax wedge (`gdpp` identity has 11 producing + `gdwt` + `gits` + `dispad`) | **4 potential branches**, only 1 behavioural: mining (thin supply), non-mining-market (full CES+FOC+PAC), non-market-public + dwellings (frozen trends) |
| **Partition dimension** | aggregate | production + trade by industry; 1 national wage/NAIRU | production GVA × {output, labour, capital/inv, price} per industry; trade | **supply side only** (4-way potential); aggregate demand identity; 1 national `pi_w` |
| **Demand routing** | aggregate identity | 2-layer: macro sets aggregate components → fixed-share I-O/total-supply bridge to industries | **2-stage I-O**: B1 `EGi=Σ o[i][j]·comp_j` + B3 AIDS shares + **B4 `sfsup` ÷-share renorm** | **aggregate `yhat_dom`** + **additive narrowing** (subtract mining capex off the stable aggregate, never ÷share) |
| **Fixed factors** | none | **yes** — ag land, mineral resources, **housing land `F_OOD`**; non-comm has none; σ(F,L)≈0.5 | **none** (CES + augmenting efficiencies) | **none** (AU data rejects them; L1/L2/L3 levers rejected) |
| **Commodity vs non-comm pricing** | single deflator block | **Classical/flexible** commodities (mining contemporaneous, ag 2-qtr flow-through) vs **Keynesian/sticky** non-comm | ag/min deflators error-correct to world-price; non-tradeable to CES markup | **already mirrors PEER-B**: mining `pi_Q_m` full pass-through (`alpha_pQm=1`); non-mining sticky PAC clone |
| **Dwellings** | separate; not an industry; residential construction PAC; house price = constrained AR(2); **no housing wealth** | **CES quasi-industry** + `F_OOD`; rent clears; Tobin-q invest w/ direct MP spread; `VW^H` in consumption | **`cre=xrcre·kdw(-1)`** (no fixed factor); 2 Q-ratios; `PKDWE`; housing wealth in consumption | **frozen trend** (`dln_y_star_dw=eps_y_dw`, `yhat_dw_gap=yhat_nm`); construction in a *disconnected* `dln_ih` PAC |
| **Est. vs calib.** | estimated (AUSPAC re-estimates on AU) | single-equation **ML** from 1980; some γ imposed; CES σ estimated ≈0.5 | **almost entirely estimated** (CES + efficiencies jointly per industry; I-O + AIDS matrices) | non-mining behavioural estimated; mining mixed; non-market + dwellings not estimated |
| **Data basis** | FR | ABS NA from 1980, I-O shares, NAIRU, Kalman productivity | ABS 5206/5204/5625/6203/5209, established-house-price spliced REIA/HIA | chain-volume FY22-23 GVA shares; I-O VA bridge (5209 2021-22); CES on 6291/Labour Account |

**Verified source anchors** (fidelity critic, all CONFIRMED): PEER-B "3 + 1" `peerb.txt:347,359,857-859`; PEER-B fixed factors
`peerb.txt:911-913`, CES eq A2.1 `:3690-3727`; `F_OOD` grows with working-age population `peerb.txt:2477-2480`; CES σ≈0.5
`:991-995`; Classical-vs-Keynesian `:1419-1432`, mining contemporaneous / ag 2-qtr `:2211-2213`; dwellings no-labour/no-tax,
rent clears `:1356-1357,860-864`; housing-investment Tobin-q w/ cash-minus-10y spread `:1358-1359,1367,1384-1391`; `VW^H` in
consumption `:695-710`; ML-over-Bayesian `:589-596`. PEER-A Production of Rent `peera_equations.txt:1829-1831`; `gdwt=xrgdwt·cre`
`:3665`; two Q-ratios `:1768-1778`; PIM `:1826`; `PKDWE` `:1696-1719`; `RTCRE` wedge `peera_database.txt:4109-4113`; `idw`
block `:1784-1806`; 11-industry `gdpp` identity `peera_equations.txt:1391`; B4 `sfsup` ÷-share renorm `:1651-1666`; no fixed
factor (confirmed by absence); GHUC = pubadm+edu+health = AUSPAC's non-market bucket `peera_database.txt:643-646`.

**Minor corrections / nuances from the critics** (fold into the paper write-up):
- PEER-A consumer-services mnemonic is **`SC`** in all variables (the A8 block header prose says "CS"; use `SC`).
- PEER-A GVA decomposition is precisely **11 producing + 1 dwellings quasi-industry + `gits` tax wedge + `dispad` discrepancy**
  (not "12–13").
- The **FR-BDF page anchors** used in the synthesis (housing-services excluded from CES `wp736:2889`; consumption omits
  housing wealth `wp736:4410`; `delta_H=1.8%/yr`; house-price AR(2) Eq 69) were **outside the peer AU models sources** the fidelity
  agent checked — **verify them against `references/wp736.pdf` before relying on them in the paper.**
- PEER-B also embeds a **3×3 inter-industry intermediate Leontief** matrix (Stage 2 of Fig 1, `peerb.txt:988-1004`) — a structural
  feature AUSPAC is *not* adopting, but note it.
- The **primary economic role** PEER-B assigns its fixed factors is to put an **upward slope on the commodity export-supply
  curves** (`peerb.txt:1030-1037`). Rejecting fixed factors for AUSPAC agriculture means giving up that upward slope — accept
  near-horizontal price-taker export supply (which is what mining already does).
- PEER-A's housing **user cost blends a long + 90-day rate** `a6dw·rigl+(1-a6dw)·ri90` minus expected inflation, + depreciation
  + risk (`peera_equations.txt:1770-1772`) — richer than a single 10y bond; it is the PEER-A analogue of the mortgage-rate channel
  AUSPAC cares about.

---

## 2. Ownership of dwellings — peer AU models, and why AUSPAC takes the PEER-A route

**PEER-B** (`peerb.txt:1351-1410, 2477-2480, 3690-3727`): housing-services VA is a **CES in dwelling capital `K_OOD` and a fixed
factor `F_OOD` = housing land**, labour term dropped, no corporate tax. Balanced growth is automatic because `F_OOD` grows with
the working-age population and its efficiency `λ_OOD` with labour efficiency. Quantity is supply-determined short-run; the
**rental price (user cost of housing) adjusts to clear**. Investment is a Tobin-q ECM in the gap between the actual return
`AR_OOD = (P^V·V_OOD − r^F·F_OOD)/(P^I·K_OOD(-1))` and a cost of capital `CC_OOD` = real-10y + depreciation + risk, **plus a
direct `−β₃·Δ₄(i − i^10)` cash-minus-bond monetary term** (MP has a *more direct* line into housing than into business
investment). Housing wealth `VW^H` enters Ando-Modigliani consumption as its own term.

**PEER-A** (`peera_equations.txt:1764-1831, 1696-1719, 1837-1854`): **no fixed factor, no land quantity**. C4E **Production of
Rent: `cre = xrcre·kdw(-1)`** — rental-services output is a fixed yield ratio on **lagged dwelling capital**. Dwelling GVA
`gdwt = xrgdwt·cre` with rates/tax wedge `RTCRE`. Capital by PIM `kdw = kdw(-1)(1-rkddw)+idw` (C4D). Two Q-ratios: **investment**
`qdwi` (C4A, vacancy-adjusted `(1-kvacd)`, land-detrended, over a blended-rate user cost) drives `idw` (C4C: Tobin-Q +
flexible-accelerator + affordability + demographics), and **wealth** `qdw` (C4B, capitalises rent) feeds household net worth.
Established house price `PKDWE` (C1b) is a separate ECM to a Hotelling land anchor and `pkdwe·kdw` enters wealth `VMZ` →
consumption (with both a wealth term and a `pkdwe/pcre` relative-price term).

**Decision: take the PEER-A route.** Reasons (feasibility critic concurs — the PEER-B `F_OOD` route is **BLOCKED**):
- PEER-A's design is **purely backward / gap-form and BK-safe** — no FOC, no forward sum, no land quantity.
- AU data **does not identify** a housing-land fixed factor or a finer CES σ (the project already rejected fixed-factor levers
  L1/L2/L3; the `sigma_nm` gate issues). An PEER-B `F_OOD` CES would be **calibrated** (violating the no-calibration rule) and
  would add a state that **risks BK**.
- It is a **near-line-for-line clone of the already-Dynare-verified mining block** (`dln_ib_m → dln_k_m → ln_QN_m` via
  `kappa_qk_m`). PEER-B contributes only the **discipline** (the user-cost/Tobin-q intuition, already present as `b_ph_ih·ph_gap`;
  and the optional housing-wealth term), not its industry technology.

---

## 3. Proposed AUSPAC ownership-of-dwellings block (Milestone A)

All equations are in AUSPAC's **stationary-gap idiom**, a strict mirror of the mining block, and stay **entirely out of the
PAC VAR / belief h-vectors** (like `q_m_gap`, `ln_QN_m`). New I(1) level objects (`ln_K_dw`, `ln_QN_dw`, `p_Qdw_level`) live
**only in backward identities** — never in a `pv_*(+1)` forward sum or a `pac_expectation_*` belief. Anchor by **variable name**
(line numbers drift; the fresh grep below is as-of 2026-06-04).

> **★ D1 DATA + PARAMETERS DONE (2026-06-04).** All six block parameters estimated from in-repo ABS data (+ one HFCE
> download), reproducibly, via [`data/build_dwelling_data.py`](data/build_dwelling_data.py) →
> `data/dwelling_data_quarterly.csv` and [`data/pac_blocks/estimate_dwelling_supply.py`](data/pac_blocks/estimate_dwelling_supply.py)
> → `results_dwelling_supply.txt`. **Write-back values (OLS verbatim, no-calibration rule):**
> `delta_h=0.00718` (qtrly dwelling depreciation; 5204 PIM 2.84%/yr, vs FR-BDF 1.8%/yr bound) ·
> **`kappa_qh=0.95`** (ownership-of-dwellings VA growth elasticity to the dwelling capital stock, annual t=6.7, R²=0.58;
> levels t=16 — **≈1, which directly validates PEER-A's `cre=xrcre·kdw(-1)`**) · `h_dw=1` (capital→rent lag; PEER-A `kdw(-1)`) ·
> `rho_pdw=0.758` (rent-deflator AR(1) [D], HFCE "Rent and other dwelling services" CP/CVM `A2302223F/A2303254R`; rents run
> 3.3%/yr) · `rho_dw=0.945`, `psi_dw=0.0119` (utilisation gap [C], D1b — `psi_dw` t=1.8 borderline, written back verbatim).
> **Key empirical finding:** the dwelling-services utilisation gap has std **0.61%** — *near-acyclical* — so the current
> `yhat_dw_gap=yhat_nm` placeholder (which clones the multi-% non-mining gap) badly over-states dwelling cyclicality;
> replacing it de-cyclicalises ~9.3% of GVA. Data: `Q_dw` ABS 5206 GVA `A2529206X`; `I_dw`=`au_gfcf_dwelling` `A2304098T`;
> `K_dw` ABS 5204 dwellings net capital stock CVM. **Next: D1 model wiring (report-only), then GATE D1 bit-identical check.**

**[A] Dwelling capital accumulator** — the missing link: residential **construction** (the existing `dln_ih` PAC) now feeds the
dwelling **stock**. Growth-of-growth PIM, mirrors mining `dln_k_m`:
```
dln_k_dw = (1 - delta_h)*dln_k_dw(-1) + delta_h*dln_ih ;
ln_K_dw  = ln_K_dw(-1) + dln_k_dw ;        // reporting-only I(1), like ln_K_m
```
`delta_h` = quarterly housing depreciation, **backed out of the ABS 5204/5206 dwelling-capital-vs-investment PIM** (the PEER-A
`rkddw` method) — NOT FR-BDF's 1.8%/yr (use that only as a sanity bound or if the PIM inversion fails).

**[B] Production of Rent / dwelling-services capacity ratchet** — supply-driven, **no PAC, no FOC, no hysteresis**; replaces
`dln_y_star_dw = eps_y_dw`:
```
dln_y_star_dw = kappa_qh*(dln_k_dw(-h_dw) + dln_tfp) ;
ln_QN_dw = ln_QN_dw(-1) + dln_y_star_dw ;   // UNCHANGED, already exists
```
`kappa_qh` = dwelling-services elasticity to lagged dwelling capital (PEER-A's `xrcre`≈1 ⇒ natural prior `kappa_qh≈1`, but
**estimate by OLS and write back verbatim** even if <1 or insignificant; fall back to `kappa_qh=1` only if R²<0.1, documented as
a calibration). **`h_dw` design note (mine, from PEER-A `cre=xrcre·kdw(-1)`):** for dwellings the services flow off the stock is
near-immediate (rent accrues as soon as a dwelling exists), unlike mining's time-to-build — so prefer **`h_dw`=0 or 1**, not
mining's `h_m=4`. Estimate/grid `h_dw`.

**[B-opt] PEER-B balanced-growth variant** — the one safe PEER-B-flavoured import (SS-invariant: `dln_pop_bar` SS=0):
```
dln_y_star_dw = kappa_qh*dln_k_dw(-h_dw) + (1 - kappa_qh)*dln_pop_bar ;
```
pins the dwelling-services trend to working-age population (PEER-B's `F_OOD` ~ WAP). `dln_pop_bar` is already a state; no new
forward variable. Prefer over the `+dln_tfp` form only if AU dwelling-services trend tracks WAP better.

**[C] Dwelling-services utilisation gap** — replaces the placeholder `yhat_dw_gap = yhat_nm`; own AR(1), mirrors `q_m_gap`:
```
yhat_dw_gap = rho_dw*yhat_dw_gap(-1) + psi_dw*ph_gap(-1) + eps_q_dw ;
ln_Q_dw = ln_QN_dw + yhat_dw_gap ;          // reporting, like ln_Q_m
```
Housing services are near-acyclical and supply-determined, so keep `psi_dw` small/insignificant-friendly (write back verbatim;
`psi_dw≈0` ⇒ services ≈ capacity, the PEER-A case). `ph_gap` is already a stationary state — reused, not duplicated.

**[D] Rent / dwelling-services VA deflator** — two-step ECM, mirrors `pi_Q_m`:
```
pi_Q_dw = rho_pdw*pi_Q_dw(-1) + alpha_pdw*pi_c_rents + (1 - rho_pdw - alpha_pdw)*pibar_au ;
p_Qdw_level = p_Qdw_level(-1) + pi_Q_dw ;    // reporting-only, like p_Qm_level
```
`pi_c_rents` = ABS CPI Rents component (the AU analogue of PEER-A's `pcre`). Stationary inflation-rate equation — no I(1) RHS in
any forward sum.

**[E] Housing-wealth channel into consumption — OPTIONAL, SHIP OFF BY DEFAULT (`b_hw=0`).** Gap-difference form only (a
*transitory* wealth-gain term that reverts), appended to the consumption ECM:
```
... + b_hw*(ph_gap - ph_gap(-1)) ;
```
This adds the AU housing-wealth → consumption leg that FR-BDF lacks (`wp736:4410`, *to verify*). **Critic warning:** `ph_gap`
has a 0.98 near-unit root and already feeds back on `yhat_au`; `[E]` closes a new `ph_gap→consumption→yhat_au→dln_ph→ph_gap`
loop that could push an eigenvalue toward unity. Therefore: build A–D first, Dynare-verify, **then** turn `[E]` on in isolation
and re-run `check_bk.m` + the Q200 IRF. If `max|eig|` moves, keep `b_hw=0` and document (matches current FR-BDF behaviour).

**Reconciliation is preserved by construction:** `ln_QN_recon` and `dln_y_star` keep the **same fixed weight `w_qn_dw=0.0928`**;
the block only changes the *contents* of `dln_y_star_dw`/`yhat_dw_gap` (already downstream-weighted), so `ln_QN_recon ≡ ln_QN`
holds (~1e-13). **No renormalisation anywhere** (never ÷`w_qn_dw`).

**Double-count guard:** `dln_ih` is already a *demand* component in `yhat_dom` and import demand; the new accumulator `[A]`
consumes it on the **supply** side only (stock→services→`ln_QN_dw`), exactly mirroring mining (`dln_ib_m` feeds both). **Do NOT
also add a dwelling-services rent DEMAND term to `yhat_dom`** — that recreates the P3.7 #1 commodity-boom double-count. Dwelling
VA reaches GDP only via `w_qn_dw·ln_QN_dw + w_qn_dw·yhat_dw_gap`.

**Declarations to add** (mirror every place `ln_K_m`/`p_Qm_level`/`q_m_gap` appears): vars `dln_k_dw, ln_K_dw, pi_Q_dw,
p_Qdw_level, ln_Q_dw` (+ keep `dln_y_star_dw`, `yhat_dw_gap`); shock `eps_q_dw` (retire/repurpose `eps_y_dw`); params `delta_h,
kappa_qh, h_dw, rho_dw, psi_dw, rho_pdw, alpha_pdw` (+ optional `b_hw`); `steady_state=0` entries beside the mining analogues;
add reporting vars to the `stoch_simul` list.

**Effort: MEDIUM (~1–1.5 focused sessions of wiring + estimation).** Structural wiring is low (clone of a verified block);
estimation is the real work (4–5 single-equation OLS in `data/pac_blocks/` style: `delta_h` PIM inversion, `kappa_qh`/`h_dw`,
`rho_dw`/`psi_dw`, `rho_pdw`/`alpha_pdw`, optional `b_hw`). Expect several thin-block params insignificant — acceptable; the
block degrades gracefully toward the current trend, now anchored to the dwelling stock instead of a free shock.

---

## 4. Phased roadmap (the "bigger workflow")

Sequenced by ascending risk, mirroring the mining-split discipline. Each phase re-gates before the next.

> **★ LIVE BASELINE (D0 verified 2026-06-04 on `main`, `validate_wave1` + `verify_pac_chi_pv`).** BK `n_exp=5`,
> **`max|eig|=1.08726`** (the live post-FR-BDF-pricing-port value; the older docs' 1.08707 predates that merge — use **1.08726**
> as the named-scalar reference for every gate below). `lambda_hyst=0`. **100bp `eps_i` baseline IRF that D1 must reproduce
> bit-identically:** `ln_Q` trough **−0.11484% @Q10** (Q200 +0.00118); `yhat_au` −0.07905 @Q10 (Q200 +0.00001); `ln_N` −0.16243
> @Q12 (Q200 +0.00001); `ln_IH` −0.20124 @Q10; `ln_IB` −0.46025 @Q14; `pi_au` −0.02422 @Q8; `pi_w` −0.03710 @Q8; `s_gap`
> −0.98965 @Q8; all Q200 ≈0. **PAC PV-operator self-consistency:** all 5 blocks op-vs-geomsum ~1e-15…1e-18, χ·max|eig|<1
> (va_price 0.1725 / consumption 0.0094 / employment 0.3406 / housing_inv 0.3085 / business_inv 0.5542 binding); employment
> χ=0.368 reproduced (old 0.21 bug gone). **Both inherited bugs CONFIRMED CLOSED.**

| Phase | Does | Gate | Effort | Depends |
|---|---|---|---|---|
| **D0** Prerequisite ✅ **DONE 2026-06-04** | Verified the two inherited single-sector bugs are CLOSED on current `main` (not re-fixed — they were already resolved): "hysteresis backwards at Q200" → Q200 levels all ≈0, `lambda_hyst=0`; "h_pac not self-consistent after SA fix" → all 5 PAC blocks machine-precision PV-operator, employment χ=0.368 reproduced. | `check_bk` `n_exp==5`/`max|eig|==1.08726`; PAC PV-operator op-vs-geomsum ~1e-15 + χ·max\|eig\|<1 all blocks; Q200 levels ≈0. **ALL PASS.** | — (done) | main |
| **D1** Dwelling supply block, **report-only** ✅ **DONE 2026-06-04** | Wired `[A]` `dln_k_dw`/`ln_K_dw`, `[B]`-report `dln_y_star_dw_rep`, `[D]` `pi_Q_dw`/`p_Qdw_level`, `ln_Q_dw` into `au_pac.mod` as recursive leaves (read `dln_ih`/`dln_tfp`/`ln_QN_dw`/`yhat_dw_gap`, feed nothing); `dln_y_star_dw=eps_y_dw` and `yhat_dw_gap=yhat_nm` UNCHANGED. +6 endo / +1 shock (`eps_pdw`) / +3 params (`delta_h`,`kappa_qh`,`rho_pdw`). | **PASS** — BK `n_exp=5`/`max|eig|=1.08726`; 100bp `eps_i` IRF **bit-identical** to the D0 baseline (every reported value: `ln_Q` −0.11484 @Q10, `ln_N` −0.16243 @Q12, `pi_au` −0.02422, Q200≈0). | — (done) | D0 |
| **D1b** Activate the **potential ratchet** ✅ **DONE 2026-06-04 (part 1 only)** | Wired `dln_y_star_dw = dln_y_star_dw_rep` — `dln_ih→dln_k_dw→dwelling potential` is now a live channel. **The gap activation (part 2) was REVERTED:** the first attempt set `yhat_dw_gap` to the independent `[C]` AR(1), which made `yhat_dw_gap` a free component of `yhat_au` → changed `yhat_au`'s law of motion → **broke the frozen h_pac (R1)**: Q200 `ln_Q` +0.075% (non-neutral) + `ln_IB` exploded to +0.6%, *while BK still passed*. The **Q200 gate caught it.** Reverted `yhat_dw_gap=yhat_nm` (belief-consistent); `rho_dw`/`psi_dw` kept as documented-but-unused params; `eps_q_dw` removed. | **PASS** — BK `n_exp=5`/`max|eig|=1.08726`; **every gap-driven var bit-identical to D0** (`yhat_au`/`ln_N`/`ln_IB`/`pi_au`); **`ln_Q` is the only mover**: trough −0.11484→**−0.11557 @Q10** (0.6% deeper, the dwelling capacity channel) and **Q200 +0.00019 ≈ 0** (neutral). | — (done) | D1 |
| **D1c** Activate the **gap** (DEFERRED → folded into P4) | Make `yhat_dw_gap` the estimated near-acyclical AR(1) AND keep `yhat_au` belief-consistent — requires the **belief-VAR regen** (4-state combination-alias + regenerate the 8 `h_pac` families), the same mining-P3.6-style work. **Now scoped together with Option D (non-market gap) + the G-routing/fiscal-multiplier fix in [`NEXT_PROJECT_belief_regen_phase.md`](NEXT_PROJECT_belief_regen_phase.md)** — one atomic regen commit. `rho_dw=0.945`/`psi_dw=0.0119` already parked in the `.mod`. ⚠ Critic-flagged BK hazard: the `ph_gap`(0.98)→`yhat_dw_gap`(0.945) chain into `pv_yh` — activate the dwelling gap alone first; fallback `psi_dw=0`. | Round-trip oracle (1e-16) + Q200 neutral + `n_exp=5` + fiscal-multiplier band (P4 gate). | ~7-9 days (consolidated P4) | D1b + P4.0b estimator |
| **D1c** Wealth channel `[E]` (optional) | Turn `b_hw` on in isolation; estimate. | `check_bk` + Q200 specifically with `[E]` on; if `max|eig|` moves toward unity, set `b_hw=0` and document. | 0.5 | D1b |
| **D2** Dwelling **demand** activation (optional, additive) | Route dwelling-specific final demand to the branch via **additive** narrowing off `yhat_dom` (the `−w_ib·w_ib_m·dln_ib_m` pattern), subtracting the same from `yhat_nm`. Optional PEER-B direct-MP spread as a *stationary gap* only. | BK intact (assert **no ÷-share token**); Q200 neutral; `var(sd_gap)` in ABS discrepancy band (double-count guard); recon ~1e-13. **Stop-rule:** if aggregate monetary IRF moves >5%, revert to report-only. | 2–3 | D1b |
| **A1** Agriculture — 2nd commodity price-taker | Clone the mining template: capacity ratchet, world-price/rainfall AR(1) utilisation gap, full-pass-through deflator, no FOC/PAC/hysteresis. Carve `w_qn_ag` (~2–3%) **additively** out of `w_qn_nm` → five-way partition. Route ag demand to exports like mining (`dln_x_res`), additively. | BK `n_exp=5` (a 2nd thin AR(1) adds no jumper); 10% ag-price/rainfall shock ratchets `ln_QN_ag` (no revert) while 100bp `eps_i` leaves `ln_QN_ag≈0`; recon ~1e-13 with re-derived five-way weights; `var(sd_gap)` bounded. `rho_qag` estimable; `psi_qag` likely insignificant → write back verbatim or set 0 (clean price-taker fallback); never calibrate a fixed factor. | 2–3 | D1b (or D2) |
| **X1** DECISION GATE | Go/no-go on full ANZSIC I-O disaggregation. **Default: STAY COARSE.** Proceed to a 6th industry ONLY IF (a) a named-scalar IRF gap between five-way and four-way exceeds the estimation s.e. at the peak, AND (b) a candidate has an AU-identifiable price-taker handle, AND (c) the supply-use bridge can be built additively with no ÷-share renorm. | Decision recorded with identification evidence; either branch preserves BK + recon. | 1–2 | A1 |
| **P1** Regen / paper / memory | `regen_all_artifacts`; paper sections (dwellings quasi-industry; agriculture as 2nd price-taker; the X1 decision); update memory (`project_industry_split` → five-way; add a dwellings note). | All `pac.print` succeed (χ·max\|eig\|<1, unchanged — no new PAC clones); BK `n_exp=5`; paper IRFs match live `.mod`; recon ~1e-13. | 1–2 | X1 |

**Milestones:** **A** = Dwellings quasi-industry (D0–D2, 6–9 sessions); **B** = Agriculture clone (A1, 2–3); **C** =
Decision + paper (X1, P1, 2–4). **Total ~10–16 sessions.** Milestone A + the non-market-public fix (option D below) together
convert ~28% of GVA from placeholders into real branches — the biggest honesty gain available — at low BK risk because
dwellings/agriculture are **reduced-form supply/AR blocks, not new PAC clones** (the PAC machinery is untouched throughout).

**What to do first:** Phase **D0** — close the inherited bugs on the current base. Then assemble the dwellings data and write the
**one** report-only change (`[B]` Production-of-Rent identity) so GATE D1 can prove bit-identical IRFs before any gap content is
activated.

---

## 5. Extension menu (ranked) — beyond dwellings

| Option | What | Mechanism | Effort | Value | Verdict |
|---|---|---|---|---|---|
| **B. Dwellings → quasi-industry** | §3 above | PEER-A Production-of-Rent capacity ratchet, additive, reuse `dln_ih`/`ph_gap` | MED (2–4) | MOD-HIGH (fixes worst placeholder over 9.3% GVA) | **DO NOW (next)** |
| **D. Non-market-public real behaviour** | Replace `yhat_nmk_gap=yhat_nm` (18.5% GVA!) with a near-acyclical fiscal/G-driven gap; route G to non-market (bridge weight `w_nm_g=0.886` already derived) | Additive thin block, no PAC, no CES | MED (2–3) | MODERATE (largest placeholder by weight; fixes the fiscal-shock IRF) | **NEXT** (right after B) |
| **A. Agriculture (2nd price-taker)** | PEER-B-style Classical commodity; clone mining | Thin supply block, additive export routing | LOW-MED (2–3) | LOW-MOD (~2% GVA; richer ToT decomposition) | **LATER** (only if a commodity/ToT split needs it) |
| **C. Full ANZSIC I-O + AIDS demand system** | PEER-A `EGi`/`EMi` weighted demand + AIDS shares + per-industry CES | The simultaneous I-O/AIDS machinery | VERY HIGH (10+) | LOW marginal (a different model) | **REJECT** (the `sfsup` ÷-share renorm is the BK-blowup the P3.6 lesson forbids; levels user-cost/PST break stationary-gap PAC; AU can't identify finer CES) |
| **E. Construction split** (investigated 2026-06-04, `wf_6ac05c82`) | Carve construction (E) out of non-mining-market | (A) mining-thin REJECT (construction is demand-determined, must revert — a ratchet inverts the sign); (B) per-industry CES+PAC REJECT (AU-unidentifiable, calibrated); (C) report-only decomposition only | report-only LOW / real-gap HIGH | LOW marginal | **DO NOT SPLIT** (see note) |

**Recommended sequence:** **B → D → A → (X1: stay coarse, reject C/E).** B and D are the same proven additive-narrowing +
thin-block pattern, need almost no new data, and are BK-safe. Adopt the peer AU models **partition map**, never the simultaneous
I-O/AIDS demand allocation.

> **★ CONSTRUCTION SPLIT — investigated, verdict DO NOT SPLIT (2026-06-04, `wf_6ac05c82`; both critics confirm).** Construction
> (ANZSIC E) is the most cyclical major industry (**7.46% of GVA / 12.3% of non-mining-market; HP-gap std 4.40% = 3.3× aggregate,
> β=+2.30**, `data/build_construction_data.py`), BUT its cyclicality is an **INVESTMENT-FLOW phenomenon, not value-added** — and the
> cyclical content is already in the model: **~50% residential = the `dln_ih` flow** (+ the `dln_ih→dln_k_dw` dwellings ratchet),
> ~27% engineering = partly the mining-capex `dln_ib_m` leg (rest = demand-determined infra), only ~23% (commercial building)
> genuinely unmodelled. **Three reasons not to:** (1) a construction VA gap re-routes demand the model already transmits and would
> force VA to carry β>2 amplitude that belongs in the investment flows; (2) **PEER-B (which AUSPAC follows) lumps construction in
> non-commodities** — it's PEER-A that splits it, via the `sfsup` ÷-share renorm = the forbidden P3.6 6th-root trap; (3) a real gap
> triggers the full P4 belief-regen tax (D1b silent-`h_pac`/Q200 corruption) **plus an untested BK hazard** (a pro-cyclical β>2
> *amplifying* gap feeding `pv_yh`, the opposite stability direction from the acyclical gaps shown safe, with ~0.087 eig headroom).
> **Per-industry factor demands** (employment+investment+VA-price PACs) are FR-BDF-derivable (N copies of the CES-FOC stack, as in
> peer AU models) but **NOT AU-identifiable** (no sector VA deflator, flat Phillips, finer CES unidentifiable; the existing non-mining
> inv PAC already rejects estimation, R²=0.18, runs on wp1044 calibration) — so they'd be calibrated, violating the no-calibration
> rule. **Dwellings link already sufficient** via `dln_ih→dln_k_dw` (residential = 50% of construction = `dln_ih`). **If construction
> detail is ever wanted:** a report-only decomposition (recursive leaf, mirror `dln_x_res`/`dln_x_nonres`, feeds nothing into
> `yhat_au`, ~1 day, zero BK/regen cost) + the X1 offline gate (regress construction-VA gap on `yhat_nm`; β≈1 ⇒ stop). Expect to STOP.

---

## 6. Risk register (carry-forward + new)

| Risk | Severity | Mitigation |
|---|---|---|
| **Additive vs ÷-share renormalisation** | Blocking | Dwellings/ag enter ONLY via fixed-weight identities (`w_qn_dw`, `w_qn_ag` constants); D2/A1 demand routing uses the `−w_ib·w_ib_m·dln_ib_m` additive pattern. Gate asserts **no division-by-share token**. (`project_additive_vs_renorm_narrowing`.) |
| **I(1) level in a forward sum / PAC VAR** | Blocking | `ln_K_dw`, `ln_QN_dw`, `p_Qdw_level`, `ln_K_ag`, house-price/commodity levels live **only in backward identities**; user-cost/MP enters as stationary gaps (`ph_gap`, `i_gap`, a stationary cash-minus-10y spread). FR-BDF's own house price is a constrained AR(2), not a stock model — keep that discipline. |
| **PAC h-vector self-consistency** | Blocking but LOW exposure | Dwellings/ag are backward supply/AR blocks with **no new PAC clone and no belief-VAR change** (like `q_m_gap`) ⇒ frozen h-vectors and `n_exp=5` untouched. Risk re-enters only if a dwelling pulse is wired into `pv_yh`/`pac_ih` beliefs — it must not be. No `pac_model`/`var_model`/`estimation` block exists in `au_pac.mod` ⇒ **no regen triggered**. |
| **`n_exp`≠5 / unmatched jumper** | Blocking | Every proposed equation is purely backward (lags/contemporaneous stationary gaps); fresh grep confirms exactly 5 `(+1)` leads today. Assert `n_exp==5` at every gate. |
| **AU identification** (flat Phillips, single boom) | Major | `delta_h` from ABS PIM (data); write back OLS verbatim for `kappa_qh`/`psi_dw`/`psi_qag` even if insignificant; calibrate only where Dynare/identification fails, documented. **Never** introduce an PEER-B `F_OOD` fixed factor (calibrated + BK risk). The X1 gate exists to STOP before over-disaggregating. |
| **Double-count / GVA closure** | Blocking | Each branch reaches GDP additively and exactly once; dwelling VA via supply side only (no rent demand term in `yhat_dom`); `var(sd_gap)` in ABS band + `ln_QN_recon==ln_QN` ~1e-13 + five-way weights sum to 1.0. |
| **Wealth-channel `[E]` eigenvalue drift** | Major | `[E]` is the single term most likely to move `max|eig|` (closes a loop through the 0.98-persistent `ph_gap`). Ship OFF by default; turn on in isolation with a dedicated `check_bk`/Q200 re-run. |
| **Scope creep toward CGE** | Major | Default X1 = STAY COARSE; adopt partition map + rent identity, not the I-O/AIDS demand allocation. |

---

## 7. Data requirements (Milestone A)

- **ABS 5206.0** Ownership-of-dwellings GVA, chain-volume SA (already behind `w_qn_dw=0.0928`; PEER-A sources it as `GDWT`,
  `peera_database.txt:593-597`) — to refresh `w_qn_dw` and estimate `kappa_qh`.
- **ABS 5204.0** dwellings net capital stock — to back out `delta_h` by inverting the PIM against the stock (PEER-A `rkddw`
  method); Denton/Chow-Lin to quarterly if annual-only.
- **Residential dwelling investment volume** — already in the model as the `dln_ih` PAC target (ABS 5206 private dwelling
  GFCF); no new series, reuse `ih`.
- **ABS CPI Rents** sub-group SA (`pi_c_rents` for `[D]`; AU analogue of PEER-A `pcre`). Also usable: implicit 5206 dwelling
  deflator (nominal `GDWT` / chain-volume `GDWT`).
- **Established house price index** (ABS 6432 / RPPI) — only if `[E]` is scaled by an explicit `pkdwe·kdw` rather than the pure
  `ph_gap` difference; already implicitly behind `ph_gap`.
- **Working-age population** — already `dln_pop_bar` (for optional `[B-opt]`), no new data.
- Sanity bound: FR-BDF housing depreciation `delta_H=1.8%/yr` (*verify in `wp736.pdf`*).

---

## 8. Open items / to verify before the paper

1. **Verify the FR-BDF anchors** in `references/wp736.pdf`: housing-services capital excluded from the CES (`~2889`),
   consumption omits housing wealth (`~4410`), house-price AR(2) Eq 69, `delta_H=1.8%/yr` Eq 66 area. (Used in the synthesis but
   outside the peer AU models fidelity check.)
2. Decide `h_dw` (0/1 vs mining's 4) empirically — dwelling services flow off the stock with little time-to-build.
3. Decide whether to ship `[B]` (`+dln_tfp`) or `[B-opt]` (`+(1-kappa_qh)·dln_pop_bar`) based on which tracks AU
   dwelling-services trend better.
4. Whether to ship the wealth channel `[E]` at all (FR-BDF omits it; it's the AU-relevant addition but the BK-riskiest term).
5. Option **D** (non-market-public) deserves its own short spec when B lands — same additive thin-block pattern, larger weight.
