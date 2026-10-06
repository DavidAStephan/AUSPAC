# FINDINGS — M6 STAGE 7 STEP I: the first ONE-HOP batch (five INERT rows, three blocks)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: e5a18608 (committed) | flags: REGIME=0 COMFX=0 OPS=0 | stamped retroactively 2026-08-29: this document was written in the same session as its step but predates the stamp discipline being applied to it; the model-sha1 is the one that was live throughout that session -->

<!-- twin: endo 281 (aux 64) / orig_endo 217 / exo 103 / param 644 | mod_sha1 c0b16dc359ac | repo-head: e4cc5365 + dirty | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

Successor to STEP G2 + STAGE 8a. Driver: `research/sessions_archive/NEXT_SESSION_PROMPT.md` step 1.
Pre-registration: `PREREG_M6_S7I_INERT_TRANCHE.md`, written before any edit. `dynare/` READ-ONLY.

---

## §1 HEADLINE — **EVERY PREDICTION HELD, INCLUDING THE ONE THAT PREDICTED NOTHING**

| | before | after | prediction |
|---|---|---|---|
| Check C **COVERAGE** | 94/377 = 24.9 % | **99/377 = 26.3 %** | **P3 ✓ exactly** |
| Check C UNADJUDICATED | 183 | **178** | **P3 ✓ exactly** |
| equivalence legs with a changed verdict | — | **0 of 136** | ⭐ **P2 ✓ exactly** |
| legs whose twin value or peak quarter moved **at all** | — | **0 of 136** | ⭐ **stronger than P2** |
| `TOTALGAP` / `INSIDE` | 99 / 12 | **99 / 12** | **P2 ✓** |
| Check B | 100.0 / 99.9 / 33-33 / 0 | **identical** | **P4 ✓** |
| dimensions | 276 / 64 / 100 / 639 | **281 / 64 / 103 / 644** | **P5 ✓ exactly** |

⭐⭐⭐ **THE ENTIRE TOKEN BLOCK IS IDENTICAL TO THE PREVIOUS SEALED RUN EXCEPT THE DIMENSIONS LINE.**

```
diff S7I5.done S7J6.done
<   endo 276 (aux 64) | exo 100 | param 639 | mod_sha1 9447e9f91115
>   endo 281 (aux 64) | exo 103 | param 644 | mod_sha1 c0b16dc359ac
```

⚠ **AND "NOTHING MOVED" IS TRAP 33 BEFORE IT IS A RESULT**, so it was checked rather than accepted.
The evidence that the battery genuinely ran on the *changed* model is in the diff itself: **`mod_sha1`
changed** (`9447e9f91115 → c0b16dc359ac`) and the counts moved by exactly the five equations, three
shocks and five parameters that were added. The model is demonstrably different and the IRFs are
demonstrably identical. ⭐ **That is what an inert port is supposed to look like, and it was predicted
in advance rather than explained afterwards.**

---

## §2 ⭐⭐⭐ THE SCOPING FINDING — **THE ONE-HOP CLOSURE ANSWERS THE WRONG QUESTION**

The driver's §3.1 (written by me, three hours earlier) orders the tranche by block and says of the
supply/potential batch: *"cheap AR(1)s and identities — **start here**"*. **Measured, that ordering
is wrong on value.**

Applying trap 25's reader test to all 36 available rows — *does any equation that exists in the twin
**today** read this row?*:

| | rows |
|---|---|
| ⭐ **USEFUL NOW** — a live twin equation could be wired to read it | **10** |
| ⛔ **INERT ON ARRIVAL** — nothing in the twin can read it until a later stage | **26** |

⭐ **The one-hop closure answers "is it PORTABLE", never "is it USEFUL", and those are different
questions** — the same distinction Check C draws between *a counterpart exists* and *fidelity is
achieved*, one level up. The driver's recommended first batch is almost entirely in the second
column, and **three of its six rows have readers that are exactly STAGE 8b's quasi-industries**.

⛔ **INERT IS NOT A REASON TO REFUSE**, and this step does not treat it as one. The charter is *port
production in full*, and `coverage_map_pin.txt` already carried **14** rows disclosed `INERT` and
ported anyway. It is a reason to **order** and to **disclose**.

