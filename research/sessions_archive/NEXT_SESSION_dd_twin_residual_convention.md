# NEXT SESSION — dd-twin: ⛔ THE RESIDUAL-CONVENTION RULING (§1.-105). The "+6 % boom" is measured and named; what ships is the principal's call

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY — §1.-97..§1.-105 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**How to invoke:** *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_residual_convention.md"*.
⛔ **But the first item is a RULING, not a build** — reserved by `DECISION_RULE_H.md` clause 1
*before* the answer was known, and that reservation is honoured even though the answer came out
clean. If the principal delegates again ("implement your recommendations"), the recommended order
is in §3 and every pass below is pre-scoped.

**Read first, in order:** register **§1.-105**, §1.-104, §1.-103; `dd_twin/README.md` — the two
newest trap-ledger entries are this chain's and they are the load-bearing ones;
`research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/FINDINGS_E.md` (the memo) and `DECISION_RULE_{E,F,G,H,I}.md`
(the pre-registrations); the five probe reports under `dd_twin/probes/`. Memory:
`project_dd_twin_residual_convention_2026_08_22` and neighbours.

---

## §1 Where things stand — all `[stated]`, controls held in all five passes

**The twin's "+6 % baseline boom" is the projection's residual convention, not the model.**
`parity/twin_baseline.m` zeroes every `res_*` from Q1. Each PAC block enters the projection
carrying a real disequilibrium — mining's target sits at **2.04× actual mining investment** at the
launch quarter — and zeroing the residual removes the only thing holding the block off its target.
The projection is then the model **sprinting to its own internal fixed point**, and the sprint is
the boom.

| `res_carry` | decay | mean `Y_GAP` Q41-200 | `U_GAP` pp | `I_GAP` %/q | `PI_GAP` | WALL T7 |
|---|---|---|---|---|---|---|
| `none` (shipped) | — | +0.06330 | −5.166 | +3.834 | +0.582 | fail |
| `targets` | 1.00 | +0.06330 | −5.166 | +3.834 | +0.582 | fail |
| **`hosts`** | **1.00** | **−0.00749** | **+0.573** | **−0.343** | **−0.018** | **PASS** |
| `all` | 1.00 | +0.68246 | −50.393 | +21.682 | +4.465 | fail |
| `hosts` | 0.99 | +0.04315 | −3.314 | +1.983 | +0.386 | fail |
| `hosts` | 0.95 | +0.06814 | −5.408 | +3.610 | +0.597 | fail |

`twin_baseline` already carries `opts.res_carry` / `opts.res_decay` for this. **Default `'none'`,
so nothing shipped changed** — verified twice over, by the H0 leg and by the three probes that call
`twin_baseline(T)` with no opts, all reproducing `tot_parking`'s +0.06330 to |d| ≤ 1.8e-06.

**Refuted along the way, each by a control that visibly moved:** B-b **on sign** (the wage slack leg
*amplifies*; `au_w_slack` ×{0,0.5,1,2} → {+0.0485,+0.0544,+0.0633,+0.1451}, non-solving from ×3);
B-c as a **lever** (needs ×25 of three ported/imposed numbers, and within the family `a_c_i` alone
carries +4.48 lp of +5.54 while the two **investment** rate loadings carry −0.03 and +0.04);
B-a (81 % closed, still fails); the §1.-104 feedback loop as the gain (0.69 / 0.19 / 0.18 lp).

**⚠ The cost, measured, not argued.** The "residuals cancel in a difference" argument is **false for
one exhibit**: all IRF signs survive and `fx_ok` holds under both conventions, but **business
investment's peak moves 23.3 % (−0.139 → −0.172) and its peak quarter Q14 → Q16**, against
`monetary_irf`'s 1e-2 relative walls. Mining carries the largest launch residual (−0.0497) and is
inside a 346-quarter share transition, so its weight inside "total business investment" is exactly
what the convention changes.

## §2 ⛔ THE RULING — four options, and the third is the one that outranks the others

1. **`res_carry = 'hosts'`, `res_decay = 1.00`.** Closes the level outright; asserts the launch
   disequilibrium persists forever. Costs a **re-pin** of the business-investment parity walls.
2. **`'hosts'` with `res_decay` ∈ (0.95, 1.00).** Reads the disequilibrium as something the economy
   closes. Monotone between the two ends; 0.99 still leaves +0.043, so anything that closes the
   level is **very** close to 1.00. An economic judgement, not a fit statistic.
