<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-05 -->

# PRODUCTION TICKET P1 — the Taylor principle fails in production's monetary rule

**Status: FILED, for the principal. This ticket edits nothing under `dynare/`.** It closes
ladder rows **4d** and **4a-B2**'s referral half by docs only (§8 **R5** stays OPEN — a ticket
files the question, it does not answer it).

## (1) THE CLAIM

`research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/SYNTHESIS_AND_WORKFLOW.md:161` (§4, table row **P1**),
quoted verbatim:

> **P1** | **The Taylor principle fails twice**: `omega_pibar = 0.30` de-anchoring +
> `alpha_i = 0.3001` + a Fisher-less `ibar` ⇒ long-run policy response to inflation **0.21**.
> Invisible in a backward stochastic solve; **fatal under perfect foresight** — the twin already
> had to zero `omega_pibar` in its forward variant. Also the cause of the cost-push policy
> response being 14–28× weaker than ECB's. | `:1172,1186,2291,2329,2335` | STANDS | **decide it
> in production; do not diverge permanently in the twin.** MARTIN *impose* an inflation
> response ≥ 1; AUSPAC estimates 0.30 (`STRONG_TAYLOR = 1` at 1.04 exists and is off). Coefficient
> policy: estimate, then impose only if the estimate cannot be defended.

## (2) THE VALUES, READ FROM THE COMPILED MODEL

```
$ python3 dynare/aux/model_facts.py alpha_i
alpha_i  parameter  #36   value 0.3001 (compiled)   au_pac.mod:1172  alpha_i = 0.3001;

$ python3 dynare/aux/model_facts.py alpha_i_live
alpha_i_live  parameter  #37   value 0.3001 (compiled)
  au_pac.mod:1174  alpha_i_live = 1.04;     // Taylor-principle live inflation response [superseded] (by the @#else default below, not by history -- see (2)'s next line)
  au_pac.mod:1176  alpha_i_live = alpha_i;  // default -> live rule bit-identical to production
  note  2 assignments; Dynare semantics = last one wins

$ python3 dynare/aux/model_facts.py lambda_i
lambda_i  parameter  #456   value 0.9576 (compiled)
  au_pac.mod:1120  lambda_i = 0.9576;  // live policy-rule rate persistence

$ python3 dynare/aux/model_facts.py omega_pibar
omega_pibar  parameter  #465   value 0.3 (compiled)
  au_pac.mod:1186  omega_pibar = 0.30;  // realized-inflation weight in the anchor's LR target (de-anchoring; small)

$ python3 dynare/aux/model_facts.py lambda_pibar
lambda_pibar  parameter  #464   value 0.93 (compiled)
  au_pac.mod:1185  lambda_pibar = 0.93;
```

`STRONG_TAYLOR = 1` exists at `au_pac.mod:1173-1176` and sets `alpha_i_live = 1.04` [superseded]
(by the default build, not by history); the default build (`STRONG_TAYLOR` unset) takes the
`@#else` branch, `alpha_i_live = alpha_i = 0.3001` —
bit-identical to the estimated rule. Under the default, the long-run policy response to
inflation net of the anchor's own de-anchoring loop (`lambda_pibar = 0.93`, `omega_pibar = 0.30`
feeding realised `AU_PIBAR` back into the rule's target) is the SYNTHESIS's **0.21**, below the
Taylor-principle threshold of 1 — a **model-state** fact, cited to `au_pac.mod:1120,1172-1176,
1185-1186` and confirmed live against the compiled object above.

## (3) THE TWIN'S EVIDENCE

**(a) The ported rule reproduces production bit-identically.** `dd_twin/blocks/policy.mod:50-66`
— PORTED, not estimated, at P54: `policy.m` reads `lambda_i`/`alpha_i_live`/`beta_u` from
`dynare/aux/model_object.json` and sets `au_taylor_rho = lambda_i` (0.9576), `au_taylor_pi_r =
(1-lambda_i)*alpha_i_live` (long-run alpha 0.3001), `au_taylor_u_r = -(1-lambda_i)*beta_u`;
`policy.mod:113-146` declares `au_lambda_pibar = 0.93`, `au_omega_pibar = 0.30`, `au_pi_ss =
0.625` as OLS start values only, overwritten by `set_param_value` before cherrypick — "what
ships is production's." The twin carries P1 forward unchanged; it is not the twin's to fix.

