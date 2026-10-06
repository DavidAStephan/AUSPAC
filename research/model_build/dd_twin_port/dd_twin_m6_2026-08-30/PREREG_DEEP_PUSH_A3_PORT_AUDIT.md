# PRE-REGISTRATION — DEEP PUSH A3: FINISH THE `PORT` AUDIT

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: `endo 297 (aux 64) | orig_endo 233 | exo 105 | param 659`, `mod_sha1 0633c0ed9193` (the state this was written against) | repo-head: 2383a4d6 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30 -->

Written **before** the audit. Driver §4 A3. Follows `PREREG_M6_S8_PORT_AUDIT.md` (STEP 1, which
audited the 28 rows with notes under 80 characters and found **8 false**).

## ⚖ A DELIBERATE WIDENING OF THE DRIVER'S POPULATION, WITH THE REASON

The driver says: *"Run the same three questions over the rows whose notes are longer but still
assert `PORT` without naming a coefficient or a reader."* **Measured first: that population is
5 rows** (`pibar_au` `pcom_level` `gov_debt_res` `dln_ih_1` `p_Qdw_level`), because 70 of the 85
long-note rows already name a production coefficient and 10 name a twin reader.

⛔ **A note-length-and-keyword heuristic is the same kind of instrument the programme has repeatedly
been burned by: it reads TEXT, not VALUES.** STEP 1's own §4 says the test that separated a real
port (`i_gap`) from a real substitution (`rKB_hat`) was matching production's parameters against
**all** compiled twin parameter values. A row can name a coefficient in its note and still be
wrong; a row can name none and be right.

⇒ **I am running the VALUES test over all 105 `PORT` rows, mechanically**, and hand-adjudicating
only what it flags. The driver's 5 rows are a subset and are audited regardless. This is strictly
more of the driver's own stated method, not less.

## THE INSTRUMENT — `dd_twin/aux/audit_port_claims.py`

For each `PORT` row: locate production's equation in `dynare/au_pac.mod`, collect every **production
parameter** it reads, and look for each one's **value** among the **659 compiled twin parameters**
(`twin_model_object.json`), not its name (§6.2: `lambda_i` occurs zero times yet `au_taylor_rho`
holds 0.9576 exactly).

⛔ **THE OUTPUT IS A FLAG, NOT A VERDICT, AND THE TOOL MUST SAY SO.** The twin **pre-multiplies**
(`au_taylor_pi_r = (1-lambda_i)*alpha_i_live`, `au_n_ygap_sr = b5_n/w_qn_nm`), so a genuinely ported
coefficient can be value-absent because it only ever appears inside a product. An unmatched
parameter means *"go read this equation"*, never *"this row is false"*.
⛔ **An exactly-zero production parameter is reported SEPARATELY and never counted as matched** —
the twin certainly holds some zero, so a zero match carries no information.

## PREDICTIONS

| # | prediction | kill clause |
|---|---|---|
| **P1** | The tool flags **fewer than half** of the 105 `PORT` rows as having at least one unmatched non-zero production parameter. If it flagged most of them it would be useless as a filter. | ≥ 53 rows flagged ⇒ the instrument is not selective enough to act on; report that and fall back to the driver's 5 |
| **P2** | Re-running it on the **eight rows STEP 1 already downgraded** (now `SUBST`/`PARTIAL`/`DDFORM`) would flag `rKB_hat` — the row STEP 1 killed *by this exact test*. ⭐ This is the instrument's **positive control** and it is measured on a known answer. | `rKB_hat` not flagged ⇒ the tool does not reproduce the finding it is modelled on; fix it before using it |
| **P3** | At least one of the driver's 5 named rows survives the audit. A downgrade rate of 100 % on a hand-picked list would suggest the criterion, not the rows, is doing the work. | ⚠ **not a kill clause** — stated so that a 5/5 result is reported as suspicious rather than as a triumph |
| **P4** | COVERAGE ends **at or below 104**. An audit can only remove `PORT` claims, never add them. | COVERAGE > 104 ⇒ I have adjudicated something upward inside an audit, which is trap 32 |

## CONTROLS
- **NC-A** (STEP 1's): no twin equation may hold both `PORT` and `SUBST`. **0** before; must be **0**
  after every pin edit.
- **NC-D (positive control, new):** the tool must find a value match for a parameter known to be
  ported under a **different name** — `lambda_i = 0.9576` -> `au_taylor_rho`. If it cannot, its
  "unmatched" flags are worthless because renaming would dominate them.

## WHAT I AM NOT PREDICTING
- How many rows fall. STEP 1's 8-of-28 rate is from a different population (bare notes) and does not
  transfer.
- I am **not** re-adjudicating anything upward, and **not** implementing any of the live findings the
  audit raises (trap 32 — that is Phase D's work, with its own battery).
