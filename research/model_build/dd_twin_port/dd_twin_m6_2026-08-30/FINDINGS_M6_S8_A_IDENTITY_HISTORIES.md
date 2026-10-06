# FINDINGS — **ITEM A: CHECK H IS BUILT, VERIFIED AGAINST THE MODEL'S OWN ALGEBRA, AND PASSING.**
### And it found a tension nobody had put side by side: a compiled equation that forces `AU_PCOM_GAP` to **zero** while the data builder deliberately gives it variation.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: endo 304 (aux 64) | orig_endo 240 | exo 108 | param 663 | mod_sha1 23a8a7a13680 (UNCHANGED — item A writes no .mod and no .m) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30 -->

Pre-registration: `PREREG_M6_S8_A_IDENTITY_HISTORIES.md`. Driver: `NEW_SESSION_PROMPT.md` §3A.
**Delivered:** `dd_twin/aux/check_identity_histories.py` + `dd_twin/aux/identity_history_pin.txt`.
**Status: `CHECK H: PASS`, negative control `✅ FAILED as required`, guard baseline unmoved.**

---

## §1 ⛔ P1 FAILED, KILL CLAUSE 1 BOUND, AND THE CHECK WAS *NOT* SHIPPED ON P1

P1 predicted the in-memory D3 replay would reproduce three recorded residuals to two significant
figures. Measured:

| identity | replay | recorded (§1 of the D3 findings) | ratio |
|---|---|---|---|
| `AU_XDD` | **3.3094e-06** | 3.31e-06 | **1.000** ✓ |
| `AU_YHAT_DOM` | **2.6842e-04** | 2.68e-04 | **1.002** ✓ |
| `AU_B_H` | **2.6842e-04** | 4.70e-03 | **0.057** ✗ |

⛔ **`AU_B_H` is off by 17.5×, so P1 fails as written.** Kill clause 1 says a failing P1 means the
evaluator is not shipped.

**The cause, read from code rather than guessed.** `fiscal.m:127` is
`dlnC = log(E.AU_HH_COR(t)) - log(E.AU_HH_COR(t-1));` — and it sits **inside the SCC loop** that
solves `{b_G, tau_G, w_G}` in closed form and then computes `iH`, `tG` and finally `bH`
(`fiscal.m:118-163`). D3 re-pointed that line, so the recorded 4.70e-03 carries **second-round SCC
effects**, not just the direct consumption leg. The recorded number belongs to a **different
configuration** from the one the replay reconstructs.

⭑ **That is the same mechanism P2 pre-registered for `AU_Q_DIV_L`.** I predicted the contamination
for one row and not for the other; **the mechanism was right and my partition of the rows was
wrong.** P1 stands as failed — I am not re-labelling it after the fact.

### ⭐⭐ What was done instead, and it is strictly harder than P1
Rather than re-amend the stopping rule the moment it bound (trap 9), the check was gated on a
**new and more demanding test that depends on no recorded number at all**: for each of the six
identities, differentiate the compiled equation numerically with respect to `AU_DLN_C` and require
the coefficient to equal the **product of compiled parameter literals**, and the residual response
to equal `−c·rent` exactly.

| identity | c (numeric) | c (literal) | rel err on `Δres + c·rent` |
|---|---|---|---|
| `AU_XDD` | 0.00678095 | `au_xdd_c` 0.00678095 | 2.76e-14 |
| `AU_B_H` | −0.55 | `−au_w_c` −0.55 | 3.43e-14 |
| `AU_YHAT_DOM` | 0.55 | `au_w_c` 0.55 | 3.43e-14 |
| `AU_Q_DIV_L` | 0.55 | `au_w_c` 0.55 | 5.34e-13 |
| `AU_Q_NM_DEM_L` | 0.320976 | `au_w_c*au_m_cnr` 0.320976 | 2.72e-12 |
| `AU_Q_NMK_DEM_L` | 0.0708224 | `au_w_c*au_n_cnr` 0.0708224 | 6.71e-13 |

**All six exact.** A broken evaluator does not hit six independent compiled products.
⚠ **My first pass at this test labelled four of the six MISMATCH** — a 1e-18 *absolute* tolerance
applied to two *recursive accumulator* identities (`X = X(-1) + …`), where rounding necessarily
accumulates. The tolerance was the wrong instrument, not the evaluator. Trap 8's shape.

---

## §2 THE OTHER PREDICTIONS

* **P2 ✓** `AU_Q_DIV_L` under the replay is **2.684e-04**, not the recorded 5.38e-17 — the replay is
  live, so P1's two passes are not artefacts of an inert control.
* **P3 ✓ EXACTLY.** The seven split **3 HEAD / 3 ZIMIC / 1 CONVENTION**, as pre-registered.
* **P4 ✓ AND STRONGER THAN PREDICTED.** Predicted "at least 5 of 6". Measured **7** — the six
  consumers *and `AU_DLN_C` itself* (`consumption_joint.mod:1733`), whose own definition is also
  residual-free. ⭐ **So the check prints the ROOT CAUSE above its six consumers**, which is the one
  thing the three D3 pilot runs could not do.
