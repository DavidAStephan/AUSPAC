# The mining PAC companion, F1b — Dynare's h-vector convention, reproduced and applied

<!-- model-sha1: 62cdcd848cf786318563506f31462b22c6e55db6 | repo-head: c5dab9c3 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-14 -->

Closes the item register §1.-43 left open: *"Dynare's h-vector convention could not be reproduced
by hand — the derivation gives −0.000549 where Dynare produces +0.000812 — and that gap is exactly
how the fix went wrong. Re-scoping must start from the Dynare PAC solution convention."*

It is now reproduced **to 4.9e-17**, and the reproduction explains the reverted fix, the NaN, and
the un-reproducible +0.000812 as three symptoms of **one** cause.

---

## 1. The convention

`pac-tools/hVectors.m` implements three conventions from Brayton, Davis & Tulip (2000), selected by
a `kind` argument:

| `kind` | BDT eq. | meaning | growth-neutrality `lrcp` |
|---|---|---|---|
| `ll` | A.84 | target is **stationary** (level–level) | **`NaN` by construction** (`hVectors.m:66-67`) |
| `dl` | A.74 | target is **non-stationary**, enters the aux model in **levels** | finite |
| `dd` | A.79 | target enters the aux model in **first differences** | finite |

with

```
h = A(1)·A(β) · (kron(ι_m, H))' · (I_nm − kron(G, H'))⁻¹ · kron(ι_m, ι_n(id))      [ll]
```

`G`, `α`, `β` from `buildGmatrixWithAlphaAndBeta`; `A(1) = a₀ = b0`; the PAC lag polynomial carries
`b1`, which is why the naive discount `(1−b0)β` does **not** reproduce the vector.

**Reproduction.** The `h_pac_ib_m_*` vector has only three non-zero entries, so the relevant
companion block is closed and 3×3: `z = [dln_pcom, pcom_gap, ib_m_hat]`.

| entry | Dynare (`au_pac.mod` @ `c5dab9c3`) | recomputed, `kind='ll'` |
|---|---|---|
| `dln_pcom` | 0.0007680221483445 | 0.0007680221483445 |
| `pcom_gap` | 0.0006086664670615 | 0.0006086664670615 |
| `ib_m_hat` | 0.0322672896007986 | 0.0322672896007986 |

max error **4.9e-17**. Script: `hvectors_reproduce.py`.

## 2. What that immediately explains

**`kind` is inferred, and `'dl'` can never be inferred.** `+pac/+update/parameters.m:144-160`
chooses `'dd'` if `varmodel.nonstationary(target)` and `'ll'` otherwise. `'dl'` is reachable *only*
through the documented user override at line 171-172.

**AUSPAC's mining PAC was running as `'ll'`.** But the live target
`ib_m_hat = θ·(1−s_rent)·pcom_level/100 + ln_Leff_cyc` is **I(1)** — `pcom_level` error-corrects to
the driftless random walk `pcom_bar`, and `ln_Leff_cyc` cumulates `dln_pop_bar`. It enters the
companion in **levels**. That is the textbook `'dl'` case.

**(a) The NaN was not a bug.** `pac_model(..., growth = g)` returned
`pac_ib_m_..._growth_neutrality_correction = NaN` because `hVectors.m` returns `lrcp = NaN` for
`'ll'` *by design*. Dynare was declining to define growth neutrality for a target it had classified
as stationary. Reading it as a defect sent the last pass looking for a parameterisation fix.

**(b) The doubling was predictable, and is predicted exactly.** Under `'ll'` the expectation is a
discounted sum of expected future target **levels**, coherent only when the target mean-reverts to
zero. Give it a unit-root state and the term never dies. Recomputing on the reverted F1 companion:

| | `ll` (what F1 shipped) | `dl` |
|---|---|---|
| h on `pcom_bar` | **+0.0012625281** = `b0_ibm × A` exactly | +0.0012625281 |
| h on `ib_m_hat` | 0 | **−0.1269** = −`b0_ibm` |
| long-run `x/target` | **2.0000** | **1.0000** |

