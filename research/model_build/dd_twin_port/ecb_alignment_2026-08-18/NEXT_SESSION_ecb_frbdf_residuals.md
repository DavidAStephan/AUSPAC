# Next-session prompt — the eight open items from the ECB/FR-BDF IRF comparison (register §1.-58)

<!-- model-sha1: a1782a6603acd02ccb4e0b8633fc99b44fdb1e1d | repo-head: 51545eff | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-18 -->

Copy-paste everything below the line into a fresh session.

---

Register §1.-57 (pushed `f2b1fa36`) repaired the backward term structure — `a1_i` 0.85→0.93, the
belief rule legs rescaled LR-preservingly, a full h_pac/pv regen, `kappa_w` 417.24→280.23, and
`chi_i10y_pv` retired to 0 — which aligned AUSPAC's monetary regime fan with ECB-(RE)BASE. §1.-58
(pushed `51545eff`) then re-read the whole comparison at the new vintage and found that **the
alignment is real but the mechanism behind it is not the reference models' mechanism**, plus seven
other live items. Your job is to work those items. **Investigation first — do not change
`au_pac.mod` until an item is adjudicated on evidence.**

**Read first, in this order:**
1. `research/comparators/ecb_shock_comparison_2026-08-18/ECB_SHOCK_COMPARISON_2026-08-18.md` **§7** — the ranked
   post-fix list. §0 first if you have not seen this doc (it explains why the pin file's `dln_*`
   rows are not comparable to any reference figure).
