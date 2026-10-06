# ADDENDUM to PREREG_PHASE_C2_PI_M_FLIP.md — THE §3.3 REORDERING, AND TWO CORRECTIONS

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->
<!-- twin BEFORE (measured, battery C2R): endo 345 (aux 67) | exo 119 | param 701 | mod_sha1 8e8a1d545158 | coverage 137/377 -->

⛔ **ADDENDUM, NOT AN EDIT.** The parent prereg's §0–§6 stand as written and as falsified. This
records what battery `C2A` refuted, what I measured before touching a line, and the two places
where a claim I inherited did **not** survive that measurement.

---

## §A1 THE STARTING STATE WAS NOT WHAT THE DRIVER SAID — AND IT IS NOW MEASURED

`workflow_sep2.md` §1 asserts *"battery **C2R**, 0 ABORTS. PILOT ALL PASS"* and cites
`dd_twin/C2R.done`. **At session start that file did not exist**: `run_step.sh C2R` (PID 59474)
was **still running**, started 07:44:06. The row was a **prediction written before its own
instrument finished** — the exact class §1 warns about two lines above it. `[stated]`

**Now measured, and it happens to be true.** C2R completed 08:01. The §5 token diff against
`C1B` — the battery that landed STEP 1 — is **two lines, both of them the tag**:

```
1c1   < == C1B TOKENS ==      > == C2R TOKENS ==
35c35 < == C1B GUARD SWEEP …  > == C2R GUARD SWEEP …
```

⇒ every report token and every guard verdict is **byte-identical** to the landed STEP 1 state.
`endo 345 | exo 119 | param 701 | mod_sha1 8e8a1d545158`, `PILOT GATE: ALL PASS`, coverage
`137/377`, `TOTALGAP 100 / INSIDE 11`, `Z` 28, `X` 1 OPEN (`S4:beta_ct`), `W` FAIL by design.
**The C2A revert restored the green state exactly** — the one condition §6 says must hold for the
ladder to continue. `[stated]`

⚠ **The "C2R restore commit" in §1 does not exist.** HEAD is `b3f98b4e` and the tree is **dirty**
(the C2R reports). Not a defect — the human commits — but §1's "tree CLEAN and pushed" is false.

---

## §A2 ⭐⭐⭐ THE DESIGN CHANGE — WHY THE HISTORY MOVES AND THE EQUATION DOES NOT

Parent prereg §3 put **both** the equation and the history in `imports.m`. `C2A` measured the
consequence: `WALL 1 replication worst = 2.941e-01 on AU_PI_GAP`, `PILOT GATE: FAIL`, reverted on
kill clause 1. Cause (driver §3.2, re-verified here against the source): `prices.m:328` captures
`Mp = dbase.AU_PI_M.data` **once**, and `:492` / `:781` / `:1660` build `AU_PI_IB`, `AU_P_M_L` and
the fitted CPI residual from it. `imports.m` runs at PILOT step **7e**, after all of them.

**⇒ THE EQUATION STAYS IN `imports.mod`** (parent §1.2 — the `belief_core_eqns.inc` collision is
real and `AU_PIBAR` is the precedent). **ONLY THE HISTORY MOVES, into `prices.m`.**

---

## §A3 ⛔⛔ THE BASE SHIFTS BY ONE QUARTER. MEASURED, NOT ASSUMED — §8.2's CLASS

The driver's §3.3 tripwire ("`finc`, `i0c` and every loop range shift") is **real**, and this is
the number it turns on. Measured read-only off `dbase_updated.mat` (no MATLAB, no trap-63 risk):

