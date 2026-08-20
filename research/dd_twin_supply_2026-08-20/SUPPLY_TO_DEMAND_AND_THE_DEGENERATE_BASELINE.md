# dd-twin §1.-77 — the SUPPLY→DEMAND channel, a half-port that destabilised, and the degenerate baseline

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 2f4f07ad | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

Continues §1.-76 under the principal's "keep implementing". §1.-76 closed by naming the
supply→demand channel as **the debt that makes the twin answer supply shocks wrongly**, sized at
5.324e-03 by `tot_parking` T6 and isolated by `eps_ustar` missing on all seven certified legs.
This pass builds it. Production untouched; `au_pac.mod` and `dynare/aux/` read only.

---

## 1. What was wrong, in one sentence

Every one of the twin's investment and employment targets scaled on **observed output**, where
production scales on **supply-side objects** — so a supply-side shift had nowhere to go except
into the output gap, and the gap-loaded targets then read it as *contraction*.

| block | production's live driver | twin, before | twin, after |
|---|---|---|---|
| mining investment | `+ ln_Leff_cyc`, coefficient exactly 1 (`:2389`) | absent — the §1.-72 **named debt** | `+ au_ibm_leff*AU_ELS_L`, imposed 1 |
| dwelling investment | `ln_Leff_cyc(-1)*a_ih_y`, `a_ih_y = 1−rho_ih_aux` (`:2192`) | `log(AU_YER(-1))` | `AU_ELS_L(-1)`, unit elasticity |
| business investment | `ln_QN_nm_cyc(-1)` (`:2147`) — see §3 | `log(AU_YER(-1))` | `AU_ELS_L(-1)`, unit elasticity |
| employment | `ln_N = ln_N_star + ln_n_level` (`:2607`) | `au_emp_scale*log(AU_YER(-1))`, estimated 0.6661 | `au_emp_scale*AU_NSTAR_L(-1)`, **still estimated** |

Three of the four elasticities are **imposed at 1** because production imposes them. The fourth
is the interesting one.

## 2. The employment elasticity: left free, and it came out at 1

§1.-73 shipped `au_emp_scale` as **the only estimated target elasticity in the twin**, at
**0.6661** on observed GDP, and disclosed why: *"the twin has no productivity trend to impose
unit homogeneity against — imposing 1 would make employment grow at GDP's rate"*. That reason
died with §1.-76's supply block.

It was left **free** rather than imposed, and against trend employment it estimates

> **au_emp_scale = 0.9969**  against a theory value of 1.

Production imposes that unit elasticity *by construction* — its trend employment is an
identity, not a regression — and the twin's data does not reject it. **0.6661 on observed GDP
and 0.9969 on trend employment is the same data saying the second object is the right one.**
Imposing would have destroyed the evidence; "never impose a stylised fact against a significant
estimate" cuts both ways.

## 3. ⚠⚠ A production comment contradicts its own equation — a READING, not a change

`au_pac.mod:2489`, on `ln_Leff_cyc`:

> *"Excludes the capital term (alpha\*k\*) that makes ln_QN_nm_cyc capital-inclusive. **ib_hat
> keys off THIS (exogenous) instead of potential**, so capital can't chase its own output
> contribution → the deepening loop is broken (k\*→0)."*

The equation at `:2147`:

```
ib_hat = rho_ib_aux*ib_hat(-1) + (1-rho_ib_aux)*(ln_QN_nm_cyc(-1) - sigma_nm*rKB_hat(-1)) + eps_var_ib
```

`ln_QN_nm_cyc` **is** capital-inclusive (`dln_y_star_nm` carries `alpha_nm*dln_k_nm`, `:2425`)
and the loop closes through `dln_k_nm ← dln_k ← dln_ib`. `ib_hat` is the live `pac_ib_nm`
target in both regimes (`:2224`, `:2226`). The FR-BDF anti-deepening fix **was** applied to
`ih_hat` (`:2192`) and `ib_m_hat` (`:2389`) — but not to `ib_hat`, while the comment says it was.

