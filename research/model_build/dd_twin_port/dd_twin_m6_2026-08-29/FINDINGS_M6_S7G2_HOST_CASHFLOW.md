# FINDINGS — M6 STAGE 7 STEP G2 (the `ln_c_level` host cash-flow legs) **and** STAGE 8a (the `MINT` relation)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: e5a18608 (committed) | flags: REGIME=0 COMFX=0 OPS=0 | stamped retroactively 2026-08-29: this document was written in the same session as its step but predates the stamp discipline being applied to it; the model-sha1 is the one that was live throughout that session -->

<!-- twin: endo 276 (aux 64) / orig_endo 212 / exo 100 / param 639 | mod_sha1 9447e9f91115 | repo-head: e4cc5365 + dirty | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

Successor to STEP G (§1.-201). Driver: `research/sessions_archive/NEXT_SESSION_PROMPT.md`, steps **1** and **3** of its
§1 plan — *"if you get only two things done, do 1 and 3"*. Production `dynare/` READ-ONLY throughout.
Pre-registration: `PREREG_M6_S7G2_HOST_CASHFLOW.md` + **amendments A, B and C**, all written before
the result.

---

## §1 HEADLINE

| | before (STEP G) | after (STEP G2 + 8a) | |
|---|---|---|---|
| `TOTALGAP` (DEFECT + UNPORTED) | **100** (pin 99) | **99** | ⭐ **back AT the pin** |
| `INSIDE` | **11** (pin 12) | **12** | ⭐ **back AT the pin** |
| DEFECT / UNPORTED | 37 / 63 | **33 / 66** | |
| Check C UNADJUDICATED | 195 | **183** | ⭐ −12, STAGE 8a |
| Check C COVERAGE | 94/377 | **94/377** | unchanged — MINT is not coverage |
| Check B MEAN(LIVE) | 100.0 / 99.9 / 33-33 / 0 | **identical** | ⭐ Q2 held |
| shock battery TIER 1 STRUCTURAL MISS | 14 | **14** | unchanged |
| shock battery TIER 2 PHASE MISS | 64 | **65** | ⛔ **worse** |
| shock battery TIER 3 outside band | 80 | **82** | ⛔ worse (comparators = warnings) |
| twin dimensions | 275 / 63 / 100 / 636 | **276 / 64 / 100 / 639** | |

⭐ **STEP G moved both headline ratchets off their pins and G2 moved both back.** That is the
measured answer to the question G19 was raised to have ruled: the excursion was recoverable by
continuing the port, not by reverting it.

⛔ **AND IT COST PHASE, PROMINENTLY.** Consumption's monetary-shock peak moved **Q16 → Q18**
against a certified **Q10** — *further away*. The magnitude miss improved in the same step
(peak −1.349 % → −1.304 % against a certified −0.7276 %, a relative miss of 0.854 → 0.792), so the
step **bought magnitude with phase**. `WALL P3` (TIER 2, phase) was already false at Q16 and is
still false at Q18: a pre-existing failure made worse by two quarters, not a new break.

---

## §2 ⭐⭐⭐ THE FINDING THAT MATTERS MOST: THE SAME STATE, TWO DOORS, TWO OUTCOMES

STEP G refused `beta_ct` because it was **explosive** — consumption −27.64 % @Q60 and `tot_parking`'s
no-shock baseline failing to solve — and attributed it to the loop
`consumption → b_H/b_G → tau_G → tr_H → consumption`, amplified 15.4× by `/au_tau_G_ss`.

**STEP G2 wires the SAME STATE, `AU_TR_H_REAL_GAP`, into the SAME BLOCK, and it is stable.**

The difference is the door:

| | STEP G's `beta_ct` | STEP G2's `alpha_c_wb` bracket leg |
|---|---|---|
| enters | the **TARGET** `c_hat` | the **HOST** `ln_c_level` |
| as | a **LEVEL**, `tr_H_real_gap(-1)` | a **FIRST DIFFERENCE**, `(-1) − (-2)` |
| coefficient | 0.2734757022 | 0.0309375 |
| result | ⛔ TIER 1 MISS, explosive | ✅ TIER 1 PASS, all walls |