| | index | quarter |
|---|---|---|
| `i0c` — first finite `AU_PI_M` (retiring) **&** `AU_PIBAR` | **0** | 1993Q1 |
| `i0m` — first finite `AU_PI_M_NE` (STEP 1's `finpm`) | **1** | 1993Q2 |
| `i0n` — first finite **composite** & `AU_PIBAR` | **1** | 1993Q2 |

The retiring series is finite in **all 133** quarters; the composite is NaN at **exactly two** —
index 0 (STEP 1's `finpm` seed step) and index 132 / 2026Q1 (`AU_PQ_NM`'s terminal NaN,
`prices.m:355`). That is STEP 1's §8.4 fix working as designed, not a defect. `[stated]`

**Two consequences, both forced:**

1. ⛔ **STAGE A's launch mask CANNOT keep reading `AU_PI_M`** — after the flip `AU_PI_M` is a
   *downstream* object of this block, so defining the block's start index from it is circular.
   `finc` is re-defined as `isfinite(Bq)` — `AU_PIBAR` is the only percent anchor STAGE A needs
   besides `dpq`. Because `Bq` is finite in all 133 quarters this leaves `i0c = 0`, so **STAGE A's
   histories are bit-identical**. New control **C2-C8** asserts that equality against the old
   definition, and can be SEEN TO FAIL.
2. ⛔⛔ **The moved `pml` / `pibstar` / `pib` / `pibl` recursion seeds at `i0n = 1`, not 0** — and
   at index 1 `pqnml(1) ≠ 0`, so a launch-zero `pibl` would put `au_pib_wq*pqnml(1) ≠ 0` into the
   ECM at its own launch date. **That is battery PHB1's abort verbatim** (§8.2/§8.3). ⇒ `pibl` is
   seeded **`pibl(1:i0n) = pibstar(i0n)`**, the ECM-ZERO-AT-LAUNCH convention STEP 1 already used
   for `pmnel`/`pmel`. Control **A-C2** is re-pointed to `i0n` and still asserts an exact zero.

⚠ **`AU_P_IB_L`'s base therefore changes** from launch-zero to ECM-zero. That is §8.3's rule
("an equation carrying an ECM term needs the base that puts its TARGET right, which is not its
family's"), applied to the one object in this family that carries an ECM term.

---

## §A4 ⛔⛔ CORRECTION — CONTROL **C2-C3** IS WITHDRAWN. IT WAS A CHERRY-PICKED WINDOW

Parent §2 and driver §3.0(4) both assert *"the composite's tail mean is **+0.6456** against
`pi_ss_au = 0.625`"*, and parent control **C2-C3** turns it into a pass/fail. **Re-measured across
windows, the number is an artefact of choosing 20 quarters:**

| window | last 8 | 12 | 16 | **20** | 24 | 28 | 40 | 60 | 80 | all |
|---|---|---|---|---|---|---|---|---|---|---|
| composite | +0.89 | +0.86 | +0.73 | **+0.6456** | +0.39 | +0.43 | +0.28 | +0.65 | +0.61 | +0.49 |
| retired | +0.63 | +0.67 | +0.64 | +0.63 | +0.55 | +0.66 | +0.63 | +0.83 | +0.66 | +0.54 |

**+0.6456 reproduces exactly at w = 20 and nowhere near it elsewhere** (+0.28 at w = 40). The
retired series is stable across every window; the composite is not. ⇒ **C2-C3 as written would
have "passed" only because a window was chosen after seeing the answer.** `[stated]`

⭐ **REPLACED BY A STRUCTURAL CONTROL, C2-C3′, WHICH IS EXACT.** The rest point does not need a
sample window — it is readable off production's own algebra (`au_pac.mod:3042`, `:3052`): each leg
puts `(1 − rho − alpha)` on `pibar_au` and `alpha` on `piQ`, so with `piQ`'s and `pibar_au`'s
steady states both at `pi_ss_au`, **each leg's rest point IS `pi_ss_au` identically**, and the
composite's is `(w_m_ne + w_m_e)*pi_ss_au`. ⇒ the whole content of the claim is
**`w_m_ne + w_m_e = 1`**, verified `0.95 + 0.05` (`model_facts.py`), which is already **C2-C2**.

⇒ **C2-C3′:** each leg's three `pibar_au`/`piQ`/lag weights sum to 1 to 1e-12, asserted on
production's values, **and** the window table above is REPORTED, not asserted.

⚠⚠ **THIS DOES NOT REVIVE `consumption.mod:625`'s OBJECTION, AND IT DOES NOT SETTLE IT EITHER.**
That refusal was *"the joint model's `AU_PI_M` is a varexo whose zero is NOT `pi_ss_au`"*. The
flip makes `AU_PI_M` **endogenous with rest point `pi_ss_au` by construction**, which answers the
objection **structurally** — a stronger answer than the sample mean was. But the `pv_yh` leg is
**not part of this stage** and nothing here measures it. **Report it; do not claim it.** `[inferred]`

---

## §A5 ✅ ONE RISK RETIRED BY MEASUREMENT — `res_AU_PQ_C`

`prices.m:1660` fits the CPI residual from `dbase.AU_PI_M.data` **directly**, so it picks the
composite up automatically once the assignment moves upstream of it. The open question was whether
the composite's two new NaNs open a **new** hole in `res_AU_PQ_C`. **They do not:**

```
res_AU_PQ_C finite with OLD AU_PI_M : 131/133   NaN at [0, 132]
res_AU_PQ_C finite with NEW AU_PI_M : 131/133   NaN at [0, 132]
```

Index 0 is already NaN via `pcq`, index 132 already NaN via `pnmq` (`AU_PQ_NM`'s terminal). The
composite's NaNs fall **exactly inside** the existing hole. ⇒ no new non-evaluable quarter, and
`PQ1-F` should still reconstruct to machine precision. `[stated]`

---

## §A6 PREDICTIONS — PARENT §4 STANDS, WITH THESE AMENDMENTS

| # | prediction | status |
|---|---|---|
| C2-P1 | `endo 345`, `exo 118` (−1), `param 703` (+2) | **unchanged** |
| C2-P2 | `CHECK S: PASS`; Check **F** loses its `AU_PI_M` row | **unchanged** |
| C2-P3 | **MANY legs move** — `corr = +0.2995`, `mean\|diff\| = 1.878 %/q` re-measured on the restored dbase | **unchanged**; ⚠ `0 legs moved` is a FAILURE |
| C2-P4 | `PILOT ALL PASS`; three BGP walls; both PF wall sets | **unchanged** — kill clause 1 |
| C2-P5 | Check **Z** ≤ 28, TOTALGAP ≤ 100, INSIDE ≥ 11 | **unchanged** |
| C2-P6 | coverage **137 → 138** | **unchanged** |
| C2-P7 | `eps_pibar_au/policy_rate_ann_pp` reported, **not** a success criterion | **unchanged** |
| **C2-P8** | ⭐ **NEW** — `AU_P_M_L`, `AU_PI_IB`, `AU_P_IB_STAR_L`, `AU_P_IB_L` histories **CHANGE**, and each gains a NaN at index **132**; `AU_P_IB_L` additionally re-bases to ECM-zero | driver §3.3; **unchanged histories here would mean the reorder did not take** |
| **C2-P9** | ⭐ **NEW** — STAGE A's `AU_PQ_NM_CYC` / `AU_P_QNM_L` / `AU_P_STAR_L` are **BIT-IDENTICAL** | C2-C8; a change means the base moved |
| **C2-P10** | ⭐ **NEW** — Check **C**'s NC4 core-only set goes `['AU_G_GAP','AU_PI_M']` → `['AU_G_GAP']` | parent C2-C7; **adjudicate in the pin, never weaken NC4** |

## §A7 CONTROLS — PARENT §5, AMENDED

- **C2-C1** `dbase.AU_PI_M` satisfies `au_wm_ne*NE + au_wm_e*E` to 1e-12, **swept over the whole
  series, not the region the composition wrote** (§6's sharpened form — STEP 1's vacuous `C1-C2`).
- **C2-C2** `w_m_ne + w_m_e = 1` to 1e-12, on production's values. *(unchanged)*
- ⛔ **C2-C3 WITHDRAWN** → **C2-C3′** structural, §A4.
- **C2-C4** before/after `corr`, `mean|diff|`, `max|diff|` **reported**. *(unchanged)*
- **C2-C5** substring sweep of `au_wm_ne`/`au_wm_e` against the live list, both directions. *(unchanged)*
- **C2-C6** RULE 15: `AU_PI_M` in `imports.mod` **and** in `imports.m`'s cherrypick list, asserted
  in the block before the battery. *(unchanged)*
- **C2-C7** Check C NC4 changes — predicted, adjudicated in the pin. *(unchanged)*
- ⭐ **C2-C8 NEW** — `find(isfinite(Bq),1)` equals the retired `find(isfinite(Mp_ret)&isfinite(Bq),1)`.
  **The control that says STAGE A did not move base.** Can be seen to fail: it is an equality
  between two independently computed indices, and it is the one thing §A3 relies on.
- ⭐ **C2-C9 NEW** — the composite is NaN in **exactly** the quarters where `AU_PI_M_NE` is
  (§8.4: a residual-free identity has nothing to absorb a fabricated quarter).

## §A8 KILL CLAUSES — PARENT §6 UNCHANGED

1. `PILOT GATE` not ALL PASS / any BGP wall / a PF wall set regresses ⇒ **REVERT**.
2. Check **Z** grows unadjudicated, or TOTALGAP/INSIDE worsens unattributably ⇒ **REVERT**.
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT.** §1.-263's clause. Not adjudicable.
4. Any control C2-C1..C9 fails ⇒ **STOP**.
5. Check **H** disagrees with the joint equation ⇒ fix the **construction**, not a pin.

---

## §A9 ⭐⭐⭐ PRE-REGISTERED BEFORE THE BATTERY — THE PREREG'S STATED *MECHANISM* IS WRONG, AND THE PILOT ORDERING SPLITS `AU_PI_M` ACROSS FIVE COMPANIONS

Parent prereg §2 predicts many legs move **because** *"the `h_pac_*` vectors WILL change"*. **Traced
through the pilot, that mechanism is mostly false, and what replaces it is more interesting.**

`AU_PI_M` is a member of **five** belief companions (`var_model(... eqtags=[...])`):

| companion | block | PILOT step | which `AU_PI_M` does it see? |
|---|---|---|---|
| `esat_c` | `consumption.mod:380` | **3** | **retired AR stand-in** |
| `esat_binv` | `business_inv.mod:192` | **6** | **retired AR stand-in** |
| `esat_ih` | `dwelling.mod:282` | **7a** | **retired AR stand-in** |
| `esat_n` | `employment.mod:179` | **7b** | **retired AR stand-in** |
| `esat_pq` | `prices.mod:626` | **7c** | ⭐ **THE COMPOSITE** |

`dbase.AU_PI_M` is first created at `consumption.m:243` → `belief_core_dbase.m:112`, which builds
it as its **own ported AR law** (`rho_pm`, `b_pm_s_belief`, driven by `AU_S_GAP`). STEP 2 overwrites
it at `prices.m` ~745. `pac.estimate.nls` re-mints the price host's `h` at `prices.m:1270` — **after**
that overwrite; the other four companions were minted at steps 3/6/7a/7b — **before** it. `[stated]`

⇒ **FOUR of the five h-vectors do NOT change. One does.** So "many legs move" is predicted, but its
mechanism is the **live joint-model channel** — `AU_PI_M` endogenous, `prices.mod:860`'s 21.62 %
CPI import leg live, `AU_P_M_L`/`AU_PI_IB` rebuilt — **not** a wholesale h-vector rewrite.

⛔⛔ **AND IT IS §8.2's CLASS IN A NEW GUISE — SET MEMBERSHIP IS NOT COMMENSURABILITY.** All five
companions *contain* `AU_PI_M`; after STEP 2 they no longer contain the **same** `AU_PI_M`. Nothing
in the guard fleet compares one companion's input series against another's. `[stated]`

⚠ **THIS IS A CONSEQUENCE OF THE PILOT'S BLOCK ORDER, NOT OF THE EQUATION**, and it cannot be
fixed inside this stage: the composite needs PHASE B **and** STEP 1, both of which need `prices` at
7c, so it cannot exist at step 3. `[inferred]`

⭐ **PRE-REGISTERED, NOT DISCOVERED AFTERWARDS:**

| # | prediction |
|---|---|
| **C2-P11** | ⭐ the **price** host's `h` changes; the consumption / business-inv / dwelling / employment h-vectors do **not**. If ALL FIVE change, my trace is wrong and the attribution must be redone before anything is claimed. |
| **C2-P12** | **Check B** (belief fidelity) may FAIL on this asymmetry. **That would be the guard working** — it is to be adjudicated in the pin with this §A9 as the reason, or the stage reverted; ⛔ **never by weakening Check B.** |

⚠ **DO NOT "FIX" THIS BY REVERTING THE COMPOSITE FOR THE COMPANIONS.** The belief core's AR
stand-in exists because `AU_PI_M` was frozen; production's belief VAR reads the **live** `pi_m` as
one of its three live outsiders (parent §1.1). The composite is the more faithful input, and the
four early companions are the ones now lagging — a **named follow-on**, not this stage's scope.
⭑ `AU_PIBAR` plausibly already has this shape (core stand-in + live `policy.mod:142` at step 4,
after `consumption` at step 3), which would make the asymmetry a pre-existing property this stage
merely makes visible. **Not measured. `[inferred]` — do not report it as established.**
