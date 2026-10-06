<!-- model-sha1: 83f4a59f8ce966a61bf98355cb849151986c2eca | repo-head: 98e6558 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-04 -->

# `w_iad_*` content-vs-share audit — v2 (post-review revision)

**Supersedes `IAD_AUDIT.md`** (the 2026-08-04 "audit of record") in full. Where this file and
`IAD_AUDIT.md` disagree, **this file governs**; `IAD_AUDIT.md` and `IAD_AUDIT_v1_SUPERSEDED.md` are
retained only so the review citations resolve. Three adversarial reviews returned **REVISE**
(`REVIEW_dimensions.md`, `REVIEW_econometrics.md`, `REVIEW_provenance-data.md`); §1 disposes of
**every** item in all three, plus five reviewer disagreements.

**Role:** DESIGNER (revision). **Constraints honoured:** no MATLAB/Dynare was run; `dynare/au_pac.mod`
was not edited; nothing was committed, branched, stashed or pushed. Every parameter value came from
`python3 dynare/aux/model_facts.py <name>` at model-sha1 `83f4a59f…` (`--check`: **FRESH**). Every
figure attributed to "this pass" is my own Python, run read-only against `data/model_data_quarterly.csv`,
`dynare/estimation_data.mat`, `dynare/estimation_meta.mat`, `data/io_tables_australia.xlsx` and the
committed `data/pac_blocks/results_*.txt`. Nothing was written outside this folder and the session
scratchpad.

**Register:** opens §1.-6 (first bullet). **Related rulings:** §5.44 (marginal-VA-content REJECTED),
§1.-4 (HYBRID root displacement — **hard gate** for anything in Tier 1), §1.-5 (`sd_gap`).
**Standing contrary ruling engaged:** AUDIT L7, `research/MODEL_HISTORY_AND_FINDINGS.md:478` (§2.6).

---

## 0. Verdicts

| defect | verdict | one line |
|---|---|---|
| **D1 content-vs-share** | **BUG — accounting, source-confirmed** | wp1044 (`references/FR-BDF-update.pdf`, read first-hand) builds a **level index** `D_MO = Σ_j μ_j D_j` (Eq 106) and log-differences it (Eq 109), so its effective coefficient on `Δln D_j` is the self-normalising share `μ_j D_j / Σ_k μ_k D_k`. `au_pac.mod:3316` applies the same `μ_j` **directly to growth rates**. `Σ_j μ_j Δln D_j ≠ Δln(Σ_j μ_j D_j)` unless all `μ_j` are equal; they span 0.106–0.337. Needs no appeal to `omega_pc`, to `w_m`, or to any exhaustiveness identity. |
| **D2 foreign provenance** | **BUG (verdict); fix DEFERRED** | The five values are wp1044 Eq (106) **verbatim**, minus the `IG` leg; **six prose lines in four files** say they were "scaled to AU" or derived from "AU I-O", and they were not. AU I-O contents are now fully derivable in-repo — **including the energy split**, which the prior draft wrongly said was impossible (§1 item 11) — but `μ_ih` still is not (institutional-sector GFCF columns only), there is no tracked artefact, and re-basing buys a further ~18% of the consumption correction while moving five more legs. **Defer.** |
| **D3 estimator mis-specification** | **BUG — of the *evidence*, not of the block** | Real, and worse than the brief said. But it contaminates **no compiled parameter's value** except through provenance, and its correct consequence is that **β and γ cannot be estimated on this data at all**. The `÷100` and the TWI sign flip survive and are D3's genuine contribution. Tier 2 (`gamma_m_ne → −0.55`) stays **WITHDRAWN**. |
| **D4 demeaned/raw mixing in `iad_data`** | **REAL construction defect — but NOT the root, and with a provably zero parameter footprint** | `iad_raw(t) − iad(t) = 0.489666 %/q` for **every** `t` (this pass: sd of the difference `2.7e-16`), so cumulated it is **exactly** a linear trend, exactly collinear with any `[1, t]`. Verified numerically: γ, β, `b0`, `b1` and every ADF verdict are **identical** with and without the correction in every trend-inclusive or HP specification; only `δ` moves, by exactly `β̂ × 0.489666`. `IAD_AUDIT.md` §3.3's "the root defect / the real identification failure" is **WRONG and withdrawn**. D4's real footprint is (a) one narrative number and (b) the **no-trend** specifications. |

### The one-paragraph headline

The status quo's **aggregate** import elasticity under a uniform demand shock is **1.001828** — within
0.18% of unit-elastic — because two errors cancel: the non-energy block over-responds at **1.051580**
against an imposed `beta_m_ne = 1.00` while the energy block under-responds at **0.056530** against an
imposed `beta_m_e = 1.00` (a **17.69×** under-response). **Composition** is wrong throughout. The
consumption leakage inside `w_m·dln_m` is **0.042481 pp of GDP per 1% of C**, i.e. **35.1%** of what
wp1044's own contents imply (0.121000); after the linearisation it is **0.099346**, i.e. **82.1%**. The
missing 17.9% is not a residual error — it is the **normaliser's** doing, is uniform across legs
(`w_m·w_m_ne/N = 0.8590` for every non-energy leg, `w_m·w_m_e/N_e = 0.5495` for every energy leg), and
is exactly the object `sd_gap` measures, so **delivery is bounded a priori**. The correction splits: the
**linearisation** (Tier 1a — wp1044's own construction, the model's own AU expenditure weights, **no new
data**) delivers that; re-basing the contents to AU (Tier 1b) is a separate, deferred move. **D1 is
fixable now; D2 is not.**

---

## 1. Review resolutions

Every item in all three reviews, disposed of. **ADOPT** = the reviewer is right and v2 changes;
**REBUT** = v2 declines, with the algebra; **ADOPT IN PART** = the objection is right, the remedy is not.
Numbering follows the main-session brief's blocking list (1–16), then covers the reviews' remaining items.

