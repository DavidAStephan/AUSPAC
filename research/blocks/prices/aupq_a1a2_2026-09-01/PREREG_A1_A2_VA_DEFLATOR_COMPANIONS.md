# PREREG — STAGE A: the two companions the AU_PQ split unblocked, and pi_ib's dropped ECM leg

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->
<!-- twin at prereg time: endo 333 (aux 67) | exo 116 | param 688 | mod_sha1 37693375f9ac -->

Driver: `research/sessions_archive/next_session.md` §3 PHASE A items **A1** and **A2**. Written BEFORE any edit.

## §0 WHAT THIS STAGE IS, AND WHY THE TWO ITEMS ARE ONE STAGE

Stage PQ1 made `AU_PQ_NM` — the §1.-245(7) RULED substitute for production's non-mining market
VA deflator (`dfd_ipd`, ABS 5206 T5 A2303726A) — **endogenous**, hosting the price PAC equation.
Three objects that were previously refused as *impossible* became **constructible** by that one
change. This stage builds them.

**They are ONE stage on a stated, falsifiable ground:** A1's object is read by nothing, so it
cannot move a single equivalence leg. That makes leg attribution for A2 exact even though the two
land together — the same argument §1.-251 used to separate the AU_PQ_NM *series* from the PQ1
*swap*. **CONTROL A-1 below tests exactly that claim and can be seen to fail.**

## §1 WHAT IS BUILT — four objects, all in `dd_twin/blocks/prices.mod`

| # | twin object | production | class |
|---|---|---|---|
| 1 | `AU_PQ_NM_CYC` | `pQ_level_nm_cyc` (`au_pac.mod:2220`) | PERCENT, de-drifted, SS = 0 |
| 2 | `AU_P_QNM_L` | `pQ_level_nm` **as a level on the family base** (`:2211`) | PERCENT log level |
| 3 | `AU_P_IB_STAR_L` | `def_p_IB_star_level` (`:2313`) | PERCENT log level |
| 4 | the `b_ECM_pib` leg into `AU_PI_IB` | `pi_ib` (`:3067`) | PERCENT |

**(1)** `AU_PQ_NM_CYC = AU_PQ_NM_CYC(-1) + 100*diff(log(AU_PQ_NM)) - au_piss_au`.
Production's `:2220` is `pQ_level_nm_cyc(-1) + (pQ_level_nm - pQ_level_nm(-1) - pi_ss_au)`, and
`pQ_level_nm - pQ_level_nm(-1)` **is** `100*diff(log(AU_PQ_NM))` because the twin hosts the same
PAC equation in `diff(log(·))` form. The `100*` is the **visible** percent bridge (two-unit-class
doctrine): `AU_PQ_NM` is an index, `au_piss_au` is %/q.

**(2)** `AU_P_QNM_L = AU_P_QNM_L(-1) + 100*diff(log(AU_PQ_NM))`. Same difference, **without** the
de-drifting — production's `pQ_level_nm` trends at `pi_ss_au`, and so must this, because it is
paired in (3) against `AU_P_M_L`, which carries production's own `+pi_ss_au`.

⭐ **WHY A SEPARATE OBJECT AND NOT `100*log(AU_PQ_NM)` INLINE.** `AU_PQ_NM` is an *index*: its log
level carries an arbitrary base (≈ `100*log(100) = 460.5`). `AU_P_IB_L` and `AU_P_M_L` are
**normalised to 0 at the launch date** — the `AU_P_QDW_LEVEL` / `AU_PCM_F_L` convention this
family already uses. Writing the index's raw log level into (3) would inject a ~460 constant into
an ECM gap whose steady state must be 0. The accumulator inherits the family normalisation instead,
so **no new constant is calibrated and none is invented**.

**(3)** `AU_P_IB_STAR_L = au_omega_pib*AU_P_QNM_L + (1 - au_omega_pib)*AU_P_M_L`, production's
`:2313` term for term at `omega_pib = 0.678` (compiled).

**(4)** `+ au_b_ecm_pib*(AU_P_IB_STAR_L(-1) - AU_P_IB_L(-1))` into `AU_PI_IB`, at
`b_ECM_pib = 0.07` (compiled, **NOT zero**).

## §2 WHAT THIS CLOSES, AND WHAT IT DELIBERATELY DOES NOT

**CLOSES — one named, disclosed defect.** `prices.mod:874-882` states that production's
`b_ECM_pib*(p_IB_star_level(-1) - p_IB_level(-1))` "cannot be written ... the twin has NO VA
DEFLATOR", and `coverage_map_pin.txt:509` records `pi_ib` PARTIAL **for that one reason**, naming
`b_ECM_pib = 0.07` as §6.1's inverse error class. The twin now has the VA deflator. The comment at
`prices.mod:925` — "writing it would mean substituting AU_PQ (a CPI) at omega_pib = 0.678, which is
a modelling decision and not a port" — **is answered, not overridden**: the substitute is no longer
a CPI, it is `AU_PQ_NM`, the object §1.-245(7) ruled *for this purpose*.

