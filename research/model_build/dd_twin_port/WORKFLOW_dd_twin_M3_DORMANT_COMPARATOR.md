# ⛔⛔ WORKFLOW — THE DORMANT COMPARATOR, THEN THE THREE BLOCKS IT BLOCKS

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: f2f994491e73 | repo-head: 55bb1d08 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-26 -->

> ## ✅ STATUS 2026-08-27 — **STAGE B DONE TOO. `MEAN(LIVE)` 85.6 → 90.6 %.** Next: consumption onto the core.
> Register **§1.-177**; rule `DECISION_RULE_M3B.md`; findings `FINDINGS_M3_STAGE_B.md`.
> Twin `a88a837bf64d` → **`e7700e966cde`**.
> - **The four-sector gap distribution is restored** in the shared core and in `dwelling`'s target
>   law. `pQ_nm` 73.5→**88.6**, `ib_nm` →**98.8**, `ih` →**99.96**, MEAN(RESYNC) →**99.6 %**.
> - ⛔ **`c` is UNCHANGED at 83.3 %** — `consumption.mod` does not include the core, and that was
>   scoped BEFORE the run (`DECISION_RULE_M3B.md` §6.0), not discovered after. **It is the whole
>   remaining LIVE prize and is the next registered step.**
> - ⭑ The **§1.-176 `ib_nm/g_gap` adjudication is RETIRED** — right-signed now — and **my earlier
>   refutation of its cause is WITHDRAWN**: it tested production's weights, but the twin's defect
>   was a law/weight PAIRING production cannot express.
>
> ## ✅ STATUS 2026-08-26 — §1 RULED AND BUILT, §2 ADJUDICATED, STAGE A COMPLETE.
> Register **§1.-176**; findings `research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/FINDINGS_M3_STAGE_A.md`.
> Twin `f2f994491e73` → **`a88a837bf64d`**. Nothing committed.
> - **§1 → option (a) RESYNC**, built as `dd_twin/aux/regen_prod_h.py` (validated to **8.3e-17**
>   against production's six frozen vectors). ⛔ **It is a NO-OP for five of six blocks** — only
>   `ih` had PAC drift — so the driver's premise that all three lacked a valid comparator is
>   **CORRECTED**: `ib_nm`'s and `n_nm`'s scores were real all along.
> - **§2 adjudicated** with all ten leg movements; `ib_nm` 7→8 EXPECTED, `wages` 2→5 re-pinned
>   with **one regression disclosed**. ⭑ Doing the arithmetic exposed that **TOTALGAP is not
>   injective** — Check Z gains an **INSIDE ratchet (S5)** and a **regression register (S6)**.
> - **STAGE A done:** `ih` 0.67→**86.04 %**, `n_nm` 14.92→**99.99 %**, `ib_nm` 5.29→**97.85 %**.
>   ⛔ **MEAN(LIVE) is UNCHANGED at 85.6 %** — these three are DORMANT.
> - ⛔ **TOTALGAP 99→103, INSIDE 12→8, LEFT FAILING FOR THE PRINCIPAL** (pre-registered, not a
>   kill clause). ⭑ **Five of six new DEFECTs are `dwelling_investment_pct`** — the degradation is
>   now **localised to the ported blocks**, the opposite of M2's pattern, and it is §1.-136's
>   thesis as a measurement.
> - ⚠ A **second ruling** was needed and taken: Check B's `INERT` adjudication now extends to
>   **below-`H_FLOOR`** loadings, gated on a verdicts row. It exists for exactly one state today
>   (`ib_nm/g_gap`), whose cause is **UNEXPLAINED after two refuted hypotheses**. **STAGE B must
>   RETIRE that row, not restate it.**

**Invoke:** *"read and implement research/model_build/dd_twin_port/WORKFLOW_dd_twin_M3_DORMANT_COMPARATOR.md"*

⭑⭑⭑ **THE STANDING PROGRAMME IS `research/model_build/dd_twin_port/WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md`. READ IT
FIRST.** This document continues its M2 and opens M3. It does not supersede it.
Then read `research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/FINDINGS_BELIEF_CORE_FANOUT.md` — the
evidence for everything below — and the six `PORT_SPEC_*.md` beside it.

---

## §0 STATE — verify every line before trusting it

- Repo head **`55bb1d08`** (M2, pushed). Twin **`f2f994491e73`**. Production **`81152876…`**,
  READ-ONLY, never re-run. ⚠ The twin hash MOVED at M2 — `6bedf259de8e` is stale in older docs.
- **Check B MEAN(LIVE) REPRODUCED 85.6 %, sign 18/18.** Per block: `ib_m` 100.0, `c` 83.3,
  `pQ_nm` 73.5 — all three LIVE. `ib_nm` 5.3, `ih` 1.1, `n_nm` 14.9 — all three **DORMANT**.
- **TOTALGAP 99** = DEFECT **26** + ATTRIBUTED-UNPORTED **73**. INSIDE 12, ATTRIBUTED-LEDGER 0.
- Guards **V/T/X/L/R/S/C/B PASS**; **Z FAIL(26)** by design; `CONTROLS: ALL FIRE`;
  **PILOT GATE: ALL PASS**; battery clean, no aborts (`dd_twin/M2STAGE3D.done`).
- ⛔ **TWO RATCHETS LEFT DELIBERATELY FAILING FOR YOU** — see §2.

## §1 ⚖⚖ THE DECISION THAT GATES EVERYTHING ELSE — and it is the principal's

**Check B scores the twin against production's frozen `h_pac_<block>_*` literals. In REGIME=0,
production's default, only three blocks READ those literals** `[stated]`:

| block | REGIME=0 form | `au_pac.mod` |
|---|---|---|
| `c` / `pQ_nm` / `ib_m` | frozen `h_pac_*` | `:2127` / `:2207` / `:2395` |
| `ib_nm` / `ih` / `n_nm` | **analytical `kappa_pac_*`** | `:2226` / `:2181` / `:2250` |

Production's own words (`au_pac.mod:2246-2249`): the `h_pac_n_nm_*` parameters are *"the DORMANT
omega record — exactly the standing convention for the ib/ih kappa blocks, whose `h_pac_ih_*`
and `h_pac_ib_nm_*` vectors are likewise dormant-but-regenerated"*.

⛔ **And `ih`'s dormant vector is minted at the WRONG DISCOUNT.** `satellite_fidelity_pin.txt:60`
(Check N) warned before the fact: *"`b0_ih` … sets the discount … satellite at PRE-PROMOTION
**0.2974** while the live model runs **0.5397** … if `h_pac_ih` is ever revived, THIS MUST BE
SYNCED FIRST."* Check B revived it. ⇒ **the `ih` port was killed by a bad measurement**:
regenerate at the live `b0_ih` and `h(ih_hat) = 0.32951324`, the twin's number to 8 s.f.

**⇒ THREE BLOCKS HAVE NO ACCEPTANCE TEST. Choose one, and it decides M3's shape:**

- **(a) RESYNC — recommended.** Recompute the comparator from production's compiled values at the
  **live `b0_*`**, read-only, no production run. It is Check N's own instruction; the `ih`
  evidence says it resolves that block's apparent 2.58× to ≈1.00×; and `PORT_SPEC_ih.md` records
  a MATLAB-free reimplementation of `hVectors.m` that reproduces production's literals to
  **4.7e-17**, so the machinery already exists. ⚠ It still scores a DORMANT object, and the
  report must say so on every line.
- **(b) RESCORE against `kappa_pac_*`** — the form production actually runs. Most faithful,
  largest build: the kappa form is `kappa*(anchor − target)`, not `Σ h_j·state_j`, so it is not
  commensurable term-by-term with the twin's minted h. Needs a new instrument, not a new bridge.
- **(c) SCOPE OUT** — rule the three out of Check B and score them only on IRF equivalence.
  Cheapest, and it gives up per-coefficient testing on half the belief layer.

⛔ **Each changes what a tier SCORES ON, which §0 of the M2 driver reserves to the principal.**
**Do not start §3 until this is ruled.** ⚠ **Do not weaken Check B to land a block.**

## §2 ⛔ TWO RATCHETS LEFT FAILING ON PURPOSE — adjudicate, do not silently re-baseline

`check_equivalence.py` reports `unported:ib_nm ROSE 7 → 8` and `unported:wages ROSE 2 → 5`.
The **total** ATTRIBUTED-UNPORTED FELL 74 → 73; the composition shifted. The ratchet is per-block
monotone-downward, so a composition shift trips it even when the total improves.
⭑ **Raising a monotone-downward ratchet is a LOOSENING, not a measurement**, so M2 did not do it.
§1.-167(1) rules a per-block UNPORTED rise EXPECTED when DEFECTs are paid — **apply that ruling
explicitly, per block, with the arithmetic, or fix the legs.** Do not do it as a side effect.

**Also standing, and NOT to be reinterpreted to fit:** the pre-registered `a_pQ_u` rule
(`DECISION_RULE_apQu.md`) commits both ways on WALL 6's reading of a **standalone `ll` component
on `AU_U_GAP`**. That component no longer exists — `var_piQ_hat` is ported as ONE component — so
reverting "the component" would now mean reverting production's whole target law. **Re-register it
against the ported structure before WALL 6 decides anything for `pQ_nm`.**

## §3 THE WORK, once §1 is ruled

**STAGE A — the three DORMANT blocks**, in the order their specs already establish. Every spec is
written, carries §4's seven items, and two carry findings that change the job:
- **`n_nm`** — `PORT_SPEC_n_nm.md`. Predicts REPRODUCED 14.9 → **99.7 %**. ⭑ It establishes that
  §1.-99's kill is VOID: both links are already cut (`b0_n` is imposed post-NLS, and the killed
  ρ=0.9863 was an artefact of estimating non-demeaned population growth against production's
  compiled `rho_pop` = 0.5579). ⚠ Its `AU_U_GAP` sign is the kill risk and the spec refuses to
  guess it.
