# RULING — the five R4 items, DELEGATED and DECIDED

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 0300e7bc978c01d13b14fa610c7af2036f382544 | repo-head: 787e3e89 | written: 2026-08-24 -->

**The principal's instruction, verbatim:** *"make the decisions for me under the following
guidance: we are trying to match the IRFs from the production model in the twin-dd form version
of AUSPAC. do that then continue implementing."*

**THE DECISION CRITERION, taken from that guidance and applied to all five:** the objective is to
**match production's IRFs in the twin**. An attribution that excuses a leg on grounds that no
longer hold does not make the twin match production — it **hides a live IRF gap** and removes the
pressure to close it. Every item below therefore resolves in the direction that makes the
measurement STRICTER and the remaining gap VISIBLE. None of them touches a wall, a band, a
tolerance or a pin.

⚠ **What this ruling does NOT do:** it does not licence a miss, widen anything, or convert a
measured difference into an excuse. Every change below removes or narrows an excuse.

---

## RULING 1 — the four decayed ledger rows: **RESTATE to what is actually left. GRANTED.**

`UP-exports`, `UP-imports`, `UP-housing` and `UP-policy` license Check Z tiers on speed gaps that
P59/P61/P64 have **ported to production's own values**. Each row is restated to its *remaining*
grounds, read off the compiled twin; where a row's entire stated basis is paid, the row keeps only
the differences that genuinely remain. Rows are **restated, never deleted** — a deleted row loses
the record of why it existed.

| row | struck (PAID) | remaining grounds, restated |
|---|---|---|
| `UP-exports` | speeds 0.0476 vs 0.3749; `w_x_res`/`w_x_ag` weights | farm capacity `ln_Q_ag` substituted to the world-demand trend (no farm block); price competitiveness carried by the `AU_S_GAP` proxy rather than production's deflator ratio; the IG / `k_dw_use` / `x_res_use` / `x_ag` sub-terms of `xdd_absm` absent |
| `UP-imports` | speeds; "reads absorption alone" | the 5 % energy sub-block folded into one series; the `q_iad_*` within-leg intensities absent; the relative import price carried by the `AU_S_GAP` proxy rather than `p_M_ne_level` |
| `UP-housing` | speeds 0.0790 vs 0.5397 | the house-price / IH-deflator legs `a_ih_ph`, `a_ih_pnew`, `c_eg` — **P69's object** |
| `UP-policy` | speeds | C-3 — and see RULING 3 |

## RULING 2 — the three K6-frozen `shock_battery` entries: **CORRECT them, and RESTATE K6. GRANTED.**

K6 exists to stop **laundering**: adding an attribution after seeing a miss it would excuse. The
three entries here run the *opposite* way — their factual basis was eliminated by a landed port, so
leaving them frozen keeps a **false excuse** alive. Preserving a false excuse is not what K6
protects.

**K6 IS RESTATED, and the restatement is the ruling:** K6 forbids **adding an attribution, or
WIDENING an existing one, after seeing the miss it would excuse.** It does **not** protect an entry
whose factual basis a landed port has eliminated. A correction that **NARROWS or REMOVES** an
excuse is permitted, must cite the port that paid the grounds, and must be recorded in the step's
findings. The anti-laundering purpose is preserved exactly — the direction that could launder is
still closed.

Entries corrected: `*/exports_pct` and `*/imports_pct` (both cite absences P64 paid) and
`eps_wdr/*` ("the twin has ONE world-demand channel" — `AU_X_O` now carries the capacity leg too;
⚠ the `kappa_xq` market-potential channel it also names is **still genuinely absent** and is
**P68's object**, so that half of the entry survives and is kept).

## RULING 3 — ledger C-3: **WITHDRAWN. GRANTED.**

§1.-142(4) measured C-3's premise FALSE against the compiled model: it contrasts the twin's
endogenous `AU_PIBAR` with *"production's exogenous `pibar_au`"*, but `pibar_au` **is endogenous**
(`au_pac.mod:2335`) and the twin's law is that law term for term at the same three constants.
C-3 licenses tiers 2,3 on **every** `eps_pibar_au` leg on that premise — and `eps_pibar_au` carries
**9 of the 18 remaining DEFECTs**. Under the criterion this is the single most consequential item:
the shock with half the remaining gap is half-excused on a false premise. `UP-policy-pibar` is
withdrawn and `UP-policy`'s C-3 clause struck. **The gap becomes fully visible, which is what P67A
and P67 exist to close.**

## RULING 4 — the staged LEG C stopping-rule gate: **RE-POINT at `relres`. GRANTED, with disclosure.**

§1.-95 is **ruled doctrine** — `dynatol.f` is a STOPPING rule, `d.relres` is the CORRECTNESS test —
so applying it is not a new decision. The only reason it was held was §1.-107 (re-pointing changes
a PINNED record's printed values). Resolved by **disclosure rather than avoidance**: the table
prints BOTH the `ok`-gated and the `relres`-gated LEG C, so the re-baselining is visible, dated and
attributable instead of silent. That is what §1.-107 actually demands.

## RULING 5 — the termination criterion: **R4 §4's falsifiable DONE is ADOPTED. GRANTED.**

`DEFECT 0` alone cannot terminate: three ledger entries are RATIFIED **permanent** differences, and
a permanent difference leaves the DEFECT set only by adjudication — so the old target either never
terminates or terminates by laundering. **DONE is now:**

1. `DEFECT = 0` **and** `ATTRIBUTED-UNPORTED = 0`, with the residue in `ATTRIBUTED-LEDGER`;
2. every RATIFIED entry carrying residue has its premise **verified against the compiled model**,
   with the `file:line` that supports it (the §1.-142(4) lesson, generalised);
3. **Check L reports zero STALE rows**;
4. every chain and PF wall green, guards V/T/W/X/Y/Z consistent on one tree.

R3's `DEFECT 0` is superseded by this. The seal cycle runs once, here.

---

## THE MEASUREMENT DISCIPLINE THIS RULING IMPOSES ON ITSELF

Rulings 1–3 all make Check Z stricter, so they will move the DEFECT count **on their own, with no
model change**. That movement must not be confused with a port's effect. **The equivalence battery
is therefore re-run immediately after these edits and BEFORE P65**, and the resulting count is the
new baseline every later step is scored against. Recorded in `FINDINGS_RULING_R4.md`.