⛔ **DOES NOT CLOSE — and these are stated, not discovered later:**
1. **`pi_ih` is NOT in this stage.** The twin has **no `AU_PI_IH` at all** — checked, it is
   `UNADJUDICATED` with blocker `UPSTREAM:p_IH_level,p_IH_star_level,piQ`. It is a **full port**,
   not a dropped leg, and `alpha_pih = 0.256` on `piQ` is **LIVE and material** where
   `alpha_pib = 0` exactly. Landing it requires *choosing* a `piQ` substitute at 25.6 % weight —
   a modelling decision. **The driver's A2 calls both "dropped ECM legs"; for `pi_ih` that is
   wrong, and this file records the correction.** Scoped in §6, not built here.
2. **`AU_PQ_NM_CYC` can only ever reach SUBST** — it inherits its input's verdict
   (`coverage_map_pin.txt:101`). **It is not priced in coverage.**
3. **The residual DFD-vs-VA wedge is untouched.** DFD is an *expenditure* deflator and
   `pQ_level_nm` a *value-added* price. §1.-245(7) ruled that cap PERMANENT. This stage inherits
   the cap; it does not narrow it.

## §3 PREDICTIONS — in the units the instrument reports, with bands

| # | prediction | instrument | band | kill |
|---|---|---|---|---|
| P1 | `AU_PQ_NM_CYC` moves **zero** equivalence legs | `diff_legs.py` vs `legs_BEFORE_A.csv` | exactly 0 legs changed **by A1** | — (this is CONTROL A-1) |
| P2 | the ECM gap at the launch date is **exactly 0** | `prices.m` CONTROL A-C2 | `< 1e-12` | assertion fires ⇒ normalisation wrong ⇒ revert |
| P3 | the ECM gap **moves** over the sample | `prices.m` CONTROL A-C3 | `range > 1e-8` | wired-and-weightless (Check J's class) ⇒ revert |
| P4 | `AU_PI_IB`'s history **changes** once the leg is added | `prices.m` CONTROL A-C4 | `max abs diff > 1e-10` | bit-identical ⇒ the leg is dead ⇒ revert |
| P5 | `PILOT GATE: ALL PASS`, three BGP walls hold | `run_step.sh` token | walls 0.013 / 0.022 / 0.020 ± 0.005 | any wall fails ⇒ **revert** |
| P6 | `pi_ib` re-pins **PARTIAL → PORT**, coverage 133 → 134 | `check_coverage.py` | +1 row, nothing else | a different count ⇒ re-derive before pinning |

⚠ **P6 IS A PREDICTION, NOT A GOAL.** If the measured coverage move is not +1 I record the number
I get, exactly as PQ1's "+24 rows" was refuted and left visible. **I am not tuning to hit it.**

⚠ **P5's BGP band is a WALL, not a comparator** — a gate script computes a pass/fail flag from it.

## §4 CONTROLS — each traced to the line that computes its verdict

- ⭐ **CONTROL A-1 (the attribution control, and it CAN be seen to fail).** A1's `AU_PQ_NM_CYC` is
  read by **nothing**. Claim: it moves 0 of 136 legs. Instrument: `diff_legs.py` reads
  `parity/equivalence_legs.csv`, which is written per leg from the simulated joint model — so it
  **does** see any leg value change. **Traced: this is not PQ1's CONTROL A mistake**, where the
  probe ran `res_carry='none'` and never read the controlled quantity. Verified by reading
  `diff_legs.py`'s comparison, not assumed.
  ⛔ **Failure mode it catches:** if `AU_PQ_NM_CYC` is accidentally given a reader (or shadows an
  existing name), legs move and the "one stage, exact attribution" argument in §0 is void.
- **CONTROL A-C2 / A-C3 / A-C4** as in §3, all asserted in `prices.m` **on data, before the model
  runs** — the `AU_TAU_GST_GAP` / `res_pq_taugst` / `C-C1` idiom already used in this file.
- **CONTROL A-C5 (inverse class).** Assert against the **compiled production model** that
  `b_ECM_pib`, `omega_pib` are non-zero and `alpha_pib` is zero. If production ever changes any of
  these, the control fires rather than this port sitting stale — the existing `C-C2` pattern,
  extended rather than replaced.

## §5 STOPPING CONDITIONS — revert the stage, continue the ladder

Per driver §5: a stage that trips one of these is **REVERTED, NOT SHIPPED**, and the ladder goes on.
1. `PILOT GATE` not ALL PASS, or any BGP wall fails.
2. Check **Z**'s finding set grows **unadjudicated**.
3. TOTALGAP > 100 or INSIDE < 11 **without a written case** in `equivalence_pin.txt`.
4. Any guard fires and I cannot adjudicate it **with a reason**.
The one case that ends the session: **the revert does not restore the green state.**

## §6 SCOPED, NOT BUILT — `pi_ih`, for the next stage or the next session

`pi_ih` (`au_pac.mod:3070`) needs three new objects (`AU_PI_IH`, `AU_P_IH_L`, `AU_P_IH_STAR_L`) at
`rho_pih = 0.356`, `alpha_pih = 0.256`, `beta_pih_m = -0.0318` (**negative** — a sign a magnitude
gate would not catch), `omega_pih = 0.9626`, `b_ECM_pih = 0.07`. Objects 2 and 3 of this stage are
**exactly** what `AU_P_IH_STAR_L` also needs, so the marginal cost after this stage is one equation
plus one accumulator. **The open decision is `piQ` at 25.6 % weight**, and the twin now has a
strictly better candidate than the CPI (`100*diff(log(AU_PQ_NM))`, non-mining VA for whole-economy
VA) — a *narrower* substitution than the standing CPI-for-VA one, but still a SUBST and still a
decision. Recorded here so it is a scoped choice and not an inference made mid-edit.

---

# ADDENDUM — PASS 2 (`A1A2B`), written BEFORE the run. Pass 1 found a defect in my own build.

**Pass 1 (`A1A2`) is NOT a kill; it is an incomplete build, and two guards named it.**

⛔ **WHAT WENT WRONG.** The three equations were written into `prices.mod` and their names were
**not** added to `prices.m`'s cherrypick list. `aggregate()` then resolved `AU_P_IB_STAR_L`
**EXOGENOUS-FROM-DBASE** and dropped `AU_PQ_NM_CYC` / `AU_P_QNM_L` **entirely** (nothing reads
them). Measured: `endo 334 (aux 68) | exo 117 | param 689` — `+1` exo where there should be `+3`
endo, and `param 689` not `690` because `au_pib_wq` is read only by the dropped equation.

⚠⚠ **AND THE RESULT ALMOST READ AS CONFIRMATION.** Every wall passed — `PILOT GATE: ALL PASS`,
all three BGP walls, both PF walls — and `diff_legs` said **136 legs IDENTICAL**, which is exactly
what CONTROL A-1 predicted. **The `AU_PI_IB` chain genuinely IS a reporting-only sink**, so "0
legs moved" had a ready and *wrong* explanation sitting beside the true one. This is verbatim the
`AU_TAU_GST_LIVE` lesson recorded in `prices.m` — *"IT WAS NOT INERT, IT WAS ABSENT"* — and this
block has now paid for that class a **third** time.

⭐ **THE GUARDS WORKED, FROM TWO SIDES.** `CHECK S: FAIL` — *"blocks/prices.mod defines
`AU_P_IB_STAR_L` — EXOGENOUS in consumption_joint.mod"*, naming the exact fix. `CHECK F: FAIL` —
F3 *"LEAKED -- written by prices:AU_P_IB_STAR_L, but VAREXO in the joint"*. Neither was silenced.

⛔⛔ **A GUARD GAP, MEASURED.** `check_cherrypick.py:103` tests `v in joint_exo and v not in
joint_endo`, so **Check S catches a dropped equation only when something still READS the name.**
`AU_PQ_NM_CYC` and `AU_P_QNM_L` were dropped *together with all their readers* and left **no trace
in the joint model** — invisible to it. Measured at HEAD: of 268 block-defined LHS names, **0 are
exogenous-in-joint and 21 are absent entirely**, so closing this needs an adjudicated ratchet over
those 21 (most are legitimate companion/Zimic-split laws), not a one-line predicate change.
**Scoped, not built.** ⇒ **CONTROL A-C7** is added instead: a block-local assert that every STAGE A
name appears both as an equation in `prices.mod` and in the cherrypick list. It runs *before* a
battery is spent and needs no joint model.

## PASS-2 PREDICTIONS (pre-registered)

| # | prediction | kill |
|---|---|---|
| Q1 | `endo 336`, `exo 116`, `param 690` | a different triple ⇒ the cherrypick is still wrong; re-derive, do not re-pin |
| Q2 | `CHECK S: PASS` and `CHECK F: PASS` | either still failing ⇒ the fix did not take |
| Q3 | `CHECK V: PASS` — `au_b_ecm_pib` now tagged `PORTED` in the block report | still failing ⇒ the header rule did not classify it |
| Q4 | `PILOT ALL PASS`, three BGP walls, both PF walls hold | any wall ⇒ **revert the stage** |
| Q5 | ⭐ **`diff_legs` still reports 0 legs moved** | ⚠ **this time it is a REAL claim about a sink, not an artefact of absence** — Q1/Q2 are what make it meaningful, and that is the whole point of running pass 2 |

⭐ **Q5 IS THE ONE THAT MATTERS EPISTEMICALLY.** The same number, `0 legs`, means something
different once the equations are actually in the model. Pass 1 could not distinguish "nothing
reads it" from "it isn't there"; pass 2 can, because Q1/Q2 establish that it *is* there.
