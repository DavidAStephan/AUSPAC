<!-- model-sha1: c730f81ac6362e07b03b8def6f9796e2f1f9b1e9 | repo-head: 522789a | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-03 -->

# REVIEW — DESIGN_SPEC nominal-P×Q go-live — ADVERSARIAL, lens: NUMERICAL METHOD

**Verdict: REVISE.** I tried to break the spec and succeeded in seven places, two of which
are mathematical (the payload the memo headlines is not the object the spec says it is),
one of which is a duplicate-tool/doctrine failure (an existing maintained gate,
`dynare/gates/check_nl.m`, already does ~85% of W1 and the spec never mentions it), and
four of which are numerics/tolerance defects that will produce false PASS or false FAIL.

Nothing here says "don't do the project". The design's *direction* — nonlinear
deterministic backward solve, not order-2 perturbation — is right, and several of the
spec's own derivations (§0.2 lift≡0, §0.4 VA-sum decomposition, A5's identity) I
re-derived independently and they are **correct**. The blocking items are about what is
being measured and with what error bars.

Method note: I did not run MATLAB or Dynare (prohibited). Every number below is either
from `model_facts.py` (compiled object), from `au_pac.mod` text I read, or from an
already-committed gate report on disk. Derivations are shown so they can be checked
without a run.

---

## 0. What I verified that the spec got RIGHT (so the criticism below is scoped)

Recording these so the implementers don't re-derive them.

**0.a Nonlinearity census is complete and equals {piQ, ln_QN_nm, u_meas_bev}.** `[stated]`
I did a mechanical census of the model block (`au_pac.mod:2135–3842`), parsing the 363
name-tagged equations plus the 14 untagged remainders, resolving every `*` and `/` to its
two operands with paren matching, and testing whether *both* operands contain an
endogenous or exogenous name (parameters excluded), plus flagging `exp`/`log`/`^` with an
endogenous argument. The census returns exactly three equations across **all** `@#if`
branches (i.e. a superset of REGIME=0):

| eq | site | nonlinearity |
|---|---|---|
| `piQ` | :2466–2470 | `share_Q{nm,m,nmk,dw}_nom(-1) × Δp_{·}` |
| `ln_QN_nm` | :2684 | `log(alpha_nm·exp(((σ−1)/σ)·(ln_K_nm − ln_N_eff − ln_lambdaN)) + (1−alpha_nm))` |
| `u_meas_bev` | :3053 | `nairu_rep·exp(100·u_gap/nairu_rep)` |

So §0.1's table is right, and P1's expected set of three is right *for a full-vector
probe*. No endo×exo products exist ⇒ P2's expected set = P1's ✓.

**0.b The generated model is stationarized, so `[ys;ys;ys]` really is a fixed point.**
`[stated]` `au_pac.mod:2018–2078` declares `log_trend_var`/`log_deflator`; `pQ_level`,
`pQ_level_nm`, `p_Qg_level` ride `LT_P` (growth `pi_ss_au`), `p_Qm_level`/`p_Qdw_level`
ride `LT_RW` (growth 0). Under the substitution the `+pi_ss_au` in `pQ_level_nm`'s law
(:2322) cancels `LT_P(t)−LT_P(t−1)`, and the `−pi_ss_au` subtractions on the nm/nmk legs
of `piQ` cancel likewise. Empirically `max|static resid @ dr.ys| = 4.441e-16`
(`dynare/gates/check_bk_var_report.txt:4`, `check_nl_report.txt:3`), so **A1 at 1e-9 will
pass with ~7 orders of headroom**; §0.2's worry is unfounded but harmless.

**0.c §0.2's "lift ≡ 0 in deviation space" is CORRECT, and it is a unit root.**
Define `d(t) := pQ_level_nm_cyc(t) − pQ_level_nm(t)` in stationarized variables. From
:2331, `cyc(t) = cyc(t−1) + Δ pQ_level_nm(t)` (the `−pi_ss_au` cancels the `LT_P`
increment) ⇒ `d(t) = d(t−1)` **exactly**, with no shock loading. Starting from `d(0)=0`,
`d ≡ 0` along every IRF. ✓ The lift term is identically zero in deviations.
*But* it is an exact unit eigenvalue of `T` with a purely numerical forcing under the
nonlinear arm — see **B4**.

**0.d §0.4's VA-sum decomposition is CORRECT.** Substituting `ln_Q` (:2766) and
`pQ_level` (:2184) into :2784:
- Volume part: `Σ_i w_qn_i·vol_i = ln_Q − yhat_nm_dem − iv_gap` (from :2766, since
  `Σ w_qn = 1`) ⇒ `100·(−yhat_nm_dem − iv_gap)` ✓ (the ×100 and the minus sign are both
  as §0.4 states and both missing from the `.mod:2785` comment).