⭐ **AND TAKING THE INERT ONES FIRST HAS A METHODOLOGICAL PAYOFF THAT THE USEFUL ONES CANNOT OFFER:
it makes "no leg moves" a FALSIFIABLE PREDICTION WITH A KILL CLAUSE.** A useful row moving legs is
uninformative about whether it moved them *correctly*; an inert row moving *any* leg would have
proved the reader test wrong. Zero of 136 is therefore evidence about the measurement, not just about
the port.

### Two rows from the driver's own batch were DEFERRED, with reasons

- ⛔ **`ln_pot_trend` / `ln_nmk_resid` → STAGE 8b.** **Their unit class is undetermined until their
  readers exist.** Production writes `ln_pot_trend = ln_pot_trend(-1) + g_y` with **`g_y = 0.75`
  %/q** (`supply.mod:342`'s own note: *"g_world = g_y = 0.75 is %/q"*), while the twin's log-levels
  are **plain logs** (`supply.mod:503` writes `au_g_y/100` against `log(AU_IH)`). Choosing 100× or 1×
  blind, with no reader to check it against, **manufactures a seam nothing can catch until 8b lands**
  — the class that cost this programme eight 100× factors at STEP G4.
- ⛔ **`u_star_gap` → its own step.** It is **half of the documented D1 "circular NAIRU" debt**.
  `shock_battery.m:169` already records the exact gap: *"production's `u_star_gap` is AR(rho_ustar =
  0.97) and STATIONARY; the twin's `AU_UBAR` is an exogenous LEVEL with no law at all. ARM B measures
  the size of that mismatch."* Porting it is a **live** change touching **13 `eps_ustar` equivalence
  legs** and **both arms of the shock battery's NAIRU definition**. It is not a cheap AR(1) and must
  not ride a batch. ⭐ It is also the single most valuable row identified this session.

---

## §3 WHAT LANDED

| production | `:line` | twin | block | note |
|---|---|---|---|---|
| `s_LB_firms` | `:2845` | `AU_S_LB_GAP` | `financial` | AR(1) + leverage leg, **deviation form** |
| `s_BBB` | `:2848` | `AU_S_BBB_GAP` | `financial` | same |
| `lfp_star_gap` | `:3450` | `AU_LFP_STAR_GAP` | `supply` | pure AR(0.97), **asserted zero on history** |
| `dln_h_star` | `:2720` | `AU_DLN_H_STAR` | `supply` | identity, **asserted zero on history** |
| `dln_n_3` | `:2749` | `AU_DLN_N3` | `employment` | identity, inert in production too |

**Coefficients READ from the compiled model, never typed:** `rho_LB_firms = 0.7997`,
`kappa_lev_LB = 0.0115`, `rho_BBB = 0.7611`, `kappa_lev_BBB = 0.0191`, `rho_lfpstar = 0.97`.

⭐ **WHAT THE FINANCIAL PAIR BUYS:** `s_LB_firms` and `s_BBB` were **two of the three** remaining
blockers on production's corporate credit chain, so `i_LB_firms` and `i_BBB` are now reachable.
⛔ **The third is not removed and will not be** — both read the `i_10y` **LEVEL**, the closed R-B3
ruling, so they will land `PARTIAL` when they land. Saying so now prevents the next session
scoping them as `PORT`.

⛔ **`dln_h_star` IS PORTED AS AN EQUATION AND DELIBERATELY NOT WIRED**, and the distinction is the
point. Its production reader `ln_N_eff` maps to `AU_ELS_L`, which **exists** — so the reader test
classes it USEFUL, not inert. But `AU_ELS_L = log(1-AU_UBAR/100) + AU_EFF_L + AU_LSUP_L` (verified in
the compiled joint model) and **`AU_LSUP_L` is already trend labour supply in HOURS**. Wiring it
would **double-count hours**. The equation lands; the wiring does not. This is the only row in the
batch that is inert *by choice* rather than by circumstance, and it is disclosed as such in three
places.

---

## §4 ⛔ MY OWN ERRORS, BOTH CAUGHT BY A RUN

### 4.1 ⭐⭐⭐ A CONTROL FIRED ON ITS OWN DOCUMENTATION — **TRAP 22, HIT A SECOND TIME IN ONE SESSION**

`supply.m`'s control I-C3 asserts the shadowed spelling `au_rho_lfpstar` never returns to
`supply.mod`. It **aborted the block** — on the **comment I wrote explaining why that spelling was
rejected**.

