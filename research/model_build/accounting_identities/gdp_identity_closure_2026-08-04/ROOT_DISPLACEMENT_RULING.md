<!-- model-sha1: 5568f24dd2a85c4874c6060022afd62a2cd34002 | repo-head: 1124ced | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-04 -->

# Register §1.-4 — root-displacement analysis, and the ruling it was gating

**Question as posed:** *why do demand-side reader changes move the `beta_uip` jumper root?*
**Deliverables asked for:** a ruling on whether a third band re-base is defensible, and a rule of
thumb for which reader classes are cheap.

Evidence: `reader_rootdisp_sweep.m` → `reader_rootdisp_sweep.txt`, and
`probe_xsplit_mechanism.m` → `xsplit_mechanism_probe.txt` (both new this pass, both in this
directory). All numbers are REGIME=2 (HYBRID), object = `oo_.dr.eigval`, i.e. byte-for-byte the
object `gates/check_bk.m:42-48` gates on.

## 0. Method note — why this is exact, not a sensitivity study

Every candidate reader in this programme was built with a disable switch that reproduces the prior
model bit-identically. That turns a *structural* perturbation into a *parametric* one: the edge is
present in the compiled equations at every sweep point and one scalar dial λ takes its coefficient
from exactly 0 to 1. One compile, no equation editing, no comparing two different models.

Cross-validation that the switches are true: the all-off configuration returns
`max|eig| = 1.088584384`, which reproduces SPEC.md's recorded post-Stage-A baseline `1.088584`
exactly. The disable switches are what they claim to be.

`sweep_pqn_loopgain.m` was **not** reused. It is REGIME=0 and its object is the backward transition
`T = -J0\Jm1`, whose max modulus is pinned at 1.000000 by the model's unit roots. It maps a
different pathology (the slow-oscillatory loop gain). Nothing in the pre-existing machinery measured
the forward jumper across structural variation.

## 1. The root is correctly identified (this was an assumption everywhere)

Every statement in the register about "the `beta_uip` jumper root" assumed `max|eig|` *is* that
root. Tested by moving `beta_uip` and watching:

| beta_uip | 1/beta_uip | max\|eig\| | wedge | d(max)/d(1/β) |
|---|---|---|---|---|
| 0.90 | 1.111111 | 1.112962 | 0.001850 | — |
| 0.91 | 1.098901 | 1.100683 | 0.001782 | 1.0056 |
| 0.92 | 1.086957 | 1.088646 | 0.001690 | 1.0077 |
| 0.93 | 1.075269 | 1.076841 | 0.001572 | 1.0101 |
| 0.94 | 1.063830 | 1.065261 | 0.001431 | 1.0123 |

Slope ≈ 1 with a small, slowly-varying wedge. **Confirmed:** `max|eig|` is the `1/beta_uip` PV
jumper displaced by a structural loop gain, and that wedge is the object §1.-4 is about.

## 2. The recorded mechanism for the export split was FALSE

SPEC.md §4c and the `au_pac.mod` note both recorded:

> the split makes `dln_x_res` live, and `dln_x_res == eta_xm*(dln_Q_m - g_qm)`, so `yhat_nm_dem`
> acquires a **new read of mining output**, which propagates into the UIP jumper.

That was an inference from co-occurrence and it is wrong. Two independent measurements:

1. Re-driving the correction off mining **capacity** `ln_QN_m` — which carries no `q_m_gap` at all,
   since `ln_Q_m ≡ ln_QN_m + q_m_gap` — gives `max|eig| = 1.089225`, **identical to six decimals**.
2. Setting `eta_xm = 0`, `b_xres = 0`, which makes the correction term identically zero and removes
   the mining read completely, gives `1.089225264` — **identical to nine decimals**.

The correction term contributes **exactly nothing**. The whole displacement is the *other* half of
the split, which nobody looked at: `m_xnr` is a derived residual, so lowering `m_xres` necessarily
**raises the coefficient on the existing read of `dln_x`**, from `m_x = 0.3388` to
`m_xnr = 0.5255` — **+55%**.

This also re-labels the handoff's first "clean calibration point". *"Adding a new state read of
mining output to `yhat_nm_dem` → +0.0516%"* was not a new-read cost at all; it was a +55% reweight
of an existing, loop-coupled read.