* **P5 ✓** `mod_sha1 23a8a7a13680`, `param 663` unchanged; `git status` shows exactly two new files
  and no modified `.mod` or `.m`.

---

## §3 ⭐⭐⭐ WHAT THE CHECK FOUND ON A TREE THAT PASSES EVERY OTHER GUARD

129 of 143 residual-free equations are satisfied to machine precision (worst clean row 2.27e-13).
**Seven are not**, and none had ever been measured. Three classes:

**(a) HEAD — three rows, one observation each.** `AU_S_H_GAP`, `AU_YH_INC_AGG`, `AU_YH_DIS_REP`
each breach at *exactly* their first evaluable index and are at machine zero everywhere after
(tails 0.000e+00, 2.776e-17, 0.000e+00). ⭑ The pin asserts **the tail, not a magnitude**, so these
rows fail if they ever degrade anywhere but that one observation — a tighter ratchet than a ceiling.

**(b) ZIMIC — three targets whose histories encode the BLOCK law, not the joint one.** Proven from
values, not inferred: the histories satisfy their block equations to **2.20e-16** (`AU_IH_TARGET`
vs `dwelling.mod:402`) and **4.44e-16** (`AU_IB_NM_TARGET` vs `business_inv.mod:268`), because they
are built by `equation.evaluate` **inside the block's namespace** and can only ever encode the block
law. ⚠ **A record, not an absolution:** `AU_IB_NM_TARGET`'s wedge is **rel 1.49e-01** — the largest
in the model, and nobody owns it. It is written into the pin saying so.

**(c) CONVENTION — `AU_PCOM_GAP`, and this is the one worth reading twice.**
`consumption_joint.mod:1778` defines `AU_PCOM_GAP = AU_PCOM_L - AU_PCOM_BAR`. `build_dbase.m:868`
sets `AU_PCOM_BAR = AU_PCOM_L;  % history convention: bar = level (gap zero)`. **So the compiled
equation forces the gap to be identically zero on the history.** `mining.m:300-317` then builds a
*varying* `AU_PCOM_GAP` anyway — because *"PAC's NLS reads a series for every var_model"* — and
asserts `std > 0` or it *"would mint a loading of exactly zero"*, which is Check J's class.

⇒ **rel = 1.00: the residual IS the entire series.** Each half is individually justified and
documented in code; **nothing had ever put them side by side.** Recorded as `CONVENTION`, with both
citations, and explicitly *not* resolved here — it is a real tension and it belongs to whoever owns
the mining PAC estimator.

---

## §4 WHAT THE GUARD ASSERTS, AND ITS TWO STATED LIMITS

**H1** every evaluated residual-free identity satisfies its history, wall
`max(1e-10, 1e-11·scale)` — 440× above the worst clean row and 33× below D3's *smallest* breach.
**H2** no pinned row has degraded (HEAD asserts the tail; ZIMIC/CONVENTION/OPEN a ceiling, re-opening
at 2×). **H3** the not-evaluable set (14 PAC expectation objects) is ratcheted as a set.

⚠ **Limit 1 — it reads the JOINT model, not the blocks.** A ZIMIC row's block law is verified once,
by hand, and recorded in the pin; the check thereafter ratchets **magnitude**, it does not re-derive.
⚠ **Limit 2 — a residual below the wall says the history satisfies THIS equation.** Whether it is
the *right* equation is Check C's question, not this one.

⭑ The `.mod`-vs-dbase mtime gap is printed on every run, and warns only past 10 minutes:
`build_joint` runs seconds after the blocks, so a routine warning would be noise. Past that gap a
breach is more likely an **unreplicated edit (run-rule 8)** than a defect in the history, and the
check says so.

---

## §5 ⚠ MY OWN DEFECT, CAUGHT BEFORE IT PRODUCED A RESULT

The first parse keyed **every** equation to the empty string. `re.search(r"name='([^']*)'")` matched
inside **`blockname=''`** — short-inside-long, **trap 7's exact class, one day after that trap was
written down**, and in the tool built to catch exactly this kind of thing. Fixed with a lookbehind,
`(?<![A-Za-z_])name='`, and the lookbehind now carries a comment saying why it is load-bearing.
⭑ It surfaced only because the output was *read* rather than its exit code trusted — the worst 25
rows printed with a blank name column.

---

## §6 ➡ WHAT THIS BUYS THE NEXT STEP

Item B (D3, properly scoped: `AU_DLN_C`'s rent leg + six identity histories across three files) now
has a **two-second acceptance test on the exact failure mode that reverted it**, replacing a
20-minute pilot wall with no attribution. Run after rebuilding the dbase:

```
python3 dd_twin/aux/check_identity_histories.py          # must stay PASS
python3 dd_twin/aux/check_identity_histories.py --list   # every row, worst first
```

⭑ And the negative control is **the D3 case itself**, so the guard is regression-tested against the
real defect rather than a synthetic one. ⛔ Once D3 lands, `--negative` must be re-pointed: replaying
D3 on a dbase that already carries it is a no-op. **That is a live obligation on item B**, written
here so it is not discovered by a silently-passing control.