- **`ih`** — `PORT_SPEC_ih.md`. Sources already exist in `dd_twin/CORE_proof/*.ported`. ⭑ Its §(b)
  **REFUSES** the best-scoring option (`a_ih_y*w_qn_nm`, REPRODUCED 26.08 %) as anti-faithful —
  *"only argument for it is the score"*. Keep that refusal.
- **`ib_nm`** — `PORT_SPEC_ib_nm.md`. 75.8 % shared core + one equation; recipe exists as M2
  Amendment 3 under `dd_twin/M2c_killed/`.

**STAGE B — M3 proper**, which several M2 disclosures now name as the blocker:
`yhat_nmk_gap` and `yhat_dw_gap` (non-market and dwellings VA gaps) are MISSING from every block's
vector, and `AU_Y_GAP` substitutes 1:1 for production's `yhat_nm` throughout — measured at
**1.58×** in `pQ_nm` and **2.06×** in `c`. M3 builds the objects that retire that substitution.
⚠ **`c`'s `AU_Y_GAP` at 2.06× sits JUST outside the 2× band.** It was NOT tuned, and the pin says
so. Do not nudge it — fix the object.

## §4 HOW TO RUN IT — the machinery M2 built, and what it CANNOT see

```
zsh dd_twin/run_block_check.sh <block> <tag>    # block -> build_joint -> Check B, <1 min
zsh dd_twin/run_step.sh <tag>                   # the full battery, ~15 min
```
⭑ `build_joint` is IN the block loop deliberately: Check B reads the JOINT model, so a block run
alone scores the PREVIOUS wiring and reports "no change" for a port that landed.