- Price part coefficients: `pQ_level_nm`: `(w_qn_nm + w_qn_ag) − w_pq_nm =
  0.583+0.0213−0.6057 = −0.0014` ✓; `p_Qm_level`: `0.118−0.1166 = +0.0014` ✓; nmk:
  `0.1849−0.1849 = 0` ✓; dw: `0.0928−0.0928 = 0` ✓; lift: `−(w_pq_m+w_pq_dw) = −0.2094` ✓.
All values from `model_facts.py`. §0.4 is exact.

**0.e §0.3's four partition sums are exact.** `[stated: model_facts]`
`Σw_qn = 0.118+0.583+0.1849+0.0928+0.0213 = 1.0000`; `Σw_pq = 0.6057+0.1166+0.1849+0.0928
= 1.0000`; `0.55+0.13+0.06+0.20+0.04+0.25−0.23 = 1.00`; `0.95+0.05 = 1`. ✓

**0.f A5's identity is algebraically correct.** All of `share_Q*_nom`, `pQ_level*`,
`p_Q*_level` have SS = 0 (`au_pac.mod:4226–4232` + the "all component levels are 0 at SS"
comment, consistent with `resid = 4.4e-16`). Hence the correction is a product of two
SS-zero deviations, its linearization is exactly zero, `piQ_lin = Δ pQ_level_lin`, and
`piQ_gap = Δ pQgap_level + corr_nl` **exactly**. ✓ Deviation paths and raw stationarized
paths are identical because `ys = 0` for every variable in the correction.

**0.g §0.5 is right that `.mod:2771` is false**, and understated: `piQ` feeds `pi_m_ne`
(:3364), `pi_m_e` (:3374), `pi_ib` (:3394), `pi_ih` (:3398), `pi_x` (:3408)
**contemporaneously**, and `piQ(-1)` feeds four `h_pac_*` blocks and `b_pi_au_gap`
(:2171). Those import/investment/export deflators accumulate into `p_M_ne_level`,
`p_IB_level`, `p_X_level`, which are read *back* by `share_m_nom`/`share_ib_nom`. So the
Divisia correction is a **closed feedback loop** (shares → correction → piQ → deflators →
shares), not a dead-end report. That strengthens the case for W2.4 #1 and it is a fact the
memo should state.

---

## BLOCKING FINDINGS

### B1 — `dynare/gates/check_nl.m` already exists and does most of W1. The spec never mentions it, and ships a **contradictory** nonlinear-row expectation.

`[stated: dynare/gates/check_nl.m, 144 lines, + its committed report]`

