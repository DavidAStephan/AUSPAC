<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: f0d889d0778b (UNCHANGED — no model edit) | repo-head: 01c68b35 | written: 2026-09-08 -->
# ROW KE1 — `t1b_sign_ok` INHERITS THE HARNESS'S OWN NEGLIGIBILITY FLOOR
Tag: L61B (L61A superseded — its own prediction K1 caught a label-precedence defect, fixed and re-run)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: dd_twin/parity/equivalence_battery.m, dd_twin/aux/clause3_scan.py
Snapshot: research/model_build/dd_twin_port/lean/snap_KE1/
## Object — ONE FUNCTION DISAGREEING WITH ITSELF, NOT A NEW RULE
⛔ **THIS CHANGES WHAT THE TWIN IS SCORED ON, WHICH IS THE P67D-CLASS MOVE. It is pre-registered in
full, the affected legs are NAMED IN ADVANCE, and it is a CONSISTENCY repair, not a relaxation:**
`equivalence_battery.m:44` sets `NEGL = 1e-2` and `:180` computes `m.negl = abs(cref) < NEGL` — *the
certified peak is so small production says nothing happens*. The verdict machinery already honours it:
all ten CERT-NEGLIGIBLE legs carry `tiers_missed = 23` or `13`-with-an-adjudicated-label, i.e. **tier 1
is not flagged**. But `lobe_row` — **which is handed `NEGL` at `:217` and does not use it** — computes
`:648  r.t1b = (r.t1b_val ~= 0) && (sign(r.t1b_val) == sign(m.cert));`, a raw sign test whose only
guard is *exactly* zero. `clause3_scan.py` reads that field. ⇒ **the same function applies the floor to
its verdict and withholds it from the field the kill clause reads.**
⛔ **THE CERT SIDE ONLY, AND THAT IS DELIBERATE.** `m.negl` is computed from the **certified** path,
which no twin change can move ⇒ **no loophole**. A TWIN-side floor would create one — *drive a leg to
zero and it can no longer be killed* — so it is **NOT built here** and is filed as a ruling question
(settle 3), even though it is the case that actually cost row 3.1.
## What it does
`lobe_row`: when `m.negl`, the leg leaves the sign-scored set — `t1b_ok = false`, `t1b = false`, and a
**new label `T1b-NEGL`** set regardless of tiers-missed (the existing `T1b-NA` label is only reachable
when tier 1 IS missed, which these legs by construction do not). `clause3_scan.py`: a transition into
`T1b-NEGL` is **explicitly not a kill** and prints its reason. ⚠ **Without that second half the fix
would itself KILL:** four negligible legs sit at `t1b_sign_ok = 1` with label `(none)`, so their
1 → 0 transition hits clause 3's **catch-all** (`else: CLAUSE-3 KILL, no qualification applies`).
## Predictions — the affected legs, named BEFORE the run
| # | prediction; ⇒ = what else would produce it |
|---|---|
| K1 | **exactly 10** legs leave the sign-scored set, and they are exactly the CERT-NEGLIGIBLE set: `eps_c/cpi_inflation_{qtr,yy}_pp`, `eps_ustar/cpi_inflation_{qtr,yy}_pp`, `eps_pop_bar/cpi_inflation_{qtr,yy}_pp`, `eps_wdr/cpi_inflation_{qtr,yy}_pp`, `eps_wdr/policy_rate_qtr_pp`, `eps_g/cpi_inflation_qtr_pp` ⇒ any 11th leg means the floor is catching something it should not |
| K2 | the **four** at `t1b_sign_ok = 1` (`eps_wdr/cpi_inflation_qtr_pp` cert **0.000373**, `eps_wdr/cpi_inflation_yy_pp` 0.00139, `eps_wdr/policy_rate_qtr_pp` 0.0063, `eps_g/cpi_inflation_qtr_pp` −0.006573) go `1 → 0` labelled `T1b-NEGL`, and `clause3_scan` reports **CLAUSE 3: PASS — no kill** ⇒ a kill here means the second half of the fix is not wired and the repair would revert its own stage |
| K3 | **NO leg whose certified peak is ≥ NEGL changes `t1b_sign_ok`**; in particular `eps_g/real_exchange_rate_pct` (cert −0.1276) stays scored and armed ⇒ if it moves, the floor is leaking past the cert test |
| K4 | `mod_sha1 f0d889d0778b` unchanged, **no scored leg value moves**, TOTALGAP/INSIDE/FRAGILE all at pin — this touches scoring metadata, never a number ⇒ any moved value means the edit reached the model |
| K5 | the **15-leg kill-exposure set** (`sign_ok = 1`, `\|twin@certQ\| < 2e-2`) shrinks by exactly the 4 of K2, to **11** ⇒ the remaining 11 are cert-material and stay armed, which is the intended outcome, not a shortfall |
## Controls
**C1** the ten are read from the **equivalence verdict** (`CERT-NEGLIGIBLE`), not from a list I typed —
the two sets must agree exactly. **C2** ⛔ **NEGATIVE, AND IT MUST BE SEEN TO FAIL:** with the
`clause3_scan` half reverted, the same battery **must report 4 kills** — proving the catch-all hazard is
real and that the second half is load-bearing. **C3** `eps_g/real_exchange_rate_pct` — row 3.1's own
kill leg — must remain **scored** (cert 0.1276 ≥ NEGL), demonstrating the fix does **not** retrospectively
excuse the revert that motivated the investigation. **C4** `diff_legs.py` must report no value change.
## VERDICT — read against **`L61B`**. `L61A` is superseded: **its own prediction K1 caught a defect in the fix**, repaired and re-run.
| # | MET? + evidence |
|---|---|
| K1 | **MET on L61B, MISSED on L61A — and the miss was the row's best moment.** `CERT-NEGLIGIBLE 10 ; labelled T1b-NEGL 10 ; spurious 0`. On `L61A` it was **6 of 10**: four legs *do* miss tier 1 (`tiers_missed = 13`), so the downstream tier-1 guard fired and **overwrote `T1b-NEGL` with `T1b-NA`**. Benign then — those legs sit at 0 and a kill needs 1 → 0 — but a **live hazard one step removed**: a 0 → 1 improvement followed by a 1 → 0 would carry `T1b-NA` into clause 3's catch-all and kill spuriously. Fixed by making the negligibility label win, and re-run |
| K2 | **MET** ⇒ the four predicted legs go `1 → 0` labelled `T1b-NEGL` — `eps_wdr/cpi_inflation_qtr_pp` at cert **0.000373** among them — and **`CLAUSE 3: PASS — no kill`** |
| K3 | **MET** ⇒ `eps_g/real_exchange_rate_pct` (cert **−0.127553**) stays **scored**, label `LOBE-ORDER`, `sign_ok 1`. **The fix does NOT retrospectively excuse row 3.1's revert**, which is the point of the control |
| K4 | **MET** ⇒ `mod_sha1 f0d889d0778b`, `endo 374 / exo 122 / param 738` unchanged; `diff_legs`: **"no leg changed — verdict, peak quarter or value. IDENTICAL."** |
| K5 | **MET** ⇒ kill-exposure set **15 → 11**, exactly the four of K2. The remaining 11 are cert-material and **stay armed** |
**Controls.** **C1** the ten are read from the equivalence verdict, and the two sets agree exactly (10/10, 0 spurious). ⛔ **C2 FIRED, AND IT IS THE ROW'S LOAD-BEARING RESULT:** with the `clause3_scan` half reverted, the same battery reports **`CLAUSE 3: KILL (4)`** — so **the fix without its second half would have reverted its own stage**, and the catch-all hazard is demonstrated, not argued. **C3** row 3.1's kill leg remains armed (K3). **C4** no value moved.
**Clause line.** Clause 1 PILOT ALL PASS · clause 2 every ratchet at pin · **clause 3 PASS** · clause 4 all four controls fired, **C2 seen to fail** · clause 5 Check H PASS. ⚖ **LAND.**
**Settles:**
1. ⭐⭐⭐ **ONE FUNCTION WAS APPLYING ITS OWN NEGLIGIBILITY FLOOR TO ITS VERDICT AND WITHHOLDING IT FROM THE FIELD THE KILL CLAUSE READS.** `equivalence_battery.m` sets `NEGL = 1e-2` at `:44`, computes `m.negl` at `:180`, hands `NEGL` to `lobe_row` at `:217` — and `lobe_row` never used it, so `t1b_sign_ok` was a raw sign test whose only guard was *exactly* zero. Ten legs were sign-scored against certified peaks of **3.7e-04 … 6.6e-03**, four of them at `sign_ok = 1` with **no label**, i.e. one flip from clause 3's **catch-all**. A stage could have been reverted on a leg where production's own response is **0.0004**. ⛔ **This is a consistency repair, not a relaxation** — the verdict already withheld the tier-1 flag for exactly these legs.
2. ⛔⭐⭐ **THE CERT SIDE ONLY, AND THE TWIN SIDE IS DELIBERATELY LEFT ARMED.** `m.negl` reads the **certified** path, which no twin change can move ⇒ **no loophole**. A TWIN-side floor would create one — *drive a leg to zero and it can never be killed* — so it is **not built**, even though the twin side is what actually cost row 3.1 (`eps_g/real_exchange_rate_pct`, twin **−0.000752 → +0.00504** against cert **−0.1276**, a stage reverted on a value **0.6 % of its target**). ⚖ **FILED AS A RULING QUESTION:** should a leg whose *twin* response is a rounding error relative to a material certified response be able to kill a stage? It is a real trade — 11 legs remain armed at |twin| < 0.02 — and it is the principal's, not a guard's.
3. ⭐⭐ **AND THE PATTERN IS SYSTEMIC EVEN THOUGH THE INSTANCE IS NOT.** The harness carries **13 raw sign tests and exactly ONE has a magnitude floor** (`equivalence_battery.m:624`). Six of the unguarded twelve **gate**: `monetary_irf` P1/P4/P8, `pf_monetary_irf:253` (*"the sign leg still BLOCKS"*), `hyb_monetary_irf:434`, and `govt_shock`'s WALL G1. They are safe **today by magnitude, not by construction** — certified peaks 0.075…2.32, twin peaks 0.044…3.19. ⚠ **The thinnest is `pf_monetary_irf`'s unemployment leg: twin +0.0437 against certified +0.2880** — the row-3.1 shape (twin near zero, cert material) in a leg that BLOCKS. `cutover_package:177`'s sign count is printed only and gates nothing.