⭐ **This is trap 22 verbatim, and I wrote trap 22 into the driver three hours earlier**, after
STEP G2's control D4 fired on eighteen comment occurrences of `diff(`. Same session, same class,
second occurrence. The fix is the same one D4 got: strip comment lines before measuring.
**A control must be measured on CODE, not on the prose that describes it** — and knowing the rule is
demonstrably not the same as applying it.

### 4.2 ⛔ A MATLAB CLOSURE IS A SNAPSHOT, NOT A REFERENCE

`financial.m`'s first version reused STEP H's helper `h7s = @(nm) std(dbase.(nm)...)` to measure the
two new series. It aborted with `dseries::subsref: Unknown public method` **on names that were
demonstrably present in `dbase`**. Cause: the anonymous function **captures `dbase` by value at its
definition** (line ~353), which is *before* the new series are added at line ~415.
⭐ Worth recording as a general hazard: **in this codebase, helper closures defined near the top of a
block file cannot see anything a later step adds to `dbase`.**

### 4.3 ⚠ AND THE ABORT COUNTER CAUGHT BOTH, EXACTLY AS RULE 21 SAYS

Both aborts printed a **green report token** underneath (`FINANCIAL BLOCK: PORTED`,
`SUPPLY BLOCK: ...`) and a compiled joint model. **Line 2 of the block-check summary — the
`grep -c "BLOCK ABORTED"` count — was the only true line in each case.** That is now three
occurrences in two steps, and it is why rule 21 exists.

---

## §5 GUARDS

`B / C / D / F / L / R / S / T / V / Y` **PASS**. `X` 2 OPEN (unchanged: `S4:hpac_structural`
pre-existing, `S4:beta_ct` open by design). `Z` FAIL (**36**, unchanged — no new finding, and both
headline ratchets still AT their pins). `U` / `W` FAIL, untouched (STAGE 8d).
Production `E / I / J / M / N / P`, appendix B and 4.8 **PASS** — `dynare/` never touched.

⭐ **Check T caught four new claims of mine and all four are `SCOPED`, each verified against the
compiled joint model before pinning** — two about `AU_DLN_N3` (the sentence claims nothing *reads*
it, which is true at `consumption_joint.mod:1916`: 3 occurrences, all self; Check T's class D is
about *drivers*) and two about `AU_ELS_L` (the sentence claims it *already carries* `AU_LSUP_L`,
which the detector's own driver list confirms rather than contradicts).

⭐ **`documentation/rdp/sections/S02_overview.tex` corrected in the same commit for the SECOND
consecutive step.** The contrast with STEP G2 is recorded in the file because it is instructive:
**`orig_endo` moves when an AUTHOR adds an equation; `aux` moves when the PREPROCESSOR needs a lag
deeper than one already present.** STEP G2 added 0 equations and 1 aux (`AU_TR_H_REAL_GAP(-2)`);
STEP I added 5 equations and 0 aux (`AU_DLN_N2(-1)` minted none, because that lag already existed).

## §6 WHAT IS **NOT** DONE

- ⛔ **31 of the 36 one-hop rows remain** — 21 inert, 10 useful. The useful ten are listed in §2 and
  each needs its own pre-registration.
- ⛔ **STAGE 8b/8c/8d/8e and STAGE 6 untouched.** Check U and Check W still FAIL, unadjudicated.
- ⚠ **Nothing committed.** The tree is dirty and the human commits.

---

## §7 ⭐⭐⭐ THE SEAL — TWO FULL BATTERIES, TOKEN BLOCKS IDENTICAL APART FROM THE TAG

```
diff S7J6.done S7J7.done   (tag line normalised)  ->  NO DIFFERENCE
```

⚠ Checked, not accepted (trap 33): all **7** legs of `S7J7` produced logs; the `.done` token
(1787986973) beats `S7J7_pilot.log` (1787985866), which is rule 3; and the single `ABORTED` in
`S7J7_pf.log` is the standing `PF BATTERY: ABORTED`, one of Check W's three known regressions,
present in **both** runs and added by neither.

⭐ **Three consecutive seals now** (`S7I4`/`S7I5` for STEP G2, `S7J6`/`S7J7` for STEP I), and for
STEP I the seal carries extra weight: the step's whole claim is that **nothing moved**, so a second
run agreeing to the character is the difference between *"the model is inert here"* and *"the run
did not happen"*. The `mod_sha1` change between STEP G2 and STEP I (`9447e9f91115 → c0b16dc359ac`)
is what separates the two readings.
