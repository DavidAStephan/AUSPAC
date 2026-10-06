# FINDINGS — M4 STEP B: `pi_m` LANDED. MEAN(LIVE) 95.9 → 98.3 %, AND THE IRFs DID NOT MOVE

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 2abd4192e0e6 | repo-head: 5b3065d7 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Executes `research/model_build/dd_twin_port/WORKFLOW_dd_twin_M4_LABOUR_NOMINAL_FX.md` **§2.3 with §2.2** under
`WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md`. Pre-registered in `DECISION_RULE_M4B.md` **before any
edit**, with controls run and shown to fail on two negative controls first. Follows
`FINDINGS_M4_STEP_A.md`. Production READ-ONLY, never run. **Tree left dirty, nothing committed.**

---

## §0 THE HEADLINE

| | M3 STAGE C | **M4 STEP B** |
|---|---:|---:|
| ⭑ **MEAN(LIVE) — the fidelity number** | 95.9 % | **98.3 %** |
| `c` | 99.20 · sign 11/11 · MISSING 2 | **99.63 · 13/13 · MISSING 0** |
| ⭑ `pQ_nm` | **88.55** · 11/11 · MISSING 5 | ⭑ **95.13 · 15/15 · MISSING 1** |
| `ib_m` | 100.00 · 4/4 | 100.00 · 4/4 |
| `ib_nm` / `ih` / `n_nm` (DORM-RESYNC) | 98.83 / 99.96 / 99.99 | **98.95 / 99.98 / 99.99** |
| MEAN(RESYNC) | 99.6 % | 99.6 % |
| **COVERAGE** (Check C) | 26/377 = 6.9 % | **27/377 = 7.2 %** |
| twin object | endo 155 / exo 59 / param 406 | endo **156** / exo **60** / param **440** |

⭑⭑⭑ **`pQ_nm` WAS THE LAST LIVE BLOCK BELOW 90 % AND IS NOW 95.13 %, WHICH IS ITS EXACT
ARITHMETIC CEILING.** Its one remaining state is `tau_GST_gap` (4.84 %), and 95.13 + 4.84 = 99.97.
⛔ **`tau_GST_gap` is NOT M4 work** and the driver's §0 does not name it.

⭑ **`c` reached MISSING 0** — every state production loads, the twin now carries.

⛔⛔ **AND THE IRFs DID NOT MOVE. NOT ONE LEG OF 136 CHANGED VERDICT, PEAK QUARTER OR SIGN.**
`TOTALGAP` **103**, `INSIDE` **8**, `DEFECT` **30**, `UNPORTED` **73** — every one unchanged. §4
is that, in full, including the prediction it falsified and what it says about the next step.

---

## §1 THE RULING THIS STEP RESTS ON, AND HOW IT WAS MADE FALSIFIABLE

`FINDINGS_M4_STEP_A.md` §6.2 found the `pi_m` blocker to be **provenance**, not the import-price
block, and surfaced a decision. On the principal's *"implement what you recommend"* it was ruled
(`DECISION_RULE_M4B.md` §0):

> **`dynare/aux/aux_consumption.mod` may be a second READ-ONLY authority for companion
> coefficients** — (1) parsed, never typed; (2) every value prints a compiled cross-check on
> every run; (3) accepted **only** against production's own frozen literals.

⭑ **It is a narrowing, not a licence.** The generator **already** read that file for every
equation it emits, cited line by line; only its *values* came from elsewhere. Where a compiled
value exists it still wins — Check N's doctrine, unchanged.

### 1.1 ⭑⭑⭑ CONDITION (3) IS THE POINT, AND IT PASSED ON ONE NUMBER
`h_pac_pQ_nm_var_pi_m_lag_1` is a **compiled production literal**, `+3.194e-04`. The twin now
mints against it:

```
    AU_PI_M       pi_m         0.000319   0.000319   1.00  ok
    AU_S_GAP      s_gap        0.008485   0.008485   1.00  ok
    AU_S_GAP_LAG  s_gap_lag   -0.010351  -0.010351   1.00  ok
    AU_PIBAR      pibar_au    -0.000560  -0.000555   1.01  ok
```

⇒ **that single `1.00` validates `rho_pm`, `b_pm_s_belief` AND the `/100` bridge at once, against
the compiled model, trusting the new authority for nothing.** `[stated]` A wrong satellite value,
or a missing bridge, could not produce it.

### 1.2 ⭑ AND CONDITION (2) EARNED ITS KEEP ON ITS FIRST RUN
The generator now prints, every run:

```
  rho_pm         = 0.223   satellite | rho_pm_ne x 1   = 0.223   -> EXACT
  b_pm_s_belief  = 54.9    satellite | b_sr_pm  x 100  = 54.94   -> DIVERGES 0.073 %
```

