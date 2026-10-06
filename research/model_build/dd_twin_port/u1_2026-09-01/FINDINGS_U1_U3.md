# FINDINGS — U1 (CHECK H) AND U3 (THE KNIFE-EDGE AUDIT)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4684a923 | REGIME=0 | written: 2026-09-01 -->

Both were §C recommendations in the driver, licensed by the principal (*"implement your
recommendations then keep working on the next stage"*). Neither touches the three decisions in
§B, which remain the principal's.

---

# U1 — CHECK H WAS FAILING, AND THE DEFECT IT FOUND IS REAL

## §1 THE PRE-DATING IS NOW **VERIFIED**, NOT INFERRED

The stop report marked *"the failure pre-dates this session"* `[inferred]` from three consistent
pieces of evidence. It is now a **measurement**, from two facts and `git log -S`:

| | |
|---|---|
| the **history** line `b8_inc = b8_dkm + pval('au_g_y')/100` | introduced at **`6d8b112b`** (§1.-204, M6 STAGE 8b TRANCHE 1, **2026-08-30**) |
| the **equation** line `AU_KM_L = AU_KM_L(-1) + AU_DLN_KM + au_g_km/100` | introduced at **`1cc38a7e`** (§1.-222..-225, **BGP2**, **2026-08-31**) |

⇒ STAGE 8b built the history against the equation **as it then stood**; **BGP2 moved the equation
to `au_g_km` and did not move the history.** The `.m`/`.mod` replication rule (run-rule 8) missed
by one file — **Check H's founding class, exactly.**

## §2 THE DEFECT, MEASURED TO FIVE SIGNIFICANT FIGURES

`au_g_km` = 0.549743053408994, `au_g_y` = 0.75, so the history's increment exceeded the
equation's by a **constant**:

```
(au_g_km - au_g_y)/100 = -0.0020026        Check H reported  max 2.003e-03
```

⭐ **And that same 0.0020026 has been sitting in plain sight in every PF Newton-failure
diagnostic since 08-31** — `Equation 22|23 | 0.0020026 | AU_KM_L`, printed in T15A's log and
T16A's alike. It was visible in the battery output for a day and no guard read it, because the
one guard that would have was in no automated path (§4).

## §3 ⚠ THE OBVIOUS FIX WAS THE WRONG ONE — PRODUCTION SAYS `g_y`

The first-glance repair is to change the **equation** to `au_g_y`, because production writes

```
ln_K_m = ln_K_m(-1) + dln_k_m + g_y;     // au_pac.mod:2411, "trending I(1) at g_y"
```

and **`g_km` does not exist in production at all**. That reading is wrong, and checking it was
the whole job:

- production's `dln_k_m` is the **RAW** PIM growth, so `ln_K_m` re-trends at `g_y`;
- **BGP2 DE-DRIFTS the twin's `AU_DLN_KM` by `au_g_km/100`** (`mining.mod:337`), so its level must
  **re-trend at the same rate or it is not the capital level at all** — `mining.mod:416` says so
  in its own words: *"re-trend matches the de-drift, so KM_L stays the true capital level."*

⇒ **the de-drift and the re-trend are ONE decision**, BGP2 made it, and the twin's equation is
internally coherent. The history was the stale side. Fixed at `mining.m` — `au_g_y` → `au_g_km`.

⭐ **CONTROL 8b-C5** makes it non-recurrable and is the right shape: it **parses the re-trend
parameter out of `mining.mod`'s own `AU_KM_L` equation** and asserts the history matches, rather
than asserting against a name typed in the `.m`. Two files each holding the rate is what caused
this; only one of them is now authoritative. (trap 56: pattern built by concatenation.)

**Result:** block check 0 aborts, `8b-C5: AU_KM_L re-trend rate READ from mining.mod = au_g_km`,
and **CHECK H: PASS** — `AU_KM_L` leaves the disagreement list entirely.

## §4 ⭐⭐ THE ROOT CAUSE IS NOT "CHECK H WAS MISSING FROM A LIST"

Check H was in **no** automated path: not the §E sweep, not `run_step.sh`, not
`run_block_check.sh`, not `.githooks/pre-commit` (which exists via `core.hooksPath` and runs nine
checks, none of them H). **The sweep list lived only in the §E command block of
`NEW_SESSION_PROMPT.md` — a prose driver rewritten from scratch every session.** A list of guards
kept in prose is a list that silently shrinks, and nothing in the repo could tell that it had.

⇒ **`dd_twin/aux/run_guard_sweep.sh`** now holds the canonical list **in code**, with the header
recording why. Sixteen guards, Check H included. A guard can now only leave the sweep through an
edit that appears in a diff.

---

# U3 — THE KNIFE-EDGE AUDIT

`research/model_build/dd_twin_port/u1_2026-09-01/u3_knife_edge_audit.py` → `U3_KNIFE_EDGE_AUDIT.txt`. It parses each
guard's **own printed output** rather than the pins, so every margin uses that guard's own
semantics. `margin % = (1 − current/threshold)·100`.

## §5 THE RESULT: 2 OF 38 MEASURABLE MARGINS ARE INSIDE 5 %

| guard / item | current | threshold | margin | kind |
|---|---|---|---|---|
| **`pf_termpe` `AU_PQ -> REAL`** | 0.9950 | 1.000 | **0.50 %** | **BINARY + NARRATES** |
| **Check F `n_nm` INERT %** | 0.20 % | 0.21 % | **4.76 %** | continuous |

Everything else has ≥ 30 % headroom; the BGP walls sit at 67–97 %, and the Check H `HEAD` tails
are at machine zero against a 1e-10 wall.

## §6 ⭐⭐⭐ THE DISTINCTION THE AUDIT ACTUALLY SURFACES

**A knife-edge is not automatically a hazard. What makes one dangerous is whether the guard
NARRATES A CAUSE when it flips.**

- **Check F's `n_nm` at 4.76 %** is a *nuisance*: it is a monotone-downward ratchet, and when it
  fires it says *"the inert share rose"* — which is a **true statement about a measurement**. The
  next landing that adds any frozen-state weight to `n_nm` will trip it, and the message will be
  correct. Cost: one adjudication.
- **`pf_termpe` at 0.50 %** is a *hazard*, and it is the one that stopped the T16 ladder. It is
  **binary**, and on flipping it printed *"The spiral healed silently (a model change?)"* — a
  **causal claim its own numbers refute** (the drift moved 0.79 %; the boundary was inside that
  move). A reader carries away the narration, not the margin.

⭐ **And the class is systemic, not one row:** `pf_termpe` classifies **every** PAC host this way
— 20 binary `REAL`/`NOMINAL` verdicts in one run, each printing a mechanism. Most sit at 30–100 %
margin and are perfectly safe today. **`AU_PQ` is the one at 0.50 %, and it will keep flipping on
noise until either the threshold or the reporting changes.**

## §7 RECOMMENDATION (one line, no verdict moved)

**`pf_termpe` should PRINT ITS MARGIN BESIDE ITS VERDICT, and should refuse to narrate a cause
when the margin is below some stated figure.** It already computes the number — it printed
`distance 0.995` — so this costs nothing but a sentence, and it converts a confident wrong story
into a visible "too close to call".

⛔ **NOT IMPLEMENTED HERE.** `pf_termpe` is the instrument whose flipped verdict is decision §B.2,
and changing how it reports while the principal is deciding what its report means would prejudge
that decision. **That is the fence, named.** Check F's `n_nm` row needs nothing now — it is
recorded so the next session is not surprised by it.

---

# U2 — THE T4-SUCCESSOR LEAD: THREE SYMPTOMS REDUCE TO **ONE OBJECT**, WITHOUT A SINGLE MATLAB RUN

The lead, unchased for four sessions: on the parked no-shock **trend-ON** baseline, `AU_I_H_GAP`,
`AU_I_G_GAP` and `AU_I_F_GAP` all park at the **identical −0.103** late-window, and the driver
records that *"identical ⇒ ONE upstream object, which is the lead."*

## §8 THE IDENTITY IS ALGEBRAIC, NOT A COINCIDENCE

The three equations in `consumption_joint.mod` are **character-for-character identical** apart
from the LHS name:

```
AU_I_H_GAP = (1-au_rho_i_asset)*AU_I10Y_GAP + au_rho_i_asset*AU_I_H_GAP(-1);
AU_I_G_GAP = (1-au_rho_i_asset)*AU_I10Y_GAP + au_rho_i_asset*AU_I_G_GAP(-1);
AU_I_F_GAP = (1-au_rho_i_asset)*AU_I10Y_GAP + au_rho_i_asset*AU_I_F_GAP(-1);
```

Same driver, same parameter, same AR order, same zero start. ⇒ **they are three copies of one
law**, so identical paths are forced, and at the fixed point `X = (1−ρ)·I10Y + ρ·X` gives
**`X = AU_I10Y_GAP` exactly**. ⭐ **The "identical −0.103" needed no explanation at all — the
explanation is that there is only one object.** Four sessions of "unchased lead" resolve to a
`grep` of three equations.

## §9 THE ONE OBJECT, AND ITS TWO CANDIDATE CAUSES

```
AU_I10Y_GAP = au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res_AU_I10Y
            = 0.4854053821888*AU_I_GAP + 0*AU_I_GAP(-1) + res_AU_I10Y
```

`au_i10y_i1 = 0`, so there is **one structural driver and one residual**. ⇒ the −0.103 is
**either** `0.4854·AU_I_GAP` parking off zero, **or** `res_AU_I10Y` — and `res_AU_I10Y` is a
**`varexo`**, i.e. a value `calibrateresiduals` backs out of history rather than a structural
result. **Two candidates, one of which is not a model property at all.**

⭐ **AND THE "LATE-WINDOW" FRAMING IS EXPLAINED TOO**: `au_rho_i_asset = 0.983` ⇒ half-life
**40.4 quarters**. Three gaps converging to a common `AU_I10Y_GAP` on a 40-quarter half-life is
*precisely* what "identical, late-window" looks like. Nothing anomalous is happening in the
transmission; the three series are simply still arriving.

## §10 WHAT REMAINS, AND IT IS ONE RUN

Deciding **which** of the two candidates carries the −0.103 needs the no-shock trend-ON baseline
read at `AU_I_GAP` and `res_AU_I10Y` — one MATLAB run, no model change, no ruling. It was not run
here only because the U1 battery holds the single-MATLAB slot. ⚠ Note the shape of the answer in
advance: **if it is `res_AU_I10Y`, the "biggest open measurement" is a calibrated residual and not
a defect** — which would be a materially different finding from the one the packet implies, and
is exactly why it should be measured rather than assumed.

⛔ `AU_REV_RES_GAP` +1.30 and `AU_Y_GAP` +6.7 % are **NOT** shown to share this cause and are not
claimed to. They are separate rows of the same lead and remain open.

---

# §11 U1's PREDICTIONS — WRITTEN BEFORE BATTERY `U1A` REPORTED

U1 was a guard adjudication, not a model port, so it had no standalone prereg. These are
recorded here **before** the battery's results were read, so they are predictions and not
descriptions.

| # | prediction | ground |
|---|---|---|
| **P-U1a** | `diff_legs` **136 legs IDENTICAL** | `AU_KM_L` is **UNWIRED** — CONTROL 8b-C2 asserts structurally that no other equation in `mining.mod` reads it. A history change on an object nothing reads cannot move a simulated leg. **If any leg moves, 8b-C2's UNWIRED claim is false** and that is the finding, not the legs. |
| **P-U1b** | the line `Equation NN \| 0.0020026 \| AU_KM_L` **disappears** from the PF log's "Provided data and model are not consistent" block | that residual **is** `(au_g_km − au_g_y)/100`, now removed at source |
| **P-U1c** | `CHECK H: PASS` | already confirmed pre-battery |
| **P-U1d** | dims **unchanged** at `endo 330 / exo 115 / param 683` | no variable or parameter added |
| **P-U1e** | the **PF Newton failure itself may or may not clear** — `AU_KM_L` was the only equation named in that block, but a Newton failure has other possible causes and I am **not** predicting it clears | stated so a clearance is not claimed as a win it was not predicted to be |

## §12 U1's PREDICTIONS, SCORED — battery `U1A`, 5 of 5

| # | prediction | outcome |
|---|---|---|
| **P-U1a** | `diff_legs` 136 legs IDENTICAL | ✅ **HOLDS EXACTLY** — *"no leg changed — verdict, peak quarter or value. IDENTICAL."* ⭐ This is the **measured confirmation of CONTROL 8b-C2's UNWIRED claim**: fixing the history of an object nothing reads moved nothing in the simulation. Had any leg moved, the UNWIRED claim would have been false and *that* would have been the finding. |
| **P-U1b** | the `AU_KM_L \| 0.0020026` inconsistency line disappears | ✅ **HOLDS** — the whole *"Provided data and model are not consistent in equations"* block is gone from the pilot log |
| **P-U1c** | `CHECK H: PASS` | ✅ **HOLDS** |
| **P-U1d** | dims unchanged | ✅ **HOLDS** — `endo 330 (aux 65) \| exo 115 \| param 683`, `mod_sha1 ef004854ab30` unchanged |
| **P-U1e** | the PF Newton failure **may or may not** clear; not predicted either way | ✅ **CORRECTLY DECLINED** — it did **not** clear. The remaining failure is in `tot_parking`, a separately **ruled-permanent** wall (§1.-103, option A §1.-232), and has nothing to do with `AU_KM_L`. ⭐ Stating in advance that this would *not* be claimed as a win is why it cannot now be mistaken for one. |

**Battery `U1A`:** aborts — pilot 0, **PF 1** (the pre-existing T16 phase-2 negative control,
unchanged), rb3a 0, shock 0, phase-attribution 0, export 0, equivalence 0. `PILOT GATE: ALL PASS`.
`PHASE ATTRIBUTION: 25 of 25 LOCALISED, 0 OPEN`. Shock battery unchanged at **19 UNATTRIBUTED**.

**Guard sweep after (`run_guard_sweep.sh`, 16 guards):** 13 PASS + **A GREEN** + **H PASS**, X 1
(`beta_ct`), Z **33** unchanged, U and W FAIL deliberately pending the T16 ruling.

⚠ **One false alarm of my own, recorded:** a mid-battery `check_equivalence` read **34** findings
rather than 33 and I treated it as a possible regression from U1. It was transient — the 34th was
`S1: no equivalence token in the report`, because the equivalence leg had not yet written its
token. **Checking a ratchet while its input is being regenerated reads as a defect.** Trap 43's
cousin: the report is only evidence once the run that writes it has finished.
