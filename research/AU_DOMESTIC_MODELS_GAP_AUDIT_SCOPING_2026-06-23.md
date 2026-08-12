# Scoping: AU domestic-models gap audit (MARTIN / RBA-DSGE) — 2026-06-23

**Ask:** set up the equivalent of `REFERENCE_MODELS_GAP_AUDIT_2026-06-15.md` (the 32-agent ECB/FR-BDF audit) for the **Australian** peer models.

## 0. Why this audit (the un-audited angle)
The June audit covered only the **European** references (ECB-BASE/MC/(RE)BASE, FR-BDF/update), and its W1–W9 closures brought AUSPAC to parity on those. But the AU peers are the **most structurally analogous** models in existence — small open commodity economy, floating AUD, inflation-targeting RBA — and have **never had a dedicated gap audit**. If anything AU-specific is missing, it will show up against these, not the euro-area tools.

## 1. The models
| model | provenance | character | what to mine it for |
|---|---|---|---|
| **MARTIN** | RBA, Ballantyne et al. 2020 | semi-structural reduced-form; **UNEMPLOYMENT-centric** | policy rule (eq 16: inflation gap + **unemployment gap** + squared Δcash-rate), wage-price spiral on U−NAIRU, household debt/DSR, house prices, forward bond yields + LT inflation expectations |
| **PEER-B** | Treasury 2021 | operational forecasting + **FISCAL scenario** | **live government budget** `G+(r−g)B = T^K+T^C+T^N`, debt-stabilising fiscal rule (B* target), detailed tax/transfer system, Ricardian-non-equivalent tax cuts, A-M consumption with a **net-wealth-to-income LR target**, Tobin-Q investment |
| **RBA-DSGE** | Rees-Smith-Hall RDP 2015-07 (DINGO ancestor) | micro-founded multi-sector | **traded / non-traded / resource / imports** production split, optimising households+firms, nominal rigidities, foreign Taylor rule, fully-forward MCE |
| *(adjacent)* PEER-A, DSGE-AUS | Treasury/Murphy, academic | TRYM lineage / academic SOE-DSGE | opportunistic cross-checks only |

## 2. Method (mirror the European audit)
Orchestrated multi-agent: **inventory → per-(model × dimension) gap-find → adversarial verify against the CURRENT `au_pac.mod` + `MODEL_HISTORY` → ranked synthesis.** Each candidate gets: *materiality* (high/med/low), *breadth* (how many AU models carry it), an AUSPAC *verdict* (genuine-gap / partial-present / already-present / considered-rejected / AUSPAC-exceeds), and a *recommendation* (CONSIDER/SKIP). The three highest-value claims spot-checked line-by-line against the model file (as the European audit did).
- **Critical grounding:** verify against AUSPAC's CURRENT state — *post* W1–W9, Fix-C (ρ=0.85 belief), the ToT income channel, NAIRU/participation/hours, the term-premium upgrades — so the audit doesn't re-flag already-closed items (the single biggest risk in re-auditing).

## 3. Dimensions (AU-tailored lenses)
Households/consumption · Investment (business + housing) · **Labour-market & the unemployment-centric core** · Prices/inflation & expectations anchor · **Monetary policy rule** (unemployment vs output; Δi smoothing) · Term structure / FX / credit · **Fiscal / government budget (PEER-B core)** · External / ToT / commodity / GNI · **Housing & household debt (MARTIN detail)** · Sectoral / supply split (traded-non-traded vs industry) · Demographics / participation / productivity trends · Operational tooling (forecasting / conditioning / scenario).

## 4. Preliminary candidate-gap inventory (first-pass — to be VERIFIED by the full run)
Grouped by likely verdict, from this scoping's targeted reads + the earlier reference workflow + the current model state.

### Likely GENUINE gaps (the audit's probable real findings)
- **F1. Live fiscal / government budget block (PEER-B)** — *materiality HIGH; gated.* Budget constraint, tax instruments (`T^K`/`T^C`/`T^N`), debt-stabilising rule (`B*`), and Ricardian-non-equivalence (a debt-financed tax cut stimulates consumption). AUSPAC's financing block is **report-only** (`kappa_debt` scaffold; live debt = I(1) stock the gap model can't host). The single biggest AU-peer gap, but a **deliberate architecture gate**, not an oversight. The audit should confirm scope + the go-live prerequisites.
- **M1. Policy rule on the UNEMPLOYMENT gap + Δi smoothing (MARTIN eq 16)** — *materiality MED.* MARTIN: `Δi = f(inflation gap, U−NAIRU, (Δi)²-penalty)`. AUSPAC's Taylor: `inflation gap + OUTPUT gap (yhat_au)`. Related via Okun, but the **unemployment-centric** rule is the AU-canonical form, and the squared-Δi penalty is MARTIN's smoothing device (directly relevant to the Fix-C belief-rate cyclicality work). Audit: does routing policy off `u_gap` (now that AUSPAC HAS a NAIRU) change transmission materially?
- **C1. Net-wealth-to-income LR consumption target (PEER-B A-M)** — *materiality MED; partial.* PEER-B consumption error-corrects to an explicit **net-wealth-to-income ratio** target (housing + non-housing wealth + after-tax labour income). AUSPAC has the pieces (`c_hat` permanent-income target, housing wealth in `c_hat`, property income, DSR) but not the single net-wealth/income LR object. Audit: is the AUSPAC composite economically equivalent, or is an explicit wealth/income target missing?

