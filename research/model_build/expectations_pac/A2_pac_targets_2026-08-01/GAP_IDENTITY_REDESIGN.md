<!-- model-sha1: d6a3fac81e51cf79ca195abe6ec51d548712b203 | repo-head: fbdc98f | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-01 -->

# Gap identity vs damped proxy — deep-dive and tested redesign

**Question (principal):** the damped output-gap design is a bad design issue — investigate the
identity-vs-damped question deeply and find the way to overcome it.

**Method:** 8-agent workflow, 2026-08-01, on the post-A2-adoption working tree. Reader map +
F2 history + ECB-MC stabilizer inventory, then **built experiments** on scratch clones
(baseline reproduces the fresh −0.3846 pin): two re-point variants, a `theta_dem` sweep, and a
`rho_ynm=1.0` [superseded] counterfactual control (live 0.30). Evidence: `evidence/gapfix/`. Repo untouched by the workflow.

## 1. The reframing — the model is already identity-based; the defect is five readers

The realized architecture is ECB-style end-to-end **already**: `ln_Q` is bottom-up
(au_pac.mod:2729) with the *undamped* residual gap inside it; `yhat_nm_resid = ln_Q_nm_dem −
w_qn_nm·ln_QN_nm − …` (:3467) is a true identity gap over a demand accumulator error-corrected
to potential by `theta_dem=0.05` [superseded] (0.15 since the 2026-08-02 adoption; :1546, applied :3477); `yhat_au = ln_Q − ln_QN` (:2355) is an
identity. The damped AR proxy `yhat_nm` (ρ=0.30, :2361) survives as a parallel object — and
exactly **five** live behavioural readers still consume it instead of the identity:

| reader | line | term | timing |
|---|---|---|---|
| `piQ_hat` target | :2169 | `yhat_nm(-1)·a_pQ_y` (0.043) | lagged |
| `n_hat` target | :2278 | `yhat_nm(-1)·a_n_y` (0.257) | lagged |
| `pQ_level_nm` host | :2295 | `yhat_nm·b2_pQ` (−0.076) | contemp |
| `ln_ib_level_nm` host | :2321 | `yhat_nm·b3_ib` (**0.69**) | contemp |
| `ln_n_level_nm` host | :2331 | `yhat_nm·b5_n` (−0.0231) | contemp |

