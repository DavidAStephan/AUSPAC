<!-- model-sha1: 4283f34bab5608e47f2c6ddb3c3be69e3265e2be | repo-head: 8bbce690 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-11 -->

# §1.-35 — the permanent-ToT `s_gap` wedge, attributed

Steps A–C of the agreed plan. **`dynare/au_pac.mod` is untouched.** Two new read-only diagnostics:
`dynare/diagnostics/m7_sgap_wedge.m` (three regimes, leg decomposition + belief-literal
decomposition) and `dynare/diagnostics/m7_rlong_trace.m` (REGIME=0, gate-identical transition,
component trace). Evidence: `A_baseline_ecform.txt`, `BC2_wedge.txt`, `C2_rlong.txt` in this folder.

---

## 0. Summary

1. **§1.-35's stated mechanism is refuted.** The wedge is not the `1/(1-rho_s) = 4.44x` branch gain
   acting on `alpha_s_pi` / `alpha_s_rlong` / `alpha_s_uip`. All three regimes leave a permanent
   wedge, and the two forward regimes — whose branch has **no `rho_s` term at all** — leave one of
   the same order and **opposite sign**.
2. **In REGIME=0 the wedge is ONE leg, ONE driver.** `alpha_s_rlong` holds **+0.1117%** (130.8% of
   the wedge), offset **−0.0263%** by the FEER leg. `alpha_s_uip`, `alpha_s_pi` and `beta_s_tot`
   terminate at **exactly zero** — two of the ticket's three named suspects contribute nothing.
3. **The driver is `cp_gap`, the sovereign premium**, and it enters UIP with the **wrong sign**.
4. **The expectations hypothesis fails in REGIME=0 and holds in both forward regimes**, by the full
   size of the permanent policy-rate level. That is what flips the wedge's sign across regimes.

The `4.44x` is real and it **amplifies** the wedge; it does not create it. At a gain of 1 the same
leg would still leave +0.0251%.

---

## 1. Step A — the premise test

Terminal `eps_tot_perm` ×10% → `s_gap`, H=400 (`m7_sgap_wedge`, DR path):

| regime | `s_gap` branch | terminal `s_gap` |
|---|---|---|
| REGIME=0 (production) | `PVMODE_iuip==0`, carries `rho_s = 0.775` | **+0.0854%** |
| REGIME=2 HYBRID | forward, **no `rho_s`** | **−0.0925%** |
| REGIME=1 full-MCE | forward, **no `rho_s`** | **−0.0462%** |

A `1/(1-rho_s)` accumulation cannot produce a wedge of 0.0925 in a branch with nothing to
accumulate ([`au_pac.mod:3419`](../../dynare/au_pac.mod)). REGIME=0 is not even the largest.
`s_bar` is −2.14% in every regime, so the wedge is ~4% of the trend move it sits beside.

## 2. Step B — leg decomposition, REGIME=0

Exact and additive in a linear model: `s_gap(inf)·(1-rho_s) = Σ_k c_k·driver_k(inf)`.
**Identity residual 9.3e-17** (gate transition) / **1.2e-16** (DR transition) — the decomposition
closes to machine precision, which is what makes the table below evidence rather than assertion.

| leg | terminal wedge held | share |
|---|---|---|
| `alpha_s_rlong` · real long-rate differential | **+0.11172%** | **130.8%** |
| `(1-rho_s)·alpha_s_nfa` · FEER gap | −0.02633% | −30.8% |
| `alpha_s_uip` · `pv_i_uip` | **+0.00000%** | 0.0% |
| `alpha_s_pi` · (`pi_au_gap`−`pi_us_gap`) | **+0.00000%** | 0.0% |
| `beta_s_tot` · `pcom_gap` | **+0.00000%** | 0.0% |

`pv_i_uip` terminates at **exactly zero**, and so does every one of the 16 belief states in the
frozen VAR-PV literal (`BC2_wedge.txt` §3; reconstruction residual 8.1e-20). The belief companion is
insulated and stationary, so it **cannot** carry a permanent component — which also refutes the
hypothesis I raised in the plan, that the FX wedge might be inherited from the permanent real gap
through the belief states. It is not.

### 2.1 Two transitions, two numbers — reconciled

