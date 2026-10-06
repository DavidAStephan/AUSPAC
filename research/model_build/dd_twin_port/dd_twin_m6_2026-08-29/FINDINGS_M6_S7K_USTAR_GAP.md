# FINDINGS — M6 STAGE 7 STEP K: `u_star_gap`, and the STRUCTURAL half of D1

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: e5a18608 (committed) | flags: REGIME=0 COMFX=0 OPS=0 | stamped retroactively 2026-08-29: this document was written in the same session as its step but predates the stamp discipline being applied to it; the model-sha1 is the one that was live throughout that session -->

<!-- twin: endo 285 (aux 64) / orig_endo 221 / exo 105 / param 648 | mod_sha1 571953893316 | repo-head: e4cc5365 + dirty | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

Successor to STEP J. The driver called this *"the single most valuable row in the closure"*.
Pre-registration `PREREG_M6_S7K_USTAR_GAP.md`. `dynare/` READ-ONLY.

---

## §1 ⭐⭐⭐ THE FINDING: D1's DEBT WAS HALF-DIAGNOSED, AND THE OTHER HALF INVERTS THE FIX

`shock_battery.m:169` has recorded the NAIRU debt for weeks as a **convention mismatch**:

> *"production's `u_star_gap` is AR(rho_ustar = 0.97) and STATIONARY; the twin's `AU_UBAR` is an
> exogenous LEVEL with no law at all. ARM B measures the size of that mismatch."*

That is correct, and it is **half** the story. The other half changes what the fix should be.

**Production's NAIRU reaches real activity through exactly one channel:**
```
au_pac.mod:2717   dln_emprate = -(u_star_gap - u_star_gap(-1)) / (100 - u_star_ss);
au_pac.mod:2711   dln_n_star_bar = dln_pop_bar + dln_emprate + dln_lfp_star + ...
au_pac.mod:2468   ln_N_eff = ln_N_eff(-1) + dln_pop_bar + dln_emprate + dln_lfp_star + dln_h_star + g_y;
```
**The twin's is** `log(1 - AU_UBAR/100)`, in `AU_NSTAR_L` and `AU_ELS_L`.

⭐⭐⭐ **THESE ARE THE SAME CHANNEL, AND THE STEP MEASURES IT RATHER THAN ASSERTING IT.** Control U3
computes `d log(1 − u/100)/du` at `u = u_star_ss = 4.5` and compares it to production's
`−1/(100 − u_star_ss)`: **relative difference 6.65e-10**. **Production LINEARISES the log at
`u_star_ss`; the twin takes the EXACT one.**

⇒ ⛔ **THE TRANSMISSION WAS NEVER THE GAP. THE PROCESS WAS.** And that inverts the obvious fix: the
natural reading of D1 — *"replace the twin's level formulation with production's growth
formulation"* — **would have been wrong twice over.** It would have **discarded a measured data
trend** and **swapped an exact log for a linearisation**, in the name of fidelity.

What the twin actually lacked is that production's NAIRU carries a **stationary AR(0.97) model
state** where the twin's is an **exogenous data trend with no law**.

---

## §2 WHAT LANDED — additive, and the data is kept

```
AU_USTAR_GAP = au_rho_ustar*AU_USTAR_GAP(-1) + res_AU_USTAR;   // production :2714 verbatim
AU_UBAR_EFF  = AU_UBAR + AU_USTAR_GAP;                          // ONE definition
AU_NAIRU_REP = au_u_star_ss + AU_USTAR_GAP;                     // production :2726, report-only
```
and **all three** NAIRU consumers — `AU_NSTAR_L`, `AU_ELS_L`, `AU_U` — now read `AU_UBAR_EFF`.

⭐ **`AU_UBAR_EFF` exists so the NAIRU has ONE definition.** Three separate
`AU_UBAR + AU_USTAR_GAP` expressions would be three places for a future edit to diverge — the
`au_wsav_tl` lesson from STEP G2, applied preventively.
⭐ **The data trend is kept.** `AU_UBAR` is untouched; the gap is *added*, is identically zero on
history, and so the baseline cannot move. **Control U2 asserts `AU_UBAR_EFF == AU_UBAR` on history to
1e-12 — that assertion IS the claim that this step cannot move WALL 1**, and it is cheaper to make
here than to discover in the pilot gate. Measured after: **WALL 1 worst 1.446e-08**, inside the 1e-6
wall.

---

## §3 ⛔⛔ WHAT THIS STEP DELIBERATELY DID **NOT** DO

**The shock arms are unchanged.** `shock_defs.m:34/37` still define the NAIRU shock on `AU_UBAR` —
ARM A a permanent level shift, ARM B its 0.97 decay (*"SENSITIVITY, NOT A WALL"*).

⭐ **ARM A's stated justification is now false.** It reads *"the twin's own convention for an
exogenous level, and the only one available without importing a production parameter"* — and a
production-faithful stationary alternative now exists.

⛔ **And the arms were still not changed, on purpose.** Changing the shock definition changes **what
the twin is scored on** for 13 `eps_ustar` legs. Improving a score by changing the test is the thing
ruled against at P67D. **This step lands the structure; the measurement of the mismatch, and any
change to the arms, is a separate step with the principal sighted.**

