<!-- model-sha1: 8e5eca8ce1626a1f44a3c8b5c117a473b3d5499f | repo-head: e675dac | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-08 -->
<!-- F1 deliverable (supply_longrun.md): one-shot CES-FOC intercept-consistency audit, MATLAB-free.
     Script: ces_intercept_audit.py (this folder). Read-only diagnostic; no model change proposed. -->

# CES-FOC intercept-consistency audit (FR-BDF wp736 §4.3.2 cross-restriction)

**Verdict in one line.** The FR-BDF intercept test is **PASS but degenerate** in AUSPAC —
all three live target intercepts are exactly zero *by construction* of the all-gaps
de-trending (ℓ1 = 0 < FR-BDF's 10⁻³ criterion), so the test has no identifying power over
(α, σ, μ) and the markup μ is **unidentifiable** (no markup parameter exists in the compiled
model [stated: grep of `au_pac.mod` for markup/mu — zero hits]). The identifying content the
cross-restriction carries in FR-BDF survives in AUSPAC only as **slope pins**, and there the
score is **4 PASS (two of them exact-by-construction), 3 FAIL**, with the failures quantified
below. Run: `python3 research/comparators/cross_model_comparison_2026-08-08/phase0/ces_intercept_audit.py`
(exit 1 = slope failures present).

## 1. The FR-BDF benchmark (source, read this pass)

wp736 §4.3.1–4.3.2 (paper pp. 33–37) [stated, PDF read 2026-08-08]:

- Production (eq 24): `Q = γ[α·K^((σ−1)/σ) + (1−α)·(E·H·N)^((σ−1)/σ)]^(σ/(σ−1))`, markup μ.
- Equilibrium targets: investment (eq 35), salaried employment (eq 37), VA price / factor-price
  frontier (eq 38):

  ```
  log Ĩ*  = a0 + log Q − σ·log(r̃_K/P_Q) + log((δ̃+g_K)/(1+g_K))                (35)
  log N*_S = b0 + log Q − log Ē − σ·log(W̃/(P_Q·Ē)) + (σ−1)·log H              (37)
  log P*_Q = c0 + (σ/(1−σ))log(1−α) − (1/(1−σ))log[1−α^σ(Q̄'_K/γ)^(1−σ)]
             + log(W̃/(E·H))                                                     (38)
  ```

- Cross-restrictions (eqs 39–41), "critical for the long run convergence":

  ```
  a0 = log[(α/μ)^σ · γ^(σ−1)]     b0 = log[((1−α)/μ)^σ · γ^(σ−1)] + log ν̄     c0 = log(μ/γ)
  ```

  FR-BDF grids (α, γ), implies μ from the investment intercept, accepts at ℓ1 < 10⁻³;
  result σ=0.53, α=0.26, γ=0.34, μ=1.31 (fn 28).

## 2. The AUSPAC objects being audited

Compiled values (all via `model_facts.py`, compiled model, fresh stamp 8e5eca8c):
`alpha_nm = 0.35` (au_pac.mod:1485), `sigma_nm = 0.5366` (:1120), Hicks scale γ = 1 by
construction — the CES is labour-augmenting only, "No separate Hicks +ln_lambdaN"
(au_pac.mod:2470–2471) [stated]. No markup parameter exists [stated].

Live targets (compiled equations, cited):

- `ib_hat = rho_ib_aux·ib_hat(−1) + (1−rho_ib_aux)·(ln_QN_nm_cyc(−1) − sigma_nm·rKB_hat(−1)) + eps_var_ib` (au_pac.mod:2156)
- `n_hat  = rho_n_aux·n_hat(−1) + (yhat_nm_dem(−1)/w_qn_nm)·a_n_y + … + dln_pop_bar(−1)·a_n_pop + (ln_rw_level(−1)/100)·a_n_rw + eps_var_n` (au_pac.mod:2189)
- `piQ_hat = rho_pQ_aux·piQ_hat(−1) + (yhat_nm_dem(−1)/w_qn_nm)·a_pQ_y + i_gap(−1)·a_pQ_i + pi_au_gap(−1)·a_pQ_pi + u_gap(−1)·a_pQ_u + pi_w_gap(−1)·a_pQ_w + tau_GST_gap(−1)·a_pQ_GST + eps_var_pQ` (au_pac.mod:2130)

Mechanical check (script §2): none of the three carries an additive constant or a
`*_constant` parameter [stated, script run]. The `pi_ss_au` drift constant sits in the pQ
LEVEL PAC equation (au_pac.mod:2201), not in the target.

## 3. The intercept comparison — and why it is degenerate

**Live intercepts:** 0, 0, 0 [stated]. **Theoretical intercepts in the model's own
coordinates:** also 0 — every AUSPAC level entering the targets is a de-drifted deviation
with SS = 0 (`steady_state_model`, au_pac.mod:3476ff; `uc_k_gap = 0` at :3483;
`ln_QN_nm_cyc` "SS=0" :2475), so a0, b0, c0 and the eq-35 `log((δ+g)/(1+g))` term are
absorbed into *unmodelled data-side trend normalisations* before the model ever sees them
[inferred from the equation structure; algebra below].

De-trending eq 35: `log Ĩ*_cyc = log Q_cyc − σ·(log r̃_K/P_Q)_cyc`, all constants dropping
into the trends. AUSPAC's ib_hat long run (`ib_hat = ln_QN_nm_cyc − σ·rKB_hat`) is exactly
this form, intercept 0. Same argument for eqs 37, 38.

So the ℓ1 distance is **0.000000 — PASS under FR-BDF's own < 10⁻³ criterion, but
vacuously**: in FR-BDF the estimated intercepts are free numbers that (α, γ, μ) must hit; in
AUSPAC there is nothing for (α, σ) to hit, and μ — which FR-BDF *identifies from a0*
(μ = 1.31) — has no AUSPAC parameter and cannot be recovered from the compiled object. The
constants the de-trending swallowed, at AUSPAC's calibration (γ=1, log ν̄ = 0 — no
salaried/total split):

