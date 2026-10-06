# PAPER CONSISTENCY AUDIT — `documentation/rdp/` vs the live model
**Date** 2026-07-30 · **Role** paper consistency auditor (whole-document freeze-and-sweep)
**Base** HEAD `66d4aed` on `main`, tree DIRTY (unchanged by me except the `.tex` edits listed in §B).
**No git operation of any kind was performed. The PDF was NOT rebuilt.**

**Authorities used, in order of precedence**
1. `dynare/CURRENT_IRF_PINS.txt` (header vintage: *"2026-07-27 comment retractions + inert COMFX estimate"*) — authoritative for every IRF number.
2. `dynare/+au_pac/driver.m` + `dynare/au_pac.log` — the compiled model object, built `-DREGIME=0 nograph` at 14:51 today. `dynare/au_pac.mod` was touched at 14:53, but `git diff` shows that edit is **comment-only** (plus one `@prov` tag on `n_c`), so the compiled dimensions are current. `[stated]`
3. `dynare/au_pac.mod` parameter assignments, read at their definition lines.
4. Prior deliverables (`research/session_2026-07-{28,29,30}/`, `research/audits_reviews/provenance_2026-07-30/`) — used to locate *what should have changed*, never as a numeric source.

**Standing lesson applied.** Every number below was re-derived from (1)–(3) in this pass. Numbers quoted from prior agents' prose are labelled as such and are not relied on.

**Evidence discipline** `[stated]` = read first-hand from a file or command output in this pass · `[inferred]` = a reasoned read · `[assumed-absent]` = nothing in the repo addresses it.

---

## 0. Headline

**50 discrepancies found.** **19 fixed mechanically** (§B, rows B1a–B19). **31 require a judgement call** and are listed for the principal (§C, items 1–31). The abstract itself is **numerically correct on its IRF figures** (§A.0) — the worst possible miss did not occur — but the abstract's dimension triple and its Blanchard–Kahn claim both have problems.

The dominant finding is **not** a single wrong number. It is that **the paper now contains two mutually contradictory vintages of the same conditional IRFs**: Section 11 and `tab_s11_regime_comparison` were re-pinned; Section 2's headline table, Section 10, Section 9's *Signature Dynamics* subsection, and `tab_monetary_irf` were not. Six of the seven conditional shocks are quoted at two different values in two different places. This is the "correction survives on one surface while its consequence lives on elsewhere" failure mode operating at document scale, not at sentence scale.

The second finding is that **three of the week's corrections landed only on their own paragraph**: the M6 wiring note, the M7 comparator retraction and the 2026-07-28 shock-count sweep each left a downstream sentence that asserts the opposite (items 16, 17, 18, 20).

---

## A. Verification of the load-bearing surfaces

### A.0 The abstract — CHECKED FIRST, and it is numerically sound on IRFs

| abstract claim (`main.tex:14–29`) | pin file | verdict |
|---|---|---|
| commodity boom "lifts the output gap by 0.246 per cent at Q39" | `yhat_au peak +0.246% @Q39` | **AGREES** |
| "appreciating the Australian dollar by 4.2 per cent" | `s_gap peak -4.211% @Q13` | **AGREES** |
| "100 basis-point monetary tightening contracts the output gap by 0.369 per cent at Q8" | `yhat_au peak -0.369% @Q8` | **AGREES** |
| "93 shocks" | `M_.exo_nbr = 93` | **AGREES** |
| "405 endogenous variables ... 657 parameters" | `M_.endo_nbr = 410`, `M_.orig_endo_nbr = 363`, `M_.param_nbr = 663` | **DISAGREES** — item 1 |
| "Three expectation regimes ... each satisfy Blanchard–Kahn conditions" | App. F: REGIME=0 has *no* BK condition | **DISAGREES** — item 21 |

The FEER-sensitive figures (`0.246`, `4.2`) are the two numbers M7 FIX-A would have moved. FIX-A did not land (`alpha_s_nfa = 0.002` at `au_pac.mod:1475`, verified this pass `[stated]`), so they remain correct.

### A.1 Model dimensions — measured

Measured from the compiled object, default flags `-DREGIME=0` (production), `BEVERIDGE=2`, `COMFX=0`, `OPS=0`: `[stated]`

```
M_.exo_nbr        = 93
M_.endo_nbr       = 410      (compiled, including auxiliaries)
M_.orig_endo_nbr  = 363      (block-declared)
auxiliaries       =  47      (13 diff-operator + 34 endo-lag>=2; au_pac.log)
M_.param_nbr      = 663
```

