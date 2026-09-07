<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 737d70bf9331 | repo-head: 3594fe8b | written: 2026-09-08 -->
# THE UNBLOCK WORKFLOW — a route through the 7 BLOCKED rows and the 1 unbuilt one

**Supersedes `NEXT_SESSION_PROMPT_EMPLOYMENT_FIRST.md` for the QUEUE.** Its **§1 row cycle**, **§5
authorisations** and **§6 traps** still bind unchanged and are cited, not restated. Written after
§1.-369/-370/-371 left the ledger at **61 LANDED · 24 RULED · 7 REVERTED · 7 BLOCKED · 1 IN-PROGRESS**.

---

## §0 THE DIAGNOSIS THIS WORKFLOW IS BUILT ON
⭐⭐⭐ **THE BLOCKAGE IS NOT SEVEN PROBLEMS. IT IS TWO, AND NEITHER IS A MODELLING DEFECT.**
All 7 BLOCKED rows (`3.4 3.5 3.6 3.7 3.8C 4b-M3 5.5`) wait on the Phase-3 FX chain (`3.1 3.2 3.3`,
all REVERTED). Those die on **clause 1** (`FX_Q1_POS_PIN`) and **clause 3** (sign flips). Read the two
kill sets against the legs' **own `why` fields** and they partition cleanly:

| root | legs it owns | the leg's own attribution | is it a model defect? |
|---|---|---|---|
| **ROOT A — the `eps_ustar` INSTRUMENT** | `eps_ustar/exports_pct`, `/policy_rate_ann_pp`, `/policy_rate_qtr_pp` (3 of 3.8C's 5 kills) | `ATTRIBUTED(unported:supply)` — *"shock-scoped: **the instrument object differs** — AU_UBAR exogenous LEVEL vs AR(0.97) u_star_gap (**C-4**)"* | ⛔ **NO — a SCORING object mismatch** |
| **ROOT B — the FX-Q1 PIN** | `eps_pop_bar/RER`, `eps_ustar/RER` (the other 2), and every clause-1 death in `3.1/3.2/3.3` | `ATTRIBUTED(unported:financial)` — the FX block the chain ports | ⛔ **NO — a pin with no measured ground** (§1.-368) |

**ROOT A, and this is the workflow's spine.** `shock_defs.m:38-43` scores `eps_ustar` on **ARM A, a
PERMANENT LEVEL SHIFT of `AU_UBAR`** — marked PRIMARY and a **wall** — while production fires
`u_star_gap = 0.97*u_star_gap(-1) + eps_ustar` (`au_pac.mod:2714`), a **decaying gap**. `shock_battery_
report.txt` says it in its own words: *"the twin's `AU_UBAR` is an exogenous LEVEL with no law at all."*
ARM B decays an exogenous path at production's `rho_ustar` from the **outside** and is explicitly
**"NOT a wall"**. ⭐ **And the twin already carries production's exact law** — `supply.mod:454`
`AU_USTAR_GAP = au_rho_ustar*AU_USTAR_GAP(-1) + res_AU_USTAR`, `au_rho_ustar = 0.97` — reaching the
labour block through `AU_UBAR_EFF → AU_NSTAR_L`. **`supply.mod:482`: "no CERTIFIED shock fires
`res_AU_USTAR`."** ⇒ **The twin can be given production's own object and never has been.**

⛔ **WHAT THIS IS NOT.** It is **not** an argument to weaken clause 3 — **R14(iii) refused exactly that
at §1.-343 and this workflow does not re-open it.** Object commensurability is a *separate, already-used*
category in this repo: `eps_ustar/unemployment_rate_pp` is scored `OBJECT-MISMATCH/UNAVAILABLE` on
precisely this ground (P40 C4). ⛔ **AND THE GOVERNANCE CONSTRAINT IS ABSOLUTE:** Tier 1 runs with **NO
STAGE ON THE TREE**, so no instrument decision can be motivated by making a stage pass (§5(5)).

---

## §1 THE TIERS. Each row runs the standing **§1 row cycle** (prereg → build → `check_stage` → battery
→ verdict → `ladder-verifier` on `opus` → file + commit). **Gates between tiers are hard.**