3. **Keep `'none'` and RE-SCOPE WALL T7 instead.** The strongest case against B-f: T7 as written
   measures *how far the launch data sits from the model's own fixed point* — a **fit** statistic
   wearing a stability wall's clothes. Under this reading `FINDINGS_D` §2's "fails by design" was
   righter than it knew, and the pay is to say what T7 measures rather than to change the baseline.
4. **Option C (disclose)** — much weaker than when `FINDINGS_D` listed it, because the level now has
   a named, measured, non-coefficient cause.

**Recommendation: 3 first, then 1.** ⚠ Offered as a recommendation, not a finding — the previous
recommendation in this same chain (B-b) was refuted **on sign** three passes later.

> **STATUS 2026-08-22 (§1.-109): PASSES 1–7 DONE. THE LIVE ITEM IS PASS 8.**
> PASS 6 ran the fixed point **with `termPE` in the loop** (what rule O's device omitted). **Real
> conditioning** — the normalisation-artefact hypothesis is refuted (scale 1.91× vs |R| 5.5e4×).
> PASS 7 tested **D3, the nominal unit root**, inferred from PASS 6's worst rows (`AU_W_O` @Q397-400,
> `AU_PQ_O` @Q400): **also refuted** — `res_carry='hosts_real'` reads 2.204e-10, *worse*, with 39
> equation-periods over the wall against 0. **What survives**: the degradation is localised **in the
> wage–price block** and **at the terminal boundary** (monotone ramp into Q400 of 400 under both
> carries; the control is scattered at 1e-16). ⚠ **The level result is carry-invariant** — T7
> −0.00507 (`hosts`) / −0.00611 (`hosts_real`) vs +0.06330 shipped.
>
> **PASS 8 (live, pre-registered in `FINDINGS_P67.md`):** split the residual field by horizon —
> worst relative residual over the **interior** (Q1…T−20) vs the **terminal band** — under all three
> conventions. If the interior sits at the control's 1e-16 and only the band breaches, the fixed
> point's `relres` is a **truncation** statistic. ⚠ It would not dismiss it: LEG C reads the first
> 100 quarters and still degraded 8×, so terminal error propagates backward and how far is the point.

> **STATUS 2026-08-22 (§1.-107, SUPERSEDED ABOVE): PASSES 1–5 DONE. THE LIVE ITEM IS PASS 6.**
> §1.-106's kill was **mis-attributed** — the live PF path *does* take the convention (rule M:
> `pf_solve_ramp` 2T=400, relres 1.268e-11). What broke was a **pinned record** leg never re-pinned
> against `res_carry`'s new default (⚠⚠⚠ **pinning is not a one-time act**). PASS 4 fixed the pin
> (staged-attribution rows **bit-identical**) and the flip then delivered T7 **−0.00507 PASS**,
> parity 2 / cutover / pilot gate / PF phase-0 / PF E2/E3 all green, PF LEG C **improved** — and
> died on **LEG B** (relres 5.153e-10 vs 1e-10). ⚠ PASS 5's "stopping rule" verdict is **not
> accepted**: its own P-P2 shows the device omitted `termPE` and did not reproduce the failure.
> **The real object is the TERMINAL-CONDITION FIXED POINT, 6.621e-16 → 6.945e-11.** Memo
> `FINDINGS_G.md`; rules `DECISION_RULE_{L,M,N,O}.md`. **The split design below is DROPPED.**
>
> **PASS 6 (live, and it is NOT "tighten the tolerance"):** measure the terminal-condition fixed
> point directly under both conventions **with `termPE` in the call**, so the device reproduces the
> failure. Then ask whether its degradation is a stopping rule, the fixed-point iteration's own
> `FP_TOL`/`FP_MAX`, or conditioning. ⚠ Any tolerance change must apply to **every** leg, control
> and shipped alike, with the shipped numbers re-published.
>
> ⚠ **Also outstanding:** `probes/{trade_drift,eff_regime,ygap_carrier}_probe.m` reproduce pinned
> records and do not pin `res_carry`. Pin them to `'none'` **before they are next re-run**.

> **STATUS 2026-08-22 (§1.-106, SUPERSEDED ABOVE): PASSES 1 AND 2 ARE DONE. PASS 2 WAS EXECUTED AND KILLED.**
> PASS 1 landed (T7-D added, WALL T7 bit-identical). PASS 2 flipped the default to
> `'hosts'`/`res_window = 12` and **it delivered** — WALL T7 **−0.00507 (PASS)**, `PARITY 2: ALL
> WALLS PASS`, `CUTOVER: ALL WALLS PASS`, `PILOT GATE: ALL PASS`, every parity-1 sign wall intact,
> misses mostly improved — and it was ⛔ **KILLED on pre-registered clause 5**: `pf_phase2`'s
> **historical seed solve diverges** under the carried residuals (`relres Inf` vs 1.177e-04). The
> default is reverted and every battery report is restored byte-for-byte. Memo `FINDINGS_F.md`;
> rules `DECISION_RULE_{J,K}.md`. **The live item is PASS 3 below, and it is a design question
> before it is code.**