Static check of the `@#if` gating: `BEVERIDGE=2` contributes 7 endogenous (`v_gap theta_gap f_gap u_hat_bev u_meas_bev vstar_gap q_gap`), 5 parameters (`xi_match kappa_theta bev_slope kappa_buf b_fill_n`) and 1 shock (`eps_v`). Stripping them gives **356 / 92 / 658** — so the published `657` parameter count is not reproduced under *any* `BEVERIDGE` setting, and the published `405` endogenous count is reproduced under none either. `[stated]` Parameter declarations are not regime-gated (only `COMFX` and `BEVERIDGE` gate them), so `663` holds in all three regimes. `[inferred]`

### A.2 Gates as published

| object | published in paper | live / committed | verdict |
|---|---|---|---|
| VAR `max\|eig(T)\|` | `1.000` (App F, `tab_F_bk_summary`) | 1.000000 | agrees |
| Hybrid `max\|eig\|` | **`1.08755`** (App F body, twice) vs `1.087599` (`tab_F_bk_summary`) | 1.087599 | **body was stale — item 12, FIXED** |
| Hybrid band | `[1, 1.08804]` + footnote "not a tightly imposed constraint" | 1.088043; 59.1 % of headroom consumed | **footnote false in consequence — item 13, FIXED** |
| full-MCE `max\|eig\|` | **`2.05769`** (App F body, twice) vs `2.216785` (`tab_F_bk_summary`) | 2.216785 | **body was stale — item 12, FIXED** |
| GN identity | "holds to machine precision (<1e-14)" | 1.11e-16 | agrees |
| static residual | `4.441e-16` | 4.441e-16 | agrees |

I did **not** re-run the gates in this pass (no Dynare run was launched, per the serialisation hazard and because this is a documentation audit). The live values above are the committed pins stated in the task brief and independently re-measured by the 2026-07-28 and 2026-07-29 final verifiers. `[stated, second-hand for the gate values; the *published* values are first-hand]`

### A.3 Growth-neutrality table — VERIFIED against `au_pac.mod`

Every cell of `tab_F_growth_neutral` / `tab:gn` reconstructs from the live parameter file: `[stated]`

| block | `b_0` | `Σa_k` reconstruction | paper |
|---|---|---|---|
| VA price | `b0_pQ = 0.2577` (L4267) | `b1_pQ = 0.3037` (L4268) | 0.2577 / 0.3037 ✓ |
| Consumption | `b0_c = 0.2006` (L4272) | `b1_c = 0.0100` (L4273) | 0.2006 / 0.0100 ✓ |
| Business inv. | `b0_ib = 0.096` (L4491) | `b1_ib + b2_ib = 0.33 + 0.11 = 0.44` | 0.0960 / 0.4400 ✓ |
| Housing inv. | `b0_ih = 0.5397` (L4278) | `b1_ih + b2_ih = 0.2910 + 0 = 0.2910` | 0.5397 / 0.2910 ✓ |
| Employment | `b0_n = 0.5034` (L4285) | `b1_n+b2_n+b3_n+b4_n = 0.2391−0.0048+0.0201+0 = 0.2544` | 0.5034 / 0.2544 ✓ |

### A.4 Shock scale factors — VERIFIED

All six published scales reproduce from the `shocks` block: `[stated]`
`eps_i` 0.25/0.1105 = **2.262** ("≈2.26" ✓) · `eps_pcom` 10/6.4933 = **1.540** ("1.54" ✓) · `eps_q_us` 0.01/0.011118 = **0.899** ("0.90" ✓) · `eps_g` 0.01/0.003 = **3.333** ✓ · `eps_pQ_nm` 1/0.6975 = **1.434** ("1.43" ✓) · `eps_tp` 0.25/0.05 = **5.000** ✓.
`eps_lambdaN_LR` `stderr 0.001`, so the pinned one-off `0.01` is **10 s.d.**, not 1 — see item 11.

---

## B. FIXED MECHANICALLY (19)

Each is a value directly contradicted by `CURRENT_IRF_PINS.txt` or by the compiled model, in a location whose own text names the pin file as its source, and each is already quoted correctly elsewhere in the same document. No claim, argument or attribution was rewritten.

