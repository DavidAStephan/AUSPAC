# AU-PAC working-paper rewrite — STYLE GUIDE (authoritative for all section writers)

Every section writer MUST follow this. The paper is a **ground-up rewrite** of the AU-PAC model
documentation, integrated-thematic structure (estimation tables live inside each block chapter).
Source of truth: `dynare/au_pac.mod` (HEAD, post `kappa_debt` split). Numbers: the
`paper_GROUND_TRUTH_2026-06-28.md` manifest and the per-block specs in `model_spec/`.

Pipeline: markdown -> pandoc -> LaTeX (`paper_header.tex`) -> tectonic -> PDF. Write **pandoc-flavoured
markdown with LaTeX math**. Figures: `![caption](paper_artifacts/NAME.png)`. References to the repo's
reference PDFs: `../references/NAME.pdf` is fine in links but prefer author-year citations in prose.

---

## 0. NON-NEGOTIABLES

1. **Never invent a number.** Every numeric value comes from the ground-truth manifest, your block
   spec, or a `data/pac_blocks/results_*.txt`. If you need a number you cannot source, write it as
   `[GT?]` and flag it in your return — do NOT guess.
2. **Use the live values.** The single biggest failure mode is repeating a STALE number from the old
   paper. Cross-check every value against the manifest / your spec. See the DROP list (§6).
3. **No `au_pac.mod:line` citations in the paper body.** Line numbers churn. Refer to model objects by
   their **variable/parameter NAME** (e.g. "the wage-Phillips slope $\kappa_w=24.5$", "the gap
   $\hat y^{au}$"). Provenance line numbers stay in the `model_spec/` files only.
4. **Honesty register.** This model's credibility rests on disclosing what is estimated vs imposed vs
   calibrated, and on naming limitations. Keep the old paper's candour (borderline cointegration,
   calibration wedges, weak/insignificant channels stated plainly).

---

## 1. CANONICAL HEADLINE NUMBERS (re-pinned 2026-06-28; use these verbatim)

**Dimensions:** 389 endogenous / 90 exogenous shocks / **632** parameters / 46 Dynare auxiliaries.
**Blanchard–Kahn:** VAR (REGIME=0, production) purely backward, $\max|\mathrm{eig}(T)|=1.0$; HYBRID
(REGIME=2) $n_{\exp}=3$, $\max|\mathrm{eig}|=1.0870$; full-MCE (REGIME=1) $n_{\exp}=11$,
$\max|\mathrm{eig}|=1.962$. All three gates PASS. Dynare 7.0-arm64 / MATLAB R2026a.

**100bp monetary tightening (production VAR):** output-gap $\hat y^{au}$ **−0.371% @Q7**; real GDP
$\ln Q$ **−0.394% @Q8**; AUD $s^{gap}$ **−0.995% @Q5**; CPI $\pi_{au}$ −0.047 %/q; wage $\pi_w$
−0.147 %/q; VA-price $\pi^Q$ −0.246 ann.pp @Q4; 10-yr yield −0.037; $\Delta\ln c$ −0.233; $\Delta\ln i^B$
−0.267; $\Delta\ln i^H$ −0.233. Long-run neutral (levels → ≈0). **Regime ordering (gap trough):**
VAR −0.371% < MCE −0.379% < HYBRID −0.415% (forward financial jumpers AMPLIFY).

**Non-monetary (production VAR), key peaks:**
- 1pp foreign demand: $\ln Q$ +0.059% @Q40, $\hat y$ +0.043%, $s^{gap}$ −0.528% (AUD depreciates).
- 10% commodity boom: $\ln Q$ **+0.449% @Q40**, $\hat y$ **−0.132% @Q8** (early gap dip), $\pi_{au}$
  +0.140%, $\pi^Q$ +1.449, $s^{gap}$ **−4.131% @Q12** (AUD appreciates), $\Delta\ln i^B$ +0.689.
- 1pp govt spending: $\ln Q$ **+0.392% @Q4** (was +1.49% — demand-determined non-market rebuild).
- 1pp cost-push: $\pi_{au}$ +0.819, $\pi_c$ +1.120, $\pi^Q$ +1.045, $s^{gap}$ +5.262.
- 100bp term premium: $\ln Q$ −0.254, $\hat y$ −0.195, $s^{gap}$ −1.315, $i_{10y}$ +0.25.

**Permanent / long-run coherence:** +1% population → GDP +0.99% (1:1); −1pp NAIRU → GDP +1.05%;
+1% trend hours → +1.00%; +1 s.d. TFP → +1.07% (Harrod-neutral 1:1).
**Permanent ERPT @Q200:** import 0.571, energy 0.805, export 0.688, VA 0.025, **consumer 0.143**
(was 0.151); real-neutral.
**Housing/wealth:** house-price shock → wealth_gap +0.66%, $\ln C$ +0.22%, $\ln Q$ +0.071%;
+1pp stamp duty → house −1.72%, wealth −0.74%, $\ln C$ −0.41%.