`check_nl.m` compiles `au_pac.mod -DREGIME=0`, asserts SS residual via `assert_ss_resid`,
asserts `max|Jp1| < 1e-10`, builds `T = −(J0\Jm1)`, `R = −(J0\Jexo)` (:47 — character-for-
character the spec's W1.2), runs a Jacobian-perturbation linearity audit with an
`EXPECT_NLROWS` constant, runs the identical Newton `backsolve` local function, computes
1× and 10× arms, tests `gap10/gap1 ∈ [80,120]`, and writes `gates/check_nl_report.txt`.
It is in the tree, passing, with a report on disk.

Two consequences:

1. **The spec's P1 expects 3 rows; `check_nl.m:21` pins `EXPECT_NLROWS = 2`.** Both are
   correct *for their own probe* (check_nl's probe list, :51–52, never touches `u_gap` or
   `nairu_rep`, so the `u_meas_bev` row can't move; the spec's full-vector probe does). But
   the repo will then contain two maintained nonlinearity censuses with different
   published answers and no cross-reference — precisely the drift class CLAUDE.md names as
   the project's dominant failure mode, and precisely the failure `check_nl.m`'s own header
   comment (:9–15) documents having already happened once ("this REGIME=0 gate's default
   was never updated … running this gate with its documented/shipped default FAILED").
2. **The spec discards a hard-won lesson.** `check_nl.m:53–56` uses **asymmetric** deltas
   on `ln_K_nm`/`ln_N_eff` with the explicit comment: *"the CES depends on the DIFFERENCE
   (ln_K_nm − ln_N_eff); a UNIFORM +0.5 on both leaves that difference (hence the CES
   Jacobian row) UNCHANGED ⇒ the nonlinearity goes UNDETECTED."* The spec's P3 does not
   perturb those at all (fine), but the spec presents its probe design as new work and does
   not record the lesson; a future edit to P3 will re-introduce the bug.

**Required response:** either (a) fold W1 into `check_nl.m` as an extension (preferred —
one census, one report, one `EXPECT_NLROWS`), or (b) if a separate diagnostic is genuinely
wanted, `solve_backward_nl.m` must *import* the census expectation from `check_nl.m`
(shared constant or explicit cross-assertion) and `check_nl.m`'s header must point at it.
Two independent copies of `backsolve` and two independent row censuses is not acceptable
under the project's own staleness doctrine.

---

### B2 — The `divisia_corr` payload is **not a reweighting**: its weights do not sum to zero, so it is not invariant to uniform inflation. The contaminant is (output gap)×(inflation) and it is the same order as the payload.

This is the mathematical kill shot. Show the algebra.

A Divisia (chained) deflator inflation is `π^D_t = Σ_i s_{i,t−1}·Δp_{i,t}` with
`Σ_i s_i = 1`; the fixed-weight comparator is `π^F_t = Σ_i w_i·Δp_{i,t}` with `Σ w_i = 1`.
The reweighting correction is

```
corr_t = Σ_i (s_{i,t−1} − w_i)·Δp_{i,t}          and since Σ_i (s_i − w_i) = 0,
       = Σ_i (s_{i,t−1} − w_i)·(Δp_{i,t} − Δp̄_t)   for ANY common Δp̄_t.
```

The second line is the defining property: **a reweighting cannot change a uniform
inflation.** If every sector deflator rises by the same δ, the Divisia index and the
fixed-weight index both give δ and the correction must be exactly 0.

Now the model. `share_Qi_nom = 100·w_qn_i·(vol_i − ln_Q) + w_qn_i·(p_i − pQ_level)`
(:2775–2783) is, to first order, `100·(S_i − w_qn_i)` — the share deviation in
percentage points. So `share_Qi_nom/100 = s_i − w_qn_i`, and the model's correction
(:2467–2470) is `(1/100)·Σ_{i∈{nm,m,nmk,dw}} share_Qi_nom(-1)·Δp_i`. Set every
`Δp_i = δ`:

```
corr = (δ/100)·( share_Qnm_nom + share_Qm_nom + share_Qnmk_nom + share_Qdw_nom )(-1)
     = (δ/100)·( share_VA_sum_nom − share_Qag_nom )(-1)
```

and by §0.4 (which I re-derived independently at 0.d above),

```
share_VA_sum_nom = −100·(yhat_nm_dem + iv_gap) − 0.0014·pQ_level_nm + 0.0014·p_Qm_level
```

so

```
corr|uniform δ  =  −(yhat_nm_dem + iv_gap)(-1)·δ  −  share_Qag_nom(-1)·δ/100  +  O(1e-5)·δ
```

**which is not zero.** The model's "Divisia reweighting correction" contains a term equal
to **minus the realised market output gap plus inventories, times aggregate deflator
inflation.** That is not a reweighting; it is a gap×inflation cross-term with no index-
number interpretation.

**Magnitude — it is not negligible.** Take a shock delivering `yhat_nm_dem = +0.006`
(≈ a +1% market output gap contribution; `yhat_nm_dem` is fraction-class and enters `ln_Q`
additively, :2766) and a common deflator-inflation deviation `δ = 0.2 %/q`. Then
`share_VA_sum_nom ≈ −0.6 pp` and the spurious term is `−0.6·0.2/100 = −1.2e-3 %/q`.
Compare with the payload magnitudes already measured at 1-σ impulses
(`dynare/gates/check_nl_report.txt`): `piQ` gap = 3.5e-2 (`eps_pcom`), 6.8e-3 (`eps_cn`),
1.5e-3 (`eps_pQ_nm`), 7.7e-4 (`eps_q_us`), 7.9e-7 (`eps_tot_perm`). **The contaminant sits
in the middle of the payload distribution.** W1.6's `divisia_cum` — the number W4.1 §3
headlines — would therefore be, for several shocks, dominated by an accounting artefact.

Root cause: nominal GDP in this model is *not* the sum of nominal sector VAs. `ln_Q`
(:2766) carries `+ yhat_nm_dem + iv_gap` outside the `w_qn` partition, and `pQ_level`
(:2184) uses the `w_pq` basket, not `w_qn`. Both wedges leak straight into the Divisia
weights.

**Required response (MAIN-SESSION `.mod` change, spec must specify it before W1 runs):**
make the correction mean-invariant. Minimal exact fix — subtract the common component:

```
+ (1/100)*( share_Qnm_nom(-1) *((pQ_level_nm - pQ_level_nm(-1) - pi_ss_au) - (pQ_level - pQ_level(-1) - pi_ss_au))
          + share_Qm_nom(-1)  *((p_Qm_level  - p_Qm_level(-1))            - (pQ_level - pQ_level(-1) - pi_ss_au))
          + ... )
```

i.e. `Σ_i share_Qi_nom(-1)·(Δp_i − Δ pQ_level_detrended)`. This is identically zero under
uniform inflation whatever the weights sum to, is still a product of two SS-zero deviations
(so **still order-1 inert, production still bit-identical**), and reduces to the textbook
`Σ(s_i−w_i)(Δp_i−Δp̄)` form. The alternative (renormalise the weights by
`share_Qi_nom − w_pq_i·share_VA_sum_nom`) is equivalent at second order but uglier.

Until this lands, `divisia_corr`/`divisia_cum` must not be reported as "the reweighting"
and the memo must not headline them.

---

### B3 — Agriculture's omission from the Divisia is a **specification bug, not a data-deferral (P0c)**, and the spec's P3 "negative control" cements it. (Answers open question 1.)

`[stated]` The spec repeatedly justifies omitting `ag` as "ag has no dedicated deflator —
deferred P0c", and W1.3/P3 makes `share_Qag_nom` a *negative control*: "if perturbing it
changes anything, someone wired ag in without updating this driver."

Agriculture does not need a dedicated deflator. It already has one in this model: **ag VA
rides `pQ_level_nm`**, stated twice and implemented twice —
- `au_pac.mod:1730`: *"Tier-3 FIX (2026-07-03): +0.0035 = the missing agriculture price
  slice (ag VA rides `pQ_level_nm`, as in `share_Qag_nom`) — the four weights now sum to
  1.0000 exactly"*;
- `au_pac.mod:2783`: `share_Qag_nom = 100*w_qn_ag*(ln_Q_ag − ln_Q) + w_qn_ag*(pQ_level_nm
  − pQ_level)` — the ag *price* leg is `pQ_level_nm`.

So `w_pq_nm = 0.6057` already contains ag's price mass, and the correct nm price leg of the
correction is `(share_Qnm_nom(-1) + share_Qag_nom(-1))·Δ pQ_level_nm`. The model uses
`share_Qnm_nom(-1)` alone. The omission is an unweighted `share_Qag_nom·ΔpQ_level_nm/100`
term; `w_qn_ag/w_qn_nm = 0.0213/0.583 = 3.65%` of the nm leg's *base*, and rather more of
its *deviation* because farm output is the model's most volatile VA series.

This is a one-token fix (`share_Qnm_nom(-1)` → `(share_Qnm_nom(-1) + share_Qag_nom(-1))`),
free of new data, and it should be bundled with B2's fix in the same `.mod` edit.

**Required response:** delete the P0c deferral framing; specify the one-term `.mod` change;
invert P3's negative control into a **positive** control (perturbing `share_Qag_nom` MUST
move the `piQ` row after the fix, and must not before it).

---

### B4 — The assertion floor `|gap1| > 1e-8` is asserted with no measurement of the noise floor, and the model's **exact unit roots** integrate Newton error without decay.

`[stated]` `dynare/gates/check_bk_var_report.txt:3`: `max|eig(T)| = 1.000000 [<= 1+1e-6:
bounded, unit roots OK]`. The model has *exact* unit eigenvalues — I exhibited one
constructively at 0.c (`d = pQ_level_nm_cyc − pQ_level_nm`, `d(t) = d(t−1)` with zero shock
loading), and the closure session's stress gate reported five more.

**Derivation of the floor.** Both arms propagate through the same `T`. Write the accumulated
error `e_t = T·e_{t−1} + δ_t`.

*Linear arm.* `δ_t` is pure BLAS roundoff, `‖δ‖ ≲ √n·u·‖T‖·‖Ŷ‖ ≈ 20·1.1e-16·‖Ŷ‖ ≈
2e-15·‖Ŷ‖`.

*Nonlinear arm.* Newton stops at `‖r‖∞ < τ = 1e-12`. The residual maps to a solution error
`e^N ≈ J0⁻¹ r`, so the *per-period injected* error is `‖e^N‖ ≲ ‖J0⁻¹‖·τ` — for `τ = 1e-12`
this is **three to five orders larger** than the linear arm's roundoff, and it is injected
fresh every period.

*Accumulation.* In a strictly stable direction (`|λ|<1`) errors damp to `δ/(1−|λ|)`. In a
**unit-root** direction they do not damp at all: `e_H ~ √H·δ` for random signs, `H·δ` if
systematically signed. With `H = 200`:

```
floor(gap)  ≈  H · ‖J0⁻¹‖ · τ  =  200 · ‖J0⁻¹‖ · 1e-12  =  2e-10 · ‖J0⁻¹‖
```

| `‖J0⁻¹‖∞` | floor on `gap1` |
|---|---|
| 10 | 2e-9 |
| 10² | 2e-8 |
| 10³ | 2e-7 |
| 10⁴ | 2e-6 |

`‖J0⁻¹‖` is **not measured anywhere in the repo** and there is no reason to think it is
small: `J0` carries the model's units bridges, so its row scales span ≥ 3 orders — `100·w_qn_nm
≈ 58` in every overlay row (:2775–2803), `∂u_meas_bev/∂u_gap = 100·exp(·)/1 ≈ 10²` (:3053),
`O(1)` in the identity rows, and `1/(1−w_pq_m) = 1.13` in `piQ_dom`. A `‖J0⁻¹‖` of 10²–10³
is entirely plausible, which puts the floor at **1e-8 to 1e-7 — at or above the spec's
assertion threshold**, and uncomfortably near the smallest already-measured payload
(`eps_tot_perm`, `piQ` gap `7.854e-07`, `check_nl_report.txt`).

Note the spec makes this *worse* than June/`check_nl` on two axes at once: `H` 120 → 200
(more accumulation, D7) and the floor tightened relative to `check_nl`'s effective
`|gap1| ≳ 1e-10` gate (its `NOISE=1e-8` applies to the **10×** gap).

**Required response, all cheap:**
1. Report `1/rcond(J0)` and `‖J0⁻¹‖∞` in the report header. One line.
2. **Measure the floor** rather than assume it: re-run one shock with `τ = 1e-14` and
   report `max_t |gap1(τ=1e-12) − gap1(τ=1e-14)|`. The A6 floor must be set to ≥ 10× that
   measured number, not to a literal `1e-8`.
3. Report `max_t |pQ_level_nm_cyc(t) − pQ_level_nm(t)|` along the **nonlinear** path. By
   0.c this is identically zero in exact arithmetic, so whatever it measures **is** the
   unit-root numerical drift, directly. It is the single best floor diagnostic available
   and it costs one line.
4. Add iterative refinement (one extra Newton step after the tolerance is met), or lower
   `τ`. Given `check_nl` already converges in ≤ 12 iterations, one extra step is free.

---

### B5 — A6's "nominal block is clean of CES curvature" (D9) is false: the CES enters the nominal block with a **×58 amplifier**, and the spec simultaneously asserts on variables D12 says are not to be asserted.

Two defects in one assertion.

**(i) The real/nominal partition does not exist.** `au_pac.mod:3510`:
`yhat_nm_dem = ln_Q_nm_dem − w_qn_nm·ln_QN_nm − kappa_mqc·qn_m_abs + w_qn_nm·eps_q`.
So the CES output `ln_QN_nm` (:2684) enters `yhat_nm_dem` with coefficient `−w_qn_nm =
−0.583`. And `yhat_nm_dem` enters, at minimum:
- `pQ_level_nm`'s law (:2322) as `(yhat_nm_dem/w_qn_nm)*b2_pQ` — hence `pQ_level` (:2184),
  hence `piQ` (:2466), all three of which A6 asserts on;
- `share_VA_sum_nom` with coefficient **−100** (0.d above).

Net CES → `share_VA_sum_nom` gain: `−100 × (−0.583) = +58.3`. A6 therefore asserts a
quadratic band on a variable carrying a 58×-amplified CES curvature term — the exact
contamination D9 says makes the assertion illegitimate. D9's rationale is refuted by the
model's own wiring.

**(ii) A6 and D12/W2.3 contradict each other.** A6's subset is
`{piQ, piQ_dom, pQ_level, share_*}`. The glob `share_*` matches `share_VA_sum_nom` and
`share_E_sum_nom`. W2.3 and D12 say explicitly: *"no assertion on these two in W1, they
are diagnostics of model economics, not of the port."* As written the spec both asserts
and does not assert on them. An implementer following it verbatim gets an assertion.

**Required response:** enumerate the A6 subset explicitly —
`{piQ, piQ_dom, pQ_level, share_Qm_nom, share_Qnm_nom, share_Qnmk_nom, share_Qdw_nom,
share_Qag_nom, share_x_nom, share_m_nom}` — excluding the two sum residuals by name, and
strike D9's "clean of CES curvature" rationale, replacing it with the honest one (these are
the variables whose gap is *dominated* by the payload, not free of curvature).

---

### B6 — `eps_tot_perm = 10.0` is **200 standard deviations**; the k=10 arm is **2000 σ**. A6 at that amplitude is a designed-in false FAIL, and the memo headline would be a 200-σ shock. (Answers open question 4.)

`[stated: au_pac.mod:4645]` `var eps_tot_perm; stderr 0.05;` — and the comment records that
0.05 *replaced* a 0.50 placeholder precisely because "a permanent ToT shift is RARE/small"
and the larger std "over-injected I(1) variance … inflated the simulated moments". The
June driver's `10.0` predates that recalibration.

Full σ-audit of W1.4's table (`stderr` values at `au_pac.mod:4545, 4587, 4602, 4645`):

| shock | stderr | W1.4 1× impulse | in σ | k=10 arm, in σ |
|---|---|---|---|---|
| `eps_tot_perm` | 0.05 | 10.0 | **200 σ** | **2000 σ** |
| `eps_pcom` | 6.4933 | 3.0 | 0.46 σ | 4.6 σ |
| `eps_i` | 0.1105 | 0.25 | 2.26 σ | 22.6 σ |
| `eps_wdr` | 0.005 | 0.01 | 2 σ | 20 σ |

`pcom_bar = pcom_bar(-1) + eps_tot_perm` (:2512) is a driftless random walk, so the 1× arm
is a **permanent +10% real commodity-price level shift** — the label "10% permanent ToT" is
economically right — and the k=10 arm is a **permanent +100%** shift, fed simultaneously
into `pi_Q_m` (:2650) and `p_oil_usd_level` (:2868).

**Why A6 then fails by construction.** With `gap(k) = a k² + b k³ + O(k⁴)` (no `k⁰`/`k¹`
terms, since the two arms agree to first order),

```
ratio(k) = gap(k)/gap(1) = k²·(1 + βk + …)/(1 + β + …),   β := b/a
band k²·[0.85,1.15] at k=10  ⇒  |9β/(1+β)| ≤ 0.15  ⇒  |β| ≲ 0.0169
```

β is set by how far the dominant nonlinearity is pushed from its expansion point. For the
CES the expansion parameter is `((σ−1)/σ)·z = −0.8634·z` with `σ_nm = 0.5366` `[model_facts]`
and `z = ln_K_nm − ln_N_eff − ln_lambdaN`. `|β| ≲ 0.017` requires `z` to move by only a few
per cent at the 1× arm. A 2000-σ permanent commodity shock does not respect that. The
likely outcomes are, in order: A6 out of band on `eps_tot_perm` → W3.4's "investigate before
any memo number is quoted" → the whole go-live stalls on an artefact of impulse choice; or
Newton fails to converge, which under W1.5 is **fatal and destroys the report** (see B7).

**Required response:** express every impulse as a multiple of `sqrt(diag(M_.Sigma_e))`
(`check_nl.m:67, 72` already does exactly this), pick a common σ-multiple across shocks,
and report both the σ-multiple and the economic magnitude. For the memo (open question 4):
**lead with the 1-σ impulse** — the artefact is `M_.Sigma_e` in the compiled object, no
citation problem — and *optionally* report the 10% ToT as a clearly-labelled "200 σ,
scenario-scale" sensitivity. A memo headline number computed at 200 σ from a model
linearised at the SS is not defensible.

---

## NON-BLOCKING BUT CONCRETE (fix while you're in there)

**N1 — `M_.equation_tags` does not exist; the field is `M_.equations_tags`.** W1.3 says
*"map row → equation name via `M_.equation_tags`"*. `check_nl.m:138` uses
`M_.equations_tags` (plural) with `isfield` guarding. As specced the driver silently falls
through to row indices, and A3's failure output — the whole point of A3 — becomes
unreadable integers. One character.

**N2 — W1.6's raw-levels branch is wrong, and would inject a `−pi_ss_au` error.** The
parenthetical says *"when computed on raw `Y` levels it must be applied to the nm and nmk
legs exactly as the equation writes it."* In the **generated stationarized** model the
`−pi_ss_au` has already cancelled the `LT_P` increment (0.b); the generated correction leg
is plain `Δx_nm`. Applying `−pi_ss_au` on raw stationarized levels biases the nm and nmk
legs by `−0.625·share_i/100` per period — a systematic error that would swamp the payload
and break A5. The two branches are identical only because `ys = 0` for every variable
involved (0.f), not for the reason the spec gives. Delete the parenthetical; state instead:
*deviation paths and raw paths coincide because every variable in the correction has
`ys = 0` (`au_pac.mod:4226–4232`), and the trend subtractions are already discharged by
Dynare's `log_deflator` substitution.*

**N3 — W1.5's post-convergence residual assert is dead code, and the reported Newton
residual is off by one iteration.** The loop breaks when the residual *at the current* `yt`
is `< 1e-12`; re-evaluating at the same `yt` returns the same number, which is already
`< 1e-12 < 1e-10`. The assert can never fire. Conversely, when `maxit` is exhausted the
last Newton *update* is applied and its residual is never evaluated — `check_nl.m:124–132`
has the same off-by-one, and its reported `max Newton residual = 5.6e-13` is therefore the
*pre-update* residual. Fix: after the loop, evaluate once at the final `yt` and use **that**
for both the assert and the reported figure.

**N4 — W1.5/W1.9's fatal-`error()`-on-Newton-death contradicts W1.9's "evidence must
survive the failure."** A single divergence at the k=10 arm of one shock (see B6) destroys
the report for all four shocks including the three that converged. Catch per shock, record
`(shock, period, max|resid|, iterations)`, continue, and fail at the end after the report
is written — `check_nl.m`'s aggregate-then-assert structure (:94, :113) is the right
pattern and is already in the tree.

**N5 — A2 (`max|Jp1| < 1e-10` at the SS) is necessary but not sufficient for "purely
backward", and the gap is exactly the Divisia term's own shape.** A term like
`share(+1)·Δp(+1)` — a product of two SS-zero deviations at a *lead* — has an identically
zero lead-Jacobian at the SS while being genuinely forward-looking away from it. Today the
census (0.a) rules this out, but A3 would not catch it in future: if such a term were added
*inside* `piQ` or `ln_QN_nm`, the row is already in the expected set, so A3 passes and A2
passes while the backward recursion is silently invalid. Cost of closing it: evaluate
`max|Jp1|` at each P1/P2 **perturbed** point as well as at the SS. Two lines.

**N6 — nothing checks that the linear arm equals the production decision rule.** W1.2
asserts *"this IS the production order=1 rule"* with no evidence, in a repo whose evidence
discipline requires `[stated]` to be backed by a run. Mathematically `T = −(J0⁻¹Jm1)` and
Dynare's `ghx` are the same map when `Jp1 ≡ 0`; numerically they differ by `O(cond(J0)·u)`
and are produced by different code paths (QZ + static elimination vs one LU). Two cheap
decisive checks, either will do:
- compare `T`'s state columns to `oo_.dr.ghx` via `oo_.dr.order_var` / `inv_order_var`; or
- better, compare `Ylin` directly against `oo_.irfs.*` — `stoch_simul(order=1, irf=200)`
  (`au_pac.mod:4660`) has **already computed** 200-period order-1 IRFs at 1-σ impulses for
  `piQ`, `pQ_level`, `share_Qm_nom`, … so with a 1-σ impulse the check is
  `max|Ylin(v,:) − oo_.irfs.(v_shock)| < 1e-12`, free. This also ties the driver to the
  pinned production IRFs, which is what the memo's "production bit-identical" claim needs.

**N7 — W2.2's `eq_rhs_text_block` has a comment-ordering trap, and the *existing*
`eq_rhs_text` is silently broken for `piQ_dom`.** `check_weight_closure.py:94–106` takes
the single line *after* the tag and strips from `//`. For `piQ_dom` the tag line
(:2472) is followed by two full-line comments, so `eq_rhs_text('piQ_dom')` returns the
**empty string** — a hash of `""`, which would "pass" against any pin. Same for `piQ`
(:2461, four comment lines). The new block function must strip `//` comments **first**,
then scan for the terminating `;`, or a `;` inside a comment truncates the block. Also
worth asserting `rhs is not None and rhs != ""` in `check_j` — an empty RHS should be a
FAIL, not a hashable value.

**N8 — W2.2 check (i)-2 has a much stronger rationale than the spec gives.**
`Σ w_pq = 1` is not merely an accounting nicety: it is a **hard steady-state requirement**.
In `pQ_level` (:2184) the `LT_P(t)` trend enters via `w_pq_nm·pQ_level_nm`,
`w_pq_nmk·p_Qg_level`, and — through the lift `(pQ_level_nm − pQ_level_nm_cyc)` — via
`w_pq_m` and `w_pq_dw`; the LHS carries `LT_P(t)` with coefficient 1. The trend cancels iff
`w_pq_nm + w_pq_m + w_pq_nmk + w_pq_dw = 1`. Break it and the SS fixed point is destroyed
(A1 would fail). This matters because `model(balanced_growth_test_tol = 1e6)` (:2134)
**disables Dynare's own symbolic BGP test**, so nothing else catches it. State this in the
check's `--explain` text; it upgrades (i)-2 from hygiene to a genuine SS guard. (By
contrast (i)-1, (i)-3, (i)-4 are economics constraints, not SS requirements — each
`share_*_nom` equation trend-cancels individually.)