## §3 If the ruling is delegated — the passes, pre-scoped, one per pass

* **PASS 1 (option 3) — re-scope WALL T7.** Rename what it reports and split its verdict:
  T7a = the **level** (unchanged statistic) and T7b = the same statistic under
  `res_carry = 'hosts'`, reported side by side, so the wall says *the launch data is 6 % from the
  model's fixed point* rather than *the projection booms*. Keep the history leg as the visible
  passing control. **No default flips.** Cheap; touches `parity/tot_parking.m` only.
* **PASS 2 (option 1) — adopt `'hosts'` for the projection, and RE-PIN.** ⚠ This is a re-pinning
  pass, not a flip: run the **full battery** (`run_pilot`, parity 1 + 2, `cutover_package`,
  PF phase 2, Check T, Check V) and expect `monetary_irf`'s business-investment walls (P4/P5/P5q)
  to need re-reading against the certified pins. Pre-register the kill clause **before** running:
  any parity **sign** flip, `T_valid` falling, or PF LEG C leaving 1e-3 kills the pass. Publish
  before/after as §1.-88's trend flip did.
* ⛔ **PASS 3 (THE LIVE ITEM) — the split baseline, and it is a DESIGN QUESTION first.** The kill
  says the PF seed and the backward baseline are **different objects**: the backward baseline wants
  to be faithful to where the data left each block; a PF seed wants a **solvable trajectory** for a
  Newton over 400 quarters, and ten persistent residuals are the same class of forcing that killed
  R-B3(a) at §1.-101 (a drifting gap meeting a constant terminal continuation). The narrower design
  is **carry in the backward baseline, seed the PF exhibits from `'none'`**. ⚠ **Answer the question
  before writing the code:** *which of these two is the twin's baseline?* A convention that is one
  object in `tot_parking` and another in `pf_phase2` needs that answered in the ruling, plus its own
  control — and note the honest alternative, which is that the PF divergence is telling us something
  about the twin's terminal condition rather than about the convention. Pre-register before running.
* **PASS 4 — the standing debts, re-read on a sane baseline.** D1/D2 were named against a projection
  that was 6 % off. Re-run `run_rb3a_probe` (§1.-101's kill: LEG C 1.510e-03 — the pre-registered
  §1.-103 criterion was T7 passing **AND** LEG C < 1e-3) and `policy_drift_probe` under the adopted
  convention. **If LEG C lifts, the R-B3(a) kill was a baseline artefact and reopens.** If it does
  not, the D1 attribution was wrong and that is a finding either way.

## §4 What NOT to re-chase — refuted with controls, do not re-open without new evidence

* **B-b, the wage slack leg.** Refuted **on sign**, not on strength. Do not propose a `pv_u_gap`
  analogue or a production-strength loading as a *brake*: it is an amplifier.
* **B-c as a coefficient change.** The channel is live; the lever needs ×25 of `a_c_i` /
  `sigma_nm_w` / `a_ih_uc_w`, which are imposed or ported from production.
* **`res_carry = 'all'`.** Explodes (+68 % `Y_GAP`) — it carries the identity and state-law
  residuals, which moves the accounting, not the disequilibrium.
* **`res_carry = 'targets'`.** Exactly inert, and for a reason worth remembering: every O-target
  series on the database is the **fitted value of its own regression**, so `res_*_O` = 8.9e-16.

## §5 Standing traps

Judge by report tokens, never exit codes; never `run()` twin scripts; `dynatol` is pinned inside
`twin_baseline`; MATLAB at `/Applications/MATLAB_R2026a.app/bin/matlab`, background + poll;
`pval` vs `pval_block`; **run `check_twin_claims.py` AND `check_provenance.py` after any block or
prose change**; **a pre-registered clause that turns out to be wrong is recorded in its SUCCESSOR
rule, never edited in place** (rules E and F both needed this); **a change in WALL T7 under
`res_carry` is not a change in the model**, and that must be said wherever the number is quoted.

## §6 Hard rules — unchanged

Production untouched until cutover; R6; never commit/push/branch/stash; one change at a time;
rules pre-registered before runs and not edited after; every new wall needs a visibly-failing
control; comparator bands WARN, gate walls BLOCK; never impose against a significant estimate.
