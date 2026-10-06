# FINDINGS — S1.2 / G24: THE `beta_ct` RETRY. **IT DOES NOT EXPLODE — AND IT IS STILL A KILL.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 58bef9e3 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->

Prereg: `PREREG_S1_2_BETA_CT_RETRY.md`, written before any edit and unaltered since.
Instrument: `AUSPAC_S7G_RETRY_BETA_CT=1`, an **additive probe switch** — unset, `beta_ct` stays
refused at 0 and nothing changes. **The restoration was verified BIT-IDENTICAL** (§4).

---

## §1 THE HEADLINE

**`beta_ct` at production's own value does not destabilise the twin, and on the leg it was
refused over it moves the twin substantially CLOSER to the certified answer.**

| | committed (`beta_ct` REFUSED = 0) | **G24 retry (`beta_ct` = 0.2734757021915060)** |
|---|---|---|
| PILOT GATE | ALL PASS | **ALL PASS** |
| PARITY 1 tier 1 (sign) | PASS | **PASS** |
| consumption peak | **−1.338689 % @Q18** | **−0.805722 % @Q30** |
| **reverts by Q60** | ⛔ **false** (\|Q60\| 0.648 vs peak 1.339) | ✅ **true** (\|Q60\| 0.0747 vs peak 0.806) |
| P2 relative peak miss | **0.8399** (84× the band) | **0.1074** (11× the band) |
| P3 peak quarter (certified Q10) | Q18 | **Q30** |
| business investment | −3.799709 @Q10 | −3.633929 @Q9 |
| dwelling investment | −0.801170 @Q6 | −0.797170 @Q6 |
| employment | −0.195195 @Q8 | −0.189671 @Q7 |
| aggregate `AU_YH_INC_AGG` loading | −0.726524 | **−1.000000** (production's own) |

⭐ **The magnitude miss falls 7.8×, the twin's consumption response starts REVERTING, and business
investment improves on both tiers.** ⚠ **The consumption PHASE gets worse** — Q18 → Q30 against a
certified Q10. That trade-off is the finding and it is not resolved here (§5).

---

## §2 THE PREDICTIONS, SCORED

| # | prediction | outcome |
|---|---|---|
| **P1** | switch OFF ⇒ bit-unchanged | ✅ **HOLDS** — C1b ran, `beta_ct = 0`, wired sum `0.7265242978084940` exactly, block check 0 aborts |
| **P2** | switch ON ⇒ four tilts sum to exactly 1 | ✅ **HOLDS EXACTLY** — `1.0000000000000000` |
| **P3** | aggregate loading −0.726524 → −1 | ✅ **HOLDS EXACTLY** — `−1.0000000000000000` |
| **P4** | ⛔ KILL: \|peak\| < 5 % AND quarter < Q40 | ✅ **PASSES, and not marginally** — −0.8057 % @Q30, i.e. **6.2× inside** the magnitude band |
| **P5** | ⛔ KILL: `tot_parking`'s no-shock baseline solves | ✅ **PASSES** — the report's token is the T7 LEVEL WALL, which is **RULED PERMANENT** (§1.-103, option A §1.-232) and is **the same token the committed state produces**. The prereg named this distinction in advance precisely so it could not be misread as the kill |
| **P6** | if the failure recurs it is SMALLER than −27.64 % | ✅ **HOLDS, by 34×** — and the failure did not recur at all |
| **P7** | PILOT GATE ALL PASS with the switch OFF | ✅ **HOLDS** |

⭐ **P6 was the prediction I recorded as least confident**, on the ground that §1.-243 measured a
fuller income PV making monetary transmission *deeper*. It held, and the reason is visible in the
table: a fuller PV makes the response deeper **on impact** but the restored adding-up restriction
makes it **revert**, which is the larger effect by Q60.

---

## §3 WHY THE 2026-08-29 REFUSAL SAW SOMETHING DIFFERENT — AND IT IS A PROBE-DESIGN ARTEFACT

The refusal rests on a per-leg probe: **`beta_ct` ONLY, the other three tilts ZEROED**, which gave
`−27.64 % @Q60 and still growing` and a `tot_parking` baseline that stopped solving.

⭐ **That configuration violates production's adding-up restriction as badly as the refusal does,
in the opposite direction.** With three tilts zeroed the four sum to `beta_ct = 0.2735`, so the
aggregate loading on `AU_YH_INC_AGG` is **−0.2735** against production's **−1**. The per-leg probe
was therefore not measuring "`beta_ct` in the twin"; it was measuring "`beta_ct` alone, in a
model whose income aggregate is loaded at 27 % of production's".

⇒ **The explosion is attributable to the probe's own design, not to `beta_ct`.** The four tilts are
an **adding-up restriction** — `consumption.m`'s own CONTROL C1a asserts they sum to 1 bit-exactly
in production — and a restriction cannot be tested one element at a time. **The per-leg method that
cleanly cleared the other three is the wrong instrument for the fourth**, because the other three
happen to be small and `beta_ct` is not.

⚠ **This does NOT retract the refusal's mechanism.** The fiscal loop
`consumption → AU_B_H/AU_B_G → AU_TAU_G_GAP → AU_TR_H_REAL_GAP → consumption`, with its **15.4×**
amplifier from `/au_tau_G_ss = 0.065`, is real and is still the channel `beta_ct` opens. What the
retry measures is that **the loop is stable at production's full calibration** — which is what the
refusal note itself said of production: *"Production carries the same loop and is stable in it."*

⚠ **And it does not isolate STAGE 8a's contribution.** Two things differ from 2026-08-29: the
`pv_yh` collapse was retired, **and** this probe restores the adding-up restriction the old one
broke. **Separating them needs the per-leg probe re-run on today's model**, which is one further
run and is NOT done here. Until it is, *"STAGE 8a paid for G24"* is **`[inferred]`, not measured**.

---

## §4 THE ABORT THAT WAS NOT THE RETRY'S — AND THE HAZARD IT UNCOVERED

The first attempt to score P4/P5 used `run_parity.m` and **aborted** at
`monetary_irf:161 → twin_baseline:95 → equation.evaluate` with `dseries::plus: wrong inputs`.

⛔ **I nearly recorded that as the retry's kill. The control refuted it:** `run_parity.m` aborts
**identically in the restored `beta_ct = 0` state**. The abort has nothing to do with `beta_ct`.

**The cause, `[stated]` from the code.** `dd_twin/data/dbase_updated.mat` is built **incrementally
by every block in sequence** — each block loads, adds its own series and re-saves. But
`consumption.m:45` loads **`dbase.mat`, the BASE database**, and `:1141` saves `dbase_updated.mat`.
Consumption runs FIRST, and its own report says so: *"dbase_updated.mat, so this block can never
see fiscal's output"*.

⇒ **`run_block_check.sh consumption` RESETS the shared database to `base + consumption`, discarding
every later block's contribution.** Any exercise run afterwards without a full `run_pilot` reads a
database missing ten blocks' series.

⭐⭐ **AND IT IS INVISIBLE.** `dbase_updated.mat` is **gitignored** (`.gitignore:309`), so the tree
looks clean throughout; `run_block_check.sh`'s header warns about *concurrency* (*"contends for the
same dbase_updated.mat"*) but not about *sequential residue*; and `run_step.sh` always begins with
`run_pilot`, which repairs it — **which is exactly why nobody has hit this.** The only way to meet
it is to run a single block check and then a parity exercise, which is what I did.

⇒ **`run_parity.m`'s header claim — *"re-run the parity exercises against the already-built joint
model (blocks estimated and aggregated on disk)"* — is true ONLY immediately after a full
`run_pilot`, and it says nothing about that.** Raised as a defect; the fix is a **named
precondition assert** in place of a Dynare internal error.

⭐ **The restoration test.** Rebuilding with the switch OFF returned
`dd_twin/model/consumption_joint.mod` **BIT-IDENTICAL** to the committed model (`git diff --quiet`
clean), and the whole `.mod` diff under the retry was **exactly one line** —
`beta_ct = 0 → 0.273475702191506` — with **no** variable, equation or structural change. The probe
switch has nothing to revert, which is §A.3's stopping rule made unnecessary rather than obeyed.

---

## §5 WHAT THIS DOES AND DOES NOT LICENSE

**It does not license landing `beta_ct` on my own authority, and I am not landing it.** The reasons
are stated rather than assumed:

1. **The phase trade-off is real and is not mine to resolve.** Magnitude improves 7.8× and
   reversion is restored; consumption's peak quarter moves **further** from certified (Q18 → Q30
   against Q10). Choosing the better scoreboard is exactly what P67D's anti-scoreboard ruling and
   G5 forbid — even though **here the fidelity argument runs the same way** (§1.-136: `beta_ct` at
   production's own value restores production's own adding-up restriction exactly).