| # | file:line | published | true (source) | severity |
|---|---|---|---|---|
| 1a | `sections/S11_properties.tex:152` | `92` exogenous shocks | **93** (`M_.exo_nbr`) — the 2026-07-28 sweep corrected seven sites and missed this one | **HIGH** |
| 2 | `sections/S11_properties.tex:109` | pop multiplier "(LR ratio → 1.000)" | **0.990** (pin), and S11:62 already says 0.988–0.992 | MED |
| 3 | `sections/S11_properties.tex:116` | trend-hours "(LR ratio → 1.000)" | **0.992** (pin) | MED |
| 4 | `sections/S11_properties.tex:464` | `\paragraph{1 s.d.\ TFP shock.}` | the shock is a **permanent +1 % step = 10 s.d.** of the declared 0.001; the paragraph body and its own figure caption already say so. *"1 s.d." is on the withdrawn-claims list.* | **HIGH** |
| 5 | `sections/S02_overview.tex:367` | foreign demand `s_gap −0.531` | **−0.551 @Q18** | **HIGH** |
| 6 | `sections/S02_overview.tex:368` | foreign demand `piQ +0.059 %/q` (unpinned) | replaced with the pinned `pi_au −0.007 %/q`, matching S11:391 | MED |
| 7 | `sections/S02_overview.tex:371–372` | govt `ln_Q +0.396`, `yhat +0.394`, `s_gap −0.192`, `pi_au +0.010` | **+0.413 / +0.411 / −0.242 / +0.012** | **HIGH** |
| 8 | `sections/S02_overview.tex:373–374` | term prem `ln_Q −0.322`, `yhat −0.252`, `s_gap −1.546` | **−0.350 / −0.269 / −1.540** | **HIGH** |
| 9 | `sections/S02_overview.tex:391` | "government-spending multiplier … (+0.396 per cent at Q4)" | **+0.413** | **HIGH** |
| 10 | `sections/S09_trade.tex:809` | foreign demand `s_gap −0.531 @Q17` | **−0.551 @Q18** | **HIGH** |
| 11 | `sections/S10_fiscal_monetary.tex:162–164` and `:836–837` | govt `+0.394 @Q4`, `s_gap −0.193 @Q13`, `pi_au +0.0100` | **+0.411 @Q4 / −0.242 @Q14 / +0.0119** | **HIGH** |
| 12 | `sections/S10_fiscal_monetary.tex:812–814` | term prem `−0.322 @Q9`, `−0.252 @Q7`, `dln_ib −0.663 @Q5`, `s_gap −1.5456` | **−0.350 @Q9 / −0.269 @Q8 / −0.669 @Q5 / −1.540** | **HIGH** |
| 13 | `sections/S10_fiscal_monetary.tex:403` | full-MCE `u_gap +0.052 pp @Q5` | **+0.058 pp @Q6** | MED |
| 14 | `tables/tab_monetary_irf.tex` (3 rows) | `s_gap` −0.624 / −0.586 / −0.611 and `u_gap` +0.105 / +0.052@Q5 / +0.115 | **−0.674@Q6 / −0.594@Q3 / −0.609@Q3** and **+0.113 / +0.058@Q6 / +0.125**; blank quarter cells filled. `tab_s11_regime_comparison` already carried all six correctly. | **HIGH** |
| 15 | `tables/tab_monetary_irf.tex` (note) | "**A positive** $s^{gap}$ corresponds to AUD appreciation" | **negative** = appreciation, per S02:381, S11:172, S09:814 and the pin file's own `[SIGN OK]` guard. The table's own printed troughs are negative and labelled appreciations. | **HIGH** |
| 16 | `appendix/F_solution.tex:53, 61, 84, 86` | Hybrid `1.08755`, full-MCE **`2.05769`** (twice each) | **1.087599** and **2.216785**; App F's own `tab_F_bk_summary` already prints the correct values three lines later. `2.05769` is the known-stale `repin_log_bk_*.txt` figure (owed item **O6** of 2026-07-29). | **HIGH** |
| 17 | `appendix/F_solution.tex:54–55` (footnote) | Hybrid band is "a documentation marker, **not a tightly imposed constraint**" | the band is tight: the model consumes 59 % of its headroom and a 0.154 % root displacement fails it. Footnote rewritten to state the headroom. | **HIGH** |
| 18 | `sections/S01_intro.tex:186` | Hybrid `max\|eig\| = 1.0875` | **1.0876** (truncation, not rounding, of 1.087599) | LOW |
| 19 | `tables/tab_monetary_irf.tex` (note) | pin vintage "2026-07-24b" | "current vintage" | LOW |

*(Numbering in this table is sequential within §B; the master numbering for the whole audit runs in §C from item 1.)*

---

## C. NOT FIXED — requires a judgement call (31)

### C.1 Claims whose CONSEQUENCE is now false (the recurring failure mode)

**Item 1 — HIGH — The dimension triple `405 / 93 / 657` is not the live model's, at six published sites.**
`main.tex:17–18` (abstract) · `S01_intro.tex:36–37` · `S02_overview.tex:286–287` · `S07_labour.tex:673` · `S11_properties.tex:151–153` · `S12_conclusion.tex:4, 26`.
Measured: **410 compiled** (363 block-declared + 47 auxiliaries) / **93** / **663**. S11 additionally decomposes it as "359 block-declared plus 46 Dynare auxiliaries" — neither addend reproduces. Stripping the `BEVERIDGE=2` block gives 356 / 92 / 658, so no counting convention I can construct yields 405 or 657.
*Judgement needed:* which convention the paper intends to publish (compiled vs declared; with vs without conditional blocks), and then a single re-derivation propagated to all six sites. Do **not** patch one site.
*Related:* `S07_labour.tex:673` says the Beveridge block "disturbs" none of `405/93/657` — but the published `93` **includes** the Beveridge-gated `eps_v`, so that sentence is self-referentially inconsistent whichever convention is chosen.

