# next_session.md — AUSPAC single entry point (authoritative)

> ## ▶▶ CURRENT STATE — 2026-06-09 (`main`, PUSHED to `origin` @ `d57a031`, 0 ahead / 0 behind)
> The active workplan is **[`NEXT_SESSION_sgap_and_mapping_audit.md`](NEXT_SESSION_sgap_and_mapping_audit.md)** —
> read that FIRST; the §0.PAPER block below is now historical (see note).
>
> **What's landed on `main` since the 2026-06-04 paper redraft:**
> - **Non-monetary blow-up CURED — full gate 10/10** (`5d06467`). The long-assumed "intrinsic trending-dl
>   resonance" was actually **path-B (free demand accumulator → stationary AR gap) + three sectoral-mapping fixes**
>   (govt own-production mis-counted as market demand; world-demand elasticity on supply-constrained mining
>   exports; commodity price driving supply-constrained mining utilisation). Model is now non-monetary-validated,
>   not monetary-only.
> - **s_gap (FX) re-spec** (`833b0dc`): split the entangled `alpha_s` → `alpha_s_uip=0.15` (UIP restored →
>   monetary AUD −0.13%→−0.39%) + `alpha_s_pi=0.05`; re-balanced `beta_s_tot` 0.003→0.0012 (it was double-counting
>   the monetary-reaction commodity appreciation once UIP was restored). Gate 10/10 + hybrid PASS.
> - **§4 verification queue CLOSED** (`ad45a06`/`5206da1`/`62e5262`/`cbad1a3`): commodity magnitude (keep
>   `beta_s_tot`); **no hysteresis** (verified LR-neutral, ECB-BASE/ECB-MC-aligned); units/scale reconciled (gate
>   ×100 is correct — but the IRF chart/table generators have a **100× over-statement on the percent-scale
>   inflation rows**, fix pending); commodity-gap persistence + mining-capacity→export channel confirmed.
> - Full record in memory `project_var_fix_implementation.md` + `UNITS_SCALE_RECONCILIATION_2026-06-09.md`.
> - **NEW 2026-06-09 — ECB-(RE)BASE (ECB WP 2965) read + MCE-fix workplan:**
>   [`ECB_REBASE_vs_AUSPAC_expectations_2026-06-09.md`](ECB_REBASE_vs_AUSPAC_expectations_2026-06-09.md) — the SAME
>   ECB-BASE/Dynare-PAC team builds & RUNS **bounded, dampening** full+hybrid MCE, so AUSPAC's full-MCE blow-up is
>   **not intrinsic** but **3 divergences**: D1 consumption real-rate channel `alpha_c_r=-0.95` ≫ perm-income
>   `kappa_inc=0.05` (→ AUSPAC MCE amplifies where ECB dampens); D2 `s_gap` = `rho_s` + un-normalized `pv_i_uip` +
>   commodity + GE loop vs ECB clean one-period UIP; D3 the core target architecture (ll vs dl). **Phased fix workplan
>   DONE → [`ECB_REBASE_MCE_FIX_WORKPLAN_2026-06-09.md`](ECB_REBASE_MCE_FIX_WORKPLAN_2026-06-09.md)** (ultracode
>   `wf_f4f9501f-323`; verifiers ran the model live). **Key live corrections:** full-MCE failure is an **IRF-magnitude
>   catastrophe, NOT a BK-rank failure**; the **sole binding amplifier is `pv_i_uip` (FX/UIP)** — **O1 (all PV objects
>   forward except UIP) PASSES TODAY** at `yhat -1.43%` with zero code change, so **D2 alone gates the prize, D1 is a
>   dampening-quality lever**; the historical `O1=-6.5%` and full-MCE `-4.1%` numbers are **stale** (model drifted).
>   **Base decision is CONDITIONAL** (workplan §1): `main` IS the dl rebuild (not ll); the workflow recommended
>   re-basing to ll@`7f16989` because "dl blows up non-monetary," but `project_var_fix_implementation` says that was
>   **cured on main** (`5d06467`). **P0.1 RUN 2026-06-09 (`dynare/p0_1_nonmon.m`, VAR + O2) → PATH A confirmed:** the
>   cure HOLDS on HEAD (`eps_g +0.23%`, `eps_pcom s_gap −5.41%`, `eps_q_us s_gap −4.41%` — all single-digit, vs pre-cure
>   +72.9%/−285%/−15.8%). **Stay on `main`, no re-base.**
> - **★★ P2 (D2 — clean ECB UIP jumper) DONE 2026-06-09 → FULL MCE NOW PASSES THE GATE** (the "full MCE NOT
>   achievable" verdict is **overturned by D2 alone**). Two regime-gated `au_pac.mod` edits (**uncommitted on `main`**;
>   production byte-identical): normalized the `pv_i_uip` jumper (loading 8.4→1.0) + clean `s_gap` jumper path (no
>   `rho_s`/commodity). Full-MCE monetary `s_gap −99.10% → −2.51%` (PASS, n_exp=5==nfwd=5); `nfa_gdp +822% → +16.3%`
>   (reverts). Production bit-identical (REGIME=0 VAR `−0.3559%/−0.3845%`; O2 `−0.3560%/−0.3849%`). Residual: full-MCE
>   `nfa_gdp +16.3%` reverts slowly (separate dl item).
> - **★★ P3.1 (D1 — demote `alpha_c_r −0.95 → 0`) DONE 2026-06-09 → amplification REMOVED; full MCE now ≈ VAR.**
>   Full-MCE `yhat −1.43% → −0.37%` (`dln_c −3.38% → −0.55%`); production VAR essentially unchanged (`−0.3559% →
>   −0.3646%`, ~0.01pp — production-neutral). **VAR ≈ O2 ≈ full MCE ≈ −0.36%, all gates PASS, BK determinate** — the
>   ECB-(RE)BASE "all expectation settings mutually consistent" picture, ECB-faithful (no real-rate Euler + clean UIP).
>   **P2+P3.1 MERGED to `main`** (`6c2cf64`+`320ec58`; `main` 2 ahead of origin, unpushed=user's call).
> - **P3.4 ATTEMPTED 2026-06-09 → BK-safe but NO dampening (REVERTED; production preserved).** Tested `a_c_yh 0.10→0.419`
>   self-consistently (live + aux + `h_pac_c` regen). The make-or-break BK test **PASSED** (full MCE `n_exp=5`; the legacy
>   "edim 5→7 break" is GONE → the ECB unit perm-income elasticity is now *imposable*), but it gives **NO dampening**
>   (full MCE ≈ VAR; AUSPAC's output-driven perm-income proxy `yh_ratio_hat` can't look *through* a temporary shock) and
>   deepens production ~0.10pp. Reverted to clean P2+P3.1. Genuine dampening needs a perm-income-belief **re-architecture**
>   (out of scope). **END-STATE: VAR ≈ O2 ≈ full MCE ≈ −0.36%, all bounded / gate-passing / ECB-faithful — the 3-regime
>   ECB-(RE)BASE picture.** Optional: adopt `a_c_yh=0.419` (ECB-faithful unit elasticity, BK-safe) if accepting the
>   production shift + §4.7 refresh. Workplan §P3.
>
> **⏳ THE ONE OPEN ITEM — paper refresh (workplan §4.7):** the working paper is now TWO generations stale (it
> predates the cure + s_gap). Needed: apply the IRF-generator per-variable scale fix, regenerate the IRF
> tables/charts at the live model state, update the s_gap eq + commodity narrative (−5.41%, not −2.88%), reframe
> the eps_g experiment, and reframe §7.5 (non-monetary IRFs are now production output, not a "candid limitation").

**As of 2026-06-04 (`main`) — HISTORICAL (superseded by the cure + s_gap work above; the redrafted paper now
needs another refresh — see §4.7) — the FR-BDF pricing port is merged AND the WORKING PAPER has been
REDRAFTED to match it. Read §0.PAPER then §0.FRBDF (the pricing port). The §0.P3.7
commodity-transmission diagnosis below remains valid CONTEXT, but its "FX→CPI ≈ 0" finding is SUPERSEDED.**

---

## 0.PAPER — Working-paper redraft COMPLETE (2026-06-04) — HISTORICAL (the redraft below happened, but the model has since changed substantially via the non-monetary cure + s_gap; the paper needs ANOTHER refresh — see the CURRENT STATE banner at top + workplan §4.7)

> ## ▶▶ (2026-06-04, now superseded). [`dynare/AUSPAC_WORKING_PAPER.md`](dynare/AUSPAC_WORKING_PAPER.md) was **redrafted from
> the single-sector L2 model to the then-current two-sector + FR-BDF-pricing `main`** (it was two generations stale).
> Builds clean (`pandoc` → `tectonic`, **170 pp**, exit 0). This **resolves the long-standing "paper still
> single-sector" open item** that recurs throughout this file.
>
> **Commits (on `main`, pushed):** `47dd64c` redraft + merge `8b27b0c`; reference materials `1da191b` + merge
> `75146c6` (PEER-A / AU-DSGE / PEER-B PDFs). Final synced range pushed: `530ad93..75146c6`.
>
> **How it was produced:** a parallel-agent workflow ([`dynare/paper_redraft_workflow.js`](dynare/paper_redraft_workflow.js),
> design in [`PAPER_REDRAFT_PLAN.md`](PAPER_REDRAFT_PLAN.md)): Phase 0 pinned the authoritative dims/IRFs/estimates
> into [`dynare/paper_redraft_manifest.md`](dynare/paper_redraft_manifest.md) (the single source of numbers); ~20
> section agents rewrote each section against it → [`dynare/paper_redraft/`](dynare/paper_redraft/)`*.md`; 3
> adversarial agents cross-checked. The final assembly was done **deterministically** (the mega-assembly agent
> overloaded trying to read 20 files + write one 400 KB paper): wrote the Abstract+§1, stitched Abstract → §1–9 →
> Appendices A–H → References, fixed a duplicate Appendix E + a misplaced methodology appendix (→ Appendix H) + 10
> fragile `$math$`-adjacent-`` `code` `` table cells that crashed LaTeX, rebuilt the PDF.
>
> **What the paper now carries:** 220 endo / 61 shocks / 447 params (was 180/53/351); two-sector supply (§4.2);
> the FR-BDF two-step ECM deflator system w/ permanent FX pass-through (§4.9 — import +0.56, energy +0.80, export
> +0.68, VA +0.025, consumer +0.15); the border-vs-consumer ERPT finding (§5); the 4 new ECM estimations (§6);
> refreshed IRFs (§7 — 100bp monetary trough −0.115% @Q10, CPI −0.024%, Q200-neutral); the Round 1–8 / §6.6–6.14
> patch log consolidated into a methodology-evolution appendix (Appendix H).
>
> **⏳ OPEN (the one remaining paper item):** the Phase-2 **cross-consistency verdicts were NOT auto-applied** (the
> assembly agent died before applying them), so **table renumbering, internal §/Table cross-references, and
> abstract↔body↔conclusion number agreement still need a light consistency pass + a human read** before the paper
> is "final." Re-run patterns: a focused 3-agent consistency workflow (numeric-traceability / cross-ref /
> narrative), or do it by hand against the manifest. The section sources in `dynare/paper_redraft/*.md` allow
> per-section edits + re-stitch without re-running the whole workflow.

---

## 0.FRBDF — FR-BDF pricing port COMPLETE (2026-06-03)

> ## ▶▶ START HERE. The low FX→price pass-through diagnosed in §0.P3.7 is now FIXED. All 8 deflators are FR-BDF
> two-step ECMs; a permanent FX move passes through **permanently** to prices, while **BK (`n_exp=5`,
> max|eig|≈1.0873) and Q200 monetary neutrality** are preserved throughout.
>
> **Commits on `main`:** `b44c418` (P-C), `0ca6280` (P-A), `b451887` (P-D), `8c58c18` (P-B/E/G), merge `1a33255`;
> `0683fb1` (P-F), merge `1ad4f24`; `9ce6c13` (b_ECM_pc follow-up). Full plan: `~/.claude/plans/cuddly-conjuring-dawn.md`.
>
> ### What changed (each Dynare-verified)
> - **P-C** — FX-bearing price **LEVEL** infrastructure (the thing AUSPAC's gap model lacked): random-walk
>   `pcm_aud_level` / `e_level` / `p_oil_aud_level` **off the gap manifold** (idiom of `ln_P_star`), driven by
>   `eps_pcm_f`/`eps_e_perm` **orthogonal to `eps_i`** (so the permanent FX channel never moves under a monetary
>   shock ⇒ Q200 neutrality holds). They enter ONLY ECM cointegrating-target *differences* (stationary) — never a
>   jumper/gap/belief-VAR RHS ⇒ `n_exp` stays 5.
> - **P-A** — activated the (previously dead) `pi_c` consumption-deflator ECM toward `p_C_star` (`omega_pc=0.23`).
>   `b_ECM_pc` AU-estimated **0.089** (t=9.6; was wp1044 0.07; `estimate_consumption_deflator_ecm.m`). AU Step-1
>   import weight 0.20 ≈ 0.23 ⇒ AU validates the FR-BDF consumption-deflator import weight.
> - **P-D** — non-energy import two-step ECM (`estimate_import_price_ecm.m`): target `0.44*pQ_level_nm +
>   0.56*pcm_aud_level`; short-run `b_sr_pm=0.55` (t=−15) + ECM `b_ECM_pm_ne=0.026` (t=−2.3). **Replaced the
>   perverse flow `beta_pm_ne*s_gap`** (the contemporaneous OLS −8.59 pathology).
> - **P-B / P-E / P-G** — energy import ECM onto oil-in-AUD (`p_oil_aud_level`); export ECM onto commodity-in-AUD
>   (`estimate_export_price_ecm.m`); mechanical govt deflator (FR-BDF Eq 92, `0.54*(pi_w−dln_prod)+0.46*pibar_au`).
> - **P-F** — VA-price↔real-RER closure as a **BACKWARD ECM term** `theta_rer=0.0067` (t=5.0;
>   `estimate_va_price_rer_ecm.m`) added to `pQ_level_nm`: `+theta_rer*(pcm_aud_level(-1)−pQ_level_nm(-1))`. It
>   **bypasses `piQ_hat` and the belief VAR**, so **NO 8-family `pac.print` regen and NO 6th explosive root** (the
>   documented P3.6 danger avoided). The FR-BDF "real RER pins the VA-price level" closure, the low-risk way.
>
> ### Verified results
> **Permanent FX pass-through** (`eps_e_perm` +1pp depreciation, @Q200): import **+0.56**, energy **+0.80**, export
> **+0.68**, VA **+0.025**, consumer **+0.15** price levels — all permanent; `ln_Q` & `s_gap` revert (real-neutral).
> **Monetary** 100bp: `ln_Q` trough ≈ **−0.115% @Q10**, CPI `pi_au` ≈ **−0.024%** (was a broken −0.003%); Q200≈0.
>
> ### ★ KEY FINDING (refines the §0.P3.7 diagnosis)
> **AU exchange-rate pass-through is FAST and near-COMPLETE *at the border*** (import short-run 0.55 / long-run
> 0.56; energy & export commodity-driven), and it is **only at the consumer level that pass-through is low** (the
> 0.23 import weight in `pi_c`, AU-validated). So §0.P3.7's "FX→CPI ≈ 0" was a *downstream-of-the-border*
> phenomenon — the model now carries it correctly (permanent FX→CPI ≈ 0.15). **For the commodity-boom story:** a
> boom's AUD appreciation now DOES pass through to cheaper imports/consumer prices, so the disinflation/real-income
> channel is partially restored — but the household real-income gain is still muted by `lambda_toti=0` (dead
> ToT-income channel) + ~80%-foreign-owned mining (those §0.P3.7 conclusions stand).
>
> ### Design lesson (reusable) & open items
> The FR-BDF *level-cointegration* deflator architecture fits AUSPAC's *gap* model by carrying FX-bearing price
> LEVELS as backward random-walk accumulators off the gap manifold (like `ln_P_star`), entering only ECM target
> differences. Permanent pass-through and monetary neutrality coexist because the permanent FX channel is
> orthogonal to `eps_i`. **OPEN:** (1) the paper is still single-sector AND now also needs the FR-BDF-pricing
> rewrite; (2) optional P-F belief-consistency upgrade (route RER into `piQ_hat` + regen ONLY the `pQ_nm` h-family)
> — deferred, low value over the backward-ECM version; (3) the cointegration EG-ADFs are borderline (the ~55-yr
> foreign-price trend), so the LR weights are FR-BDF-anchored where AU can't separate them — the ECM *speeds* and
> *short-run* pass-throughs ARE AU-estimated and strongly significant. New scripts under `data/pac_blocks/`:
> `estimate_import_price_ecm.m`, `estimate_export_price_ecm.m`, `estimate_va_price_rer_ecm.m`,
> `estimate_consumption_deflator_ecm.m`.

---

**As of 2026-06-02 LATE (`main` @ `94496d0`) — P3.7 AUDIT + COMMODITY-TRANSMISSION DIAGNOSIS complete; read §0.P3.7 immediately below (the P3.6 `## 0` block further down is now HISTORICAL).** This is the ONE file to read first next
session. The repo was consolidated on 2026-06-01: every standalone status/design/audit markdown was folded into this
file or moved to [`archive/`](archive/) (recover any of it via git — see the Archive index near the end). Everything
you need — current state, how to run, the active multi-industry project (full design + phase status), the base-model
fidelity reference, the backlog, and references — is below.

**Project goal (unchanged):** a functioning, close replication of FR-BDF (Banque de France WP #736, Lemoine et al.
2019; updated WP #1044, Dubois et al. 2026) on Australian data that estimates every behavioural equation — nothing
calibrated except the theoretical / steady-state quantities FR-BDF itself fixes. Estimation philosophy:
equation-by-equation OLS / calibration (wp1044 §2.2). The earlier full-system Bayesian MCMC pipeline was removed in
cleanup `7995ce7`; any LMD / Laplace number in old text is **historical**.

---

## 0.P3.7 — Current state (2026-06-02 LATE) — POST-MERGE AUDIT (12 issues fixed + verified), STRUCTURAL LEVERS tested vs 2 AU DSGEs, and the COMMODITY-TRANSMISSION DIAGNOSIS. ⏸ PAUSED at one open decision.

> ## ▶▶ START HERE (P3.7) — `main` @ `94496d0`. The merged industry split (P3.6) was AUDITED and the audit's findings were
> fixed + Dynare-verified + merged. Then the commodity-shock transmission was benchmarked against two AU DSGEs, which
> exposed WHY a commodity boom is only weakly expansionary for AU. **We PAUSED at one open decision (the CPI fix — see end).**
> Full report: [`INDUSTRY_SPLIT_AUDIT_2026-06-02.md`](INDUSTRY_SPLIT_AUDIT_2026-06-02.md) (root). One-compile verify driver:
> [`dynare/verify_p37.m`](dynare/verify_p37.m). Current verified state: **BK `n_exp=5`, max|eig|=1.08707; 100bp monetary
> `ln_Q` trough −0.110% @Q11; recon `ln_QN_recon==ln_QN` ~1e-13.** `main` is ~50 commits ahead of `origin` — **NOT pushed**.
>
> ### What the audit found & fixed (all merged to `main`, each Dynare-verified)
> A 14-dimension adversarially-verified audit (each finding re-checked by 2 skeptics). Root cause of most issues: P3.6 made
> `ln_ib_level` a mining-bearing composite (`au_pac.mod:1257`) but downstream eqs/comments weren't reconciled. **12 confirmed
> issues, all resolved:**
> - **#1 [HIGH] commodity boom CONTRACTED GDP** (ln_Q −0.44%@Q13 while C/IB/N rose). One-sided phantom resource-export drag
>   in `yhat_nm` (`-w_x*w_x_res*dln_x_res`, which fed nothing else). **Removed** → boom flipped expansionary.
> - **#2 [HIGH] mining-capex IMPORT double-count (2.59×)** — stale P3.5 comment after P3.6 made `dln_ib` a composite. Fixed
>   `iad`/`iad_e` to use the non-mining flow `(dln_ib - w_ib_m*dln_ib_m)` + the explicit `omega_m_imp` term.
> - **#3 [HIGH] "non-mining" investment leg fit on TOTAL GFCF.** Built a genuine ex-mining series
>   (`data/build_nonmining_investment_quarterly.py`→`data/nonmining_investment_quarterly_cvm.csv`, ABS 5204 T64 + 5625
>   Denton); re-estimated (`estimate_pac_business_inv_nm.m`) → REJECTS PAC too → wp1044 calibration retained but now
>   validated on the RIGHT series. Comment-only `.mod` change.
> - **#4 [HIGH] stock-vs-flow capital strip** made non-mining/aggregate POTENTIAL fall in a mining boom. `dln_k_nm` now strips
>   mining at the FLOW share `w_ib_m`, not the STOCK share `w_k_m`.
> - **#5 [MED] clone ECM targets** `piQ_hat`/`ib_hat`/`n_hat` re-pointed `yhat_au→yhat_nm` (consistent with the frozen
>   belief h-vectors; no regen).
> - **#6 [MED] mining-investment ECM re-estimated** in model form (`estimate_mining_investment_ecm.py`): level-EC significant,
>   rate term insig → `b0_ibm 0.10→0.1408`, `theta_ibm 1.873→0.9444`, `sigma_ibm 0.05→0` (rate-insensitive), `b1_ibm→0.029`,
>   `b3_ibm→0.121`. AU mining capex is LESS commodity-sensitive than the prior calibration (commodity loading 0.133 vs 0.187).
> - **#7 [MED] `sd_gap` GDP-E=GDP-P diagnostic** added (`yhat_E=yhat_E(-1)+yhat_dom`; `sd_gap=yhat_E-yhat_au`; reporting-only).
> - **#8 [MED] `pcom_gap` scale** — investigated: NO 100× bug (log-on-log slopes are scale-invariant); the AR-vs-HP construction
>   caveat folded into #6's re-estimation. `eps_q_m=0.03` is still a placeholder std (minor, open).
> - **#9 [LOW] `eta_xm` 1.1294→1.0** (a nominal level ratio mis-used as a volume elasticity; reporting-only post-#1).
> - **#10 [LOW] `sigma_nm` gate-fail was a DEFLATOR ARTIFACT.** Using a domestic (export-free) deflator instead of the
>   mining-contaminated GDP IPD, the non-mining CES sigma jumps 0.12→**0.545** (`estimate_ces_nm_deflator_retest.m` +
>   `data/au_domestic_deflators_q.csv`) → `gamma_ulc_nm 0.3488→0.3543`, `gamma_uck_nm 0.1878→0.1908`. Vindicates the fallback value.
> - **#11/#12 [LOW]** orphaned I-O bridge `w_nm_*` annotated; stale clone/self-consistency comments refreshed; SS PAC-constant
>   residuals (~3e-5) acknowledged immaterial; `additive-vs-renorm` memory corrected.
> - **open-Q `w_ib_m` 0.169→0.21** (data-grounded mining share of business GFCF flow, ABS 5204 T64 FY22-23).
>
> ### Structural levers (peer AU models comparison) — tested as HYPOTHESES on AU data, not imposed
> - **L1 rate-sensitive mining investment (PEER-B Tobin's-q): REJECTED** — mining capex insensitive to the policy rate (#6) AND
>   the real long rate (t=−0.76). `sigma_ibm=0`.
> - **L2 resource-export RER elasticity (`b_xres`): not warranted** — reporting-only post-#1; AU resource volumes are
>   price-taker/capacity-bound. `b_xres=0`.
> - **L3 decreasing returns to mining capital: DONE the PEER-A way.** ⚠ PEER-A has NO fixed factor (only PEER-B does) — verified
>   from the Outlook Economics *Equation Listing* docx (mining = CRS-CES `csmin`/`ckmin`/`clmin` + capital-augmenting
>   efficiency `effminc`). Estimated the mining capital elasticity WITH labour (`estimate_mining_capital_elasticity.py`):
>   levels `kK=0.514`, rent-netted income share 0.42–0.59 → **`kappa_qk_m 1.0→0.51`** and ratchet now
>   `dln_y_star_m = kappa_qk_m*(dln_k_m(-4) + dln_tfp)` (the `+dln_tfp` = the PEER-A `effminc` K-augmenting productivity term).
>
> ### Commodity-IRF trajectory (10% commodity-price shock, `ln_Q`)
> −0.44% (the #1 bug) → +0.51% (#1/#2/#4) → +0.19% (#6, honest mining-inv) → +0.18% (L3) → MIXED/MUTED with `lambda_toti=0`
> (small early dip then ~0) → +commodity-currency channel: AUD appreciates but GDP slightly MORE contractionary. **Net: a 10%
> commodity-price boom is roughly NEUTRAL-to-mildly-positive for AU GDP, mostly transitory.**
>
> ### DSGE benchmark comparison (references/dsge-aus.pdf = Gibbs-Hambur-Nodari RDP 2018-04; references/dsge-aus-smaller.pdf = Rees-Smith-Hall RDP 2015-07)
> Both AU DSGEs show a 10% commodity shock is EXPANSIONARY: **GDP +0.25–0.35% hump @Q2-3, fading to ~0; real exchange rate
> appreciates ~+1.4%; inflation small/near-zero-or-NEGATIVE; mild cash-rate rise; tradeable sector contracts (Dutch disease).**
> Our model matched the long-run fade and investment, but was muted/mistimed, and the standout gap was the EXCHANGE RATE
> (ours +0.11% vs +1.4%).
>
> ### Commodity-currency channel — ADDED (estimated), and what it revealed
> Our `s_gap` was pure UIP (no terms-of-trade term). Estimated the commodity-currency elasticity of the real AUD on the
> WORLD (US$) commodity price `GRCPAIUSD` — **NOT** the A$ index (which embeds the exchange rate and gives a spurious
> negative): +0.0624 (t=3.1) on the model's `pcom_gap` [HP-gap +0.22 t=5.9; cointegrating levels +0.107 t=6.7]
> (`data/pac_blocks/estimate_rer_commodity.m`). Wired `beta_s_tot=0.0624` into `s_gap` as `- beta_s_tot*pcom_gap` (s_gap up =
> DEPRECIATION, so a boom → appreciation). **MERGED** (`94496d0`). AUD now appreciates **−2.87% @Q8** (correct sign, plausible
> upper-end magnitude); BK intact. BUT GDP got slightly MORE contractionary (gap −0.095% vs −0.054%) and CPI stayed hot
> (`pi_au +0.81%`).
>
> ### ★ THE KEY DIAGNOSIS (the core finding to carry forward)
> **In AUSPAC the exchange rate barely passes through to domestic prices, so the terms-of-trade real-income gain to
> households never occurs.** The chain a boom needs (appreciation → cheaper imports → lower CPI → higher real income → more
> consumption) is broken: `s_gap→import prices beta_pm_ne=0.09` (small), `import prices→pi_c beta_pc_m=−0.0042 ≈ 0` (AU OLS;
> was wp1044 0.10), `VA→pi_c alpha_pc=0.0006 ≈ 0`, and **food CPI has NO FX term** (`au_pac.mod:2093`). So FX→CPI ≈ 0 — the
> appreciation doesn't lower consumer prices → no real-income gain. This is EMPIRICAL (low AU exchange-rate pass-through is a
> documented fact), NOT a bug. Combined with **mining ~80% foreign-owned + import-heavy capex** (windfall leaks abroad; this
> is why every `lambda_toti` household-ToT estimate came out ≈0 → `lambda_toti` SET TO 0) and the **fiscal windfall not
> recycled** procyclically (CIT-revenue gap on commodity +0.24 t=3.8, but `dln_g`~commodity t=−1.1 wrong-signed), a commodity
> boom is a genuinely WEAK event for AU household demand. The representative-agent DSGEs overstate it (they assume a domestic
> resource owner + meaningful FX pass-through). **The model now correctly reflects the weak AU transmission.**
> ASYMMETRY worth noting: commodity-price RISES pass through to headline CPI strongly (`delta_food_piQ=0.65` via the
> mining-inflated `piQ`; `delta_energy_pcom=0.60`) but the FX appreciation does NOT offset → a commodity boom is
> simultaneously inflationary (`pi_au +0.81%`) AND non-expansionary.
>
> ### ⏸ OPEN DECISION — where we PAUSED (pick one next session)
> 1. **Symmetric CPI fix** — make the FX appreciation offset the food/energy commodity pass-through (add an `s_gap` term to
>    `pi_au_food`/`pi_au_energy`, the way `pi_au_trad` already has `delta_trad_s=−0.10`), and route `pi_au_food` + the `pi_c`
>    VA-price term off the **non-mining** VA deflator (`pQ_level_nm` / a `piQ_nm`) instead of the mining-export-inflated
>    composite `piQ` (consistent with the deflator LR targets, which already use `pQ_level_nm`; CPI shouldn't track mining
>    EXPORT prices). This tames the hot `pi_au` to the empirically-consistent small/negative — but will NOT make GDP
>    expansionary (the FX→real-income channel is genuinely weak in AU). Relevant lines: `pi_au_food` 2093, `pi_au_energy` 2096,
>    `pi_c` 1972, `piQ` 1525-1526; coefficients `delta_food_piQ=0.65`, `delta_food_pcom=0.20`, `delta_energy_pm=0.50`,
>    `delta_energy_pcom=0.60`, `alpha_pc=0.0006`, `beta_pc_m=−0.0042`. After any change re-run `dynare/verify_p37.m` (BK +
>    commodity IRF; check `pi_au` falls toward small/neg and BK `n_exp=5` holds).
> 2. **Stop** — the commodity-currency channel is merged, the diagnosis is documented, and the honest conclusion is that AU's
>    commodity→household transmission is weak (low pass-through + ~80% foreign-owned mining + fiscal saving), which the
>    representative-agent DSGEs overstate. The model now reflects this; no further change.
>
> ### Artifacts & data built this session (all under `data/pac_blocks/` unless noted)
> `INDUSTRY_SPLIT_AUDIT_2026-06-02.md` (full per-issue report, peer AU models comparison, batch resolutions);
> `dynare/verify_p37.m` (verify driver); estimation scripts: `estimate_pac_business_inv_nm.m` (#3),
> `estimate_mining_investment_ecm.py` (#6), `estimate_mining_structural_tests.py` (L1/L2/L3),
> `estimate_mining_capital_elasticity.py` (L3 kappa), `estimate_ces_nm_deflator_retest.m` (#10),
> `estimate_tot_fiscal_channels.py` (ToT-income, CIT, govt-spending recycling), `estimate_rer_commodity.m` (commodity-currency);
> data: `data/nonmining_investment_quarterly_cvm.csv` (#3), `data/au_domestic_deflators_q.csv` (#10),
> `data/build_nonmining_investment_quarterly.py`. References added: `references/dsge-aus.pdf`, `references/dsge-aus-smaller.pdf`,
> `references/PEER-A Doc - Equation Listing EV.docx`, `references/PEER-A Doc - Database Listing.docx`. The per-issue branches
> (`audit-fix-*`, `audit-L3-*`, `audit-tot-income-channel`, `audit-commodity-currency`) are retained for history; all merged.
> NB results `.txt`/`.mat`/charts under `dynare/` are gitignored build artifacts (regenerated by `verify_p37.m`).
>
> **NO push done** — `main` is local-only (~50 commits ahead of `origin`). The PAPER is still single-sector (unchanged — the
> P3.6 backlog item below still stands, now also needing the P3.7 audit-fix + commodity-transmission story).

---

## 0. Current state (2026-06-02) [HISTORICAL — superseded by §0.P3.7 above; read only for the P3.6 design/rationale] — ⏯ PHASE 3 **P3.6 step 3 SOLVED** via an additive-narrowing redesign (BK-stable, full monetary IRF, MARTIN differentiation; the renormalised bridge + the atomic belief-regen were both abandoned)

> ## ▶▶ START HERE — P3.6 step 3 is SOLVED and **MERGED to `main`** (merge `00aa810`, redesign `b22a479`, Phase-4 regen `50de58d`)
> **`main` now carries the full industry split incl. P3.6** (steps 1–3 + the `diag_eig_mode.m` tool, merged 2026-06-02). The
> branch `phase3-p36-divergence-commit` is retained for history. P3.6 is functionally complete; remaining work = the PAPER
> (still single-sector — queued) + OPTIONAL refinements. **No merge needed — it's done.**
> - ✅ **Step 1 — belief rewrite** (`0eef3a5`): 5 belief-VARs carry `yhat_nm`+`q_m_gap`; h-vectors re-pointed. BK `n_exp=5`.
> - ✅ **Step 2 — retire aggregate → sector composites** (`eabb965`): `pac_pQ/n/ib` retired, clones live off `yhat_nm`,
>   `pQ_level`/`ln_n_level`/`ln_ib_level` are composites; deflators→`pQ_level_nm`. **VERIFIED:** BK `n_exp=5`,
>   max|eig|=1.08707, 100bp trough −0.11195 @Q11, Q200 neutral +0.00126, GATE 2, reconciliation 3.1e-13, belief-consistent.
> - ✅ **Step 3 — narrowing SOLVED via REDESIGN** (`b22a479`; new tool [`dynare/diag_eig_mode.m`](dynare/diag_eig_mode.m)
>   @`fe748e4` rebuilds the quadratic eigenproblem from Dynare 7.0's sparse Jacobian, recovers `oo_.dr.eigval` EXACTLY, maps
>   each explosive mode → top variable+equation loadings — this is what cracked it). The original spec (make `yhat_nm` a
>   **renormalised free demand accumulator**, `yhat_nm(-1)+(1/w_qn_nm)·Σ w_nm_j·w_j·dln_j`) was **ABANDONED**: a 17-config
>   eigenvalue-mode ablation proved it fails TWO independent ways (below). **THE REDESIGN (one line, no belief regen, endo
>   stays 226):** `yhat_nm = yhat_nm(-1) + yhat_dom − w_x·w_x_res·dln_x_res − w_ib·w_ib_m·dln_ib_m + eps_q`. Keep the STABLE
>   aggregate demand `yhat_dom` (fiscal G intact) and **subtract the mining-specific demand** (resource exports + mining
>   investment) ADDITIVELY. No `÷w_qn_nm` renorm ⇒ no feedback amplification (BK-stable); exports SUBTRACTED not amplified ⇒
>   no IRF inversion; stabiliser inherited from the aggregate; mining terms are rate-insensitive ⇒ the monetary IRF is
>   preserved while a mining boom pulls non-mining up LESS (the MARTIN point). **VERIFIED:** BK `n_exp=5`, max|eig|=1.08707;
>   `validate_wave1` 100bp `ln_Q` trough **−0.11172 @Q11**, Q200 **+0.00123** (neutral ⇒ h_pac NOT corrupted ⇒ the dreaded
>   belief-rewrite / 8-family `pac.print` regen is **NOT needed at all**); GATE 2 (ratchet, 564×, reconciliation) PASS;
>   differentiation under `eps_pcom`: `q_m_gap`+0.099 / `yhat_au`−0.117 / `yhat_nm`−0.145 (ratio 1.25).
> - 🔬 **Why the original spec failed (do NOT re-try the renormalised bridge or the belief regen).** The `÷w_qn_nm`=×1.66 renorm
>   amplified the investment / financial-accelerator feedback → BK `n_exp=6` (the R3 6th root = a complex-pair split of the
>   1.032 mode), via loss of the countercyclical FISCAL stabiliser (`dln_g = rho_g·dln_g(-1)+phi_g·yhat_au`, `phi_g=−0.1`,
>   `w_g=0.24`) that the narrowing routes to non-market (dropping only `dln_g` from the stable baseline → `n_exp=6`). **NO
>   stabiliser fixed BK without gutting the headline IRF:** gap mean-reversion at the highest stable λ=0.90 → trough only
>   **−0.061**; a direct real-rate (IS-curve) term → a 7th oscillatory root at any strength; the un-renorm+full-G "compromise"
>   was BK-stable but the ×2-amplified `dln_x_nonres` export routing **INVERTED** the IRF (**+0.09**). The **R1/belief-regen
>   verdict was WITHDRAWN** — the belief is data-estimated/fixed, so `pac.print` reproduces the frozen h_pac (the docs' own
>   "7e-5 divergent-h" finding confirms a regen is a near-no-op). Investment was the *resonator*; the fiscal loss was the *cause*.
> - ⛔ **Deferred refinements (optional, NOT blockers).** **C2 part-2** (iad arg `dln_ib→dln_ib_nm` de-double-count): tested and
>   **REJECTED for now** — it routes the rate-sensitive clone investment into the import IAD and damps the headline trough to
>   **−0.046**; the current composite + `omega_m_imp` block is defensible as average + mining-excess import content.
>   **`sd_gap`/`tau_prod_gap`** closure not added (would need a GDP-E accumulator `yhat_E=yhat_E(-1)+yhat_dom`, then
>   `sd_gap=yhat_E−yhat_au` = the accumulated mining terms; diagnostic-only).
> **First action next session:** P3.6 + Phase-4 artifact regen are DONE & merged. Remaining = the **paper revision** (still
> single-sector — 180/53 dims, −0.144% numbers, a self-contradicting "split no longer required" line; needs the two-sector
> rewrite + new mining-supply / additive-narrowing / GDP-vs-GDI sections) + OPTIONAL refinements (C2 part-2, `sd_gap`, nmk/dw
> gap placeholders). The 2026-06-02 transcript has the full 56-item backlog survey. ⚠ The **"⏳ P3.6 IMPLEMENTATION
> IN PROGRESS"** block below AND the renormalised-bridge / atomic-belief-regen parts of the **"Phase 3 roadmap"** are
> **SUPERSEDED** by this redesign — read them only for history (`w_dnm_*` weights, the Group-1/2 numbers).

**Model (`main` now carries the merged P3.6 redesign):** [`dynare/au_pac.mod`](dynare/au_pac.mod)
— self-contained, BK-stable: **`n_exp=5` explosive eigenvalues,
max|eig|=1.08707**, long-run money-neutral (`lambda_hyst=0`, Q200 levels ≈0). Declares **226 endogenous / 59 shocks**
(after the full industry split incl. P3.6). The 100bp monetary (`eps_i`) trough is `ln_Q` **−0.112%** @Q11
(dampened from the single-sector −0.144% by the rate-insensitive mining sector **and** the P3.2 capital double-count fix +
acyclical public/dwellings potential — ~21% total dampening; the project's headline result).

**Toolchain:** Dynare **7.0-arm64** (`~/Applications/Dynare/7.0-arm64`) + MATLAB **R2026a**
(`/Applications/MATLAB_R2026a.app/bin/matlab` — full path, NOT on PATH). No `timeout` command on this shell.

**Active project = the multi-industry (mining vs non-mining) split.**
**DONE & on `main` (@`d4d1ca3`):** Phase 0 (data + two CES calibrations) · Phase 1a/1b (sector-potential scaffolding +
`yhat_au` redefined to a weighted sector-gap identity) · Phase 2 (mining SUPPLY CORE — capacity ratchet + utilisation
gap, GATE 2 PASS) + couplings **C1** (ToT income on consumption) & **C4** (mining employment/deflator) · **P3.0**
(dead-channel cleanup — bit-identical) · **P3.1** (belief-VAR overlap demote/alias — bit-identical) · **P3.2** (non-mining
capital double-count fix + own nmk/dw trends — bounded bias correction) · **P3.3** (C3 resource-export split + retire `b4_x`
— marginal decomposition) · **P3.4** (3 inert non-mining PAC clones — IRFs bit-identical) · **P3.5** (C2 mining-capex import
nexus, part 1 — bounded re-routing).

**Carry-forward notes for P3.6** (condensed from the P3.1–P3.5 DONE blocks):
- **P3.1 naming divergence** — the 5 aux belief-VARs use **`yhat_b`** (pure-VAR belief state w/ the AR law) + a demoted
  structural `yhat_au` (host regressor only). The **main model still uses `h_pac_*_var_yhat_au_*·yhat_au(-1)`** (frozen);
  the aux side emits `_yhat_b_`. P3.6 regenerates all 8 families + writes them back, resolving this.
- **P3.2** — `dln_k_nm=(dln_k−w_k_m·dln_k_m)/(1−w_k_m)` (`w_k_m=0.247`) feeds `dln_y_star_nm = alpha_nm·dln_k_nm+(1−alpha_nm)·
  dln_n_star_bar+dln_tfp` (`alpha_nm=0.35`). Small `−0.18·dln_tfp` residual artifact (harmless under nominal shocks). nmk/dw
  potential = own exogenous trends (`eps_y_nmk`, `eps_y_dw≈0`).
- **P3.3** — `dln_x_res=eta_xm·dln_Q_m` (`eta_xm=1.1294`), `dln_x_nonres=(dln_x−w_x_res·dln_x_res)/(1−w_x_res)` (`w_x_res=0.513`)
  are a **decomposition feeding nothing**; total `dln_x` (ECM, `b4_x` retired) still feeds `yhat_dom`. **⚠ P3.6 PITFALL:** the
  *structural* export composite was prototyped and DEEPENED the trough to −0.157 (would invert the headline) — the divergence
  belongs in P3.6's bridge narrowing, done carefully.
- **P3.4** — 3 inert clones `pac_{pQ,n,ib}_nm` with own levels (feed nothing); `h_pac_*_nm` == aggregate now, driven by
  `yhat_au`; CES re-slice `gamma_ulc_nm=0.3488`/`gamma_uck_nm=0.1878` on `pac_pQ_nm`. 3 aux files ready for regen.
- **P3.5** — `iad += omega_m_imp·w_ib_m·dln_ib_m` (`0.174·0.169`); a mining-inv boom now leaks into imports. **DEFERRED to
  P3.6:** the de-double-count "switch `iad` arg `dln_ib→dln_ib_nm`" — in the current structure `dln_ib` (demand PAC) and
  `dln_ib_m` (mining) are DISJOINT (the residual backfired: `eps_ib_m`→imports FALL). It becomes valid once P3.6 makes the
  aggregate `dln_ib` a mining+non-mining composite.

**▶ RESUME AT P3.6 — ⚠ THE ATOMIC DIVERGENCE COMMIT (the high-risk culmination; everything before it was scaffolding).**
This is the ONE commit that flips on the new non-mining economics + re-derives the belief in lock-step (the governing rule
requires they move together). Sub-steps (all in one atomic commit):
1. **Narrow the demand bridge** `yhat_dom → yhat_dom_nm`: route the non-mining-MARKET gap `yhat_nm` off the NON-resource
   demand stream — use `dln_x_nonres` (not total `dln_x`), route **G to the non-market branch** (`w_nm_g≈0.886`), and net
   the mining-capex import channel. Resource exports + mining VA go to the mining/closure side (de-double-counts mining,
   which already enters GDP via `ln_QN_m`). **⚠ this is where the P3.3 −0.157 pitfall lives** — narrowing removes the
   wrong-signed `b3_x` RER cushioning from ~half of exports; expect a deepening and check it against the named-scalar gate.
2. **Rewrite all 8 belief-VARs** (the 5 existing `aux/aux_*` + the 3 `aux/aux_*_nm`): replace the `yhat_b` AR with a belief
   that carries **`yhat_nm` (slow accumulator) + `q_m_gap` (AR(1) w/ `tot_gap`)**; the `_nm` clones key off `yhat_nm`.
3. **Regenerate all 8 `h_pac` families** via `pac.print` → write back into `au_pac.mod` (this RESOLVES the P3.1 `_yhat_b_`
   vs `_yhat_au_` naming divergence — the writeback uses the new state names consistently).
4. **Re-point the 5 forward `pv_*` recursions** that discount `yhat_au` (`pv_yh` β_c=0.95, `pv_u_gap` β_w=0.98 @ `:1467`/
   `:1449`) onto `yhat_nm`; **R3 risk:** a 6th explosive root with no jumper ⇒ keep `pv_yh` on `yhat_nm` only (fallback).
5. **Land the deferred C2 part-2 de-double-count** (P3.5): now that aggregate `dln_ib` becomes a mining+non-mining
   composite, switch the `iad` business-inv arg `dln_ib → dln_ib_nm` (no longer backfires). Reconcile `dln_ib_nm` with the
   wired `pac_ib_nm` clone.
6. **Introduce `sd_gap`** (the GDP-P=GDP-E closure residual, diagnostic-only, NO `(+1)`/`varexo`) + `tau_prod_gap` (0.8%
   product-tax wedge + Törnqvist drift). Source/document the phantom `w_qn_dw` split; calibrate `var(eps_q_dw)≈0`.

**P3.6 triple gate** (see the roadmap § "P3.6 triple gate" below for exact thresholds): (1) **BK** — all `pac.print` succeed
(`χ·max|eig(Φ)|<1`, business_inv binds 0.554), `check_bk` `n_exp==5` EXACTLY, max|eig|=1.08707; (2) **Neutrality** —
`validate_wave1` Q200 levels ≈0 (the ONLY test that catches a BK-passing but `h`-corrupted IRF); (3) **Named-scalar** —
non-mining `ln_Q` peak to 100bp within **15%** of the old `−0.14420 @Q11`; `var(sd_gap)` in the ABS GDP-P/GDP-E discrepancy
band. **DE-RISK HANDLE (do this FIRST):** re-print the 5 EXISTING families under the rewritten belief with the bridge
**collapsed** (`yhat_dom_nm := yhat_dom`) and prove they reproduce the frozen `:600–748` vectors to machine precision — this
round-trips the *machinery* before flipping on the new *economics*. Effort 2–4 sessions.

**✅ MACHINERY DE-RISKED (2026-06-02, prototype, NOT committed — `main` still @`fec6e2f`/P3.5).** The single biggest P3.6
unknown (R1: does `pac.print` survive the belief rewrite?) is **RESOLVED**. Prototyped the rewrite on `aux_pQ`: belief-VAR
carrying **`yhat_nm` + `q_m_gap`** as states, with `yhat_au` a **non-`var_model` linear-combination alias** `yhat_au =
w_qn_m*q_m_gap + (1−w_qn_m)*yhat_nm` (extends the P3.1 `def_yhat_au` pattern); policy/Phillips (`var_i_gap`/`var_pi_au_gap`/
`var_u_gap`) load on the **aggregate combination lagged** `(w_qn_m*q_m_gap(-1)+(1−w_qn_m)*yhat_nm(-1))`; the VA-price target
`piQ_hat` loads on the **non-mining gap `yhat_nm(-1)`**. **`pac.print` RAN cleanly** and produced sensible h-vectors: the
frozen `yhat_au` loading (0.010205) **split** into `yhat_nm` 0.010103 (bulk) + `q_m_gap` 0.0000965 (small, via the policy
channel); `piQ_hat`+`u_gap` entries reproduced frozen exactly; `i_gap`/`pi_au_gap`/`yhat_us` shifted ~5e-6 (because
`q_m_gap`'s real mining AR ≠ `yhat_nm`'s law — the intended divergence). **Takeaways for the real commit:** (a) the
combination-alias approach is sound — no state-on-RHS crash, h-vectors well-behaved; (b) for a BIT-IDENTICAL round-trip
oracle, collapse `q_m_gap` to `yhat_nm`'s law (then the split sums back to frozen); (c) each PAC target must load on the
RIGHT gap — `_nm` clones → `yhat_nm`; non-cloned `pac_c`/`pac_ih` → the aggregate combination. Remaining P3.6 work (the
2–4 session bulk): all-8 rewrite + writeback (resolve `_yhat_b_`/`_yhat_au_` naming), bridge narrowing, `pv_*` re-point,
clone wiring, C2 part-2, `sd_gap`, triple gate.

**✅ DESIGN Q RESOLVED + FULL ROUND-TRIP ORACLE PASSED (2026-06-02; aux-only, NOT committed — `main` still @`fec6e2f`/P3.5).**
(1) **Aggregate-vs-clone — RETIRE → composite.** The 3 aggregate factor-demand PAC blocks `pac_pQ`/`pac_n`/`pac_ib` are
**RETIRED**; the `_nm` clones become **live** (keyed off `yhat_nm`) and drive the non-mining levels, and the aggregate
levels become **sector composites** (wiring traced from the live model):
  - **VA price:** `pac_pQ_nm`→`pQ_level_nm` (non-mining "smooth markup" price) **replaces `pQ_level` in the 3 demand
    deflators** (`p_C_star_level`:1376, `p_IB_star_level`:1383, `p_IH_star_level`:1390) **and PAC targets**; the aggregate
    `pQ_level` becomes the commodity-contaminated composite `w_pq_nm·pQ_level_nm + w_pq_m·(cumsum pi_Q_m) + w_pq_nmk·(nmk)`
    → report-only, feeds `piQ`:1408 + `ln_P`:1533 (GDP deflator). Needs a non-market VA-price trend `pi_Q_nmk`.
  - **Employment:** `pac_n_nm`→`ln_n_level_nm`; aggregate `ln_n_level = share_n_nm·ln_n_level_nm + share_n_m·ln_N_m`
    (`ln_N_m`:1485 exists) so `u_gap=−ln_n_level`:1591, `dln_n`:1420, `ln_N`:1524 use the composite. Need `share_n_m`(~0.02).
  - **Business inv:** `pac_ib_nm`→`ln_ib_level_nm`; aggregate `ln_ib_level = w_ib_nm·ln_ib_level_nm + w_ib_m·ln_ib_m_level`
    (`ln_ib_m_level`:1449 exists) so `dln_ib`:1414→`yhat_dom`/`dln_k` use the composite. C2 part-2: `iad` arg →
    `dln_ib_nm`=`diff(ln_ib_level_nm)` (now non-disjoint ⇒ no longer backfires).
  - **`pac_c`/`pac_ih` STAY aggregate** (households consume/build regardless of sector), discount `yhat_au` (combination),
    use `pQ_level_nm` for their deflator. So "8 families": `pac_c`,`pac_ih` (aggregate) + 3 `_nm` clones are the LIVE 5;
    `pac_pQ`/`pac_n`/`pac_ib` (aggregate) retired (re-printed only for the oracle below).
(2) **Round-trip oracle — PASS (all 5 existing families).** Rewrote the 5 existing belief-VARs to the new structure
(`yhat_nm`+`q_m_gap` states, `yhat_au`=`w_qn_m·q_m_gap+(1−w_qn_m)·yhat_nm` alias, policy+targets load on the aggregate
combination), **fully collapsed** (`q_m_gap` follows `yhat_nm`'s = old `yhat_b` law). `pac.print` ran on all 5; verified:
`h_yhat_nm + h_q_m_gap` reconstructs the frozen `yhat_au` entry to **1.0e-16** (split exactly proportional
`w_qn_m`/`1−w_qn_m`), and **every other entry reproduces frozen to `0.00e+00`**. ⇒ the rewrite+regen+combination-alias
machinery is verified end-to-end.
(3) **Divergent h-vectors regenerated (real `q_m_gap` mining AR `rho_qm=0.6274`, `psi_qm·dln_pcom(-1)`).** Re-ran the 5
existing families with the REAL belief (not collapsed): the agg-equiv `h_yhat_nm+h_q_m_gap` drifts from frozen by only
**7e-5…3e-4**, other entries by **3e-4…1e-3**. ⇒ **the belief layer is a SMALL, bounded change** (q_m_gap's loading is
small, `w_qn_m=0.118`); the headline economic divergence will come from the STRUCTURAL surgery, and the named-scalar 15%
gate is easy at the belief level. **The atomic commit is now FULLY de-risked** (machinery + design + oracle + divergent
h-vectors + bridge weights all green); remaining is pure execution.

**⏳ P3.6 IMPLEMENTATION IN PROGRESS (2026-06-02) — branch `phase3-p36-divergence-commit`, NOT merged; `main` still
@`1d8465c`/P3.5.** Two of three steps DONE + verified on the branch; step 3 (demand narrowing) BLOCKED on R3.
- **Step 1 — belief rewrite (commit `0eef3a5`).** The 5 LIVE belief-VARs (`aux_consumption`, `aux_housing_inv` + the 3
  clones) rewritten to carry `yhat_nm`+`q_m_gap`; survivors `pac_c`/`pac_ih` discount the combination, clones' TARGET on
  `yhat_nm`. Regen + writeback (5 `pac_expectation`s re-pointed `yhat_au(-1)`→`yhat_nm(-1)+q_m_gap(-1)`). BK `n_exp=5`,
  trough −0.11315, Q200 +0.00136.
- **Step 2 — retire aggregate → sector composites (commit `eabb965`).** `pac_pQ`/`pac_n`/`pac_ib` RETIRED; clones LIVE
  (key off `yhat_nm`); `pQ_level=w_pq_nm·pQ_level_nm+w_pq_m·p_Qm_level`, `ln_n_level=share_n_nm·ln_n_level_nm+share_n_m·ln_N_m`,
  `ln_ib_level=w_ib_nm·ln_ib_level_nm+w_ib_m·ln_ib_m_level`; NEW `p_Qm_level=p_Qm_level(-1)+pi_Q_m` (**not** `−pibar_au` —
  `pi_Q_m` is already a deviation, SS=0); demand deflators + targets → `pQ_level_nm` (smooth), composite `pQ_level` → only
  `piQ`/`ln_P`; retired `eps_pQ/n/ib`. Params `w_pq_nm=0.6022, w_pq_m=0.1166, w_ib_nm=0.831, share_n_nm=0.98, share_n_m=0.02`.
  **VERIFIED:** BK `n_exp=5`, max|eig|=1.08707; trough **−0.11195 @Q11**; Q200 neutral **+0.00126**; GATE 2 (ratchet +1.3953,
  564×); reconciliation 3.1e-13. Belief-consistent (`yhat_nmk_gap`/`yhat_dw_gap` still `= yhat_nm` ⇒ realized `yhat_au` =
  `0.882·yhat_nm + 0.118·q_m_gap` MATCHES the belief combination). endo 238→226.
- **⛔ Step 3 — demand bridge narrowing: BLOCKED on R3 (the anticipated blocking risk).** Narrowing
  `yhat_nm = yhat_nm(-1) + yhat_dom_nm` (weights `w_dnm_c=0.7463, w_dnm_ib=0.1496, w_dnm_ih=0.0691, w_dnm_xnr=0.1375,
  w_dnm_m=0.0657` = `w_j·w_nm_j/w_qn_nm`, G→non-market; + C2 part-2 `iad` arg `dln_ib_nm`) produces a **6th explosive root**
  (`n_exp=6`, max|eig|≈1.073–1.081). **Two fixes did NOT resolve it:** (a) re-pointing `pv_yh` to `yhat_nm` (the documented
  R3 fallback) — eigenvalues unchanged (the recursion eigenvalue is `1/beta_c` regardless of the discounted variable); (b)
  decoupling `yhat_nmk_gap`/`yhat_dw_gap` to 0 — moved the root but didn't kill it, AND it changes `yhat_au`'s composition
  (0.882→0.602 weight on `yhat_nm`) so it **violates belief-consistency** unless the belief combination is re-derived (R1).
  **Diagnosis:** the demand-multiplier accumulator `yhat_nm=yhat_nm(-1)+yhat_dom_nm` goes explosive because the renormalised
  `yhat_dom_nm` weights (÷`w_qn_nm`=÷0.602) inflate the contemporaneous feedback (esp. `w_dnm_c=0.7463` vs old `w_c=0.55`),
  pushing the accumulator coefficient `1/(1−k)>1`. **NEEDS (next session):** (i) eigenvalue-MODE diagnosis (`oo_.dr` / the
  unstable eigenvector) to pin the exact driving equation; (ii) co-derive the belief `yhat_au` combination to match whatever
  `yhat_nmk_gap`/`yhat_dw_gap` decoupling is chosen (regen the h-vectors); (iii) tame the demand loop — likely the
  `yhat_dom_nm` weights shouldn't be fully ÷`w_qn_nm` renormalised (the contemporaneous-feedback piece is the culprit), or
  the consumption/investment contemporaneous response needs the sector split too. Then finish: `sd_gap`/`tau_prod_gap` +
  triple gate. **To resume:** `git checkout phase3-p36-divergence-commit` (Groups 1+2 are there, verified).

**REMAINING EXECUTION (full recipe; steps a–c DONE+verified on the branch [= Groups 1–2 in START HERE]; d–g remain, d BLOCKED on R3):**
- **a. Belief rewrite (8 aux):** carry `yhat_nm`+`q_m_gap` (`q_m_gap = rho_qm·q_m_gap(-1)+psi_qm·dln_pcom(-1)+eps_q_m`),
  `yhat_au` = combination alias, policy/Phillips on the combination. **Targets:** `pac_c`/`pac_ih` (survivors) → combination;
  the 3 clones (`pac_*_nm`) → **`yhat_nm`** (this is the one diff from the oracle/belief-layer script, which put all on the
  combination). Regen → writeback: re-point each `pac_expectation` from `…var_yhat_au_lag_1*yhat_au(-1)` to
  `…var_yhat_nm_lag_1*yhat_nm(-1) + …var_q_m_gap_lag_1*q_m_gap(-1)`; swap the params; update all entries to the regen values.
- **b. Retire aggregate `pac_pQ`/`pac_n`/`pac_ib`** (delete host + `pac_expectation`); redefine the levels as composites:
  `pQ_level = w_pq_nm·pQ_level_nm + w_pq_m·p_Qm_level + w_pq_nmk·pi_Q_nmk-accumulator` (need a `p_Qm_level=∫pi_Q_m` and a
  non-market VA-price trend); `ln_n_level = share_n_nm·ln_n_level_nm + share_n_m·ln_N_m` (`share_n_m≈0.02`);
  `ln_ib_level = w_ib_nm·ln_ib_level_nm + w_ib_m·ln_ib_m_level` (`w_ib_m=0.169`). The clones (`pac_*_nm`) become LIVE drivers.
- **c. Deflator routing:** `p_C/IB/IH_star_level` and the PAC targets use `pQ_level_nm` (smooth) not the composite `pQ_level`.
- **d. Bridge narrowing** `yhat_nm = yhat_nm(-1) + yhat_dom_nm + eps_q`: **build `yhat_dom_nm` weights** — io_bridge has the
  per-$ VA-content `w_nm_*` (`w_nm_c=0.817`, `w_nm_ib=0.693`, `w_nm_ih=0.693`, `w_nm_xnr=0.680`, `w_nm_m=0.172`; **G→non-market,
  excluded**), but they must be combined with expenditure shares + renormalised by `w_qn_nm` to get the actual `yhat_dom_nm`
  loadings (a construction step — extend `build_io_bridge.py` to emit them, or derive by hand). Use `dln_x_nonres` (P3.3) and
  `dln_ib_nm`/`dln_m_nm`.
- **e. C2 part-2:** `iad` business-inv arg `dln_ib → dln_ib_nm = diff(ln_ib_level_nm)` (now non-disjoint).
- **f. `pv_yh`/`pv_u_gap` re-point** (R3): they discount `yhat_au`:1622/`u_gap`. Trace BK; if a 6th explosive root appears,
  keep `pv_yh` on `yhat_nm`.
- **g. `sd_gap`** closure (diagnostic-only) + `tau_prod_gap`. **Triple gate:** BK `n_exp=5`/max|eig|=1.08707; `validate_wave1`
  Q200≈0; non-mining `ln_Q` peak within 15% of `−0.14420`; `var(sd_gap)` bounded. Commit atomically only if all 3 pass.

**READ the**
**"Phase 3 — sequenced roadmap"** section below — READ IT FIRST: the governing rule, the **atomic P3.6 divergence commit**
(bridge narrowing + 8-family `h_pac` regen) with its triple gate + round-trip oracle, the "clones are ~95% ceremony"
finding (inherit aggregate ECM speeds), and the phantom-`w_qn_dw` issue. **Deferred into Phase 3:** `b4_x`→P3.3; C2/C3→the
I-O demand bridge (P3.3/P3.5/P3.6). **Verify scripts** (from `dynare/`): `verify_phase2.m` (GATE 2 — BK + commodity
ratchet + monetary dampening), `verify_phase1a.m`, `validate_wave1.m` (Q200 neutrality), `verify_pac_chi_pv.m`,
`check_bk.m`. **Cross-session detail:** memories `project_industry_split` + `project_dynare_pac_upgrades`; design docs
`archive/PAC_GAP_VS_GROWTH_DESIGN.md` + `archive/ESAT_ARCHITECTURE_AUDIT.md` (Hybrid addendum).

### How to run / diagnose (from `dynare/`, full MATLAB path)
| Task | Command |
|---|---|
| Solve + IRFs + paper artifacts | `matlab -batch "cd dynare; regen_all_artifacts"` |
| BK + 100bp IRF + Q200 neutrality | `matlab -batch "cd dynare; validate_wave1"` |
| PAC χ/PV operator self-consistency | `matlab -batch "cd dynare; verify_pac_chi_pv"` |
| Industry-split scaffolding (BK-neutral + 4-way reconciliation + bit-identity) | `matlab -batch "cd dynare; verify_phase1a"` |
| Every paper-cited IRF number | `matlab -batch "cd dynare; extract_irf_numbers"` |
| 1-step recursive forecast eval vs RW/AR(1)/mean | `matlab -batch "cd dynare; forecast_eval"` |

### Reproduce the data + estimates
```bash
# (once) restore the base E-SAT dataset if absent:
git show 7995ce7^:dataset.csv > dataset.csv
# 1. Refresh the 5 core PAC-block OLS coefficients (~minutes):
cd data; matlab -batch "run('run_all_l2_ols.m')"
#    standalone: estimate_wage_phillips_constrained, estimate_cpi_phillips, estimate_deflators,
#    estimate_trade_exports / estimate_trade_imports, estimate_foreign_block
# 2. Industry-split data foundation (Phase 0):
python3 data/build_market_sector_capital.py     # mining/non-mining GVA + capital splits (asserts units)
python3 data/build_io_bridge.py                  # I-O VA bridge -> io_bridge_coefficients.csv, closure_shares.csv
python3 data/build_mining_investment_quarterly.py # quarterly mining GFCF (Denton: 5204 T64 benchmark x 5625 T7 indicator)
matlab -batch "cd data; prepare_supply_data_sector; sector='nonmining'; estimate_ces_2026_sector"
# 3. Write coefficients into dynare/au_pac.mod (per-block writeback), then solve + regenerate:
cd ../dynare; matlab -batch "regen_all_artifacts"
```

### Operational notes
- RBA CSVs download via `https://www.rba.gov.au/statistics/tables/csv/<t>-data.csv` (f5/f6/e2/f3/d2). ABS
  "latest-release" pages return HTML — use the ABS Data Explorer SDMX API (`https://data.api.abs.gov.au/rest/`, follow
  redirects with `curl -sSL`) or a versioned `.xlsx` URL.
- `*.mat` and raw `rba_*.csv` / `fred_*.csv` are **gitignored** (regenerable). CONSTRUCTED series ARE committed.
- The L2 data layers regenerate deterministically via `data/prepare_l2_data.m` + `prepare_l2_data_extras.m`.
- Paper build (from `dynare/`): `pandoc AUSPAC_WORKING_PAPER.md -o AUSPAC_WORKING_PAPER.tex --standalone --mathjax
  --include-in-header=paper_header.tex` then `tectonic AUSPAC_WORKING_PAPER.tex` (pandoc + tectonic installed; no pdflatex).

---

# ⛏️ ACTIVE PROJECT — Multi-industry split (mining vs non-mining)

> The complete current spec follows — design, equations, data recipe, estimation plan, the Dynare surgery, the phased
> rollout with decision gates, and the risk register. The **status blocks at the top reflect what is DONE on `main`**
> (Phases 0, 1a, 1b verified). **Phase 2 (mining supply block) is next.**


*Spec drafted 2026-05-31. Supersedes nothing; integrates and consumes `NEXT_PROJECT_export_resource_split.md` (do not run that separately). House style matches the `next_session.md` appendix specs: Why / Data recipe / Model recipe / Phased rollout with decision gates / Effort / Risks.*

> **READ THIS FIRST — the design has been revised against an adversarial review.** Five blocking accounting/closure errors, five blocking Dynare/PAC-stability errors, and three blocking scope errors in the first-pass design have been *fixed in place* below, not appended as caveats. The most important fixes: (1) the GDP closure is now done on **one valuation basis** with the **0.8% basic-price tax wedge** (not the spurious 6.29%); (2) `yhat_dom` is **never redefined** — the closure is a *reported* residual that defines `sd_gap`, not a second LHS; (3) Option A ("keep `yhat_au`, just re-print") is **rejected** — the belief-VAR must be rewritten and all five h-vectors regenerated; (4) the mining/non-mining split is reconciled with the **existing market/non-market block** (`au_pac.mod:1667-1671`) as a clean three-way partition; (5) the stale `b1_x≈0.78` premise is **dropped** (live SA value is 0.092). Several parameters the first pass called "estimated" are **reclassified as calibrated** because the AU data does not identify them.

> **PHASE-0 IMPLEMENTATION STATUS (2026-06-01, branch `industry-split-phase0`).** ✅ **GATE 0 + the two CES calibrations (GATE 1a) are DONE and independently verified.** Artifacts in the working tree: fixed `data/build_market_sector_capital.py` + regenerated `market_sector_gva_splits.csv`/`market_sector_capital.csv` (the level/growth unit bug is fixed — `q_nonmining_market` now strictly positive, reconciles to total to 0 error); NEW `data/build_io_bridge.py` → `data/io_bridge_coefficients.csv` + `data/closure_shares.csv` (closure independently confirmed: GVA 2,511,352 + 0.8% wedge = GDP-E 2,531,630); ABS Labour Account mining+total employment/hours (SA) + by-industry WPI downloaded; `data/prepare_supply_data_sector.m`, `data/estimate_ces_2026_sector.m`, `dynare/{supply_data_sector,ces_2026_calibration_nm,ces_2026_calibration_m}.mat`. **Key results folded into §1.3 and §4.1:** the three-way partition is **0.118 / 0.604 / 0.278** (NOT 0.117/0.72/0.16); **GATE 1a = FALLBACK** (`sigma_nm`=0.364 < band ⇒ `sigma_nm=0.5366, alpha_nm=0.35`); `alpha_m=0.84` (data GOS share). **Data gap accepted:** no sector VA deflator exists (current-price industry GVA is annual-only); mining deflator uses the RBA i02 commodity proxy off `dln_pcom` per §2.1/GATE-0 fallback.

> **MILESTONE-0 + PHASE 1a DONE (2026-06-01).** **Milestone-0 verified already-closed** (not re-fixed): `validate_wave1.m` shows `lambda_hyst=0`, BK satisfied (`n_exp=5`, max|eig|=1.08707), Q200 levels revert to ≈0 (hysteresis bug gone); `verify_pac_chi_pv.m` shows the PV operator correct to machine precision for all 5 blocks, all convergent (`chi·max|eig|<1`, business_inv binds 0.554), employment χ=0.368 (the old 0.21 bug is fixed). The two Milestone-0 items were resolved by PR #11–15; the 2026-05-30 snapshot was stale. (Cosmetic: the prose footer in `results_chi_pv_verification.txt` still describes the pre-fix χ=0.21 state — harmless doc-debt.) **Phase 1a (approach A, identity-first) implemented in `au_pac.mod`:** added `dln_y_star_{m,nm,nmk}` (placeholders = aggregate `dln_y_star`), the accumulators `ln_QN_{m,nm,nmk}`, the reconciliation identity `ln_QN_recon = w_qn_m·ln_QN_m + w_qn_nm·ln_QN_nm + w_qn_nmk·ln_QN_nmk`, and params `w_qn_m/nm/nmk = 0.1180/0.6043/0.2777`; all pure reporting (in the `stoch_simul` list, feed nothing). `verify_phase1a.m` confirms **GATE 1a (model-side) = PASS**: `n_exp=5` and max|eig| unchanged; `max|ln_QN_recon − ln_QN| = 2.9e-14` over all 48 shocks; every 100bp `eps_i` economic IRF bit-identical to baseline (≤5e-6). endo +7 (declared). 

> **PHASE 1b DONE (2026-06-01).** Refactored the partition to **four-way** (dwellings split out as its own statistical trend per the user's decision: `w_qn_m/nm/nmk/dw = 0.1180/0.6043/0.1849/0.0928`), then **redefined `yhat_au` from a backward accumulator to a contemporaneous weighted identity** `yhat_au = w_qn_m·q_m_gap + w_qn_nm·yhat_nm + w_qn_nmk·yhat_nmk_gap + w_qn_dw·yhat_dw_gap`. The new accumulator `yhat_nm = yhat_nm(-1) + yhat_dom + eps_q` inherits the old aggregate law; the mining/non-market-public/dwellings gaps are Phase-2 PLACEHOLDERS = `yhat_nm`. **GATE 1b = PASS** (`verify_phase1a.m`): `n_exp=5`/max|eig| unchanged; **`yhat_au ≡ yhat_nm` to 1.4e-15**; four-way reconciliation to 1.0e-13; all economic IRFs bit-identical (≤5e-6). **Key confirmation of R1/R3:** the redefinition did NOT corrupt the `h_pac`/belief-VAR — because `yhat_au`'s dynamics are unchanged in this aggregation-only step, the belief-VAR rewrite is genuinely **deferred to Phase 3** (when `yhat_nm` diverges via `yhat_dom→yhat_dom_nm` and the sector gaps get real laws). **NEXT: Phase 2** — replace the placeholder `dln_y_star_m`/`q_m_gap` with the mining capacity ratchet + world-price block, and `dln_y_star_nmk`/`dln_y_star_dw` with trends; unify the resource-export split. Sequential, not swarm.

> **PHASE 2 SUPPLY CORE DONE (2026-06-02).** Mining supply block in; **GATE 2 = PASS** (`verify_phase2.m`). Thin,
> supply-driven, **no-PAC** block: `pcom_gap` (stationary commodity/ToT gap) → `ib_m_hat` commodity/Tobin's-q target
> (tiny rate channel `sigma_ibm=0.05`) → mining-investment ECM `dln_ib_m` (AU OLS `b1_ibm=0.132`, `b3_ibm=0.356`;
> `b0_ibm=0.10`/`theta_ibm=1.873` calibrated) → mining capital `dln_k_m`/`ln_K_m` (`delta_k_m=0.0154`) → **capacity
> ratchet** `dln_y_star_m = kappa_qk_m·dln_k_m(-4)` (`kappa_qk_m=1`,`h_m=4`) → `ln_QN_m`. Utilisation gap
> `q_m_gap = rho_qm·q_m_gap(-1)+psi_qm·pcom_gap+eps_q_m` (AU OLS `rho_qm=0.627`, `psi_qm=0.020` insig). Aggregate
> potential rewired: `dln_y_star = Σ w_qn·dln_y_star_sector` (non-mining/non-market/dwellings = OLD CES placeholder, so
> `ln_QN_recon ≡ ln_QN` by construction). Params: `data/pac_blocks/estimate_mining_supply.py`. **Results:** BK preserved
> (`n_exp=5`, max|eig|=1.08707; endo 210→221, exo 55→57); reconciliation 1.3e-13; commodity `eps_pcom` ratchets `ln_QN_m`
> +1.40% (+0.14% @Q200) while 100bp `eps_i` leaves it −0.0024% (**564× contrast**); **aggregate `ln_Q` monetary trough
> dampens −0.144%→−0.123%** (~15% ≈ mining weight — the falsifiable prediction). Shock stds `eps_q_m=0.03`/`eps_ib_m=0.08`
> calibrated (refine to OLS resid). **Known approximation:** small mining-capital double-count (non-mining CES placeholder
> still uses aggregate `dln_k`) — cleaned in Phase 3 when non-mining gets its own capital.

> **PHASE 2 COUPLINGS (2026-06-02): supply-side couplings 1 & 4 DONE; demand-side 2 & 3 deferred to the Phase-3 bridge.**
> Params from the `wf_580af369` workflow (`data/pac_blocks/estimate_mining_supply.py` + ad-hoc regressions). GATE 2 still
> PASS (`verify_phase2.m`: BK `n_exp=5`, ratchet, 564× contrast, monetary dampening −0.123% all unchanged; endo 221→224).
> **C1 ToT income effect on consumption — IMPLEMENTED:** `+ lambda_toti·tot_gap` in the consumption SR PAC
> (`lambda_toti=0.00957`, AU OLS t=1.23 insig, written back verbatim). Verified: a commodity boom raises consumption
> (`dln_c` +0.030) and inflation (`pi_au` +0.196) → policy leans against (small GE net on aggregate `ln_Q`). **C4 mining
> employment + VA deflator — IMPLEMENTED (reporting):** `ln_N_m = ln_N_m(-1) + n_q_m·dln_Q_m` (`n_q_m=0.2241`, AU OLS
> t=1.70; `dln_prod_m` dropped to keep SS=0); `pi_Q_m = α_pQm·dln_pcom` (world-price taker, `α_pQm=1`,`ρ_pQm=0`
> calibrated). Added `dln_Q_m` (mining VA growth). **C2 mining-capex import nexus & C3 resource-export unification —
> DEFERRED to Phase 3:** both feed the demand/import identities, where avoiding the mining DOUBLE-COUNT requires the I-O
> demand bridge's export/import routing (narrow `yhat_dom`→non-resource exports; net the `iad` import channel). Params are
> estimated & ready: `omega_m_imp=0.174`, `w_ib_m=0.169` (C2); `w_x_res=0.513`, `eta_xm=1.13`, `b_xres=0` (C3); the
> resource-export link `dln_x_res = eta_xm·dln_Q_m` wires in once the bridge narrows `yhat_dom`. **NEXT: Phase 3** — see
> the sequenced roadmap below.

## Phase 3 — sequenced roadmap (scoped 2026-06-02, `wf_1cab9456`)

The high-risk phase: give the **non-mining** block its own **demand** (the I-O bridge `yhat_dom_nm`) and own **factor
demand** (3 `_nm` PAC clones), landing the deferred couplings C2/C3, and rewrite the belief-VAR + regenerate all 8
`h_pac` families. Three strands: (i) non-mining PAC clones + mining-capital double-count cleanup; (ii) the I-O demand
bridge (lands C2+C3); (iii) the belief-VAR/`h_pac` rewrite (the central risk: once `yhat_nm`'s driver narrows, the frozen
`h_pac` vectors — computed under the belief `yhat_au ~ AR(λ_q=0.6959)` — become inconsistent and **all 8 families must be
regenerated**).

**Governing rule (resolves all ordering):** *a sub-phase may change realized DYNAMICS only when the agents' frozen belief
still matches the realized law (so `h_pac` stays consistent), OR in the same atomic commit that re-derives the belief.* So
inert cleanups/refactors go first (bit-identical), C2/C3 are bounded-but-belief-consistent (because `yhat_dom` still feeds
`yhat_nm` unchanged), and the single divergence trigger (bridge narrowing) is **fused** with the belief rewrite.

| Sub-phase | Does | Gate | IRFs change? |
|---|---|---|---|
| **P3.0** dead-channel cleanup ✅ DONE 2026-06-02 | retired the dead aggregate import ECM (`ln_d_iad`/`ln_m_eq`/`m_gap`/`beta_m`/`gamma_m`) + the Round-7 non-market reduced form (`yhat_market`/`yhat_nonmarket`/`w_market`/`rho_nonmarket`/`gamma_nonmarket`); 26 items, endo 224→219. **`b4_x` DEFERRED to P3.3** (it's a *live* commodity→export coef, not dead — retired atomically when C3's `dln_x_res←dln_Q_m` replaces it) | PASSED bit-identical for ALL shocks (`verify_phase2` numbers unchanged; `n_exp=5`, max\|eig\|=1.08707) | no |
| **P3.1** E1 overlap refactor ✅ DONE 2026-06-02 | demoted/aliased `yhat_au→yhat_b` in the 5 belief-VARs (`yhat_b`=pure-VAR belief state w/ the AR law; `yhat_au`=demoted structural host regressor via `def_yhat_au: yhat_au=yhat_b`). Srecko's structural demote/alias, **not** the rename trick. (Note: `pac.print` did not actually crash standalone under Dynare 7.0; this pre-empts the **P3.6** state-on-RHS.) | PASSED: `pac.print` runs on all 5; h-vectors match frozen `:600–748` `max\|diff\|=0.000e+00`; `n_exp=5`, max\|eig\|=1.08707; `au_pac.mod` byte-identical | no (inert relabel) |
| **P3.2** capital double-count + trends ✅ DONE 2026-06-02 | `dln_y_star_nm = alpha_nm·dln_k_nm + (1−alpha_nm)·dln_n_star_bar + dln_tfp` with `dln_k_nm=(dln_k−w_k_m·dln_k_m)/(1−w_k_m)` (B1 residual, `w_k_m=0.247`, `alpha_nm=0.35`); nmk/dw decoupled to own exogenous trends (`eps_y_nmk`, `eps_y_dw`≈0). endo 219→220, exo 57→59 | PASSED: `n_exp=5`, max\|eig\|=1.08707; reconciliation 1.8e-13; GATE 2 unchanged; Q200 neutral (`ln_Q +0.00136`, improved); 100bp `ln_Q` trough −0.12310→−0.11341 @Q11 (gap troughs unchanged) | yes (bias correction) |
| **P3.3** C3 resource-export split ✅ DONE 2026-06-02 | retired `b4_x`; `dln_x_res=eta_xm·dln_Q_m+b_xres·s_gap` (`eta_xm=1.1294`); `dln_x_nonres`=residual (`w_x_res=0.513`); composite identity holds; **total `dln_x` keeps its ECM + feeds `yhat_dom` unchanged** (marginal decomposition, NOT the structural composite which deepened the trough to −0.157). endo 220→222 | PASSED: `n_exp=5`, max\|eig\|=1.08707; 100bp `ln_Q` trough −0.11341 @Q11 **bit-identical to P3.2**; GATE 2 unchanged; reconciliation 2.9e-13; Q200 neutral; SA `b1_x`=0.092 (VA-routing). `var(sd_gap)` N/A (no `sd_gap` yet) | marginal |
| **P3.4** create 3 `_nm` PAC clones ✅ DONE 2026-06-02 | cloned `pac_{pQ,n,ib}`→`_nm` (own levels, **feed nothing**=inert); 3 new aux files; CES re-slice `gamma_ulc_nm=0.3488`/`gamma_uck_nm=0.1878` on `pac_pQ_nm` only; inherit aggregate ECM speeds + h-vectors; driver still `yhat_au` (P3.1 `yhat_b` belief). endo 222→238, exo 59→62 | PASSED: fragment h-vectors match aggregate `0.000e+00` (47 entries; χ correct, no 0.21 bug); `n_exp=5`, max\|eig\|=1.08707; IRFs bit-identical (trough −0.11341); clones live+faithful | no |
| **P3.5** C2 capex import nexus ✅ DONE 2026-06-02 (part 1) | added `+omega_m_imp·w_ib_m·dln_ib_m` (`0.174·0.169`) to `iad`→`dln_m_ne`; **part-2 de-double-count `dln_ib→dln_ib_nm` DEFERRED to P3.6** (`dln_ib`/`dln_ib_m` disjoint here ⇒ residual backfired, made `eps_ib_m`→imports FALL; valid once aggregate `dln_ib` is a composite) | PASSED: `n_exp=5`, max\|eig\|=1.08707; `eps_ib_m`→`dln_m_ne` +0.0023 (imports RISE, correct sign); MP trough −0.11333 ~bit-identical; GATE 2 true; reconciliation 5.6e-14; 5 h-vectors unaffected | yes (re-routing, bounded) |
| **P3.6** ⚠ DIVERGENCE COMMIT (atomic) | narrow `yhat_dom→yhat_dom_nm` (G→non-market, use `dln_x_nonres`) **+** rewrite all 8 belief-VARs to carry `yhat_nm`+`q_m_gap` **+** regen 8 `h_pac` **+** re-point the 5 forward `pv_*` recursions **+** land the deferred **C2 part-2** de-double-count (`iad` arg `dln_ib→dln_ib_nm`, now valid) + wire the 3 `_nm` clones off `yhat_nm` **+** introduce `sd_gap`/`tau_prod_gap` closure | **triple gate** (below) | yes — the intended divergence |

**P3.6 triple gate:** (1) **BK** — all `pac.print` succeed (`χ·max|eig(Φ)|<1`, business_inv binds 0.554), `check_bk` `n_exp==5`
EXACTLY, max|eig|=1.08707; (2) **Neutrality** — `validate_wave1` Q200 levels ≈0 (the ONLY test that catches a BK-passing
but `h`-corrupted IRF); (3) **Named-scalar** — non-mining `ln_Q` peak to 100bp within 15% of the old `−0.14420 @Q11`;
`var(sd_gap)` in the ABS GDP-P/GDP-E discrepancy band. **De-risk handle:** first re-print the 5 EXISTING families under
the rewritten belief with the bridge collapsed (`yhat_dom_nm:=yhat_dom`) and prove they reproduce the frozen vectors to
machine precision — that round-trips the *machinery* before flipping on the new economics.

**Two findings that shape the plan:**
- **The clones are ~95% ceremony.** Per GATE-1a, `σ_nm=0.5366` collapsed to *exactly* the aggregate; the only genuine
  mover is `α_nm=0.35` (re-slices `pac_pQ_nm` pass-through to `γ_ulc_nm=0.349`/`γ_uck_nm=0.188`, total unchanged); `pac_n`/
  `pac_ib` have no CES pass-through. Non-mining doesn't cointegrate (DW=0.32). **So: clone the equations structurally (so
  they can key off `yhat_nm`) but INHERIT aggregate ECM speeds; CES re-slice on `pac_pQ_nm` only; do NOT re-estimate.** A
  corollary: this makes the 15% named-scalar gate easy.
- **Phantom `w_qn_dw=0.0928`.** It's a hand-split of the CSV's `w_qn_nmk=0.2813` with no ABS 5209 source, yet it's
  load-bearing in `ln_QN_recon`/`dln_y_star` (`:1342/:1384`). Keep the four-way form (Phase-1b committed to it) but
  **calibrate `var(eps_q_dw)≈0`** (dwellings is a smooth trend) and source/document the split — don't ship an unanchored
  `yhat_dw_gap` random walk (it would fail `var(sd_gap)` for a non-double-count reason).

**Risk register (top):** [blocking] silent `h_pac` corruption (BK-blind — caught only by the Q200 neutrality test + the
round-trip oracle; this is why P3.6 fuses narrowing+regen); [blocking] R3 6th explosive root from the forward PV recursions
(`pv_yh :1467`, `dln_n_star_bar :1449` discount `yhat_au` directly — re-point them; fallback: keep `pv_yh` on `yhat_nm`);
[major] phantom `w_qn_dw`; [major] C2 needs `dln_ib_nm` (order P3.4→P3.5 adjacent); [major] accidental `(+1)` lead shifts
`n_exp`; [major] tooling fragility (cherrypick→fragments only, `pac.estimate` as χ cross-check). **Defer/reject:** B2 own-PIM
capital (use B1 residual); re-estimating `pac_n_nm`/`pac_ib_nm` speeds (no cointegration); Phase-3b (re-pointing single
`pac_c`/`pac_ih` targets — only if the named-scalar fails); Option A (re-print without rewrite); the rename trick; whole-
model bit-identity as a P3.4/P3.6 gate. **Effort: 8–10 sessions** (P3.0–P3.5 small individually-gated commits ≈5–7; P3.6
alone 2–4). Full per-edit detail + file:lines in the `wf_1cab9456` workflow transcript.

---

## 1. Executive summary and core modelling thesis

### 1.1 What we are building and why

AUSPAC's single aggregate production function (one CES potential-output trend + three factor-demand PAC blocks) treats *all* GDP as demand-determined: `yhat_au = yhat_au(-1) + yhat_dom + eps_q` (`au_pac.mod:1110`). For Australia this is first-order wrong. Mining is **11.66% of GVA** but only **~2% of employment**, **72.6% of its output is exported directly**, and its output is set by world commodity prices feeding discrete capacity ramps (mining capital grew **9.2%/yr over 2003-2012, peaking +17.6% in 2012**, then collapsed to ~0%/yr post-2015 — the lumpy build-then-produce signature). Mining VA is **not** chosen by a domestic firm minimising cost against a domestic demand schedule; it is a price-taker shipping to the rest of the world.

This project splits the single production function into **two branches** with an **asymmetric** architecture, validated against the RBA's MARTIN model (RDP 2019-07), Bank of Canada ToTEM, Norges Bank NEMO and Banco de Chile XMAS — all of which treat the resource sector as a world-price-taking, capacity-driven supply block:

- **Non-mining (market) = the faithful FR-BDF demand-determined block.** Keeps the entire CES + factor-cost FOCs + VA-price PAC stack, only re-estimated on non-mining data and fed by a non-mining demand driver. This is FR-BDF's "market branch" (wp736 §4.3).
- **Mining = a thin MARTIN-style supply block.** Capacity-driven potential output (`ln_QN_m ∝ lagged mining capital`), commodity-price/Tobin's-q-driven investment, world-price VA deflator, **no** factor-cost FOC, **no** PAC expectation, **no** hysteresis. MARTIN: *"In the long run, resource exports are determined by the supply of mining output… proportional to the capital stock of the resources sector"* (§4.5.2); *"resource exports initially do not respond to the increase in interest rates because the productive capacity of the resources sector is unchanged in the short run"* (`RBA_mon_transmission.pdf`).
- **Non-market (public admin + education + health + dwellings) = the EXISTING `yhat_nonmarket` block, retained unchanged.** This is the reconciliation the first-pass design missed (see §1.3).

The two new branches are reconciled with the expenditure side through an **Input-Output value-added bridge** built from `data/io_tables_australia.xlsx` (ABS 5209.0, 2021-22): of every dollar of domestic final demand (C/I/G) ~80-90c is non-mining VA and essentially zero is mining; only the **export** column carries mining (mining = **46.7% of export VA**, a 35× concentration vs consumption). This is the empirical heart of the partition.

### 1.2 The three-line thesis

1. **Mining output is supply/world-price-determined** (capacity ratchet + commodity price), routed almost entirely to exports.
2. **Non-mining (market) output is demand-determined** (the FR-BDF CES + FOC + PAC logic), fed by the non-mining VA content of domestic final demand + non-resource exports, net of imports.
3. **The two (plus the unchanged non-market branch) are reconciled by an I-O VA bridge** that routes expenditure to producing sectors *without double-counting* and closes GDP(P)=GDP(E) on a single valuation basis with a small, *reported* statistical-discrepancy residual.

### 1.3 The three-way partition (FIX for the market/non-market collision)

The model **already** contains a sectoral partition: `yhat_market`/`yhat_nonmarket` (`au_pac.mod:1667-1671`), where non-market = public admin + education + health + ownership-of-dwellings (the `q_pubadm/q_edu/q_health/q_dwellings` columns in `market_sector_capital.csv`). The mining split is an *orthogonal partition of a different base*. To avoid representing the same dwellings/health/education VA three ways (once in `yhat_nonmarket`, once in a non-mining CES clone, once via the I-O G-routing), the design adopts a **clean three-way partition of GVA**:

$$\underbrace{\text{Mining}}_{w_{qn,m}} \;+\; \underbrace{\text{Non-mining market}}_{w_{qn,nm}} \;+\; \underbrace{\text{Non-market}}_{w_{qn,nmk}} \;=\; 1$$

with (chain-volume base-year shares, all computed by `build_io_bridge.py`, see §3):

| Branch | VA share | Model treatment |
|---|---|---|
| Mining | `w_qn_m = 0.1180` | NEW thin supply block (§2.1) |
| Non-mining **market** | `w_qn_nm = 0.6043` | CES + FOC + PAC clone (§2.2) |
| Non-market public (pubadm+edu+health) | `w_qn_nmk = 0.1849` | `yhat_nonmarket`-style trend (`:1667-1671`) |
| Ownership of dwellings | `w_qn_dw = 0.0928` | SEPARATE statistical trend (FR-BDF convention) |

**FOUR-way partition (decision 2026-06-01).** Per the user, ownership of dwellings is kept as its **own separate statistical trend**, distinct from both the non-mining-market CES and the non-market public-services branch (FR-BDF treats own-dwellings separately — CES doc §1). Shares are chain-volume FY2022-23 from `data/market_sector_gva_splits.csv`; sum to 1.0000.

> **PHASE-0 DATA CORRECTION (2026-06-01, verified from `io_tables_australia.xlsx` + the fixed `market_sector_gva_splits.csv`, independently re-derived).** The partition above was originally drafted as **0.117 / 0.72 / 0.16**; the live data gives **0.118 / 0.604 / 0.278** (sums to 1.0; chain-volume FY2022-23; the I-O nominal basis gives 0.1166 / 0.6022 / 0.2813 — same story). Two fixes: (1) the original "0.72" was actually the *whole market* share `q_market/q_total = 0.722`, which still **includes** mining — non-mining-market is `q_market − q_mining ≈ 0.604`; (2) the original "0.16" **under-counted non-market** — public admin + education + health + **ownership of dwellings** is ~**0.278** of GVA, not 0.16. The existing model's `w_market = 0.85` (⇒ non-market 0.15) uses a narrower non-market definition that **excludes ownership of dwellings** (≈9% of GVA). **Decision required in Phase 1:** route ownership of dwellings to the non-market/statistical-trend branch (FR-BDF treats dwellings separately — CES doc §1), giving the 0.604/0.278 split above; do **not** silently fold dwellings into the non-mining-market CES.

**Decisive correction (retained):** the first-pass design's "non-mining = 88.3% of GVA" conflated non-mining-market with non-mining-including-non-market. The CES clone covers **non-mining MARKET only** (~0.60 of GVA), and the I-O bridge must route the **G (government) expenditure component to the non-market branch** (bridge weight `w_nm_g = 0.886` confirms G is ~89% non-market VA), not to the non-mining-market CES. The existing `w_market = 0.85`, `rho_nonmarket = 0.90`, `gamma_nonmarket = 0.30` (`:2110-2112`) survive but must be **re-derived on the corrected ~0.278 non-market weight**; `yhat_market` is re-interpreted as `w_qn_m·yhat_m + w_qn_nm·yhat_nm`.

### 1.4 What this delivers that the single-sector model cannot

- A **real-GDP vs real-gross-domestic-income wedge** — the terms-of-trade trading gain. Australia's single most important macro quantity; the single-sector model literally cannot represent it.
- A **capacity ratchet**: a commodity boom that builds an LNG train permanently raises mining potential (`ln_QN_m`) — the train keeps running when the price falls — while a pure monetary shock leaves mining potential untouched. Aggregate long-run money neutrality is preserved *through the non-mining channel* (~72% weight) while genuine non-neutrality to *commodity* shocks flows through mining.
- A **falsifiable monetary-transmission result**: the aggregate output response to a 100bp MP shock should shrink by roughly the mining weight, because mining is near-inert to the domestic rate.

---

## 2. Economic architecture: the equations

All new mining variables carry `_m`; non-mining-market clones carry `_nm`; the non-market branch is unchanged. **Everything is in stationary-gap space** (the model's invariant: `max|steady_state| = 0`). No I(1) level enters any forward sum or PAC VAR.

### 2.1 The MINING supply block (thin, no PAC, no FOC)

**Capacity-driven potential output.** Mining potential grows with lagged effective mining capital plus a slow mining productivity trend. There is **no** labour-FOC term and **no** `lambda_hyst·rw_gap` hysteresis (meaningless for a price-taker):

$$\ln QN_m = \ln QN_{m}(-1) + \Delta\ln y^{*}_{m}, \qquad \Delta\ln y^{*}_{m} = \kappa_{qk,m}\,\Delta\ln k_{m}(-h_m) + \Delta\ln tfp_m$$

$$\Delta\ln k_m = (1-\delta_{k,m})\,\Delta\ln k_m(-1) + \delta_{k,m}\,\Delta\ln ib_m, \qquad \ln K_m = \ln K_m(-1) + \Delta\ln k_m$$

with a lag chain `dln_k_m_1..dln_k_m_4` (analogue of `dln_n_1/2/3`, `:1295-1302`). **`kappa_qk_m` is CALIBRATED, not estimated** (see §4.1 — the growth regression returns R²<0.02, t<2, and the DOLS level form is spurious with DW=0.062). Set `kappa_qk_m = 1` (constant returns to mining capital in capacity, a theoretical restriction) and absorb timing into `h_m` (calibrated by annual-frequency grid, default 4).

**Mining utilisation gap.** Actual mining VA wobbles around capacity with a *small* terms-of-trade response (maintenance/weather/demand pulses). **`q_m_gap` is the single mining gap object used everywhere** (resolving the first-pass `q_m_gap`/`u_m_transitory`/`yhat_m` naming collision — `yhat_m ≡ q_m_gap`):

$$q_{m,gap} = \rho_{qm}\,q_{m,gap}(-1) + \psi_{qm}\,tot_{gap} + \varepsilon_{q,m}, \qquad \ln Q_m = \ln QN_m + q_{m,gap}$$

`rho_qm` and `psi_qm` are **estimated** (the only genuinely data-identified mining behavioural parameters; expect `rho_qm≈0.7`, `psi_qm` small — if insignificant, set `psi_qm=0` ⇒ `ln_Q_m = ln_QN_m` exactly, the cleaner MARTIN-faithful fallback). `tot_gap` is the **stationary** terms-of-trade gap (§2.4), never an I(1) level.

**Mining investment — commodity-price/Tobin's-q ECM, stationary-gap form.** No user-cost FOC (which fails on AU data), no PAC expectation, no I(1) `pcom_level`:

$$q^{tobin}_{m,gap} = pcom_{gap} - p_{Q,nm,gap} \quad\text{(both stationary deviations from trend)}$$

$$ib^{*}_{m,hat} = \theta_{ibm}\,q^{tobin}_{m,gap} - \sigma_{ibm}\,(i_{10y}-i_{ss})$$

$$\Delta\ln ib_m^{level} = b0_{ibm}\,(ib^{*}_{m,hat}(-1)-\ln ib_m^{level}(-1)) + b1_{ibm}\,\Delta\ln ib_m^{level}(-1) + b2_{ibm}\,\Delta\ln ib_m^{level}(-2) + b3_{ibm}\,\Delta\ln pcom + \varepsilon_{ib,m}$$

`theta_ibm` and the ECM speeds are **estimate-with-mandatory-calibration-fallback** (§4.4): identified off a single boom, on a capex series that must be assembled (sum states, X-13 SA, deflate) from `abs_5625` or split from national 5625-07. Pre-commit the fallback `b0_ibm=0.07, b1_ibm=0.4, b2_ibm=0.2, b3_ibm=0.2, theta_ibm=0.3, sigma_ibm=0.05` if R²<0.1 or signs wrong. `sigma_ibm` (the *only* monetary channel into mining) is calibrated small.

**Mining-capex import nexus (FIX — was missing).** A large share of mining capex is imported (LNG modules, equipment; I-O import content of investment 16.3%, non-ferrous 18.1 per \$100). Wire it so a mining investment boom does **not** show as pure domestic GDP gain:

$$\Delta\ln m_{ne} \;\mathrel{+}=\; \omega_{m,imp}\cdot w^{ib}_m\cdot \Delta\ln ib_m \quad (\omega_{m,imp}\approx 0.17)$$

i.e. add the import-content of mining capex to the non-energy import volume driver (the live import block at `:1462` already carries `iad`; this adds mining capex to its IAD content).

**Mining employment — thin, output-derived (CALIBRATED, gated on data).** Mining N follows output with capital-deepening; **no employment PAC**:

$$\ln N_m = \ln N_m(-1) + n_{q,m}\,(\ln Q_m - \ln Q_m(-1)) - \Delta\ln prod_m + \varepsilon_{n,m}$$

`n_q_m` (≈0.5) and `dln_prod_m` are **calibrated** (the ABS 6291 mining employment series does not yet exist; gate on its download — §3). `share_n_m≈0.02` from published aggregates.

**Mining VA deflator — world-price taker (CALIBRATED, defined not estimated).** The mining VA deflator *is* the AUD commodity price; it is **not** regressed on `dln_pcom` (that is a tautology returning α≈1 with a fake t-stat). Drive it **directly off the model's existing real commodity driver `dln_pcom`** — do **not** introduce a nominal `dln_s_aud` decomposition (the model has no nominal exchange-rate level; `s_gap` is a stationary RER gap that mean-reverts and cannot supply a persistent AUD translation):

$$\pi_{Q,m} = \rho_{pQm}\,\pi_{Q,m}(-1) + \alpha_{pQm}\,\Delta\ln pcom + (1-\rho_{pQm}-\alpha_{pQm})\,\bar\pi_{au} + \varepsilon_{pQm}$$

with `alpha_pQm = 1, rho_pQm = 0` calibrated (full contemporaneous pass-through). The existing `alpha_pcom=0.5843` channel into `pi_x` (`:1514`) is reused — this plumbing already 60% exists.

### 2.2 The NON-MINING (market) block — faithful FR-BDF clone

The entire A.1-A.6 single-sector stack is cloned `_nm` and re-estimated on non-mining-**market** data. Spine:

$$\Delta\ln y^{*}_{nm} = \alpha_{nm}\,\Delta\ln k_{nm} + (1-\alpha_{nm})\,\Delta\ln n^{*,bar}_{nm} + \Delta\ln tfp_{nm}, \qquad \ln QN_{nm} = \ln QN_{nm}(-1) + \Delta\ln y^{*}_{nm}$$

The **three factor-demand PAC blocks** (VA-price `pQ_nm`, employment `n_nm`, business-inv `ib_nm`) are cloned verbatim in structure, re-estimated on non-mining series, each with its own aux file (`aux/aux_pQ_nm.mod`, `aux/aux_employment_nm.mod`, `aux/aux_business_inv_nm.mod`) regenerated by `pac.print()`. Key clone details:

- **CES dual pass-throughs are algebraically PINNED, not estimated**: `gamma_ulc_nm = (1-alpha_nm)·sigma_nm`, `gamma_uck_nm = alpha_nm·sigma_nm`. With expected `alpha_nm≈0.32, sigma_nm≈0.50` (non-mining is far less capital-intensive than the mining-inflated aggregate `alpha_k=0.45`) these become `gamma_ulc_nm≈0.34, gamma_uck_nm≈0.16` — labour-cost pass-through rises, capital-cost falls.
- **Non-mining investment keys off non-mining activity `yhat_nm`, not aggregate `yhat_au`** (MARTIN §4.4.1: use GNE not GDP, so a mining-driven GDP boom does not spuriously pull up non-mining capex). Add a mining-investment-share **crowding term** `+ lambda_crowd·(ib_share_m − ib_share_m_ss)` to `ib_hat_nm` (Corden-Neary resource-movement proxy).
- **Real-wage gap uses the sector VA price, NOT the composite**: `rw_gap_nm = pi_w − piQ_nm − dln_prod_nm`. The shared `pi_w` interacts with sector-specific marginal products. Keep this strict — no composite-`piQ` leak into the non-mining FOCs (or the `lambda_hyst_nm=0` neutrality test at Q200 is muddied by commodity volatility).
- **Hysteresis gate `lambda_hyst_nm`** appears in `dln_n_star_bar_nm` and `dln_ib_star_bar_nm`, default 0 (matching live `lambda_hyst=0`). Mining has **no** hysteresis term.

**Consumption and housing PAC blocks are NOT cloned** (households consume/build regardless of producing sector); they stay single. Their `pac.print()` h-vectors still regenerate because the shared belief-VAR changes (§5).

**The non-mining gap** (the clone of `:1110`, the *only* place demand pass-through lives):

$$yhat_{nm} = yhat_{nm}(-1) + yhat^{dom}_{nm} + \varepsilon_{q,nm}$$

where `yhat_dom_nm` is the I-O-bridge-weighted demand for non-mining-market VA (§2.3). Bridge coefficient is **unit** — `lambda_dom=0.399` (`:725`) is dead and must NOT be reintroduced.

### 2.3 The I-O bridge and the GDP(P)=GDP(E) closure that actually balances

**One valuation basis, one primary identity.** The first-pass design mixed a basic-price expenditure vector with a purchasers'-price tax wedge, creating a phantom A\$148bn / 6.29% discrepancy. **Fixed:** the IO Table 2 final-demand columns are at **basic prices** and reconcile to **GVA + 20,279 = GDP-E**, i.e. the true taxes-on-products wedge on this basis is **0.8% of GDP, not 6.29%**. All bridge weights, sector potentials `ln_QN_m/ln_QN_nm`, and the tax term are on the **basic-price basis**, asserted: `GDP-E = GVA + wedge` to <0.1%.

**The demand driver (feeds the non-mining-market gap).** `yhat_dom_nm` is the live `yhat_dom` (`:1528`) re-weighted by non-mining-market VA content, with **G routed to the non-market branch, not here**:

$$yhat^{dom}_{nm} = w^{nm}_c\,\Delta\ln c + w^{nm}_{ib}\,\Delta\ln ib_{nm} + w^{nm}_{ih}\,\Delta\ln ih + w^{nm}_{xnr}\,\Delta\ln x_{nonres} - w^{nm}_m\,\Delta\ln m_{nm}$$

Bridge weights (computed from `io_tables_australia.xlsx`, the non-mining-market VA destination shares; `build_io_bridge.py` is the single source of truth — no hand-pasted "verified this session" numbers). The non-mining gap takes **only the non-resource export stream** `dln_x_nonres`; resource exports `dln_x_res` are the expenditure-side image of mining VA (below) and are excluded here to avoid double-counting.

**The resource-export bridge — dimensionally correct (FIX).** The first-pass `dln_x_res = 0.726·dln_Q_m` was dimensionally wrong: it coupled gross-output exports to value-added, and resource exports actually *exceed* mining VA by 13% (330,588 vs 292,712; VA/output = 0.643). **Fixed by choosing one basis:** build `ln_Q_m` as mining **value added**, and map to resource-export *volume* with the VA-to-export elasticity and an explicit domestic-absorption term:

$$\Delta\ln x_{res} = \eta_{xm}\,\Delta\ln Q_m - (1-\phi_{abs})\,\Delta\ln d^{intm}_m + b_{xres}\,s_{gap} + \varepsilon_{x,res}$$

with `eta_xm = 330588/292712 ≈ 1.13` (VA-to-export elasticity, calibrated from I-O), `phi_abs` the domestic-absorption share. Operationally the absorption term moves slowly, so `dln_x_res ≈ 1.13·dln_Q_m + b_xres·s_gap + eps_x_res`. **Build-time assertion** (the double-count guard): resource-export VA must equal mining VA minus domestic mining absorption minus mining's imported intermediate content (`455,366 output − 124,778 domestic use − 19,312 imported inputs`). `b_xres` (RER on resource exports) is **calibrated small** — the live aggregate export RER elasticity `b3_x=-0.36` is already insignificant; splitting into thinner series cannot manufacture identification.

**Mining capex stays out of the production bridge (FIX).** `ln_ib_m` feeds `dln_k_m` (capacity) **only**. A dollar of mining capex generates ~98% *non-mining* VA (construction, machinery, engineering services); its VA content is routed to non-mining via the normal investment bridge weight, **not** peeled off to mining. (Confirmed by the I-O attribution `b_m,I = 0.02`.) This preserves the Corden-Neary logic instead of inverting it.

**Composite exports** (mirrors the live import `w_m_ne/w_m_e` template at `:1432`):

$$\Delta\ln x = w_{x,res}\,\Delta\ln x_{res} + (1-w_{x,res})\,\Delta\ln x_{nonres}, \qquad w_{x,res}\approx 0.51$$

`dln_x` enters `yhat_dom` (`:1528`) unchanged. **Retire** the embryonic `b4_x=0.15` channel (`:1421`, superseded by `dln_x_res ← dln_Q_m`) and the dead aggregate import ECM (`ln_m_eq/m_gap/beta_m/gamma_m`, `:1411-1427`) — in a **separate commit before the split** so their BK-neutrality is verified in isolation. **Confirm `w_iad_ne_x` still sees the new `dln_x`** so imported mining inputs are still subtracted.

**The closure — `yhat_dom` is NEVER redefined; the residual is reported (FIX for the singular-system + free-plug errors).** Keep `:1528` as the sole definition of `yhat_dom`. Build the aggregate gap from the sector gaps, and **define** `sd_gap` as the ex-post residual (diagnostic only, no `(+1)`, no `varexo` feedback into `ln_Q`):

$$yhat_{au} = w_{qn,m}\,q_{m,gap} + w_{qn,nm}\,yhat_{nm} + w_{qn,nmk}\,yhat_{nonmarket}$$

$$\boxed{sd_{gap} \;\equiv\; yhat_{dom} - \big(w_{qn,m}\,q_{m,gap} + w_{qn,nm}\,yhat_{nm} + w_{qn,nmk}\,yhat_{nonmarket} + \tau^{prod}_{gap}\big)}$$

- `yhat_dom` stays the GDP-E definition (`:1528`); `yhat_au` is the production-side aggregate. `sd_gap` is a **reported** identity that does not feed any structural equation — it is the *integration test*, not a free shock.
- **The systematic part of the wedge is carried deterministically.** `tau_prod_gap` carries the **0.8% product-tax wedge** plus the deterministic Törnqvist fixed-weight chain-drift (~30-40 bp/yr during the boom), computed offline. `sd_gap` then contains only the genuinely random ABS statistical discrepancy (<1% of GDP, near-zero mean). **Hard assert:** `var(sd_gap)` stays within the published ABS GDP-P/GDP-E discrepancy band; if it blows up, the resource-export/mining-VA bridge is inconsistent — do not let it silently absorb a double-count.

### 2.4 Terms-of-trade objects (new, shared, stationary)

$$tot = \pi_x - \pi_m, \qquad tot_{gap} = tot - tot_{trend}$$

`tot_gap` is the **stationary** ToT gap that drives mining utilisation (`psi_qm`) and the Tobin's-q investment gap. `tot_trend` is a slow deterministic/exogenous trend so `tot_gap` is mean-reverting. **No I(1) `tot_level` enters any forward sum or PAC VAR.**

**Terms-of-trade income effect on consumption (FIX — was only a "payoff", now wired).** A commodity boom that lifts national income but does not feed consumption under-models Australia's single most important macro channel. Add a stationary real-gross-domestic-income gap term to the consumption LR target:

$$c^{*}_{hat} \;\mathrel{+}=\; \lambda_{toti}\cdot tot_{gap}$$

`lambda_toti` is **estimated** (regress consumption ECM residual on `tot_gap`; expect positive, the trading-gain wealth/income effect). If v1 cannot identify it, state honestly that v1 omits the ToT income effect and flag the limitation — do not silently drop it.

### 2.5 Aggregate VA deflator and the GDP deflator channel

$$\pi_Q = w_{pq,m}\,\pi_{Q,m} + w_{pq,nm}\,\pi_{Q,nm} + w_{pq,nmk}\,\pi_{Q,nmk}$$

This composite is **report-only** — it feeds the GDP deflator so a ToT boom raises the GDP deflator without raising CPI (CPI is ~1.3% mining content). **The composite `piQ` does NOT enter any PAC VAR** (§5, blocking-issue fix): the PAC blocks believe and forecast `piQ_nm` (the smooth markup price), not the commodity-contaminated composite.

---

## 3. Data-construction recipe

**Toolchain reality** (`next_session.md`): RBA CSVs download via `tables/csv/<table>-data.csv`; ABS "latest-release" landing pages return HTML — use the versioned `.xlsx` URL or the ABS Data Explorer SDMX-JSON API. All paths absolute under `/Users/davidstephan/Documents/AUSPAC`.

### 3.1 What EXISTS vs MUST-BUILD

| Series | Status | Source / location |
|---|---|---|
| `K_mining`, `K_nonmining_market` (annual, clean) | **EXISTS** | `data/market_sector_capital.csv`; built by `build_market_sector_capital.py` (K_mining = ABS 5204 T63 col 12; K_nonmining_market = K_market − K_mining) |
| `Q_mining`, sub-industries, `Q_total`, non-market cols (SA, quarterly) | **EXISTS** (raw) | `data/abs_rba/abs_5206_industry_gva.xlsx` Data1 SA \$M levels: mining col **119**; total **161**; pubadm **155**, edu **156**, health **157**, dwellings **160** |
| `market_sector_gva_splits.csv` | **BUG — fix FIRST** | mixes levels and growth across columns; `q_nonmining_market = −73,879` (level minus growth). Fix `build_market_sector_capital.py` (~1 hr, unblocks CES regardless of harder downloads) |
| Commodity price driver | **EXISTS** | `data/abs_rba/rba_i02_commodity.xlsx`, `rba_g02_commodity.csv` → maps to `dln_pcom` |
| **Quarterly mining investment (GFCF, CVM)** for the mining ECM | **BUILT 2026-06-02** | `data/mining_investment_quarterly_cvm.csv` (1987Q3–2025Q4) — Denton-PFD disaggregation of the NA annual benchmark **ABS 5204 Table 64** (`Mining ; GFCF: chain volume`, `abs_5204_gfcf_by_industry.xlsx` col 12) using the **ABS 5625 Table 7** quarterly Mining-total CVM-SA capex (`abs_5625_07...` col 40, id A3515959C) as the movement indicator. Built by `data/build_mining_investment_quarterly.py`. Validated: annual sums match the benchmark to 1e-16; indicator→benchmark OLS R²=0.993; growth corr 0.984; boom peak 2012Q4. (Supersedes the old "sum-states/X-13/deflate the 5625-19 current-price subdivisions" plan — cleaner and NA-consistent.) |
| I-O tables | **EXISTS** | `data/io_tables_australia.xlsx` (Table 2 USE, Table 7 Leontief ÷100, Table 17 VA/import content; mining = IOIG codes 601/701/801/802/901/1001) |
| **Mining + non-mining employment `N`** (SA, quarterly) | **MUST DOWNLOAD** | ABS 6291.0.55.003 EQ06 (employed by industry division, Mining=B); SDMX API |
| **Hours `H`** | **MUST DOWNLOAD** | ABS 6291.0.55.003 EQ09 |
| **Current-price industry GVA** (for VA deflator) | **MUST DOWNLOAD** | ABS 5206 **Table 5** — confirmed absent from repo file (Data2 has no SA current-price Mining column) |
| **By-industry WPI** | **MUST DOWNLOAD** | ABS 6345.0 by-industry (in-repo 6345 is aggregate-only) |

### 3.2 The `build_market_sector_capital.py` fix (do FIRST)

Pin the six SA \$-million LEVEL columns explicitly and **assert series-type/unit before reading values**:

```python
SA_TOTAL=161; SA_MINING=119; SA_PUBADM=155; SA_EDU=156; SA_HEALTH=157; SA_DWELL=160
for ci in (SA_TOTAL, SA_MINING, SA_PUBADM, SA_EDU, SA_HEALTH, SA_DWELL):
    assert "Seasonally Adjusted" in str(rows_q[2][ci])
    assert "$ Millions"          in str(rows_q[1][ci])
```

Delete the fragile string-matching/fallback block and the unit-blind `read_quarterly_col`. Re-run → six consistent chain-volume levels. **Asserts:** `(q_mining>0).all()`, `(q_nonmining_market>0).all()`, mining VA share of market GVA in 2022-23 ∈ [0.08, 0.16].

### 3.3 `build_io_bridge.py` (NEW — single source of truth for bridge weights)

Reads `io_tables_australia.xlsx`; emits `data/io_bridge_coefficients.csv` + `data/closure_shares.csv`. Algorithm: `B = V̂(I−A)⁻¹` (V̂ = diag VA-ratios from Table 2; (I−A)⁻¹ = Table 7 ÷ 100); for each final-demand column compute induced VA, sum mining product rows → mining VA per component.

**Basis fixes the reviewers required:**
- **Product-vs-industry basis must be explicit.** Table 7 is a **product-by-product** Leontief; the mining aggregation is by **industry** code. For the mining-vs-non-mining cut these coincide to 0.6% (mining product ≈ mining industry in AU), but the script must state the basis and **assert the 6 selected rows have codes exactly {601,701,801,802,901,1001}** (a code-equality assert, not a row-number assert — the first-pass design was internally inconsistent on "rows 7-12" vs "8-13"; the offset is product-row = code-row + 1 because of the header). For the *deferred* finer splits (agriculture, manufacturing) product≠industry diverges and a full supply-use bridge (Table 1) is required.
- **Single valuation basis (basic prices), tax wedge 0.8%.** Assert `GDP-E = GVA + 20,279` to <0.1%.

**Hard asserts in the script** (fail loudly): reconstruction (induced mining VA ≈ direct, <2%); column shares sum to 1; `mining_va_share[X] > 0.40` (guards against a transposed Leontief); bridge-implied final demand reconciles to published GDP-E within the discrepancy band; chain-volume vs nominal `w_qn` shares reported **separately** (they diverge in booms — the real-GDP/real-GDI point).

Pin **one** `w_qn_m`: use the **chain-volume base-year** share for the volume aggregation `ln_QN/yhat_au` and the **nominal** share only for the deflator composite. Reconcile the first-pass 0.117/0.1066/0.1166 spread to a single number per use.

### 3.4 Per-sector CES / supply calibration inputs

Extend `prepare_supply_data.m` to write `q_nm_lvl, k_nm_lvl, q_m_lvl, k_m_lvl, n_nm_lvl, n_m_lvl, h_nm_lvl, h_m_lvl, p_q_nm_lvl` into `supply_data.mat` (non-mining-**market** series = market minus mining minus non-market; mining from col 119 / 5204 col 12 / 6291 Division B). **Mining trend estimated on CHAIN-VOLUME mining GVA only** — the COVID episode for mining was a price collapse-then-spike (iron ore ~\$80→\$230/t), not a volume/capacity loss; handle price in the deflator block, not the capacity trend.

**Build sequence (one pass):**
```
1. python3 data/build_market_sector_capital.py        # fix unit bug FIRST
2. matlab -batch "cd data; download_sector_labour"     # ABS 6291 EQ06/EQ09, 6345-by-industry, 5206-T5
3. python3 data/build_io_bridge.py                      # bridge + closure CSVs (asserted)
4. matlab -batch "cd data; prepare_supply_data"         # extended supply_data.mat
5. matlab -batch "cd data; sector='nonmining'; estimate_ces_2026"   # -> ces_2026_calibration_nm.mat
6. matlab -batch "cd data; estimate_mining_supply"      # rho_qm, psi_qm only; kappa/h calibrated
7. paste calibration numbers + CSV values into au_pac.mod parameter block
```

---

## 4. Estimation / calibration plan (honest est-vs-cal ledger)

The first-pass design over-claimed estimability. Below is the corrected ledger; the rule is the project philosophy **plus** the empirical reality that OLS-over-calibration only applies *when OLS is meaningful*.

### 4.1 Two CES calibrations

Run `estimate_ces_2026.m` twice via a `sector` switch.

- **Non-mining (market): ESTIMATE.** Removing mining removes the labour-cost/productivity wedge the script blames for the aggregate's DW<1 cointegration breakdown (`estimate_ces_2026.m:321-323`), so the level regression should improve. Expected: `sigma_nm≈0.45-0.55`, `alpha_nm≈0.32-0.38` (down from the mining-inflated 0.45), `gamma_nm≈0.06-0.10`. **This is a hypothesis the split tests, not an established result** — GATE 1 stops if `sigma_nm` fails (DW<1.5 and FD wrong-signed), with calibration fallback `sigma_nm=0.5366, alpha_nm=0.35`.
  - **REALIZED (Phase-0 run, 2026-06-01): GATE 1a = FALLBACK.** The hypothesis was **rejected** on AU data. The non-mining labour FOC still does **not** cointegrate in levels (DW=0.32, `sigma_lvl=0.118`); the clean FD spec (DW=1.77, t=3.62) gives `sigma=0.288` and the Bayesian posterior `sigma_nm=0.364` — **below** the [0.4,0.6] band. Per the documented fallback the model proceeds on `sigma_nm=0.5366, alpha_nm=0.35` (⇒ `gamma_ulc_nm=0.349, gamma_uck_nm=0.188`); `gamma_nm=0.106` (data, matches design 0.1064). Lesson: removing mining does **not** repair the AU cointegration breakdown — the labour-FOC instability is broader than the mining wedge (consistent with [[project_au_flat_phillips]]). Artifacts: `data/estimate_ces_2026_sector.m`, `dynare/ces_2026_calibration_nm.mat`.
- **Mining: CALIBRATE (the CES procedure rejects).** The labour-FOC presumes demand-determined output and a cost-minimising relative price; mining is a quantity-setting price-taker whose `P_Q` is the commodity price. The Solow-residual inversion hits the feasibility guard for mining. **Do not estimate `sigma_m`** (no factor-substitution block); calibrate `alpha_m` from the mining GOS share (ABS 5204 T48 / IO P2). `kappa_qk_m=1` (theoretical restriction), `h_m` from annual-frequency grid.
  - **REALIZED (Phase-0 run): mining CES rejected as predicted** (level DW=0.13, t=1.25 insignificant, R²=0.015). `alpha_m = 0.84` calibrated from the **actual** mining GOS share (IO 5209 P2/V1 = 0.841 over mining IOIG cols; mining VA 292,712 ties exactly to the bridge) — **higher than the anticipated 0.60-0.70**, written back per data-over-calibration. `gamma_m=0.068`. `sigma_m` stored for record only, unused. Artifact: `dynare/ces_2026_calibration_m.mat`.

### 4.2 Non-mining PAC blocks: re-fit all three

`pac_pQ_nm` (VA deflator), `pac_n_nm` (employment), `pac_ib_nm` (business inv, keyed off `yhat_nm` + crowding term). Estimable; write back OLS verbatim unless Dynare fails or signs are wrong (then calibration fallback). `b2_pQ_nm` (output-gap pass-through) may again be insignificant (the AU flat-Phillips finding) — accept the OLS estimate.

### 4.3 Mining PAC blocks: NONE

Mining adds **zero** PAC blocks (the key risk-containment decision). Mining VA-price = the calibrated commodity pass-through (§2.1); mining employment = calibrated output-derived; mining investment = a stationary-gap ECM that does **not** enter any PAC expectation.

### 4.4 Reclassified to CALIBRATED (the data does not identify them)

| Parameter | First-pass | Corrected | Reason |
|---|---|---|---|
| `kappa_qk_m` | Estimate 0.85 | **Calibrate = 1** | OLS R²<0.02, t<2; DOLS DW=0.062 spurious; quarterly K is interpolated from annual (mechanical smoothness) |
| `alpha_pQm`, `rho_pQm` | Estimate | **Calibrate (1, 0)** | deflator series absent; regressing it on `dln_pcom` is a tautology |
| `n_q_m`, `dln_prod_m` | Estimate | **Calibrate** | mining employment series absent (gate on 6291 download) |
| `b_xres`, `beta_xnr`, `gamma_xnr` | Estimate | **Calibrate (wp1044)** | live aggregate RER elasticities already insignificant; thinner series worsen it |
| break dates (2002Q2, 2012/2015) | Estimate | **Fix from narrative** | single-episode collinearity with `kappa`/TFP trend |

**Genuinely estimated mining objects:** `rho_qm`, `psi_qm` (AR persistence + small ToT response of the utilisation gap), `theta_ibm` + mining-investment ECM speeds (with mandatory calibration fallback), `lambda_toti` (ToT income effect on consumption).

### 4.5 RER-level prerequisite

**No nominal `dln_s_aud`.** Mining prices/ToT objects are driven directly off `dln_pcom` (already real in the model's logic) and the existing stationary `s_gap`. If a commodity-price level is unavoidable for the capacity ramp, it enters **only** backward-looking identities (like `ln_K`) and is detrended before touching any forward sum or PAC VAR.

---

## 5. Dynare surgery: vars / params / shocks, the PAC regen, BK/IRF revalidation

### 5.1 The PAC self-consistency requirement (the central blocking fix — reject Option A)

The first-pass "keep `yhat_au`, just re-run `pac.print()`" shortcut is **rejected**. Redefining `yhat_au` from the backward accumulator (`:1110`) to a static weighted identity **changes the law of motion of a core state**. Every PAC expectation is `pac_expectation_pac_X = h_pac_X_constant + h_pac_X_var_yhat_au_lag_1·yhat_au(-1) + …`, where the frozen h-vector is the closed-form projection computed **under the agents' belief AR** for `yhat_au` (`aux_pQ.mod:122`, `lambda_q=0.6959`). If `yhat_au` becomes a contemporaneous function of `yhat_nm` and `q_m_gap` (whose laws of motion are entirely different), the frozen h-vectors project onto a belief that no longer matches reality — a **silent IRF corruption BK will not catch**, re-opening the logged "h_pac not self-consistent" wound.

**Required fix:** rewrite the belief-VAR in **every** aux file to be consistent with the new structural `yhat_au`. Concretely, add `var_yhat_nm` (slow-accumulator belief) and `var_q_m_gap` (AR(1) with `tot_gap`) to the E-SAT `var_model` lists, replace `var_yhat_au` with the identity (or drop `yhat_au` from the state and let PACs key directly off `yhat_nm`), then **regenerate all five existing h-vector families** (`h_pac_{pQ,n,ib,c,ih}_*`) **plus the three new `_nm` families**. This is mandatory Phase-3 work.

**Likewise `piQ`:** the composite (commodity-contaminated) `piQ` must **not** enter any PAC VAR. The agents believe and forecast **`piQ_nm`** (smooth AR(1), `rho_piQ=0.85`); the composite `piQ` is report-only. This keeps commodity volatility out of the discounted-sum projection entirely — consistent with mining being a price-taker outside the PAC machinery.

### 5.2 The correct PAC convergence bound

Every "will it diverge" judgement must use the **operative, project-verified** condition `chi_block · max|eig(Φ_block)| < 1` (from `verify_pac_chi_pv.m`), **not** `1/√β_pac ≈ 1.0102` (a phantom threshold). Measured baselines: va_price 0.1725, consumption 0.0094, employment 0.1944 (use `chi=0.40`, **not** the stored 0.21 — it is not a root of the employment characteristic polynomial), housing 0.3085, business_inv **0.554** (the binding block). There is large headroom; the real risk is only the employment block. Load each block's `chi` from `data/pac_blocks/results_*.mat`.

### 5.3 Hard build-time invariants (assert these)

1. **Mining stays out of every PAC VAR.** Grep all 8 aux files: `q_m_gap, tot_gap, ln_K_m, pcom_level, ln_Q_m, dln_x_res` must NEVER appear in any `var` list or `eqtags`. Pre-commit check.
2. **Exact BK determinacy: `n_exp == 5`.** The model has exactly 5 forward `(+1)` jumpers (`pv_u_gap, pv_yh, pv_r_lh_gap, pv_i, pv_i_uip` at `:1280/1308/1311/1365/1400`) = 5 explosive eigenvalues, `max|eig|=1.087`, zero spare roots. Assert `n_exp==5` and `max|steady_state|≈0` in `check_bk.m` at every phase gate. **Trace `yhat_au` through `pv_yh` (β_c=0.95) and `pv_u_gap` (β_w=0.98):** these forward sums now discount the redefined `yhat_au`; confirm `rho_qm` and the `yhat_nm` accumulator introduce no root the discounting cannot tame. If a 6th explosive root appears with no matching jumper, keep `pv_yh` keyed to `yhat_nm` only.
3. **`sd_gap` is diagnostic-only** — no `(+1)`, no `varexo`, computed ex-post, never feeds `ln_Q`.
4. **No I(1) level in any forward sum or PAC VAR.** Everything stationary-gap.

### 5.4 Dimension-count deltas (honest)

- **Endo vars: 182 → ~225-230** (+45-48). Non-mining clone ~26 + mining block ~10 (incl. 4 lag-chain vars the first pass undercounted) + ToT/bridge identities ~6.
- **Shocks: 55 → ~68-72** (+13-17). `eps_q_nm, eps_pQ_nm, eps_var_pQ_nm, eps_n_nm, eps_var_n_nm, eps_ib_nm, eps_var_ib_nm, eps_var_rKB_nm, eps_q_m, eps_ib_m, eps_n_m, eps_x_res, eps_pQm`. **No `eps_sd`** (sd_gap is diagnostic).
- **Params: ~358 → ~480-500** (+120-145), dominated by 3 new `h_pac_*_nm_*` families (~45) + re-printed existing 5.

### 5.5 Equations that CHANGE (not just additions)

| `:line` | Current | Becomes |
|---|---|---|
| 1185-1186 | `ln_QN = ln_QN(-1) + dln_y_star` | `ln_QN = w_qn_m·ln_QN_m + w_qn_nm·ln_QN_nm + w_qn_nmk·ln_QN_nmk` |
| 1110 | `yhat_au = yhat_au(-1) + yhat_dom + eps_q` | `yhat_au = w_qn_m·q_m_gap + w_qn_nm·yhat_nm + w_qn_nmk·yhat_nonmarket`; **`yhat_nm = yhat_nm(-1) + yhat_dom_nm + eps_q_nm`** |
| 1188-1189 | `ln_Q = ln_QN + yhat_au` | keep aggregate; add `ln_Q_nm = ln_QN_nm + yhat_nm`, `ln_Q_m = ln_QN_m + q_m_gap` |
| 1277 | `u_gap = -ln_n_level` | `u_gap = -(share_n_nm·ln_n_level_nm + share_n_m·ln_N_m)` — **gated on 6291**; until then `u_gap = -ln_n_level_nm` (mining 2%, negligible) |
| 1290/1337/1353 | `lambda_hyst·…` | non-mining keeps `lambda_hyst_nm`; mining omits the term entirely |
| 1421, 1411-1427 | `b4_x`; dead import ECM | **retire in a separate pre-split commit** |
| 1667-1671 | `yhat_market/yhat_nonmarket` | **retained**; `yhat_market` re-derived from the three-way partition |

### 5.6 Revalidation sequence

`check_bk.m` (assert `n_exp==5`, `max|steady_state|≈0`) → `validate_wave1.m` (add `ln_Q_m, ln_Q_nm, q_m_gap, yhat_nm, pv_yh, pv_u_gap` to var list; new invariants: a pure MP shock leaves `ln_QN_m≈0` at all horizons; aggregate `ln_QN` reverts only via non-mining) → `extract_irf_numbers.m` (new: a 10% `eps_pcom` shock permanently lifts `ln_QN_m`, ToT income effect lifts consumption) → `regen_all_artifacts.m` (PNGs, peaks, oscillation check — confirm `h_m` lag introduces no spurious oscillation).

---

## 6. Phased rollout with decision gates

**Two milestones.** Milestone 1 (Phases 0-2) delivers the genuinely new economics (real-GDP-vs-real-GDI, capacity ratchet, resource-export unification) **without touching the PAC machinery** — ~all the value at ~half the risk. Milestone 2 (Phase 3) is the separately-gated PAC-clone demand-side integration, contingent on Milestone 1 reproducing single-sector IRFs to <1e-6.

> **Prerequisite gate (Milestone 0):** the current single-sector model's open bugs — "hysteresis backwards at Q200" and "h_pac not self-consistent after SA fix" (`project_current_state_2026_05_30`) — must be **closed first**. Building a two-sector model on an inconsistent base makes split-induced bugs indistinguishable from inherited ones.

### Phase 0 — Data (2-3 sessions)
Fix `market_sector_gva_splits.csv` (~1 hr, do first). Download ABS 6291 EQ06/EQ09, 6345-by-industry, 5206-T5 via SDMX. Build `build_io_bridge.py` (asserted). Extend `prepare_supply_data.m`.
**GATE 0:** `supply_data.mat` has the non-mining-market and mining series (≥120 quarters), `q_mining+q_nonmining_market+q_nonmarket` chain-reconciles to `q_total`, all confirmed SA \$M levels. **Explicit fallback:** if 5206-T5 current-price is unobtainable, the mining VA deflator collapses to the `rba_i02` commodity proxy and the `piQ` composite is redesigned to not need a sector VA deflator. If 6291 returns Original-only (no SA Division-B back-series), the SA assumption in mining-labour is invalid — keep `u_gap` on non-mining only.

### Phase 1 — Three-way accounting split (CES only, BK-neutral) (2-3 sessions)
**Phase 1a:** add `ln_QN_m, ln_QN_nm, ln_QN_nmk` and the partition identities as **pure reporting aggregates** (`ln_QN` and `yhat_au` UNCHANGED as drivers). Run two CES calibrations.
**GATE 1a:** `check_bk.m` passes, `n_exp==5` exactly, `max|eig|~1.087`, IRFs bit-identical to single-sector. Non-mining `sigma_nm` estimable (DW_lvl>1.5, `sigma_nm∈[0.4,0.6]`); mining CES rejected as predicted ⇒ calibrated. *Stop if non-mining `sigma_nm` fails — use the calibration fallback and document.*
**Phase 1b:** redefine `yhat_au`/`ln_QN` to the weighted identities; rewrite the belief-VAR consistently (this is where the law-of-motion change first bites — but with **no behavioural split yet**, only the aggregation).
**GATE 1b:** two-sector `ln_QN` reproduces single-sector `ln_QN` IRF **to <1e-6** (named scalar: peak `ln_Q` response to 100bp `eps_i`, all horizons); `n_exp==5`.

### Phase 2 — Mining supply block + resource-export unification (2-3 sessions)
Capacity ratchet (`ln_QN_m ∝ ln_K_m(-h_m)`), commodity-price/Tobin's-q mining investment (stationary-gap), mining-capex import nexus, ToT objects + ToT income effect on consumption. **Unify** the queued export split: `dln_x_res = 1.13·dln_Q_m + …` (the dimensionally-correct VA-to-export elasticity), reconcile against aggregate `x_vol`. No PAC, no aux regen (mining touches no PAC VAR).
**GATE 2:** `check_bk.m` passes, `n_exp==5`; a 10% `eps_pcom` shock raises `ln_Q_m`/exports persistently and **ratchets `ln_QN_m` up (does not revert)**; a 100bp `eps_i` shock leaves `ln_QN_m≈0` at all horizons; `var(sd_gap)` within the ABS discrepancy band (the double-count guard); no IRF oscillation from `h_m`. *Re-run the resource/non-resource `b1` decomposition on SA data: do NOT carry the stale 0.78 — if SA resource `b1` is low (~0.1-0.3), the split is justified by VA-routing and double-count avoidance, not persistence.*
**→ MILESTONE 1 COMPLETE. Re-gate before Milestone 2.**

### Phase 3 — Non-mining PAC clones + I-O demand bridge (the C1/C2-risk phase, 6-10 sessions)
Clone the 3 PAC blocks to `_nm` (3 new aux files), re-fit on non-mining data, wire `yhat_dom_nm` through the bridge (G→non-market, C/I/IH→non-mining-market, X→split), re-derive `w_iad_*`. Rewrite the belief-VAR (`var_yhat_nm`, `var_q_m_gap`, `piQ_nm`-only state) and **regenerate all 8 h-vector families**, BK-check.
**GATE 3:** all `pac.print()` succeed (`chi·max|eig|<1` per block); `check_bk.m` passes, `n_exp==5`; long-run neutrality holds (MP shock reverts `ln_Q` via non-mining only); **named scalar gate:** non-mining `ln_Q` peak response to 100bp `eps_i` within **15%** of the old aggregate peak (since non-mining is ~72% of GVA, scale accordingly), at horizon = peak quarter, with calibration-fallback if exceeded; `var(sd_gap)` still bounded.

### Phase 4 — Regen / paper (1-2 sessions)
`regen_all_artifacts.m`; refresh paper §7 IRFs; new two-sector + real-GDP-vs-real-GDI section; update memory notes (supersede `project_potential_output_hysteresis.md` with the asymmetric neutrality result).

### Effort (honest, re-baselined)
| Phase | Sessions |
|---|---|
| 0 Data | 2-3 |
| 1 Three-way accounting split | 2-3 |
| 2 Mining supply + export unification | 2-3 |
| **Milestone 1 subtotal** | **6-9** |
| 3 Non-mining PAC + bridge (separately scoped) | 6-10 |
| 4 Regen/paper | 1-2 |
| **Total** | **13-21** |

The first-pass 6-10 was ~2-3× too optimistic against a 7-week-old project that needed multiple PR cycles for far smaller PAC changes. Phase 3 is ~half the effort and ~all the risk.

### Deferred to later rounds (explicit)
- **Finer industry splits** (agriculture, manufacturing): require a full product-vs-industry supply-use bridge (Table 1), not the mining shortcut. Do mining vs non-mining first, validate, then split.
- **Time-varying I-O bridge coefficients**: use **fixed** latest-vintage coefficients (matches MARTIN/ECB-BASE/FR-BDF); RAS-update offline. The one slow trend allowed: `w_x_res` tied to mining capacity. No time-varying coefficients in the `.mod`.
- **Sector-specific wage block**: keep ONE national `pi_w` (AU single national wage-setting). A mining wage *wedge* is a deferrable refinement.
- **Price-elastic mining capacity** (ToTEM/XMAS style): start with MARTIN's `output ∝ capital(-h)`; price-elasticity is a later upgrade.
- **Phase-3b** (existing PAC blocks forecasting `yhat_nm`): defer unless Phase-3 IRFs are materially wrong.

---

## 7. Risks / open-questions register

| # | Risk | Severity | Mitigation / status |
|---|---|---|---|
| R1 | **PAC h-vector self-consistency** under the new `yhat_au` law. Silent IRF corruption BK won't catch. | Blocking | Reject Option A; rewrite belief-VAR + regen all 8 families (§5.1). Gate on `validate_wave1` neutrality. |
| R2 | **`piQ` composite contaminating the PAC VAR** with commodity volatility. | Blocking | PAC VAR believes `piQ_nm` only; composite is report-only (§5.1). |
| R3 | **BK determinacy** — `pv_yh`/`pv_u_gap` forward sums now discount the redefined `yhat_au`; a 6th explosive root with no jumper = solve failure. | Blocking | Assert `n_exp==5` every gate; trace through β_c=0.95/β_w=0.98; keep `pv_yh` on `yhat_nm` if a root crosses (§5.3). |
| R4 | **I(1) levels** (`pcom_level`, `tot_level`, `ln_K_m`) leaking into forward sums / PAC VAR. | Blocking | Stationary-gap only; `q_tobin_m_gap`, `tot_gap` are deviations; levels only in backward identities (§2.1, §4.5). |
| R5 | **GDP(P)=GDP(E) closure** — wrong valuation basis / free-plug residual. | Blocking | One basic-price basis, 0.8% wedge, `yhat_dom` never redefined, `sd_gap` reported-only (§2.3). |
| R6 | **Resource-export double-count** — same iron-ore tonne in mining VA and as an independent export trend. | Blocking | `dln_x_res = 1.13·dln_Q_m` (one VA basis); build-time absorption assertion; `var(sd_gap)` as integration test (§2.3). |
| R7 | **Mining capex vs mining-VA-in-investment conflation** — double-crediting mining, inverting crowding. | Blocking | Capex→`dln_k_m` only; VA content (~98% non-mining) routed via normal bridge; import nexus wired (§2.1, §2.3). |
| R8 | **Market/non-market partition collision** — dwellings/health/edu modeled three ways. | Blocking | Three-way partition; CES clone = non-mining-MARKET (~72%); G→non-market; `yhat_nonmarket` retained (§1.3). |
| R9 | **`kappa_qk_m` not identified** (R²<0.02, spurious DOLS). | Blocking | Calibrate =1; `h_m` on annual frequency (§4.1, §4.4). |
| R10 | **Mining VA deflator / employment / capex series absent.** | Major | Gate on downloads; explicit fallbacks (§3.1, Phase 0). Reclassify dependent params to calibrated (§4.4). |
| R11 | **Stale `b1_x≈0.78`** export-persistence premise (live SA = 0.092). | Major | Dropped; re-run decomposition on SA; justify split by VA-routing not persistence (Phase 2). |
| R12 | **Non-mining CES identification gain unproven** (AU flat Phillips). | Major | GATE 1a stops on failure; calibration fallback `sigma=0.5366, alpha=0.35` (§4.1). |
| R13 | **Single-episode collinearity** (one boom for `kappa`/TFP/breaks). | Major | Fix break dates from narrative; calibrate `kappa`/TFP; estimate only `rho_qm`/`psi_qm` (§4.4). |
| R14 | **ToT income effect on consumption** under-modeled (Australia's key channel). | Major | Wired as `lambda_toti·tot_gap` in `c_hat` (§2.4); estimate, or flag omission honestly. |
| R15 | **Effort/scope realism** — 6-10 sessions too optimistic; building on a buggy base. | Major | Re-baselined 13-21; Milestone 0 prerequisite; two-milestone split (§6). |
| R16 | **Product-vs-industry I-O basis** off-by-one row indexing. | Major | Code-equality assert {601,701,801,802,901,1001}; product-row = code-row+1 (§3.3). |
| R17 | **`w_qn_m` nominal-vs-volume ambiguity** (0.117/0.1066/0.1166). | Minor | Volume share for `ln_QN`/`yhat_au`, nominal for deflator; pin one per use (§3.3). |
| R18 | **Chain-volume non-additivity** away from reference year. | Minor | Non-mining-market defined residually; deterministic drift in `tau_prod_gap`, tolerance documented. |
| R19 | **Mining COVID** — price swing mis-attributed to capacity loss. | Minor | Mining trend on chain-volume only; price in deflator block (§3.4). |

### Open questions to resolve in-flight
1. Does the SA resource-export `b1` collapse to ~0.1-0.3 (validating the SA-fix lesson) or stay high? Determines whether the export split needs any persistence treatment at all.
2. Is `psi_qm` significant? If not, `ln_Q_m = ln_QN_m` exactly (cleaner, strengthens the monetary-dampening result).
3. Is `lambda_toti` identified? If not, v1 ships without the ToT income effect (flag as a known limitation).
4. After GATE 3, do the *existing* (non-cloned) PAC blocks need to forecast `yhat_nm` too (Phase-3b), or is conditioning on the aggregate acceptable?

---

### Key file:line anchors
- Supply spine to clone: `au_pac.mod:1182-1237`; PAC blocks `:1011-1077`; trend FOCs `:1288-1337`; pinned `gamma_ulc/gamma_uck` `:562-563`.
- Gap accumulator `:1110`; `ln_QN` `:1185-1186`; `ln_Q` `:1188-1189`; `u_gap` `:1277`; hysteresis `:1290/1337/1353`; `yhat_dom` `:1528`.
- **Existing market/non-market block (retained): `:1667-1671`**; weights `:2110-2112`.
- Import-split template `:1432-1498`; dead import ECM to retire `:1411-1427`; `b4_x` to retire `:1421`.
- `s_gap`/UIP `:1399-1403`; `dln_pcom` `:1518-1519`; `tau_GST_gap` `:1648`.
- PAC mechanics: `aux/aux_pQ.mod:122` (belief AR), eqtag-ordered Φ `:100-113`; `verify_pac_chi_pv.m` (the correct `chi·max|eig|<1` bound; employment `chi=0.40` not 0.21).
- Validation: `check_bk.m` (assert `n_exp==5`), `validate_wave1.m`, `extract_irf_numbers.m`, `regen_all_artifacts.m`; `check_bk_report.txt` (`n_exp=5, max|eig|=1.087, max|steady_state|=0`).
- Data: `data/market_sector_capital.csv`; `data/build_market_sector_capital.py` (fix unit bug); `data/abs_rba/abs_5206_industry_gva.xlsx` (SA cols 119/155/156/157/160/161); `data/io_tables_australia.xlsx` (mining IOIG 601/701/801/802/901/1001); NEW `data/build_io_bridge.py`, `data/io_bridge_coefficients.csv`, `data/closure_shares.csv`, `data/estimate_mining_supply.m`, `dynare/ces_2026_calibration_nm.mat`.
- Consumed spec: `NEXT_PROJECT_export_resource_split.md` (integrate, do not run separately).


---

# 📚 REFERENCE — base AU-PAC model, backlog, archived docs

## Base AU-PAC model — block-by-block fidelity

| Block | Status | How AUSPAC gets the parameters |
|---|---|---|
| VA-price PAC | **AU-estimated** | iterative OLS (`results_va_price`), N=108, R²=0.41 |
| Wage Phillips | **AU-estimated** | BK-constrained OLS, κ_w=0.343 |
| Employment PAC | **AU-estimated** | OLS depth-3, exact χ=0.368 (`results_employment`), N=124, R²=0.86, b0_n=0.48 |
| Consumption PAC | AU-estimated (short-run) | OLS, β₀=0.23 ≈ wp1044 0.29; PV² operator not built |
| Housing inv PAC | AU-estimated (short-run) | OLS, b0_ih=0.60; price-spread on proxy pSH/pIH |
| **Business inv PAC** | **calibrated from wp1044** | Table 3.5.13 (Option 1 hybrid); AU rejects the PAC FOC (R²≈0.09) |
| Exports / Imports | short-run AU-OLS; LR borrowed | SA-data ECM; LR elasticities + energy-import block reverted to wp1044 (mining-composition issue → the active split) |
| Demand deflators | AU-OLS | per-deflator OLS; **CPI Phillips is flat** (R²=0.06, only persistence identified) |
| Supply / CES | calibrated (legit) | aggregate σ=0.5366, α=0.45, γ=0.0458 from wp1044 method; non-mining σ_nm=0.5366/α_nm=0.35 (fallback), mining α_m=0.84 |
| Financial / WACC / UIP | calibrated SS; AR(1) persistences AU-estimated | `rho_tp`/`rho_lh`/`rho_BBB`/`rho_LB_firms` estimated; `rho_s` still calibrated |
| Household credit / DSR (§3.7.2) | **AU-estimated** (exog AR(1)) | `DSR_gap` from RBA E2×F5; rationally-consistent stock pending |
| NFC accelerator (§3.7.3) | **AU-estimated** (leverage) | `lev_nfc_gap` from RBA D2 → spreads; endogenous stock pending |

**Fidelity rubric.** *AU-estimated* = every behavioural coef is an AU OLS point estimate (insignificant/wrong-signed
written back verbatim per the OLS-over-calibration convention). *AU-estimated (short-run)* = dynamics AU-estimated,
long-run target uses an HP-trend/proxy not a wp1044 FOC object. *calibrated from wp1044* = deep params imported because
AU data rejects (BI) or can't identify the restriction; documented, not a silent carryover. *calibrated (legit)* =
theoretical/SS quantities FR-BDF itself calibrates. ~40–45% of behavioural parameters are genuinely AU-estimated.

## Backlog (non-split work, deferred)
- **B1. Energy oil+gas split + HICP behavioural components** (wp1044 §3.6.4 / Appx E). Needs an AU energy price series
  (ABS 6457 petroleum sub-index, or Brent-in-AUD via RBA F11). Then split the energy-import block and promote the HICP
  food/energy reporting variables to behavioural equations.
- **B2. `rho_s` (real-exchange-rate gap)** — the `s_gap` equation carries a forward UIP term, so a bare AR(1) is
  misspecified; needs joint/IV estimation. TWI available (RBA F11).
- **B3. Trade long-run elasticities** — AU OLS gives wrong-signed/insig values (the mining-vs-non-mining composition
  artefact). **Now subsumed by the active industry split** (resource-export unification, §2 above).
- **C1. Quasi-endogenous employment/investment anchors** (wp1044 §3.4.3/§3.5.3) — replaces exogenous trend targets with
  conjuncture-responsive ones. Changes the VAR companion → `h_pac` regen + careful BK. (Same class of work as split Phase 3.)
- **C2. Rationally-consistent DSR/credit + NFC blocks** — make household debt / NFC leverage endogenous stocks (ECM) and
  add `DSR_gap`/`lev_nfc_gap` to the relevant aux-VARs + regenerate `h_pac` so agents anticipate the shocks.
- **C3. Hand-to-mouth + PV² consumption operator** (wp1044 §3.5.1) — promote `b_HtM` to estimated, build the PV² term.
- **D1. Extend `forecast_eval.m`** from 1-step to multi-horizon (h=1…8); optionally a recursive re-estimation variant.
- **D2. Two flagged model properties to review** — (a) the **large fiscal multiplier** (1%-of-GDP `eps_g` → output-gap
  +0.91%); (b) the **degenerate TFP→output transmission** (`eps_tfp_LR` σ=0.01 → ≈0 output at 1 s.d.).

## PAC-tooling roadmap (Dynare semi-structural techniques — scoped 2026-06-01)

Scoping verdict on adopting techniques from Srecko Zimic's `SemiStructDynareBasics` + the Dynare forum thread
(Brayton/Pfeifer/Adjemian), verified against the **local Dynare 7.0 source**. **Bottom line: mostly *validates* AU-PAC's
existing design** — the all-gaps formulation and monolithic `.mod` are deliberate correct responses to AU's
level-cointegration wall and a Dynare parse limitation, not debt to pay down. One safe win is done; the legitimate
remainder folds into split **Phase 3** (it all touches the belief-VAR Phase 3 rewrites anyway). Two myths corrected: the
"χ=0.21 bug" is **already fixed** in production (employment χ=0.368); AU's blocks are `kind='ll'` (stationary), so the
growth-neutrality term does not exist for them — and one must **never pass `kind=dd`** on them (it would silently corrupt
the h-vectors).

| Item | Verdict | When |
|---|---|---|
| Retire fragile depth-1 `solve_pac_chi.m` → `solve_pac_chi_exact.m` | **DONE 2026-06-01** — χ-preserving (depth-1 grid maxdiff 2e-16; `verify_pac_chi_pv` gate passes) | — |
| `yhat_au` var-model-overlap → **structural** demote/alias (NOT Srecko's rename trick) | **DONE 2026-06-02 (P3.1)** — `yhat_au→yhat_b`, bit-identical h-vectors | — |
| `pac.estimate.nls` as a χ/h **cross-check** on the channel-stripped canonical core | ADOPT-WITH-CARE | Phase 3.2 |
| `cherrypick`/`aggregate` to **generate** the `_nm`/`_m`/`_dw` sector PAC fragments (gate = h-vectors match `pac.print` to machine precision, **NOT** whole-model bit-identity) | ADOPT-WITH-CARE | Phase 3.3 |
| levels+`growth=` for the 5 existing blocks | **REJECT** (`kind='ll'`, no benefit) | — |
| levels+`growth=` for **mining** | **REJECT** — keep the no-PAC backward capacity identity | — |
| levels+`growth=` for **housing** | **DEFER** — synthetic-data pilot only, never the live block | post-Phase-3 |
| `simul_backward_model` / `solve_algo=14` / full-model residual inversion | **REJECT** — hard-errors on the 5 forward `pv_*` jumpers | — |
| Srecko's `rename=` trick as the overlap fix | **REJECT** — solves a different problem (target naming, not the var_model self-reference) | — |
| `transform_unary_ops` | **DEFER** — renumbers the state vector; only in a clean re-derive | — |

**Why mostly no:** (1) AU's level-cointegration wall (labour FOC DW=0.32; business-inv R²=0.09 robust rejection; mining
DOLS DW=0.062 spurious) defeats *any* levels target equation — the gap form is the *response* to it. (2) `cherrypick`
cannot reproduce the monolith — it omits the 5 forward leads, the `yhat_au` identity, the trade block, and the 4–5
hand-added channels per PAC equation; and `pac.estimate` cannot parse those channels (only `additive`/`optim_additive`/
`non_optimizing_behaviour` are recognised). So `cherrypick` is scoped narrowly to *generate the new sector clones* in
Phase 3, not to migrate the working monolith. Full detail: `project_dynare_pac_upgrades` memory + the `wf_1cf09af6`
workflow transcript.

**Design rationale — gap-form vs levels+`growth=`.** Why AU-PAC writes PAC in stationary-gap space (no `growth=`) rather
than the FR-BDF/ECB-BASE trending-levels + `growth=` form — including the consumption (aligned) vs housing-investment
(a real departure) decomposition, where the trend/forward-growth anticipation actually lives (`pv_yh`), the `kind='ll'`
vs `'dl'` distinction, and the cost of the gap simplification — is documented in
[`archive/PAC_GAP_VS_GROWTH_DESIGN.md`](archive/PAC_GAP_VS_GROWTH_DESIGN.md).

**Expectations regime — AU-PAC is FR-BDF's *Hybrid*.** VAR-based (E-SAT) expectations for the PAC blocks (the frozen
`h_pac_*` vectors) + model-consistent expectations for the 5 forward `pv_*` recursions (`pv_i`/`pv_i_uip`/`pv_yh`/
`pv_u_gap`/`pv_r_lh_gap` = the 5 BK jumpers = verbatim FR-BDF MCE eqs 132/133/136/137). No double-counting;
`simul_backward_model` is inapplicable (we have leads), so `stoch_simul(order=1)` is the (forced, correct) solver.
Full write-up: [`archive/ESAT_ARCHITECTURE_AUDIT.md`](archive/ESAT_ARCHITECTURE_AUDIT.md) addendum (2026-06-01).

**Two genuinely-open methodological questions** (everything else from the scoping was resolved; neither is blocking):
1. **Solve coherence** — FR-BDF solves its MCE/Hybrid by stacked-time perfect-foresight inversion (wp736 §6.1.2), not
   perturbation; for a log-linear model these should coincide, but the frozen-h + MCE-lead mix under `stoch_simul` was
   reasoned, not authority-confirmed. Cross-check a `perfect_foresight`/`extended_path` solve if ever in doubt.
2. **Forward-terms variant** — AU-PAC makes `pv_yh` (income) and `pv_u_gap` (unemployment) forward-looking, beyond
   FR-BDF's *strict* hybrid (financial PVs only); whether that materially moves IRFs vs the strict hybrid is untested.

## Archive index (root decluttered 2026-06-01 → [`archive/`](archive/))
The detailed analyses below were moved to `archive/` to leave this file as the single root entry point. They remain
in the tree (and in git history). Recover the pre-move version of any file with `git show 45d94e3:<name> > <name>`.
- `archive/CES_PRODUCTION_FUNCTION_APPROACH.md` — FR-BDF 2026 CES calibration method (γ→σ→α→μ), AU application.
- `archive/L2_REPLICATION_REPORT.md` — per-block wp1044-vs-AU comparison.
- `archive/PAC_EQUATIONS_AUDIT.md` — equation-by-equation fidelity audit + the χ/PV operator derivation.
- `archive/TRENDS_COMPARISON.md` — trend-object construction and comparison.
- `archive/ESAT_ARCHITECTURE_AUDIT.md` — E-SAT auxiliary-model / belief-VAR architecture.
- `archive/IRF_OSCILLATION_TRADE_AR_FIX.md`, `archive/IRF_TRANSMISSION_DRIFT_INVESTIGATION.md` — the Trend-vs-SA data-bug
  investigation (b1_x 0.78→0.092 on SA data) and transmission-drift diagnosis.
- `archive/BLOCK_LIMITATIONS.md` — AU data gaps per block.
- `archive/NEXT_PROJECT_export_resource_split.md` — the export resource/non-resource split spec (now CONSUMED by the
  active industry split above).

**Folded into this file and removed:** `README.md`, `RUNNING.md` (their content is §0 above) and
`NEXT_PROJECT_industry_split.md` (the full spec is the ACTIVE PROJECT section above). **Kept:**
`dynare/AUSPAC_WORKING_PAPER.{md,tex,pdf}` (the working paper — its internal links to the moved analyses now point into
`archive/`), and the sub-directory data readmes. Memory (cross-session): `project_industry_split`,
`project_current_state_2026_05_30`, etc., in the agent memory store.

## References & citation
| Source | Where |
|---|---|
| FR-BDF wp736 (Lemoine et al., 2019) | `references/wp736.pdf` |
| FR-BDF wp1044 update (Dubois et al., 2026) | `references/FR-BDF-update.pdf` |
| ECB-BASE (Angelini et al., 2019) | `references/ecb-base.pdf` |
| RBA monetary transmission (Mulqueeney, Ballantyne, Hambur 2025) | `references/RBA_mon_transmission.pdf` |

> Stephan, D. (2026). *AU-PAC: A Semi-Structural Macroeconomic Model for Australia.* Working paper, v4.0.
> Lemoine, M., et al. (2019). *The FR-BDF Model…* Banque de France WP No. 736.
> Dubois, U., et al. (2026). *Re-estimated FR-BDF.* Banque de France WP No. 1044.