⛔⛔ **THE BLOCK CHECK STRUCTURALLY CANNOT SEE THREE THINGS, and each cost a 15-minute battery:**
1. **`dd_twin/pe_eval_names.m`** — called by `pilot_gate` and `twin_baseline`, never by a block.
   ⚠ **Never put a comment-only line inside its cell braces**: `...` continues a row but a
   comment line does not, and the next entry starts a SECOND ROW. The error points at
   `names = {`, not at the comment.
2. **`pilot_gate.m`'s WALL 6 `llblocks` table** — a hand-maintained `(component, state, weight)`
   map. ⛔ **REMOVING A COMPONENT RENUMBERS EVERY LATER ONE** (consumption went 7 → 5 and
   `AU_TAU_PAYG_GAP` moved from `component7` to `component5`), so a surviving row can silently
   point at the WRONG STATE. **Read the true numbering from the compiled
   `h_pac_<prefix>_component*_var_*` names.** Two asserts now fail loudly instead of dying inside
   `pval` — they were added because this cost a full battery.
3. **`parity/*.m` readers of retired parameters** — `tot_parking` read `au_ib_m_o_drift` after the
   port deleted it. **Grep the whole of `dd_twin/` for any parameter you retire.**

**ADDING THE SHARED CORE TO A BLOCK — the integration cost `prices` paid, so you don't:**
- It is **THREE includes, not one**: `belief_core_decl.inc` after the `parameters` block,
  `belief_core_vals.inc` immediately before `var_model`, `belief_core_eqns.inc` inside `model;`.
  `eqns` alone gives `Unknown symbol: AU_Y_GAP`.
