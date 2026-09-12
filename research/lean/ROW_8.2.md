<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: adb82db6 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-12 -->
# ROW 8.2 / 8.3 / 8.4 — NOT BUILT: PHASE 8's DEPENDENCY GRAPH CLOSES ON A RULING, AND THAT IS THE FINDING
Tag: (none — no battery spent, no `.mod` touched, nothing applied)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ eab3e7a3   <!-- v2 -->
Files: research/lean/ROW_8.2.md
Snapshot: (none — nothing is edited by this row)

## Object
Driver §4 Phase 8 sequences **8.1 NFA → 8.2 10-y PV → 8.3 rlong → 8.4 UIP belief states → 8.5 T1**.
8.1 reverted (§1.-407). This row records, from the reverted rows' **own committed verdicts**, why
8.2–8.4 are not built next, and files the ordering question. **It spends no battery**, because the
evidence needed is already on disk and re-measuring it would cost ~40 minutes to reproduce a number
the register already carries.

## The graph, each edge from a committed artefact rather than from reasoning
| edge | evidence |
|---|---|
| **8.4 → 8.1** | `ROW_3.2b.md`'s verdict, in its own words: *"the retired shortcut `−au_s_uip·AU_I10Y_GAP` was the **only term giving the permanent-supply RER legs their certified sign** … and production carries them through `alpha_s_nfa` (ledger row 3.7: 77–82 % of its certified depreciation) — **a leg the twin lacks**"*, and *"**3.2b re-lands only once these two legs do not flip**"*. The leg it names is 8.1's. `[stated]` |
| **8.1 → row 11.5** | measured this session (§1.-407): clause 1's PF `FX_PHASE_PIN` breaches at 0.147809 against a pin of exactly 0.000000, and the horizon sweep classifies the breach **PHASE-PROPERTY** (hump Q175, identical at T = 200/300/400). Re-posing that wall is a principal's ruling; the pin's own machinery refuses an upward re-pin even inside tolerance. `[stated]` |
| **8.2's failure mode is the wiring 8.4 replaces** | `ROW_3.1.md` P4/P5: with the 10-y moved to a **lagged** geometric PV, `fx_ok` goes false in **both** regimes — R0 `irf_s(1) = +2.361594e-08`, PF `fx(1) = −2.613352e-04`, against a pinned ≈ −4.12e-02. **The Q1 FX response collapses**, and §1.-382 measured that the contemporaneous shortcut `−au_s_uip·AU_I10Y_GAP` is **100 % of Q1 FX**. A lagged 10-y therefore leaves Q1 with nothing to read. `[stated]` for both measurements; ⚠ **`[inferred]` that 8.4 would fix it** — whether the belief-state PV `AU_PV_I_UIP` has a Q1 impact is a separate question this row does **not** measure and does **not** claim |

⇒ **8.4 needs 8.1; 8.1 needs a ruling; and 8.2's own measured kill is in the term 8.4 replaces.**
8.3 (`alpha_s_rlong`) reverted inside the L35B joint with 3.1 and 3.2 and has never been measured
alone. ⛔ **Building 8.2 now would spend a battery to re-measure `fx_ok = false` on an object whose
failure the register already carries to five decimals** — and clause 1 is untouched by R43–R48, so
the outcome is not in doubt.

## ⚖ WHAT IS FILED, AND WHAT IS NOT CLAIMED
**Filed with row 11.5** (which already holds the `fx_phase` question): the **ordering** question.
Driver §4 justifies NFA-first on R32's ground — *"the only right-signed carrier for the two
permanent-supply RER legs"* — and that ground is **confirmed** by 8.1's measurements. It gives no
ground for **8.2 before 8.4**, and the two rows' own verdicts point the other way. ⚠ **The joint
route is not free either:** `apply_3_7.py` and `apply_3_2b.py` **conflict on an anchor** — 3.7
inserts its exogenous block exactly where 3.2b expects `AU_TAU_CIT_GAP\n;\n` (verified by applying
3.7 and dry-running 3.2b on top: *"anchor found 0 times"*). A joint 8.1+8.4 build is therefore a
deliberate edit to a reverted row's apply script, not a re-run, and it should be **licensed rather
than improvised**.
⛔ **NOT CLAIMED:** that a joint 8.1+8.4 build would land. 8.1's clause-1 breach is in the PF FX
*phase*, and 8.4 rewires the FX *level* equation — whether that changes the Q175 hump is unmeasured
and is exactly the sort of thing this programme has been wrong about before.
⛔ **NOT CLAIMED:** that 8.2 or 8.3 are unsound. Neither has been measured under v2, and 8.2's
payload at L54A was **10-y +0.2058 pp, INSIDE both class bands** — the object driver §4 names as
8.2's class exit. Its problem is sequencing, not specification.

**Clause line:** 1–5 **NOT MEASURED** — no battery was run and this row says so rather than
reporting "not tripped". ⚖ **FILED, NOT BUILT.** Phase 8 continues at **8.5**, which is the one row
in the phase that does not touch the FX chain.