⭐ **A level entering an error-correction TARGET is a permanent displacement of the attractor; the
same state's first difference in the HOST is a transient.** The fiscal loop STEP G identified is
real and is still there — G2 rides it — but a difference does not accumulate around it.

⇒ **This is direct evidence bearing on G24.** It does **not** show `beta_ct` can be carried: the
target leg remains refused and `S4:beta_ct` stays **OPEN**. It does show that STEP G's mechanism
was correctly identified and that the twin's instability in that loop is **specific to the level
form**, which is a sharper statement than "the twin cannot carry production's coefficient".

⚠ **NOT CLAIMED:** that the fiscal loop is the *only* reason. `eps_g` legs moving (§3) is
consistent with it and is not a proof of it.

---

## §3 WHAT ACTUALLY MOVED — 8 of 136 LEGS CHANGED VERDICT

| leg | before | after | |
|---|---|---|---|
| `eps_pop_bar/dwelling_investment_pct` | ATTRIBUTED(housing)·NEAR | **INSIDE** | ⭐ **entered the certificate band** — this one leg IS the `INSIDE` 11→12 and the `TOTALGAP` 100→99 |
| `eps_g/consumption_pct` | DEFECT | ATTRIBUTED(wages) | explained |
| `eps_g/unemployment_gap_pp` | DEFECT | ATTRIBUTED(employment) | explained |
| `eps_g/unemployment_rate_pp` | DEFECT | ATTRIBUTED(employment) | explained |
| `eps_s/business_investment_pct` | DEFECT | ATTRIBUTED(ib_nm) | explained |
| `eps_ustar/exports_pct` | ATTRIBUTED(supply) | ATTRIBUTED(exports) | re-attributed |
| `eps_i/govt_consumption_pct` | ATTRIBUTED(fiscal) | + NEAR(chain) | neutral |
| `eps_g/imports_pct` | DEFECT·NEAR(chain) | **DEFECT** | ⛔ **worse** — lost its NEAR tag |

⭐ **FOUR of the eight are `eps_g`** — the government-spending shock, which is exactly where a
transfers leg driven by the debt-stabilising fiscal rule should bite. The mechanism and the
measurement agree, which is what makes this more than a coincidence of counts.

⛔ **AND THREE PER-BLOCK SUB-RATCHETS ARE LEFT FAILING, DELIBERATELY (G7 forbids re-pinning):**

```
unported:employment            15 -> 16
unported:wages                  5 ->  6
unported:consumption-remainder  1 ->  2   (pre-existing; STEP G's, not G2's)
```

⚠ **THIS IS AN ACCOUNTING SEAM, NOT A REGRESSION, AND IT SHOULD BE READ AS ONE.** The per-block
`UNPORTED` ratchets are monotone-**downward**, but a leg moving `DEFECT → ATTRIBUTED(unported:X)`
*increases* X's count while *improving* our understanding of the leg. `TOTALGAP` is invariant to
that move — it counts both buckets — which is exactly why `TOTALGAP` fell by one while two
sub-ratchets rose. ⭐ **The sub-ratchets and TOTALGAP disagree by construction here, and the
disagreement is informative rather than a fault in either.** Left for the principal.

---

## §4 ⛔⛔⛔ THE PROCESS FINDINGS, EACH PAID FOR

### 4.1 ⭐⭐⭐ THE FIRST RUN REPORTED **GREEN** WHILE THE BLOCK HAD ABORTED. RULE 19, ON THE FIRST TRY.

Run **S7I1** wired production's expressions verbatim. The Dynare preprocessor rejected the block:
`Unsupported expression in PAC equation` → `BLOCK ABORTED`. **The block-check summary then read:**

```
CONSUMPTION BLOCK: PORTED + MINTED          <- the PREVIOUS run's report, never overwritten
CHECK B: PASS  MEAN(LIVE) 100.0% / 99.9% / sign 33-33 / missing 0
build_joint: consumption_joint compiled (275 endo, 100 exo)
```