2. **G24 was RAISED FOR THE PRINCIPAL** as *"the first row in this programme refused because the
   TWIN'S SURROUNDING STRUCTURE cannot carry production's own coefficient"*. That framing is what
   this measurement overturns, and overturning a raised item is the principal's call.
3. **The attribution is incomplete** (§3): STAGE 8a and the probe-design correction are
   confounded, and one further per-leg run separates them.
4. **`twin_structure_pin.txt`'s own payment condition is met in letter** — *"PAID when the pv_yh
   collapse is replaced (STAGE 8a) and the leg can be retried"* — **but its 2026-09-01 update
   warns that only ONE of the two named substitutes is gone.** `AU_HH_OCOR_L` still stands in for
   de-drifted `ln_QN_cyc`.

**What it does license, and what is delivered:** G24 now has a **number** instead of a refusal
note, the refusal's stated mechanism has a **measured counter-example**, and the decision in front
of the principal is a one-liner: *magnitude 7.8× closer and reversion restored, against 12 quarters
of extra phase error — land it or keep the refusal?*

⇒ **The full battery is run under the retry (`G24A`) so that answer rests on all 136 legs and not
on one exercise.** Results in §6.

---

## §6 THE FULL BATTERY (`G24A`) — ⛔ **AND IT IS A KILL**

