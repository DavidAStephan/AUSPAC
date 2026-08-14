# `kind` audit across all six PAC blocks — CLOSED NEGATIVE for the other five

<!-- model-sha1: 62cdcd848cf786318563506f31462b22c6e55db6 | repo-head: c5dab9c3 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-14 -->

Executes the follow-up §1.-46 left open. **Verdict: the doubling hazard is confined to the mining
block and is fixed. No other block can have it, and this is proved rather than measured.**

## 1. What was actually at risk

Under `kind='ll'` the PAC expectation is `h'z` with `h' ∝ (I − kron(G, M'))⁻¹ · (target selector)`.
Every term in that inverse decays **iff the companion `M` is a strict contraction**. So:

- `max|eig(M)| < 1` ⇒ every expectation term dies ⇒ **`'ll'` cannot rescale the long run**;
- `max|eig(M)| = 1` ⇒ the expectation term on that direction is permanent ⇒ if the target loads
  it, the long-run EC is rescaled (§1.-46: `x → 2·target`).

This is a property of the **companion**, so it is decidable directly. Tool:
`kind_audit_companion.m`.

## 2. The inferred `kind`, measured

Every block's `kind` is **inferred**, and `+pac/+update/parameters.m:144-160` can only ever infer
`'ll'` or `'dd'`. Measured `nonstationary` flag on each companion:

| satellite | PAC block | `nonstationary` | inferred `kind` |
|---|---|---|---|
| `aux_consumption` | `pac_c` | all zero (23) | `ll` |
| `aux_housing_inv` | `pac_ih` | all zero (20) | `ll` |
| `aux_employment_nm` | `pac_n_nm` | all zero (21) | `ll` |
| `aux_business_inv_nm` | `pac_ib_nm` | all zero (22) | `ll` |
| `aux_pQ_nm` | `pac_pQ_nm` | all zero (22) | `ll` |
| `aux_business_inv_m` | `pac_ib_m` | all zero (22) | **`dl` (forced, §1.-46)** |

⚠⚠ **`aux_business_inv_m` reports `nonstationary` ALL ZERO even though it now carries `pcom_bar`,
a genuine unit root.** Dynare's flag is a **declaration** property — whether a variable enters the
`var_model` through `diff()` — **not** a computed property of the transition matrix. So the
inference is blind precisely where the hazard lives, and **no amount of correct model-writing would
have made Dynare infer `'dl'` here.** That is the structural reason this defect class is invisible.

## 3. The decisive result — companion spectral radii

The companion matrix carries a **constant row** when the VAR has intercepts (`n = #states + 1`),
contributing an eigenvalue of exactly 1 that is *not* an economic unit root. Stripping it (verified
against `check_belief_sync`, which independently reports 0.9850 for `esat_consumption`):

| companion | PAC block | economic `max|eig(M)|` | unit roots | verdict |
|---|---|---|---|---|
| `esat_consumption` | `pac_c` | **0.9850** | 0 | **SAFE** — strict contraction |
| `esat_employment` | `pac_n_nm` | **0.9850** | 0 | **SAFE** |
| `esat_pQ` | `pac_pQ_nm` | **0.9850** | 0 | **SAFE** |
| `esat_housing_inv` | `pac_ih` | **0.9850** | 0 | **SAFE** |
| `esat_business_inv` | `pac_ib_nm` | **0.9850** | 0 | **SAFE** |
| `esat_business_inv_m` | `pac_ib_m` | **1.0000** | 1 (`pcom_bar`, `ib_m_hat`) | handled by `kind='dl'` |

**Five of six are strict contractions at exactly 0.9850** (they share the `lambda_ibar = 0.985`
`ibar` row — the slowest belief state). For those, `'ll'` is internally coherent and the doubling
is impossible. **`esat_business_inv_m` is the sole companion carrying a genuine unit root.**

## 4. Two of the six do not use an h-vector at all

In REGIME=0, `pac_expectation_pac_ih` and `pac_expectation_pac_ib_nm` are **not** h-vectors —
they are direct proportional terms (`au_pac.mod:2049`, `:2094`):