Consequence, arithmetic: long-run desired capital solves `k = leff − sigma_nm·rKB/(1−alpha_nm)`,
so the **user-cost elasticity is 0.8255 rather than `sigma_nm` = 0.5366 — a 53.8 % amplification**.
The labour-supply elasticity is 1 either way, so the BGP is unaffected.

**Flagged for the principal. Nothing in `dynare/` was touched.** Check E only tests
"feeds nothing live" / "reporting-only" claims, so this class of comment is unguarded.

## 4. ⚠⚠⚠ The half-port: porting a driver without its stock–flow closure destabilises

The compiled form was tried in the twin first, because the repo's doctrine is that the compiled
model is authoritative and prose never is. **It destabilised the baseline, measured:**

| | launch | Q128 | Q240 | Q400 | Q520 |
|---|---|---|---|---|---|
| IB/Y | 0.147 | >2× launch | 0.610 | 2.63 | **12.98** |
| M/Y | 0.238 | | 0.713 | 2.73 | **13.16** |

The driver is not the problem — **the missing restriction is.** Production ties the investment
FLOW to the capital STOCK through the BGP loading
`dln_k = (1−δ−g)dln_k(-1) + (δ+g)(dln_ib − g_ib)` (`:2364`), so its deepening loop has a fixed
point. The twin drives a flow toward a LEVEL target with **no I/K restriction anywhere**, so the
same driver compounds instead of converging.

So the twin uses the exogenous labour trend — the form production's own comment describes, and
the one it did apply to the other two investment blocks. **An I/K stock–flow closure is a named
debt**, and it is what the twin would need before it could adopt `ln_QN_nm_cyc`.

## 5. ⚠⚠⚠ The bigger finding: the long-horizon baseline is degenerate, and the walls were read off it

§1.-72 found the mining share of GDP at Q240 was 0.309 against 0.028 at launch and issued the
rule *"read long-horizon SHARES at the launch point, never the terminal one"*. **That rule was
applied to the reporting. The walls are all read at the terminal quarter.**

Measured now:

* the twin's demand shares leave a `[0.5×, 2×]` band of their launch values from **Q137**;
* the backward Newton itself **fails around Q558**;
* `tot_parking`'s horizon had just been moved 240 → 346 by a legitimate-looking fix (the mining
  EC fell 0.0444 → 0.0347 when the new driver landed) — straight into the degenerate region.

**T6's "failure" was an artefact of this and nothing else.** It read 1.09e-02 against a 5e-03
wall at Q346; bounded to Q137 it reads **2.657e-03** and passes. The residual *diverged* with
horizon (+2.3e-3 → −1.1e-2 → −3.2e-2 → −6.0e-2 → −7.1e-2 at Q250/346/420/500/540), which is
what identified it. **That is the §1.-76 guard lesson a second time: a wall can fail for a
reason that has nothing to do with what it tests.**

`tot_parking` now derives its horizon as `min(T_ec, T_valid)` with `T_valid` **measured from the
baseline inside the script**, and a wall whose criterion is a *limit* of the slow mining error
correction goes **UNAVAILABLE rather than false** when the baseline cannot reach it. Which walls
those are is a stated criterion, printed in the report, not a choice of convenience:

| wall | treatment | why |
|---|---|---|
| T1 permanence | evaluated | exact at any horizon (an I(1) level shift) |
| T2 parking, T3 long-run elasticity | **UNAVAILABLE when capped** | both are limits of the mining EC (needs Q346; baseline good to Q137) |
| T4 consumption homogeneity, T6 wage/price | evaluated | own ECs are fast (0.134, and a real-wage root of 1−(0.066+0.049)) and converged well inside Q137 |
| T5a, T5b | evaluated | impact tests |

## 6. The demand accelerator: it belongs in the HOST, and moving the driver removed it

Moving business investment's target driver to a trend removed the channel §1.-72 had recorded
approvingly (*"the twin's response DOES come through the ACCELERATOR"*), and its monetary
response collapsed **−0.0176 % → −0.0010 %**. Production does not have that problem, because its
accelerator is a **short-run host leg**, not target content:

