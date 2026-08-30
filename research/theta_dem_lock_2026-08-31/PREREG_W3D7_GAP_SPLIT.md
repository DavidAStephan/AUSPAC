# PRE-REGISTRATION — W3d7, which HALF of `AU_YHAT_NM_DEM` carries the growing deviation

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a99d84f0 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-31 -->

## §1 WHY
§1's chain ends at `AU_YHAT_NM_DEM` (W3d6, Q190/Q50 = **1.277**) and §2A says *"make it
stationary"*. §1.-220 rules the fix is ALIGNMENT and never `au_theta_dem`. But the gap is a
**difference of two independently-built objects**

```
AU_YHAT_NM_DEM = const + AU_Q_NM_DEM_L - au_w_qn_nm*AU_QN_NM_L
                 - au_kappa_mqc*AU_QNM_ABS + au_w_qn_nm*AU_EPS_Q
```

and **nothing measured says which one moves.** ⛔ **The history answer does NOT transfer.**
§1.-220 measured the SAMPLE drift at −7.85 pp and exonerated the potential side (0.7549 %/q
against `au_g_qnm` 0.75) — but **every `g_j` and `g_qnm` CONSTANT cancels in a deviation
experiment**, so that verdict has no force here. This measures the deviation split directly.

⭑ This is a **REPORTED diagnostic in a gate script**. No model file changes, no rebuild, no
battery — the same class as the W3d2–W3d6 additions.

## §2 PREDICTIONS — falsifiable, written BEFORE the run
- **P1 (identity control)** `max |dev(AU_YHAT_NM_DEM) − Σ terms| < 1e-9`. If it fails I have
  misread the equation and I fix the diagnostic before reading any verdict.
- **P2** The `au_kappa_mqc*AU_QNM_ABS` term contributes **exactly 0** — a live re-verification of
  the §1.-220 lock inside the forward solve.
- **P3 ⚠ A GENUINE COIN-FLIP, NOT A RESTATEMENT.** The growing term is **`AU_Q_NM_DEM_L`** (the
  demand accumulator), not `−au_w_qn_nm*AU_QN_NM_L`. *Reason to expect it:* §1 exonerated
  `AU_NSTAR_L` at exactly 0.000e+00. *Reason it may FAIL:* `AU_QN_NM_L` is a CES in `AU_ELS_L`
  **and `log(AU_KB_NM)`**, and capital DOES respond to a permanent shock where `AU_NSTAR_L` does
  not. **`AU_NSTAR_L`'s neutrality is NOT evidence for `AU_QN_NM_L`'s** — different objects,
  different inputs. If P3 fails the §2A target moves to the supply block and that is the more
  valuable outcome.
- **P4 (flow test)** A LEVEL deviation can only grow while its FLOW deviation is non-zero. At
  least one of `d(dev(AU_Q_NM_DEM_L))`, `au_w_qn_nm*d(dev(AU_QN_NM_L))` is non-negligible at Q190.
  ⛔ **If BOTH flows are ~0 at Q190 while the level deviation grows, I have misunderstood the
  object and I STOP rather than interpret.**

## §3 CONTROL SHOWN TO FAIL
The identity control is designed to PASS, so it is not the control §4 requires. **NEGATIVE
CONTROL:** recompute the same identity with `au_w_qn_nm` forced to **1.0**. Its residual must be
**orders of magnitude larger** than P1's. If a deliberately wrong weight leaves the residual
unchanged, the identity test has NO POWER and neither does P1 — the diagnostic does not ship.

## §4 KILL CLAUSES
- **K1** P1 fails ⇒ fix the diagnostic, re-run, read nothing until it passes.
- **K2** The negative control does not fire ⇒ the diagnostic does not ship.
- **K3** P4's stopping rule above — both flows dead ⇒ STOP and report, do not interpret.

## §5 TRAPS IN SCOPE
- **Trap 20** — `pf_gates_twin.m` IS A SCRIPT: the diagnostic must be an **inline loop**, never a
  local function (a local function has its own workspace and cannot see `frep`). And MATLAB
  doubles apostrophes inside single-quoted strings ⇒ the patch is applied by Python with an exact
  `count(anchor) == 1` assert, and the `frep` strings avoid apostrophes entirely.
- **Trap 18** — judge by the report, and check its **mtime** beats the run start.
- **Trap 21** — `pf_solve_fp` seeds the terminal PE from a prior solve and converges to a
  tolerance, so a near-unit-root ratio moves between runs at identical configuration. **Read the
  SPLIT (which term dominates), not the third decimal of any single ratio.**

---

# RESULT — 2026-08-31, scored against §2/§3 as written

## W3d7 — the gap split. Every prediction held.