| # | source | item | disposition | where / why |
|---|---|---|---|---|
| **1** | R-1 (dim) | **The §5.3 IRF-cost mechanism is structurally false.** `dln_m` has no path into `ln_Q`/`yhat_au`; `−w_m·dln_m` appears only in `yhat_dom` (`:3456`) and the report-only `ln_Q_E`/`ln_Q_div` (`:3476`/`:3490`). The `+0.034 pp / ~9% shallower` claim has no mechanism | **ADOPT IN FULL — WITHDRAWN, not softened** | §6.2. **Re-traced independently this pass** `[stated]`: `ln_Q = w_qn_m*ln_Q_m + w_qn_nm*ln_QN_nm + yhat_nm_dem + w_qn_nmk*ln_Q_nmk + w_qn_dw*ln_Q_dw + iv_gap + w_qn_ag*ln_Q_ag` (`:2778`) — **no `dln_m` term**; `yhat_au = ln_Q − ln_QN` (`:2388`); `dln_Q_nm_dem` (`:3522`) has **no import leg**, as its own comment says at `:3510`. Complete reader set of `dln_m`: `ln_m_level` (`:3194`, nominal reporting), `yhat_dom` (`:3456`), `ln_Q_E` (`:3476`), `ln_Q_div` (`:3490`). `yhat_dom`'s **only** reader is `yhat_nm` (`:2398`). The "~9% shallower trough" sentence is deleted in terms; stop condition 4 is re-founded as a **belief-layer perturbation test**. |
| **2** | R-2 (dim) | **The normaliser choice `N` vs `w_m` is a substantive accounting decision and is undisclosed**; `N` is correct (`κ = μw/w_m` mis-closes GDP-E) but buys closure at a uniform per-leg level error; "74.8%" is measured against an overshooting T1b target | **ADOPT IN FULL** | §2.4, §2.5. Reproduced independently: `Σ_j w_j − w_m = 1.000000` **exactly**, so the expenditure identity closes iff the import elasticity is 1. Under the adopted vector every non-energy leg leaks a uniform **0.859034** and every energy leg **0.549479** of its content-implied value. **The "74.8%" headline is retired**, replaced by the frame-clean pair: consumption leakage is **35.1%** of the FR-content target now and **82.1%** after Tier 1a. The residual **is** the object `sd_gap` measures — stated up front in §6.2, not buried. |
| **3** | R-3 (dim) | **The energy `κ` vector is inconsistent with its own twin** (`N_iad_e = 0.0209289` applies `μ^e_ib` unrestated while the non-energy twin restates `μ_ib_nm`), destroying 21.0% of `I_B`'s energy import content; consistent value `0.0211200` | **ADOPT the finding; REBUT the remedy — resolved the other way** | §2.4. **This is the one place two reviewers directly contradict each other** (`REVIEW_dimensions` R-3 says 0.0211200; `REVIEW_provenance` §2.2 retracts its own 0.02112 in favour of 0.0209289). R-3 is **right that the two twins use different rules**. But the resolution is to change the **non-energy** side, not the energy side: the `.mod`'s own wording — `:3313` *"strip it from the generic `dln_ib` term and route the sole mining channel via `omega_m_imp`"* — and `documentation/_provenance/paper_redraft/4-8-trade.md:61` *"Mining capex is capital equipment with no energy-good import content"* `[stated]` say the generic coefficient **is** the non-mining content. France's `I_B` is essentially all non-mining, so wp1044's 0.276 / 0.007 are **non-mining** contents needing **no restatement**. **v2 adopts RULE-NM and WITHDRAWS `IAD_AUDIT.md` §A item 5:** `N_iad_ne` goes `0.2571400000 → 0.2543554000`; `N_iad_e` **stays 0.0209289000**; both recombined invariants close to 1 exactly (exact rationals). Diagnostic that the mixed vector was wrong: under it the `ib_nm` leg is a lone outlier at **0.9272** of its target while every other leg sits at 0.813–0.850; under RULE-NM all six sit at **0.821–0.859** — the uniform normaliser factor plus the energy mix, as they must. |
| **4** | R-4 (dim) | **The `.mod` blast radius is one site larger**: `:1711`, `:1720`, `:3517` assert *"net mining leakage into `iad` stays exactly `omega_m_imp`, unchanged"*, which the T1a edit falsifies | **ADOPT IN FULL** | §8.2 T1a-C. Counts re-verified this pass by `str.count`, **worktree and `HEAD`, all = 1**. Under RULE-NM the implied mining-capex import content goes **0.29245 → 0.14948** against `omega_m_imp = 0.174`, so T1a **improves** it; the comments must stop claiming exactness, not be reverted. Replacement text supplied. **Additional finding this pass:** `:1714` states `m_ib (=0.670678, …)` against a **compiled `m_ib = 0.660878871958`**, and `IAD_AUDIT.md` §1.5's `phi_mcapex_dom = 0.553980` is that stale literal carried forward — the **compiled** value is **0.5458859482373081**. Check-G class, same commit (T3-9). |
| **5** | E-1 (econ) | **§3.4's "this pass" γ column is contaminated by a one-quarter `s_gap` misalignment**; *"the production spec is INSIGNIFICANT on the current vintage"* is unsupported | **ADOPT IN FULL** | §4.3. **Independently replicated** from `data/model_data_quarterly.csv` + `estimation_data.mat`, with `s_gap` **contemporaneous** as `estimate_trade_imports_dl.m:141` codes it: Step 1 gives `s_gap = +54.082 (t +3.19)` ⇒ **γ_model = −0.5408**, `trend +0.9669 (t +42.21)`, `R² 0.933`, N = 132 — reproducing the committed artefact (`+54.82`, `t +3.26` ⇒ −0.5482) to **1.3%**. The audit's `−0.317 (t 1.81)` is reproduced by **no** alignment I tried (`s_gap` at lag 1 → −0.6506, lag 2 → −0.6084). **Cause unresolved; fact settled 3-to-1.** Replacement sentence adopted: *"HAC(NW8)-insignificant (t = +1.58 this pass, +1.62 `REVIEW_econometrics`), and non-standard regardless because the Step-1 residual is I(1)."* |
| **6** | E-2 (econ) | **§3.3's "D4 is THE root defect" is wrong** — `iad_raw − iad` is exactly a linear trend, so D4 is exactly collinear with `[1,t]`; and "correcting" D4 makes the β/δ collinearity **worse** | **ADOPT IN FULL** | §5. Verified numerically, not argued: `iad_raw − iad = 0.489666` with **sd 2.7e-16** across the window. γ (β=1, +trend) is **−0.5408 in all three bases** (as-coded / D4-corrected / model-basis); β-free-with-trend is **+1.8351** in all three; only `δ` moves (`+0.9669 → +0.4772 → +1.4669`). `R²(ln_d_iad ~ 1,t)` = **0.8718 as-coded → 0.9702 corrected** — §3.3 has the causation backwards. Recast exactly as the reviewer directs: (a) narrative defect (3.8%/yr → **1.91%/yr**, and **0.00%/q in the model basis**); (b) a real footprint confined to **no-trend** specs — this pass: β-free-no-trend `3.1591 → 1.5385`, γ `−0.1910 → −0.4472`. |
| **7** | E-3 (econ) | **The disclosed γ range `−0.15 … −1.68` mixes incommensurable estimators**; attenuation-corrected AU reads are `−1.1 … −4.4`, so `−0.40` is an order of magnitude below the bottom | **ADOPT IN PART — direction adopted, the interval rejected as false precision** | §4.4. The mechanism is right and I reproduce it: `ρ(s_gap) = 0.7846` (half-life 2.4q) against an EC half-life ~14q at `b0 = 0.048` gives attenuation **0.1488 (6.7×)**, so the levels read `−0.5408` implies ≈ **−3.6** unattenuated. But the reviewer's interval does **not** replicate: my unattenuated `a₃/b₀` reads are **−2.430** (ADL levels+trend), **−6.611** (ADL levels no trend — on a `b₀` with `t = −0.84`, a meaningless denominator), **−0.601** (model basis, HP), **−2.493** (spec (e), β=1), **−0.655** (one-step HP). **Ruling: disclose the direction, never an interval.** `−0.15 … −1.68` and `−1.1 … −4.4` are **both** struck. T0-c keeps `−0.40` as a **stability-motivated conservative floor**: sign robustly negative, magnitude not pinned, every unattenuated read larger in magnitude than 0.40. |
| **8** | E-4 (econ) | **§4.5 must add specification (e) — MODEL BASIS**; it returns `b₀ = 0.1088 (t +3.50)`, 2.3× the compiled `b0_m_ne = 0.0480` | **ADOPT IN FULL** | §7.3. Independently reproduced: all five legs demeaned by their own sample means (after restoring `meta.demean_values`), cumulated; `ln_m` HP1600-detrended; no deterministic trend; β = 1 ⇒ **`b₀ = 0.1100 (t −3.48)`, `b₁ = 0.0812`** — **2.29×** the compiled 0.0480. β free ⇒ `β̂ = +0.1350`, `b₀ = 0.2884`. Spec (e) is added and is the **only** specification in the design whose coefficients live in the `.mod`'s own basis. |
| **9** | E-5 (econ) | **NEW DEFECT: `au_pac.mod:1838`'s cited `t = −2.01` is a Banerjee/Boswijk ECM statistic compared to the wrong critical value**; it fails to reject no cointegration | **ADOPT IN FULL** | §4.5, §8.1 T0-f. Replicated: Step 2 gives `z(-1) = −0.0461, t = −1.98`, `b1 = 0.0773`, `R² 0.040`, N = 131, against an ECM-form 5% cv near **−3.5 … −3.8**. `b0_m_ne` is **calibrated-by-OLS**; the comment over-claims. Leg-E class; Tier-0 block **T0-f** supplied, count = 1. |
| **10** | E-6 (econ) | **Downgrade the `corr(s_gap_proxy, dln_pcom)` sign record — it must not become an assert**; replace with a naming discipline | **ADOPT IN FULL** | §7.4. A guard whose value flips under an alignment error is not a guard. The `s_gap_model = -D.s_gap_proxy;` discipline is adopted verbatim for all four affected estimators, with every RER coefficient printed `/100` labelled `[model convention, dimensionless]`. The correlation is **printed as context only**. |
| **11** | P1 (prov) | **T0-d's new comment asserts a falsehood**: the workbook *can* separate energy from total imports — `P6` is indexed **by product**, so IOIG 601/701/1701 identify energy. Same for `au_pac.mod:1842` | **ADOPT IN FULL — and independently verified** | §8.1 T0-d, T0-e. Verified myself from `data/io_tables_australia.xlsx` this pass `[stated, computed]`: `P6` is **row 127 of Table 2**, indexed by product column; total over the 115 products = **589,795**; products 601/701/1701 sit at product indices 7/8/36 and carry **65,914 = 11.18%**. **The clause is deleted** and replaced with the true statement; `au_pac.mod:1842`'s *"no AU split"* is false for the same reason and gets its own Tier-0 block (**T0-e**, count = 1). Landing a new false claim inside a comment-only tier is exactly the failure that tier exists to prevent. **This also answers designer open question 3 and repairs R-8.** |
| **12** | P2 (prov) | **The false-provenance prose sweep is under-counted 3×** — six lines across four files, two claiming "**AU I-O**", one a **paper section** | **ADOPT IN FULL — with one correction against the audit's companion claim** | §6.4 T3-5. All six re-verified by `grep -rn` and line-read `[stated]`: `documentation/_provenance/paper_redraft/4-8-trade.md:76, :78, :79, :80`; `documentation/_provenance/model_spec/10-trade.md:175` (plus a stale pointer to `au_pac.mod:1439-1443`, actual `:1822-1826`); `documentation/paper_sections/10-trade.md:204` (in the RDP, so Phase 4 inherits it); `research/MODEL_HISTORY_AND_FINDINGS.md:478`. **Correction:** only **one** site claims mining capex has a *"higher import content"* — `documentation/paper_sections/10-trade.md:150`. `model_spec/10-trade.md:116` says only *"its own import content"* (true) and `paper_redraft/4-8-trade.md:61` says *"the sole mining-capex import channel"* (true). The audit's three-site list is **over-counted**; the sweep is **6 false-provenance + 1 false-magnitude**, not 2 + 3. |
| **13** | P3 (prov) | **A third energy-twin transcription defect: a SIGN FLIP.** `b1_m_e = +0.38` (`:1846`, used at `:3370` as `+ b1_m_e*dln_m_e(-1)`) against wp1044 Table 3.8.7 `β1 = −0.38` | **ADOPT IN FULL as a recorded defect; do NOT fix in this pass** | §8.1 T0-e, §6.3 stop 2. Both reviewers read the source first-hand and agree; the other three energy attributions check out. A damping term compiled as amplifying changes the energy block's cumulative response to `iad_e` by `1/(1−0.38) = 1.613` vs `1/(1+0.38) = 0.725` — **2.2×**, on the exact leg Tier 1a moves. Dynamic consequence **not measured** `[assumed-absent]`. T0-e records it in the `.mod`; the **value** change is an estimation decision for the human and must not be bundled into a renormalisation commit — bundling would make an eigenvalue move un-attributable against 0.0396% of band. **Raised from a note to a Phase-2 precondition.** |
| **14** | P4 (prov) | **`omega_pc = 0.2162` is an ORPHAN, not merely unreproduced** — it matches none of its claimed sources, and four documents circulate 0.23 | **ADOPT IN FULL** | §3.2, §6.4 T3-6. Escalation adopted verbatim: T3-6 raised from *"needs a provenance ruling"* to *"**no source reproduces the compiled value; four documents quote a different one**"*, with the stale pointer at `11-deflators-prices.md:241` (`au_pac.mod:1247`, actual `:1549`) in the same fix. **v2 uses `omega_pc` nowhere** — the D1 correction is a normalisation and the distortion factor `N/w_j` is `μ`-free. |
| **15** | P5 (prov) | **`data/build_io_bridge.py` does not exist** yet is cited as the provenance record in four documentation files and in `DATA_DICTIONARY.md:104` | **ADOPT IN FULL — and the count is larger** | §6.4 N4. Verified: the file does not exist; `build_io_bridge.m:1-2` is the live builder and its own header points at the dead file. `grep -rn --include='*.md' 'build_io_bridge.py'` returns **10 lines**, not 5 — `paper_redraft/4-2-supply.md:16, 122, 132, 133, 134, 135`; `model_spec/02-supply-potential.md:118`; `paper_sections/04-potential-supply.md:46`; `data/DATA_DICTIONARY.md:104, 105`. Not a correctness defect, but the Tier-1b precondition must retire all ten and re-anchor the workbook's vintage attribution (`build_io_division_rows.m:21`, `DATA_DICTIONARY.md:104-107`; the workbook carries no year label). |
| **16** | P6 (prov) | **The T1b vector silently uses `μ_x = 0.1611`** while §2.4's table displays `0.1396`; the `2.09×` headline belongs to 0.1611 | **ADOPT IN FULL** | §3.3. wp1044 states its weights assume *"imports can be directly re-exported"*, so **0.1611 is the like-for-like comparator and 2.09× is its ratio**; `0.337/0.1396 = 2.41×`. v2's T1b column states which it uses at the point of use; the correction carries into `IAD_MEMO.md` and `register_entry_draft.md`. The main session's scouting brief mis-paired them and that pairing is withdrawn. |
| **17** | R-5 (dim) | Trigger 4 ("both twins or nothing") has the right conclusion and the wrong reason; rebuild it on the **GDP-E closure identity**, and record that NE-only still delivers 86% | **ADOPT IN FULL** | §2.5, §6.3. `Σ_j w_j − w_m = 1.000000` exactly `[stated, computed]`: identity error is status quo **−0.042%**, NE-only **+1.085%**, both twins **0.000%**, `κ = μw/w_m` **−2.435%** (RULE-NM; −2.714% on the audit's mixed vector). This is the expenditure-side twin of the `S = w_qn_nm` closure the head commit installed, and it is the right Check-H label. NE-only delivers **86.2%** of the consumption correction (0.091497 vs 0.099346 against 0.042481), so the memo must say the trigger is **cheap to honour** (the energy twin needs no data to re-linearise), not that NE-only is worthless. |
| **18** | R-6 (dim) | T1a's `κ` are knowingly ~3% provisional: the `IG` leg rescales every one of them | **ADOPT** | §6.1, open question 2. Under RULE-NM: `N` goes `0.2543554000 → 0.2625554000`, every `κ` rescales by **0.968768**, `κ_c 0.417329 → 0.404296` `[stated, computed]`. The derived form recomputes automatically; the **decision** does not — two BK gambles and two repins against 0.0396% of band. The aggregate closure is **insensitive** to the choice, so it can and should be settled **before** Phase 3. |
| **19** | R-7 (dim) | `b1_m_e` sign — report, do not fix | merged with **13** | §8.1 T0-e. Also adopted: wp1044's own non-energy relative-price elasticity is `β1 = 1.05` with **s.e. 1.16** — insignificant in France too. A different regressor, so not a value for `gamma_m_ne`, but a clean corroboration of T0-c's *conclusion*. |
| **20** | R-8 (dim) | T1b's frame double-counts energy: AU contents from a single `P6` row are **total** import content, installed in the **non-energy** twin | **ADOPT the objection; the remedy now exists** | §3.3. R-8 is correct against the audit's T1b vector. P1 (item 11) supplies the split in-repo, so v2's illustrative T1b vector is built on **non-energy = total − energy** (`μ_c 0.1708 − 0.0029 = 0.1679`, etc.) with the energy twin on the energy contents. R-8 is **discharged**, not merely recorded. Tier 1b remains deferred on `μ_ih` and the missing tracked artefact. |
| **21** | R-9 (dim) | `"D4 does not exist"` (§1.7) collides with the brief's and the register's **D4** | **ADOPT IN FULL** | §2.6. The four refuted rescues are lettered **A / B / C / D-units**; the numeral is never used for them. **D4 in this document means, and only means, the demeaned/raw mixing in `iad_data`.** The register entry inherits this. |
| **22** | R-10 (dim) | T0-d's `iad_e = 0.056530 "(mining recombination included)"` is wrong wording — the energy twin has a strip and no add-back | **ADOPT** | §8.1 T0-d, reworded to *"with mining capex stripped and no add-back"*. |
| **23** | E-nb(i) | `estimate_trade_imports.m:22` / `_dl.m:22` cite *"au_pac.mod lines 819-823"*; the weights are at `1822-1826` | **ADOPT** | §6.4 item 1. |
| **24** | E-nb(ii) | `trade_price_data.mat` is **mixed-vintage** (volumes 2025Q4, TWI 2026Q2) | **ADOPT, and extended** | §4.6. My replication reads the **CSV**, whose `A2304114F` now runs to **2026Q1**, so I get **N = 132** where `REVIEW_econometrics` (reading the `.mat`) gets 130 and the committed artefact has 126/131. **Three live vintages in one folder.** Recorded in the VINTAGE ROW; a further reason A8-as-assert is indefensible. |
| **25** | E-nb(iii) | `results_imports_dl.txt` prints `trend +0.9489 (t=+0.00)` — an impossible statistic | **ADOPT** | §4.6. Fourth independent replication of the true value: **t = +42.21** (others +42.03, +40.95). |
| **26** | P-5.1 | Tier 1a normalises over a **truncated** basket; the Check-H label should say so | **ADOPT** | §8.3. Label: *"normalisation invariant of the **truncated** wp1044 level index"*, cross-referenced to the GDP-E closure. |
| **27** | P-5.2 | `w_m_e = 0.05` disagrees with the repo's own I-O by ~2× (11.18%); the "two errors cancelling" framing is linear in it | **ADOPT as a register item** | §6.4 T3-8. Confirmed independently (11.18%). Concepts differ (basic-price I-O content vs merchandise-trade share), so this is **not** a claim that 0.05 is wrong — but a stop condition as strict as "both twins" should not rest on an unexamined weight. |
| **28** | P-5.3 | The acceptance criterion `aggregate elasticity = 1.000000` departs from wp1044, whose Eq (111) puts **1.26** on `Δd_MNRJ` | **ADOPT** | §8.3, §9. The criterion is **AUSPAC's own** (the GDP-E closure), not wp1044's, and is now labelled that way. A fully faithful transcription would give `0.95·1 + 0.05·1.26 = 1.013`. |
| **29** | P-5.4 | `io_import_content_derive.py` emits divide-by-zero / overflow warnings from zero-output products | **ADOPT** | §7.2. The MATLAB port must guard `x > 0` explicitly. I hit the same warnings; `leak_C` still validates. |
| **30** | P-5.5 | The counts were verified against the **dirty working tree**, not `repo-head` as stated | **ADOPT** | §8. This pass re-verified **both**: all fourteen blocks = 1 in the worktree **and** in `git show HEAD:dynare/au_pac.mod`. Wording corrected. |
| **31** | E-5.1 / P-6.1 | Designer open question 1 — the three-way `a1` disagreement (−0.2560 vs −0.2032) | **RESOLVED against the audit** | §4.6. `REVIEW_econometrics` reproduces the committed `a1 = −0.2560` exactly and shows `dln_ih` alignment is **not** the cause; `REVIEW_provenance` independently notes the reviewer matching the tracked artefact is the one to believe. **`IAD_AUDIT.md`'s "two faithful re-implementations disagree" is withdrawn — they were not both faithful.** A8 stays a REPORT, for the *vintage* reason. |
| **32** | E-5.4 | The experiment as drafted cannot fail; drop Steps 1/1b/2 for bases (b), (c′), (c-AU) | **ADOPT** | §7.1. Six descriptive fits on a non-cointegrated system are no more informative than one. |
| **33** | E-5.3 | A5 (`N` identical across bases) is in tension with basis (a2)'s mining split | **ADOPT** | §7.4. Consequence made explicit in the VINTAGE ROW; **A5 must not abort the run**. |

### Reviewer disagreements, adjudicated

1. **`N_iad_e`: 0.0211200 (dim R-3) vs 0.0209289 (prov §2.2).** **Neither is decisive on its own terms** —
   both are correct arithmetic under different readings of what wp1044's `μ^e_ib = 0.007` describes.
   `REVIEW_dimensions` is right that the audit's vector applies **two different rules to two twins**;
   `REVIEW_provenance` is right that `0.0209289` is what `:3320`'s basket implies. **Ruling: adopt
   RULE-NM** (§2.4). Consequence: `N_iad_e` **stays 0.0209289000** (provenance upheld on the number), the
   **non-energy** normaliser moves `0.2571400000 → 0.2543554000` (dimensions upheld on the principle), and
   `IAD_AUDIT.md` §A item 5 — the `μ_ib_nm` restatement — is **withdrawn as the promotion basis** while
   its identity remains arithmetically correct and is recorded so it is not re-found.
2. **γ point estimate: −0.317 (audit) vs −0.553 (dim) vs −0.5532 (econ) vs −0.548 (artefact).** **Ruled
   for the reviewers.** My independent replication with `s_gap` contemporaneous — as the estimator codes
   it — gives **−0.5408 (t +3.19)**. The audit's number stands alone and is withdrawn. The **disclosure**,
   however, is neither number: no point estimate is quotable (§4.4).
3. **γ range: `−0.15 … −1.68` (audit) vs `−1.1 … −4.4` (econ).** **Ruled against both.** The attenuation
   argument is adopted; the interval is not replicable — my unattenuated reads scatter −0.60 to −6.61,
   several on statistically meaningless denominators. Disclose direction and attenuation, never an
   interval.
4. **`a1 = −0.2560` vs `−0.2032`.** **Resolved** — item 31. The audit's replication was the deviant one.
5. **Aggregate elasticity 1.073 (v1) vs 1.0222 (both round-1 reviews) vs 1.001828.** **1.001828 is
   correct**; the first two omit the mining recombination. Reproduced by both round-2 reviewers and here.

---

## 2. D1 — the transcription error, against the primary source

### 2.1 What wp1044 says — `references/FR-BDF-update.pdf`, p. 82 `[stated, verbatim]`

> They are computed with weights based on INSEE input-output tables **assuming imports can be directly
> re-exported**, as shown in equations (106) and (107).
>
> `D_MO,t   = 0.193 C_t + 0.106 CG_t + 0.276 I_B,t + 0.205 I_G,t + 0.161 I_H,t + 0.337 X_t`   (106)
> `D_MNRJ,t = 0.027 C_t + 0.008 CG_t + 0.007 I_B,t + 0.009 I_G,t + 0.001 I_H,t + 0.014 X_t`   (107)
> `m*_O,t = β0 + d_MO,t + β1(p_X,t − p_MO,t) + β2(ws_t − q_N,t)`   (108)
> `Δm_O,t = Δd_MO,t + β1(m_O,t−1 − m*_O,t−1) + ε_t`   (109)
>
> Table 3.8.4: `β0 = 4.70 (2.34)`, `β1 = 1.05 (1.16)`, `β2 = 0.56 (0.28)`. Table 3.8.5: `β1 = −0.12 (0.04)`.
> *"The coefficient of the import intensity-adjusted measure of aggregate demand … **is constrained to
> one in order to satisfy the balanced growth path condition**."*

Table 3.8.1 defines `C, I_B, CG, I_G, I_H, X` as **volumes**; lower case is their log (the paper's own
convention, and `wp736.pdf` Fig 4.6.4's legend — *"Log of world demand"* — settles it for the `d`-prefixed
family). So `d_MO = log(D_MO) = log(Σ_j μ_j D_j)`.

`REVIEW_provenance` §2.1 adds the decisive internal argument, which is not in the audit and which I
adopt: **the BGP restriction is only coherent under the level-index reading.** `Σ_j μ_j = 1.278`. If
`d_MO` were `Σ_j μ_j log D_j`, then on a balanced growth path `Δd_MO = 1.278 Δȳ`, and a unit coefficient
would deliver `Δm_O = 1.278 Δȳ` — **violating the very condition the paper says the restriction imposes**.
Under `d_MO = log(Σ μ_j D_j)`, `Δd_MO = Δȳ` and the restriction does what it says. The source's own
stated rationale is proof of the reading.

**The register's §1.-6 resolution criterion — *"resolve deliberate-vs-bug against the wp1044 Eq-107
recipe"* — is DISCHARGED.** `[stated]`

### 2.2 The defect

```
SOURCE :  Δd_MO,t = Δlog(Σ_j μ_j D_j) = Σ_j [ μ_j D_j / Σ_k μ_k D_k ] · Δln D_j  ≡  Σ_j κ_j Δln D_j
AUSPAC :  iad     = Σ_j μ_j · (dln D_j − g_j)                                     (au_pac.mod:3316)
```

`κ_j ≡ μ_j w_j / N`, `N ≡ Σ_k μ_k w_k`, and **`Σ_j κ_j = 1` by construction of the index** — not by any
claim that `Σ_j μ_j D_j = M` (wp1044's free `β0 = 4.70` absorbs the level mismatch). `Σ_j μ_j Δln D_j`
equals `Δlog(Σ_j μ_j D_j)` **only if all `μ_j` are equal**; they span 0.106–0.337, a factor of 3.2.

Two properties are load-bearing and are why the verdict is robust:

* the correction needs **no import-content measurement** — any `μ` whatever gives `Σκ = 1`;
* the status-quo distortion factor is `μ_j/κ_j = N/w_j`, which is **`μ`-free**, so the verdict cannot be
  attacked through `omega_pc`, through `w_m`, or through the AU-vs-France content dispute.

**Withdrawn from v1 (review item 14 of the prior round):** `s_j = μ_j w_j / w_m` with `Σ s_j = 1`
"because `Σ_j μ_j D_j = M`" is wrong; the correct normaliser is `N`, not `w_m`. v1's
"content-exhaustiveness test" (`Σ w_j μ_j` vs `w_m`, "+21.0% FAILED") tested a property the source never
asserts. Struck, with v1's trigger 4.

### 2.3 Both use sites demand the same object

* **Site A, `:3328 → :3342 → :3346`.** `ln_d_iad_ne` accumulates `iad`; `ln_m_ne_eq = beta_m_ne·ln_d_iad_ne + …`
  with `beta_m_ne = 1`; `m_ne_gap = ln_m_ne_eq − ln_m_ne_level` and `ln_m_ne_level` accumulates `dln_m_ne`
  (`:3324`). So `ln_d_iad_ne` **must** carry the units of an import log-level ⇒ `iad` must be `Δln` of a
  demand index ⇒ weights `κ` with `Σκ = 1`.
* **Site B, `:3350`.** `dln_m_ne = … + iad + eps_m_ne` — literal unit coefficient beside a growth rate.
  Same object. Eq (109) agrees and imposes it for the same BGP reason.

No configuration makes one site right and the other wrong. **The status quo violates its own
`beta_m_ne` by +5.16% and its own `beta_m_e` by 17.69×** `[stated, computed]`.

### 2.4 The correction, and the RULE that fixes the mining leg

Two coherent rules exist for reading wp1044's `μ_ib` against AUSPAC's mining/non-mining split, and
`IAD_AUDIT.md` uses **one for each twin**. That is the substance of R-3.

| rule | reading of wp1044's `μ_ib` | value used on the generic (non-mining) leg |
|---|---|---|
| **RULE-AGG** (`IAD_AUDIT.md` §A item 5, non-energy twin only) | the **aggregate** content of AU business investment | `(μ_ib − w_ib_m·omega_m_imp)/(1−w_ib_m) = 0.3031139` |
| **RULE-NM** (**v2 adopts**) | the **non-mining** content — France's `I_B` is essentially all non-mining | `μ_ib = 0.276`, unrestated |

**v2 adopts RULE-NM**, on the model's own reading of its own parameters: `au_pac.mod:3313` — *"strip it
from the generic `dln_ib` term and route the sole mining channel via `omega_m_imp`"* — and
`documentation/_provenance/paper_redraft/4-8-trade.md:61` — *"Mining capex is capital equipment with no
energy-good import content"* `[stated]`. AUSPAC already has an independent AU mining content
(`omega_m_imp`); borrowing France's number for the leg France actually measures is the faithful
transposition, and it needs no restatement identity at all. **`IAD_AUDIT.md` §A item 5 is withdrawn as
the promotion basis; its identity remains arithmetically correct and is recorded so it is not re-found.**

Diagnostic that the mixed vector was wrong: under it the `ib_nm` leg is a lone outlier at **0.9272** of
its content-implied target while every other leg sits at 0.813–0.850. Under RULE-NM all six legs sit at
**0.821–0.859** — the uniform normaliser factor plus the energy mix, as they must.

**The adopted vector** `[stated, computed, exact rationals]`:

```
N_iad_ne = mu_c*w_c + mu_ib*w_ib*(1-w_ib_m) + omega_m_imp*w_ib*w_ib_m
         + mu_ih*w_ih + mu_g*w_gc + mu_x*w_x                     = 0.2543554000
N_iad_e  = mue_c*w_c + mue_ib*w_ib*(1-w_ib_m) + mue_ih*w_ih
         + mue_g*w_gc + mue_x*w_x                                = 0.0209289000
```

| leg | status quo `μ_j` | **T1a `κ_j`** (wp1044 `μ`, AU `w`) | T1a / sq | **T1b `κ_j`** (AU I-O `μ`, report-only) |
|---|---|---|---|---|
| c | 0.193 | **0.417329** | 2.16× | 0.511738 |
| ib (generic, non-mining) | 0.276 | **0.141062** | 0.51× | 0.160723 |
| ih | 0.161 | **0.037978** | 0.24× | 0.074180 `PROXY` |
| g | 0.106 | **0.083348** | 0.79× | 0.060182 |
| x | 0.337 | **0.331229** | 0.98× | 0.200606 |
| ib (mining, new `s_iad_ne_ibm`) | 0.174 (`omega_m_imp`) | **0.088931** | 0.51× | 0.125351 |
| **recombined** | 1.051580 | **1.000000000000** | | 1.000000000000 |

Energy twin, same construction: `κ^e = (c 0.709545, ib 0.043481, ih 0.002867, g 0.086005, x 0.167233)`,
recombined **1.000000000000**. (T1b energy, report-only: `0.246498 / 0.064290 / 0.029672 / 0.043272 /
0.629768`, `N_e = 0.0064706`.)

**Leakage inside `w_m·dln_m`** — pp of GDP per 1% of the leg's **own** growth, i.e. the object that enters
`yhat_E`/`ln_Q_E` at `:3476` `[stated, computed]`:

| leg | status quo | **T1a** | FR-content target `(μ_j + μ^e_j)·w_j` | sq / target | **T1a / target** |
|---|---|---|---|---|---|
| **c** | **0.042481** | **0.099346** (2.34×) | 0.121000 | **35.1%** | **82.1%** |
| ib_nm | 0.047705 | 0.024745 (0.52×) | 0.029064 | 164.1% | 85.1% |
| ib_m | 0.007984 | 0.004081 (0.51×) | 0.004750 | 168.1% | 85.9% |
| ih | 0.035190 | 0.008331 (0.24×) | 0.009720 | 362.0% | 85.7% |
| g | 0.023265 | 0.019201 (0.83×) | 0.023000 | 101.2% | 83.5% |
| x | 0.073795 | 0.074297 (**1.01×**) | 0.087750 | 84.1% | 84.7% |

> **Read the last column, not the middle one.** After T1a every non-energy leg leaks a uniform
> `w_m·w_m_ne/N_iad_ne = 0.859034` of its content-implied value and every energy leg
> `w_m·w_m_e/N_iad_e = 0.549479`; the per-leg spread (0.821–0.859) is only the energy mix. **That residual
> is D2 reappearing as a level error** — French contents on Australian expenditure weights imply an import
> share of 25.4% of GDP against Australia's 23% — **and it is exactly the object `sd_gap` measures, so
> delivery is bounded a priori.** `IAD_AUDIT.md`'s headline *"74.8% of the total consumption correction"*
> was measured against a T1b target that itself overshoots and is **retired**.

### 2.5 Why it hid, and the sequencing consequence

Under a uniform +1% in every demand component *including* `dln_ib_m` `[stated, computed]`:

```
iad    = 0.193 + 0.276*(1-0.21) + 0.161 + 0.106 + 0.337 + 0.174*0.21 = 1.051580
iad_e  = 0.027 + 0.007*(1-0.21) + 0.001 + 0.009 + 0.014               = 0.056530
dln_m  = 0.95*1.051580 + 0.05*0.056530                                = 1.001828
```

**Two errors cancelling**: +5.16% over-response on 95% of imports against a **17.69×** under-response on
5%. And `Σ_j w_j − w_m = 1.000000` **exactly**, so the expenditure identity closes iff the import
elasticity is 1:

| configuration | import elasticity | `Δ ln_Q_E` | identity error |
|---|---|---|---|
| status quo | 1.001828 | +0.999580 | **−0.042%** |
| non-energy fixed alone | 0.952827 | +1.010850 | **+1.085%** |
| **both twins fixed** | **1.000000** | **+1.000000** | **0.000%** |
| `κ = μw/w_m` (content normaliser) | 1.105893 | +0.975645 | −2.435% |

> **Fixing the non-energy twin alone makes the closure identity *worse* than the status quo. The two twins
> must move in the same commit.** The trigger is **cheap to honour** — the energy twin needs no data to
> re-linearise — and honouring it costs little: NE-only would already deliver **86.2%** of the consumption
> correction (0.091497 vs 0.099346 against 0.042481) `[stated, computed]`.

### 2.6 AUDIT L7 (2026-06-11) — the standing contrary ruling, engaged

`research/MODEL_HISTORY_AND_FINDINGS.md:478` `[stated, verbatim]`:

> **AUDIT L7 (2026-06-11)**: these are IMPORT-CONTENT coefficients per demand component (wp1044 Eq 106),
> NOT shares of imports — they need not (and do not) sum to 1 (here 1.073; wp1044's own sum is 1.278).
> The audit's sum-to-1 expectation was mistaken.

**L7 is right on every clause it states and incomplete on the one it does not.** They *are* contents;
`Σ_j μ_j = 1.278` in the source and has no accounting referent; a 2026-06 expectation that *contents* sum
to 1 *was* mistaken **in the level frame**. What L7 did not check is **where wp1044 puts them** — Eq (106)
is a level index, log-differenced at Eq (109), so the growth coefficients are `μ_j D_j / Σ_k μ_k D_k` and
*those* do sum to 1. `:1821`'s comment is a **faithful record of a ruling that was correct about the nouns
and wrong about the slot**. T0-a says exactly that.

Note `1.278 − 1.073 = 0.205` **exactly** — the whole `Σ ≈ 1` coincidence is the arithmetic of the dropped
`IG` leg.

**Rescues tested — four, all refuted.** (Lettered, per R-9: **the numeral `D4` in this document means the
demeaning defect and nothing else.**)

* **Rescue A — `iad` is a pp-of-GDP contribution.** Refuted at both use sites (§2.3).
* **Rescue B — the weights already *are* shares, only the values are foreign.** Inverting,
  `μ_j = κ_j·N/w_j` implies 58.7% import content for Australian dwelling investment and 7.7% for
  consumption. Refuted, and independently by AU I-O (`μ_ih ≤ 0.2263`, `μ_c = 0.1708`).
* **Rescue C — `iad` is `Δln` of a geometric index, so `κ` are free elasticities.** Refuted at site A:
  with `beta_m_ne = 1`, `κ_c = 0.193` says a permanent +1% in `C` raises the **long-run** import target by
  0.193%, so consumption's import intensity falls permanently and without bound. Also refuted by the
  absence of any in-repo trace of such an intent — all prose calls them "import content".
* **Rescue D-units — a missing `×100` bridge on the RER leg.** Refuted three times now, most recently from
  the model's own **visible bridges** rather than from a comment: `:2942`
  (`kappa_spill*share_n_m*(100*(dln_ib_m − dln_k_m))` inside a PERCENT-class equation), `:2558`
  (`b3_ibm*(dln_pcom/100)`), and `:3342`'s own `s_bar/100`. `ln_d_iad_ne` is FRACTION class and
  `gamma_m_ne = −0.40` **is** an elasticity of 0.40. The `100×` lives in the estimator, not the model.
  ⚠ **The main-session brief's hard rule 4 has this backwards** — it lists `s_gap` in the PERCENT class;
  `CLAUDE.md`'s Conventions section (FRACTION) is right, and `s_gap_proxy` measures **sd 0.05652, max|·|
  0.21356** this pass. An auditor working from the brief's units rule would invert §4.3.

**D1 = BUG.**

---

## 3. D2 — foreign provenance, never re-based

### 3.1 The values are wp1044's, verbatim, and specifically not wp736's

`au_pac.mod:1822-1826` = Eq (106)'s `C / I_B / I_H / CG / X` coefficients, identical and unscaled;
`:1828-1832` = Eq (107)'s, minus `CG`. `references/wp736.pdf` Eqs (72)/(73) give **0.194 / 0.094 / 0.252 /
0.197 / 0.150 / 0.305** — every one different `[stated, verbatim, REVIEW_provenance §2.4]`, which dates
the transcription to the 2026 update and kills the defence "these came from the older paper and were
adapted". No in-repo artefact derives them; every one of the five code sites is a **reader**.

**The disclosure is false in six places** (item 12), two of which claim "**AU I-O**" — that Australian
input-output tables entered these five numbers. They did not.

**Two transcription slips, both checkable against the source:**

* **`IG` (0.205) was dropped.** wp1044 has six legs, AUSPAC five; the missing one is the source's
  **second-largest** coefficient, and `dln_ig` is a live model variable (`:3443`, `w_gi = 0.04`).
* **The energy twin's `_g` is mis-mapped.** Eq (107) gives `CG = 0.008` and `IG = 0.009`;
  `w_iad_e_g = 0.009` is wp1044's **IG**, while the non-energy twin's `0.106` is correctly **CG**. The two
  twins map the same model variable `dln_g` to two different source columns. Immaterial in magnitude,
  material as evidence of a copy never checked. (`0.066 − 0.008 = 0.058` exactly.)

**Also outside the weight vector:** `estimate_trade_imports.m:145-148` cites `wp1044 0.06 / 1.5 / −0.4 /
0.23`. **None appears in wp1044 *or* wp736** `[stated, REVIEW_provenance §2.6]`. Eq (108) puts a literal 1
on `d_MO` with `β0 = 4.70`, `β1 = 1.05`, `β2 = 0.56`; Eq (109) gives `β1 = −0.12` and has **no AR(1) term**;
FR-BDF has **no RER term at all** in the import target, so `−0.4` is not a mis-transcription of anything.

### 3.2 `omega_pc` is not an anchor and is not used as one

`omega_pc = 0.2162` matches **none** of its claimed sources: not the artefact's imposed 0.23
(`results_consumption_deflator_ecm.txt`, `estimate_consumption_deflator_ecm.m:19`), not its free Step-1
`a_m = 0.2038 (t 4.61)`, not wp1044's 0.23, and not AU I-O's `μ_c = 0.1708` (+26.6% against the source
`au_pac.mod:1549` itself names). Four documents circulate **0.23** as the model's value while the model
runs **0.2162**, and the one supporting artefact reports its own Step 1 as **not cointegrated**
(EG-ADF −1.542). `[stated, REVIEW_provenance §4.4]`

**v2 does not use it anywhere.** The D1 correction is a normalisation and the distortion factor `N/w_j` is
`μ`-free. `omega_pc` appears only as a register item (§6.4 T3-6), raised to *"no source reproduces the
compiled value"*.

### 3.3 The AU contents, with the energy split, and why they are still not promotion-grade

`io_import_content_derive.py` self-validates (`leak_C = 0.171851` reproduces `io_bridge_coefficients.csv`'s
`w_nm_m` to 6 dp) and returns `μ_c 0.1708`, `μ_g 0.0557`, `μ_GFCF,priv 0.2263`, `μ_GFCF,govt 0.1968`,
`μ_x 0.1396` — **0.1611 including re-exports, which is the like-for-like comparator** since wp1044 states
its weights assume imports can be directly re-exported. **The `2.09×` export headline belongs to 0.1611**
(`0.337/0.1396 = 2.41×`); the main session's scouting brief mis-paired them (item 16).

**The energy split IS derivable in-repo** (item 11), which `IAD_AUDIT.md` denied. Verified myself: `P6` is
row 127 of `Table 2`, indexed **by product**; total 589,795; IOIG 601/701/1701 carry **65,914 = 11.18%**.
`REVIEW_provenance` §4.1's energy contents (`μ^e`: C 0.0029, G 0.0014, GFCF-priv 0.0032, GFCF-govt 0.0036,
X 0.0163) therefore let the non-energy contents be formed as `total − energy`, which repairs R-8's
double-counting objection. §2.4's illustrative T1b column is built that way `[inferred; first cut; not a
promotion candidate]`.

**Still not promotion-grade — three disqualifying reasons, down from four:**

1. **`μ_ih` is unobtainable in-repo.** The workbook splits GFCF by **institutional sector** (private
   457,042 / public corporations 41,224 / general government 108,042), **not by asset type**
   `[stated, independently confirmed by REVIEW_provenance §2.5]`. Dwellings cannot be separated; both would
   ride private GFCF. Needs a new ABS 5209 GFCF-by-asset pull. **v1's trigger 6 FIRES.**
2. **Frame.** Single-year (2021-22) nominal basic-price I-O against chain-volume expenditure shares over
   1993–2026. Only the `C` column closes (`va + μ + resid = 1` to +0.0011); `G`/`GFCF`/`X` carry residuals
   of 0.052 / 0.058 / 0.030.
3. **No tracked, regenerable artefact.** The derivation lives in a review script; `build_io_bridge.m` emits
   nothing. Promoting from an untracked one-off is precisely the staleness failure mode — and the
   provenance record `DATA_DICTIONARY.md` names for the *existing* I-O weights is a **deleted `.py` file**
   (item 15).

*(The fourth reason `IAD_AUDIT.md` gave — "it buys only 25%" — rested on the retired 74.8% arithmetic and
is withdrawn. On the honest measure, T1b would move the consumption leakage from 0.099346 to 0.114650,
a further **18.1%** of the way from the status quo, while moving five more legs.)*

**D2 = BUG (verdict); DEFER (fix).**

---

## 4. D3 — the estimator, and what the data can and cannot say

### 4.1 Which estimator is production

| file | writes | status |
|---|---|---|
| `estimate_trade_imports.m` | `results_imports.{mat,txt}` | one-step; the D3-broken spec. Supplies **nothing** to the `.mod`, but `results_imports.mat` is read by `make_rdp_decompositions.m:492` and drives the paper's import decomposition `[stated]` |
| `estimate_trade_imports_dl.m` | **nothing** — no `fopen`, no `save(` `[stated]` | **production**: `b0_m_ne = 0.0480`, `b1_m_ne = 0.0804` (promoted 2026-07-24) |
| `estimate_trade_imports_dl_precovid.m` | — | feeds `report_precovid_robustness.m` |

So D3 does **not** contaminate `b0_m_ne`/`b1_m_ne`'s *values*. It contaminates the RDP figure and the
`.mod` provenance comments that rest on mis-read output.

### 4.2 v1's re-diagnosis stays WITHDRAWN — fourth independent replication

v1 claimed the HP substitution makes the one-step regression identify `b0·(β−1)`, so `a₂ = −0.0044
(t −0.34)` *confirms* `β = 1`, giving `β̂ = 0.9828 ± 0.0508`. The step that fails is
`ln_m_trend ≈ ln_d_iad + δt + const`: HP1600 extracts `ln_m`'s **own** trend, which under the long-run
relation is `β·τ`, not `1·τ`. v1 pre-registered the test and it fails:

| HP-absorption regression `HP1600(ln_m)·100 ~ [1, t, ln_d_iad·100]` | v1's prediction | dim | econ | `IAD_AUDIT.md` | **this pass** |
|---|---|---|---|---|---|
| coefficient on `ln_d_iad·100`, with trend | ≈ 1.0 | 1.6442 | 1.6778 | 1.6815 | **+1.6635 (se 0.1273)** |
| `R²` | > 0.99 | 0.9738 | 0.97325 | 0.9732 | **0.9743** |
| coefficient, no trend | — | 3.1325 | 3.1656 | 3.1700 | **+3.1354** |

`[stated, computed]` **Four independent replications, none ≈ 1, none `R² > 0.99`.** `β̂ = 0.9828 ± 0.0508`
is void; so is the scouting note's `β̂ = −0.0173`. The regression is **silent** about β.

### 4.3 γ — the two corrections stand; the point estimate does not, and the audit's number was wrong

*Units.* `s_gap_proxy = ln_twi − HP1600(ln_twi)`, *"units: log points (small)"*
(`prepare_trade_price_data.m:163`) → **FRACTION**; measured this pass **n = 225, sd 0.05652, max|·|
0.21356**. The estimator's LHS and `ln_m_centered` are **PERCENT**. `gamma_m_ne` multiplies a fraction
inside a fraction-class gap, so it is dimensionless. **`÷100` required.**

*Sign.* `s_gap_proxy` rides the RBA TWI, **up = APPRECIATION**; the model's `s_gap` is **up = DEPRECIATION**
(`:1376`, `:1408`). The flip is written down at `estimate_rer_commodity.m:9-12` and **neither trade
estimator applies it** `[stated]`.

⇒ `results_imports_dl.txt`'s annotation *"gamma WRONG-SIGNED (+) → AU cannot identify relative price"*
**is false**. That retraction is D3's genuine contribution and survived every attack in all three reviews.

**But the replacement number is not available, and `IAD_AUDIT.md`'s was contaminated.** γ in model
convention `[stated, computed]`:

| specification | **this pass** | econ | dim | committed artefact | `IAD_AUDIT.md` |
|---|---|---|---|---|---|
| dl Step 1, β = 1, trend, **`s_gap` contemporaneous** (production spec) | **−0.5408 (t +3.19)** | −0.5532 (t +3.27) | −0.553 (t 3.27) | −0.548 (t 3.26) | *−0.317 (t 1.81)* ✗ |
| + mining-boom ramp | **−0.5558 (t +3.70)** | — | — | (precovid −0.556, t 4.11) | *−0.329 (t 2.09)* ✗ |
| `s_gap` lagged 1q | −0.6506 | −0.3289 | — | — | — |
| β free + trend | −0.3985 | — | −0.409 (t 2.75) | — | −0.246 ✗ |
| β free, no trend | −0.1910 | — | −0.189 (t 0.91) | — | −0.146 |
| the D3-broken one-step (HP `ln_m`) | −0.6549 | — | −0.733 | −0.737 | −1.207 |

**`IAD_AUDIT.md`'s γ column is withdrawn in terms.** Note that `REVIEW_econometrics`' diagnosis (an
`s_gap` lag) reproduces −0.3289 **in its hands but not in mine** (I get −0.6506 at lag 1, −0.6084 at lag 2):
the *cause* of the audit's number is unresolved; the *fact* that it is unsupported is settled 3-to-1.

### 4.4 The disclosure that IS supported

**β is not identified, in any specification.** β̂ spans **0.135 → 3.16** across bases and detrending choices
in this pass alone, and `ln_m` and `ln_d_iad` are **not cointegrated** in any form tested. ADF(4), this
pass `[stated, computed]`:

| series | deterministics | ADF t | reference cv |
|---|---|---|---|
| `100·ln_m` | const + trend | −2.50 | DF 5% ≈ −3.45 |
| `ln_d_iad` (as-coded) | const + trend | −2.28 | DF 5% ≈ −3.45 |
| `penratio = 100·(ln_m − ln_d_iad)` | const + trend | −1.31 | DF 5% ≈ −3.45 |
| **`ln_d_iad`, model basis (5/5 demeaned)** | const | **−0.95** | −2.89 |
| `s_gap_proxy` | const | **−4.72** | −2.89 — **stationary ✓** |
| **Step-2 `t` on `z(-1)`** | — | **−1.98** | **Banerjee/MacKinnon ECM 5% ≈ −3.5…−3.8** |

> **`beta_m_ne = 1.00 (imposed)` is correct as written, for the strongest available reason:** not
> "β̂ is dispersed" (a symptom) but *"the cointegrating relation the estimator presupposes is absent from
> the data, so β has no sampling interpretation at all."* It is **also wp1044's own imposed BGP
> restriction**. **`:1834` gets NO EDIT.**

**γ — direction only.** Levels coefficients on a **stationary** regressor do not recover a long-run
multiplier: with `ρ(s_gap) = 0.7846` (half-life 2.4q) against an import half-life of ~14q at `b0 = 0.048`,
the attenuation factor is `b0ρ/(1−(1−b0)ρ) = 0.1488`, i.e. **6.7×**. So the levels read `−0.5408` implies
an unattenuated ≈ **−3.6**. Unattenuated `a₃/b₀` reads this pass: **−2.430** (ADL levels + trend),
**−6.611** (ADL levels no trend, on a `b₀` with `t = −0.84` — a meaningless denominator), **−0.601**
(model basis, HP), **−2.493** (spec (e), β = 1), **−0.655** (one-step HP).

> **Ruling: no interval is quotable.** `−0.15 … −1.68` (audit) and `−1.1 … −4.4` (econ) are **both** struck.
> What is supported: the sign is robustly negative; the magnitude is not pinned; **every unattenuated read
> is larger in magnitude than 0.40** (1.5×–9× in my hands); and tripling `|γ|` would triple the
> FX→trade→`yhat`→Taylor loop gain in a model with 0.0396% of HYBRID band left. **`−0.40` stays, disclosed
> as a stability-motivated conservative floor** — not as "AU can't identify it", and not as the midpoint of
> anything. wp1044's own non-energy relative-price elasticity is `β1 = 1.05` with **s.e. 1.16** —
> insignificant in France too, on a different regressor `[stated]`.

### 4.5 A new defect: `b0_m_ne`'s provenance over-claims

`au_pac.mod:1838` cites *"t = −2.01, N = 126"*. That statistic is the **Step-2 ECM `t` on `z(-1)`**, whose
null distribution under no cointegration (Banerjee/Boswijk) has a 5% cv near **−3.5 … −3.8**, not −1.96.
My replication gives **t = −1.98, N = 131**. **It fails to reject no cointegration.** `b0_m_ne` is
**calibrated-by-OLS** and the comment over-claims — Leg-E class. Tier-0 block **T0-f** supplied.

### 4.6 Artefact-provenance defects (Tier-3 Leg-E class)

* `results_imports_dl.txt:2` names generator `run_imports_dl_withfile.m`, **which does not exist**;
  `estimate_trade_imports_dl.m` has no `fopen`/`save(`; `data/check_estimation_vintage.m:64` registers the
  pair. **The artefact behind two compiled parameters has no in-repo generator.**
* That artefact **prints an impossible statistic**: `trend +0.9489 (t=+0.00)` in a regression with
  `R² = 0.931`. Four replications of the true value: **+42.21** (this pass), +42.03, +40.95.
* **Three live vintages in one folder** `[stated, computed]`: the committed `results_imports.txt` was run
  at N = 126 (Step 1 N = 131); `trade_price_data.mat` is **mixed-vintage** (volume block 2025Q4, TWI block
  2026Q2, N = 130); `data/model_data_quarterly.csv` now carries `A2304114F` to **2026Q1** (N = 132, this
  pass). No assert may compare across them.
* **The `a1` three-way disagreement is resolved**: `REVIEW_dimensions` reproduces the tracked artefact's
  `a1 = −0.2560` exactly; `dln_ih` alignment is excluded as the cause; the `−0.2032` replications
  (`IAD_AUDIT.md` and `REVIEW_econometrics`) are the deviant ones. `IAD_AUDIT.md`'s "two faithful
  re-implementations disagree" is **withdrawn**.
* `make_rdp_decompositions.m:497,500` uses **wrong date grids** — `vol_dates_m = 1959Q4` (true 1959Q3) and
  `est_dates_m = 1993Q1` (true 1993Q2, which `estimate_trade_imports.m:40` reads from
  `M.meta.sample_start`) — a **two-quarter relative misalignment**; `corr(iad, dln_m)` = +0.5351 correct
  vs +0.2392 as-coded. The RDP import decomposition is wrong for **three** independent reasons.

**D3 = BUG** — of the *evidence about* the block, not of the block; and its correct consequence is that
**β and γ cannot be estimated here at all.**

---

## 5. D4 — the half-demeaned `iad_data`

`estimate_trade_imports*.m:81-83` (and `_dl.m:91-93`, `_dl_precovid.m:95-97`) build `iad_data` from
`dln_c_full`/`dln_ib_full` (out of `dynare/estimation_data.mat`, **demeaned**) plus `dln_ih`/`dln_g`/`dln_x`
(raw ABS). `estimation_meta.mat`'s `meta.demean_values` records `dln_c_mean = 0.75962572` and
`dln_ib_mean = 1.24296503` %/q; both series have sample mean exactly 0 in the file `[stated, verified this
pass: mean(dln_c) = −2.7e-17, mean(dln_ib) = 0.0]`. The model side is clean — `:3316` de-drifts **all five**
legs by the same `g_j = 0.75` and `dln_ib_m` is SS = 0 (`:2562`), so `ln_d_iad_ne` carries **zero** trend by
construction.

**The construction defect is real. Its parameter footprint is provably zero.**

```
iad_raw(t) - iad(t) = 0.193*0.75962572 + 0.276*1.24296503 = 0.489666 %/q   for EVERY t
                      (this pass: sd of the difference = 2.7e-16)
=> ln_d_iad_raw(t) - ln_d_iad(t) = 0.489666*(t - t0)/100  --  EXACTLY a linear trend
```

so in any specification containing `[1, t]` D4 is **exactly collinear with the trend regressor** and every
other coefficient is numerically invariant. Verified, not argued `[stated, computed, this pass]`:

| statistic | as-coded | D4-corrected | model basis (5/5 demeaned) |
|---|---|---|---|
| Step-1 γ (β = 1, +trend) | **−0.5408 (t +3.19)** | **−0.5408 (t +3.19)** | **−0.5408 (t +3.19)** |
| Step-1 `δ` | +0.9669 | +0.4772 | +1.4669 |
| Step-2 `b0` / `b1` | **0.0461 / 0.0773** | **0.0461 / 0.0773** | **0.0461 / 0.0773** |
| β free, +trend | **+1.8351 (se 0.1272)** | **+1.8351** | **+1.8351** |
| β free, **no trend** | **+3.1591** | **+1.5385** | −2.3922 |
| γ, β free, **no trend** | **−0.1910** | **−0.4472** | −1.3862 |
| `R²(ln_d_iad ~ 1, t)` | **0.8718** | **0.9702** | 0.3015 |

**`IAD_AUDIT.md` §3.3's "the root defect / the real identification failure" is WRONG and is withdrawn.**
D4 explains **no part** of the failed identification — that failure is the absence of cointegration, which
is D4-invariant. Worse, §3.3 has the causation backwards: **"correcting" D4 makes the β/δ collinearity
worse** (`R²` 0.8718 → 0.9702).

**What D4 actually is:**

1. **A narrative defect.** `results_imports_dl.txt`'s *"import-penetration: imports outgrow demand
   3.8%/yr"* becomes `+0.4772 %/q = 1.91%/yr` corrected — and **exactly 0.00 %/q in the model's own
   basis**, since `g_m = g_y`. The honest statement is *"the model-basis penetration trend is zero."*
2. **A real footprint confined to no-trend specifications** — which is the model's own case, since
   `ln_m_ne_eq` (`:3342`) has no trend: β̂ `3.16 → 1.54`, γ `−0.191 → −0.447`.
3. **A live hazard for basis (a2)** of the experiment: without the add-back, subtracting each leg's sample
   mean **double-subtracts** on 40% of the vector. Assert A8 exists for exactly this.

**D4 = real construction defect; NOT the root; zero parameter footprint in every trend-inclusive or HP
specification.**

---

## 6. What a fix costs and what it delivers

### 6.1 The change set

| tier | what | data needed | risk | recommendation |
|---|---|---|---|---|
| **0** | Seven comment corrections (T0-a … T0-g). Values unchanged | none | **zero** — must be bit-identical | **DO NOW**, regardless of everything else |
| **1a** | **The D1 fix.** Both twins re-expressed as wp1044's normalised linearisation on the model's `w_j`, RULE-NM. `Σ` recombined = 1 by construction | **none** | model change; BK gamble | **PROMOTION CANDIDATE**, behind the §6.3 gates |
| **1a′** | Add the `dln_ig` leg (`μ^FR_ig = 0.205`, `w_gi = 0.04`); rescales every `κ` by **0.968768** | none | **new variable reader** in `iad` | **Settle the decision before Phase 3**; if it lands late, sequence it alone |
| **1b** | **The D2 fix.** Re-base `μ` to AU I-O | `μ_ih` (unobtainable in-repo), tracked artefact, frame work | larger — five more legs move | **DEFER.** Trigger 6 fires |
| **2** | `gamma_m_ne → −0.55` | — | — | **WITHDRAWN** |
| **3** | Estimator + paper hygiene | none | none (not the monolith) | **DO** — a designer may direct these |

### 6.2 What it delivers — corrected mechanism (R-1)

**`sd_gap` — the target, and now with the right wiring story.** `sd_gap = yhat_E − yhat_au` (`:3496`).
`yhat_E` reads `−w_m·dln_m` **directly** (via `ln_Q_E`, `:3476`); **`yhat_au` does not** — `ln_Q` is built
bottom-up from VA (`:2778`) and `dln_Q_nm_dem` (`:3522`) has no import leg. **So a composition fix lands
close to one-for-one on the measured target and only second-order on the pins.** That is a *better* story
than `IAD_AUDIT.md` told, and it is the one to tell.

* Tier 1a raises the consumption leakage **2.34×** (`0.042481 → 0.099346`), directly against `sd_gap`'s
  `G1c = 0.2782`, and `L1` (`w_c·d̃ln_c`, β = 0.7515) is `sd_gap`'s largest single leg. **Predicted sign:
  `std(sd_gap)` falls.**
* Tier 1a moves the export leg **1.01×** — i.e. **not at all**. `G1x = 0.3185`, the second-largest
  uncovered-demand component, is **untouched**; only Tier 1b (0.69×) would reach it.
* `ib`/`ih`/`g` move the **other** way (0.52× / 0.24× / 0.83×), so the net is a genuine measurement.
* **Delivery is bounded a priori** by the normaliser residual (§2.4): T1a reaches 82.1% of the FR-content
  target, and the remaining ~15% uniform under-leak is itself part of what `sd_gap` measures.

**IRF cost — the `IAD_AUDIT.md` §5.3 mechanism is WITHDRAWN.** There is no `−w_m·dln_m` term in `yhat_au`,
so "the trough gets shallower because imports cushion GDP" is not this model's wiring and the
`+0.034 pp / ~9%` arithmetic has no mechanism. **The two real channels are:**

* **(i) belief layer.** `dln_m → yhat_dom (:3456) → yhat_nm (:2398) →` the frozen
  `h_pac_pQ_nm_var_yhat_nm_lag_1` (`:2313`) and `h_pac_n_nm_var_yhat_nm_lag_1` (`:2360`) vectors, plus
  `v_gap` (`:3032`) — all lagged, and they force the **VA-price and employment** blocks, not demand. The
  sign on `yhat_au` is **not** determinable by a one-line argument: a cushioned `yhat_nm` *raises* the
  expectation forcing in those blocks.
* **(ii) external stabiliser.** `m_ne_gap`/`m_e_gap → tb_gap (:3223) → nfa_gdp (:3231) → s_gap` through the
  **live** `−alpha_s_nfa*(nfa_gdp(-1) − nfa_bar(-1))` FEER term, `alpha_s_nfa = 0.002`, present in **both**
  `PVMODE_iuip` branches `[stated, verified this pass; :3197 says so explicitly]`.

**Channel (ii) is the risk story, and it cuts against the fix.** It runs into the FX/UIP block, and the
HYBRID root `check_bk.m:92-108` guards **is** the `beta_uip` jumper. That is a concrete, nameable mechanism
by which a `w_iad_*` change can displace that root — better than a generic "BK gamble" — and it must be
named in stop condition 1 and in the Phase-3 criteria.

**What it does NOT deliver.** Not a better fit (§4.4), not a smaller `eps_m_ne`, not the export leg, and
not an answer about β or γ.

**Do not re-derive `eps_m_ne`'s stderr in this pass.** The honest residual measures 0.0245–0.0264 FRACTION
against a compiled 0.01 — and since `eps_m_ne` sits on `dln_m_ne` with `w_m_ne = 0.95`, the implied sd is
`/0.95` = **2.6–2.8×**. But these are residuals of regressions with `R² ≈ 0.04` and an I(1) EC term:
**misspecification variance, not shock variance.** Report; do not promote.

### 6.3 Stop conditions

1. **HYBRID fails and register §1.-4 is not done.** `check_bk.m:92-108`: committed HYBRID
   `max|eig| = 1.087599179` sits `+0.000642657` above the analytic `1/beta_uip = 1.086956522` (59.1% of
   headroom consumed); remaining band-based slack after the two 2026-08-02 widenings is
   `0.000430 = 0.0396% of level`, with a standing prohibition on a third widening `[stated]`. **Hard
   blocker, not negotiable by argument.** §1.-4 is a **precondition**, and §6.2 channel (ii) names the
   mechanism it must analyse.
2. **`b1_m_e`'s sign is not ruled on.** The commit that renormalises the energy twin touches `:1828-1846`.
   Landing a renormalisation on top of an undisclosed sign error, in the block being moved *for stability
   reasons*, is not acceptable. **New in v2 (P3).**
3. **Unit-root count changes in any regime.** A renormalisation must not alter the cointegration count.
4. **The `eps_i` `yhat_au` trough moves by more than ~15% of level** (from `−0.377% @Q8`). **Re-founded**:
   this is a **belief-layer perturbation test** (channels (i)+(ii)), not an accounting offset. A large move
   means the belief/FX coupling is doing more than the accounting change warrants.
5. **The energy twin cannot move in the same commit.** Then do nothing: NE-only takes the GDP-E identity
   error from −0.042% to **+1.085%**, worse than the status quo. Cheap to honour (no data needed); it
   forgoes 86.2% of the delivery, which is why it must be honoured by *moving both*, not by stopping.
6. **Tier 1b only: trigger 6 FIRES** — `μ_ih` cannot be separated (institutional-sector columns). Defer.
   Does **not** apply to Tier 1a, where `μ_ih` never enters (the `ih` coefficient is `μ^FR_ih·w_ih/N`,
   whose only AU-specific input is the compiled `w_ih = 0.06`).

**Deleted as decision criteria:** "basis (c) must fit better" (the instrument is blind — §4.4) and
"`Σ w_j μ_j` vs `w_m`" (tests a property the source never asserts). Both survive as **reported diagnostics**.

### 6.4 Tier 3 — estimator and paper hygiene (a designer may direct these)

**The weight vector lives in five code sites** `[stated, verified]`: `au_pac.mod:1822-1826`/`1828-1832`
(+ decl `:579-588`, use `:3316`/`:3320`); `estimate_trade_imports.m:23-27`;
`estimate_trade_imports_dl.m:23-27` (**production**); `estimate_trade_imports_dl_precovid.m:21-25`;
`make_rdp_decompositions.m:506`.

1. **`estimate_trade_imports.m`** — mark **SUPERSEDED**, self-asserting (abort unless `--legacy`). Its
   recovery block at `:135-146` is broken three ways (no `÷100`, no sign flip, `beta_m_hat = b(3)/b0_m_hat`
   is not an estimator of β). Correct or delete the four unsourced `wp1044` citations at `:145-148`, and
   the stale `"au_pac.mod lines 819-823"` header (actual `1822-1826`).
2. **`estimate_trade_imports_dl.m`** — add the `÷100` and the `s_gap_model = -D.s_gap_proxy;` naming
   discipline (§7.4); retract the *"gamma WRONG-SIGNED"* annotation; **fix the `t = +0.00` print** (true
   ≈ +42); build the missing writing wrapper so `results_imports_dl.txt` has an in-repo generator, then
   **regenerate it**.
3. **`estimate_trade_imports_dl_precovid.m`** — same corrections.
4. **`make_rdp_decompositions.m`** — `:497` `vol_dates_m` → 1959**Q3**; `:500` `est_dates_m` → 1993**Q2**
   (read `M.meta.sample_start`); `:506`'s five hardcoded literals → read from
   `dynare/aux/model_object.json`. Then regenerate; **Check F will fire**.
5. **T3-5 prose (Check-G class).** *"wp1044 values scaled to AU"* / *"wp1044 / AU"* / *"(wp1044/AU I-O)"*
   is false at **six lines in four files** (item 12), two claiming AU I-O and one of them a **paper
   section**. Separately, *"higher import content"* for mining capex is false at **one** site,
   `documentation/paper_sections/10-trade.md:150` (the audit's other two sites do not make the claim).
6. **New register items.**
   (a) **T3-6:** `omega_pc = 0.2162` is an **orphan** — *"no source reproduces the compiled value; four
   documents quote a different one"* — plus the stale pointer at `11-deflators-prices.md:241`.
   `omega_m_imp = 0.174` likewise has no reproducing artefact. Tier-3 Leg-E.
   (b) **N4 (Tier-1b precondition):** extend `build_io_bridge.m` to emit `M̂ = diag(imp/x)·L` and the `mu_*`
   rows (guarding `x > 0`), **including the energy/non-energy split by IOIG 601/701/1701**, into
   `io_bridge_coefficients.csv`; **and retire the ten dead `build_io_bridge.py` citations** (item 15) and
   re-anchor the workbook's vintage attribution.
   (c) **T3-7 (`b1_m_e`)**: sign flip vs wp1044 Table 3.8.7 — rule before Tier 1a.
   (d) **T3-8 (`w_m_e`)**: 0.05 (ABS 5368 merchandise) vs 11.18% (2021-22 I-O content). Different concepts;
   stop condition 5 is linear in it.
   (e) **T3-9 (`m_ib` stale literal)**: `au_pac.mod:1714` says `m_ib (=0.670678` against a compiled
   `0.660878871958`; `phi_mcapex_dom` is **0.5458859482373081**, not the 0.553980 `IAD_AUDIT.md` quotes.
   (f) wp1044 Eq (111) puts **1.26** on `Δd_MNRJ` where `:3370` puts a literal 1, with an explicit
   `(1−β0−β1)Δȳ` BGP-restoring term. Divergence noted, not chased.
7. **Export block (open, out of scope).** The same sign/units omission is in `estimate_trade_exports.m`.
   Corrected, `b3_x` reads **+0.0756** against an imposed 0.10, **but** `gamma_x` reads **−0.108** against a
   compiled **+0.4** — wrong-signed after the flip; both insignificant (t = −1.14, +0.57). **v1 quoted only
   the favourable half; that corroboration is withdrawn.**

---

## 7. The experiment, revised

**Purpose.** Because no specification identifies β (§4.4), the experiment **cannot adjudicate the weight
basis** — that is settled against wp1044's construction. Its job is: (i) **measure** what the change does to
fit, residual size and sample; (ii) **produce** a tracked AU content artefact for the deferred Tier 1b;
(iii) **surface** the one live discrepancy in a compiled parameter (spec (e)); (iv) **document** the vintage
drift.

**New file: `data/pac_blocks/iad_basis_experiment.m`** — implementers write it; the **main session** runs it.
A MEASUREMENT script; asserts confined to data-integrity preconditions.

### 7.1 Scope, cut back

Run Steps 1 / 1b / 2 for **basis (a1), (a2), (c-FR) and spec (e) only**. **Drop** them for bases (b), (c′)
and (c-AU) (E-5.4). Those three still print their **`κ` vectors, recombined elasticity, leakage table and
frame gap**; they simply do not get regressions.

* **(a1) estimator-faithful** — exactly `estimate_trade_imports.m`'s `iad_data`: `dln_c`/`dln_ib` demeaned
  as they come, the other three raw, no mining split, NaN carry-forward.
* **(a2) model-faithful** — **first add back** `meta.demean_values`, **then** subtract each leg's sample
  mean; plus the mining split. Without the add-back it double-subtracts on 40% of the vector.
* **(b) `κ = μw/w_m`** — DIAGNOSTIC ONLY, labelled *"frame-consistency residual of the AUSPAC fix — a
  measurement, not a test"*, printed with its GDP-E identity error (−2.435%).
* **(c-FR) = Tier 1a** — the promotion candidate, RULE-NM. **(c-AU) = Tier 1b** — report only.
* **(c′) SEVEN-LEG** — add `dln_ig`; report the 0.968768 rescale of every other `κ`.

Every basis prints its **energy twin** normalised the same way and the **recombined aggregate**
`w_m_ne·iad + w_m_e·iad_e` under a uniform +1%.

### 7.2 The AU content artefact

Port `io_import_content_derive.py` to MATLAB (it self-validates against `w_nm_m = 0.171851`), **guarding
`x > 0` explicitly** rather than inheriting the NaN-tolerant path (P-5.4). Add the **energy split** by IOIG
601/701/1701 (item 11). Emit `data/import_content_au.csv` with, per column, `μ_j`, `μ^e_j`, `va_j`,
tax/other residual, direct content and a **provenance flag** — `ih` flagged
`PROXY — GFCF TOTAL; ASSET SPLIT UNAVAILABLE (institutional-sector columns only)`; `x` printed **both** with
and without re-exports, with the note that **0.1611 is the like-for-like wp1044 comparator**; mining flagged
`MODEL — CALIBRATED, no artefact`. ⚠ **Do not use `1 − omega_pib = 0.322`** — a price-frame deflator
residual, `[inferred]`, removed from v2 entirely.

### 7.3 Specifications

The report must **open** with:

```
IDENTIFICATION NOTE: beta is NOT identified on this data. Across bases and detrending choices
beta_hat spans 0.14-3.16; ln_m and ln_d_iad are not cointegrated in any form tested (Step-2 t on
z(-1) = -1.98 vs a Banerjee/MacKinnon ECM 5% cv near -3.5..-3.8); corr(ln_d_iad, t) = 0.9337.
Step 1b measures the DISPERSION of beta_hat across specifications. It does NOT test beta = 1.
All t-ratios in Steps 1 and 1b are NON-STANDARD under no cointegration.
```

* **Step 1 (β imposed = 1)** — `penratio = c + δt + γ_p·s_gap_model + z`. **`s_gap` CONTEMPORANEOUS**, as
  `estimate_trade_imports_dl.m:141` codes it; **print the alignment explicitly** (the audit's γ column was
  contaminated by a one-quarter shift, §4.3).
* **Step 1b (β free) — GATED DIAGNOSTIC.** Print β̂ / se / `t(H0: β=1)` **only alongside** the EG residual
  ADF verdict and the flag `NON-STANDARD t — residual I(1)`.
* **Step 2 (ECM)** — report `b0 = −a`, `b1`, and the `t` on `z(-1)` **against the ECM-form critical value**,
  which is the test that matters and which the data **fail**.
* **Spec (e) — MODEL BASIS. NEW, and the only specification that can change a compiled number.** All five
  `iad` legs demeaned by their own sample means (after restoring `meta.demean_values`), cumulated; `ln_m`
  **HP1600-detrended** (which per `:3309`/`:3324` *is* the model's treatment of the import level); **no
  deterministic trend**; β = 1 imposed **and** free; ECM on the resulting EC term. This pass measures
  **`b₀ = 0.1100 (t −3.48)`, `b₁ = 0.0812` — 2.29× the compiled `b0_m_ne = 0.0480`**, and ADF −0.95 on the
  model's own EC term.
* **One-step D3-broken control**, basis (a1) only, printing both the as-coded recoveries and the corrected
  ones, the latter labelled `NOT AN ESTIMATE OF gamma`.

Three standalone diagnostics, printed once: the **HP-absorption regression test** (a refutation record —
expect ≈1.66, `R² ≈0.974`; if it ever returns ≈1.0 with `R² > 0.99`, re-open §4.2); the **demeaning audit**
(`meta.demean_values`, each leg's sample mean, `mean dln_m − mean iad_data`, **and the invariance table of
§5** — the point is that D4 changes nothing with a trend); and the **model-vs-estimator `iad` gap**
(`max|iad_a1 − iad_a2|`, its date, `corr`).

### 7.4 Assert-vs-report discipline

**ASSERT — data-integrity preconditions only. Eight, and no more.**

| # | assert |
|---|---|
| A1 | all inputs exist and load |
| A2 | the re-derived I-O machinery reproduces the **committed** `io_bridge_coefficients.csv`, incl. `w_nm_m = 0.171851`, to `<1e-6` |
| A3 | `va_j + μ_j + tax_j = 1` to `<1e-6` **for the `C` column only**; REPORT the `G`/`GFCF`/`X` residuals (0.052 / 0.058 / 0.030) |
| A4 | `max abs(s_gap_proxy) < 0.5` and `std(s_gap_proxy) < 0.2` — **units** precondition (measured 0.21356 / 0.05652). It cannot catch the error that actually occurred, which was the **sign** |
| A5 | `N` identical across bases — **but if a `dln_ib_m` series shortens the union mask, REPORT and continue; A5 must not abort the run** (E-5.3) |
| A6 | output-path guard (below) |
| A7 | every normalised basis satisfies `abs(RECOMBINED − 1) < 1e-12` |
| A8 | `meta.demean_values` exists **and** `abs(mean(E.dln_c)) < 1e-6` **and** `abs(mean(E.dln_ib)) < 1e-6` |

**v1's A8 ("basis (a1) reproduces `results_imports.txt` to `<1e-4`") stays DELETED as an assert** and becomes
the **VINTAGE ROW**: it cannot pass across three live vintages (§4.6).

**The sign guard is a NAMING discipline, not an assert** (E-6). In every affected estimator, immediately
after load:

```matlab
s_gap_model = -D.s_gap_proxy;   % TWI up = APPRECIATION -> model s_gap up = DEPRECIATION
                                % (estimate_rer_commodity.m:9-12). NEVER use s_gap_proxy below this line.
```

and print every RER coefficient `/100` labelled `[model convention, dimensionless]`.
`corr(s_gap_proxy, dln_pcom)` is **printed as context, never asserted** — its value flips under an alignment
error (`REVIEW_econometrics` measures −0.194 under an independent alignment against an implied +0.23), so it
cannot guard.

**Hard I/O contract.** MAY write **only** `data/pac_blocks/results_iad_basis_experiment.{txt,mat}` and
`data/import_content_au.csv`. MUST NOT write `results_imports*`, `io_bridge_coefficients.csv`,
`trade_price_data.mat`, or **anything under `dynare/`**. **MUST NEVER touch `dynare/estimation_data.mat`**
— gitignored and unrecoverable. Enforce in code:

```matlab
FORBIDDEN = { 'estimation_data.mat', 'estimation_meta.mat', 'nairu_bar.mat', ...
              'results_imports.txt', 'results_imports.mat', 'results_imports_dl.txt', ...
              'results_imports_dl_precovid.txt', 'results_imports_dl_precovid.mat', ...
              'io_bridge_coefficients.csv', 'trade_price_data.mat' };
OUTPUTS   = { OUT_TXT, OUT_MAT, OUT_CSV };
for k = 1:numel(OUTPUTS)
    [~,nm,ex] = fileparts(OUTPUTS{k});
    assert(~any(strcmpi([nm ex], FORBIDDEN)), 'ABORT: output %s is on the protected list', OUTPUTS{k});
    assert(isempty(strfind(OUTPUTS{k}, [filesep 'dynare' filesep])), 'ABORT: refuses to write under dynare/');
end
```

---

## 8. The `.mod` blocks — MAIN-SESSION-ONLY

> **An agent NEVER edits `au_pac.mod`.** Every OLD block below is reproduced **verbatim** (em-dashes, tabs
> and all) and was verified this pass by `python3` `str.count` against **both** the working tree
> (`model-sha1 83f4a59f…`) **and** `git show HEAD:dynare/au_pac.mod`. **All fourteen counts = 1 in both.**

| block | site | worktree | HEAD |
|---|---|---|---|
| T0-a | `:1821-1826` | **1** | **1** |
| T0-b | `:3313-3314` | **1** | **1** |
| T0-c | `:1835` | **1** | **1** |
| T0-d | `:1827-1832` | **1** | **1** |
| T0-e | `:1842-1846` | **1** | **1** |
| T0-f | `:1838` | **1** | **1** |
| T0-g | `:3318` | **1** | **1** |
| T1a-A (`iad` equation) | `:3316` | **1** | **1** |
| T1a-B (`iad_e` equation — must NOT change) | `:3320` | **1** | **1** |
| T1a-C1 (C4 comment) | `:1711` | **1** | **1** |
| T1a-C2 (C4 comment) | `:1720` | **1** | **1** |
| T1a-C3 (C4 comment) | `:3517` | **1** | **1** |
| declaration anchor `"\tomega_m_imp\n"` | `:449` | **1** | **1** |
| T3-9 stale literal `m_ib (=0.670678,` | `:1714` | **1** | **1** |

### 8.1 TIER 0 — comment corrections. The model must be bit-identical afterwards.

**T0-a — the falsified declaration.** OLD (verbatim; note the em-dash):
```
// Non-energy import IAD weights (import-CONTENT coefficients, NOT shares — need not sum to 1).
w_iad_ne_c  = 0.193;
w_iad_ne_ib = 0.276;
w_iad_ne_ih = 0.161;
w_iad_ne_g  = 0.106;
w_iad_ne_x  = 0.337;
```
NEW (**values UNCHANGED**):
```
// Non-energy import IAD weights = wp1044 (Dubois et al., May 2026, references/FR-BDF-update.pdf) Eq (106)
// contents, VERBATIM, minus the IG leg (0.205) which AUSPAC does not read. They ARE import contents; the
// previous comment here ("import-CONTENT coefficients, NOT shares -- need not sum to 1") recorded AUDIT L7
// (2026-06-11, research/MODEL_HISTORY_AND_FINDINGS.md:478) and was correct about the NOUNS. It is wrong
// about the SLOT. wp1044 builds a LEVEL index D_MO = Sum_j mu_j*D_j (Eq 106) and takes its LOG-DIFFERENCE
// (Eq 109), so its effective coefficient on dln D_j is the self-normalising share mu_j*D_j / Sum_k mu_k*D_k,
// which sums to 1 BY CONSTRUCTION OF THE INDEX -- not by any claim that Sum_j mu_j*D_j = M (the level
// mismatch is absorbed by the free constant beta0 = 4.70 in Eq 108). Proof of the reading from the source
// itself: Eq (109) constrains the coefficient to one "in order to satisfy the balanced growth path
// condition", which is coherent only if Delta d_MO = Delta ybar on a BGP; under a log-sum reading it would
// be 1.278*Delta ybar and the restriction would violate the condition it states.
// `iad` at :3316 instead applies mu_j DIRECTLY to (dln_j - g_j), i.e. Sum_j mu_j*dln D_j, which equals
// dln(Sum_j mu_j*D_j) only if all mu_j are equal. They span 0.106-0.337.
// MEASURED CONSEQUENCE: under a uniform +1% in every demand component (mining recombination included)
// `iad` = 1.051580 against beta_m_ne = 1.00, while the energy twin gives 0.056530 against beta_m_e = 1.00
// (a 17.69x UNDER-response). The two errors cancel to a total dln_m elasticity of 1.001828, which is why
// every aggregate check passed. COMPOSITION is wrong: the implemented consumption leakage inside w_m*dln_m
// is 0.042481 pp of GDP per 1% of C -- 35.1% of the 0.121000 these very contents imply.
// VALUES BELOW ARE UNCHANGED pending the basis experiment (data/pac_blocks/iad_basis_experiment.m).
// ANY FIX MUST MOVE BOTH TWINS IN THE SAME COMMIT: correcting non-energy alone takes the GDP-E closure
// error from -0.042% to +1.085%, i.e. WORSE (Sum_j w_j - w_m = 1.000000 exactly, so the expenditure
// identity closes iff the import elasticity is 1).
// AUDIT 2026-08-04, research/model_build/accounting_identities/w_iad_audit_2026-08-03/IAD_AUDIT_v2.md sec 2.
w_iad_ne_c  = 0.193;
w_iad_ne_ib = 0.276;
w_iad_ne_ih = 0.161;
w_iad_ne_g  = 0.106;
w_iad_ne_x  = 0.337;
```

**T0-b — the mining "import-heavy" claim.** OLD (verbatim; the two leading tabs are real):
```
	// Non-energy IAD (import-weighted absorption of demand). Mining capex is import-heavy: strip it from the generic
	// dln_ib term and route the sole mining channel via omega_m_imp*w_ib_m*dln_ib_m.
```
NEW:
```
	// Non-energy IAD (import-weighted absorption of demand). Mining capex is routed on its OWN import content
	// (omega_m_imp) rather than the generic dln_ib coefficient: strip it from the generic dln_ib term and route
	// the sole mining channel via omega_m_imp*w_ib_m*dln_ib_m. NB the previous wording here ("Mining capex is
	// import-heavy") is FALSE on the compiled parameters: omega_m_imp = 0.174 < w_iad_ne_ib = 0.276, so holding
	// total dln_ib fixed a shift toward mining LOWERS iad by w_ib_m*(0.174-0.276) = -0.02142 per 1%. Corroborated
	// on AU data: omega_m_imp = 0.174 sits BELOW the AU private-GFCF import content 0.2263 (ABS 5209 I-O, derived
	// 2026-08-03). (A rise in dln_ib_m with non-mining unchanged still raises iad by +omega_m_imp*w_ib_m = +0.0365
	// -- the netting is CORRECT; the falsified claim is the RELATIVE content.) The generic coefficient is read as
	// the NON-MINING content, which is what wp1044 measures (France's I_B is essentially all non-mining) and what
	// this strip-and-route structure asserts. omega_m_imp itself is CALIBRATED with no reproducing artefact and is
	// load-bearing at :1727 (phi_mcapex_dom), so it must not be rescaled here.
	// AUDIT 2026-08-04, research/model_build/accounting_identities/w_iad_audit_2026-08-03/IAD_AUDIT_v2.md sec 2.4.
```

**T0-c — the `gamma_m_ne` rationale. Value unchanged.** OLD (verbatim, one line):
```
gamma_m_ne = -0.40;     // relative-price elasticity (calibrated; AU can't identify it)
```
NEW:
```
gamma_m_ne = -0.40;     // relative-price elasticity. CALIBRATED-DISCLOSED as a STABILITY-MOTIVATED
                        // CONSERVATIVE FLOOR -- not as "AU can't identify it", and not as a midpoint.
                        // (i) results_imports_dl.txt's annotation "gamma WRONG-SIGNED (+) -> AU cannot identify
                        // relative price" is FALSE: it is a REPORTING error, not a sign. The recovery needs a
                        // /100 (percent-class LHS on a FRACTION-class s_gap_proxy, prepare_trade_price_data.m:163)
                        // and a SIGN FLIP (s_gap_proxy up = AUD APPRECIATION; model s_gap up = DEPRECIATION -- the
                        // convention is written down at estimate_rer_commodity.m:9-12 and the trade estimators
                        // never apply it). Corrected, EVERY AU estimate is RIGHT-signed.
                        // (ii) Identification nonetheless FAILS, for a better reason: ln_m and ln_d_iad are NOT
                        // cointegrated (Step-1 residual/penratio ADF -1.31 const+trend; Step-2 ECM t on z(-1)
                        // = -1.98 against a Banerjee/MacKinnon 5% cv near -3.5..-3.8), so every Step-1 t-ratio is
                        // non-standard; HAC(NW8) on the production spec gives t = +1.58.
                        // (iii) The MAGNITUDE is not pinned and this value is a FLOOR, not a centre. Levels
                        // coefficients on a STATIONARY regressor are attenuated: with rho(s_gap) = 0.7846
                        // (half-life 2.4q) against an import half-life ~14q at b0 = 0.048, the attenuation factor
                        // is b0*rho/(1-(1-b0)*rho) = 0.1488 (6.7x). The production levels read -0.54 therefore
                        // implies roughly -3.6 unattenuated, and every unattenuated ADL/ECM read on AU data is
                        // LARGER in magnitude than 0.40 (measured -0.60 to -6.6 across specifications, several on
                        // statistically meaningless denominators -- NO INTERVAL IS QUOTABLE). -0.40 is retained
                        // because tripling |gamma_m_ne| triples the FX->trade->yhat->Taylor loop gain in a model
                        // with 0.0396% of HYBRID band left (check_bk.m:92-108). For reference, wp1044's own
                        // non-energy relative-price elasticity is beta1 = 1.05 with s.e. 1.16 -- insignificant in
                        // France too, on a different regressor (p_X - p_MO, not the RER).
                        // See research/model_build/accounting_identities/w_iad_audit_2026-08-03/IAD_AUDIT_v2.md sec 4.3-4.4.
```

**T0-d — the energy twin. Values unchanged.** OLD (verbatim; note the em-dash):
```
// Energy import IAD weights (wp1044 Eq 107 — small for AU)
w_iad_e_c   = 0.027;
w_iad_e_ib  = 0.007;
w_iad_e_ih  = 0.001;
w_iad_e_g   = 0.009;
w_iad_e_x   = 0.014;
```
NEW:
```
// Energy import IAD weights = wp1044 Eq (107) contents, VERBATIM, minus the CG leg (0.008). NB the value
// mapped to dln_g below (0.009) is wp1044's IG coefficient, not its CG coefficient (0.008) -- the non-energy
// twin maps the same model variable dln_g to CG (0.106) correctly, so the two twins read two different source
// columns. Immaterial in magnitude; recorded because it is a transcription slip.
// SAME SLOT DEFECT AS THE NON-ENERGY TWIN (see :1821 and IAD_AUDIT_v2.md sec 2.2), AND FAR LARGER HERE:
// under a uniform +1% in every demand component, with mining capex stripped and no add-back (:3320),
// iad_e = 0.056530 against beta_m_e = 1.00 imposed at :1843, and iad_e enters dln_m_e at :3370 with a
// LITERAL UNIT COEFFICIENT -- a 17.69x UNDER-response, i.e. beta_m_e's imposed unit elasticity is nullified.
// This partly cancels the non-energy twin's +5.2% OVER-response, which is why the aggregate dln_m elasticity
// is 1.001828 and no aggregate check ever caught either. THE TWO TWINS MUST BE CORRECTED IN THE SAME COMMIT.
// An AU energy/non-energy content split IS derivable in-repo: Table 2's P6 row of data/io_tables_australia.xlsx
// is indexed BY PRODUCT, so energy products are identifiable by IOIG code 601/701/1701 (first cut 2026-08-04:
// mu_e_c ~ 0.003; energy = 65,914/589,795 = 11.18% of total imports). It is subject to the same frame and
// mu_ih limits as the non-energy re-basing and is NOT promotion-grade. The re-LINEARISATION, by contrast,
// needs no AU data at all.
w_iad_e_c   = 0.027;
w_iad_e_ib  = 0.007;
w_iad_e_ih  = 0.001;
w_iad_e_g   = 0.009;
w_iad_e_x   = 0.014;
```

**T0-e — the energy ECM header: a false claim and an undisclosed sign flip. Values unchanged.**
OLD (verbatim):
```
// Energy import ECM (5% of imports; no AU split)
beta_m_e   = 1.00;
gamma_m_e  = -0.19;
b0_m_e     = 0.11;
b1_m_e     = 0.38;
```
NEW:
```
// Energy import ECM (5% of imports by w_m_e). The parenthetical "no AU split" previously here is FALSE: an
// AU energy/non-energy split IS derivable from data/io_tables_australia.xlsx (Table 2's P6 row is indexed by
// PRODUCT; IOIG 601/701/1701 give energy = 11.18% of total imports, derived 2026-08-04). w_m_e = 0.05 is an
// ABS 5368 merchandise-trade share and is a DIFFERENT concept from the I-O content share -- the divergence is
// a register item (T3-8), not an asserted error.
// PROVENANCE, checked line by line against wp1044 (references/FR-BDF-update.pdf) 2026-08-04:
//   beta_m_e  = 1.00  == Eq (110)'s literal unit coefficient on d_MNRJ.                        OK
//   gamma_m_e = -0.19 == Table 3.8.6 beta0.                                                    OK
//   b0_m_e    = +0.11 == Table 3.8.7 beta2 = -0.11 under AUSPAC's m_e_gap = target - level.    OK
//   b1_m_e    = +0.38 vs Table 3.8.7 beta1 = -0.38 on Delta m_NRJ,t-1 in Eq (111).             *** SIGN FLIP ***
// The AR(1) has no convention flip to absorb the sign: :3370 uses it as "+ b1_m_e*dln_m_e(-1)", so a DAMPING
// term is compiled as an AMPLIFYING one. The cumulative response of dln_m_e to iad_e is 1/(1-0.38) = 1.613 as
// compiled against 1/(1+0.38) = 0.725 at the source value -- 2.2x, on the same leg any IAD renormalisation
// moves. Dynamic consequence NOT MEASURED. This is an ESTIMATION decision for the human and must NOT be
// bundled into a renormalisation commit (it would make an eigenvalue move un-attributable against the 0.0396%
// of HYBRID band left, check_bk.m:92-108). Register T3-7.
// Note also: wp1044 Eq (111) puts 1.26 (Table 3.8.7 beta0) on Delta d_MNRJ where :3370 puts a literal 1, with
// an explicit (1-beta0-beta1)*Delta ybar BGP-restoring term AUSPAC omits (coherent in deviation form).
// See research/model_build/accounting_identities/w_iad_audit_2026-08-03/IAD_AUDIT_v2.md sec 1 item 13, sec 6.4.
beta_m_e   = 1.00;
gamma_m_e  = -0.19;
b0_m_e     = 0.11;
b1_m_e     = 0.38;
```

**T0-f — `b0_m_ne`'s over-claimed t-statistic. Value unchanged.** OLD (verbatim, one line):
```
b0_m_ne    =  0.0480;   // EC speed (PROMOTED 2026-07-24 fix-fleet A1: corrected A2304098T SA series, t=-2.01 N=126;
```
NEW:
```
b0_m_ne    =  0.0480;   // EC speed. CALIBRATED-BY-OLS, not "estimated and significant" (PROMOTED 2026-07-24
                        // fix-fleet A1: corrected A2304098T SA series; N=126 at the time, 131 on the 2026Q1
                        // vintage). The cited t=-2.01 is the STEP-2 ECM statistic on z(-1), whose null
                        // distribution under NO COINTEGRATION (Banerjee/Boswijk) has a 5% cv near -3.5..-3.8,
                        // NOT -1.96: at -2.01 (replicated -1.98, 2026-08-04) it FAILS TO REJECT no
                        // cointegration, and ln_m/ln_d_iad are not cointegrated in any specification tested
                        // (IAD_AUDIT_v2.md sec 4.4). The model-basis re-estimation -- all five iad legs
                        // demeaned as :3316 demeans them, ln_m HP1600-detrended as :3309/:3324 imply, no
                        // deterministic trend -- returns b0 = 0.1100 (t -3.48), i.e. 2.3x this value; that
                        // discrepancy is OPEN and is not resolved by this comment. Register Leg-E / T3.
```

**T0-g — the energy IAD equation comment.** OLD (verbatim; leading tab is real):
```
	// Energy IAD (strip mining capex; no energy-good import content).
```
NEW:
```
	// Energy IAD (strip mining capex; mining capex is capital equipment asserted to have no energy-good import
	// content -- documentation/_provenance/paper_redraft/4-8-trade.md:61). Because there is no add-back, the
	// energy content of business investment this equation carries is w_iad_e_ib*w_ib*(1-w_ib_m), i.e. wp1044's
	// 0.007 is read as the NON-MINING content (which is what France measures), NOT as an AU aggregate to be
	// restated. That reading is deliberate, matches the non-energy twin's :3313 structure, is the RULE adopted
	// at IAD_AUDIT_v2.md sec 2.4, and it fixes N_iad_e = 0.0209289.
```

### 8.2 TIER 1a — the D1 fix (promotion candidate; behind the §6.3 gates)

**Derive the `κ` in the `.mod`; do not type literals.** This follows the head commit's own "weight-system
closure by construction" doctrine and is **required**, not stylistic: hand-typed 6-dp literals close the
recombination only to `~2.5e-07`, which a `1e-9` Check-H assert would fail. Derived, it closes to
`1.000000000000`. Ordering is feasible: `w_c … w_m` are assigned at `:1588-1598` and `w_ib_m` at `:1728`,
all **before** `:1822`.

Shape (**RULE-NM — only the ten `mu_iad_*` literals are typed**; the `κ` values shown for reference only):

```
// Contents (wp1044 Eq 106/107, verbatim). These are NON-MINING contents (France's I_B is essentially all
// non-mining); mining capex carries its own AU content omega_m_imp. The KAPPA below are DERIVED, never typed.
mu_iad_c = 0.193; mu_iad_ib = 0.276; mu_iad_ih = 0.161; mu_iad_g = 0.106; mu_iad_x = 0.337;
mu_iad_e_c = 0.027; mu_iad_e_ib = 0.007; mu_iad_e_ih = 0.001; mu_iad_e_g = 0.009; mu_iad_e_x = 0.014;
N_iad_ne = mu_iad_c*w_c + mu_iad_ib*w_ib*(1-w_ib_m) + omega_m_imp*w_ib*w_ib_m
         + mu_iad_ih*w_ih + mu_iad_g*w_gc + mu_iad_x*w_x;              // = 0.2543554000
N_iad_e  = mu_iad_e_c*w_c + mu_iad_e_ib*w_ib*(1-w_ib_m)
         + mu_iad_e_ih*w_ih + mu_iad_e_g*w_gc + mu_iad_e_x*w_x;        // = 0.0209289000
w_iad_ne_c   = mu_iad_c *w_c /N_iad_ne;      // 0.417329
w_iad_ne_ib  = mu_iad_ib*w_ib/N_iad_ne;      // 0.141062
w_iad_ne_ih  = mu_iad_ih*w_ih/N_iad_ne;      // 0.037978
w_iad_ne_g   = mu_iad_g *w_gc/N_iad_ne;      // 0.083348
w_iad_ne_x   = mu_iad_x *w_x /N_iad_ne;      // 0.331229
s_iad_ne_ibm = omega_m_imp*w_ib/N_iad_ne;    // 0.088931
w_iad_e_c    = mu_iad_e_c *w_c /N_iad_e;     // 0.709545
w_iad_e_ib   = mu_iad_e_ib*w_ib/N_iad_e;     // 0.043481
w_iad_e_ih   = mu_iad_e_ih*w_ih/N_iad_e;     // 0.002867
w_iad_e_g    = mu_iad_e_g *w_gc/N_iad_e;     // 0.086005
w_iad_e_x    = mu_iad_e_x *w_x /N_iad_e;     // 0.167233
```

**T1a-A — the one equation edit.** Same variables read ⇒ **no new graph edge**. OLD (verbatim; the leading
tab is real):
```
	iad =  w_iad_ne_c * (dln_c - g_c) + w_iad_ne_ib * ((dln_ib - g_ib) - w_ib_m * dln_ib_m) + w_iad_ne_ih * (dln_ih - g_ih) + w_iad_ne_g * (dln_g - g_g) + w_iad_ne_x * (dln_x - g_x) + omega_m_imp * w_ib_m * dln_ib_m;
```
NEW:
```
	iad =  w_iad_ne_c * (dln_c - g_c) + w_iad_ne_ib * ((dln_ib - g_ib) - w_ib_m * dln_ib_m) + w_iad_ne_ih * (dln_ih - g_ih) + w_iad_ne_g * (dln_g - g_g) + w_iad_ne_x * (dln_x - g_x) + s_iad_ne_ibm * w_ib_m * dln_ib_m;
```

**T1a-B — the energy equation is UNCHANGED in shape.** `:3320` needs **no edit**; only the assignments move.
(Its count is recorded above so the main session can verify it did not change.)

**T1a-C — three C4 comments become false and must move in the same commit.** OLD fragments, each
**count = 1**:
```
// contribution to exactly zero (only the import leg omega_m_imp*w_ib_m*dln_ib_m in `iad` survived). The 115-product
```
```
// partially offsets; net mining leakage into `iad` stays exactly omega_m_imp, unchanged). NB the sign nets out
```
```
	// offsets -- no double-count, and the `iad` import leg (omega_m_imp*w_ib_m*dln_ib_m) is untouched. dln_ib_m's
```
NEW (respectively):
```
// contribution to exactly zero (only the import leg s_iad_ne_ibm*w_ib_m*dln_ib_m in `iad` survived). The 115-product
```
```
// partially offsets; net mining leakage into `iad` is s_iad_ne_ibm*w_ib_m, i.e. omega_m_imp RENORMALISED by
// N_iad_ne -- the IMPLIED mining-capex import content is 0.14948, against omega_m_imp = 0.174 itself and against
// the 0.29245 the pre-2026-08 unnormalised `iad` implied, so the renormalisation moves it TOWARD omega_m_imp.
// The C4 decomposition is therefore no longer reproduced EXACTLY by the two blocks jointly. phi_mcapex_dom is
// untouched (Check H (d), check_weight_closure.py:237). NB the sign nets out
```
```
	// offsets -- no double-count, and the `iad` import leg (s_iad_ne_ibm*w_ib_m*dln_ib_m, = omega_m_imp renormalised
	// by N_iad_ne; implied content 0.14948 vs omega_m_imp 0.174) is untouched by C4. dln_ib_m's
```

**Declarations.** `s_iad_ne_ibm`, `mu_iad_*`, `mu_iad_e_*`, `N_iad_ne`, `N_iad_e` must be added to the
parameter list. `omega_m_imp` **keeps its value** — load-bearing at `:1727`.

### 8.3 Check H sub-checks

Assert the **recombined normalisation invariant** on both twins at `1e-9`, plus a back-out assert that
`w_iad_ne_j·N_iad_ne/w_j` reproduces the recorded `mu_iad_j` to `1e-9`:

```
| w_iad_ne_c + w_iad_ne_ib*(1-w_ib_m) + s_iad_ne_ibm*w_ib_m + w_iad_ne_ih + w_iad_ne_g + w_iad_ne_x - 1 | < 1e-9
| w_iad_e_c  + w_iad_e_ib *(1-w_ib_m)                       + w_iad_e_ih  + w_iad_e_g  + w_iad_e_x  - 1 | < 1e-9
```

**Label it: "normalisation invariant of the TRUNCATED wp1044 level index — and, in AUSPAC, the GDP-E
closure condition, since `Σ_j w_j − w_m = 1.000000` exactly."** Never "shares of imports sum to 1". Note
that the exactly-1 target is **AUSPAC's own** closure requirement, not wp1044's (whose Eq 111 puts 1.26 on
`Δd_MNRJ`, implying `0.95·1 + 0.05·1.26 = 1.013` for a fully faithful transcription). Bumps Check H's
sentinel count.

---

## 9. Verification protocol for the main session

**Serial. Never concurrent** — the gate scripts share `dynare/au_pac/`.

**Phase 0 — measurement only (safe now).**
`matlab -batch "run('/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/iad_basis_experiment.m')"`.
Verify with `git status --porcelain` before and after; only the three permitted paths may appear.

| check | expectation | if it fails |
|---|---|---|
| A1–A8 | pass | STOP; the harness is wrong |
| A4 (`s_gap_proxy` units) | passes comfortably (0.21356 / 0.05652) | every γ is 100× wrong — abort |
| A8 (`estimation_data` still demeaned) | passes | basis (a2)'s add-back is a double-add — respecify |
| HP-absorption regression test | ≈1.66, `R² ≈0.974` | if ≈1.0 with `R² > 0.99`, §4.2's refutation is overturned — **re-open the whole of §4** |
| D4 invariance table | γ / β / `b0` / `b1` identical across as-coded and D4-corrected in every trend-inclusive spec | if they differ, §5 is wrong — re-open |
| spec (e) `b₀` | ≈0.110 against the compiled 0.0480 | this is the finding, not a failure |
| every normalised basis `RECOMBINED = 1` | to 1e-12 | arithmetic error |
| VINTAGE ROW | `results_imports.txt` **will not** reproduce | REPORT; three live vintages (§4.6) |

**Rollback:** any write outside the three permitted paths ⇒ `git checkout --` and void the run.
`dynare/estimation_data.mat` is **unrecoverable** — if it is touched, stop everything.

**Phase 1 — Tier 0 (T0-a … T0-g), values unchanged.**
```
python3 dynare/aux/check_structural_claims.py
python3 dynare/aux/check_prose_staleness.py --all
matlab -sd dynare -batch "check_bk_var"
```
**The model must be bit-identical:** `check_bk_var_report.txt` must reproduce the committed `max|eig|` to
every printed digit. Any eigenvalue change ⇒ a comment edit touched code; revert and re-diff.

**Phase 2 — HARD GATES, all three required before Tier 1a.**
(a) register §1.-4 root-displacement analysis — which now has a named mechanism to analyse:
`m_gap → tb_gap → nfa_gdp → s_gap` via `alpha_s_nfa`, into the same `beta_uip` jumper the band guards.
(b) a **human ruling on `b1_m_e`** (stop 2). (c) a **human ruling on the `IG` leg** (R-6) so one vector
lands, not two.

**Phase 3 — Tier 1a, iff Phase 0 is clean and Phase 2 is done.** Apply the derived-`κ` block for **both
twins**, T1a-A, the three T1a-C comments, the declarations and the Check-H sub-checks. Then, in order:
```
matlab -sd dynare -batch "check_bk_var"
matlab -sd dynare -batch "check_bk"
DYN_FLAGS="-DREGIME=1" matlab -sd dynare -batch "check_bk"
python3 dynare/aux/check_weight_closure.py
python3 dynare/aux/check_structural_claims.py
matlab -batch "addpath('dynare/paper'); export_model_object"      # AFTER a compile
matlab -sd dynare -batch "check_gn_residuals"                      # from repo root per its own requirement
matlab -batch "run('research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_run.m')"
bash dynare/aux/check_tier3_sync.sh                                # clean tree required
matlab -sd dynare -batch "repin_irf"                               # SET THE VINTAGE ENV VAR
matlab -sd dynare -batch "derive_nominal_pins"
matlab -sd dynare -batch "derive_supply_pins"
matlab -sd dynare -batch "irf_uncertainty_bands"
```

| criterion | pass |
|---|---|
| REGIME=0 BK | PASS; unit-root count unchanged |
| HYBRID BK | PASS **without widening the band**; report `max\|eig\|` to 9 dp and displacement as % of level |
| full-MCE BK | PASS |
| Check H | all sub-checks, incl. the two normalisation invariants and the `mu` back-out |
| Check E | no new findings |
| `check_gn_residuals` | GN identity holds |
| Tier-3 sync | 10/10 |
| `derive_*_pins` | no `error()` |
| aggregate elasticity | print it: **1.000000** (was 1.001828) — AUSPAC's own closure target, not wp1044's |
| `eps_i` `yhat_au` trough | record vs `−0.377% @Q8`; if `\|Δ\|/0.377 > 0.15`, invoke stop 4 — and diagnose it as a **belief/FX** effect, since `yhat_au` has no import leg |
| `std(sd_gap)` | record; **predicted to fall**, bounded by the 0.859 residual (§2.4) |

**Rollback triggers:** HYBRID displacement `> +0.04%` of level ⇒ revert immediately, do **not** widen
(`check_bk.m:100`); unit-root count changes ⇒ revert; `derive_*_pins` `error()`s ⇒ revert; Check H fails ⇒
the derivation is arithmetically wrong; Tier-3 < 10/10 ⇒ revert and diagnose first.

**Phase 3′ — Tier 1a′ (`IG` leg), separate commit, full battery.** Only if the human rules it in and it was
not folded into Phase 3. It adds a variable reader — the exact class that displaced the HYBRID root twice
on 2026-08-02 — and it rescales every `κ` by 0.968768.

**Phase 4 — paper.** Fix `make_rdp_decompositions.m`'s three Block-8 defects first, then regenerate, then
`documentation/rdp/build.sh` and **check the exit status** — the paper can silently fail to build.

**Phase 5 — record.** Update `IAD_MEMO.md` and `register_entry_draft.md` **against this file**, carrying the
six corrections they inherit (the 74.8% headline, the `μ_x = 0.1611` pairing, the IRF mechanism, the γ
column, the D4 framing, the `N_iad_ne` value). **Leave the tree dirty. The human commits.**

---

## 10. Provenance of every number

| number | source |
|---|---|
| all parameter values | `python3 dynare/aux/model_facts.py <name>` at model-sha1 `83f4a59f…`, `--check` FRESH `[stated]` |
| wp1044 Eqs (106)–(111), Tables 3.8.1/3.8.4–3.8.7, the BGP sentence; wp736 Eqs (70)/(72)/(73) | `references/FR-BDF-update.pdf`, `references/wp736.pdf` via `pdftotext` — read first-hand by both technical reviewers `[stated, verbatim]` |
| `1.051580`, `0.056530`, **`1.001828`**, `0.952827`, `17.69×`, `Σw_j − w_m = 1.000000`, **`N_iad_ne = 0.2543554000`**, **`N_iad_e = 0.0209289000`**, the T1a/T1b `κ` vectors, the leakage table, `0.859034`/`0.549479`, `35.1%`/`82.1%`, `86.2%`, `0.14948`/`0.29245`, the IG rescale `0.968768`, the GDP-E error column | exact-rational arithmetic on `model_facts` values, **this pass** `[stated, computed]`; the status-quo figures independently reproduced by all three reviewers |
| AU contents `μ_c 0.1708`, `μ_g 0.0557`, `μ_GFCF,priv 0.2263`, `μ_GFCF,govt 0.1968`, `μ_x 0.1396/0.1611`; the institutional-sector GFCF split | `io_import_content_derive.py`, self-validating `leak_C = 0.171851` against `io_bridge_coefficients.csv` `[stated, computed]` |
| AU **energy** contents; `P6` total **589,795**; energy **65,914 = 11.18%**; `P6` is Table 2 **row 127**, indexed by product | `REVIEW_provenance` §4.1, **independently re-derived this pass** from `data/io_tables_australia.xlsx` with `openpyxl` `[stated, computed]` |
| `dln_c_mean 0.75962572`, `dln_ib_mean 1.24296503`, both series mean 0, `iad_raw − iad = 0.489666` with sd `2.7e-16` | `dynare/estimation_meta.mat` / `estimation_data.mat`, read directly this pass `[stated, computed]` |
| Step 1 `s_gap +54.082 (t +3.19)` ⇒ γ `−0.5408`; `+boom −0.5558`; `trend +0.9669 (t +42.21)`; HAC(NW8) `t +1.58`; Step 2 `b0 0.0461 (t −1.98)`, `b1 0.0773`; `s_gap` lag-1 `−0.6506`, lag-2 `−0.6084` | this pass's independent Python replication, N = 132 `[stated, computed]` |
| the D4 invariance table; β-free `+1.8351`; no-trend `3.1591 → 1.5385`; γ no-trend `−0.1910 → −0.4472`; `R²(ln_d_iad~1,t)` `0.8718 → 0.9702` | this pass `[stated, computed]`; agrees with `REVIEW_econometrics` §2 on every verdict |
| spec (e) `b₀ = 0.1100 (t −3.48)`, `b₁ = 0.0812`; β-free `β̂ = 0.1350`, `b₀ = 0.2884` | this pass `[stated, computed]`; `REVIEW_econometrics` 0.1088 / +3.50 |
| HP-absorption `+1.6635 (se 0.1273), R² 0.9743` / `+3.1354` | this pass `[stated, computed]`; corroborated 1.6442 / 1.6778 / 1.6815 |
| ADF `ln_m −2.50`, `ln_d_iad −2.28`, `penratio −1.31`, model-basis `−0.95`, `s_gap −4.72` | this pass `[stated, computed]` |
| `ρ(s_gap) = 0.7846`, attenuation `0.1488` (6.7×); unattenuated `a₃/b₀` reads `−0.60 … −6.61` | this pass `[stated, computed]`; the analytic formula is `REVIEW_econometrics` §4.3 |
| `s_gap_proxy` n = 225, sd 0.05652, max|·| 0.21356 | this pass `[stated, computed]` |
| the `dln_m` reader set; `ln_Q` has no import leg; `alpha_s_nfa` live in both branches | `dynare/au_pac.mod` `:2778`, `:2388`, `:3194`, `:3456`, `:3476`, `:3490`, `:3510`, `:3522`, `:3176`/`:3182`, `:3197`, `:2398`, `:2313`, `:2360`, `:3032` — traced this pass `[stated]` |
| `m_ib = 0.660878871958`, `phi_mcapex_dom = 0.5458859482373081` | `model_facts` `[stated]` — against `au_pac.mod:1714`'s stale `0.670678` |
| the six false-provenance lines; the one false "higher import content" line; the ten dead `build_io_bridge.py` citations | `grep -rn`, each line opened and read this pass `[stated]` |
| the `omega_pc` orphan table | `REVIEW_provenance` §4.4, nine files read directly `[stated]` |
| all fourteen exact-substring counts (worktree **and** `HEAD`) | `python3` `str.count` this pass `[stated, computed]` |
| `std(sd_gap) 2.0692`, `eps_m_ne 16.9%`, `eps_pcom 23.5%`, G1 β 53.2%, `G1c 0.2782`, `G1x 0.3185`, G2 shut-off 2.2750, L1 β 0.7515 | `research/model_build/accounting_identities/sd_gap_2026-08-03/SD_GAP_MEMO.md` `[stated]` |
| HYBRID slack `0.000430 = 0.0396%`, `max\|eig\| 1.087599179`, `1/beta_uip = 1.086956522`, the standing prohibition | `dynare/gates/check_bk.m:92-108`, read this pass `[stated]` |
| `eps_i yhat_au −0.377% @Q8` | `dynare/pins/CURRENT_IRF_PINS.txt:9` (2026-08-03) `[stated]` |
| `μ_ih` for Australia | **does not exist and is not derivable in-repo** — institutional-sector GFCF columns only `[stated]` |
| the dynamic consequence of the `b1_m_e` sign flip | **not measured** `[assumed-absent]` |
| the cause of `IAD_AUDIT.md`'s `−0.317` γ column | **unresolved** — `REVIEW_econometrics`' `s_gap`-lag diagnosis does not reproduce in my hands `[assumed-absent]` |
| the effect of Tier 1a on `std(sd_gap)` | **predicted, not measured** `[inferred]` |

---

## 11. Open questions for the human

1. **Is the D1 fix worth a BK gamble when no estimation can validate it?** This is now the central
   question, and the honest framing is: **β and γ are unidentifiable on this data in every specification
   tried by four independent hands**, so the fix can be neither supported nor refuted empirically and must
   ship **without any accompanying re-estimation**. Three consequences. (i) D1 is settled on **accounting**
   grounds — against wp1044's construction *and* against AUSPAC's own GDP-E closure — which is a *stronger*
   basis than a fit comparison, not a weaker one. (ii) The only **measurable** payoff is `std(sd_gap)`; it
   is one-sided-predicted but not guaranteed, and it is **bounded a priori** by the 0.859 normaliser
   residual. (iii) The cost is a certain stability gamble against 0.0396% of band, with a now-named
   displacement channel (`m_gap → tb_gap → nfa_gdp → s_gap →` the `beta_uip` jumper). **Tier 0 is
   unconditional; Tier 1a needs the human's explicit ruling, after Phase 2.**
2. **Does the `IG` leg land, and in which commit?** wp1044 has it at 0.205 (second-largest); AU I-O gives
   `μ_ig = 0.1968`; `dln_ig` is live at `w_gi = 0.04`. Adding it rescales **every** `κ` by 0.968768, so
   splitting it into Phase 3′ means two BK gambles and two repins for one accounting correction. The
   closure is insensitive to the choice, so it **can be settled now**.
3. **`b1_m_e`: transcription slip or deliberate?** `+0.38` against wp1044's `−0.38` turns damping into
   amplification, 2.2× on the cumulative energy response. Must be ruled on **before** the commit that
   renormalises the same block, and must not be bundled into it.
4. **Is `1.001828 → 1.000000` desirable?** The status quo is right by cancellation; Tier 1a makes it right
   by construction. Better epistemically, but it is a 0.18% aggregate change bought with a large
   compositional change, and the composition carries the BK risk.
5. **RULE-NM vs RULE-AGG.** v2 rules for RULE-NM on the model's and the documentation's own reading. It is
   a substantive assumption about what a French import content means in an Australian model that has a
   separate mining capex content, and it moves `N_iad_ne` by 1.1%. Worth explicit ratification.
6. **`b0_m_ne = 0.0480` vs the model-basis 0.1100.** The only live discrepancy in a compiled parameter this
   audit surfaces (2.3×), from the only specification in the `.mod`'s own basis — but on an EC term that is
   itself I(1) (ADF −0.95). Measure in Phase 0; do not promote this cycle.
7. **`eps_m_ne`'s stderr.** Honest residual 0.0245–0.0264 FRACTION (implied `eps_m_ne` sd 2.6–2.8× the
   compiled 0.01) but from regressions with `R² ≈ 0.04` and a unit root. Report, do not promote — yet if the
   `sd_gap` variance decomposition is to mean anything, it has to be resolved eventually, and not by this
   estimator.
8. **Is Tier 1b ever affordable?** It needs an ABS 5209 GFCF-by-asset pull for `μ_ih`, a
   `build_io_bridge.m` extension, retirement of ten dead `.py` citations, and a frame reconciliation — and
   it delivers a further ~18% of the consumption correction while moving five more legs against 0.0396% of
   band. The honest answer may be *"not on its own merits — only as part of a wider I-O refresh."*