`check_bk_var` pins the wedge at `NM_SGAP_END_PIN = 0.0868`, but builds its transition as
`T = -(J0\Jm1)` on the natural ordering ([`check_bk_var.m:42`](../../dynare/gates/check_bk_var.m)),
while `m7_feer_ecform.m` reconstructs `Tfull` from `oo_.dr.ghx`. On the **gate's own** object:
`s_gap` @Q400 = **+0.08538%**, @Q200 = **+0.08680%**. The pinned 0.0868 is the **Q200** value, but
the gate reads `s(end)` with `Hn = 400`, i.e. 0.0854. Both are inside `NM_SGAP_END_PIN_TOL = 0.010`,
so nothing fails — but the pin's provenance is a horizon the gate does not use. Worth correcting
when §1.-35 is next re-pinned; not a defect on its own.

## 3. Step C — the trace

The `alpha_s_rlong` composite is
`(i_10y_eh(-1) − pi_c(-1)) − (ibar_us(-1) + ustp_gap(-1) − pi_us(-1))`. Terminals (`C2_rlong.txt`):

| component | terminal (%/q) |
|---|---|
| `i_10y_eh` | **−0.012568** |
| `pi_c`, `pi_au`, `piQ`, `pi_au_gap` | **exactly 0** |
| `ibar_us`, `ustp_gap`, `pi_us`, `pi_us_gap` | **exactly 0** |
| **composite** | **−0.012568** |

Every inflation term and the entire US side revert exactly. The composite **is** `i_10y_eh`. And
`i_10y_eh = pv_i + tp + cp_gap` ([`au_pac.mod:3334`](../../dynare/au_pac.mod)) decomposes:

| | terminal (%/q) |
|---|---|
| `pv_i` (expected policy-rate PV) | **+0.000000** |
| `tp` (term premium) | **+0.000000** (`beta1_tp = 0`, `ustp_gap → 0`) |
| `cp_gap` (**sovereign premium**) | **−0.012568** |

`cp_gap = rho_cp·cp_gap(-1) − phi_db·(w_G(-1)−w_G_ss) − phi_df·b_G(-1)`. Check:
`(−0.30×0.006242 − 0.15×0.000085)/(1−0.85) = −0.012569`. ✓

**The complete chain, every step measured:**

```
10% permanent ToT boom
  -> permanent fiscal improvement            w_G +0.006242, b_G +0.000085
  -> sovereign premium falls permanently     cp_gap -0.012568 %/q  (= -5.0bp annualised)
  -> EH long rate falls permanently          i_10y_eh -0.012568   (pv_i = tp = 0)
  -> real long-rate differential             -0.012568            (US side, pi_c exactly 0)
  -> alpha_s_rlong injects  -0.02*(-0.012568) = +0.0002514 /q
  -> x 1/(1-rho_s) = 4.444                   = +0.11172%
  -> FEER leg offsets                        -0.02633%
  => net +0.0854% (Q400) / +0.0868% (Q200)
```

## 4. The defect: a risk premium entering UIP with the wrong sign

`alpha_s_rlong` reads `i_10y_eh`, which **includes the sovereign premium**. The leg treats a
rate fall caused by a *risk-premium compression* identically to one caused by an *expected-policy*
decline. Those have **opposite** exchange-rate implications. In UIP with a country premium
`ρ`, `i_dom = i_for + E[Δs] + ρ`: a fall in `ρ` lowers the domestic rate **and appreciates** the
currency, because less compensation is required to hold the asset.

The model currently delivers: commodity boom → better fiscal position → lower sovereign premium →
lower long rate → **weaker AUD** (`s_gap` +0.112). That is backwards.

**This is the completion of a ruling already made.** On 2026-08-08 the UIP/FX reader was
deliberately re-pointed from `i_10y` to `i_10y_eh` precisely to keep the counter-cyclical gap
premia (`chi_i10y_u`, `chi_i10y_pv`) out of the exchange-rate loop — the comment at
[`au_pac.mod:3334`](../../dynare/au_pac.mod) states it, and §5.20/the theta=0 closure ruled
"UIP must read `i_10y_eh`". That change removed **two of the three** premia from the FX reader and
left the third. `cp_gap` is a premium by the `.mod`'s own description ("sovereign premium"),
sourced to ECB `DE_CP_10Y`.

**Candidate remedy R1 — the `alpha_s_rlong` leg reads `pv_i + tp`, not `i_10y_eh`.** Leg-selective
(as §1.-35 requires), no coefficient changed, no parameter added, no units bridge. It removes the
+0.1117 leg; the *partial* prediction is a residual wedge of ≈ **−0.026%** (the FEER leg alone), a
69% reduction that also puts REGIME=0's **sign** with both forward regimes. That is a partial
prediction only — `cp_gap` moves cyclically (peak @Q92) so GE feedback will alter it, and it must be
measured, not asserted. `tp` is itself a premium and terminates at zero here, so `pv_i` and
`pv_i + tp` are equivalent for this wedge; that choice is separate.