```
dln_ib = b0_ib*(ib_hat(-1) - ln_ib_level(-1)) + b1_ib*d(-1) + b2_ib*d(-2)
         + pac_expectation(pac_ib_nm) + b3_ib*yhat_au + eps_ib
```

The twin's host now carries `au_binv_ygap*AU_Y_GAP(-1)`, **estimated at 0.4606** (production
CALIBRATES `b3_ib` = 0.69 — a comparator). Business investment's monetary response is
**−0.1068 % @Q20**, six times its §1.-76 value. This is the §1.-76 rule — *trend in the target,
actual in the short-run leg* — applied to a third block.

⚠ **One deviation from production, measured and disclosed:** the gap is read at a **lag** where
production reads `yhat_au` contemporaneously. Contemporaneous was tried and the forward parity
simulation would not solve — the §1.-73 masked-Newton signature (`Undefined function
'dynamic_backward_model_for_simulation'`). A LEVEL gap in that host makes
`diff(log(AU_IB_NM))` depend on `log(AU_YER)` while the demand identity makes `AU_YER` depend on
`AU_IB_NM`, and the twin has neither production's Taylor-rule damping nor its import-content
weighting to soften the loop. The lag costs one quarter of accelerator timing and buys a model
that solves.

## 7. Results

**`eps_ustar` — the shock this pass was aimed at.** GDP **+0.2101 %** against a certified
**+0.6119 %** — *sign flipped*, ratio 0.34, from **−0.5314 %** at §1.-76. Dwelling investment and
the unemployment gap also match. Consumption and imports still miss: a NAIRU cut lowers trend
productivity (`N*` rises more than `Y*`), so the wage norm falls and the real-income gain arrives
only through the slow employment EC, where production offsets it with income channels the twin
has not got.

**The battery is now reported in three counts so nothing is conflated** — 34 of 45 comparable
legs match on sign, 11 wrong-signed, **4 ABSENT** (the twin cannot move that variable under that
shock at all, which is a missing channel and is named, not scored as a wrong answer).

Two evidence fixes worth recording:

* **the unemployment leg was object-mismatched.** Production's `unemployment_rate_pp` is
  `u_meas_rep = 100*(−ln_n_level + lfp_gap)`, a deviation that does *not* contain the NAIRU;
  the twin's `AU_U` does. For nine of the ten shocks the NAIRU does not move and the mismatch is
  invisible — under `eps_ustar` it is the whole leg. Matched to `unemployment_gap_pp` ↔
  `AU_U_GAP`, and on `eps_i` the twin's peak now lands at **Q11 against a certified Q11**.
* ⚠ some certified legs are near zero (`eps_ustar`'s CPI is +0.001065 %/q). A sign comparison
  against a near-zero response carries little information; the magnitudes are printed beside
  every verdict so the reader can see which those are.

**Monetary parity, sign still passes on all eight legs.** Consumption −0.0754 % @Q7 (reverts),
business investment −0.1068 % @Q20, dwelling −0.0609 % @Q6, prices **−0.0029 %/q @Q22 sign ✓**,
term structure +0.0741 pp ann., FX −0.0164 % @Q7. ⚠ Dwelling's exact phase match (Q7) is **lost**
— it now peaks Q6. Said plainly, as §1.-74 and §1.-76 said the earlier phase regressions.

## 8. Open

* **an I/K stock–flow closure** — without it the twin cannot adopt production's compiled
  investment target, and §4 measures what happens if it tries.
* **the degenerate baseline** — Q137 is a short long-run. Its proximate cause is that each block
  drifts at its own estimated rate against a fixed `AU_REST_DEM`; the import elasticity on
  absorption (1.73, estimated) is the largest single contributor. Imposing 1 would fix it and
  would violate "never impose a stylised fact against a significant estimate", so it is the
  principal's call, not mine.
* everything §1.-76 left open: a structural NAIRU, the PF half of §6, and the STATE question.
