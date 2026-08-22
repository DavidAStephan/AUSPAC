# DECISION RULE P7 — PASS 7: is the blocker D3, the NOMINAL UNIT ROOT?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a43c62c0 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-109. Probe `dd_twin/probes/pf_fixedpoint_probe.m`, extended with a third leg.
**Report-only; `res_carry` default stays `'none'`.**

## What PASS 6 settled, and it refuted my own hypothesis

I predicted a **normalisation artefact** — that `pf_resid_twin`'s per-equation scale collapses where
the convention pushes gaps toward zero. **P-R4 is refuted, and not narrowly**: at the worst point the
scale falls **1.91×** while the residual itself rises **5.5 × 10⁴×**. The degradation is real
conditioning, not a division artefact. Clause 2 fired.

## But the table names the cause, and it was not in rule P6's clause list

| baseline | worst-relative equation | @Q | \|R\| | scale |
|---|---|---|---|---|
| `none` | `AU_HH_TARGET` | 400 | 5.329e-15 | 8.049 |
| **`hosts`/12** | **`AU_W_O`** | **400** | **2.934e-10** | 4.224 |

and the five worst rows under the convention are **`AU_W_O` @Q400, 399, 398, 397** and **`AU_PQ_O`
@Q400** — the **wage and price O-target equations, in the last four quarters of a 400-quarter
horizon.** The control's worst rows are scattered (`AU_HH_TARGET`, `AU_YER`, `AU_KH`) and sit at
1e-16.

Those two equations are the **wage–price loop**:

```
AU_W_O  = res_AU_W_O  + au_wage_tar_const  + au_w_hom*log(AU_PQ(-1)) + au_w_prod_tr*AU_PROD_TR(-1)
AU_PQ_O = res_AU_PQ_O + au_price_tar_const + au_pq_ulc*(log(AU_W(-1)) - AU_PROD_TR(-1))
```

and that loop carries a **disclosed, unpaid debt: D3, the nominal-level unit root** — *"wages are
homogeneous in prices and prices in wages… the REAL dimension is pinned, the nominal LEVEL is not"*
(`blocks/wages.mod`; the twin's `AU_PIBAR` anchor law is itself a random walk in levels).

**`res_AU_W` and `res_AU_PQ` are in the carried host set.** Carrying them **forever** injects a
permanent nominal drift into a system that has **nothing to pin the nominal level** — and over 400
quarters that accumulates without bound, which is exactly where the residuals blow up: at the end.

⚠ `[inferred]`, and that is why this pass exists rather than a write-up.

## The change and the leg

`twin_baseline` gains `res_carry = 'hosts_real'` — the PAC host residuals **excluding the nominal
pair** `res_AU_W` and `res_AU_PQ`. Default stays `'none'`, so it is inert. Third leg added to
`pf_fixedpoint_probe`, plus the WALL T7 statistic under the same baseline.

## Predictions — stated before the run

* **P-S1** under `'hosts_real'` the fixed-point `relres` returns **below 1e-12** (the control is
  6.621e-16; the full carry is 6.945e-11).
* **P-S2** WALL T7 still **passes** under `'hosts_real'` (`|mean Y_GAP| < 0.01`) — the nominal pair's
  terminal residuals are small (`res_AU_W` +4.0e-03, `res_AU_PQ` −4.0e-03) against mining's −5.0e-02,
  so dropping them should cost the level little.
* **P-S3** the worst-relative equation under `'hosts_real'` is **no longer** `AU_W_O` or `AU_PQ_O`.

## The rule

1. **P-S1 ∧ P-S2 ∧ P-S3** → **the blocker is D3, the nominal unit root**, and the convention can ship
   in a nominal-excluded form. ⚠ That is a **finding, not a licence**: `'hosts_real'` would be a
   third convention and it must face the full battery in its own pre-registered pass, with rule N's
   kill clauses. And it must be stated for what it is — **a workaround for an unpaid debt**, not a
   payment of it.
2. **P-S1 holds, P-S2 fails** → the nominal pair is load-bearing for the level, so excluding it
   trades the PF accuracy for the thing the convention was for. Report both numbers; no recommendation.
3. **P-S1 fails** → D3 is not the blocker, the inference above is wrong, and the conditioning has
   another cause. Record the refutation; the ship question goes to the principal with PASS 6's
   verdict unqualified.
4. Control fails to reproduce → VOID.

## Hard rules carried in

Production untouched. Default `'none'`. No battery re-run. Diagnose only.