| | prediction | outcome |
|---|---|---|
| **P1** identity `< 1e-9` | ✅ **9.244e-16** |
| **P2** `au_kappa_mqc` term exactly 0 | ✅ `−0.000e+00`; and `au_theta_dem = 0.0 (LOCKED)` re-verified **inside the forward solve** |
| **P3** DEMAND is the growing term, not POTENTIAL | ✅ **HELD** |
| **P4** a flow still live at Q190 | ✅ 1.507e-06 / 4.725e-07 — K3 does not fire |
| **negative control** | ✅ **FIRES** — 6.853e-05 vs 9.244e-16, **11 orders of magnitude** |

```
term                             Q50        Q100       Q190       Q190/Q50
AU_Q_NM_DEM_L (DEMAND)           1.222e-03  1.330e-03  1.539e-03  1.259
- au_w_qn_nm*AU_QN_NM_L (POTL)  -6.583e-05 -2.440e-05 -6.190e-05  0.940
- au_kappa_mqc*AU_QNM_ABS       -0.000e+00 -0.000e+00 -0.000e+00  ---
+ au_w_qn_nm*AU_EPS_Q            0.000e+00  0.000e+00  0.000e+00  ---
= AU_YHAT_NM_DEM (the gap)       1.156e-03  1.305e-03  1.477e-03  1.277
```

⭐⭐ **THE POTENTIAL SIDE IS NOW EXONERATED BY TWO INDEPENDENT INSTRUMENTS.** History (§1.-220):
potential grows 0.7549 %/q against `au_g_qnm` 0.75, −0.37 pp of a −7.85 pp drift. Simulation
(here): the potential term is **4 % of the gap's magnitude** and its ratio is **0.940 — decaying**.
⭑ The independence is the point: the history measure is about mis-set CONSTANTS, and every
constant CANCELS in a deviation. Neither result implies the other.

## W3d8 — the leg decomposition. ⛔ K1 AND K2 BOTH FIRED FIRST.

**First run: identity residual 4.163e-05** against a flow of ~1e-06, and the negative control
(4.325e-05) was **indistinguishable from it**. Per K1/K2 the leg numbers were **NOT READ**.

⛔⛔ **THE DEFECT WAS A ONE-PERIOD DATE MISALIGNMENT, AND IT IS CHECK Y's OWN CLASS.**
`diff(dev(X))(k) = dev(k+1) − dev(k)`, so element `k` is period `k+1`. `dlv()` is already a
difference and lands on `k+1` by construction — but a LEVEL-type regressor (`AU_DLN_C`, the three
`*_USE`, the two absorption indices) had to be taken at `k+1` too, and I sliced it `1:T-1`, which
is period `k`. **A date misalignment inside a diagnostic — in a gate script Check Y does not
scan.** Fixed with `tr_ = @(v) v(2:T)`, plus a separate `lg_ = @(v) v(1:T-1)` for the
`AU_YHAT_NM_DEM(-1)` leg, which is ×0 today and is written correctly anyway.

**After the fix: identity 2.695e-15** (from 4.163e-05), **negative control 4.490e-05 — 10 orders
of magnitude.** Both clauses satisfied, and only then were the legs read.

```
leg                                  Q50        Q100       Q190       Q190/Q50
CONSUMPTION w_c*m_cnr*dln_c         -9.489e-06 -1.895e-06  8.425e-07 -0.089
  rent                              -4.517e-08 -1.708e-07 -6.604e-08  1.462
BUS INV                             -1.246e-06  2.193e-07 -3.579e-08  0.029
  mining capex                       1.511e-06  8.333e-09  6.311e-13  0.000
DWELLINGS                            1.083e-09  8.793e-09  3.474e-08 32.076
GOVT CONS                            1.238e-06  6.156e-07  1.496e-07  0.121
GOVT INV                             5.441e-07  2.523e-07  5.325e-08  0.098
EXPORTS                              4.553e-05  1.585e-05  1.981e-06  0.044
  res exp                           -3.014e-05 -9.902e-06 -1.217e-06  0.040
  ag exp                            -0.000e+00 -0.000e+00 -0.000e+00  ---
IMPORTS                             -1.037e-05 -1.509e-06 -2.345e-07  0.023
theta_dem leg (LOCKED at 0)         -0.000e+00 -0.000e+00 -0.000e+00  ---
= d(AU_Q_NM_DEM_L) (the flow)       -2.478e-06  3.475e-06  1.507e-06 -0.608
```

⭐⭐⭐ **AND THE ANSWER REFUTES THE QUESTION I ASKED. THERE IS NO LEG THAT "NEVER STOPS".**
Every leg with real magnitude is **DECAYING** — exports 0.044, res exp 0.040, imports 0.023,
consumption −0.089, bus inv 0.029, mining capex 0.000. The two legs with ratio ≥ 1 (dwellings
32.076, rent 1.462) are **three to four orders of magnitude too small to matter** (3.47e-08,
−6.60e-08 against a 1.507e-06 flow). ⛔ **A RATIO IS NOT A CONTRIBUTION — dwellings has the
largest ratio in the table and is 2 % of the flow.**

