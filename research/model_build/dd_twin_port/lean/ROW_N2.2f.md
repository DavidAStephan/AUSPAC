# ROW N2.2f — OPTION 2: DELETE THE REFERENCE, PORT PRODUCTION'S FORM. ⛔ **RULED OUT BY MEASUREMENT.**
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-19
     ⚠ PRODUCTION's stamp. Claims are against the dd-form twin at the reverted L106A state (8a0a94e621fc). -->

<!-- Principal's choice, 2026-09-19: of §1.-481's three grounded options, take (2) "delete the reference and port
     production's form". ⛔ MEASURE ONLY and NO BUILD WAS NEEDED: X_AU_UREF is a VAREXO, so setting it to zero
     makes the slack read AU_U_GAP/100 directly -- which IS production's form (au_pac.mod:2695-2697). -->

## 1. The test cost nothing to build

Production:
```
pv_u_gap_mce   = (1-beta_w)*(u_gap - pv_anchor_ugap) + beta_w*pv_u_gap_mce(+1)
pv_anchor_ugap = rho*pv_anchor_ugap(-1) + (1-rho)*u_gap        <- NO reference
```
Zeroing the twin's `X_AU_UREF` reproduces exactly that. One no-shock solve, relres **7.250e-16**.

## 2. ⛔ The result — and it is not close

| | status quo | `m=2` | **`uref=0`** | my prediction |
|---|---|---|---|---|
| `AU_U_GAP`@Q200 (pp) | −1.0119 | −1.0347 | **+2.6691** | −1.0119 |
| slack@Q200 (pp) | −0.2377 | −0.0387 | **+2.6691** | −0.3713 |
| no-shock `AU_RW_L` | 0.1401 | 0.0483 | **−0.6319** | — |

Sizing ratio against the 7.865e−04 failure: **1.50** (status quo) · **0.24** (m=2) · **16.83** (`uref=0`).

**The no-shock baseline changes character entirely.** The u-gap **flips sign and swings 3.7 pp**, from parked at
−1.01 to **+2.67 and still rising**; the no-shock real wage gap goes from +0.14 to **−0.63**. This is not a
degraded baseline, it is a different one.

## 3. ⭐⭐ WHY — and it VINDICATES ROW 10.2r

Without the reference, the wage PV reads the twin's **parked −1.0 pp u-gap as genuine slack**. Through
`au_w_kappa = 289.88` that is a multi-percent-per-quarter wage impulse on a *no-shock* path, and the model
relocates. **This is §1.-334's "2T nominal spiral" reproduced**, and it is precisely the failure ROW 10.2r built
the reference to prevent.

⇒ **ROW 10.2r was right, and its ground was right:** *"production is solved around its steady state, so its
`u_gap` IS the deviation from the no-shock path; the twin's parked level is a disclosed add-factor artefact."*
⭐ **The equations are portable; the CONDITION they rely on is not.** Production's anchor works because
production's `u_gap` has **SS = 0**. Copying the equations without that condition does not port the behaviour.

## 4. ⛔ VERDICT: option 2 is RULED OUT in its own terms

**The twin cannot port production's form while its u-gap parks.** Option 2 is therefore not a wage-block row at
all — it is **blocked on §1.-428's parked demand gap**, owned by the N1.0/N1.6 family. Its only viable version is
what I called 2b: **fix the parked u-gap**, after which the reference becomes unnecessary *and* production's form
becomes portable. That is a strictly larger row and it is not this one.

⚠ The 2a variant — delete the reference but **seed the anchor** at the parked level — is **NOT tested here** and is
not ruled out by this measurement. ⚠ But note it must overcome the same GE relocation: seeding fixes the anchor's
*initial* value, while §2 shows the *path* moves 3.7 pp once the device is removed. It is a weaker candidate than
it looked before this run, and it remains unmeasured.

## 5. ⛔⛔ MY PREDICTION WAS WRONG BY 7× AND IN SIGN — the third time this session, same error

I predicted **−0.3713 pp**; measured **+2.6691 pp**. My reasoning held the u-gap **path fixed** while the anchor
caught up — a **partial-equilibrium assumption inside a general-equilibrium model**.

⭐⭐⭐ **THE PATTERN, NAMED:** N2.2b (a faster anchor would help — it was adverse), N2.2c (the reference would
cancel — it was first-order), and now N2.2f (the u-gap would sit still — it moved 3.7 pp). **Every one failed the
same way: I reasoned about one equation while holding the rest of the model still.** With `au_w_kappa/au_ecm_pac_w`
= ×52.70, a small change in the wage-slack PV relocates the whole equilibrium. **In this block, predict nothing
from one equation; measure.**

## 6. What survives, and what it costs

- ⛔ Option 2 ruled out; ROW 10.2r vindicated; the reference **stays**.
- ✅ The defect §1.-479/§1.-480 identified is **real and unchanged** — the reference's terminal is still pinned at
  the scoring quarter, and `m = 2` still removes 6.2× of it (§1.-481).
- ⇒ The live options are now **§1.-481's (1) a larger `m` on a stated ground** and **(3) accept `m = 2`**, plus the
  larger **§1.-428 / N1.6** row that would make all of this moot.
- ⚠ Nothing was built and nothing landed. `DD_TWIN_UREF_MULT` remains default 1; `dynare/` untouched.