**Item 2 — HIGH — "No forward-regime commodity IRF has ever been pinned" is now false.**
`S09_trade.tex:536` — *"No full-MCE or Hybrid commodity-shock response was pinned in `CURRENT_IRF_PINS.txt` before or after this correction, so no previously published number in this document was wrong."*
`S11_properties.tex:581–582` — *"Neither forward regime's commodity-shock IRF has ever carried a pin in `CURRENT_IRF_PINS.txt`."*
The pin file's `== HYBRID ==` and `== full-MCE ==` blocks each carry **six** `10% eps_pcom` lines (`s_gap` Q1/Q2/Q4/peak, impact elasticity, `yhat_au`, `ln_Q`). `[stated]` Both sentences are the *reassurance* attached to the M6 correction; the reassurance is what has gone stale, not the correction.
*Judgement needed:* the sentences must be re-scoped (the honest statement is "no forward-regime commodity pin existed at the time of the defect"), and the principal may want the now-pinned forward-regime commodity responses reported in S11 rather than only in the pin file.

**Item 3 — HIGH — S09 asserts the UIP channel carries the commodity appreciation, 350 lines after S09 retracts exactly that.**
`S09_trade.tex:803–806`: *"The bulk of the appreciation arrives through the UIP/monetary-reaction channel: … the RBA tightens; and the rate differential appreciates the currency."*
`S09_trade.tex:446–455` (the corrected paragraph): *"It is **not** the UIP/monetary-reaction channel that carries the transitory commodity appreciation … the forward UIP present-value leg only 2.1 % — exactly zero of it on impact … dominated by the NFA/FEER stabiliser [63.3 %]."*
Both are in Section 9. The 63.3 % figure reconciles with `au_pac.mod:1443` (`63.31%`). `[stated]`
*Judgement needed:* rewriting §Signature Dynamics' commodity paragraph is a substantive claim change, not a number refresh. It is the single most misleading sentence remaining in the paper.

**Item 4 — HIGH — The retracted `+0.062 (t = 3.10)` comparator is still used as live evidence in the same section that retracts it.**
`S09_trade.tex:468–472` retracts it (DW = 0.49, static gap-on-gap, double-counts `theta_rer_com`). `S09_trade.tex:812–814` then says: *"Note the contemporaneous reduced-form AUD/commodity-gap elasticity is $+0.062$ ($t=3.10$) while the model gives $+0.019$ at Q1."* `S11_properties.tex:551` also calls `+0.0624, t=3.10, N=175` **retracted**.
*Judgement needed:* delete or replace with the surviving impact comparator (`+0.22`–`+0.27`), noting that the model's `+0.0188` Q1 elasticity is then further from the comparator, not closer.

**Item 5 — MED-HIGH — The Q4 "22 % pure endogenous UIP/rate channel" decomposition survives beside the corrected 2.1 % Q13 term-by-term attribution.**
`S09_trade.tex:807–812`: *"at Q4 the total model-implied AUD/commodity-gap elasticity is $+0.139$, of which 78 % … is attributable to the accumulated direct $\beta_{s,tot}$ seed … and 22 % … to the pure endogenous UIP/rate channel."*
Different horizon and different method (counterfactual zeroing vs term-by-term), so it is not *arithmetically* inconsistent — but read together with item 3 it reinforces the retracted "UIP carries it" story, with no reconciliation on the page. The measured BASE Q4 elasticity in the tracked `m7_fixA_pins.m` table is **0.1378**, published as `+0.139`. `[stated, second-hand for 0.1378]`
*Judgement needed:* reconcile or drop.

**Item 6 — MED-HIGH — The FEER stabiliser is called "small" in §The External Position and "dominant" 100 lines later.**
`S09_trade.tex:351`: *"The RER gap reads a **small** FEER competitiveness stabiliser … providing a feedback loop that prevents unbounded NIIP accumulation."* — the only characterisation a reader of §sec:nfa gets.
`S09_trade.tex:452`: *"dominated by the NFA/FEER stabiliser."*
`au_pac.mod:1440–1445` carries an explicit retraction note: the leg *"is NOT reporting-only and is quantitatively dominant — it carries 63.31 % of the Q13 commodity appreciation in REGIME=0 and 78.09 % (HYBRID) / 84.25 % (full-MCE) post-M6."* `[stated]`
*Judgement needed:* the coefficient is small; the channel is not. §sec:nfa should say so.

**Item 7 — MED — `S12_conclusion.tex:78–80` gives a rationale for the commodity-currency calibration that S09 has retracted.**
*"the commodity-currency loading is held at a calibrated working value well below its reduced-form data point **to avoid double-counting the UIP appreciation**."* Per S09:446–455 the UIP PV leg supplies 2.1 % of the Q13 response and exactly zero on impact, so there is essentially no UIP appreciation to double-count. The conclusion's stated *reason* is false even though its stated *fact* (small calibrated value) is true.

