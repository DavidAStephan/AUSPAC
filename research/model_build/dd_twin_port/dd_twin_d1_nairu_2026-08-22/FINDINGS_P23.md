# FINDINGS P23 — ⭑⭑⭑ **the principal's ruling is DELIVERED.** `res_carry='hosts'`/12 ships; `PARITY 2: ALL WALLS PASS`.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: bb119452 (dirty — §1.-118) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

Rule `DECISION_RULE_P23.md` (pre-registered, **not edited after**). **Live change**:
`auspac/parity/auspac_baseline.m`, two lines. This **executes the standing ruling** of
`DECISION_RULE_H.md` clause 1 — course (a) — reserved at §1.-105 and given on 2026-08-23. No new
decision is taken here.

## §1 The result

| | pre-flip (`bb119452`) | post-flip |
|---|---|---|
| **WALL T7** mean `AU_Y_GAP` Q41–200 | **+0.06330** ❌ | **−0.00507** ✅ |
| **PARITY 2** token | `WALL FAILURE — T7 LEVEL WALL` | ⭑ **`ALL WALLS PASS`** |
| **PF phase-2 LEG C** | 1.177e-04 | **7.539e-05** (wall 1e-3) — *better* |
| **LEG B** | 4.381e-16 | **4.417e-16** |
| `T_valid` | 520 | **520** ≥ `T_ec` 346 |
| staged-attribution rows | — | **bit-identical** |
| pilot gate | `ALL PASS` | **`ALL PASS`, 0 non-stamp lines** |
| every parity sign wall + `fx_ok` | true | **true** |

**No kill clause fires.** Eleven tokens: ten unchanged, and the eleventh (`PARITY 2`) is the one
change **excluded from clause 7 by construction** because it is the flip's own purpose.

⭑ **`PARITY 2: ALL WALLS PASS` for the first time in this chain**, and WALL T7 was **not touched**
to get there — the principal's second ruling ("leave T7 alone") is honoured, and T7 now passes on
its own written terms.

## §2 The three kills are all closed, by measurement

* §1.-106's — **mis-attributed** (rules L/M: the live PF path *does* take the convention; what broke
  was `pf_phase2_probe`'s unpinned trend-OFF leg, pinned at `:135` since §1.-107).
* §1.-107's **LEG B** — **void on the current harness**; §1.-114 measured 4.417e-16 under §1.-112's
  `TOL_REL` re-pin, and this run reproduces **exactly that number** on the live battery path.
* §1.-115's **K5** — the shocked solves stalling against an ∞-norm stopping rule while their
  `relres` was 1.346e-11, *inside* the 1e-10 wall. That is §1.-95's debt, **paid at §1.-117**.

## §3 Predictions scored — seven of seven

| | outcome |
|---|---|
| **P-JJ1** ⭑ all four solves CONVERGED on the **adopted call path**, LEG C finite < 1e-3 | **HOLDS** — LEG C **7.539e-05**, which is §1.-116's prototype value *and* §1.-107's recorded value, **to four digits**. Declining to predict the number was right; that it came back identical is what shows the adopted path and the prototype are the same object. |
| **P-JJ2** T7 and T7-D read the same value | **HOLDS** — both −0.00507 |
| **P-JJ3** T7 `true`, `PARITY 2` token changes | **HOLDS** |
| **P-JJ4** D-LEGC-DIM bit-identical | **HOLDS** — the whole staged table is bit-identical |
| **P-JJ5** business investment largest parity-1 mover, ~**14.9 %** ± 3 pp | **HOLDS — 14.88 %** (6.45 → 7.41 % of certified). ⭑ A **size** was predicted this time and it landed, because §1.-115 measured it at the shipped `res_window` = 12 |
| **P-JJ6** every sign wall and `fx_ok` hold | **HOLDS** — `SIGN passes on ALL EIGHT legs`; `fx_ok` true in both exhibits |
| **P-JJ7** the `ALL PASS` tokens, phase-0, `T_valid` | **HOLDS** |

## §4 ⚠ The publication obligation (clause 8), discharged

A convention change legitimately moves the IRFs — unlike a stopping-rule change, which may not.
Every peak keeps its **sign** and its `wall` column; the magnitudes that moved:

**Parity-1 (backward, twin as % of certified):** business inv **6.45 → 7.41 (+14.88 %)** · unemployment
79.81 → 78.09 (−2.16 %) · dwelling 31.47 → 32.09 (+1.97 %) · consumption 84.78 → 84.79 · exchange rate
23.77 → 23.73 · term structure 247.56 → unchanged.

**Twin-PF (§6.2 exhibit):** business inv **−0.0703 @Q11 → −0.0783 @Q12 (+11.4 %, quarter moves)** ·
GDP −0.1554 @Q20 → −0.1590 @Q19 (+2.3 %, quarter moves) · unemployment +0.1113 → +0.1134 ·
dwelling −0.1234 → −0.1254 · consumption −0.2428 → −0.2460 · prices −0.0304 → −0.0302 ·
exchange rate −0.3084 → −0.3083 · term structure +0.5149 unchanged. Employment −0.0543 → −0.0556.
Forward/backward consumption ratio 0.3937 → 0.3988.

**Business investment is the largest mover on both exhibits**, as §1.-105 first measured and as
rule P16 §0.3 predicted the *identity* of before any of this was run.

## §5 ⚠⚠ The caveats that ship with it

1. **A change in T7 under this convention is NOT a change in the model.** T7 now reads a level
   produced under a carried-residual projection; it passing means the projection no longer teleports
   each block to its fitted target, not that the model became stable. Say so wherever it is quoted —
   the note is in `twin_baseline.m` at the site.
2. **The passing point's neighbourhood is thin** (§1.-114(6), never dropped): legs C and D of
   `pf_legb_probe` are small perturbations — a `PESTAR` derived at 2T = 520, or at T = 200 — and
   **neither converges**. The shipped configuration works; nearby ones do not.
3. **The convention hard-codes a fitted mis-specification into every forward exercise.** That was
   disclosed in rule H before it was ever measured and it remains true.
4. **`res_decay` stays 1.0** — the launch disequilibrium is carried forever, not closed. The decay
   legs H4/H5 were never ruled and are a live design question.

## §6 Stated limits

* `rb3a_probe`'s K6 leg reads LEG C **1.240e-02** under the flip — reproducing §1.-108's `hosts`
  measurement exactly. Its token is `KILL at K2`, unchanged, because K2 fires first; the K6 number
  is a **disclosed** consequence of the convention, not a new finding.
* The eight twin-PF peaks moved, so the §6.2 exhibit is **re-pinned** by this pass. Any prose quoting
  the old peaks is now stale.
* The solver adoption (§1.-117) and this convention flip are **separate changes**, run and judged
  separately, and either can be reverted without the other.