⚠ **The history culprit is NOT the simulation culprit, exactly as §1 of this pre-registration
warned.** IMPORTS dominates the HISTORY drift at −17.28 pp (§1.-220) and here it is **0.023 —
among the fastest-dying legs**. The two measure different things and this is the evidence.

## ⭐⭐⭐ THE REFRAMING — §1's "the deviation GROWS" is TRUE BUT CONVERGENT

From the measured flows: flow(Q190)/flow(Q100) = 0.434 over 90 quarters ⇒ **decay 0.99076/q,
half-life 74.7 q**. Remaining integral 1.616e-04 ⇒ **the gap PARKS at ≈ 1.70e-03**, it does
**not** diverge. `[inferred]` — a geometric extrapolation BEYOND the T = 200 horizon, and the
horizon is why it cannot be `[stated]`.

⇒ **THE DEFECT IS NOT A GROWTH RATE. IT IS THAT A GAP PARKS AT A NON-ZERO LEVEL.**
A permanent shock raises the demand aggregate by **1.539e-03** and the potential term by
**6.190e-05** — **potential absorbs 4 % of the permanent demand increase and should absorb
essentially all of it in the long run.** A gap that parks non-zero is a *permanent* forcing on the
employment host, which is precisely W3d6's exact standoff. **That is the alignment defect, and it
is now stated in absorbable terms rather than as "not nominally neutral".**

## ➡ THE NEXT QUESTION, NAMED AND NOT ANSWERED HERE
**Why does non-mining potential absorb only 4 %?** `AU_QN_NM_L` is a CES in `AU_ELS_L` and
`log(AU_KB_NM)`. A permanent demand increase should accumulate capital and raise potential to meet
it. **Measure `dev(AU_KB_NM)` and `dev(AU_ELS_L)` against `dev(AU_Q_NM_DEM_L)`** — if capital is
not accumulating, the defect is in the capital-accumulation chain and not in the demand block at
all. ⚠ Do not assume it: `AU_NSTAR_L` was exactly neutral and `AU_QN_NM_L` is a different object,
which is the trap this session already walked past once.

