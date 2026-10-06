# ⛔⛔ RUN-TO-COMPLETION DRIVER — CLOSING THE PORT: making the twin *production*, in the ECB structure

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: e74c964f62c3 | repo-head: 90fde383 (CLEAN) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**How to invoke, every session, unchanged:**

> *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_FIDELITY.md"*

Successor to `NEXT_SESSION_dd_twin_RDP.md`, which is **marked COMPLETE** (§1.-133). Standing
ledger: `research/sessions_archive/NEXT_SESSION_dd_twin_roadmap.md`. Register entries to read first:
**§1.-134**, then **§1.-133**, then `research/paper_rdp/dd_twin_rdp_2026-08-23/SHOCK_COMPARISON.md`.

---

## §0 THE GOAL, RESTATED — AND THE ONE THING THAT IS NOT YET TRUE

⭑⭑⭑ **THE GOAL IS TO PORT PRODUCTION INTO A STRUCTURE FAMILIAR TO ECB STAFF.** Not to build a
parallel model; not to validate the dd form as an exercise. **The twin is meant to *be* AUSPAC,
written the way ECB staff read a model.**

**On the structural half, that goal is MET, and it is worth being precise about how completely:**

| what ECB familiarity requires | state |
|---|---|
| native Dynare PAC stack — `var_model`, `pac_model`, `pac.estimate.nls`, `aggregate()` | ✅ |
| genuine **dd** (difference) form, not levels-on-levels | ✅ |
| expectations **minted at build time**, not spliced as frozen literals | ✅ |
| per-block `.mod` files, cherrypicked into a joint model | ✅ |
| perfect-foresight solution | ✅ |
| **the dd form reproduces production's own expectation weights** | ✅ **bit for bit, 4.716e-17** |

⛔ **AND ON THE CONTENT HALF IT IS NOT MET, WHICH §1.-134 MEASURED FOR THE FIRST TIME.** The
twin shares **five parameter names** with production, out of **735 and 240**. It is **129/47/240**
against **430/92/735**. **The container is right and the thing inside it is a different model.**

⚠⚠ **AND THAT WAS PARTLY THE PLAN, WHICH IS WHY IT NEEDS A RULING RATHER THAN A FIX.** The scoping
doc §0 says the migration is *"move the mint from offline to structural, add the `dd` layer, and
**adopt the per-block estimation workflow**"*. Adopting an estimation workflow **produces different
estimates** — that is what it is for. What was never reconciled is that the **same document** set
the parity wall at **1e-2 relative, sign and peak-quarter exact**, on the ground that *"differences
are pure form change"*. **Those two sentences cannot both be honoured, and nobody noticed until
§1.-134.**

## §1 ⛔ WHAT "FINISHED" MEANS FOR THIS PIECE — falsifiable, five criteria

**None of them is "the twin matches production".** That may turn out to be unreachable, and a
definition of done that requires it would be the trap the last driver warned about.

1. **THE FIDELITY QUESTION IS RULED, ON A MEASUREMENT AND NOT AN ARGUMENT.** Which components of
   production are **ported** into the twin and which are **natively estimated** is decided, recorded,
   and justified against AUSPAC's own coefficient policy. ✅ **RULED §1.-136 (2026-08-24): FULL
   FIDELITY FIRST — companions AND estimated speeds/lags/short-run legs port; native estimates
   archived; re-estimation is a later phase against the recreated baseline. Non-negotiable 3 and
   the §1.-71 doctrine line are STRUCK for this phase by the principal.**