⇒ **one of the two is exactly recoverable from the compiled model and the other is not.** A twin
that *derived* `b_pm_s_belief` would not reproduce production's companion — which is precisely
why the rule requires reading rather than deriving. ⚠ **Nothing else guards these**: Check N
PASSes and never names them, because its S1 compares *shared* names and these are satellite-only.

---

## §2 ⛔⛔ THE 100× ERROR THIS STEP WAS ABOUT TO MAKE, AND THE CONTROL THAT CAUGHT IT FIRST

**`belief_core_decl.inc` labelled `AU_S_GAP` and `AU_S_GAP_LAG` `fraction`. They are `percent`.**
Two independent determinations, neither a comment `[stated]`:

1. **Construction** — `build_dbase.m:603-604`: `ln_twi = 100*log(twi)`;
   `AU_S_GAP = -(ln_twi - mean(ln_twi))`. A 100× log deviation is PERCENT.
2. **The certificate** — `shock_index.csv`: a *10 % appreciation* is `target_size` **−10.0000** on
   `q1_AU_S_GAP` against production's `impulse_R0` **−0.094184** on the same object. **−10 vs
   −0.094**, the two unit classes side by side.

⭑ **The mislabel was INERT only because no core equation read the state** — the exact inertness
this step removes. `b_pm_s_belief = 54.9` is calibrated on production's **fraction** `s_gap`;
without a bridge the twin's FX→import-price belief channel would have been **100× too strong.**

⛔⛔⛔ **AND IT IS A COMPENSATING PAIR — the class Check B's own `yhat_us` comment documents in
capitals.** The `/100` in `var_pi_m` and the `x100` in Check B's `BRIDGE_CONST` **landed
together**. Either alone is worse than neither: the equation alone makes a correct comparison read
as broken; the bridge alone makes a 100×-wrong model read as correct. **`nc_m4b_control.py` legs
A1–A3/B3/C1 exist so that pairing cannot be half-made**, and the negative control (`--negative`,
which strips the `/100`) **is shown to FAIL**.

⇒ **`AU_S_GAP` reading 1.00 in §1.1 is also the proof the pair is right.** A missed bridge would
have printed 100 or 0.01, not 1.00.

---

## §3 RESULT AGAINST THE PRE-REGISTRATION

| # | prediction | outcome |
|---|---|---|
| **P1** ⭑ | `pQ_nm` **≥ 94 %** (ceiling 95.15) | ✅ **95.13 %** — the ceiling, to 0.02 pp |
| **P2** | `c` **≥ 99.5 %** | ✅ **99.63 %**, and MISSING fell to **0** |
| **P3** | MEAN(LIVE) **≥ 97.5 %** | ✅ **98.3 %** |
| **P4** ⭑ | `pibar_au` `ok` at **~1.01, not ~1.00** — the disclosed `alpha_pc_belief` under-port | ✅ **1.01.** Predicted in advance *because* the `piQ` leg is DATA-blocked; the 1.01 **is** that missing leg, measured |
| **P5** | the DORMANT three do not fall; their FX rows become scored and `ok` | ✅ `ib_nm` 98.83→**98.95**, `ih` 99.96→**99.98**, `n_nm` unchanged; sign counts **rose** 11→12 and 10→11 |
| **P6** | `AU_PI_M` mints **non-zero everywhere** it is carried (KILL-4) | ✅ all five blocks, ratios 0.96–1.27 |
| **P7** | **TOTALGAP / INSIDE move**, `eps_s` legs likeliest | ⚠ **HALF-FAILED — see §4** |
| **P8** | the twelve guards end where §0 of STEP A recorded them | ✅ bar Check C **rising** and Check X S4 **improving** |
| NC-M4B | controls pass; negative controls visibly fail | ✅ both fire (§2, §5.2) |

**KILL CLAUSES: none fired.** No REPRODUCED fell anywhere; no wrong-signed state rose; MEAN(LIVE)
rose; no added state minted exactly zero; `pQ_nm`'s `pi_m` ratio is 1.00, so KILL-2 — the clause
that made the §0 ruling falsifiable — did not trigger.

---

## §4 ⛔⛔ WHAT DID **NOT** HAPPEN, REPORTED AS PROMINENTLY AS WHAT DID

**P7 predicted `TOTALGAP` / `INSIDE` would move. THEY DID NOT.** Nor did anything else:

| | M3 STAGE C | **M4 STEP B** |
|---|---|---|
| leg **verdicts** changed, of 136 | — | ⛔ **0** |
| **sign** flips | — | **0** |
| **peak quarter** changes | — | **0** |
| `TOTALGAP` / `INSIDE` | 103 / 8 | **103 / 8** |
| `DEFECT` / `UNPORTED` | 30 / 73 | **30 / 73** |
| tier-1 miss / tier-2 / tier-3 / UNATTRIBUTED | 14 / 65 / 81 of 83 / 26 | **14 / 65 / 81 of 83 / 26** |
| `PHASE ATTRIBUTION` | 25/25 LOCALISED, 0 OPEN | **25/25, 0 OPEN** |
| `PILOT GATE`, block tokens | ALL PASS, 12 × `PORTED` | **ALL PASS, 12 × `PORTED`** |

⭑ **P7's SECOND clause DID hold, and it is the informative half.** The `eps_s` family moved by an
order of magnitude more than any other shock — up to **8.4e−03** (`business_investment_pct`)
against **≤ 1e−04** on the `eps_c` legs `[stated]`. **So the channel is real and reaches the
solved model; it is simply too small to cross a threshold.**

### 4.1 ⭑⭑⭑ WHY, AND IT IS `FINDINGS_M4_STEP_A.md`'s THESIS CONFIRMED A SECOND TIME
**Over half the prize sits on a state that cannot move.** Of the 6.60 pp `pQ_nm` gained,
**`s_gap_lag` is 3.46 pp — 52 % — and `AU_S_GAP_LAG` is `varexo` in the joint model** `[stated]`.
STEP A measured that a `varexo` state's h contributes **exactly 0.000e+00** to any IRF, in all
eleven of its variants. ⇒ **half of this milestone's belief-fidelity gain is, by construction,
IRF-inert.**