| μ assumed | a0 = σ·log(α/μ) | b0 = σ·log((1−α)/μ) | c0 = log μ |
|---|---|---|---|
| 1.00 | −0.5633 | −0.2312 | 0.0000 |
| 1.31 (FR-BDF fn 28) | −0.7082 | −0.3761 | +0.2700 |

**Consequence (the F1 point):** FR-BDF's discipline — "the production-function calibration
must reproduce the estimated equilibrium intercepts, else the VA level does not converge
endogenously" — is enforced in AUSPAC not by this test but by the trend/GN machinery
(`g_qnm` offset, GN gate) plus the *slope* pins. Whether the data-side trend normalisations
in fact satisfy the level FOCs (e.g. SS capital-income share = α/μ) is **not testable from
the compiled gap model** and would need the estimation panel; it is exactly the seam the
months of wedge-closure work lived in. [inferred]

## 4. Where the cross-restriction survives: slope audit (script §4)

| # | Check | Live | Theory | Verdict | Wedge |
|---|---|---|---|---|---|
| 1 | ib_hat LR output slope (eq 35) | 1.0000 | 1 | **PASS** (by construction) | 0 |
| 2 | ib_hat slope on rKB_hat (eq 35: −σ) | −sigma_nm | −σ | **PASS** (symbolic — same parameter) | 0 |
| 3 | ib_hat rKB bridge: LR d(rKB_hat)/d(uc_k_gap, pp) vs 1/uc_k_ss | 0.7160 | 0.4042 | **FAIL** | ×1.771 |
| 4 | n_hat LR output elasticity (eq 37) | 1.0000 | 1 | **PASS** (exact: a_n_y = (1−ρ_n)·1) | 0 |
| 5 | n_hat LR real-wage semi-elasticity (eq 37: −σ) | −0.0619 | −0.5366 | **FAIL** | live = 11.5% of theory; gap 0.4747 |
| 6 | piQ_hat FPF wage-LEVEL anchor (eq 38: unit loading) | 0 | 1 | **FAIL** | −1.0 (regressor absent) |
| 7 | gamma_ulc_nm = (1−α)·σ | 0.3488 | 0.34879 | **PASS** (|Δ|=1×10⁻⁵) | ~0 |
| 8 | gamma_uck_nm = α·σ | 0.1878 | 0.18781 | **PASS** (|Δ|=1×10⁻⁵) | ~0 |

Algebra behind each row:

- **Rows 1–2** [stated]: SS of au_pac.mod:2156 gives `ib_hat = ln_QN_nm_cyc − sigma_nm·rKB_hat`
  identically ((1−ρ)/(1−ρ) = 1); the −σ slope is the *same parameter symbol*, so this
  cross-restriction holds by construction — stronger than FR-BDF's numeric grid match.
  (`rho_ib_aux = 0.694`, au_pac.mod:3921.)
- **Row 3** [stated arithmetic, inferred interpretation]: eq 35's regressor is
  **log**(r̃_K/P_Q); AUSPAC proxies it with `rKB_hat = rho_rKB_aux·rKB_hat(−1) +
  a_rKB_uc·(uc_k_gap(−1)/100)` (au_pac.mod:2162; `a_rKB_uc = 60` "calibrated" :1010,
  `rho_rKB_aux = 0.162` :3924). For rKB_hat to be the log-deviation of the user cost, its LR
  gain per 1pp of `uc_k_gap` must be `1/uc_k_ss`. Live gain = 0.60/(1−0.162) = **0.7160**;
  `uc_k_ss` = 2.4739 %/q (blended WACC + 100·δ_k − π_ss, au_pac.mod:1824, params compiled) so
  theory = 1/2.4739 = **0.4042**. The bridge is 1.771× too strong: the effective LR
  elasticity of ib_hat to the log user cost is σ·0.716·uc_ss = **0.950**, i.e. the equation
  *behaves as if* σ ≈ 0.95 — 1.77× the calibrated sigma_nm = 0.5366. (Equivalently: the
  −σ pin of row 2 is undone downstream by the calibrated bridge.)