**Not proposed:** adding a correctly-signed sovereign-premium FX channel. That is a new channel, not
a correction, and should not ride along.

## 5. The second finding: the EH fails in REGIME=0 only

Terminals under the same shock (`BC2_wedge.txt` §4):

| | `pv_i` | `i_au` | EH: do they agree? |
|---|---|---|---|
| REGIME=0 | **+0.000000** | **+0.043909** | **NO — off by the whole amount** |
| HYBRID | +0.036296 | +0.036108 | yes (2e-4) |
| full-MCE | +0.024207 | +0.023711 | yes (5e-4) |

Under the expectations hypothesis the long rate must converge to the short rate. It does, to four
decimals, in both forward regimes. In REGIME=0 `pv_i` terminates at **exactly zero** while the
policy rate settles **+0.0439 %/q above neutral** — and that +0.0439 is not noise: the Taylor rule
responding to the permanent unemployment gap gives `beta_u × u_gap = 0.644 × 0.0682 = 0.0439`. ✓

The cause is structural. In REGIME=0, `pv_i` = Σ(belief states) + `1.0×ibar(-1)`
([`au_pac.mod:3328`](../../dynare/au_pac.mod)). Every belief state is stationary and terminates at
zero, and `ibar` does not move under this shock. **So the belief companion anchors permanent rate
expectations to the neutral rate alone, and any permanent policy-rate deviation from neutral is
invisible to it.**

This explains the cross-regime sign flip in §1: `i_10y_eh` ends **−0.0126** in REGIME=0 (`cp_gap`
alone) but **+0.0265** (HYBRID) and **+0.0050** (full-MCE), where `pv_i` outweighs the same
negative `cp_gap` (−0.0098, −0.0192).

**This is a limitation to name, not necessarily to fix.** The insulated belief VAR is a closed
ruling and a backward companion's blindness to permanent levels may be intrinsic to REGIME=0. But
it is currently undocumented, it is the reason the production regime disagrees in *sign* with both
forward regimes on this object, and it should be recorded as a known property of the production
regime rather than rediscovered.

## 6. What §1.-35 should say

- Strike the attribution to `alpha_s_pi` / `alpha_s_uip` — both measured at **exactly zero**.
- Strike "each of which still carries the branch's `1/(1-rho_s) = 4.44x`" as the *cause*. The 4.44x
  amplifies a wedge that exists in every regime; the forward regimes have no such factor and leave a
  larger one in HYBRID's case.
- Record the driver: `cp_gap`, the sovereign premium, via the `alpha_s_rlong` leg.
- Record R1 as the candidate, with its sign argument and its 2026-08-08 precedent.
- Record §5 as a named property of the production regime.

## 7. R1 IMPLEMENTED AND MEASURED — closes the production wedge, FAILS THREE GATES

**Implemented as `i_10y_eh(-1) - cp_gap(-1)` in BOTH branches** (`au_pac.mod` `[name='s_gap']`).
Surgical: removes exactly the diagnosed object and nothing else, so `eps_10y` stays in the leg
(algebraically the leg now reads `pv_i + tp + eps_10y`). Applied to both branches because the defect
is not branch-specific — leaving the forward branch reading the premium would **mint** the branch
asymmetry M7 existed to remove. SS-neutral: `cp_gap_ss = 0`, so `i_10y_eh_ss = i_ss + tp_ss` still
holds and the `-i_ss-tp_ss` constant is untouched (static residual 1.776e-15, unchanged).

### 7.1 The target: closed, and STRUCTURALLY so

| regime | wedge before | wedge after |
|---|---|---|
| REGIME=0 (production) | +0.0854% | **−0.0000%** |
| HYBRID | −0.0925% | −0.1042% |
| full-MCE | −0.0462% | −0.0722% |

In REGIME=0 the closure is not a cancellation — **every leg individually terminates at zero**
(identity residual 1.2e-16). `check_bk_var`'s reversion leg now passes **on its own merits**
(`rev=1`), so `NM_REV_EXEMPT_S` and `NM_SGAP_END_PIN` become unnecessary.