Every token green; every number **bit-identical to the previous run**, because `build_joint`
rebuilt from *unchanged* cherrypicked `.inc` files. **The only true line was `S7I1_block.log:1` —
the `grep -c "BLOCK ABORTED"` counter.** ⭐ Trap 33 and rule 19 exactly, and it took the second
line of the summary to catch what four report tokens denied.

### 4.2 ⭐ THE PAC HOST GRAMMAR, MEASURED — AND A STANDING RULE IS MISATTRIBUTED

Dynare's PAC **additive-part** parser accepts each non-EC term ONLY as
**`<one parameter> * <one variable>`** (lead/lag allowed; `diff()` allowed because it is expanded to
an auxiliary first). **Rejected: parameter products `p1*p2*A`, division `p*A/100`, and
parenthesised differences `p*(A − B)`.**

⇒ **The standing rule *"write a difference as TWO ADDITIVE REGRESSORS sharing one parameter"* is a
PAC-HOST GRAMMAR CONSTRAINT, not the `dyn_ols` convention it is currently filed as.** That is worth
correcting in the driver's rule list, because the `dyn_ols` framing makes it look inapplicable to a
block that does not estimate the host — which is precisely this block.

⚠ **A COROLLARY THAT SHOULD BE STATED PLAINLY: THE `/100` MOVED OUT OF THE EQUATION.** The bridges
now live in read folds (`au_c_dsr = alpha_DSR/100`), which is the seam CLAUDE.md names as the cause
of repeated 100× errors. Three things keep it visible: the block report prints production's inputs
beside each fold; control **D1** asserts each fold equals production's value over exactly 100; and
the `.mod` comment names the run that forced it. ⭐ Note the two unit classes now sit in **adjacent
legs** — the two rate gaps carry `/100` because they are PERCENT, the transfers leg carries none
because `tr_H_real_gap` is FRACTION. **That asymmetry is production's own and was read off both
laws** (trap 32 / G20's class).

### 4.3 ⛔ THREE OF MY OWN CLAIMS WERE REFUTED BEFORE THEY SHIPPED, AND ONE AFTER

1. ⛔ **Amendment A2 was WITHDRAWN by amendment B.** A2 argued `au_wsav_tl` need not be introduced
   because *"the twin already carries `au_w_sav_t`/`au_w_sav_l`"*. It does — **in `fiscal.mod`, not
   in `consumption.mod`**. A2 read a *joint-model* artefact and drew a conclusion about a *block*
   file. ⭐ And the obvious repair would have tripped Check D: the natural local name
   `au_w_sav_tl` is **shadowed by `au_w_sav_t`**, the `a_c_w ⊂ alpha_c_wb` defect exactly.
2. ⛔ **The prereg's sink claim was wrong in two ways** (amendment A4). It said all three states had
   no readers, *"6 occurrences, all self"*. Measured: **3 each** for the two rate gaps (0 readers,
   claim holds) and **6 with 4 READERS** for `AU_TR_H_REAL_GAP` — **which stopped being a sink at
   STEP G**, three hours earlier, when `beta_ct` was wired. ⭐ **Trap 31 verbatim, walked into for
   the same state the trap was written about.** D2 was narrowed to the two genuine sinks.
3. ⛔ **My own control D4 fired on its own documentation.** Its first form counted `diff(` across
   the whole `.mod` and demanded ≤ 6; the file says `diff(` **twenty** times, **eighteen of them in
   comments explaining why the legs are not written that way**. ⭐ *A control must be measured on
   code, not on the prose that describes it.*
4. ⛔ **And the standing note "this host already carries two `diff()`" is FALSE — it carries THREE.**
   The LHS `diff(log(AU_HH_COR))` is itself one and had never been counted. Three compile, so *two
   is not a proven ceiling*; corrected in `consumption.mod` and in D4.
5. ⛔ **The block report printed a provenance that does not exist** — `au_c_dsr = -0.001006 <-
   production au_c_dsr`. **Production has no parameter of that name.** Caught by reading the
   generated report rather than the code that wrote it; now prints `alpha_DSR/100`.

### 4.4 ⭐ WHAT THE PRE-FLIGHT BOUGHT, AND WHAT IT DID NOT

The driver's §3.0 four-minute pre-flight ran in full. **Item 1** (read the coefficient) confirmed
five twin parameters bit-equal to production's; **item 3** (shadowing) rejected two candidate names
before a compile. **Item 2** (re-count readers) is what exposed A4's error.

⚠ **KQ5 NEVER FIRED AND IS STILL UNTESTED AS PRE-REGISTERED.** Amendment A5 raised the cold-`dbase`
question — the three states are absent from `dbase.mat` and present in `dbase_updated.mat`, and G2
puts history-less `varexo` into the **PAC HOST** where STEP G had put its six into a target only.
**The premise held**: the block compiled, minted and cherrypicked on the cold dbase, and the pilot's
`calibrateresiduals` was unaffected because all three are **endogenous in the joint model**. ⭐ So
`consumption.mod:165`'s falsifiable comment survives a genuinely harder test than it was written for,
and that is now recorded in the file.

---

## §5 STAGE 8a — THE `MINT` RELATION (a guard change; **it rode nothing**, no battery)

Production's insulated belief VAR (`au_pac.mod:2075`–`:2109`, 12 equations) is reproduced verbatim in
`dd_twin/blocks/belief_core_eqns.inc`, generated from the compiled production model. It could not be
adjudicated because **Check C's S2 resolves twin names against `consumption_joint.mod`, and the core
is never cherrypicked** — deliberately, because the joint model must run its LIVE laws while the mint
sees the BELIEF ones. So 12 rows sat `UNADJUDICATED` with no way out.

⛔⛔ **AND MAPPING THEM TO THE SAME-NAMED JOINT EQUATION IS A CATEGORY ERROR S2 WOULD HAVE PASSED
SILENTLY. Measured: THIRTEEN of the core's fifteen names also exist in `consumption_joint.mod` — as
the LIVE laws.** Joint `AU_YHAT_NM` is `:2278`, not `b_yhat_nm` at `:2075`; the two differ *by design*
(`au_pac.mod:2072`) and confusing them cost §1.-173 two reversals. A `PORT` line would have been the
wrong-PORT-line failure Check C's own docstring names as its stated limit.

**Built:** relation `MINT` (11 rows) + `MINT-PARTIAL` (1 row, `b_pi_au_gap` — its `alpha_pc_belief`
leg reads `piQ`, DATA-blocked; the residue is *measured*, Check B reads `pibar_au` at ~1.01 and that
1.01 **is** the missing leg). S2 routes `MINT` to the core namespace **by relation, never by
try-one-then-fall-back** — a fallback would silently re-admit the mapping the relation exists to
forbid. Reported beside COVERAGE and added to **nothing** (the DDFORM/G10 precedent).

**Two negative controls, and BOTH WERE PROVEN TO FIRE, structurally:**

| control | probe | result |
|---|---|---|
| **S2 routing** | force `MINT` to resolve against the joint model | ⭐ **FAILS** on `AU_G_GAP`, which has no joint equation |
| **NC4** | force `core_names = twin_names` | ⭐ **FAILS**: *"the belief core and the joint model no longer name DIFFERENT equation sets"* |

⭐ **NC4 was HARDENED after it was written, because the obvious form decays.** "core_only is
non-empty" is true today **only because `AU_G_GAP` and `AU_PI_M` are Check F's frozen pair — and
this programme intends to pay them.** That form would have fired on a *success*. The shipped test is
`core_names != twin_names`, which survives the frozen pair being paid because the joint carries ~199
equations the core never will. ⚠ Its stated limit is in the code: with `core_only` empty it still
catches a full collapse but no longer a partial one.

⭐ **A side effect worth recording:** STAGE 8a removed exactly the four rows the driver marked
OFF-LIMITS from the one-hop closure, which now returns **40** where the driver measured **44**.
36 remain after the four traps — **the driver's "~36 available" is confirmed by measurement.**

---

## §6 GATES

- **G19** — taken as **DISCLOSE** per §0.5. ⭐ **It is now substantially moot for the STEP G
  excursion**: both headline ratchets are back at their pins. The three per-block sub-ratchets in §3
  are the residue and are left failing, unre-pinned.
- **G24** — `beta_ct` stays **OPEN**. §2 sharpens *why* but does not reopen it.
- **G25** — **LANDED**, as the driver directed. `ln_c_level`'s `PORT` line is now true and the ⛔
  indictment block above it has been **deleted** — it was a live indictment and must not outlive its
  cause. What remains different is only structural zeros (`b2_c`, `alpha_c_r`, `b_HtM*`, `alpha_c_w`,
  all asserted against the compiled model) plus the disclosed `AU_WB_L` aggregate substitution, now
  narrowed to *"the first two elements of production's `alpha_c_wb` bracket"*.
- **G23** — untouched, as directed. Recorded, not fixed.
- **G10 / G20** — unchanged; no work done on either.

## §7 GUARDS

`B / C / D / F / L / R / S / T / V / Y` **PASS**. `X` 2 OPEN (`S4:hpac_structural` pre-existing;
`S4:beta_ct` open by design). `Z` FAIL (36, was 40 — no ratchet-break finding remains beyond the three
sub-ratchets in §3). `U` / `W` FAIL, untouched (STAGE 8d).
Production `E / I / J / M / N / P`, appendix B and 4.8 **PASS** — `dynare/` never touched.

⭐ **Check T caught a new comment of mine** as an implicit claim about `AU_I_LH`'s drivers; the
sentence is about `AU_DSR_GAP`'s own law, verified against `consumption_joint.mod:2111`, and is pinned
`SCOPED`. ⭐ **`documentation/rdp/sections/S02_overview.tex` was corrected in the SAME commit that
made it stale — the first step in this series to do so**, after five consecutive vintages caught by
the gate. The `+1 endo / +1 aux` is the preprocessor's, not the author's: `AU_TR_H_REAL_GAP(-2)` is a
two-period lag and Dynare mints a lag state for it, which is why `orig_endo` does not move.

---

## §8 ⭐⭐⭐ THE SEAL — TWO FULL BATTERIES, TOKEN BLOCKS IDENTICAL APART FROM THE TAG

```
diff S7I4.done S7I5.done   (tag line normalised)  ->  NO DIFFERENCE
```

⚠ **And "identical" is a STALENESS SIGNAL BEFORE IT IS A SEAL (trap 33), so it was checked rather
than accepted:** all **7** legs of `S7I5` produced logs with fresh mtimes; `equivalence_legs.csv`
(1787983203) beats the run's start (1787981901); the `.done` token (1787983209) beats
`S7I5_pilot.log` (1787982052), which is rule 3; and the single `ABORTED` in `S7I5_pf.log` is the
standing `PF BATTERY: ABORTED` — one of Check W's three known unattributed regressions, present in
**both** runs and added by neither.

⭐ Between the two runs the `.mod` and `.m` were untouched, so token equality is the intended
result; the artefact freshness is what makes it evidence rather than an echo.

## §9 WHAT IS **NOT** DONE, HONESTLY

- ⛔ **The one-hop tranche (driver step 2, ~36 rows) was NOT started.** The closure is reproduced and
  measured at **40** rows (44 − STAGE 8a's four), which is the driver's own number confirmed, but no
  row was ported. That is the next session's largest cheap gain.
- ⛔ **STAGE 8b/8c/8d/8e and STAGE 6 untouched.**
- ⛔ **Check U and Check W still FAIL and were not adjudicated** — STAGE 8d, and the driver is
  explicit that it is ONE job, not four. Check W's parity record is **still not re-frozen**, correctly:
  its three regressions (`pf_monetary_irf`, `tot_parking`, `PF BATTERY: ABORTED`) are unchanged and
  this step added none, which is now confirmed for a fifth consecutive step.
- ⚠ **Check T's advisory lists 9 pin entries "safe to prune".** Left alone deliberately — pruning is
  not this step's business and a pruned entry cannot be recovered by the guard.
- ⚠ **Nothing was committed.** The tree is dirty and the human commits.