- **Row 4** [stated]: `a_n_y/(1−rho_n_aux)` = 0.257/0.257 = 1.0000 exactly; the .mod comments
  this as deliberate: "structural trend-labour-FOC target: unit LR output elasticity"
  (au_pac.mod:3893–3895).
- **Row 5** [stated]: n_hat's wage regressor `(ln_rw_level/100)` is the cumulated
  `rw_gap = pi_w − piQ_dom − dln_prod` (au_pac.mod:3181, 3184) — precisely eq 37's
  productivity-deflated real product wage `W̃/(P_Q·Ē)`, so the mapping is exact. LR
  semi-elasticity = `a_n_rw/(1−rho_n_aux)` = −0.0159/0.257 = **−0.0619** vs theory
  **−σ = −0.5366**: the estimated labour-demand wage slope is 11.5% of the CES-FOC value.
  This is the audit's headline behavioural wedge: the output leg of the labour FOC is
  theory-pinned but the relative-price leg is essentially flat.
- **Row 6** [stated]: eq 38's target is a *level* relation — unit loading on the
  productivity-deflated wage level plus a `[x/(1−x)]·log Q̄'_K` return-on-capital term. The
  live piQ_hat target (au_pac.mod:2130) contains **no level regressor at all** — every
  driver is an inflation or activity gap (zero at any SS), incl. the wage leg `pi_w_gap` at
  LR loading a_pQ_w/(1−rho_pQ_aux) = 0.4367/0.666 = 0.656. The FPF level anchor is instead
  delegated to the PAC equation's EC and `theta_rer` legs (au_pac.mod:2201). So the eq-38
  cross-restriction *cannot* bind on the target: FOC-form correspondence 0 vs 1.
- **Rows 7–8** [stated]: the pQ PAC equation's static passthrough legs are comment-claimed
  as CES pins ("(1-alpha_nm)*sigma_nm", au_pac.mod:1118–1119) and verify to 1×10⁻⁵ against
  the compiled α, σ. Note they scale *growth* legs (`dln_ulc − pibar_au`, `dln_uc_k`) and sum
  to σ = 0.537, not 1 — static homogeneity is completed by the EC term, so this is a pin
  check, not a homogeneity check. The FPF log-linearisation would put level weights 1 on the
  wage and x/(1−x) on log Q'_K [inferred]; these legs are a different (short-run) object.

## 5. What this buys F1

1. **Publishable validation half**: intercept-consistency holds (trivially) and three FOC
   pins hold exactly (rows 1, 2, 4) plus two to 1e−5 (rows 7–8) — the RDP can state the
   FR-BDF cross-restriction is *architecturally enforced* where AUSPAC imposes theory.
2. **Quantified latent inconsistencies** (no closed item re-opened; all read-only):
   - the **rKB bridge** overshoot (×1.77 ⇒ σ_eff ≈ 0.95 on the user-cost leg,
     `a_rKB_uc = 60` calibrated) — checkable against 1/uc_k_ss = 0.404 any time uc_k_ss
     moves; a one-line recalibration *candidate* for a future estimation pass, not proposed
     here;
   - the **n_hat wage slope** at 11.5% of −σ — per the estimate-over-stylised-fact rule
     (2026-06-14), if −0.0159 is a significant estimate it stands, and the honest reading is
     then that AU labour demand rejects the CES wage slope rather than that the target is
     mis-built [inferred; the estimator artefact behind a_n_rw was not traced this pass —
     mark the estimate's provenance before any use of this number];
   - the **piQ_hat level anchor** being structurally absent — the eq-38 restriction has no
     object to bind on; VA-price level convergence rests entirely on the PAC EC +
     `theta_rer` legs.
3. **The degenerate-μ point**: FR-BDF identifies μ = 1.31 from the investment intercept;
   AUSPAC's de-trending destroys that identification — any future markup-dependent exercise
   (e.g. resource-rent or fiscal incidence work) has no in-model μ to draw on. [stated]

Side observation (not this task): the comment block at au_pac.mod:2476–2479 still says
ib_hat "keys off" the exogenous `ln_Leff_cyc`, but the live equation (:2156) anchors to
`ln_QN_nm_cyc` (per the A2 re-anchor). Stale comment, candidate for the next comment-claims
sweep. [stated]

## Reproduce

```
python3 research/comparators/cross_model_comparison_2026-08-08/phase0/ces_intercept_audit.py
```

Asserts model_object.json freshness via the git blob-sha1 of au_pac.mod (same convention as
model_facts.py; raw-file sha1 does NOT match — known trap). Exit 0 = no slope failures;
exit 1 = failures present (current state: 1, rows 3/5/6). Full run output archived nowhere —
the script is the artefact; re-run to regenerate.