The `'ll'` column reproduces the reverted commit's minted values digit-for-digit, and the
long-run EC `b0(target−x) + pac_exp = 0` with `pac_exp → b0·target` gives `x → 2·target`.
**F1 had the right state and the wrong convention.**

**(c) The un-reproducible `+0.000812` is the `pcom_gap` entry of that same F1 companion**
(0.0008119812457211). The hand derivation that produced −0.000549 was computing a difference-form
expectation; Dynare was computing `'ll'`. Same disagreement, third symptom.

## 3. The fix

Two changes, both in `dynare/aux/aux_business_inv_m.mod`:

1. carry the trend: `pcom_bar = pcom_bar(-1) + eps_tot_perm`, `pcom_gap` takes `− eps_tot_perm`,
   and the target becomes the faithful static map `A·(pcom_gap(-1) + pcom_bar(-1))`. Without the
   trend state the companion cannot tell a permanent shock from a transitory one — it sees only
   `pcom_gap`, which *falls* when the trend rises. An **information** limitation.
2. `M_.pac.pac_ib_m.kind = 'dl';` between `pac.initialize` and `pac.update.expectation`.

Dynare then mints exactly the predicted vector (verified against the Python recomputation to all
printed digits, both before and after running it in the production tree).

### The load-bearing wiring decision in `au_pac.mod`

Under `'dl'` the target's own slot carries **−b0**, whose job is to cancel the `+b0·ib_m_hat(-1)`
in the error-correction term and hand the long run to the forward-looking sum. **What that slot is
fed decides which channels keep a long run.**

- Feed it the **full** live `ib_m_hat(-1)` ⇒ the EC cancels completely ⇒ every target driver the
  companion does not carry loses its long-run effect. Above all `ln_Leff_cyc`, which is **100 %** of
  `ib_m_hat` under `eps_pop_bar` (register §1.-45 follow-up (c)). Population would stop affecting
  mining capital.
- Feed it the **commodity component only** (`θ·(1−s_rent)·pcom_level(-1)/100` — what the companion
  actually forecasts) ⇒ the expectation pins the commodity trend, the surviving EC pins everything
  else. **Both channels keep a long run.**

The second is implemented. Measured (`F1b_acceptance.txt`), the long-run ratio
`ln_ib_m_cyc/ib_m_hat` @Q399 is **1.0000 under `eps_tot_perm` and 1.0000 under `eps_pop_bar`**.

## 4. Acceptance

Register §1.-43 demands two tests; the `'dl'` switch makes a third necessary.

| test | before (`c5dab9c3`) | F1 (reverted) | **F1b** |
|---|---|---|---|
| permanent-ToT expectation sign | **negative** at every horizon | positive | **positive** at every horizon |
| `x/target` @Q399, `eps_tot_perm` | 1.0000 | **2.0000** | **1.0000** |
| `x/target` @Q399, `eps_pop_bar` | 1.0000 | (untested) | **1.0000** |

The six-quarter wrong-signed dip in `ln_ib_m_cyc` after a permanent commodity-price *improvement*
is gone: the series is positive at every horizon.

## 5. ⚠ What this does NOT fix — and a correction to the register's framing

**A permanent terms-of-trade gain still leaves GDP slightly lower.** `eps_tot_perm → yhat_au` ends
at **−0.042 %**, and `NM_END_PIN` (0.0417) is **unchanged and still passing**.

§1.-43 presents "a permanent ToT GAIN permanently LOWERS GDP" as the consequence of the mining sign
error. It is not. The two are separable, and the arithmetic now separates them:

- the mining sign error was real, and it owned the **transitory trough** — `yhat_au` peak
  −0.213 % @Q8 → **−0.125 % @Q9**, a 41 % shallower dip;
