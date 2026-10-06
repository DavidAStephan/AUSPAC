# PRE-REGISTRATION — DEEP PUSH PHASE A (the MATLAB-free scoping repair)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: `endo 297 (aux 64) | orig_endo 233 | exo 105 | param 659`, `mod_sha1 0633c0ed9193` (the state this was written against) | repo-head: 2383a4d6 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30 -->

Written **before** any edit. Driver: `research/model_build/dd_twin_port/DEEP_PUSH_dd_twin_M6_STAGE8.md` §4 Phase A.
Baseline verified this session: head `2383a4d6`, tree CLEAN; guards `B/C/D/F/L/R/S/T/V/Y` PASS,
`X` 2 OPEN, `Z`(36)/`U`/`W` FAIL; Check C COVERAGE 104/377 = 27.6 %, UNADJUDICATED 157,
PORTABLE NOW 8; waves `0:104 1:40 2:10 3:2 CYCLE:221`.

---

## ⚖ AMENDMENT TO THE DRIVER, MADE BEFORE THE RESULT AND WITH THE REASON GIVEN

The driver's A1 says: *"emit `reads_contemp` beside it and compute **`blocker`/`wave`** from the new
column"*. **I am amending that to: compute `wave` from `reads_contemp`, and keep `blocker`'s
existence semantics on the full `reads` set (minus shocks, per A2.3), flagging lag-only cases with a
distinct `UPSTREAM-LAG:` prefix rather than collapsing them to `NONE`.**

**Why — and the evidence is the driver's own worked example.** `blocker` and `wave` answer two
different questions:

| column | question | is a LAG edge a relaxation? |
|---|---|---|
| `wave` | must these equations port **together**? | ⭐ **YES.** A predetermined reference can never be a simultaneity, so a lag edge must not create a `CYCLE`. This is the real defect and it is exactly what §1.-206(1) proved for `dln_Q_nmk_dem`. |
| `blocker` | does the twin **carry the name** this equation reads? | ⛔ **NO.** `AU_X(-1)` cannot be written unless `AU_X` is declared. A lag changes the ordering constraint, not the existence one. |

⭐ **The decisive evidence is that the row landed `PARTIAL`.** `dln_Q_nmk_dem`'s
`blocker = UPSTREAM:yhat_nmk_dem` was **correct**: it predicted the row could not reach full
fidelity, and the row indeed landed `PARTIAL` (`coverage_map_pin.txt:222`) precisely because the
`- theta_dem_nmk*yhat_nmk_dem(-1)` leg had to be **dropped** for want of `AU_YHAT_NMK_DEM`. What was
false was `wave = CYCLE` — the claim that eleven other rows had to port with it. Collapsing that
`blocker` to `NONE` would have replaced a true warning with a false all-clear, and manufactured
`PORTABLE NOW` counts for rows that can only land `PARTIAL`. §0(6): *a coverage number nobody has
argued is worth less than a smaller one that is true.*

⛔ The amendment **cannot weaken** the driver's pre-registered A1 outcome, because that outcome
(*"the whole 157-row remainder is reachable in 11 waves with ZERO structurally blocked"*) is a
statement about the **`wave` column**, which I am fixing exactly as specified.

---

## PREDICTIONS

| # | prediction | kill clause |
|---|---|---|
| **P1** | With contemporaneous-only edges the `CYCLE` count **falls sharply** from 221, and **every** UNADJUDICATED row acquires a finite wave (0 rows left `CYCLE`). | any UNADJUDICATED row still `CYCLE` ⇒ P1 killed, report the residual cycle and its edges |
| **P2** | The number of waves needed is **11** (the driver's measured figure). | ⚠ **NOT a kill clause** — this is the driver's number measured with its own prototype, and my `blocker` amendment does not touch `wave`. A different count is a *finding about the prototype*, reported either way. |
| **P3** | A2.3: filtering production `varexo` out of `blocker` moves rows off `UPSTREAM:`. Measured pre-edit on the raw scan: **73** rows have their contemporaneous missing-read set consist ONLY of production shock names. The driver says **six** UNADJUDICATED rows list *only* `eps_*`. Both cannot be right about the same population; I predict the driver's **6** is the count over **UNADJUDICATED rows whose `blocker` string contains only `eps_*` tokens**, and my 73 is over all 377 rows including already-ported ones where `blocker` is `--`. | if restricting to UNADJUDICATED-with-`UPSTREAM:` does not reproduce ~6, P3 is killed and I report the true number |
| **P4** | `COVERAGE` is **unchanged at 104**. Phase A edits a *scoping* artefact; it adjudicates nothing. | any COVERAGE move ⇒ the tool change touched the pin semantics, which it must not |
| **P5** | Check C's **S1 freshness** leg goes FALSE on the first run after the tool edit and returns TRUE once `coverage_inventory.csv` is regenerated and committed **in the same commit**. | S1 TRUE immediately ⇒ the edit did not change the artefact, i.e. it did nothing |

## CONTROLS — shown to be able to FAIL

- **NC-A** (driver's): no twin equation may hold both `PORT` and `SUBST` in the pin. **Run it now,
  before the edit, and confirm it reads 0**; re-run after every pin edit.
- **NC-B (new, structural):** the `contemp()` extractor must classify a *known* lag edge as lagged.
  Asserted on the adjudicated case `dln_Q_nmk_dem` / `yhat_nmk_dem` (`au_pac.mod:3183`): the name
  must be in `reads` and **absent** from `reads_contemp`. ⭐ This control **fails on the unfixed
  tool** — confirmed by construction, since the unfixed tool has no `reads_contemp` at all — so it
  is measured on the new code, and it is STRUCTURAL (a named edge), not a count (rule 19).
- **NC-C (new, structural):** a name that appears **both** contemporaneously and at a lag in the same
  RHS must stay in `reads_contemp`. Without this the regex would drop legitimate simultaneity and
  *understate* the cycle. To be asserted on a real case found in `au_pac.mod`, named in the findings.

## WHAT I AM NOT PREDICTING

- I am **not** predicting how many rows Phase B will hold. Phase A's job is to make the work-list
  true, not larger.
- I am **not** predicting the PORT-audit (A3) outcome in either direction. STAGE 8 STEP 1 found 8 of
  28 false; that rate does not transfer to a different population.