My predicted −0.026% residual was **wrong**, and instructively: I expected the FEER leg to keep
holding its −0.0263%, but with `cp_gap` gone the FEER gap `nfa_gdp − nfa_bar` **also** converges to
zero. The permanent RER wedge was what drove the permanent NIIP divergence in the first place; the
feedback loop is removed, not merely offset. This is why the partial prediction was flagged as
untrustworthy — GE feedback, exactly as warned.

### 7.2 The forward regimes get worse, and that is an UNMASKING one level deeper

`alpha_s_rlong` leg terminal: HYBRID −0.0530% → **−0.0704%**, full-MCE −0.0100% → **−0.0463%**.
Cause: in the forward regimes `pv_i` **does** see the permanent policy rate (+0.0363 / +0.0242) and
the negative `cp_gap` (−0.0098 / −0.0192) was **partially cancelling it**. Removing the wrong-signed
term removes an accidental offset.

So the forward-regime wedge is a **different seam**, and R1 correctly does not address it:

```
permanent ToT boom
  -> permanent real gap        u_gap -0.068pp, yhat_au -0.025%   [ACCEPTED, ratcheted NM_END_PIN]
  -> Taylor rule capitalises   i_au +0.0439 %/q  (= beta_u x u_gap, exact)
  -> FORWARD: pv_i sees it     -> permanent long rate -> permanent RER gap
     REGIME=0: pv_i is BLIND (1.-36) -> the only permanent component WAS cp_gap
```

R1 closes REGIME=0 completely because, once `cp_gap` is out, **nothing** permanent is left in that
branch's long rate. The forward regimes still carry the permanent-policy-rate seam, which was being
masked. **Not a gated quantity** — only `check_bk_var` carries the `nonmon` leg — so this is
diagnostic, not a failure.

### 7.3 ⚠⚠ THREE GATES FAIL — `fxphase`, in all three regimes

| regime | phase ratio | pin | verdict |
|---|---|---|---|
| REGIME=0 | **0.929477** | 0.449341 | FAIL |
| HYBRID | **0.796661** | 0.612466 | FAIL |
| full-MCE | **0.214134** | 0.137399 | FAIL |

The REGIME=0 depreciation hump grew +0.2825% → **+0.5743%**, returning the ratio to near its
pre-FIX-A 0.9993. **R1 substantially undoes FIX-A's headline achievement**, which was exactly that
0.9993 → 0.4493 move. Also failing: `NM_REV_PIN` 0.1864 vs 0.1376 (the absolute tail `NM_END_PIN`
0.0337 still passes, tol 0.006 — barely); HYBRID jumper root drift −4.54e-05 vs tol 1e-05
(determinacy HOLDS, `bk=1`; the pin moved). Unaffected: `fx_ok` sign correct in all three, nominal
block in band, `max|eig|` unchanged in REGIME=0 and full-MCE.

**Nothing has been re-pinned.** Per the gate's own instruction and project rule, tolerances are never
widened to fit a change.

**The argument that the hump growth is an unmasking** — and it is an ARGUMENT, not a measurement:
under a tightening, output falls → the fiscal position worsens → `cp_gap` rises → `i_10y_eh` rises →
the old leg produced *extra appreciation*, damping the late hump. But a tightening that raises the
country risk premium should **depreciate**. So the stabiliser that held the hump down was the same
wrong-signed channel R1 removes — the identical pattern to the over-strong FEER leg suppressing 60%
of this very wedge before FIX-A, and to `uc_h_gap` and `b_s_gap` before that. This does not by itself
authorise re-pinning three gates against a published RDP number.

### 7.4 ⚠ The harness bug this run caught, and why the guard earned its place

The first post-R1 measurement produced a **void** leg table: `m7_sgap_wedge.m` hardcodes the `s_gap`
transcription, and R1 changed the `.mod` without it. The identity residual went **1.2e-16 →
2.4e-04** and said so. Both harnesses are now fixed and re-run (residuals 1.2e-16 / 4.5e-15 /
2.4e-15). **Read the residual before reading the attribution** — the numbers looked entirely
plausible while being wrong.

## 8. Not done, and deliberately

Step D (leg-zeroing counterfactuals) was **not run**. Its purpose was to separate accounting from
causal attribution across three candidate legs; with two of the three measured at exactly zero and
the third traced to a single named driver, zeroing them would confirm arithmetic that already closes
to 1e-17. If R1 is authorised, the measurement that matters is R1 itself plus the full §3 battery —
not a counterfactual on legs that contribute nothing.