- the **permanent** −0.042 % is carried by other channels (`s_bar = −θ_rer_com·pcom_bar`
  Dutch disease, `inc_out_gap` foreign-dividend outflow on foreign-owned mining, `nfa_bar`), and it
  was **already adjudicated** on 2026-08-11 as "the permanent-Dutch-disease channel XM-T2/T3 opened,
  not drift" (`check_bk_var.m:69`).

F1's `+0.098 %` came from the **doubling**, not from the correction. Fixing the companion correctly
returns the aggregate to its adjudicated value. Whether −0.042 % is the right Dutch-disease
magnitude is a separate, open question and is **not** evidence of a bug in the mining block.

## 6. ⚠ The transitory commodity response is smaller, and this is intended

Under `'ll'` the expectation coefficient on `pcom_gap(-1)` was `+0.0006087 + 0.0322673·A = +0.00093`;
under `'dl'` it is `+0.0008120 − 0.1269·A = −0.00045`, with the trend loading supplying the permanent
part separately. So a **transitory** boom now produces a *negative* expectation term from ~Q4 —
which is correct: the target is above its long-run level and falling, and a forward-looking agent
should not keep pushing capex into a boom it expects to end. The old vector pushed investment up
while the target fell back.

Consequences, all in the commodity channel and all re-pinned:
`eps_pcom → yhat_au` peak +0.384 % @Q6 → **+0.263 % @Q5**; `ln_Q` +0.425 % @Q26 → **+0.266 % @Q5**;
`dln_ib` +0.706 → **+0.473**; `ph_gap` −0.718 % @Q42 → **+0.667 % @Q5** (a **third** sign flip —
recorded as such in S04, not smoothed over).

## 7. How the ratchets behaved — the discipline §1.-43 asks for

`NM_REV_PIN` fired. It was asked *why* before being moved:

```
|end|  0.0417% -> 0.0417%   UNCHANGED  (NM_END_PIN did NOT fire)
|peak| 0.213%  -> 0.125%    41% shallower trough
ratio  0.1959  -> 0.3335    moved because the DENOMINATOR improved
```

The numerator is the long-run level effect and is untouched; the denominator is the transitory
trough the defect made deep. **The two pins discriminate the good fix from the bad one**: reverted
F1 moved `|end|` (0.042 → 0.098 — the doubling, and the pin fired); F1b moves only the ratio.
Re-pinned to 0.3335 with that reasoning recorded inline at `check_bk_var.m:67`.

## 8. Reusable

- **An h-vector loading on a unit-root state is a permanent expectation term under `'ll'`, and a
  permanent expectation term rescales the long run.** Check `x/target → 1` at Q399, not only the
  IRF sign — and check it under *each* permanent driver, not just the one being fixed.
- **`kind` is a modelling choice, not a Dynare internal.** It is inferred from a stationarity flag,
  cannot be inferred as `'dl'`, and is silently wrong whenever a companion carries an I(1) target in
  levels. **Every other AUSPAC PAC block should be audited for the same mismatch** — see §9.
- **A `NaN` from `growth=` is a classification signal**, not a numerical failure.
- The falsifier that worked: HYBRID and full-MCE gate reports must come back **bit-identical**
  (those regimes use the MCE recursion, not the h-vector). Both did.

## 9. Open — the obvious next question

`kind` was never audited for the other five PAC blocks. `pac_c`, `pac_ih`, `pac_n_nm`, `pac_ib_nm`,
`pac_pQ_nm` are all inferred, so each is `'ll'` or `'dd'`, never `'dl'`. Any of them whose live
target is I(1) and enters its companion in levels has the same latent defect. `aux_consumption_dd`
and `aux_pQ_nm_dd` exist precisely because that question was met before and answered with `'dd'`;
whether the `'dd'` variants are the live ones, and whether the remaining `'ll'` blocks have
stationary targets, is **not established here**. Recommended as the next job in this area.
