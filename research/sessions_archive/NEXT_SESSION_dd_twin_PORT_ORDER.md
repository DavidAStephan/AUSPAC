# ⛔⛔ RUN-TO-COMPLETION DRIVER — THE PORT ORDER, with the equivalence test as every block's acceptance wall

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: read twin_model_object.json's stamp and VERIFY `git hash-object dd_twin/model/consumption_joint.mod` matches it BEFORE anything (§1.-139 F-1: it did not, once) | repo-head: read `git log -1` at session start | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 -->

> ⛔⛔ **STOPPED AT S-4 (2026-08-24, §1.-141).** Row 1 ran as P52 (K3 fired) and P53 (K1 fired) —
> `research/model_build/dd_twin_port/dd_twin_port_order_2026-08-24/RULING_NEEDED_S4.md` carries the ask and the recommendation
> (re-derive the order: policy + pQ before the income object). **Do not re-run row 1 without the
> ruling.** The tree was restored to `0f27270f`; the code of both passes is `p52_p53_code.patch`.
> **SUPERSEDED by `research/sessions_archive/NEXT_SESSION_dd_twin_IRF_REPLICATION.md`** (2026-08-24), which executes the
> memo's recommendation (A) on the principal's delegation.

**How to invoke, every session, unchanged:**

> *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_PORT_ORDER.md"*

Successor context: `NEXT_SESSION_dd_twin_IRF_EQUIVALENCE.md` ran stages 1–4 (§1.-139, §1.-140); its
`EQUIVALENCE_COMPLETE.md` is deliberately NOT written — criterion 3's zero-DEFECT clause is THIS
driver's to pay. Read first: **§1.-140**, then `research/model_build/dd_twin_port/dd_twin_irf_equiv_2026-08-24/FINDINGS_P51.md`
§3/§5, then the ruled ledger `dd_twin/aux/equivalence_ledger.txt` (prose:
`PERMANENT_DIFFERENCE_LEDGER.md` §0). Standing rulings: **§1.-136 FULL FIDELITY FIRST** and
**§1.-140(1)**: *the twin is to REPLICATE production's VAR-regime IRFs; a difference is permanent only
if it CANNOT be ported* (only PD-1 industry disaggregation, PD-4, PD-5 are permanent).

---

## §0 THE GOAL, IN THE PRINCIPAL'S WORDS, AND THE WALL THAT MEASURES IT

*"a twin model version that replicates the production AUSPAC IRFs (at least for VAR-regime
shocks)"* — and the equivalence test is what says whether it does:

`python3 dd_twin/aux/check_equivalence.py` after `matlab -batch "run('dd_twin/parity/run_equivalence_battery.m')"`