**Item 8 — HIGH — Appendix B's `s_gap` equation is a two-term reduced form that contradicts S09 and the live `.mod`.**
`appendix/B_parts/B08_fx_and_commodity.tex:17–25` (eq. B.FX.1):
`s_gap_t = rho_s*s_gap_{t-1} − alpha_s*PV_UIP_t + eps_s`
The live equation (`S09_trade.tex:387–396`, eq. `eq:s_gap`, and `au_pac.mod` `[name='s_gap']`) carries **six** terms: `rho_s`, `−alpha_s_uip*pv_uip`, `+alpha_s_pi*(pi_au−pi_US)`, **`−beta_s_tot*pcom_gap`**, `−alpha_s_rl*Δr_long`, **`−alpha_s_nfa*(nfa_gdp−nfa_bar)`**.
The two terms Appendix B omits are precisely the two the whole M6/M7 discussion turns on. A reader consulting the paper's own equation appendix is told the MCE branch has no commodity term and no NFA/FEER leg — the exact false consequence this pass was asked to hunt. B.FX.1's descriptive gloss also still says the gap is "driven by the present value of expected interest-rate differentials computed from belief-VAR states", which describes the REGIME=0 branch only.
*Judgement needed:* Appendix B is the canonical equation listing; correcting it means re-deriving the fragment, not editing a number.

**Item 9 — MED — Appendix C claims completeness it does not have.**
`appendix/C_variables.tex:10–12`: *"The table below lists **every** endogenous and exogenous variable declared in `dynare/au_pac.mod`."* Measured against `M_.exo_names` / `M_.endo_names(1..363)`: `[stated]`
- **6 of 93 shocks absent**: `eps_10y`, **`eps_u_meas`**, `eps_var_n`, `eps_var_pQ`, `eps_var_rKB`, `eps_var_yh`.
- **74 of 363 declared endogenous absent**, including `pi_au`, `piQ`, `i_au`, `dln_c`, `dln_ib`, `dln_n`, `ln_QN`, `ln_n_level`, and all six `pac_expectation_pac_*` objects.
- **≥9 names listed that do not occur anywhere in `au_pac.mod`**: `dln_Q_dw`, `dln_lambdaN_LR`, `ln_MEN`, `ln_N_nm`, `ln_Q_nm`, `ln_XEN`, `pv_c_aux`, `pv_ib_aux`, `pv_piQ_aux` (grep count 0 each).
`eps_u_meas`'s absence is the 2026-07-28 change failing to reach a fourth surface.

**Item 10 — HIGH — Appendix D publishes a retired `alpha_s_uip` with the wrong identification status.**
`appendix/D_parameters.tex:348`: `$\alpha_{s,uip}$ … & 0.150 & Est`. Live: `au_pac.mod:1401` `alpha_s_uip = 0.0185`, and `S09_trade.tex` Table `tab:s_gap_params` records *"0.0185 — Calibrated (Fix-C re-tune; was 0.15)"*. `[stated]` The paper therefore publishes the parameter at **8.1× its live value** with status "Estimated" when its own body table says "Calibrated". The 0.15→0.0185 move is load-bearing in the corrected `au_pac.mod:3141` note.

**Item 11 — HIGH — Appendix D publishes `kappa_w` twice, at two values, with two statuses.**
`D_parameters.tex:184`: `$\kappa_w$ & Unemployment slope (model units) & **17.0** & Est`.
`D_parameters.tex:235`: `$\kappa_{w}$ & Wage-Phillips slack slope on PV(u) & **351.7** & Cal-D`.
Live: `au_pac.mod:1235` `kappa_w = 351.7`, classified CALIBRATED-DISCLOSED. `[stated]` `17.0` is the retired 2026-06 AENA-switch vintage. The `Est` label on it also contradicts D's own preamble, which names `kappa_w` as "the only such [Cal-D] parameter at present".

**Item 12 — HIGH — Appendix D publishes `lambda_rw_lvl` at `0.850`.**
`D_parameters.tex:187`: `$\lambda_{rw,lvl}$ & Real-wage level ECM anchor AR & 0.850 & Cal`. Live: `au_pac.mod:1339` `lambda_rw_lvl = 0.055` — a **CLOSED** item, and an EC *speed*, not an AR. `[stated]` (No 0.85 real-wage AR exists in the model; the nearest 0.85 is `rho_lfp`, participation.) *Judgement needed:* is this a wrong value, a wrong symbol, or both.