### TIER 0 — CLEAR WHAT WAS NEVER BLOCKED (no dependencies, no rulings, no gate)
Four items, none waiting on anything. Do these first: they are cheap, and Tier 0 is the only tier
guaranteed to produce results.
- **W0.1 `1.2b`** — ⭐ **the ONLY buildable ledger row.** `1.2a` landed (WALL 2 residual 1.1e-13);
  `1.2b` (inventory terms) is *"DESIGN FILED in `PREREG_1_2A_GDP_IDENTITY_IG.md` §0 — a level bridge +
  a WALL 2 decision, not built"*. Clears the ledger's last IN-PROGRESS.
- **W0.2 the six P-entries** owed by row 5.3b (§1.-361): aggregate export RER entry terms;
  monetary→consumption; permanent-ToT→GDP and →RER; world-demand→imports; FX→unemployment (R0/HY).
  Documentary; each needs 5.3b's **direction test**, not a naming match.
- **W0.3 RE-ROUTE THE HOMELESS OWED ITEM.** Driver §8 routes the **PF cell of
  `eps_s/unemployment_rate_pp`** to `3.8C` — which §1.-369 put **BLOCKED**. It now has no home. Re-route
  it or record that it waits on 3.8C's re-land.
- **W0.4 `pf_gn_wedge_probe.m` G1** — its host loop assumes every host carries a growth-neutrality term
  and would fail on a stationary host. In **no automated path**, so it blocks nothing; named at §1.-369
  and not repaired. Fix it **before** any (β) re-land makes it live.