Everything else on `yhat_nm` is belief-state reads (four frozen h-vector terms :2179/:2286/
:2327/:2505 — :2505's loading is exactly 0), definition, or reporting. Meanwhile ~12 live
equations **already read the identity `yhat_au`** (consumption b3_c, housing b3_ih, fiscal
rule, tp, …). The in-code claims "BELIEF-ONLY proxy" (:2358) and "LAGGED forcing" (:2359) are
both **false** — flagged for comment hygiene.

**Measured size of the defect (baseline diagnostics):** under the 100bp monetary shock the
proxy peaks at −0.17% while the realized identity gap reaches −0.62% (corr 0.60, max
divergence 0.56pp) — behavioural equations currently see ~a quarter of the realized gap.

**History (why it survived F2):** at the F2 flip (4461291, 2026-06-13) re-pointing was demoted
to "cosmetic cleanup (optional)" and never executed; what WAS tested-and-rejected was *belief*
regen to the realized law (monetary IRF −1.405%, user-ratified against 2026-06-14). The
re-point of live readers itself was **never tested until today**. And the famous
`rho_ynm=1.0` [superseded] counterfactual (live 0.30) explosive evidence is a different experiment entirely (proxy-as-accumulator);
re-confirmed today on the post-adoption tree: 1.017259, same DSR/u_meas_bev/share_c_nom
eigenvector — that wall is real but **orthogonal** to the identity design.

## 2. The experiment: re-point fails at theta_dem=0.05 — and the failure is the finding

Both re-point variants (patch-plan timings; all-lagged control) **pass the formal BK gate**
but acquire a barely-damped ~55-quarter complex pair (max|eig| ex-unit 0.9982 / 0.99955 vs
baseline 0.9873): a ~14-year endogenous investment cycle. Monetary IRF becomes multi-decade
oscillation (yhat −0.50 @Q10 then **+0.49 @Q40**; `ln_ib_level_nm` swings ±6.6% vs baseline
−1.84 peak); supply wedges unconverged at Q200. The all-lagged variant is *worse* — **the
mechanism is loop gain, not timing** (the enlarged 68-eq simultaneous block solves fine).

**Diagnosis — a Samuelson multiplier-accelerator loop:** `b3_ib=0.69` (×1.715 units scaling)
now reads a regressor that (i) is near-unit-root (the accumulator's root is
`1−theta_dem = 0.95`, half-life ~13.5q vs the proxy's 0.6q) and (ii) **contains its own
dependent variable** (dln_ib feeds `ln_Q_nm_dem` at weight `w_ib·m_ib ≈ 0.087`). The damped
proxy was never a cosmetic residue — **ρ=0.30 is the load-bearing stabilizer of exactly this
loop.** The ECB comparison explains why they can afford the identity: their country blocks
have *no* policy rule and close through slow competitiveness; AUSPAC's flat price Phillips and
belief-insulated wage channel leave `theta_dem` as the only intrinsic damper on the demand
accumulator, and 0.05 is too weak once readers see the undamped gap.

## 3. The fix: re-point + theta_dem — the sweep is decisive

| config | max\|eig\| ex-unit | cycle | monetary yhat peak | ib peak | supply gap half-life |
|---|---|---|---|---|---|
| baseline (proxy, θ=0.05) | 0.9873 | none | −0.3846 @Q8 (pin) | −1.84 | ~Q40 |
| re-point, θ=0.05 | 0.9995 | 57q, half-life ~380y | −0.50 → **+0.49 @Q40** | ±6.6 | Q389 — REJECTED |
| re-point, θ=0.10 | 0.9868 | 48q damped residual | −0.3867 @Q8 (≈pin) | −5.0 → +3.4 | Q60 — compromise, NOT recommended |
| **re-point, θ=0.20** | **0.98728 ≈ baseline** | **none (all real modes)** | **−0.3001 @Q7 (−22%)** | −3.69 | **Q12** |
| control: θ=0.10, no re-point | ~baseline | none | −0.3397 (−12%) | — | — |

`theta_dem=0.20` [superseded] (candidate value; live 0.05 pending the principal's decision) dissolves the cycle completely, restores baseline spectral shape, keeps LR
supply neutrality bit-identical (+0.9878 @Q200), and delivers the *intended* stronger
accelerator (ib −3.69 vs −1.84) — at the honest price of a 22% shallower headline monetary
trough (full repin, not a tolerance pass). θ=0.10 matches the pin almost exactly but only as
offsetting distortions — components still cycle at ±3–5% (**a peak-only pin check is
misleading for this family; compare full H=200 component paths**).

**What necessarily stays on the proxy:** the :2361 law and the frozen h-vector belief reads —
the proxy becomes a genuine belief/expectation state. The belief companion, PV literals, and
the sigma_q/kappa_w companion-space pins never read `yhat_nm` and are arithmetically untouched
(no insulated-belief-VAR re-opening needed) — at the cost of a **wider disclosed frozen-belief
seam** (beliefs see ~13–28% of the realized gap). The alternative — h_pac regen to the
realized law — is the documented −1.405% trap; do not re-enter it casually.

> **ADOPTED 2026-08-02 (principal-approved), superseding §4's pending status:** deciding
> experiments (`evidence/gapfix/v_ct_010/015/020_results.txt`, `v_lag_015_results.txt`) chose
> the **contemp form + theta_dem=0.15** — the minimal all-real-spectrum configuration (θ=0.10
> rejected: 45.8q pair survives + wrong-signed employment rebound; lagged form worse at every
> θ). Landed with documented-seam (no h_pac regen), gates 3/3 PASS (HYBRID after a
> principal-approved band re-base in `check_bk.m`, 1e-3→1.5e-3 headroom, same remaining
> slack), pins repinned 2026-08-02 (VAR −0.3521 @Q7). Register §1.-4 is the authoritative
> record; remaining sub-items live there.

## 4. Decision points for the principal (adopted 2026-08-02 — see addendum above; original analysis below)

1. **theta_dem:** 0.20 (clean spectrum, −22% monetary) vs 0.10 (pin-preserving, residual 48q
   component cycle) vs sweep the untested 0.125–0.175 band first. The 22% shallowing is a
   calibration disclosure (theta_dem has no ECB counterpart — it is AUSPAC's native damper).
2. **Timing form:** the sweep covered only the all-lagged form; the keep-existing-timings form
   (better at θ=0.05: 0.9982 vs 0.99955) was not swept at 0.10/0.20 — one more run decides.
3. **Seam handling:** documented-seam (recommended, precedent :2204/:2230) vs h_pac regen
   (fires the §4.9 riders + re-pin doctrine + the −1.405% trap).
4. **Coefficient pedigree:** b3_ib/b2_pQ/b5_n were estimated on the aggregate gap and applied
   to the proxy; under the identity regressor a re-estimate is the cleaner long-run fix.

**Untested (hard preconditions for adoption):** REGIME=1/2 gates (all five readers are
regime-unconditional); non-monetary shock classes (the VAR-dl blow-up was shock-class-
specific); data-side validation (smoother fit, OOS/STOP-8, C18, moments); base_tree parity if
the tree moves before adoption.

**Adoption edit list (7 lines, human-executed, mirrors `v_ts_rp020`'s verified diff):**
:2169/:2278 lagged target-leg swaps; :2295/:2321/:2331 host swaps to
`(yhat_nm_resid(-1)/w_qn_nm)`; :1539 `theta_dem` 0.05→0.20 (or chosen value); comment hygiene
at :2358-2360 and :3402. Leave :2361, `rho_ynm=0.30`, all h-vector reads, and the belief VAR
untouched. Then: gates ×3, Tier-3 (h_pac leg will interrogate the :2169/:2278 aux-law
mirrors — seam decision), C21, check_gn_residuals, full repin + derive pins + C18, Check E/G,
register entries, RDP refresh (Check F fires).
