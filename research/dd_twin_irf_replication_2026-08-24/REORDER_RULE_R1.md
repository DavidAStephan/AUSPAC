# RE-ORDER RULE R1 — pQ + wages move AHEAD of policy

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: fd1ba3158293ea70de260c09a5f3b1e51848f4df (baseline, restored) | repo-head: 0f27270f | written: 2026-08-24 -->

**A re-order is a RULE** (driver `NEXT_SESSION_dd_twin_IRF_REPLICATION.md` §1: *"The order may be
re-derived again from a measurement, never from convenience; a re-order is a rule (pre-registered,
named in the register)"*). This is that rule. It is written **after the measurement and before the
run it governs**, and it names the measurement rather than a preference.

## §1 THE MEASUREMENT

`FINDINGS_P54.md` §2, the three-point ladder on `pf_phase2_probe`'s terminal-condition fixed point
(wall 1e-10, a correctness assertion — a gate script computes its pass/fail flag, so it BLOCKS):

| configuration | `relres` | verdict |
|---|---|---|
| all three Taylor speeds NATIVE (sealed baseline) | 2.633e-11 | PASS |
| `rho` + `beta_u` PORTED, `alpha` NATIVE (probe A2) | 5.424e-11 | PASS |
| all three PORTED (P54) | **1.384e-10** | ⛔ FAIL |

The twin cannot carry production's **sub-unit** long-run inflation response (`alpha_i_live` 0.3001)
while the price block the rule reads is native and error-corrects 5× slower than production's
(`au_ecm_pac_pq` 0.0491 vs `b0_pQ` 0.2577). The rule and the block it reads are ONE object; porting
half of it is the §1.-77 half-port class on the nominal side.

## §2 THE RE-DERIVED ORDER

Rows **1 and 2 SWAP**. Every other row keeps its position and its stated reason.

| # | port | changed? |
|---|---|---|
| **1** | **pQ + wages** (companion + speeds + `tau_GST`; D3 measured, with its own K2) | ⬆ was row 2 |
| **2** | **policy** (speeds — P54's object, unchanged and already written; `p54_code.patch` re-creates it) | ⬇ was row 1 |
| 3 | consumption INCOME OBJECT re-applied (`p52_p53_code.patch` with `AU_WB_L` re-centred) | — |
| 4–10 | mining · housing · ib_nm · exports+imports · employment · financial/FX · fiscal | — |
| — | belief architecture | — |

**Row 3 keeps its position and its reason.** It sits after 1–2 because P52's five created DEFECTs
ride on shocks where the twin's policy-rate response is 4–6× production's; that argument is about
rows 1–2 as a PAIR and is indifferent to their internal order.

## §3 WHAT THIS RULE PRE-REGISTERS FOR THE NEXT RUN

- **Row 1 (pQ + wages) runs next, on the P52 template**, with its own `DECISION_RULE_P55.md`.
- **Pre-registered prediction, to be scored, not assumed:** once the price block carries
  production's `b0_pQ`/`b1_pQ` and its companion, re-applying P54's policy port (`p54_code.patch`)
  returns PF PHASE-2's terminal fixed point **inside 1e-10**. If it does not, that is a NEW
  measurement about the pQ port and **not** a licence to widen the wall or to ship the half-port.
- **⛔ The half-port that passes is REFUSED in advance.** Probe A2's configuration (`rho` + `beta_u`
  ported, `alpha` native) clears the wall. It is not production's rule, not the twin's, and it makes
  the economics worse — 8 % more slack response on top of an inflation response still 3.57×
  production's, on a twin whose policy rate is already 2–16× oversized. It is a diagnostic, never a
  candidate, and this clause exists so that nobody reaches for it later as "the configuration that
  worked".
- **The policy row is DEFERRED, not failed twice.** P54 ran once. Re-running it after row 1 is the
  same row's SECOND attempt for S-4 purposes only if it fails again *on its own object*; a kill
  caused by an input block that has since been ported is a different run. Stated now so the S-4
  count is not argued about afterwards.
- ⚠ **The pQ port must not repeat P54's mistake in reverse.** `au_ecm_pac_pq` 0.0491 → 0.2577 is a
  **5.2× faster** error correction on a block the driver itself flags as the D3 near-unit-root loop.
  Predict WALL 6 from the companion's perceived persistence (§1.-99's ceiling) *before* running, and
  expect the PF walls to be the binding ones again — `pf_phase2_probe`'s terminal fixed point is now
  a known-sensitive instrument for exactly this block, which is a gain from P54, not a cost.

## §4 WHAT THIS RULE DOES NOT DO

It does not touch a wall, band, licence, pin or ledger row; it does not re-open a closed item; it
does not change any row's CONTENT, only two rows' positions. It is recorded in the register and the
driver's §1 table is updated in place to match.