⭑ **This is the same defect class in a third place** — after `c`'s expectation and `dwelling`'s
`AU_IH_HAT` — and it is the strongest possible argument for **B4**, which
`DECISION_RULE_M4B.md` §2 named and deliberately deferred: give `AU_S_GAP_LAG` its live law
(`AU_S_GAP_LAG = AU_S_GAP(-1)` — production's own object, no new data, no new parameter).
⛔ `[inferred]` it would roughly **double** this channel's live transmission. **NOT CLAIMED** —
the arithmetic is on |h| shares, and a loading share is not a variance contribution (Check J's own
stated limit). **Measuring it is B4's job, not this step's result.**

### 4.2 ⚠ AND THE HONEST READING OF A ZERO-COST LANDING
A step that raises fidelity 2.4 pp and moves no leg is **not** self-evidently good. It is good
here because **the acceptance criterion for this programme is the EQUATION, not the leg**
(`WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md` §2): production's `var_pi_m` is now present at
production's own coefficients, verified against production's own frozen literal. ⭑ But it should
be said plainly: **this step bought fidelity and bought no IRF accuracy**, and §4.1 says why.

---

## §5 ⚠ THREE MISTAKES AND ONE INSTRUMENT DEFECT, ALL RECORDED

**5.1 ⛔ THE FIRST `prices` RUN ABORTED AND ITS REPORT STILL SAID `PORTED`.** The core emitted
`bc_rho_pm`'s **value** but never its **declaration**, and Dynare killed the block with
`Unknown symbol: bc_rho_pm`. **`prices_block_report.txt` still read `PRICES BLOCK: PORTED` from
the previous run, and Check B still read the previous mint** — the §7.6 stale-artefact class
exactly. **Caught by the runner's abort count, not by the report.** ⭑ Fixed, and a MATLAB-free
control leg added (`F1/F2/F3`: every `bc_*` **used** is **declared** and **valued**) so the class
costs milliseconds instead of a three-minute MATLAB run.

**5.2 ⚠ THE FIRST NEGATIVE CONTROL MUTATED PRODUCTION.** To prove the generator refuses a default
it edited `dynare/aux/aux_consumption.mod` in place and restored it byte-identically. **It worked,
and it is still the wrong shape for a file the charter calls READ-ONLY.** The generator now takes
a `DD_TWIN_SAT_FILE` override and the control points it at a **temp copy**; production is never
written. Verified `git diff dynare/` empty.

**5.3 ⚠ A CONTROL THAT FAILED ON COLUMN ALIGNMENT.** `nc_m4b_control.py`'s `STATE`-map legs matched
a literal single space and failed on aligned entries. **A control that fails on whitespace is
testing the wrong thing**; made regex-based.

**5.4 ⛔ AN INSTRUMENT DEFECT IN `run_step.sh`, FOUND BY ITS OWN FALSE ALARM.** The battery's token
summary greps `dd_twin/${S}_*.log` for `ABORTED`. My earlier failed `prices` attempt was logged as
`M4B_pq_block.log` — **same tag prefix** — so the battery's summary printed `BLOCK ABORTED` while
**all seven battery logs had zero aborts** `[stated]`. It errs in the safe direction, but a token
that cries wolf trains you to ignore it. **Recorded, not fixed** (a `run_step.sh` change is its
own step). ⭑ Distinguishing it took one command; the report is the artefact, the log is the
evidence.

---

### 5.4b ⭑ CHECK T CAUGHT A SCOPE AMBIGUITY IN PROSE I WROTE TO FIX A STALE CLAIM
§5.1's block-report correction introduced the sentence *"they had no reader in the core"*. Check T
resolved `AU_PIBAR` and `AU_S_GAP`'s drivers **in the compiled JOINT model** — where both have
live laws and move — and flagged it. **The claim is about `belief_core_eqns.inc`'s own equations,
and the sentence did not say so.** ⭑ `consumption.mod:228-232` already records that this scope
must be written in rather than left to the reader (the §1.-173 belief-vs-live class), and I did
not do it. **Fixed AT THE SITE, not pinned away** — the pin exists for claims that are true and
unresolvable, not for ones that can simply be stated precisely. Check T back to PASS.

### 5.5 ✅ REPRODUCTION CONTROL
The chain was run **three times** on the landed tree (`M4B`; `M4C` after §5.1's block-report
correction; `M4D` after §5.4b's scope fix — both of which change an `fprintf` string and no
number). **Check B reproduced BIT-IDENTICALLY** — every block, every row, every ratio — with
**zero aborts** every time. That is STAGE B's own control, repeated, and it is what makes §0's
numbers a measurement rather than a single draw.

## §6 WHAT IS **NOT** DONE
1. ⛔ **B4 — `AU_S_GAP_LAG`'s live law — NAMED, NOT WRITTEN** (§4.1). It is now the highest-value
   remaining M4 item, and its motivation is **measured** rather than argued.
2. ⛔ **§2.1 (`dwelling`) still SCOPED, NOT WRITTEN** (`FINDINGS_M4_STEP_A.md` §6.1).
3. ⛔ **`piQ` remains `DATA`-blocked**, and its `alpha_pc_belief` leg unported — the disclosed
   source of `pibar_au`'s 1.01 (P4). ⚠ **It will hit the SAME provenance wall when the data
   question is answered**: `rho_piQ` is satellite-only too. The §0 ruling already covers it.
4. ⛔ **`tau_GST_gap` (4.84 % of `pQ_nm`) is untouched** and is not M4 work.
5. ⛔ **Neither `TOTALGAP` nor `INSIDE` re-pinned**, per driver §1. Check Z FAIL(32), identical to
   baseline.
6. ⛔ **Check X S4 NOT re-pinned.** The structural-zero count went **125 → 124** — it *improved*
   and is still far above the pin of 100. The debt predates M3 STAGE C and stays with the
   principal.
7. ⛔ **Checks U and W still FAIL**, both pre-existing (`FINDINGS_M4_STEP_A.md` §3.3).
8. ⛔ **§3.1–§3.4 of the driver untouched**; §3.5 closed at STEP A.

## §7 WHAT THIS DOCUMENT WITHDRAWS OR CORRECTS
1. **`DECISION_RULE_M4B.md` P7's first clause** — `TOTALGAP`/`INSIDE` did **not** move (§4).
   Recorded as a failed prediction, not rounded away. Its second clause held.
2. **`make_belief_core.py`'s `pi_m` BLOCKED reason** — withdrawn in the source with the correction
   beside it, not deleted.
3. **`belief_core_decl.inc`'s `fraction` label on the FX pair** — wrong, and it was one equation
   away from being a live 100× error (§2).
4. **`prices.mod`'s four-omissions paragraph** and **`consumption.mod`'s three-states paragraph** —
   both marked `[superseded]` **in place** rather than deleted. ⭑ Both named their own ending
   condition and the condition ended; that is what a correctly-reasoned temporary omission looks
   like, and it is worth keeping visible next to a programme whose §0 is about omissions that
   were **not**.

## §8 GUARDS ON ONE TREE
`B` PASS · `S` PASS · `V` PASS · `C` **PASS (COVERAGE 26 → 27)** · `L` PASS · `R` PASS (after
adjudicating the two satellite-only names this step made live) · `T` PASS ·
⛔ `U` FAIL · ⛔ `W` FAIL · ⛔ `X` FAIL(2) · `Y` 1 hit · ⛔ `Z` FAIL(32).
**Every failure is PRE-EXISTING and none was worsened; Check X's S4 count improved.** Twin object:
`endo 156 (aux 54) | exo 60 | param 440 | mod_sha1 2abd4192e0e6`.

## §9 NON-NEGOTIABLES OBSERVED
Production (`dynare/`) READ-ONLY and never run — and after §5.2, never **written**, verified. No
re-estimation. No object substituted for a missing one. Neither ratchet re-pinned. Claims marked
`[stated]` / `[inferred]`. A failed prediction and three of my own mistakes reported as
prominently as the result. **Nothing committed, pushed, branched or stashed; the tree is dirty.**