### Likely PARTIAL / could-strengthen
- **Unemployment-centric transmission spine (MARTIN).** MARTIN makes U the key cyclical state (wages, consumption, policy all key off U−NAIRU). AUSPAC is output-gap-centric (`yhat_au` spine) but the **wage Phillips already loads `pv_u_gap`** and a NAIRU now exists (W3). Audit: is the U-channel deep enough, or still output-proxied in places it shouldn't be?
- **MARTIN housing / mortgage-debt / dwelling-investment detail** vs AUSPAC (`ph_gap`, dwellings quasi-industry, `DSR_gap`, housing wealth). Likely mostly covered; verify depth (e.g. credit-constraint / LVR channels).
- **PEER-B population × productivity × participation TREND spine** (its supply-side forecasting core) vs AUSPAC (`dln_pop_bar`, `lfp_gap`, trend-NAIRU, CES potential). Verify the trend-decomposition is as rich.
- **RBA-DSGE traded / non-traded PRODUCTION split** vs AUSPAC's mining/non-mining/non-market/ag/dwellings **industry** split. Different lens; AUSPAC's is finer on supply but does it capture the traded/non-traded relative-price margin RBA-DSGE emphasises?

### Likely AUSPAC-EXCEEDS (AU strengths to document, not gaps)
- Industry/sector disaggregation + I-O VA bridge + GDP=ΣVA (none of the three carry this depth).
- Commodity-content trade splits, mining time-to-build, resource-fiscal CIT/royalty satellite, foreign-ownership GNI wedge.
- Three switchable expectation regimes (VAR/HYBRID/MCE).

### Likely ALREADY-PRESENT / recently-closed (do NOT re-flag)
- Forward financial markets — UIP FX + EH bond (HYBRID/MCE).
- NAIRU + participation + hours (W3/W4); cyclical + foreign term premium (W6); endogenous inflation anchor (W5).
- ToT → household property income → consumption (Option A, just shipped).
- Household DSR / variable-rate-mortgage cash-flow channel.

### Likely CONSIDERED-REJECTED on AU data (would be unfaithful to add)
- Financial-wealth→consumption (super-dominated, wrong-signed), sovereign risk premium, hysteresis — same verdicts as the European audit; the AU peers don't force a different call.

## 5. What's different about auditing the AU peers (vs the European refs)
1. **Fewer "deliberate divergence" exclusions** — the AU peers ARE small-open-commodity-economy models, so their features are *prima facie* relevant (no "currency-union construct, N/A" dismissals). Expect a higher genuine-gap hit rate per candidate, but a NARROWER candidate set (AUSPAC already matches/exceeds most).
2. **Expectations already aligned** — all three are forward-financial; AUSPAC's HYBRID/MCE + Fix-C belief already match, so the expectations dimension yields little.
3. **Operational relevance** — MARTIN are *operational* (Treasury/RBA forecasting), so operational tooling (conditional forecasting, scenario, fiscal projection) gaps are more material than for the European audit.

## 6. Deliverable structure (mirror REFERENCE_MODELS_GAP_AUDIT)
Executive summary · Genuine gaps ranked (materiality × breadth) · Partial/could-strengthen · Considered-and-rejected · Where AUSPAC exceeds · Prioritised shortlist.

## 7. Effort & how to run
- **Full orchestrated run:** ~3 models × ~8 live dimensions gap-find + adversarial-verify + synthesis ≈ **20–30 agents** (comparable to the 32-agent European audit). Token-heavy — an explicit multi-agent opt-in.
- **Lighter targeted run:** the 3–4 top candidates (fiscal, unemployment-rule, wealth/income target, housing-debt) verified directly — a handful of agents.

## 8. Recommendation
Run the audit — but the expected yield is **focused, not broad**: because the AU peers are structurally analogous AND AUSPAC has been brought to European-ref parity + exceeds on industries, the *new* findings will concentrate in **(F1) live fiscal**, **(M1) the unemployment-centric policy rule**, and **(C1) the wealth/income consumption target** — most else is already covered or exceeded. Two ways to proceed:
- **(a) Full orchestrated audit** (20–30 agents, the rigorous verified version, mirrors the European one). Best if a complete, defensible AU-peer gap document is wanted.
- **(b) Targeted audit** of F1/M1/C1 + housing-debt only. Cheaper; captures ~all the likely real findings given the focused yield.

*Either way, the audit's #1 discipline is grounding against the CURRENT model (post W1–W9 / Fix-C / ToT-income) so it scopes go-forward work, not re-litigated closures.*