§5 said the decision should rest on all 136 legs and not on one exercise. **It does, and the
answer reverses.**

| | committed (`beta_ct` REFUSED) | **G24 retry** | |
|---|---|---|---|
| PILOT GATE | ALL PASS | ALL PASS | — |
| phase attribution | 25/25 LOCALISED, 0 OPEN | 25/25 LOCALISED, 0 OPEN | — |
| **shock battery TIER 1 STRUCTURAL (SIGN) MISS** | **13** | **23** | ⛔ **+10** |
| shock battery TIER 2 PHASE MISS | 63 | 66 | ⛔ +3 |
| shock battery TIER 3 outside band | 82 of 83 | 81 of 83 | ✅ −1 |
| shock battery UNATTRIBUTED | 19 | 28 | ⛔ +9 |
| **Check Z DEFECT legs** | **33** | **46** | ⛔ **+13** |
| **Check Z S4 TOTALGAP** (ratchet, monotone DOWN) | **99** | **102** | ⛔ **ROSE — a WALL** |
| **Check Z S5 INSIDE** (ratchet, monotone UP) | **12** | **9** | ⛔ **FELL — a WALL** |
| `diff_legs` sign flips | — | **25 of 136** | ⛔ |
| Check X OPEN items | 1 (`beta_ct`) | **0** | ✅ −1 |
| Check Q | PASS | FAIL (17 hard-stale) | ⚠ see below |
| monetary consumption P2 miss | 0.8399 | 0.1074 | ✅ **7.8× better** |
| monetary consumption reverts by Q60 | false | **true** | ✅ |
| parity-1 business inv, % of certified | 176.17 % | **168.49 %** | ✅ closer to 100 |

