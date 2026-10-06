<!-- model-sha1: 1d0855151442ce9947aee17108b34c2d2f02c98f | repo-head: 82628e03 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-11 -->

# SCOPING — `theta_nfa`: the external-stock closure

> ## ✅ EXECUTED 2026-08-11 — **C2 ADOPTED**: `theta_nfa` 0.05 → **0.025** PAIRED with
> `alpha_s_nfa` 0.002 → **0.000844**. See register §1.-39. Full battery PASS.
>
> **⚠ ONE CLAIM IN THIS DOCUMENT WAS STALE AND IS CORRECTED HERE.** §3.1 said `FX_PHASE_PIN`
> "stands at **1.000** and has NO HEADROOM". That was its state at the BoP session; R1 and the
> subsequent FX work moved it. At execution the live pin was **0.929477** with a measured ratio of
> **0.922380** and tol +0.02 — i.e. headroom **0.027**, not zero. The error was quoting the prior
> session's number instead of reading `gates/check_bk_var.m`, which is exactly the failure mode the
> register's read-the-register-for-verdicts-never-for-values rule exists to prevent.
>
> **And the direction of risk was backwards too.** §3.1 predicted C2 would push `fx_ratio` *toward*
> the ceiling. Measured: it moves **away** — 0.922380 → **0.819777**, headroom 0.027 → **0.130**.
> A slower stock with a proportionally smaller coefficient spreads the FEER contribution out, so the
> Q19 depreciation hump shrinks while the appreciation trough deepens slightly.

**Status: SCOPED — EXECUTED. The body below is the pre-execution scoping record.**
Prior work: register §1.-38 + `research/blocks/trade_fx/bop_netlending_2026-08-11/{SESSION_REPORT.md,CROSS_MODEL_CHECK.md}`;
commits `7fa8b532` (BoP block), `82628e03` (BoP cross-model read).
New tracked diagnostic this pass: **`dynare/diagnostics/theta_nfa_sweep.m`** + its report.

---

## 1. The question

`theta_nfa = 0.05` is a stock error-correction on the net foreign position:

```
nfa_gdp = nfa_gdp(-1) - theta_nfa*(nfa_gdp(-1) - ss) + tb_gap - inc_out_gap + reval
```

**No comparator has it.** ECB-BASE eq 67, ECB-MC eq 62, peer AU models D38 all accumulate purely;
FR-BDF has no BoP block at all and stabilises the external position through the household MPC.
AU data does not support it either: NIIP/GDP is AR(1) **ρ = 1.0078 (se 0.0150)**, unit root not
rejected, point estimate *above* one.

`1/theta_nfa = 20` is the flow→stock multiplier that sets the FEER leg's long-run gain, and the
register calls that gain "an ARTEFACT OF THAT DEVICE, not a measurement".

---

## 2. ★★★ WHAT IS ALREADY MEASURED — the constraint is now QUANTIFIED and ANALYTIC

`dynare/diagnostics/theta_nfa_sweep.m`, all three regimes. **`au_pac.mod:1569`'s claim that
`theta_nfa` "must stay" is TRUE** — unlike the analogous `beta_uip` determinacy claim, which the
same programme found false. But **the stated reason is wrong**, and the true one is much more
useful.

### 2.1 The bound is the no-Ponzi condition, and it is exact

With the `chi_nfa_i` interest leg, `nfa_gdp`'s autoregressive coefficient is
`1 − theta_nfa + chi_nfa_i·(i_ss+tp_ss)/100`. Setting `theta_nfa = 0` does not give a unit root —
it gives an **explosive** one, because net interest compounds on an unstabilised position:

```
theta_nfa > chi_nfa_i·(i_ss+tp_ss)/100 = 0.5 × 1.3491/100 = 0.006745
```

The sweep confirms this to **six decimal places**: at `theta_nfa = 0` the measured max|eig| is
**1.006745**, exactly `1 + 0.006745`. BK **fails** at 0.000 and 0.005 (one extra explosive root,
`n_exp = nsfwrd + 1`) and **holds** from 0.01 up, in **all three regimes**.

### 2.2 ⚠ It is NOT about the forward jumpers — `au_pac.mod:1569` is wrong on this

The comment says `theta_nfa` keeps the model "BK-safe **under the forward jumpers**". **REGIME=0
has `nsfwrd = 0` and fails identically** (n_exp goes 0 → 1 at the same threshold). This is a
debt-dynamics condition on the stock itself, present in every regime, and it is the same object as
FR-BDF's stability condition `c > (ī−g)/ī` — imposed directly on the stock instead of derived from
the consumption function. **That substantially rehabilitates `theta_nfa` as a device**: it is the
family's stability requirement in a different location, not an arbitrary BK patch.

### 2.3 The live value has a 7.4× margin, and the data prefers the bound

| | `theta_nfa` | implied NIIP AR | vs data (ρ = 1.0078, se 0.0150) | `1/theta_nfa` |
|---|---|---|---|---|
| **live** | 0.05 | 0.9567 | **3.4 se away** | 20.0 |
| **no-Ponzi bound** | 0.006745 | 1.0000 | **0.52 se — indistinguishable** | 148.2 |

So the two objectives point in opposite directions: moving toward the data and the family moves the
FEER flow→stock gain from 20 to 148 and takes the no-Ponzi margin to zero.