**Why `dln_x` is so expensive and `dln_c` is not.** `dln_x` is exchange-rate-driven twice over —
directly through `b3_x*s_gap` and again through its EC target `ln_x_eq`'s `gamma_x*s_gap` leg — and
`s_gap` is the UIP jumper's own state. Re-loading it raises the gain of the closed loop
`s_gap → dln_x → yhat_nm_dem → pQ/n/ib → i_10y/UIP → s_gap`. `dln_c` has no exchange-rate leg.
[stated] Severing the direct leg alone (`b3_x = 0`) removes 36% of the displacement
(0.000579 → 0.000369). [inferred] The balance runs through the `gamma_x` route; not separately
tested.

## 3. Rule of thumb — measured cost by reader class

At λ=1, as % of the jumper root's own level. Displacement is **linear in the coefficient** and
**additive across edges** (largest cross-term 1.75e-5 on a 6.2e-4 sum, ≈2.8%), so a per-reader
budget is meaningful.

| class | example | cost | stable under overdrive? |
|---|---|---|---|
| report-only accumulator, no dynamic reader closure | `cap_rec_E` | **0.0000%** — exactly zero at every λ to 8 | yes |
| reweight inside the **import block** | `q_iad_cnr` (both twins) | **−0.0000%** (slightly *stabilising*) | yes, to λ=16 |
| reweight of a demand-accumulator read with **no FX leg** | `m_c → m_cnr` on `dln_c` | **+0.0057%** | to λ=4 |
| reweight of a demand-accumulator read that is **FX-driven** | `m_x → m_xnr` on `dln_x` | **+0.0532%** (≈9×) | to λ=64 |

**The rule: the cost is set by how tightly the read variable is coupled to the UIP loop, not by
whether the edge is new.** Newness is nearly irrelevant — `cap_rec_E` and the `iad` split are both
new reads and both free. A leg's expenditure weight is not the driver either: consumption is a
*larger* leg (w_c 0.55 vs w_x 0.25) reweighted by +20% for 1/9th the cost.

**THIRD CONFIRMATION, and it sharpens the rule (added 2026-08-04, Stage F).** The
import-substitution channel (`msub_mechanism_probe.txt`) costs **+0.0625% of level** — more than
the export split — and its algebra is **purely predetermined**: the term
`dln_m_ne − beta_m_ne*iad` reduces identically to `b0_m_ne*m_ne_gap(-1) + b1_m_ne*dln_m_ne(-1) +
eps_m_ne`, two lagged states and a shock, with no contemporaneous variable surviving. Severing the
RER content of the import ECM target (`gamma_m_ne = gamma_m_e = 0`) does not merely reduce the
displacement, it turns it **negative** (−0.000142, below the OFF baseline); severing the own-lag
term alone changes nothing (+0.000702).