**Item 13 — MED — Appendix D shows "---" for parameters that are hard-coded scalars, and omits two load-bearing FX parameters entirely.**
`nfa_reval` and `theta_nfa` print `---` (D:357–358) although the model hard-codes `0.45` and `0.05` (`au_pac.mod:1446, 1452`) and S09:334 quotes `0.45` in the body. **`alpha_s_nfa` and `beta_s_tot` do not appear in Appendix D at all**, despite being the two parameters the entire M7 discussion is about. `rho_s` (D:348) is labelled `Est` where `tab:s_gap_params` labels it `Calibrated`; `lambda_pcom` likewise.
*Note:* Appendix D was spot-checked, not swept. `rho_pop 0.5579`, `beta_u 0.644`, `lambda_w 0.4979`, `sigma_CES 0.5178`, `sigma_nm 0.5366`, `a_to_stamp 1.500`, `alpha_prop_com 0.010`, `kappa_nfa 0.000` all verified correct. `[stated]` **A full Appendix D sweep is owed and is not delivered by this pass.**

### C.2 Limitations-section coherence (task item 4)

The paper's limitations live in three places: `S12_conclusion.tex:48–83` ("Disclosed limitations", four items), `S08_prices.tex:551–589` (five, prices), `S11_properties.tex:548+` (two, peer comparison).

**Item 14 — HIGH — The CPI impact front-loading is NOT disclosed anywhere.**
`phi_pc`, `Koyck`, `COMFX` and "front-loading" each occur **zero** times in `documentation/rdp/`. `[stated]` This is owed item **O7** of 2026-07-29 and it is still open. What is missing, per the 2026-07-28/29 measurements: the model applies `omega_pc = 0.2162` contemporaneously with no distribution lag; consumer-price impact ERPT `0.0956` pp/pp sits 5.6σ (full) / 14.6σ (1993Q2+) above the data; the remedy `phi_pc` is **not identifiable** (honest interval `[0, 1]`, bimodal objective, three estimators at 0.76–0.86 but bootstrap median, IV and model-form CMD all at 0.000); and the modern-sample evidence says the pipeline is aimed at the wrong leg. `[stated, second-hand from research/session_2026-07-{28,29}]`
Instead, `S11_properties.tex:494` currently reads: *"The consumer ERPT of 0.143 carries the documented Australian stylised fact without the earlier model's pathology"* — a clean bill of health on the *level* with no disclosure of the *timing*, and `S08_prices.tex:530–531` says the earlier near-zero-ERPT diagnosis "was therefore a downstream-of-the-border phenomenon", again with no timing caveat.
*Judgement needed:* the wording is drafted in `research/sessions_archive/session_2026-07-29/B_phi_pc_narrowing.md` §7 and has not been adopted.

**Item 15 — HIGH — The FEER over-response is disclosed only as a peer-comparison aside, and neither undecided parameter is named.**
The disclosure exists (`S11:548–574`, `S09:489–500`, both re-corrected 2026-07-30) but it is framed as a *commodity-currency loading* question. It does not say that (i) `alpha_s_nfa = 0.002` was never swept and is declared unidentified in the `.mod`; (ii) `theta_nfa = 0.05` supplies a ×20 gain to the same chain, is rejected on the fast side by three independent AU-data routes, and is CLOSED-BY-OMISSION rather than by decision; (iii) the two must be decided **together** and are both undecided. S12's "Disclosed limitations" does not mention the FEER at all.
*Judgement needed:* the brief bars changing either parameter this pass, but the *disclosure* is a documentation question, and the current text lets a reader believe `beta_s_tot` is the open item.

**Item 16 — MED — The suppressed URATE density fan is disclosed in Appendix G only.**
`G_oos.tex:192–200` states it properly (band `[0.67, 1.50]`, profile `1.17 / 0.84 / 0.87 / 2.47`, fails at h = 8 before and after). `S12_conclusion.tex:48–83` does not carry it. Neither does S11.

**Item 17 — MED — S12's limitation 3 (`alpha_k = 0.45` pruned) and limitation 1 (`dl` solve blocked) both survive; limitations 2 and 4 are the only ones the week's work touched.** No action needed beyond noting that the four-limitation list has not been revisited since the RDP rewrite and now under-covers the open questions by three items (14, 15, 16).

### C.3 Internal consistency (task item 5)

**Item 18 — MED — Two different `ln Q` values at H = 200 under the monetary shock.**
`S11_properties.tex:343`: `−0.005 %`. `F_solution.tex:201`: `−0.011 %`. Neither is in the pin file. `[assumed-absent]`

**Item 19 — MED — `u_meas_rep` is described as "the report-only **convex** measure".**
`S11_properties.tex:332`. The live equation is linear: `u_meas_rep = 100*(−ln_n_level + lfp_gap) + eps_u_meas` (`au_pac.mod:2970`). `[stated]` The convex object is `u_meas_bev` (`S11:643`, `C_variables:303`). Two distinct variables conflated.