**Key live parameter values (cross-check against your spec):** $\kappa_w=24.5$;
$\alpha_{s,uip}=0.0185$; Taylor on unemployment gap $\beta_u=0.644$ (belief 0.769); belief-rate AR
$a_{1,i}=0.85$ (Fix-C); $\sigma_{nm}=0.545$; aggregate $\sigma_{ces}=0.5366$; $\alpha_{nm}=0.35$;
$a_{c,yh}=0.419$; $\kappa_{debt}=0.3$ (housing net-equity) / $\kappa_{debt,fiscal}=0.05$;
$\lambda_{pcom}=0.10$; $\theta_{rer}=0.0067$; $\theta_{rer,com}=0.107$ (Dutch-disease RER trend);
$b_{3,x}=+0.10$; $\omega_{pc}=0.23$; $\omega_{pih}=0.96$; $\theta_{g,nmk}=0.6292$; $g_y=0.75$ (=
$g_{prod}\,0.40 + g_{pop}\,0.35$); $\lambda_{hyst}=0$; $\kappa_{qk}^m=0.51$; $\kappa_{qh}=0.95$;
$\kappa_{qk}^g=0.1079$; $\lambda_{kacc}=0.05$; VA weights $w^{QN}$ = m 0.118 / nm 0.583 / nmk 0.1849 /
dw 0.0928 / ag 0.0213 (Σ=1).

---

## 2. NOTATION (consistent across all chapters)

| Prefix/Suffix | Meaning | Example |
|---|---|---|
| `ln_`, $\ln$ | Log level | $\ln Q$ = log real GDP |
| `dln_`, $\Delta\ln$ | Log difference (quarterly growth) | $\Delta\ln c$ |
| `_gap`, hat $\hat{}$ | Deviation from target/trend | $\hat y^{au}=\ln Q-\ln Q^N$; $i^{gap}=i_{au}-\bar\imath$ |
| `_star`, `^N`, $*$ | Target / potential / desired | $\ln Q^N$ potential; $u^*$ NAIRU |
| `_bar`, $\bar{}$ | Trend / long-run anchor | $\bar\pi_{au}$ inflation anchor; $s^{bar}$ RER trend |
| `pi_`, $\pi$ | Inflation rate (percent/quarter) | $\pi^Q$ VA-price inflation |
| `pv_`, $pv$ | Present value of expectations | $pv_{u\,gap}$ |
| `_level` | Log-level accumulator (PAC / FX-bearing) | $\ln c^{level}$, $e^{level}$ |

Sector superscripts: $m$ mining, $nm$ non-mining market, $nmk$ non-market (public), $dw$ dwellings,
$ag$ agriculture. **All gap and growth variables are zero at steady state; inflation and rate
variables sit at their anchors.** Define every symbol on first use in your chapter.

---

## 3. UNITS DOCTRINE (two-class)

- **Fraction class (×100 for display):** real quantities, gaps, growth rates, log-levels, shares.
  Report as percent, e.g. "$\hat y^{au}$ troughs at **−0.371%**".
- **Percent class (×1):** inflation rates ($\pi_*$) and interest rates ($i_*$) are already in
  percent/quarter — report as "**−0.047 %/q**" (or annualise explicitly, ×4, and say so).
- Annualised VA-price inflation $\pi^Q$ in the IRF tables is ×4 (state "annualised pp").
- The IRF scale convention: a 100bp policy/term-premium shock = $0.25/\sigma$; non-monetary shocks at
  policy size (1pp govt/foreign-demand = 0.01; 10% commodity = 10.0). Quote the shock size with every
  IRF number.

---

## 4. CHAPTER TEMPLATE & EQUATION NUMBERING

Each block chapter should, where applicable, follow: **(i)** economic motivation / role; **(ii)** the
long-run / cointegrating TARGET equation; **(iii)** the short-run (PAC or ECM) dynamics; **(iv)** an
inline **estimation table** (coefficient, t-stat, sample/N, status: estimated/imposed/calibrated,
source); **(v)** the block's signature dynamics (its key IRF, from the manifest). Keep the old paper's
"target then dynamics" exposition.

**Equation numbering is PER-CHAPTER, keyed to your chapter number C:** number your display equations
$(C.1), (C.2), \dots$ — e.g. in Chapter 7 they are (7.1), (7.2). This makes parallel writing safe.
Cross-reference other chapters by section number and title ("the OCOR target of §6"), never by a global
equation number. Tables/figures likewise: "Table C.n", "Figure C.n".

Math: inline `$...$`, display `$$...$$`. Tables: pandoc pipe tables. No raw HTML, no `<!-- -->` TODOs
in the final prose.

---

## 5. CITATIONS & REFERENCE SHORTHAND