So: **being LAGGED does not make a read cheap.** The earlier framing ("a slow predetermined stock
like `dln_k_dw` is cheap") was right about `dln_k_dw` for the wrong reason — what makes it cheap is
that a dwelling stock is not exchange-rate-coupled, not that it is predetermined. Restated:

> **Cost ≈ (size of the loading change) × (the read variable's exchange-rate content).**
> Timing is irrelevant; `s_gap` reached through a lag is as expensive as `s_gap` read directly.

Practical form: **before building a content correction, ask whether the demand component it
re-weights has an exchange-rate leg.** If it does (exports, and to a lesser extent imports' relative
price), budget an order of magnitude more than the weight alone suggests.

## 4. The ruling — is a third band re-base defensible?

**The band is not the determinacy condition, and the margin is not close.** Overdriving the export
dial alone (the only edge that stays solvable and linear across the range):

| λ | max\|eig\| | % of level vs baseline | n_exp | nsfwrd | vs band | determinacy |
|---|---|---|---|---|---|---|
| 1 | 1.089225 | +0.053 | 3 | 3 | OVER | HOLDS |
| 4 | 1.090941 | +0.210 | 3 | 3 | OVER | HOLDS |
| 16 | 1.097448 | +0.802 | 3 | 3 | OVER | HOLDS |
| 64 | 1.118326 | +2.654 | 3 | 3 | OVER | HOLDS |

Determinacy (`n_exp == nsfwrd`, which `check_bk.m:79` itself calls "the real determinacy test")
holds out to **+2.65% of level**, against a band set at **+0.035%**. The band is roughly **75×
tighter than the boundary it is imagined to protect**.

*(A first attempt overdrove all three edges together and stopped at λ=8. That stop was the
consumption dial leaving the solvable region — Part 2 shows it unsolved at λ=8 on its own — not
determinacy failing. Reporting it as "the determinacy boundary" would have repeated exactly the
mis-attribution §2 above corrects.)*

**Ruling, for the principal to adjudicate — not taken this session.**

The band conflates two jobs:

- **(J1) determinacy.** Already covered, separately and better, by `bk_ok`. Verified here with a
  ~75× margin. The band adds nothing to J1.
- **(J2) unintended-drift tripwire.** This is the band's real and valuable function, and it works
  *because* it is tight.

Re-basing a third time degrades J2 to buy something J1 already provides. The recommendation is
therefore **not** "widen it again" but **split the two**:

1. keep `bk_ok` as the determinacy gate (unchanged);
2. replace `eig_band = max(1./disc)*(1+ε)` — where ε has had to grow 1e-3 → 1.5e-3 → 1.9e-3 because
   the model legitimately keeps acquiring couplings — with a tripwire pinned to the **current
   measured root** plus a small fixed tolerance, re-pinned deliberately per adjudicated change, the
   way `check_weight_closure.py`'s (h)/(j) hashes and `sd_gap_decomp.m`'s M1 control already work.

That keeps the tripwire permanently tight instead of permanently eroding, and makes each
displacement an explicit decision with a recorded number rather than a silent draw on a shared
budget.

### ✅ ADJUDICATED AND IMPLEMENTED (2026-08-04, principal's decision)

The split was adopted. As landed in `dynare/gates/check_bk.m`:

- **`bk_ok` (determinacy) — unchanged.** Still `n_exp == nsfwrd`. Backed up by `irf_ok`
  (`|yhat|<2%`, `|s_gap|<5%`), which catches any blow-up that somehow preserved the explosive
  count. No replacement ceiling was added — one would recreate the conflation the split removes.
- **`eig_band` deleted; `drift_ok` added.** A **two-sided** tripwire, `|maxeig − pin|/pin ≤ 1e-5`,
  against a per-regime pinned *measured* root (`EIG_PIN.R2 = 1.088646`, `EIG_PIN.R1 = 2.216626`).
  Two-sided matters: the old band was `maxeig <= band`, so a root moving **down** was invisible —
  a real blind spot, since this programme produced two structurally meaningful downward
  displacements (the `iad` split, and Stage F once its RER content was severed).
- **The tolerance is below every real change, deliberately.** Run-to-run reproduction at a fixed
  model is exact to 9 dp, so 1e-5 is ~1e4× the noise and under all three measured displacements
  (+0.0057%, +0.0532%, +0.0625%). Any adjudicated change now **fires** the gate and must be
  re-pinned deliberately, with the measurement recorded in the pin history — the
  `check_weight_closure.py` (h)/(j) hash idiom applied to the jumper root.
- **Re-pin procedure** is written out at the `EIG_PIN` definition, ending: *never widen
  `EIG_DRIFT_TOL` to make a change fit — that is the failure mode this replaced.*

**Falsified, not assumed.** Temporarily enabling Stage F reproduced the intended separation
exactly: `bk=1 drift=0` — determinacy holds, drift fires — with the assert message stating that in
words. Reverted; both regimes then PASS (HYBRID drift +9.6e-08, full-MCE −1.9e-07).

**Ripple: C21's R2 eigenvalue criterion retired entirely.** It parsed `check_bk.m`'s band formula
by regex, which no longer exists. Importing the drift tripwire would have been *wrong*: C21
perturbs parameters by design, so every point drifts and a pinned tripwire would fire on all eight
channels — recreating the vacuity fixed earlier the same day. Its R2 gate now rests on `bk_ok` plus
the IRF/nominal/reversion/overshoot criteria. Verified: **all eight verdicts unchanged** (5 PASS /
3 FAIL, both arms), so the eigenvalue criterion was never load-bearing there.

**Consequence for the export split:** it stays **disabled**. It fails the band as written, the band
as written is what governs until adjudicated, and `check_bk.m:100` prohibits a third widening. The
machinery is left in place behind its disable switch and the corrected mechanism is recorded at the
`m_xres` assignment in `au_pac.mod`.

## 5. What this does NOT establish

- The `gamma_x` route's share of the export cost is [inferred], not measured.
- Eigen*vector* decomposition ("which eigenvector family absorbs it") was not done — the root was
  identified by its response to `beta_uip` instead, which answers the operative question more
  directly and at far lower cost.
- The cost table is measured at the current parameterisation. It is linear and additive *there*;
  Part 2 shows curvature appearing by λ≈2–4, so the linearity is local.
