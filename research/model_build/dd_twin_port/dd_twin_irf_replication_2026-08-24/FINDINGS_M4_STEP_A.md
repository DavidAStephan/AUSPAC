# FINDINGS — M4 STEP A: THE `eps_s/consumption_pct` INVERSION IS DIAGNOSED, AND M3's OWN MILESTONE IS THE REPAIR

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-joint-sha1: c590c18f26ec | repo-head: 5b3065d7 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Executes `research/model_build/dd_twin_port/WORKFLOW_dd_twin_M4_LABOUR_NOMINAL_FX.md` **§2.2b** under
`WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md`. Pre-registered in `DECISION_RULE_M4A.md` **before any
edit**, with its controls. Production READ-ONLY, never run. **Nothing was landed; the tree
carries the probe and these documents only.**

---

## §0 THE HEADLINE

⭑⭑⭑ **THE INVERSION IS ENTIRELY ONE NUMBER: the consumption expectation's loading on
`AU_Y_GAP`.** Measured, ten variants, each a patch of the *generated* joint model's h literals
with the battery's own machinery reading the leg:

| variant | peak | @Q | move vs V0 |
|---|---:|---:|---:|
| certificate | −0.295370 | 6 | — |
| baseline `5b3065d7` *(reference only)* | −0.659989 | 10 | — |
| **V0** — the landed M3 STAGE C tree | **+0.615133** | **32** | 0 |
| `VC_frozen` — zero the three FROZEN states' h | +0.615181 | 32 | **+0.000048** |
| `VR_AU_QM_GAP` / `AU_YHAT_US` / `AU_DPCOM` | +0.6151.. | 32 | ≤ 3.2e−5 |
| `VR_AU_PI_GAP` | +0.615977 | 32 | +0.000844 |
| `VR_AU_U_GAP` | +0.613760 | 32 | −0.001373 |
| `VR_AU_I_GAP` | +0.625446 | 32 | +0.010313 |
| ⭑ **`VR_AU_Y_GAP`** — restore *that one state's* h | ⭑ **−0.666776** | **10** | ⭑ **−1.281910** |
| **`VH_all`** — restore the WHOLE h-vector | **−0.663914** | **10** | −1.279048 |
| ⭑⭑⭑ **`VX_reroute`** — keep M3's h, REROUTE the frozen loadings | ⭑⭑⭑ **−0.656157** | **10** | −1.271290 |

⇒ **`AU_Y_GAP` alone carries 1.281910 / 1.279048 = 100.2 % of the total move.** Every other
state in the vector is between 2.4e−5 and 0.8 % of it. Additivity ratio **0.995**.

⭑⭑⭑ **AND THE CONSTRUCTIVE RESULT, WHICH IS THE ONE THAT MATTERS: `VX_reroute` restores the
sign, the peak quarter and 99.4 % of the baseline magnitude WITHOUT UN-PORTING ANYTHING.** It
keeps M3 STAGE C's faithful h-vector and merely routes the three frozen states' loadings onto the
aggregate gap the twin can actually move. ⇒ **the inversion is not a defect in M3 STAGE C's
belief-side port. It is the ABSENCE OF THE LIVE SECTOR GAPS — which is M3's own milestone.**

⛔ **AND ONE CONTROL FAILED AS I WROTE IT. §4 is that, in full, and it is my error.**

---

## §1 ⭑⭑⭑ THE MECHANISM, ESTABLISHED RATHER THAN ASSERTED

**1. In the SIMULATED model, M3 STAGE C changed exactly two things** `[stated: git diff HEAD --
dd_twin/model/consumption_joint.mod]`. Everything that is neither a comment nor an `h_pac_*`
literal is six lines: the retirement of `w_qn_c_sum`, and C6b's `a_yh_y*w_qn_c_sum → a_yh_y` in
`AU_YH_RATIO`. `FINDINGS_M3_STAGE_C.md` §7.5 measured the inversion on **C1–C5 alone**, before
C6b existed ⇒ **the h-vector was the only channel left**, and h is a set of editable literals.
**That is what made this probe cheap: no re-mint, no block run, no battery.**

**2. What the h-vector did** `[stated: Check B's own `twin EFF`, HEAD vs now]`:

| | Δ effective h | joint-model status |
|---|---:|---|
| `AU_Y_GAP` | **−0.012766** | endogenous — **moves** |
| `AU_YHAT_DW_GAP` + `AU_YHAT_NMK_GAP` + `AU_G_GAP` | **+0.010702** | ⛔ **`varexo` — FROZEN** |
| `AU_QM_GAP` + `AU_YHAT_US` + `AU_DPCOM` | +0.005288 | endogenous |
| `AU_U_GAP`, `AU_I_GAP`, `AU_PI_GAP` | −0.001196 | endogenous |

⇒ **84 % of what the moving state lost went to states that cannot move.**

**3. A frozen state contributes EXACTLY ZERO to an IRF, and that is now MEASURED, not argued.**
The probe records `max|shocked − unshocked|` over the three `varexo` states in **every** variant:
**0.000e+00, all ten** `[stated]`. Their h cancels in the difference exactly.

**4. ⭑⭑⭑ AND PRODUCTION DOES NOT DO THIS — THE DECISIVE FACT, AND IT IS ONE LINE.**
`au_pac.mod:2127`, `pac_expectation_pac_c`, multiplies the **LIVE, ENDOGENOUS** gaps:

```
... + h_pac_c_var_yhat_nmk_gap_lag_1*yhat_nmk_gap(-1)
    + h_pac_c_var_yhat_dw_gap_lag_1*yhat_dw_gap(-1)
    + h_pac_c_var_g_gap_lag_1*g_dem_gap(-1) + ...
```

**not** the insulated `b_*` copies. The `b_*` block only *mints* the frozen h — that is what
"insulated" means. And all three are endogenous in production `[stated: model_facts.py]`:
`yhat_nmk_gap` **#71**, `yhat_dw_gap` **#72**, `g_dem_gap` **#262** (`au_pac.mod:2645`).

⭑ **So the port is faithful on the belief side and unfaithful on the live side, and the two are
the same event seen from opposite ends.** M3 STAGE C made the twin's h-vector match production's.
Production applies that vector to states that move. The twin applies it to states that are
`varexo`. **A change that made the COEFFICIENTS more like production's made the TRANSMISSION less
like production's**, and the leg is where that showed.

### 1.1 ⛔ WHAT THIS MEANS FOR THE ADJUDICATION §7.5 LEFT TO THE PRINCIPAL
`FINDINGS_M3_STAGE_C.md` put the case for landing C1–C5 anyway on *"reverting a verified port to
protect one IRF leg is tuning to a scoreboard"*. **That case is now stronger, and it no longer
rests on a principle alone**: `VX_reroute` shows the port is not what breaks the leg, and the
thing that breaks it is a **named, already-scheduled milestone**. ⇒ **Do not revert C1–C5. Do not
revert the h.** The repair is to endogenise the three states.

---

## §2 ⭑ WHAT THE REPAIR IS, AND WHAT `VX_reroute` DOES AND DOES NOT SAY

**The repair is M3's own §6 item 2** — the quasi-industries (`yhat_nmk_gap`, `yhat_dw_gap`; the
content of the withdrawn `PD-1`) — **plus `g_dem_gap`**, which is fiscal, not an industry, and
which no milestone currently names. ⚠ **That third one is a gap in the programme's own work-list
and is recorded here as such.**

⛔ **`VX_reroute` IS A BOUND, NOT A FORECAST, and it is labelled so in the probe itself.** It
assumes the three sector gaps would move **one-for-one with the aggregate gap**, which they would
not. It brackets the repair. What it establishes is the *direction and the order of magnitude*:
restoring transmission — not coefficients — recovers the leg.
⛔ **UNITS, checked rather than assumed:** `AU_Y_GAP`, `AU_YHAT_NMK_GAP`, `AU_YHAT_DW_GAP` and
`AU_G_GAP` are **all `fraction`** (`belief_core_decl.inc`), so the rerouted loadings are
commensurate and the sum carries **no bridge**. A `/100` anywhere in it would be the repo's
documented 100× class.

---

## §3 ⛔ THREE CORRECTIONS TO THE DRIVER AND TO `FINDINGS_M3_STAGE_C.md`