2. **THE BELIEF-COMPANION PORT IS MEASURED ON AT LEAST ONE BLOCK.** How much of the parity gap
   closes when production's companion replaces the twin's diagonal AR(1)s — **measured, with a null
   result an equally valid outcome.** ✅ **MEASURED §1.-137: phase gap HALVES (Q30→Q18 vs certified
   Q10 — §1.-125's class (C) was the companion's property, not the form's); magnitude overshoots
   136.5 % vs the diagonal's 84.8 %.**
3. **THE COVERAGE GAP IS A PORT PLAN, NOT A LIST OF ABSENCES.** For every production block the twin
   lacks, a sized statement of what porting it would take — or a **ruling that it never ports**, with
   the reason. §1.-100's null-port verdicts answered *"does the twin have it?"*; this answers
   *"what would it cost to have it?"* ✅ **`COVERAGE_PORT_PLAN.md` (§1.-138)**
4. **`AU_PIW_GAP` IS PAID OR RE-ADJUDICATED.** The only OPEN guard item. It is **constructible from
   objects already in the model** and it sits in the block §1.-134 measured as the twin's worst.
   ✅ **PAID (P50, §1.-138) — realized law live, CHECK X: PASS for the first time.**
5. **EVERY BATTERY NUMBER THAT MOVES IS RULED, PRE-REGISTERED AND RE-SEALED.** §5's protocol, or
   nothing. ✅ **Two full seal cycles executed (§1.-137, §1.-138), refusal proved live both times,
   every token deviation adjudicated.**

⚠⚠ **WHAT THIS EXPLICITLY DOES NOT REQUIRE**: that magnitudes match; that phase matches; that D3
is solved; that the twin reaches production's block count. Those may all end as **recorded
permanent differences.** *An explanation is not a certificate — and neither is a plan.*

## §2 ⭑⭑⭑ THE RULING THAT COMES FIRST, AND THE ARGUMENT ALREADY IN THE REPO

⛔ **DO NOT START PORTING. START BY PUTTING THIS TO THE PRINCIPAL**, because everything downstream
depends on it and the evidence for a specific answer is already on disk.

**AUSPAC's coefficient policy** (`CLAUDE.md`) is: *impose theory targets, estimate speeds and
short-run dynamics, calibrate only where unidentified — and disclose when you calibrate.* Score the
twin against its own policy:

| component | policy says | twin does | verdict |
|---|---|---|---|
| **target loadings** (`a_c_i`, `a_pQ_w`, …) | impose | **IMPOSED at production's values** (`blocks/consumption.mod:32` — *"gap weight IMPOSED at production's `a_c_i`"*) | ✅ **compliant** |
| **EC speeds, AR lags, short-run legs** | estimate | **estimated natively** on twin targets | ✅ **compliant — and re-estimating them toward production would violate the policy** |
| **the belief companion** | — | **replaced by diagonal AR(1)s** | ⛔ **fits none of the three** |

⭑⭑⭑ **THAT IS THE FINDING THIS DRIVER IS BUILT ON.** Production's companion is a **23–24-state
estimated gap-space VAR** — an *estimated object*. The twin did not impose it, did not estimate the
same object, and did not disclose it as a calibration. It **simplified** it, and §1.-97 measured the
cost exactly: **every cross-state entry of every minted `h`-vector in the twin is exactly zero.**

**So the ruling to put is narrow, not sweeping:**

> **Should the twin port production's belief companions, keeping its natively estimated speeds and
> short-run dynamics?**

⭑ **This is NOT "tune the twin toward production".** The `README` doctrine — *twin estimates are
never tuned toward production values* — is about **speeds and short-run dynamics**, and this driver
does not touch them. Porting an **estimated belief layer** is the same act as imposing a target
loading, which the twin already does. ⚠ **If a session finds itself proposing to move an EC speed
toward production's, it has left this driver's scope — that is S-2.**

## §3 ⭑⭑⭑ THE CENTREPIECE — one block, ported companion, measured

**The experiment.** Replace **one** twin block's diagonal companion with **production's own
companion for that block**, re-mint the `h`-vectors at build time, and measure the IRF against the
certified answer.

**Why it is well-founded rather than speculative — three facts already on disk:**
1. `pilot_gate` **WALL 5/5b** proves the dd machinery, fed production's companions, returns
   production's frozen literals **bit for bit** (24/24, 23/23, 21/21, 22/22; worst 4.716e-17).
   **The mint is not the obstacle.**
2. The `_design2.mod` units **already exist and already do this** — they port each production
   companion VERBATIM to mint the composite target. `dd_twin/README.md`: *"where a block's
   production belief companion is ported VERBATIM"*. **The machinery is built.**
3. §1.-134 measured the companion as the **largest single difference** — and the consumption
   expectation's dominant gap loading, the income ratio at **54.6 %**, has no twin counterpart.

**Start with CONSUMPTION.** It is the best-instrumented block, its phase verdict is **§1.-125 (C)
— unreachable at any speed in range**, and **5 of 20 measured attribution chains terminate there**.
If a ported companion moves consumption, it moves a quarter of the battery.

⚠⚠ **THE OBSTACLE THAT MUST BE MEASURED, NOT ASSUMED.** The `_design2.mod` units exist *separately*
precisely because **a gap-space companion's states are model-internal** — the README says so:
*"no host estimation or baseline replication is possible against them until the blocks producing
those states migrate."* Production's consumption companion reads `yh_ratio_hat`, `u_gap`, `i_gap`,
`pi_au_gap` — **gap-space objects the twin does not construct.** ⭑ **So the first question is not
"does the port help?" but "which of production's companion states can the twin construct at all?"**
That is a **derivable inventory** and it is stage 1.

## §4 THE STAGES — order is load-bearing

| # | stage | why here |
|---|---|---|
| **1** | ✅ **DONE (P47, 2026-08-24)** — `research/model_build/dd_twin_port/dd_twin_fidelity_2026-08-23/CONSTRUCTIBILITY_INVENTORY.md`. Cross-check 6/6 PASS; today-shares 98/87/85/64/60/54 %; three named objects carry nearly all blocked weight. | §3's obstacle decides whether the centrepiece is even runnable. |
| **2** | ✅ **RULED (§1.-136)** — **FULL FIDELITY FIRST**, broader than the narrow question: companions AND speeds port; consumption experiment builds BOTH blocked states (`tau_PAYG` ported, `yhat_nm` → `AU_Y_GAP` disclosed). | It is the principal's, and it is narrow enough to answer in one reading. |
| **3** | ✅ **DONE (P48/P49, §1.-137, 2026-08-24)** — companion + speeds + tau ported; phase gap HALVED (Q30→Q18 vs certified Q10); magnitude overshoots (136.5 %); ten of eleven tokens byte-identical, RB3A K2→K0 adjudicated; re-sealed, Check W PASS. | The centrepiece. |
| **4** | ✅ **PAID (P50, §1.-138)** — realized law `100·(dlogW − dPROD_TR) − AU_PIBAR` live; CHECK X PASS. | Independent of 1–3, and the only OPEN guard item. |
| **5** | ✅ **DONE (§1.-138)** — `COVERAGE_PORT_PLAN.md` + `FIDELITY_COMPLETE.md`. | Needs 1–3's measurements to size honestly. |

⭑ **STAGE 1 BEFORE STAGE 2** because a ruling put without the inventory is a ruling on a guess.
**STAGE 2 BEFORE STAGE 3** because stage 3 moves battery numbers and breaks the seal.

## §5 ⛔ THE SEAL PROTOCOL — unchanged, and stage 3 will trigger it

`dd_twin/parity/frozen_parity_record/MANIFEST.txt` reads `SEALED: yes`, and **Check W FAILS on any
drift** — proved live at §1.-130, not assumed. A change that moves a battery number is a **ruled
act**:

1. Establish the change is worth breaking a seal for, and **record why**.
2. **Pre-register** the change and its expected effect on **each of the eleven tokens**.
3. `freeze_parity_record.py` **refuses while sealed** — that refusal is the guard working.
   Unsealing is a deliberate edit to the flag, recorded in the register.
4. Re-run the battery, **read what moved before re-freezing**, re-freeze, **re-seal**.
5. The register entry **names every token that changed and why.**

⚠ **Stages 1, 2, 4 and 5 are read-only or prose.** Only **stage 3** is expected to move a number —
and if it does not, that is itself the result.

## §6 ⛔ THE NON-NEGOTIABLES

1. **NO WALL IS WIDENED, RE-SCOPED OR DELETED TO MAKE ANYTHING PASS.** Not the 1e-10 PF wall, not
   SANE/nominal, not reversion, not `fx_ok`, not `W3e`, not `WALL T7`, not any ratchet pin.
2. **PRODUCTION IS NOT EDITED** (**S-2**) and **NOT RE-RUN FOR IRFs** — the certified CSVs *are*
   its output; verify the anchor `81152876c356c591092d579de017fe671ace2b20` instead.
3. ⭑ **NO EC SPEED, AR LAG OR SHORT-RUN COEFFICIENT MOVES TOWARD PRODUCTION.** §2's scope line.
   *Never impose a stylised fact against a significant estimate.*
4. **THE SEALED RECORD IS NOT SILENTLY REFRESHED.** §5, or nothing.
5. **NO PRE-REGISTERED RULE IS EDITED AFTER ITS RUN.** A clause that turns out wrong is recorded in
   its **successor**. ⭑ This caught **seven** real defects in the last two chains — *in my own
   rules* — and it is the single highest-value discipline here.
6. ⭑ **A KILL CLAUSE MAY NOT NAME ITS OWN DIAGNOSIS.** §1.-133's lesson, learned the hard way:
   P42's K2 said *"the node table is wrong — do not adjust the tolerance"*, and the node was
   **correct**. Write *"stop and diagnose"*. **Kill on the symptom.**
7. **EVERY NEW WALL NEEDS A VISIBLE-FAILING CONTROL**, preferably **retrospective**.
8. **NOTHING IS COMMITTED** unless the principal asks. The tree at `90fde383` is **clean** — keep
   any new work reported, not committed, unless told otherwise.

**Halt (and only halt) on:** a battery token moving without a pre-registered rule (**S-1**); needing
to edit production or move an estimated speed (**S-2**); a stage whose honest completion needs **new
economics** (**S-3** — record it, size it, move on); or **the same stage failing twice with different
approaches** (**S-4** — a third attempt needs a *ruling*). Otherwise: **decide, record, proceed.**

## §7 THE LOOP PROTOCOL

1. **Verify the baseline first**: the eleven tokens in §8, plus Checks **T/U/V/W/X/Y**. A token that
   moved unexplained is **S-1**.
2. **Pre-register** a rule in `research/dd_twin_fidelity_<date>/DECISION_RULE_<Pn>.md` with
   predictions and kill clauses, **before any edit or run**. ⭑ **Include at least one prediction you
   genuinely do not know the answer to, and say which it is.** In the last two chains, every
   refuted prediction produced a finding and three rules existed only because their predecessor was
   wrong.
3. **Work one stage, one change at a time.**
4. **Verify**: tokens; T/U/V/W/X/Y; the paper still builds; every new guard's visible-failing control.
5. **Record**: a register entry, this file's §4 table updated in place, `dd_twin/README.md` given
   any new trap, memory updated, a findings memo written.
6. **Re-invoke.** When all five of §1 hold, write `research/dd_twin_fidelity_<date>/FIDELITY_COMPLETE.md`
   and a final register entry, **then stop and say plainly that it is finished.**

## §8 STANDING TRAPS AND TOKENS

⚠⚠⚠ **A NAMED COUNTERPART IS NOT NECESSARILY A NORMALISABLE ONE** (§1.-133). The RDP driver's own
table gave `AU_POP_L` for `eps_pop_bar`; it reaches effective labour through **no path**, so the
certified base was **exactly `0.000e+00`**. **Derive the twin object a certified normalisation is
defined on — read `make_shock_csvs.m`'s `base` switch, never the shock's name.**

⚠⚠⚠ **AN OWN-LAG IS PROPAGATION, NOT SOURCE**, and a share threshold cannot tell them apart
(§1.-133). Decompose a filter in **convolution** form and follow the closure **transitively**.

⚠⚠ **AN IDENTITY WALL MUST BE DERIVED FROM THE SOLVER.** `dynatol.f = 1e-9` is **absolute**, so a
node amplifies it by its own coefficient scale — `AU_PI_GAP` carries a **×100** bridge, K = 101,
floor ≈2e-7. A flat relative wall **fires on nodes that are correct**.

⭑ **WHEN AN ERROR IS IDENTICAL ACROSS ARMS, LOOK AT WHAT THE ARMS SHARE.** Three shocks returning
`8.7174e-08` to five significant figures located the baseline solve.

⚠ **`AU_PIW_GAP` IS LIVE-WEIGHTED AND PERMANENTLY INERT** — production's **dominant** price loading
`a_pQ_w = 0.4367` on a state with **no driver**, contributing exactly zero on every shock. ⛔ It is
the **only** autonomous composite-target component in the twin, and **CHECK X reports it OPEN on
every run** until it is paid. Do **not** silence the token by flipping its pin.

⛔ **Closed-loop rate forcing KILLS the twin — force the ANCHOR** (§1.-86). **Cold flat guesses
DIVERGE trend-ON**; every live legacy solve is warm-started, and **a probe reproducing the CALL but
not the SEED measures nothing** (§1.-122).

⭑ **A MATLAB script's local function does NOT see the script's workspace**, and a bare `catch` turns
a broken probe into a model result. **A baseline draw that reproduces a shipped number cannot fail —
so if it fails, the instrument is broken.** Make it an `assert` (§1.-131).

**Judge by report tokens, never exit codes.** MATLAB segfaults at teardown; a `&&` chain that
short-circuits leaves no report while reporting success. **Judge a report only after its run has
settled.** Never `run()` twin scripts — call **BY NAME** with CWD = `dd_twin/model/`, through
`run_pf_battery.m` / `run_gate_only.m` / `run_parity.m` / `run_shock_battery.m`.
⛔ **Run `rb3a_probe` BEFORE the PF battery, never after.**

**The eleven battery tokens — verify before touching anything; the record is SEALED, so a change
here is a Check W FAILURE, not a note:**
`PF PHASE-0 PROBE: PASS` · `PF PHASE-2 PROBE: PASS` ·
`PF PARITY … TIER 1 STRUCTURAL WALLS PASS; 8 of 8 TIER-3 COMPARATORS OUTSIDE BAND` ·
`PF E2/E3: ALL WALLS PASS` · `PF GATES … WALLS MISS — MEASURED, ATTRIBUTED` · `PILOT GATE: ALL PASS` ·
`PARITY 1 … TIER 1 STRUCTURAL PASS; TIER 2 PHASE MISS; 7 of 7 TIER-3 COMPARATORS OUTSIDE BAND` ·
`PARITY 2 … ALL WALLS PASS` · `PARITY 3 … WALLS PASS` · `CUTOVER PACKAGE … ALL WALLS PASS` ·
`RB3A PROBE: KILL at K2`.

**And the two STAGE-1 tokens added at §1.-133:**
`SHOCK BATTERY (6 shocks + 1 null port): TIER 1 STRUCTURAL MISS on 10 leg(s); TIER 2 PHASE MISS on 71; 81 of 83 TIER-3 COMPARATORS OUTSIDE BAND; 25 UNATTRIBUTED` ·
`PHASE ATTRIBUTION: 20 of 25 LOCALISED (I 12 / H-up 2 / H-speed 3 / S 3); 5 MULTI-SOURCE; 0 OPEN`.

**And the six guards:** `CHECK T: PASS` · `Check U PASS` (37 registry claims) · `CHECK V: PASS` ·
`Check W PASS` · `CHECK X: 2 OPEN/FAIL` ⭑ **(by design — `AU_PIW_GAP` is an unpaid debt)** ·
`CHECK Y: PASS`.