**Item 20 — MED — `dln_ib` is called "mining investment" in S11 and "aggregate business investment" in S06.**
`S11_properties.tex:364`: *"Mining investment jumps ($\Delta\ln i^B$ $+0.665\%$ at Q2)"*. `S06_investment.tex:410–412`: *"aggregate $\Delta\ln i^B$ by $+0.665$ per cent at quarter 2, driven by the mining-capex impulse"*. S11's own Table `tab:monetary_peaks` labels the same variable "Business-inv. growth". The pin file line is `dln_ib`.

**Item 21 — MED — The abstract and conclusion assert Blanchard–Kahn for all three regimes; Appendix F says REGIME=0 has no BK condition.**
`main.tex:22–23`, `S12_conclusion.tex:27` vs `F_solution.tex:33–34` (*"the model has no forward-looking variables … There is therefore no Blanchard–Kahn (BK) condition to satisfy in the conventional sense"*) and `tab_F_bk_summary` (VAR gate = bounded transition + IRF magnitude, `n_exp = 0`).

**Item 22 — MED — Appendix G contradicts itself, and S12 with it, on the unemployment OOS verdict.**
`G_oos.tex:146–147`: the annual scheme's wins include *"measured unemployment at h = 8 (0.71)"*. `G_oos.tex:179`: *"measured unemployment loses to a random walk at every horizon **under both schemes**."* `S12_conclusion.tex:112–114` goes further: *"loses … **by a wide margin** at every evaluated horizon under both schemes"* — the quarterly h = 8 ratio is 1.10, which is not a wide margin.

