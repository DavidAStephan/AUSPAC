# ROW 12.7 — the LIVE employment target moves from the MCE-only generator into the JOINT model

Register §1.-448 (R64's worklist). Script `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_12_7.py`.
Status: **BUILT and REDESIGNED after a scratch smoke refused the first form. Pre-registered. Not landed.**

## The object

Production's employment target (`au_pac.mod:2199`):

```
n_hat = rho_n_aux*n_hat(-1) + (yhat_nm_dem/w_qn_nm)*a_n_y + (ln_rw_level/100)*a_n_rw
      + a_n_pop*dln_pop_bar(-1)
```

The twin's **base** block (`employment.mod:238`) carried only a damped proxy of the second term and
**none** of the third:

```
AU_N_HAT = au_n_hat_rho*AU_N_HAT(-1) + au_n_hat_y*AU_YHAT_NM(-1)
         + au_n_hat_pop*AU_DPOP_BAR(-1) + res_b_nhat;
```

Row 10.2m put production's form into `build_joint_mce.m` — the **MCE-only** generator — so as of L96B
MCE reads the live target and R0 and HY read the proxy.

## Why that asymmetry is the defect (measured, L96B class table)

| cell | band | MCE | R0 | HY |
|---|---|---|---|---|
| `eps_g`/unemployment_gap_pp | −0.44 .. −0.19 | **−0.1123** (right sign) | **+0.1584** | **+0.1570** |
| `eps_g`/policy_rate_ann_pp | +0.22 .. +0.28 | **+0.0733** (right sign) | **−0.0651** | **−0.0632** |

A government spending increase **raises unemployment and cuts the policy rate** in two of three
regimes. The only structural difference between the columns is this equation. It is also the object
row 3.6's 2026-09-08 blocker named ("the Okun/participation object") among four **untested** suspects,
so this row re-opens 3.6 by measurement rather than by argument.

## ⛔⭐⭐⭐ The first build was REFUSED, and the refusal is the row's most useful finding

I put the live target in `blocks/employment.mod`, where the equation is written. `run_pilot` on a
scratch clone refused it:

```
ERROR: in Equation AU_N_HAT. A VAR model may not have lagged or leaded exogenous variables on the RHS.
```

`AU_N_HAT` is a member of the **belief VAR `esat_n`** (`employment.mod:179`). A VAR equation's RHS may
read only that VAR's own members, and `AU_YHAT_NM_DEM` / `AU_RW_L` are not members, so Dynare classes
them exogenous and refuses the block.

⭐ **That is correct behaviour, and it explains why row 10.2m worked at the joint level.** The belief
VAR is the **expectation companion** — minted, frozen (`h_pac_*` literals, Check F, Tier-3 Leg A),
deliberately simplified. Its job is to *forecast* this target, not to *be* it; changing its variable
set would change what the twin's expectations **are**, which this row does not propose. And
`aggregate()` strips every `var_model` when it builds the joint model (verified: zero `var_model`
lines in `consumption_joint.mod`, and `AU_RW_L` is a proper endogenous with its own equation at
`:2500`). So the joint model is the first place the live form is legal.

## The edit, as redesigned

1. **`model/build_joint.m`** — the live target is applied **once**, right after `aggregate()`, so all
   three regimes carry it: R0 compiles that file directly, and `build_joint_mce.m` generates **both**
   the hybrid and the mce models from it. `au_n_rw`, `au_n_mkt_w` READ from `model_object.json` there
   (`a_n_rw`; `share_n_nm − share_n_nmk − share_n_ag`), both range-asserted — a sign flip in `a_n_rw`
   would silently turn a real-wage *rise* into an employment *rise* with every wall still passing.
2. **`blocks/employment.mod`** — keeps the proxy, and gains a **signpost at the site** recording the
   VAR constraint and the measured refusal, so the next reader does not repeat the smoke.
3. **`model/build_joint_mce.m`** — the 11.1m rewrite is **narrowed** from "substitute the whole term"
   to "subtract the two reference paths from the terms already there", order-agnostic (substituting on
   the variable reads, which the printer cannot reorder, each asserted to occur exactly once so it
   cannot double-subtract). Its now-duplicate parameter declarations become asserts that the joint
   model supplies them — `au_nlive = 0` would multiply the target away with every wall still green,
   which is exactly Check J's failure mode.

### Why the joint form carries no reference

`X_AU_DEMREF` / `X_AU_RWREF` are drive-OFF no-shock paths from `pf_uref_twin.m`, which exist to stop a
**forward present value** pricing a parked baseline into levels forever (R62). The employment target is
a **backward AR recursion** and has no such sum. R0 solves as deviations from baseline, where a
constant exogenous cancels identically.

⚠ **HY is PF-solved and its level baseline does matter, so whether HY needs the reference is an OPEN
QUESTION this row MEASURES rather than assumes.** Pre-registered: if HY's walls fail or its class
column moves implausibly, the finding is *"the PF regimes need the reference and the backward one does
not"*, and the fix is to extend the narrowed rewrite to hybrid mode — **not** to revert the port.

## Two build hazards found before the battery, not during it

- **`aggregate()` re-prints expressions.** `au_n_hat_y*AU_YHAT_NM(-1)` in `employment.mod` emerges from
  `consumption_joint.mod` as `AU_YHAT_NM(-1)*au_n_hat_y`. So any generator anchor assuming operand
  order is a latent build failure. The narrowed rewrite substitutes on the **variable reads alone**
  (`AU_YHAT_NM_DEM(-1)`, `AU_RW_L(-1)`), which the printer cannot reorder, and asserts each occurs
  exactly once so it cannot double-subtract.
- **Byte-identity was the wrong acceptance test** and I withdrew it before running anything. Routing
  the same algebra through `build_joint.m` instead of a generator `strrep` produces different
  *characters* for reasons that have nothing to do with economics. See below for what replaced it.

## ⛔ Battery L97A FAILED, and the second finding is the same shape as the first

`run_step.sh L97A` died in the PF leg:

```
pf_phase0_probe: endogenous sets differ
```

**Cause, measured:** `build_joint_pf.m` calls `aggregate()` **independently** — it does not read
`consumption_joint.mod` — so the rewrite, which lived inline in `build_joint.m`, never reached the PF
variant. `consumption_joint_pf.mod` kept the damped proxy and got none of the three parameters, so
`AU_RW_L(-1)`'s lag auxiliary existed in one model and not the other.

⭑ Caught only because the stale tokens were **deleted before the run**: the PF reports were simply
never rewritten. Had they been left in place, five L96B reports would have sat there looking like
passes (Trap 43).

**The fix — one adjudicated fix, as the working rule allows.** The rewrite moves into a shared
function [`dd_twin/model/apply_live_n_target.m`](../../dd_twin/model/apply_live_n_target.m), called by
**both** `build_joint.m` and `build_joint_pf.m`. Two call sites that must agree are a drift hazard;
now the generated text is identical by construction rather than by inspection. Verified on a scratch
clone: all three joint models carry the live target, and `consumption_joint` still compiles 391 endo /
134 exo.

## What the MCE file's remaining diff is, exactly

Against the true L96B baseline, `consumption_joint_mce.mod` differs in **two ways, neither of which
changes the model**:

1. **Comment text** on three parameter assignments (values byte-identical: `1`,
   `0.6439999999999999`, `-0.0159`). Dynare ignores comments.
2. **Declaration order** of four parameters — `au_pvu_live` now precedes the three instead of
   following them, because `build_joint.m` runs before `build_joint_mce.m` prepends its own.

⭐ **Order is behaviourally irrelevant here, verified rather than assumed:** every consumer resolves
these by NAME — `find(strcmp(M_.param_names, 'au_pvu_live'), 1)` in `pf_uref_twin.m:12`, and likewise
for `au_nlive` at `:23`. No positional indexing.

⚠ **One benign consequence, recorded so it is not mistaken for a result:** `pf_uref_twin.m:17` builds
its SHA-1 cache key from `typecast(double(M_.params(:)), 'uint8')` — a **vector**, so a reordering
changes the key and the drive-OFF reference is **recomputed** rather than reused. That is a cache
miss, not a wrong answer.

⛔ I did NOT chase byte-identity by reordering the generator's insertion. It would touch the MCE
generator further for zero behavioural gain, and the test that actually matters — the MCE class column
moving zero cells — is empirical and in the battery.

## Acceptance test

1. **The MCE class-table column moves ZERO cells.** This is the economically meaningful statement and
   the one L96B's attribution (R0 0 / HY 0 / MCE 40) actually rests on. ⛔ **If this fails the row
   STOPS** — a port that moves MCE has broken L96B.
2. The compiled MCE model carries the same endo / exo / param counts.
3. The `AU_N_HAT` line of `consumption_joint_mce.mod` is algebraically the same, recorded in full
   before and after so the comparison is a reader's and not mine.

## Pre-registered expected payment

Written **before** the build, so the row is adjudicated against its own promise rather than against
whatever it happens to produce.

- **EXPECT** a D3 **sign** regain in R0 and HY on `eps_g` — unemployment_rate_pp, unemployment_gap_pp,
  policy_rate_ann_pp — the three cells MCE already regained at L96B.
- **EXPECT** MCE unchanged: R0/HY cells move, MCE moves zero.
- ⛔ **DO NOT EXPECT a D2c cell gain.** MCE's own magnitude on the u-gap cell is 0.1123 against a
  nearer band edge of 0.19 — 59 % of it, still OUTSIDE. **A row that regains the SIGN and stays
  outside the BAND has met this promise.** Claiming a band gain afterwards would be post-hoc.
- **KILL**: any NEW wrong-signed cell in R0/HY, any MCE movement, or a W1/W2/W3e wall failure.