**N9 — the nonlinear path is a deterministic response, not an IRF.** For a backward model
the no-shock baseline stays exactly at `ys` and `y_t` is a deterministic function of
`(y_{t−1}, x_t)`, so the construction is sound `[derived]` — but the object is
`y(shock, no future shocks) − ys`, not `E[y|shock] − E[y]`. At order 1 these coincide; away
from it they differ by the Jensen terms the correction is precisely made of. The memo must
call it a *deterministic response path*, and must not compare its peaks to
`CURRENT_IRF_PINS.txt` as like-for-like.

**N10 — `divisia_cum` has no counterpart level in the model.** `piQ`'s correction never
re-enters `pQ_level`: `pQ_level` (:2184) is a function of `pQ_level_nm`, `p_Qm_level`,
`p_Qg_level`, `p_Qdw_level` only, and none of their laws reads `piQ`. So `Σ_t piQ ≠
Δ pQ_level` — the model has a Divisia inflation *rate* and a fixed-weight price *level*,
and every level consumer (the deflators, the real-conversions, the overlay itself) uses the
fixed-weight one. `divisia_cum` is therefore a shadow level with no model counterpart. That
is a legitimate thing to report, but W4.1's framing ("what went live … replacing reliance
on fixed weights for nominal aggregation") overstates it: what went live is a Divisia
*inflation report* plus its feedback through the deflator block (0.g), not Divisia nominal
aggregation. Say so in §5 "Interpretation & limits".