Model objects: by NAME, no line numbers. Estimation: "(t = −2.96, N = 121; `results_va_price.txt`)"
or just "(t = −2.96)". Reference models (author-year in prose; full entries in References appendix):
- **FR-BDF** = Lemoine et al. (2019), BdF WP 736 (`wp736`).
- **wp1044** = Dubois et al. (2026), BdF WP 1044 (the FR-BDF update; PAC eqs + supply recalibration).
- **ECB-MC** = Angelini et al. (2025), ECB WP 3119 (the wealth/income arc template, App E/F).
- **ECB-BASE** = the backward-VAR-belief design AU-PAC's production regime mirrors.
- **ECB-(RE)BASE** = Adjemian et al. (2024), ECB WP 2965 (bounded MCE).
- **PEER-A** = Murphy/Outlook AU model; **PEER-B** = the RBA's PEER-B; **RBA-DSGE** = RDP 2015-07;
  **MARTIN** = the RBA's MARTIN.

---

## 6. DROP AS STALE — never repeat these old-paper claims

- Dimensions 373/80/553 → **389/90/632**. Old monetary trough −0.329%/−0.324% → **ŷ −0.371%, lnQ −0.394%**.
- $\kappa_w=34.32$ (and the "flattest-CPI-of-all-peers deliberate property") → **$\kappa_w=24.5$**, slope-on-PV; the flatness was a slope-PV muting artifact, now corrected.
- $\lambda_{i,belief}=0.1$ "detune" / "pv_i_uip collapsed" → **retired**; Fix-C belief-rate AR $a_{1,i}=0.85$, normalised $pv_{i,uip}$.
- Taylor rule "on the output gap, $\beta_i$" → **on the UNEMPLOYMENT gap, $\beta_u=0.644$** (belief 0.769).
- $\alpha_{s,uip}=0.15$ and all FX magnitudes built on it → **0.0185** (re-pinned IRFs in the manifest).
- NAIRU additive shifter $\kappa_{unm}$ AND the wage-Phillips $\kappa_w\!\cdot\!u^*$ leg → **both removed**; NAIRU enters via effective labour supply $\Delta emprate=(1-u^*)$.
- Trend employment "$\Delta\ln N^*=\Delta\hat y-\Delta\mathrm{TFP}/(1-\alpha)+\Delta\mathrm{pop}$" (output-inverted) → **labour-supply form** (population × participation × hours × $(1-u^*)$, no $\Delta\hat y$, no TFP).
- CES "$+\ln\mathrm{TFP}$" Hicks term + $/(1-\alpha_k)$ productivity conversion → **labour-augmenting $\lambda_N$, $\Delta\ln\mathrm{prod}=\Delta\ln\lambda_N$** (Harrod-neutral; TFP→GDP exactly 1:1, $k^*\to0$).
- Consumption $a_{c,yh}=0.10$ ("unit breaks BK") and "ToT income channel dead, $\lambda_{toti}=0$" → **$a_{c,yh}=0.419$; ToT income LIVE (small) via $\alpha_{prop,com}\cdot pcom^{level}$**.
- Mining "carries no PAC"; single dampened $pcom^{gap}=\rho\cdot\text{lag}+\Delta\ln pcom$ → **forward-PAC mining investment + full trend/cycle decomposition** ($pcom^{bar}/pcom^{level}/pcom^{gap}$, $\lambda_{pcom}=0.10$) + **$s^{bar}$ permanent Dutch-disease RER trend**.
- Trade: exports cointegrate to $\hat y^{US}$; $b_{0,m,ne}=0.309$ → **target $\ln wdr + \ln Q^N_m$; $b_{0,m,ne}$ re-estimated; $s^{bar}+s^{gap}$ in targets; $b_{3,x}=+0.10$**.
- $\omega_{pih}=0.17$ → **0.96**; $\pi_c$ drops $\gamma_{oil}$/own-lag, adds GST pass-through + public/market split.
- $\theta_{g,nmk}=0.7551$ via the potential route → **0.6292 via the demand route**; non-market is **demand-determined**.
- ALL old line citations and ALL old IRF magnitudes — regenerate from the manifest, never transcribe.

---

## 7. NEW MATERIAL THE PAPER MUST COVER (elevate to first-class)

4-margin effective labour supply + population/NAIRU/hours/participation coherence; TFP→GDP 1:1 +
Tobin-Q capital accelerator; commodity trend+cycle + $s^{bar}$ Dutch-disease RER trend + forward-PAC
mining; Fix-C term structure; Taylor-on-u-gap; the housing credit/transaction block (leverage,
turnover, DSR, stamp duty + OTC, net-equity wealth); consumption restructure (perm income 0.419, ToT
income live); NFC leverage accelerator + blended-WACC; demand-determined non-market + four tax
instruments; agriculture quasi-industry; nominal P·Q overlay + GDP-E/GDP-P reconciliation; the
foreign/RoW bloc; the VA-price (GDP-deflator) PAC core. Updated dims 389/90/632. The `kappa_debt`
collision fix (note in the methodology-evolution appendix).