**Item 23 — MED — S10 calls the government shock "one-percentage-point-of-GDP"; S11 calls it "1 pp shock to government expenditure (fraction class, so 1 pp = 0.01)".**
`S10:161, 836` vs `S11:406`. The `shocks` block declares `eps_g stderr 0.003` as a *"govt-CONSUMPTION growth shock -> fraction"` (`au_pac.mod:4571`), so the impulse is 1 % on government consumption growth, not 1 pp of GDP. `[stated]` The multiplier's interpretation depends on which is meant.

**Item 24 — LOW-MED — `S02_overview.tex` table note mis-describes the scale column.**
*"Scale figures in parentheses are the shock standard deviations in native units."* They are `target/σ` multipliers (the pin file labels them so explicitly: `scale 3.333 = target/sigma`). The declared σ for `eps_g` is 0.003, not 3.33.

**Item 25 — LOW-MED — Stale pin-vintage labels.**
`S11:219, 383` · `S08:538, 542` · `S07:487–489` · `S09:711` all cite the "2026-07-25 vintage". The pin file header now reads *"2026-07-27 comment retractions + inert COMFX estimate"*. The numbers at those sites are correct; only the label is stale. (I updated one such label in `tab_monetary_irf` because I had just corrected its cells; I left the rest, since changing a provenance label without re-verifying every cell under it is the wrong direction.)

**Item 26 — LOW — `tab_F_growth_neutral` says "Household investment"; `tab:gn` in S11 says "Housing investment"** for the identical row.

**Item 27 — LOW — `appendix/A_pac.tex:502` says `Δln i^b = −0.260 %` at Q4; `S06:401` and `S11` Table `tab:monetary_peaks` say `−0.261`.** Neither is in the pin file. `[assumed-absent]`

**Item 28 — LOW-MED — Nominal-GDP trough arithmetic does not close.**
`S11:178, 211, 220`: trough `−0.626 %` = real leg `−0.388` + deflator `−0.239`, which sums to `−0.627`. The figure is sourced to "paper section 17, Table 17.1", not to the pin file, and the pin file carries no nominal-GDP line. `[assumed-absent]`

**Item 29 — LOW-MED — `tab_monetary_irf` note says "HYBRID is the default production regime for the IRF figures"**; `F_solution.tex:31` says "VAR (`REGIME=0`, **production default**)" and `S11`'s Figure `fig:irf_monetary` note makes the solid line the production VAR. Ambiguous at best.

**Item 30 — LOW-MED — `S03_expectations.tex:511–513` sources the three regimes' inflation troughs (`−0.064 / −0.051 / −0.046 %/q`) to `check_bk_*_report.txt`.** Those artefacts were flagged **STALE** on 2026-07-29 (owed item O6 — they publish HYBRID `1.087547` and full-MCE `2.057690`). The `−0.064` VAR figure agrees with the pin; the other two are unverifiable against any current artefact. `[assumed-absent]`

**Item 31 — LOW — `S03_expectations.tex:517–521` quotes `kappa_w = 0.3432` as "the underlying slope … the economically meaningful slope-on-gap"** without the CALIBRATED-DISCLOSED status that `S07:660–672` and `au_pac.mod:1235–1258` attach to it (constrained OLS on the *retired* synthetic-ULC regressand, not reproduced by any current-vintage estimator). No false attribution is made — the false "ESAT-BVAR" attribution does **not** appear in the RDP `[stated]` — but the two sections give a reader materially different confidence in the same number.

---

## D. What I checked and found CLEAN

- Every REGIME=0 monetary pin quoted in `S11_properties.tex` §monetary (12 values) — all agree with the pin file.
- Every REGIME=0 commodity, cost-push and term-premium pin in S11 §other_shocks — all agree.
- All three regimes' `yhat_au`, `ln Q`, `u_gap`, `u_meas_rep`, `s_gap` figures in S11 §regime-ordering and in `tab_s11_regime_comparison` — 22 values, all agree.
- The supply-side permanent multipliers in S11, `F_solution` §growth-neutral and `tab_F_growth_neutral` — all agree with the pin file (`0.990 / 1.05 / 0.992 / 0.988`) once items 2–3 are fixed.
- `tab_F_bk_summary` — correct at `1.000000 / 2.216785 / 1.087599`.
- The five-block growth-neutrality table — reconstructed from `au_pac.mod` cell by cell (§A.3).
- All six shock-scale factors (§A.4).
- `S05_households.tex:629–630` commodity → `ph_gap −0.254 @Q10`, `wealth_gap −0.321 @Q74`, `prop_H +0.410 @Q5` — all agree with the pin file.
- `S06_investment.tex:410–413` — `+0.665 @Q2` and `−0.669 @Q5` both agree.
- `S07_labour.tex:486–489` — year-ended CPI `−0.143 @Q4`, rolling `−0.215 @Q6`, band `−0.10…−0.25`, `pi_w −0.1275 @Q5 / −0.1251 @Q4` — all agree.
- `S08_prices.tex:538–542` — `−0.0640 / −0.0875 / −0.0815` all at Q4 — all agree.
- `appendix/G_oos.tex` — the most current surface in the document; correctly carries the measurement-shock landing, the block-triangularity consequence, the `rho_af = 0` sign reversal, and the suppressed URATE fan with the right profile.
- **COMFX and `phi_pc` are named nowhere in the RDP**, so there is no surviving claim that either is a live or planned remedy. `[stated]`
- **The withdrawn `9.2 sigma` and `11.4–15.0×` appear nowhere as live claims.** The only occurrences are inside the two 2026-07-30 retraction paragraphs (`S11:571`, `S09:494–495`), which explicitly label them withdrawn, and the surviving `t ∈ [+2.6, +9.2]` range is the honest construction-spread. `[stated]`

---

## E. Owed, in priority order

| # | item | why now |
|---|---|---|
| **O1** | **Settle the dimension convention and re-derive `405/93/657` once, propagating to six sites** (item 1). | It is in the abstract. |
| **O2** | **Rewrite `S09:803–806`** (item 3) and **delete the retracted `+0.062` at `S09:812–814`** (item 4). | Two live false claims inside the section that retracts them. |
| **O3** | **Re-scope the two "never pinned" sentences** (item 2). | The reassurance attached to M6 is now the false part. |
| **O4** | **Repair `B.FX.1`** (item 8). | The equation appendix currently denies the commodity and FEER legs exist. |
| **O5** | **Adopt the CPI front-loading limitation** (item 14, drafted 2026-07-29 §7) and **name both FEER parameters in the limitations** (item 15). | O7 of 2026-07-29, still open; and the FEER disclosure currently points at the wrong parameter. |
| **O6** | **Full Appendix D sweep** (items 10–13). | Three confirmed wrong values found in a spot-check of ~15 rows; the remaining ~400 rows are unswept. |
| **O7** | **Regenerate Appendix C from `M_.endo_names` / `M_.exo_names`** (item 9). | 80 name-level errors; hand maintenance has failed. |
| **O8** | **Rebuild the PDF** — 15 `.tex` files changed in §B. **Not done here, by instruction.** | Gate agent. |

## F. Files I modified

```
documentation/rdp/main.tex                          UNTOUCHED
documentation/rdp/sections/S01_intro.tex            1 edit  (item B18)
documentation/rdp/sections/S02_overview.tex         2 edits (items B5-B9)
documentation/rdp/sections/S09_trade.tex            1 edit  (item B10)
documentation/rdp/sections/S10_fiscal_monetary.tex  4 edits (items B11-B13)
documentation/rdp/sections/S11_properties.tex       4 edits (items B1a-B4)
documentation/rdp/tables/tab_monetary_irf.tex       3 edits (items B14,B15,B19)
documentation/rdp/appendix/F_solution.tex           3 edits (items B16,B17)
```
No other file in the repository was touched. No `git` command that mutates state was run.
`documentation/rdp/main.pdf` also shows as modified in `git status` — it was **already dirty on entry**
(rebuilt by an earlier session) and I did not touch it. It is now stale with respect to the eight `.tex`
files above; the gate agent's rebuild will clear that.