- **Sweep ALL TWELVE core states against the block's `var`/`varexo`**, not one at a time. A
  `varexo` collision gives `declared twice with different types` (it was `AU_PIBAR` in `prices`).
- **`structural` is REQUIRED** on `var_model` once the core is in — its laws are
  contemporaneously triangular (production's own `A0`).
- **`set_param_value` goes AFTER `dynare(...)`**, or you get `Dot indexing … type double`
  pointing at `set_param_value`, not at your line.
- **A tag must be immediately followed by its equation** — inserting between `[name='X']` and `X =`
  gives `syntax error, unexpected '['`.
- ⛔ **NO core equation is ever cherrypicked.** A state whose companion law is its ONLY law MUST
  be (Check S caught `AU_PQ_HAT` exogenous-in-joint — a dead channel passes every stability test).
- **An AR state must NOT go in `pe_eval_names`** — definitional series only.

## §5 THE LESSONS THAT COST M2 MOST — read before touching anything
1. ⭑⭑⭑ **A PROOF ON ONE BLOCK IS NOT A PROOF OF A SHARED ARTEFACT.** The core was "PROVEN on
   dwelling" and carried three unit-class errors dwelling's h had no weight on.
2. ⭑⭑⭑ **VERIFY THAT A FIDELITY METRIC COMPARES THE OBJECT PRODUCTION RUNS.** A correct `ih` port
   was reverted because the scoreboard was wrong.
3. **A REPORT TOKEN IS NOT PROOF THE RUN HAPPENED.** `PRICES BLOCK: PORTED` sat on disk through
   seven consecutive aborts. Judge by the abort counter AND a number that should have moved.
4. **A VERIFICATION STEP THAT FAILS FOR ITS OWN REASONS IS AS MISLEADING AS NONE.** A checker
   matched `names = {` inside its own comment and reported a correct file broken.
5. **SEPARATE INSTRUMENT FROM PORT IN EVERY NUMBER YOU QUOTE.** Of `pQ_nm`'s 2.2 → 73.5 %, about
   2.8 pp is measurement completion. The pin says so.
6. **A BRIDGE WITHOUT A `STATE` ENTRY IS DEAD CODE THAT READS AS A FIX** (the `yhat_us` pair).
7. **BACK UPS INSIDE `dd_twin/` ARE SCANNED AS LIVE SOURCE.** Suffix them (`.presession`), or
   Check T/R adjudicate your own backups.

## §6 NON-NEGOTIABLES
Production (`dynare/`) is **READ-ONLY and never re-run**. **Do NOT re-estimate during the port**
(§1.-136; that is M8). **Do NOT substitute an object for a missing one** — a missing object is a
`DATA:` blocker and the block stops. Comparator bands are WARNINGS; gate walls BLOCK. Mark claims
`[stated]` / `[inferred]` / `[assumed-absent]`. **Record a kill as fully as a landing, and report
what got WORSE as prominently as what improved.** **When a measurement refutes something you
published, WITHDRAW IT IN THE RECORD.** **Never commit, push, branch or stash unless the user asks.**