⭐ That separation is also what makes P2 a clean prediction rather than a hope: nothing fires
`res_AU_USTAR`, so nothing may move — and nothing did.

⛔ **The CIRCULARITY half of D1 is untouched and cannot be fixed here.** `shock_battery.m` calls it
*"production's defect as much as the twin's: potential output is defined off a gap that is itself
measured against potential."* This step closes the **convention** half only, and says so in the
`.mod`, the pin and the block report.

---

## §4 RESULTS — all six predictions held

| | before | after | |
|---|---|---|---|
| Check C **COVERAGE** | 101/377 | **103/377 = 27.3 %** | **P3 ✓** (`u_star_gap` + `nairu_rep`) |
| UNADJUDICATED | 177 | **175** | **P3 ✓** |
| legs changed / moved at all | — | **0 / 0** of 136 | **P2 ✓** |
| `TOTALGAP` / `INSIDE` | 99 / 12 | **99 / 12** | **P2 ✓** |
| Check B | unchanged | **unchanged** | **P4 ✓** |
| dimensions | 282 / 104 / 646 | **285 / 105 / 648** | **P5 ✓ exactly** |
| WALL 1 worst | — | **1.446e-08** (wall 1e-6) | **P6 ✓** |

⭐ **The whole token block is identical to the previous sealed run except the dimensions line**, and
`mod_sha1` changed `43dc36895717 → 571953893316`, so the battery demonstrably ran on the changed
model.

## §5 GUARDS

`B / C / D / F / L / R / S / T / V / Y` **PASS**; `X` 2 OPEN (unchanged); `Z` FAIL (**36**,
unchanged, both headline ratchets at pin); `U` / `W` FAIL, untouched (STAGE 8d).
Production guards **PASS** — `dynare/` never touched.
⭐ `S02_overview.tex` corrected in the same change for the **fourth consecutive step**.

## §6 ⚠ ONE PROCESS NOTE — THE CONTROL CORRECTED ITSELF BEFORE THE EDIT

U4's negative control was drafted as *"`log(1 - AU_UBAR/100)` returns exactly 2"*. Run pre-edit it
returned **3** — the third being a **comment written at STEP I**. **Trap 22 for the fourth time this
session**, but for the first time caught *before* the edit rather than by an aborted block, because
the control was run as a measurement first and written into the pre-registration second.
⭐ Measured on code lines the NAIRU had **three** consumers, not two: `AU_NSTAR_L`, `AU_ELS_L` **and
`AU_U`**. Had U4 been written from the draft number, the rewire would have missed `AU_U` and a NAIRU
shock would have reached two of three places — a silent half-port.

## §7 WHAT IS **NOT** DONE

- ⛔ **8 useful one-hop rows and 24 inert ones remain.** `dln_c` (6 live twin readers) is now the
  most-read row left.
- ⛔ **The D1 shock arms, and the latent mining-companion divergence from STEP J**, both recorded and
  both unfixed.
- ⛔ **STAGE 8b/8c/8d/8e and STAGE 6 untouched.** Checks U and W still FAIL.
- ⚠ **Nothing committed.**

---

## §8 ⭐ THE SEAL

```
diff S7L2.done S7L3.done   (tag normalised)  ->  NO DIFFERENCE
```
All 7 legs of `S7L3` ran; the `.done` token (1787993955) beats `S7L3_pilot.log` (1787992840), rule 3;
the single `ABORTED` is the standing `PF BATTERY: ABORTED`, in both runs and added by neither.

**Fourth sealed pair of the session** (`S7I4`/`S7I5`, `S7J6`/`S7J7`, `S7K2`/`S7K3`, `S7L2`/`S7L3`) —
**eight batteries**.

---

## §9 ⭐⭐⭐ CHECK T CAUGHT A PREMISE MY EDIT INVALIDATED — INCLUDING ONE IN THE PARITY HARNESS

The guard flagged **three standing comments** asserting `AU_ELS_L` and `AU_NSTAR_L` are
**"exogenous"**. Those were **true until this step and are now false**: both read `AU_UBAR_EFF`,
which carries the endogenous `AU_USTAR_GAP`.

⛔ **One of the three is in `parity/phase_attribution.m`, and it was load-bearing prose:**

> *"AU_NSTAR_L is exogenous, so it differences to zero between the two runs and the employment term
> is carried entirely by log(AU_N). **It is written out anyway, because a term dropped for being
> zero in THIS experiment is a term nobody checks in the next.**"*

⭐⭐ **THE HARNESS IS UNAFFECTED, AND THE REASON IS THE SECOND SENTENCE.** Whoever wrote that note
computed `dns` explicitly rather than dropping it — precisely so that a future step could break the
zero without breaking the attribution. **This step is that future step.** The conclusion still holds
(`AU_USTAR_GAP` is zero on history and no certified shock fires `res_AU_USTAR`) but it now holds for
a **numerical** reason where it used to hold for a **structural** one, and the day a NAIRU shock
joins the certified set `dns` stops being zero. All three comments were corrected to say that, and
the four resulting detections are pinned `SUPERSEDED` — they quote the old claim in order to
withdraw it.

⭐ **This is the guard doing the job it was built for**: an edit three files away silently
invalidated a stated premise, and nothing else in the battery would have noticed.