### 2.4 `theta_nfa` barely touches monetary transmission

Across the whole feasible grid (0.01 → 0.20, a 20× range), the 100bp `eps_i` `s_gap` trough moves
**−0.3230 → −0.3209 in HYBRID (0.7%)** and **−0.6307 → −0.6459 in full-MCE (2.4%)**. The monetary
IRF is effectively invariant. **Whatever binds, it will not be the monetary shock.**

---

## 3. What the real constraint almost certainly is — MEASURE THIS FIRST

Not determinacy, not the monetary IRF. The exposure is the **sustained-flow** channel, where
`1/theta_nfa` actually bites:

1. **`FX_PHASE_PIN` has NO HEADROOM.** It stands at **1.000** after the BoP session (0.9695 →
   0.9993); at 1.0 the medium-horizon depreciation exactly equals the appreciation and the
   `fx_ok`/`fx_phase_ok` leg flips which phase it reports. Raising `1/theta_nfa` raises the FEER
   leg's contribution to exactly the phase that flips it (§1.-34: 56% of that phase is the FEER leg).
   **This is the most likely first failure and it currently has zero margin.**
2. **The `eps_tot_perm` ratchet.** Already tripped once this month (|end| 0.0337% → 0.0417%) and
   re-pinned with the adjudication recorded. A permanent ToT shock is precisely a sustained flow
   into the stock.
3. **`nfa_gdp` tail drift** in `irf_ok` (bound 0.05) — a slower stock returns more slowly.

⚠ **The sweep in `theta_nfa_sweep.m` does NOT measure these.** Its `resol`-based IRF path returns
`(irf n/a)` in REGIME=0 (`nsfwrd = 0`; `resol` rejects the reused `dr`), which is exactly the regime
where `check_bk_var` holds the `eps_tot_perm` and `FX_PHASE` legs. **Extending it to the permanent
shock in REGIME=0 is the first task**, and it needs a `stoch_simul`-based path (or one compile per
grid point) rather than `resol`.

---

## 4. Candidates

**C1 — Lower `theta_nfa` toward the no-Ponzi bound, alone.** Most data-consistent and most
family-consistent. ⚠ But it multiplies the FEER gain by up to 7.4× into a pin with zero headroom,
and leaves no stability margin. Almost certainly fails §3.1 — measure before arguing.

**C2 — ★ Joint move holding `alpha_s_nfa/theta_nfa` fixed.** The identified object is plausibly the
**product** — the long-run RER response to a *sustained* CA flow — not either factor, and nobody
ever selected the quotient (`.mod:3552`: "Nobody selected 0.889; it is the quotient of two
independently-calibrated numbers, and `alpha_s_nfa = 0.002` was never swept"). Holding it fixed
makes the stock's persistence data-consistent while leaving the FEER economics untouched, and §2.4
says the monetary IRF is nearly invariant anyway. **This is the candidate with the best prior.**
Requires deciding what the product should be — which is a real question, since neither factor was
ever estimated.

**C3 — Adopt the FR-BDF closure.** Retire the stock EC; let external stability fall out of the
consumption function. Architecturally correct and matches the reference AUSPAC is a replication of.
⚠ Large: AUSPAC has no four-sector financial account, and FR-BDF's condition binds through the MPC,
which is estimated and load-bearing elsewhere. Out of scope for a coefficient pass; note as the
long-run target.

**C4 — Do nothing, re-document.** Legitimate, and **stronger than it was before this pass**: the
device is now shown to be the family's own stability condition (§2.2) rather than an arbitrary
patch, with a 7.4× margin. The honest residual is the 3.4 se distance from AU data and the
unswept quotient.

---

## 5. Do NOT re-chase

`kappa_nfa = 0` (NFA→consumption) — closed, **and now corroborated by ECB-BASE's own estimates**
(Table D.20: NFA leg t = 1.11, both rate legs exactly 0.000; the equation is a pure AR(1)).
The **stock-based dividend rewrite** — perversely signed on AU data (t −3.18). The `nfa_reval`
unit-class rescale — §5.39, refuted by direct measurement. The **companion rate leg** — declined,
and §2 now shows *why* it will stay declined until `theta_nfa` moves: its 4.2% wrong-signed
depreciation was `1/theta_nfa` amplification.

## 6. Battery reminder

Register §3. ⚠ Specifically: `check_bk_var` carries the `eps_tot_perm` reversion leg, the
`NM_REV_PIN`, and the `FX_PHASE_PIN` — all three are the ones at risk here, and `FX_PHASE_PIN` has
no headroom. Never widen a tolerance to absorb a move; re-pin with the adjudication recorded.
⚠ `au_pac.mod:3637`'s invariant (`nfa_bar`'s AR must equal `nfa_gdp`'s) is preserved automatically
when the **parameter** moves, since both equations read `theta_nfa` — verified this pass. It would
be broken by hand-editing either coefficient.

## 7. Owed regardless of the ruling

- **Fix `au_pac.mod:1569`** — "BK-safe under the forward jumpers" is wrong (§2.2), and the bound
  `chi_nfa_i·(i_ss+tp_ss)/100` should be stated there so the next reader does not re-derive it.
- **Fix `au_pac.mod:3633`** — the `(report-only)` tag on `nfa_gdp` is false; it drives `s_gap` in
  both branches. Check E judges only 4 claims and does not catch this phrasing.