2. `research/open project issues.md` **§1.-58**, then **§1.-57** (what was changed and why),
   then **§1.-48** (the premium's history — it is the ancestor of items A2/A3).
3. `research/model_build/dd_twin_port/ecb_alignment_2026-08-18/ECB_ALIGNMENT_IMPLEMENTATION_2026-08-18.md` — what was
   adopted, what was *considered and rejected*, and what is owed.

**Live measurements** are `research/comparators/ecb_shock_comparison_2026-08-18/auspac_shock_matrix.txt`
(3 regimes × 7 shocks, levels + annualised rates). Regenerate with
`matlab -sd dynare -batch "run('<repo>/research/comparators/ecb_shock_comparison_2026-08-18/ecb_shock_matrix.m')"`.
The pre-repair run is kept beside it as `auspac_shock_matrix_BASELINE_prefix.txt`.

## The frame: the reference family SPLITS, so "align with the family" is not a well-posed target

| step (output trough) | AUSPAC | ECB-(RE)BASE | FR-BDF |
|---|---|---|---|
| VAR → Hybrid (**financial** forward) | **−22%** | **−24%** | **+89%** |
| Hybrid → MCE (non-financial forward) | −15% | −12% | −32% |
| VAR → MCE (net) | **−34%** | **−33%** | **+28%** |

Both references agree the non-financial step dampens. They disagree on the **financial** step, which
is the one §1.-57 moved. FR-BDF wp736 §6.2: *"forward-looking financial variables create an
amplification effect."* ECB-(RE)BASE p.19: *"dampened response of expenditures and GDP."*

⚠⚠ **A prior session's warrant on this point was a misreading, and it survived into two tracked
files before being caught** — `repin_irf.m` and RDP §11.1 both asserted *"FR-BDF gets MCE-shallowest
legitimately (wp736 Fig 6.2.2/A.2)"*. The figure shows VAR-based **0.148** < MCE **0.19** < Hybrid
**0.28**: FR-BDF's *shallowest* regime is VAR-based. Corrected in §1.-58. **Verify any
reference-model claim against the figure or the text before you rely on it, including claims in
this prompt.** wp736 Figs 6.2.2 (p.122) and A.2 (p.142); ECB-(RE)BASE Figs 2/3 (pp.34–35);
ECB-BASE Figs D.3/D.7/D.8/D.9 (pp.111, 115–117). Render with
`pdftoppm -f <page> -l <page> -r 160 -png references/<file>.pdf out` and read the image.

## Item A2 — WE GET ECB'S ORDERING THROUGH A CHANNEL NEITHER REFERENCE USES ★ start here

ECB's dampening runs through the **long rate**: its backward 10y humps *above* its MCE one, so
financial MCE lowers cumulative financing costs. **AUSPAC does not do that.** Post-repair:

```
R0 10y +0.209   <   R2 +0.251   <   R1 +0.295      (annualised pp per 100bp)
```

That is FR-BDF's configuration (backward under-predicts the path), which should **amplify** — yet
our fan dampens. The ordering is delivered by the FX instead:

```
100bp eps_i:   s_gap   R0 -1.330 | R2 -0.386 | R1 -0.482      backward is 3.4x the forward
               ln_X    R0 -0.573 | R2 -0.148 | R1 -0.170
vs ECB-(RE)BASE:       backward -0.85, UIP-MCE -2.4            forward is 2.8x the backward
vs FR-BDF exports:     VAR-based +0.17, Hyb/MCE +0.70          forward is 4x the VAR-based
```

**AUSPAC is the only one of the three whose *backward* regime carries the strongest exchange-rate
channel.** `pv_i_uip` is built from the same belief companion §1.-57 re-tuned (`build_pv_var.m`,
weight `(1-beta_uip)`, `beta_uip=0.92`), so the repair plausibly enlarged it — check
`auspac_shock_matrix_BASELINE_prefix.txt` (R0 `s_gap` was −0.603 before, −1.330 after: **2.2×**).

**Questions to answer, in order:** (1) Is the R0 FX response now too large in absolute terms — it
is 1.6× ECB's backward (−0.85) and the two-phase depreciation is still +0.444 @Q21? (2) Is the
backward-heavy split itself the defect, or is the *forward* FX too small (R2 −0.386 against ECB's
UIP-MCE −2.4 is **6× smaller**)? Note the second reading points somewhere quite different — at
`alpha_s_uip = 0.0185`, which was calibrated against the belief PVs at the Fix-C vintage and has
not been revisited since the companion changed twice. (3) Does the ordering survive whichever
repair follows? **If the ordering flips back, that is a finding, not a regression** — §1.-56 rules
the depth ranking informational precisely so that it cannot block a mechanically-correct change.

**Do not** re-open: the insulated belief VAR, `beta_s_tot=0.0003`, the imposed +1 PV restriction
(closed, register §5). Do check `research/blocks/trade_fx/m6_2026-07-26/` before touching the commodity→FX leg.

## Item A3 — INVESTMENT'S LONG-RATE ELASTICITY IS ~9× ECB'S ★ largest unexplained magnitude gap

Per unit of the rate that actually moves in each experiment:

| | AUSPAC | ECB-BASE | ratio |
|---|---|---|---|
| `ln_IB` per +1pp **10y** (`eps_tp`) | **−5.31 %/pp** | −0.60 %/pp | **8.8×** |
| `ln_IB` per +1pp **policy** (`eps_i`) | −3.54 %/pp | −2.15 %/pp | 1.6× |

So this is **not** "investment is too rate-sensitive" — it is the **10y → WACC → `uc_k` →
`ib_hat`** chain specifically. Untouched by §1.-57 (`eps_tp` hits `i_10y` directly, bypassing
`pv_i`), and now un-damped since `chi_i10y_pv = 0`. Start at the `uc_k` composite weights
(`omega_coe`, `omega_lb`, `omega_bbb`) and the `a_rKB_uc` loading; compare against ECB-BASE §3.3's
financing-cost construction and FR-BDF's cost-of-capital block. **Cross-check against the AU
evidence, not just the family** — an AU investment block may legitimately load the long end harder.

## Item A4 — OUR MONETARY IRF CARRIES AN ENDOGENOUS FISCAL EXPANSION; ECB's DOES NOT

ECB-BASE §4.2: *"All impulse response functions are computed under **exogenous fiscal** and external
blocks."* Ours are not. On a 100bp tightening `ln_G` rises **+0.927% @Q14** ≈ **+0.19pp of GDP**
(`w_gc = 0.20`), via `phi_g = -0.1` in `[name='dln_g']` (`au_pac.mod:3033`), plus a second
stabiliser in the `tau_G` transfer rule (`alpha_tauG_y = 0.05`, `:3177`). **Both are calibrated and
neither has been tested.**

Cheapest decisive experiment: re-run the monetary IRF with `phi_g = 0` and `alpha_tauG_y = 0` and
report the difference. Two deliverables: (a) a disclosed comparability adjustment for the peer
tables (our contraction is currently *understated* against ECB's fiscal-exogenous comparator), and
(b) a judgement on whether a −0.1 automatic stabiliser is defensible for AU — check peer AU models,
which are the right comparators for fiscal reaction, not the euro-area models.

## Item A5 — EMPLOYMENT/OUTPUT ≈ 1 IS THE REMAINING COMPOSITION OUTLIER

Trough ratios to GDP, R0 post-repair:

| ratio | AUSPAC | ECB-BASE | ECB-(RE)BASE | FR-BDF |
|---|---|---|---|---|
| C / GDP | 1.44 | 0.53 | 0.45 | **1.05** |
| IB / GDP | **6.7** | 4.1 | 5.0 | 4.5 |
| **N / GDP** | **1.08** | 0.48 | 0.23 | — |

Consumption is FR-BDF-shaped, so **P6's "outlier" framing is retired** — the disclosure should say
*"FR-BDF-like, ~3× ECB"*. Investment sits above both (feeds A3). **Employment is the item**: an
Okun elasticity of ~1 against a conventional ~0.5. Memory attributes it to the frozen `h_pac_n_nm`
vector and §1.-55 calls it "intrinsic" — that is a **testable** claim, and the §1.-54 tooling
(`research/model_build/expectations_pac/pac_audit_2026-08-18/pac_expectation_audit.m`) is the instrument: it already measured
`n_hat`'s expectation at 2.1× and 7 quarters late vs the R1-exact benchmark. ⚠ Read that audit's
caveat about inherited-vs-caused gaps before concluding.

## Items A6–A8 — unchanged by the repair, still open

- **A6 (P7) A permanent world-demand boom opens NO output gap** (+0.010 @Q4) and moves the deflator
  **+0.002pp**, because `kappa_xq` (`au_pac.mod:2354/2411`) routes it into market potential ~1:1
  (potential +0.196 vs output +0.198). ECB-BASE Fig D.8 gets a permanent **+0.035pp** deflator and
  a +0.06pp policy response. Is 1:1 absorption right? Related and unexamined: an AU-relevant world
  demand boom would plausibly move `pcom` too, which this experiment holds fixed.
- **A7 (P8) Cost-push has three sign disagreements** with ECB-BASE Fig D.9: our output *gap* rises
  (+0.083 @Q5) where their output falls; our employment −0.077 @Q18 where theirs rises +0.19; our
  `ln_IB` flips −2.30 @Q3 → +1.13 @Q8. Shock normalisations differ (theirs is 1pp on the annual
  GDP deflator, ours 1pp on `eps_pQ_nm`), so **compare signs and profiles, not levels**.
- **A8 (P9) Pins housekeeping, cheap and owed:** add **level** rows (`ln_C`, `ln_IB`, `ln_X`,
  `ln_M`, `ln_N`) to `repin_irf.m`'s conditional-shock section — the `dln_*` rows cannot be
  compared to any reference model; add **`eps_wdr`** as the world-demand pin (`eps_q_us` is a
  transitory US output *gap*, not ECB's permanent world-demand level); emit the conditional shocks
  for R1/R2, not R0 only.

## Also owed (from §1.-57, not part of the comparison)

- **ESAT-BVAR conditional re-fit at `a1_i = 0.93`.** The rule legs (`alpha_i_belief` 0.0206,
  `beta_u_belief` 0.0462) are a **disclosed LR-preserving transcription**, not estimates. If the
  re-fit moves them materially, everything downstream (h_pac, pv, `kappa_w`) regenerates with it.
- **The §1.-21 expected-gap instrument.** It now discharges three items: `chi_i10y_pv` (whose
  retirement to 0 names it as the reopening trigger), the mortgage-spread cyclicality, and A3's
  premium question.
- **Year-ended CPI −0.271 vs the RBA comparator band −0.10..−0.25.** Already disclosed. Per the
  2026-08-18 ruling (CLAUDE.md Hard rules; register §3) **this is a comparator, not a blocker** —
  it obliges re-verification and disclosure, never tuning. Do not "fix" it.

## Working rules for this session

- **Model state comes from the compiled model**: `python3 dynare/aux/model_facts.py <name>`, and the
  `.mod` for equations, cited `file:line`. The register is authoritative for **rulings only**.
- **Comparator bands vs gate walls** (ruled 2026-08-18, CLAUDE.md): comparator bands warn; gate
  walls block. Test — does a gate compute a pass/fail flag from it?
- ⚠ **Never leave the build in a forward regime.** `DYN_FLAGS="-DREGIME=1"` overwrites
  `dynare/au_pac/model/json/`, and battery items 7–8 then fail *spuriously*. Recompile REGIME=0
  last, every time.
- ⚠ **`DYN_FLAGS` REPLACES the regime flag** — it does not append (§1.-53 lost a session to this).
- **If you promote anything**, the full §3 battery applies (all three gates, Tier-3 on a clean tree,
  GN, C21, `repin_irf` + derive pins, C18, appendix checks, Checks E/F/G/I/J/M/N/P), plus the
  paper refresh and a register entry. Budget for it — the §1.-57 pass took the whole battery twice.
- **The human commits.** Leave the tree dirty and report.
