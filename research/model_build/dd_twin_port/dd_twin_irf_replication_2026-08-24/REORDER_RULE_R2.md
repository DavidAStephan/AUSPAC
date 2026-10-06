# RE-ORDER RULE R2 — SPLIT row 1: pQ lands alone, wages moves behind policy and consumption

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: fd1ba3158293ea70de260c09a5f3b1e51848f4df (baseline, restored) | repo-head: d1e7a1f3 | written: 2026-08-24 -->

**A re-order is a RULE** (driver §1: *"The order may be re-derived again from a measurement, never
from convenience; a re-order is a rule — pre-registered, named in the register, driver table updated
in place"*). This is that rule. R1 is the worked example it follows. It is written **after P55's
measurements and before the run it governs**, and every clause below names the measurement rather
than a preference.

⚖ **This rule does MORE than re-order: it SPLITS a row.** That is a scope change, it is flagged as
one, and the principal can veto it — §4 says exactly what reverting looks like.

## §1 THE MEASUREMENTS (all from `FINDINGS_P55.md`; none of them is an inference)

1. **The pQ half of row 1 passes every wall on its own.** Ladder rung **L4** — the complete price
   host, `b0_pQ` / `b1_pQ` / `b2_pQ` / `gamma_ulc_nm` on a `pibar`-netted regressor /
   `gamma_uck_nm` on `diff(AU_RKB_GAP)` — returns PF PHASE-2's terminal fixed point at
   **4.425e-16** against the 1e-10 wall. The chain that carried it (P55, which had *more* ported
   than this) read PILOT GATE `ALL PASS`, PARITY 2 `ALL WALLS PASS` (T7 inside), PARITY 3, CUTOVER,
   PF PHASE-0 all green.
2. **The wage half is the entire kill, and its mechanism is UNMEASURED.** `au_w_pac_L1` = `lambda_w`
   = 0.4979 alone, on top of L4, diverges the seed. The ceiling is in (0.10, 0.25]. The fix
   hypothesis — that the missing `(1 − lambda_w)·pibar_au` anchor is what tames it — is
   **[inferred], not tested**, and testing it needs a new host term.
3. **R1's admissibility reason for the policy row is about the PRICE BLOCK ONLY.** Verbatim
   (`REORDER_RULE_R1.md` §1): *"The twin cannot carry production's sub-unit long-run inflation
   response while the price block the rule reads is native and error-corrects 5× slower."* The rule
   reads `AU_PI_GAP`, which is the price host's output. It does not read the wage block.
4. **Every `wages`-attributed leg on the ratchet is `consumption_pct`** (`equivalence_ledger.txt`
   row `UP-wages`; the five legs at `equivalence_report.txt:85,139,194,357,465`). P55-B recorded,
   before the run, that those legs are dominated by the **consumption income object** — row 3's own
   DEFECT — not by the wage speeds.

## §2 THE RE-DERIVED ORDER

| # | port | changed? |
|---|---|---|
| **1** | **pQ ALONE** — the price host; the companion half was paid at §1.-97/-98 | ⬅ **SPLIT out of the old row 1**; measured ready at L4 |
| **2** | **policy** (`p54_code.patch` re-creates it verbatim) | — unchanged position; §1(3) says pQ alone makes it admissible |
| **3** | **consumption INCOME OBJECT re-applied** (`p52_p53_code.patch`, `AU_WB_L` re-centred) | — unchanged position. R1: *"its reason is about rows 1–2 as a PAIR"*, and that pair is now pQ + policy |
| **4** | **wages + the ANCHOR** — `lambda_rw_lvl`/`lambda_w`/`(1−lambda_w)`/`kappa_w`-derived `au_w_slack`, **and `(1 − lambda_w)·AU_PIBAR/100`** | ⬇ **moved down**, from the old row 1 to here |
| 5–11 | mining · housing · ib_nm · exports+imports · employment · financial/FX · fiscal | — each keeps its position and its stated reason |
| — | belief architecture | — |

**Why wages lands at 4 and not at 1b.** §1(4): its ratchet legs reach Check Z *through consumption*,
so landing it before row 3 measures the wrong thing; §1(2): it is the only remaining port with a
known kill and an untested fix, so it is the one that should run against the most complete model,
not the least. Both are measurements. It is **not** moved because it is hard.

## §3 WHAT THIS RULE PRE-REGISTERS FOR THE NEXT RUN

- **Row 1 (pQ alone) runs next as `DECISION_RULE_P56.md`.**
- ⚠⚠⚠ **L4 IS EVIDENCE, NOT THE ANSWER, and P56 must not treat it as a result already banked.**
  L4 was measured with the **wage mint at PORTED wage speeds** (GN 0.0547), because the ladder edited
  parameters and never re-minted. P56's configuration has the wage block **fully native, mint
  included** (GN 0.2202). That is a *different model* from L4 — closer to internally consistent, but
  different. **Predicted: PF PHASE-2 PASSES. No number is predicted**, and 4.425e-16 specifically is
  *not* predicted. If it fails, that is a NEW measurement about the pQ port and **not** a licence to
  widen anything or to reach back for L4's configuration.
- **R1's own pre-registered prediction is SCORED at row 2, not here**, and P55 has made it more
  likely rather than less: the pQ port moves the terminal fixed point from the sealed 2.633e-11 to
  the 1e-16 range, i.e. from 3.8× of headroom to five orders.
- ⛔ **Nothing from P55's ladder is shippable.** `au_w_pac_L1` at 0.10 or 0.25 clears (or nearly
  clears) the wall and is neither production's 0.4979 nor the twin's native −0.0005 — a third number
  chosen to pass a solver tolerance. R1 §3's refusal, verbatim and unweakened.
- ⭑ **The re-mint fix travels with EVERY row from here on**, not just this one: `pac.update.expectation`
  must be called **after** the port, because h and the growth-neutrality correction are functions of
  the host's own EC and lag coefficients (§1.-143(5)). It is a correctness fix, not hygiene, and no
  wall catches its absence.

## §4 WHAT THIS RULE DOES NOT DO, AND HOW TO REVERT IT

- It does **not** change any row's CONTENT except row 4's, which **gains** the anchor term the P55
  measurement says `lambda_w` needs. Nothing is dropped from the port order; nothing is deferred out
  of it.
- It does **not** touch a wall, band, licence, pin or ledger row, and does not re-open a closed item.
- ⚖ **It is a SPLIT, and a split is more than a re-order.** Landing pQ with wages native ships a
  model in which every coefficient is either production's or the twin's own estimate — which is what
  rows 2–11 already are, and is *not* the refused half-port (that is a configuration passing because
  two errors were left to cancel, or a coefficient nobody estimated). But no row in this plan has
  been split before. **To veto: keep the old row 1 whole, and P56 becomes "pQ + wages + the anchor"
  in one pass.** The cost of the veto is that a kill on the untested anchor term also loses the pQ
  half for the third time; the cost of the split is one extra seal cycle.