---

## Answers to the designer's open questions (numerics lens)

1. **Agriculture / P0c.** Not a deferral — a bug. See **B3**. Priority: bundle with B2 in
   the same `.mod` edit, *before* W1 runs, because both change the number W1 measures.
2. **Cumulative-Σ as a gate v2 row.** Not yet, and for a reason the spec doesn't give: by
   **B4** the cumulative sum over `H=200` is the single quantity most exposed to unit-root
   error accumulation, and by **B2** it is not yet the object it claims to be. Fix B2/B3,
   measure the floor per B4, *then* decide. Meanwhile the right standing-battery row is not
   `divisia_cum` but `max_t |pQ_level_nm_cyc − pQ_level_nm|` on the nonlinear path (B4.3) —
   a zero-in-exact-arithmetic quantity, which is what a gate row should be.
3. **Check E grammar for `:2771`.** Reword alone is sufficient; do not extend the grammar.
   Check E's test is *transitive reachability to a dynamic variable*, and post-Divisia the
   shares **do** reach dynamic variables (0.g), so the honest machine answer is "this claim
   is false" — the claim that survives ("order-1 inert") is a statement about the
   *linearisation*, which a reference-graph checker structurally cannot evaluate. Teaching
   Check E to parse it would only teach it to accept a claim it cannot test. The machine
   guard for order-1 inertness already exists and is the right one: the nonlinear-row
   census in `check_nl.m` (B1).
4. **Memo headline magnitude.** 1-σ, unambiguously. The 10% ToT impulse is **200 σ**
   (**B6**); `M_.Sigma_e` is the compiled artefact so a 1-σ impulse needs no external
   citation; and `check_nl.m:67,72` already implements σ-scaling.

---

## What would move this to PASS

1. B2 + B3 landed as one MAIN-SESSION `.mod` edit (mean-invariant correction + ag leg),
   with the "still a product of two SS-zero deviations ⇒ still order-1 inert" property
   re-stated and re-checked by A1/A6.
2. B1 resolved: one census, one `backsolve`, one report — either fold into `check_nl.m` or
   cross-assert.
3. B4: `‖J0⁻¹‖` and the τ-sensitivity floor reported; A6's floor derived from the
   measurement, not literal.
4. B5: A6 subset enumerated by name; D9's rationale corrected.
5. B6: impulses expressed and chosen in σ units; memo leads with 1 σ.
6. N1–N10 folded in (all are one-to-three-line changes).