```
pac_expectation_pac_ih    = kappa_pac_ih*(ln_Leff_cyc(-1) - ih_hat(-1));
pac_expectation_pac_ib_nm = kappa_pac_ib*(ln_QN_nm_cyc(-1) - sigma_nm*rKB_hat(-1) - ib_hat(-1));
```

So the `kind` question is **moot** for them regardless of their companions, and it independently
confirms why the 44 `h_pac_ih_*`/`h_pac_ib_nm_*` parameters are adjudicated dead. **Live h-vector
blocks: `pac_c`, `pac_n_nm`, `pac_pQ_nm`, `pac_ib_m` — four**, matching Check N.

## 5. The `_dd` satellites are a deliberate split, already correct

`aux_consumption_dd.mod`, `aux_pQ_nm_dd.mod` and `aux_housing_trend.mod` declare their targets
non-stationary, infer `'dd'`, and exist **only to mint the growth-neutrality constants**
(`regen_kappa_c_gn.m:23-28` reads `pac_c_pac_growth_neutrality_correction` out of
`aux_consumption_dd`; `kappa_c_gn = 0.0718817812118743`). The plain satellites mint the h-vector
under `'ll'`. **Someone already understood the `'ll'`-vs-`'dd'` distinction and built the two-satellite
design around it** — it just was never applied to mining, where the required kind is the third one,
`'dl'`, which Dynare cannot infer.

## 6. ⚠ The design asymmetry this creates, stated plainly

`esat_business_inv_m` is now the **only** companion carrying a non-stationary state. Every other
belief companion is a pure stationary gap process — the **insulated belief VAR** (a closed ruling).
Mining beliefs now see a permanent trend that no other block's beliefs see.

That is the deliberate price of putting the permanent terms-of-trade channel into mining
expectations, and it is exactly why `'dl'` is required there and nowhere else. It is **not** a
generalisable pattern: adding a trend state to any other companion would demand the same `kind`
change, and doing it without one reproduces the reverted `87f993ed` doubling. Recorded so the
asymmetry is a documented choice rather than something a future reader "tidies up".

## 7. ⚠ A test I ran that does NOT answer this question — recorded so it is not re-run

`kind_audit_sweep.m` measures `x/target` at Q399 for every block × every shock. **It is not a valid
cross-block PAC diagnostic**, and its output file says so at the top. The ratio isolates the PAC
term only when every *other* term in that block's EC equation vanishes in the long run — true for
`pac_ib_m` alone. Elsewhere the long run is pinned jointly:

- `pac_pQ_nm` carries a **second error correction**, `theta_rer*(pcm_aud_level(-1) −
  pQ_level_nm_cyc(-1))`, plus `gamma_ulc_nm*(dln_ulc − pibar_au)` and `pi_ss_au`;
- `pac_n_nm` carries `(yhat_nm_dem/w_qn_nm)*b5_n`;
- `pac_c` carries `yhat_au*b3_c`, `(i_gap/100)*b2_c`, `alpha_c_r*pv_r_lh_gap`.

So ratios of ~1.5 (`n`) and ~2.3 (`pQ`) are **structural, not defects** — and the ~2.3 is a
particularly dangerous coincidence, because it looks like the doubling signature and is not.
The first run of this sweep reported "399 of 414 BROKEN"; that number is an artefact of a
too-loose threshold (most targets are 1e-6 noise) plus this conflation. **Kept, relabelled, and
caveated rather than deleted, because the trap is worth seeing.** `pac_ib_m` is 1.0000 under all
four permanent shocks.

## 8. What is NOT covered

The spectral test closes the **doubling** hazard. It says nothing about the **fidelity** hazard —
whether a companion faithfully represents its live target — which is what the original mining defect
was (right kind for what the companion modelled, wrong model of the target). That is Check N's
domain, and Check N's stated limit still stands: **set membership is not specification equivalence**,
so it catches a missing driver but not a wrong sign among present ones.

All three live non-mining targets do have permanent responses (`c_hat` +2.317 under `eps_pop_bar`,
`n_hat` −0.152, `piQ_hat` +0.169) while their companions are strict contractions — i.e. **the
companions cannot forecast the permanent component of their targets**. Under the insulated-belief-VAR
ruling that is by design: beliefs are about the cycle, the EC term pins the level. It is coherent
under `'ll'`. It is flagged here only so that the fact is on the record rather than rediscovered.