**3.1 `AU_S_GAP_LAG` IS NOT ONE OF THE SIX NEWLY-LOADED STATES.** Both documents say *"**four** of
the six states `c`'s expectation newly loads … are `varexo`"*, naming
`AU_YHAT_NMK_GAP, AU_YHAT_DW_GAP, AU_G_GAP, AU_S_GAP_LAG`. `DECISION_RULE_M3C.md` §2 deliberately
excluded `AU_S_GAP`/`AU_S_GAP_LAG`/`AU_PIBAR` from `c`'s eleven core states, and the compiled
model agrees — **there is no `h_pac_consumption_*_var_AU_S_GAP_LAG_*` parameter at all**
`[stated]`. The six are `AU_QM_GAP, AU_YHAT_NMK_GAP, AU_YHAT_DW_GAP, AU_G_GAP, AU_YHAT_US,
AU_DPCOM`, and **three, not four, are frozen.** The seven-candidate total survives; its
composition does not.

**3.2 THE REASON GIVEN FOR EXCLUDING THE FROZEN STATES IS TOO STRONG, THOUGH THE LIST IS RIGHT.**
*"they cannot contribute to an IRF difference at all — they are excluded by construction"* holds
for a frozen state's **own** loading. It does not follow that adding one to the companion is
IRF-neutral: `AU_YHAT_NMK_GAP`'s core law reads `AU_Y_GAP(-1)` (`belief_core_eqns.inc`), so its
presence opens new two-step paths **from a state that does move** and changes h **on `AU_Y_GAP`**
— which the bisection then measures as the entire effect. The argument and the conclusion pointed
in opposite directions and happened to name the same list.

**3.3 ⛔⛔ THE GUARD SET IS TWELVE, NOT TEN — `U` AND `W` ARE ALSO FAILING AND ALSO UNREPORTED.**
The driver's §3.4b says *"add X to the guard list you report, whatever else you do"*, because
Check X had been failing unreported for two sessions. **Running every MATLAB-free guard rather
than the listed set finds two more in exactly that position:**

* **Check U** (`check_twin_irf.py`) — FAIL: stale IRF/dimension claims in `dd_twin/README.md`,
  `S02_overview.tex`, `S11_properties.tex`, `FINDINGS_P40_P44.md`.
* **Check W** (`check_frozen_parity.py`) — FAIL: four frozen parity reports drift from their
  sealed copies, each with a **verdict-token** change.

**Both PRE-EXISTING, and measured rather than assumed** `[stated]`: re-run on a clean
`git archive HEAD` extract, both fail there with the same items. This step neither creates nor
fixes them. ⭑ **The lesson §3.4b drew is right and was under-applied: the fix is not to add X to
the list, it is to stop reading from a list.**

---

## §4 ⛔⛔ THE CONTROL I GOT WRONG, REPORTED AS PROMINENTLY AS THE RESULT

**CONTROL 2 was pre-registered as "`VC_frozen` must be BIT-IDENTICAL to V0", and it FAILED.**
KILL-2 fired, and **the probe's final token still reads `KILL-2`** — the clause is deliberately
left unedited, because a kill clause rewritten once it fires is not a kill clause.

**What KILL-2 asserts:** *"the endo/exo classification is WRONG and the whole decomposition is
VOID."* **That assertion is refuted by measurement**, and by a diagnostic added specifically to
settle it rather than by argument:

| | measured |
|---|---|
| `max\|shocked − unshocked\|` over the three `varexo` states, **all ten variants** | **0.000e+00** |
| pass-1 normalisation base, all ten variants | **identical (1)** — not a rescaling artefact |
| `VC_frozen` move | **+4.799e−05** |
| the **same edit** on a **moving** state (`VR_AU_Y_GAP`) | **−1.281910** — a ratio of **26 712×** |

⇒ **the classification is right and my control's TOLERANCE was wrong. Bit-identity is a
LINEAR-model control.** Zeroing a term that is common to the shocked and unshocked runs shifts the
*level* both paths sit at, and the legs are **log** differences, so the *difference* of two paths
is not invariant to it. ⚠ **`shock_battery.m` prints "⚠ THE TWIN IS NONLINEAR" two lines above the
two-pass normalisation this probe copied verbatim, and I wrote a bit-identity control anyway.**