### TIER 1 — ATTACK THE TWO ROOTS. **MEASUREMENTS ONLY: no model change, no build, no stage on the tree.**
- **W1.1 ⭐⭐⭐ ARM C — GIVE THE TWIN PRODUCTION'S OWN `eps_ustar`.** Add a third certified arm that fires
  **`res_AU_USTAR`** (the twin's ported AR(0.97) law) instead of stepping `AU_UBAR`, so the two models
  are shocked **object for object**. Re-score all `eps_ustar` legs under it beside ARM A and ARM B.
  ⛔ **PRE-REGISTER BOTH OUTCOMES, and the second is the more likely:**
  (i) if the three `eps_ustar` kills are **not fragile** under a commensurable instrument, ROOT A is a
  scoring artefact and a **ruling** (W2.2) can retire it — 3 of 3.8C's 5 kills go with it;
  (ii) if they are **still fragile**, ROOT A is **refuted**, the kills stand on their merits, and that
  is the result — 3.8C then closes negative on measured ground rather than staying blocked.
  ⚠ **Controls that can be seen to fail:** ARM C must move `AU_UBAR_EFF` and `AU_NSTAR_L` (else the
  channel is not the one the legs ride); ARM C at `rho → 1` must reproduce ARM A; ARM B and ARM C must
  **differ**, or the new arm adds nothing.
- **W1.2 THE FX-Q1 OBJECT, TWIN-INTERNAL ONLY.** §1.-368 closed the *cross-model* question PREMISE FALSE
  and **that stays closed — do not re-open it.** What it left standing is twin-internal and untested:
  the entire Q1 FX response is one term, `−au_s_uip*AU_I10Y_GAP(1)`, and `financial.mod:289` calls that
  coefficient **"ESTIMATED (not ported)"**. Ask only: **what does the twin's own ported UIP structure
  imply for Q1, and is the pin set on it or on the shortcut?** No production comparison anywhere in the row.
- **W1.3 THE `eps_ustar` POLICY-RULE DECOMPOSITION** (owed, §1.-369 settle 3). The twin's
  `eps_ustar/policy_rate_ann_pp` was sign-correct at **110 %** of certified and R22(β) reversed it while
  making the `unemployment_gap_pp` the Taylor rule reads sign-**correct**. Decompose the rule's legs.
  ⭐ Runs here because it is an `eps_ustar` object: **W1.1's arms are its natural second axis.**

**⛔ GATE 1 → 2:** W1.1 must have a verdict, with its controls fired, and **no stage may be on the tree
when it is taken.** If W1.1 outcome (ii), skip Tier 2's W2.2 and go to §2 THE EXIT.

### TIER 2 — THE RULINGS THE MEASUREMENTS ENABLE (no builds; §5(4) provisional, each with a reversal)
- **W2.1 `4b-M3` — CLOSE IT, IT IS NOT A ROW.** Its whole note is *"on 3.2"* and its description is
  *"UIP object under PF (**= 3.2**)"*. It is **not separable** from the row it waits on, so it can never
  be measured independently. Rule it a **measured omission carrying 3.2's own verdict**. ⭐ **This alone
  closes acceptance item 2**, whose entire residue is `4b-M3`.
- **W2.2 THE `eps_ustar` SCORING CONVENTION** — on W1.1's evidence only, and **only if outcome (i)**:
  which arm is the wall, and does `OBJECT-MISMATCH/UNAVAILABLE` extend from `unemployment_rate_pp` to
  the other `eps_ustar` legs? ⛔ **Taken with no stage on the tree, or not at all.**
- **W2.3 DOES R17 REACH `3.2`?** §5(2)/R17's adjudicated `fx_q1_pos` re-pin is **UNUSED**. It is written
  for *"the first re-pin after a lagged-10y stage"*. Decide on W1.2's evidence whether 3.2 is that stage
  — ⛔ **and if it is not, say so and leave R17 unspent.** Do not stretch it.

**⛔ GATE 2 → 3:** Tier 3 opens **only** if W2.3 licenses a route past `FX_Q1_POS_PIN` **or** W1.2 shows
the pin is set on the shortcut rather than the ported structure. **If neither, Tier 3 DOES NOT OPEN** —
go to §2 THE EXIT. ⛔ **No FX row may be run "to see": §4's rule stands, a breach is a clause-1 failure.**

### TIER 3 — THE FX CHAIN, one row at a time, never a joint stage (§1.-324's lesson)
`3.2` (⭐ **already built and verified** — `apply_3_2.py`, 14 anchors resolving, unrun) → `3.3` → `1.3`
→ `3.1` re-land. **Phase 3's three-revert rule is re-armed with #1 spent (§5(1)): two more consecutive
build reverts re-park it, the finding is written, and the workflow jumps to §2 THE EXIT.**

### TIER 4 — THE DEPENDENTS, in the order their blockers clear
`3.6` (its object is now measured **not** to be the employment basing, §1.-370 — re-spec it before
building) → **`3.8C` re-land** (the port is sound; it needs the 5 legs not to flip, and W1.1 may have
removed 3 of them) → `5.5` → `3.7` → `3.5` → `3.4`.

### TIER 5 — CLOSE
Full battery; every §4 item-5 wall; session report. ⛔ **§5(3)'s versioned Check-W re-freeze is SPENT
(§1.-371)** — a further one takes a **new authorisation**, not this document's.

---

## §2 THE EXIT — and it is a real outcome, not a failure
⚖ **If GATE 1 or GATE 2 does not open, the workflow terminates at Tier 2 and the audit closes with a
FINDING.** That finding is already half-written by §1.-369/-370: *acceptance items 1 and 2 close with a
finding, not a build — the employment repair and the FX port flip the same legs, so neither lands alone
under clause 3 as written, and the twin's `eps_ustar` is not production's `eps_ustar`.* **Write it as a
close-out memo with each blocked row's measured reason, and stop.** ⛔ **Do not soften a clause, widen a
pin, or re-run a killed stage hoping for a different number.**

## §3 BUDGETS AND WALLS
`ROW_<id>.md` ≤ **60 lines** · register entry ≤ 8 lines of substance · SYNTHESIS **one sentence per row**
· session report only at Tier 5 or the Exit · `ladder-verifier` on **`opus`**, one call per row and a
second whenever a STOP changes a conclusion (**four reads on 2026-09-08, four STOPs, four correct**).

## §4 NOT AUTHORISED BY THIS DOCUMENT
Weakening clause 3 or any kill clause (**R14(iii), refused §1.-343**) · re-opening §1.-368's cross-model
FX-Q1 comparison · editing `dynare/` (a production defect is a **ticket**) · widening any wall, tolerance
or ratchet to make a stage pass · a second Check-W re-freeze · re-opening a CLAUDE.md closed item ·
taking an instrument or scoring decision **while a stage is on the tree**.