**(b) The PF exhibits under R9-P.** Register `§1.-314` (provisional ruling R9-P, memo
`research/model_build/dd_twin_port/ecb_ladder_2026-09-02/RULING_MEMOS_R3_R7_R9_R11_R12.md` §(R9)): the twin's PF variant
sustains CPI inflation **1.08 %/q** against `pi_ss` 0.625 on the shipped no-shock baseline
(backward regime 0.67 %/q, same baseline) — P1's "fatal under perfect foresight" clause
measured. R9-P rules PF exhibits may publish as DIFFERENCES against a disclosed baseline (the
drift cancels); LEVEL exhibits stay BLOCKED pending 4b-M4's level half / **4d** / `res_carry`.

**(c) The 4b-M5/M8/M9 probes — the anchor loop's share.** `§1.-292(6)-(7)`: zeroing `omega_pibar`
(the forward-only instrument) drops the price host's PF drift from 1.35 %/q to 1.211e-2 — the
`omega_pibar` anchor loop is **19.3 %** of the excess over `pi_ss`; 17 % survives on a fully
residual-free path (the PF transform's own). `§1.-303` (4b-M8): the dwelling target's drift
differential INHERITS this same excess through its price anchor; it creates none of its own.
`§1.-310` (4b-M4): GN is zero by absence under PF on every host, so it does not gate this
ticket; M4 hands R9 one unresolved LEVEL quantity (the price host's level moving ×30.8,
unsettled by Q400), named, not resolved.

**(d) The S9 R1 decision table's inflation-leg estimate.** Register `§1.-237` (row S9-R1, quoted
verbatim): *"`policy` = the one RE-ESTIMATE CANDIDATE, and only its INFLATION leg: the rule's
three speeds decompose for the first time — smoothing ρ 0.9641 vs 0.9576 (t 50.2, nothing to
decide), inflation α **1.216 vs 0.3001** (4.05×, reduced-form t **+3.03**, significant at 1 %),
slack β_u 0.318 vs 0.644 (t −1.02, INSIGNIFICANT ⇒ the coefficient policy keeps the ported
value)."* On Australian data, natively re-estimated in the twin's own structure, the inflation
response is **4.05× production's 0.3001 and statistically significant** — directly on point for
"estimate, then impose only if the estimate cannot be defended" (SYNTHESIS:161's own
prescription). §1.-237(7): nothing in the model moved on this finding — a recommendation with
its evidence, the pick the principal's; re-estimating the twin toward it would be tuning to a
scoreboard (ruled out, R6/P67D). Filed here as production-side evidence, not a twin action.

## (4) WHAT PRODUCTION WOULD DECIDE

`SYNTHESIS_AND_WORKFLOW.md:345-349` (§7.5 "4d. The `omega_pibar` question"), quoted verbatim:

> **4d. The `omega_pibar` question.** The twin's forward variant zeroes it. This is P1 and it is
> production's decision: either production re-specifies the anchor/rule so the Taylor principle
> holds (estimate `alpha_i` under the anchor; consider the MARTIN practice of imposing ≥1
> only if the estimate is indefensible), or the twin carries the switch permanently with the
> divergence in the RDP. Do not leave it as an undocumented PF-only override.

The two options SYNTHESIS names: **(i)** re-specify the anchor/rule in production so the Taylor
principle holds under perfect foresight (estimate `alpha_i` under the anchor, as the S9 R1
number in (3)(d) suggests is defensible; or impose `STRONG_TAYLOR=1`'s `alpha_i_live = 1.04` [superseded] (by the default build) if the estimate is judged indefensible, per MARTIN); or
**(ii)** rule the backward stochastic
regime the model's only supported regime and disclose the PF divergence permanently in the RDP.
Both are the principal's to choose; this ticket recommends neither.

## (5) WHAT THE TWIN DOES MEANWHILE

The twin ships production's rule **bit-identically** (`policy.mod:50-66`, P54) and continues to
under either decision — (3)(a) is a live pass-through of `model_object.json`, not a hand-typed
literal, so a production re-spec of `alpha_i`/`omega_pibar` propagates with no twin-side edit.
R9-P publishes the PF nominal-side exhibits as DIFFERENCES against a disclosed baseline
meanwhile (§1.-314); LEVEL exhibits stay blocked pending this ticket, 4b-M4's level half, or a
`res_carry` decision.

## (6) SCOPE, EXPLICITLY

This ticket edits nothing under `dynare/`. §8 **R5** ("P1 Taylor principle in production") stays
the principal's open ruling; this ticket is its evidence file, not its adjudication. **4c** (the
HYBRID regime) and Phase 5's class-conformance tables inherit whichever decision R5 reaches.