### §6.1 TWO HARD RATCHETS FIRED, AND THAT IS A STOP

CLAUDE.md distinguishes comparator bands (warnings) from **gate walls** (blockers), and names
*"every ratchet pin"* among the walls: *"Those are correctness assertions, not empirical
comparisons; a failure there is a stop."*

- **S4 TOTALGAP is monotone DOWNWARD and it ROSE, 99 → 102.**
- **S5 INSIDE is monotone UPWARD and it FELL, 12 → 9.**

Neither is a band to be argued about. **The net verdict flow is ~17 legs INTO `DEFECT` against 4
out**, and 25 legs changed sign.

⇒ **KILL. The refusal stands, `beta_ct` stays wired at 0, and the probe switch stays as the
instrument that measured it.**

### §6.2 ⭐⭐⭐ THE LESSON, AND IT IS THE ONE §A.4 NAMES

**On `monetary_irf` alone this looked like a clear, large win** — magnitude 7.8× closer, reversion
restored, business investment better on both tiers, and the aggregate income loading returned to
production's exact −1. Had I judged on the exercise that motivated the hypothesis, **I would have
landed a change that adds ten sign misses and breaks two ratchets.**

*"Reason over ALL the legs you measured, not the one that suggested the hypothesis."* That is
also §1.-237's lesson arriving from a new direction: **a closer leg is not fidelity.**
`business_inv` once reached 91.3 % of certified by cutting its accelerator 26×; here one leg gets
7.8× closer and the model as a whole gets measurably further away.

### §6.3 SO THE REFUSAL'S *VERDICT* IS RIGHT AND ITS *STATED MECHANISM* IS NOT

Both halves matter and they are separable:

- ⭐ **The 2026-08-29 explosion is NOT reproducible** and its probe design explains why (§3): the
  per-leg method broke the adding-up restriction in the opposite direction. At production's full
  calibration the twin does **not** explode — `−0.8057 % @Q30`, reverting, PILOT ALL PASS. The
  refusal note's *"the twin is not [stable in the fiscal loop]"* is **too strong**, and
  `twin_structure_pin.txt` should say so.
- ⛔ **The verdict is nonetheless confirmed, on evidence the original never had**: the whole-battery
  cost is +10 sign misses, +13 DEFECT legs and two broken ratchets.

⇒ **G24 is no longer "the twin cannot carry production's coefficient without exploding". It is
"the twin can carry it, and doing so trades one much-improved leg for ten new sign misses".** That
is a sharper question for the principal and a materially different one.

### §6.4 ⭐ CHECK Q CAUGHT THE CONFIGURATION CHANGE IMMEDIATELY, WHICH IS IT WORKING

`Check Q` went **PASS → FAIL (17 hard-stale)** under the retry, because the pin notes corrected
this morning describe the committed legs and the retry moved 115 of them. **A guard built four
hours earlier fired correctly on the first configuration change it saw**, and returned to PASS on
restoration. That is the §1.-56 demonstration this guard would otherwise have needed staged.

### §6.5 THE RESTORATION, VERIFIED TWICE

`run_pilot` without the switch returns `consumption_joint.mod` **BIT-IDENTICAL** to the committed
model (`git diff --quiet`), `PILOT GATE: ALL PASS`, and the consumption peak to
**−1.338689 % @Q18** — the committed value, to every printed digit. The full guard sweep returns to
its exact pre-probe state: **Z 33, X 1 (`beta_ct`), U PASS, Q PASS, W FAIL**.

⚠ **DISCLOSED:** the battery-side artefacts (shock battery, equivalence, phase attribution,
`twin_model_object.json`) were **restored from the committed state rather than re-run**, because
the model is bit-identical to the one that produced them and `G0A` had already established their
values on it four hours earlier. The pilot-side reports **were** regenerated and reproduce their
committed numbers exactly, which is the evidence that the restore is real and not assumed.