⭑ **The decomposition is not void.** But this is recorded as a **mis-specified control**, not as a
passing one, and the adjudication is appended to the report *beside* the kill token, never
replacing it.

### 4.1 ⚠⚠ AND A SECOND ERROR, CAUGHT BY `ps` AND BY NOTHING IN THE OUTPUT
The probe's first run **sat idle for 7 minutes at 0.0 % CPU**: `system('git show …')` from MATLAB
starts git's **PAGER**, which waits on a tty `-batch` never provides. The log was 125 bytes of
licence banner and **looked exactly like a slow Dynare compile**. It was caught by reading
`ps -o %cpu` — *nothing in the output said anything*. Fixed with `git --no-pager … > file
< /dev/null`. ⭑ **A hang and a long compile are indistinguishable from the log; the CPU number
separates them in one command.**

### 4.2 ⚠ AN AMENDMENT, DECLARED AS ONE
`VX_reroute` was **added after the bisection**, is not one of the pre-registered variants, and
scores nothing. It answers the question the bisection *raised*. Declared in the probe source and
here, on the `FINDINGS_M3_STAGE_C.md` §6.2 precedent.

---

## §5 RESULT AGAINST THE PRE-REGISTRATION

| # | prediction | outcome |
|---|---|---|
| **P1** | V0 = +0.615133 @Q32 | ✅ **exactly** — the probe reproduces the battery, so it is decomposing the battery's own leg |
| **P2** | `VC_frozen` bit-identical to V0 | ⛔ **FAILED — see §4.** Moved +4.8e−5 |
| **P3** ⭑ | `VH_all` right-signed | ✅ **−0.663914 @Q10** |
| **P4** ⭑ | `VR_AU_Y_GAP` **alone** flips the sign | ✅ **−0.666776 @Q10** — and it is 100.2 % of the whole move |
| **P5** | no other single-state variant flips | ✅ none; largest other move 0.8 % of `AU_Y_GAP`'s |
| **P6** | roughly additive, within ~20 % | ✅ **ratio 0.995** |
| CONTROL 1 | reproduces the battery | ✅ |
| CONTROL 2 | frozen h cancels exactly | ⛔ **FAILED as written** (§4) |
| CONTROL 3 | the same edit on a moving state fires | ✅ **−1.28**, so CONTROL 2's null is not a broken patcher |
| CONTROL 4 | every patched literal asserted against compiled `M_.params` | ✅ |
| RESTORE | `consumption_joint.mod` byte-identical afterwards | ✅ **asserted in the report and re-checked in the shell** |

---

## §6 ⭑ TWO SCOPING FINDINGS ON THE REST OF M4, NEITHER IMPLEMENTED

### 6.1 ⛔ §2.1 (`dwelling`) — THE DRIVER NAMES THE WRONG OBJECT, AND THE REPAIR CHANGES SHAPE
The driver says *"`w_qn_nmk + w_qn_dw = 0.2777` of dwelling's **live income elasticity** is
multiplied by states that do not move."* **Dwelling's live income elasticity is not there**
`[stated: consumption_joint.mod:1164]`:

```
AU_IH_TARGET = AU_IH_O + AU_I_GAP*a_ih_uc_w + AU_HD_GAP*a_ih_hd_w;   // the LIVE target
```

The live target **does not read `AU_IH_HAT` at all**. Dwelling's live income leg is
`AU_IH_O = au_dwl_tar_const + au_dwl_scale*AU_ELS_L(-1)` — production's `ln_Leff_cyc(-1)*a_ih_y`,
already ported at §1.-77. **`AU_IH_HAT`'s only readers in the whole joint model are the two
expectation expressions** `pe_ih_o` (loading **0**) and `pe_ih_hat` (loading **0.3295**)
`[stated: every occurrence in consumption_joint.mod checked]`.

⇒ The defect is real but is **one step over**: `AU_IH_HAT` is an endogenous equation running the
**belief** four-sector law, and 27.8 % of *its* income elasticity multiplies frozen states —
attenuating `AU_IH_HAT`, hence `pe_ih_hat`, hence the host. **Same class as `c`'s, and by §1 it is
the SAME ROOT CAUSE**: the twin cannot move `AU_YHAT_NMK_GAP`/`AU_YHAT_DW_GAP`.