## Notes
- ⚠ **MATLAB segfaults at TEARDOWN on every one of these runs** (exit 137, "Segmentation
  violation", timestamped ~3 s AFTER the report is written). The report is COMPLETE each time —
  full W3e table, NC1–3 all firing, final token present — and the `try/catch` never fired
  (`ABORTED` count 0). Pre-existing or not, it is NOT this diagnostic: the run before W3d7 was
  **bit-identical** apart from the run stamp. **Flagged, not diagnosed.**
- ⭐ **Reproducibility, measured:** the W3d7 run reproduced every pre-existing number in the report
  **bit-identically** (`git diff` = 1 deletion, the run stamp). So trap 21's run-to-run wobble did
  not fire here, and the diagnostic is purely additive.
- ⛔ No model file edited, no rebuild, no ratchet re-pinned. `gates/pf_gates_twin.m` is a gate
  script; the added blocks are REPORTED, never walled.

---

# W3d9 — WHY potential absorbs only 4 %. ⭐⭐⭐ THE ANSWER IS A SPECIFICATION, NOT A COEFFICIENT.

Controls: CES reconstruction **2.665e-15**; negative control (`au_ces_alpha` forced to 0.5)
**4.987e-05** — ten orders of magnitude. Counterfactual attribution (one input permanent, the rest
at control; the CES is nonlinear so the interaction is reported, not assumed away):

```
channel                          Q50        Q100       Q190       Q190/Q50
LABOUR only (AU_ELS_L)           0.000e+00  0.000e+00  0.000e+00  ---
CAPITAL only (log AU_KB_NM)      1.129e-04  4.186e-05  1.062e-04  0.940
WORLD CAP only (AU_WDR_*)        0.000e+00  0.000e+00  0.000e+00  ---
  INTERACTION (nonlinear)        0.000e+00  0.000e+00  0.000e+00  ---
= AU_QN_NM_L reconstructed       1.129e-04  4.186e-05  1.062e-04  0.940
= AU_QN_NM_L from the solve      1.129e-04  4.186e-05  1.062e-04  0.940
```

**CAPITAL IS THE ONLY LIVE CHANNEL.** Labour and world capacity are **exactly zero**.

## ⛔⛔ MY FIRST READING OF THIS WAS WRONG AND I CAUGHT IT BEFORE PUBLISHING

I put `dev(log AU_IB)` beside `dev(log AU_KB_NM)` — 1.064e-02 against 2.120e-04 — and drafted a
**"50× broken accumulation chain"**. ⛔ **`AU_KB_NM` accumulates from `AU_IB_NM`, not `AU_IB`**
(`supply.mod:464`), and `AU_IB` carries MINING capex, which is exactly what a commodity shock
moves most. Measured:

| object | dev @Q190 |
|---|---|
| `AU_IB_M` mining | **9.482e-02** |
| `AU_IB` total | 1.064e-02 |
| **`AU_IB_NM`** ← the object that accumulates | **2.973e-04** |
| `AU_KB_NM` capital | 2.120e-04 |

**Pass-through capital/investment = 0.713, not 0.02.** The accumulation chain is FINE. The 50× was
**composition**, and the claim would have been false. ⭑ The lesson is the register's own: **name
the object the equation actually reads, then measure it** — the same class as §1.-220's
`pprod`-vs-`pval`.

## ⭐⭐⭐ THE REAL BREAK IS ONE LINK EARLIER, AND IT IS STRUCTURAL

The chain, measured end to end:

```
demand parks       +1.539e-03  (VA units)
  -> AU_IB_NM      +2.973e-04
  -> AU_KB_NM      +2.120e-04   (pass-through 0.713 — this link WORKS)
  -> AU_QN_NM_L    +1.062e-04   => x w_qn_nm = 6.190e-05 = 4.0 % of the demand rise
```

**The break is `demand -> AU_IB_NM`.** And the reason is in the equations, not in any coefficient:

1. **The demand accelerator is in DIFFERENCES.** `consumption_joint_pf.mod:1902` —
   `au_binv_ygap*diff(AU_YHAT_NM_DEM(-1))`. Production is the same shape:
   `au_pac.mod:2231` — `b3_ib*((yhat_nm_dem(-1) - yhat_nm_dem(-2))/w_qn_nm)`. `[stated]`
   ⇒ **A gap that PARKS at a constant has zero difference and calls forth EXACTLY ZERO
   investment.** The parked gap is self-sustaining.
2. **The long-run capital anchor contains NO demand term.** `consumption_joint_pf.mod:1914` —
   `AU_Q_GAP = AU_ELS_L - AU_RKB_GAP*au_theta_kq/au_uc_k_ss - log(AU_KB_NM) - au_q_gap_launch`:
   **labour, minus user cost, minus capital.** Production is the same:
   `au_pac.mod:2231` — `lambda_kacc*((ln_N_eff(-1) + ln_lambdaN(-1)) - theta_kq*rKB_hat(-1) -
   ln_K_nm(-1))`. `[stated]` And `dev(AU_ELS_L)` here is **exactly 0.000e+00**.

⇒ **NON-MINING POTENTIAL IS ANCHORED ON LABOUR AND USER COST. DEMAND REACHES INVESTMENT ONLY
THROUGH A DIFFERENCED ACCELERATOR. SO A PERMANENTLY HIGHER DEMAND GAP CANNOT RAISE POTENTIAL —
BY CONSTRUCTION.** That is the third branch of W3d9's own interpretation note, and it is a
**SPECIFICATION verdict, not a coefficient one.**

## ⚠⚠ WHAT IS *NOT* SETTLED — AND IT IS THE DECISION, SO IT IS THE PRINCIPAL'S

**The twin is FAITHFUL here.** Both the differenced accelerator and the labour-anchored q-gap are
production's own, cited above. So the open question is:

> **Does production's `yhat_nm_dem` also park after a permanent shock, and is production simply
> never asked the question because nothing in its battery runs a 190-quarter permanent-shock
> deterministic solve?**

`[unverified]` — and I did not try to settle it by inference. ⛔ **I cannot run production**
(`dynare/` is READ-ONLY and an earlier session already recorded that instrument as impossible),
so this needs either a principal ruling or a READ-ONLY production experiment the principal
authorises.

⚠ **It matters because the two possible fixes are very different:**
- If production parks too, this is a **shared specification gap** and fixing the twin is a
  deliberate deviation — exactly the licence the session prompt grants (*"we can deviate if we
  find errors/discrepancies in the production code"*), but it is a large call.
- If production does NOT park, something else in the twin differs and that difference is the
  defect — a porting question, not a design one.

⛔ **AND NOTE WHAT IS ALREADY RULED OUT:** the obvious lever for "make the parked gap close" is
`au_theta_dem`, and §1.-220 rules it out and Check A locks it. The parked gap is precisely the
symptom `theta_dem` was invented to hide. **This finding is why that ruling matters.**

## ➡ THE NEXT STEP, NAMED
Not another diagnostic — the measurement is complete and the chain is closed end to end. The next
step is **the ruling above**. If the principal wants it narrowed first, the cheapest real evidence
is whether production's `yhat_nm_dem` is COINTEGRATED with `w_qn_nm*ln_QN_nm` by construction or
only by the `g_qnm` trend alignment (§1.-220) — the first would close it, the second would not.