Today's token: `EQUIVALENCE (DIAGNOSTIC): INSIDE 4; NEAR 9; ATTRIBUTED-UNPORTED 93 [employment 15,
policy 13, exports 11, imports 10, fiscal 10, ib_nm 9, financial 8, housing 5, wages 5, pQ 4,
consumption-remainder 2, mining 1]; NULL 18; DEFECT 14`. **Check Z reads FAIL (14 OPEN) and will keep
reading FAIL until the ports land** — that is the honest state, not a broken guard. Every INSIDE leg
today is either the ported block on its own shock or an instrument: the container reproduces exactly
what has been put into it, and nothing else. The job is to put the rest in.

## §1 WHAT "DONE" MEANS — falsifiable

1. **THE PORT ORDER IS EXECUTED, one seal cycle per block, on the P48/P49 template (+ P51's
   acceptance step).** Order, re-derived from the ratchet and the DEFECT list rather than inherited
   from `COVERAGE_PORT_PLAN.md` §1:

   | # | port | why this position | what it must move |
   |---|---|---|---|
   | 1 ⛔ S-4 | **consumption INCOME OBJECT** — RAN as P52/P53 (§1.-141): predicted result delivered (eps_g sign restored, monetary phase Q10 = Q10) and KILLED at K3 then K1; ruling pending — production's live `c_hat` income leg: de-drifted potential net of government output (`ln_QN_cyc − ln_QN_g − φ_fo·mining`, `/norm_c_inc`) replacing `AU_HH_DIR` in the LIVE target | §1.-140(3): SIGN-relevant on `eps_g` — the only DEFECT inside the one "ported" block; small (NW-m: 2–4 eqs) | DEFECT `eps_g`/consumption → not DEFECT; `consumption-remainder` 2 → ≤ 1 |
   | 2 | **mining** (companion + speeds + pcom bar/gap split) | S-size, de-risked, the plan's own first | `mining` 1 → 0; `eps_tot_perm` IB leg |
   | 3 | **housing** (companion + speeds + `a_ih_ph`/`a_ih_pnew` house-price and IH-deflator legs — DATA objects needed) | **4 of 14 DEFECTs** are dwelling sign flips (accelerator vs house-price/rate legs) | `housing` 5 → lower; 4 DEFECTs |
   | 4 | **ib_nm** (companion + speeds + `tau_CIT`) | `eps_g`/IB DEFECT; ratchet 9 | `ib_nm` 9 → lower |
   | 5 | **exports + imports** (speeds 7.9×; `w_x_res`/`w_x_ag`; the expenditure-weighted import basis EXCLUDING government consumption) | 5 DEFECTs ride on trade (`eps_tot_perm` exports + 2 labour legs; `eps_g`/M; `eps_ustar`/M) | `exports` 11, `imports` 10 |
   | 6 | **employment** (companion + speeds 7.02×; participation leg) ⚠ §1.-99's perceived-persistence ceiling was measured HERE — predict WALL 6 from ρ before running | largest ratchet, 15 | `employment` 15 |
   | 7 | **financial/FX** (production's real `s_gap` with ToT, world-rate and NFA legs; `ibar_us`; production's 10y form) — ⚠ **absent from the plan's §1 table** (ledger §C-1) | `eps_wdr`/RER DEFECT; retires the `eps_ibar_us` NULL PORT | `financial` 8; NULL PORT → legs |
   | 8 | **fiscal + policy** (C-2 target respec `phi_g = 0`; C-3 exogenous `pibar_au`; speeds) | `eps_pibar_au` policy-rate DEFECTs | `fiscal` 10, `policy` 13 |
   | 9 | **pQ + wages** (companion + speeds + `tau_GST`; D3 measured, not assumed) | inside the D3 loop — last, with its own K2 | `pQ` 4, `wages` 5 |
   | — | **belief architecture** (`b_*` copies / insulated VAR) | port AFTER the companions exist — it is a change to how every companion is DRIVEN | tier-3 residue on every PAC leg |

   The order may be re-derived from a measurement, never from convenience; a re-order is a rule.
2. **CHECK Z IS THE ACCEPTANCE WALL OF EVERY PORT.** A port session ends with the equivalence
   battery re-run, the pin updated **only downward** (a DEFECT line retired when the leg is no longer
   DEFECT; an unported count lowered), and `check_equivalence.py` run. A port that RAISES any unported
   count or CREATES a DEFECT is killed at its own K-clause, not explained.
3. **NO SIGN IS EVER LICENSED.** The ledger's two derived sign licences (`employment` on
   `eps_pop_bar`, `fiscal` on `govt_consumption_pct`) are the only ones and they shrink as their
   blocks port. Closing a DEFECT by editing the ledger is the laundering §0 refuses.
4. **`EQUIVALENCE_COMPLETE.md` is written when `DEFECT 0`** — and the CERTIFICATE mode (driver
   §0 of the equivalence driver) becomes the re-estimation phase's admission ticket.

## §2 THE PORT TEMPLATE — P48/P49 + the P51 step, per block

1. Baseline: eleven sealed tokens + Check W + guards T/U/V/W/X/Y + **Check Z at its pinned state**
   + `git hash-object dd_twin/model/consumption_joint.mod` = the twin object's stamp.
2. Pre-register `DECISION_RULE_P5n.md` (numbering continues from P51): predictions must include the
   block's ratchet number AFTER the port, which DEFECT lines it retires, and WALL 6's verdict predicted
   from the companion's perceived persistence (§1.-99: ceiling ~0.98 for a kind-ll component).
3. Read every value from `model_object.json` (`model_facts.py`), tag for Check V; archive natives in
   the block report; state-map the companion with visible bridges (`structural` flag; F3); Zimic-rename
   live laws; **never place a belief-form combo in the LIVE target** (§1.-137(2)).
4. Re-run the CHAIN (`run_pilot.m`), never a single block driver (§1.-137 F4).
5. Seal cycle: unseal → battery → re-freeze → re-seal; **re-export the twin object**
   (`matlab -batch "addpath('dd_twin/aux'); export_twin_model_object"` — §1.-139 F-1: the P48 checklist
   lacked this and the RDP quoted a stale object for a session); RDP S02 dims via Check I/U.
6. Equivalence: `run_equivalence_battery` → pin downward → `check_equivalence.py`; `check_twin_claims.py`
   (T), `check_provenance.py` (V).
7. Register entry naming every changed token; memory; this file's §1 table updated in place.

## §3 STANDING TRAPS — all hit, all recorded

- ⚠⚠⚠ **A stale producer silences every consumer that reads it.** The twin object was exported on
  the pre-P50 compile; Checks I and U both read it and both passed on the wrong dims (§1.-139 F-2).
- ⚠⚠ **A two-pass normalisation that met its wall on seven shocks is a property of those seven
  shocks** (P51-D falsified on `eps_g` at 4.5 %); the harness iterates to four passes — leave it.
- ⚠⚠ **Porting a comparison drops its exceptions**: my port of the battery lost P40's C4
  (`eps_ustar`/`unemployment_rate_pp` OBJECT-MISMATCH). When restating a rule, diff its exception list.
- ⚠ `eps_pibar_au`'s certified policy-rate path crosses zero three times; its peak-sign verdict is
  fragile. Recorded; do NOT soften the wall for it.
- Business investment is ONE certified column over TWO twin blocks: ratchet key `ib_nm`, except
  `mining` on `eps_tot_perm`.
- The GDP decomposition uses launch-quarter TWIN shares on both sides (disclosed in the report).
- `monetary_irf.m:460` states production `b2_c = −0.0137`; live is 0 (CLOSED NEG). It is inside a
  SEALED generator — fix it in the FIRST seal cycle of this driver, name the token in the register.
- Everything in `NEXT_SESSION_dd_twin_IRF_EQUIVALENCE.md` §2 still stands: derive the certified base
  from `make_shock_csvs.m`'s switch; percent-vs-fraction bridges; CPI host vs VA deflator; never
  `run()` twin scripts; judge by tokens after the run settles; the chain is the unit of re-run.

## §4 NON-NEGOTIABLES

1. **No wall widened, no band moved, no sign licensed** to make a block pass.
2. **Production is not edited and not re-run for IRFs**; the CSVs are its output (anchor `81152876…`).
3. **Pre-register every rule before its run**; a kill clause kills on the symptom.
4. **The sealed record moves only under the seal protocol** (+ the twin-object re-export).
5. Halts: unregistered token move (S-1); needing to edit production (S-2); a stage needing new
   economics (S-3 — size, record, move on); the same stage failing twice (S-4 — ruling needed).
6. **Nothing is committed** unless the principal asks. Report the dirty tree (100 paths at close of
   2026-08-24, all uncommitted since `c81d1a27`).

## §5 LOOP PROTOCOL

Verify baseline → pre-register → ONE block → chain → seal cycle → equivalence + Check Z → record
(register, this file's §1 table, memory) → re-invoke. When `DEFECT 0`, write
`research/dd_twin_irf_equiv_<date>/EQUIVALENCE_COMPLETE.md` and stop with the certificate-mode
token and the per-block distance-to-certificate list.