⚠ **The driver's `AU_ELS_L` warning is real and now has an answer.** Production's live `ih_hat`
(`au_pac.mod:2192`) reads `ln_Leff_cyc(-1)*a_ih_y`, and the twin has **already assigned that leg
to `AU_IH_O`**. So a ported `AU_IH_HAT_LIVE` **must not read `AU_ELS_L`** — the host would
otherwise carry the labour trend twice, once through `pe_ih_o` and once through
`au_ih_hat_w*pe_ih_hat`. **That is a specification decision about how production's single
`ih_hat` maps onto the twin's two objects, and it needs its own pre-registration and its own
measurement. It is NOT written here.**
⭑ **And by §1 it should probably not be written FIRST**: if the three states become endogenous,
the routing stops being a defect on its own terms.

### 6.2 ⛔⛔ §2.3 (`pi_m`) — THE BLOCKER IS **PROVENANCE**, NOT THE IMPORT-PRICE BLOCK
`make_belief_core.py`'s `BLOCKED` row reads: `pi_m — M4 — the import-price block (au_pac.mod:3056
is a two-way weighted composite)`. **`au_pac.mod:3056` is the LIVE law. The core is generated from
the BELIEF block, and the belief law is simple** `[stated: aux_consumption.mod:216]`:

```
pi_m = rho_pm*pi_m(-1) + (1-rho_pm)*pi_ss_au + b_pm_s_belief*(s_gap(-1) - s_gap_lag(-1)) + eps_pi_m
```

Every state it reads — `AU_S_GAP`, `AU_S_GAP_LAG` — is **already in the core**, and `pi_ss_au` is
compiled. ⭑ **This is precisely the classification error M3 STAGE B already corrected for
`b_yhat_nmk_gap`/`b_yhat_dw_gap`**, whose BLOCKED rows the generator's own comment says were
withdrawn because *"the BELIEF laws read NEITHER … constructible with ZERO new data"*. **It is the
driver's own trap §6.8** — *classify from the equation the instrument reads, not from the other
law* — **live in the generator, in a row nobody re-read.**

⛔ **THE ACTUAL BLOCKER, and it is a different and harder thing** `[stated: model_object.json]`:

| coefficient | in the compiled model? |
|---|---|
| `pi_ss_au` | ✅ 0.625 |
| `beta_pc_m_belief` (the loading **onto** `pi_m`) | ✅ 0.0193 |
| ⛔ **`rho_pm`** | **ABSENT** |
| ⛔ **`b_pm_s_belief`** | **ABSENT** |
| ⛔ `rho_piQ` (the same wall awaits `piQ`) | **ABSENT** |

`rho_pcom`, declared on the *same satellite line*, **is** compiled. ⇒ production's `au_pac.mod`
carries companion copies for exactly the states the core already emits; for the two blocked ones
it carries the **loading onto** them but **not their own laws**. **So `pi_m` cannot be emitted
under the generator's own stated PROVENANCE RULE** (*"every coefficient is read from
`model_object.json` … the generator ERRORS if a parameter is missing rather than emitting a
default"*).

⚠⚠ **AND A DERIVATION RULE CANNOT SUBSTITUTE FOR READING THEM.** `b_pm_s_belief = 54.9`, and its
own comment derives it as `b_sr_pm × 100`; the compiled `b_sr_pm = 0.5494`, so the derivation gives
**54.94** `[stated]`. **A twin that derived the value would not reproduce production's own
companion**, and Check B would read the `pi_m` ratio as ≠ 1.00. ⭑ `rho_pm = 0.2230` does match the
compiled `rho_pm_ne = 0.223` — **one of the two is recoverable and one is not.**

⚠ **Nothing guards either number.** Check N PASSes and **never mentions `rho_pm`,
`b_pm_s_belief` or `rho_piQ`** `[stated: its output grepped]` — S1 compares **shared** names, and
these are satellite-only by construction. **That is Check N's stated limit firing in a new place.**

⇒ **The decision M4 actually needs from the principal is:** may
`dynare/aux/aux_consumption.mod` be a **second read-only authority for companion coefficients**?
⭑ **The case for yes:** it is production, it is read-only, and `make_belief_core.py` **already
reads it for every equation it emits, cited line by line** — extending it to two values from the
same file is consistent, not novel. ⭑ **The case is completable rather than open-ended, because
the acceptance test already exists and is end-to-end:** production's own frozen
`h_pac_*_var_pi_m_*` literals. If the twin mints `pi_m` from the satellite values and Check B
reads ratio ≈ 1.00 on `pi_m`, **both coefficients are validated against the compiled model at
once** — a self-asserting instrument of exactly the kind CLAUDE.md prescribes.
⭑ **The prize, if it lands:** `pQ_nm`'s `s_gap_lag` 3.46 % + `s_gap` 2.84 % + `pibar_au` 0.19 % +
`pi_m` 0.11 % = **6.60 pp**, taking `pQ_nm` from 88.55 % to a ceiling of **95.15 %** — leaving
`tau_GST_gap` (4.84 %) as its only remaining gap, **which is NOT M4 work** and which the driver's
§0 does not name.
⭑ **And it is directly relevant to THIS leg**: production's consumption expectation loads
`s_gap(-1)` **and** `s_gap(-2)` directly (`au_pac.mod:2127`). On an **FX** shock those are the
states that respond on impact, and the twin's `c` carries neither.

---

## §7 WHAT IS **NOT** DONE
1. ⛔ **Nothing was landed.** No model source changed. `consumption_joint.mod` is byte-identical
   to the pre-probe file (asserted in the report and re-checked in the shell).
2. ⛔ **The leg is NOT fixed.** It is diagnosed, attributed to a single number, and the repair is
   named. `TOTALGAP`, `INSIDE`, `DEFECT` and Check Z are **untouched and unmoved**, and neither
   ratchet was re-pinned (driver §1).
3. ⛔ **§2.1 (`dwelling`) is SCOPED, NOT WRITTEN** — §6.1, including the resolution of the
   `AU_ELS_L` double-count the driver flagged.
4. ⛔ **§2.2 (Check B's `STATE` map) is untouched** — it was to land *with* §2.3, and §2.3 needs a
   ruling (§6.2).
5. ⛔ **§2.3 (`pi_m`) is SCOPED, NOT WRITTEN** — §6.2. The BLOCKED row's *reason* is wrong and the
   *real* blocker needs a decision on satellite provenance.
6. ⛔ **§3.1–§3.5 not addressed** (`c`'s `AU_PI_GAP` 0.27×; the 1.28× uniform factor; the stale
   twin-object stamp; Check Y's `fiscal.m:36`; the `PORT_SPEC_c.md` `[superseded]` correction).
   ⚠ The stale stamp is **still live**: `twin_model_object.json` records
   `mod_sha1 f899da8b…` while the file it stamps hashes differently `[stated]`.
7. ⛔ **Check X's S4 pin was NOT raised** and Checks U/W were NOT fixed — all pre-existing.

## §8 WHAT THIS DOCUMENT WITHDRAWS OR CORRECTS
1. **`DECISION_RULE_M4A.md` CONTROL 2 / KILL-2** — the clause is sound as a *test* and **wrong as
   a tolerance**; its stated conclusion is refuted by measurement (§4). The clause is left
   unedited in the probe and the adjudication sits beside it.
2. **The driver's and `FINDINGS_M3_STAGE_C.md` §7.5's `AU_S_GAP_LAG`** in the frozen list (§3.1),
   and their *"excluded by construction"* argument (§3.2).
3. **The driver's §2.1 object** — dwelling's *live income elasticity* is `AU_IH_O`, not
   `AU_IH_HAT` (§6.1).
4. **`make_belief_core.py`'s `pi_m` BLOCKED reason** — it cites the LIVE law for a row the
   generator builds from the BELIEF block (§6.2).

## §9 NON-NEGOTIABLES OBSERVED
Production (`dynare/`) READ-ONLY, never run — the probe patches only the **generated** twin joint
model and restores it. No re-estimation. No object substituted for a missing one. Neither ratchet
re-pinned. Claims marked `[stated]` / `[inferred]`. A failed control reported as prominently as
the result. **Nothing committed, pushed, branched or stashed; the tree is left dirty.**
