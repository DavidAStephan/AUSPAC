# PROBE P56A — isolating the K3 kill of P56 (pQ alone) on the equivalence battery

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1 (P56 as shipped): 06b9c822c00f8069ba3367499f0c4c3b12b7ac6f | repo-head: d1e7a1f3 | written: 2026-08-24, AFTER the P56 kill and BEFORE any rung ran -->

**PRE-REGISTERED.** `DECISION_RULE_P56.md` §3a pre-registered a ladder for a PF (K1/K2) kill only.
The kill was **K3(i)** — four DEFECTs not on the pin — on a wall the rule's ladder did not cover, so
this probe is written now, before any rung, in the driver §2 step 5 spirit: *a kill you only report is
worth a fraction of a kill you isolate*.

## §0 THE KILL, as measured (`p56_killed/equivalence_report.txt`)

```
EQUIVALENCE (DIAGNOSTIC): INSIDE 5; NEAR 8; ATTRIBUTED-LEDGER 0; ATTRIBUTED-UNPORTED 89
[mining 1, ib_nm 9, employment 15, housing 4, pQ 3, wages 4, exports 12, imports 10,
fiscal 10, policy 13, financial 8]; NULL 18; DEFECT 17
```

Against the pin: **4 NEW DEFECTs** — `eps_s/consumption_pct` (cert −0.295 @Q6, twin +3.117 @Q45;
was −3.989 @Q23 unported:wages), `eps_pibar_au/cpi_inflation_qtr_pp` (cert +0.127 @Q9, twin **−0.108
@Q2**; was +0.0218 @Q47 unported:pQ), `eps_wdr/consumption_pct` (cert +0.202 Q200 level, twin −0.063
@Q17), `eps_wdr/dwelling_investment_pct` (cert −0.017 @Q53, twin +0.145 @Q8); **1 pinned DEFECT
retired** — `eps_ustar/imports_pct`; `exports` **11 → 12** (the `eps_c/exports_pct` leg moved from
NEAR-class into the unported count); `consumption-remainder` **2 → 0**, `pQ` 4 → 3, `wages` 5 → 4,
`housing` 5 → 4. Every other wall in the chain and the PF battery was green (PF PHASE-2 2.766e-11).

## §1 THE HYPOTHESIS TO ISOLATE [inferred, not yet measured]

The landed host (`consumption_joint.mod:822`) carries production's netted cost leg
`+ 0.3488·Δlog(ULC) − 0.3488·AU_PIBAR/100`. In production the same term sits beside a wage equation
that indexes to `pibar_au` at `(1 − lambda_w)` = 0.5021, so a +1pp anchor step raises `dln_ulc` by
≈0.5pp and the netted regressor moves by ≈ −0.5pp, not −1pp — and the belief companion raises
`piQ_hat`. In the twin the wage block is **native and carries no `AU_PIBAR` term** (row 4, deferred by
R2), so the full −0.3488pp reaches `AU_PQ` on impact with nothing on the wage side to offset it. That
is the **§1.-77 half-port class across the pQ/wages boundary**: the netting is one half of an object
whose other half is the wage anchor — the very term R2 moved to row 4.

The `eps_s`/`eps_wdr` consumption and dwelling flips are NOT explained by that mechanism (neither shock
moves `AU_PIBAR` on impact) and are hypothesised to be the **EC speed** (0.0491 → 0.2577) changing the
real-income object `AU_HH_DIR = COE/PQ` on shocks whose price path is long-lived. Two mechanisms,
two rungs.

## §2 THE LADDER — `run_equivalence_battery` on an EDITED `dd_twin/model/consumption_joint.mod`

The battery reads ONLY the compiled joint (`equivalence_battery.m:19`), so the joint is the one source
to edit (the P54 trap runs the other way: `parameter-values.inc` would be a silent no-op here). The
joint is restored byte-for-byte (hash `06b9c822…`) after every rung; each rung's report is copied to
`p56_killed/equivalence_N*.txt`. One MATLAB job at a time, waited on with `pgrep -x MATLAB_maca64`
(⚠ the process is NOT named `MATLAB`; `pgrep -x MATLAB` exits a wait-loop immediately — found this
session).

| rung | edit to the P56 joint | isolates | prediction (scored after) |
|---|---|---|---|
| **N1** | delete `-AU_PIBAR*au_pq_ulc_sr/100` from eq :822 (coefficient 0.3488 stays, on raw ULC growth) | the **netting** | `eps_pibar_au/cpi` DEFECT **retires** (twin peak turns positive); the two `eps_pibar_au` policy legs move but stay pinned-DEFECT-or-not — not predicted; `eps_s`/`eps_wdr` legs **unchanged in verdict** |
| **N3** | `au_ecm_pac_pq = 0.04908830854854945` (native), everything else P56 | the **EC speed** | the `eps_s`/`eps_wdr` consumption + dwelling DEFECTs **retire**; `eps_pibar_au/cpi` stays DEFECT |
| **N2** | N1 + `au_pq_ulc_sr = -0.02279324834204242` (native) | the cost leg as a whole | as N1; separates coefficient from regressor |
| **N5** (AMENDMENT, written after N1 and N3 ran and BEFORE N2/N5/N4) | `au_pq_ygap_sr = 0` and `au_pq_uck_sr = 0` (the two NEW host legs off), everything else P56 | the new legs | `eps_wdr/dwelling_investment_pct` — which survived BOTH N1 and N3 — retires if it is the user-cost leg on `diff(AU_RKB_GAP)` or the (wrong-signed, production's own comment) `b2_pQ` gap leg; not predicted which |
| **N4** | none — P56 re-run | **control**: the probe must reproduce `DEFECT 17` / `UNPORTED 89` bit-for-bit | identical token |

⛔ **No rung is shippable.** N1 is a GN break (+0.2 %/q permanent inflation, P55 §1.3); N2/N3 are
half-ports. They are diagnostics, exactly as P54's A2 and P55's L-rungs were.

## §3 WHAT A RESULT MEANS FOR THE ORDER

- If N1 retires the `eps_pibar_au` DEFECT and N3 retires the FX/world ones, the kill decomposes into
  two named mechanisms and **R2's split is measured to be the cause of the first**: the netting cannot
  land without the wage anchor, i.e. pQ and wages are ONE object on the `pibar` dimension exactly as
  P54 found for policy and prices. That is a measurement for the principal's R2 veto question, not a
  re-order by itself.
- If N1 does NOT retire it, the netting story is wrong and the inflation sign flip is the speed.
- Nothing here licenses a sign, widens a wall, or moves a pin. The pin is UNTOUCHED by this probe.
