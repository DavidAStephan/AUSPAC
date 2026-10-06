# ⛔⛔ RUN-TO-COMPLETION DRIVER — REPLICATING PRODUCTION'S IRFs IN THE TWIN, on the RE-DERIVED port order

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: read twin_model_object.json's stamp and VERIFY `git hash-object dd_twin/model/consumption_joint.mod` matches it BEFORE anything | repo-head: read `git log -1` at session start (0f27270f + this file's commit at writing) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 -->

> ⛔⛔ **SUPERSEDED 2026-08-24 by `research/sessions_archive/NEXT_SESSION_dd_twin_NOMINAL_FIRST.md`** (register
> §1.-142). Its row 1 ran as **P54**, landed the port exactly, kept every chain wall, and was killed
> at K1 on PF PHASE-2's terminal-condition fixed point (2.633e-11 → 1.384e-10, wall 1e-10). A
> pre-registered probe isolated the inflation leg, and **RE-ORDER RULE R1** swapped rows 1 and 2 —
> pQ + wages now go first. **Do not run this file's order.** The successor carries the same goal,
> walls and non-negotiables, R1's order, and three new traps P54 found. This file is kept as the
> record of the order that was tried and why it moved.

**How to invoke, every session, unchanged:**

> *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_IRF_REPLICATION.md"*

Successor to `NEXT_SESSION_dd_twin_PORT_ORDER.md`, which stopped at **S-4** (register §1.-141): its
row 1 ran as P52/P53, delivered its predicted result and was killed twice by its own clauses.
Read first: **§1.-141**, then `research/model_build/dd_twin_port/dd_twin_port_order_2026-08-24/RULING_NEEDED_S4.md`,
`FINDINGS_P52.md` §2 (the cancelling-errors mechanism), `FINDINGS_P53.md` §2 (the cold-init class).
Standing rulings unchanged: **§1.-136 FULL FIDELITY FIRST**, **§1.-140(1)** (a difference is permanent
only if it CANNOT be ported), no sign ever licensed, Check Z the acceptance wall of every port.

## §0 THE RULING THIS DRIVER EXECUTES — and its provenance

The principal answered the S-4 memo with *"ok … continue the journey to recreate the production
IRFs in the twin"* — a delegation of the §1.-140 kind, not a choice among (A)–(D) by letter. This
driver therefore executes **the memo's recommendation (A)**, and says so here so the next session
knows it is running a delegated ruling and not a preference: **re-derive the port ORDER from the
P52 measurement** — every DEFECT P52 created rides on shocks where the twin's policy-rate response is
4–6× production's — so **the rate-response blocks port BEFORE the consumption income object is
re-applied**. If the principal wants (B) instead (re-apply P52 now, pin its five DEFECTs OPEN, let
three unported pins rise once), that is one sentence from them and §1 row 0 moves to the front.

## §1 THE ORDER, RE-DERIVED — one seal cycle per row, P52's template, Check Z the wall

> ⚠ **ROWS 1 AND 2 SWAPPED on 2026-08-24 (register §1.-142), under RE-ORDER RULE R1**
> (`research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/REORDER_RULE_R1.md`) — a re-order **from a
> measurement**, as §1 requires. P54 ran the policy row, landed the port exactly, kept every chain
> wall, and was ⛔ killed at K1: PF PHASE-2's terminal-condition fixed point went 2.633e-11 →
> **1.384e-10** against a 1e-10 wall. A pre-registered probe isolated the cause — the rule cannot
> carry production's **sub-unit** inflation response (`alpha_i_live` 0.3001) while the price block
> it reads is native and 5× slower to error-correct. `FINDINGS_P54.md` §2 has the three-point
> ladder. **The policy port itself is written and correct** — `p54_code.patch` re-creates it — and
> is re-applied as row 2. ⛔ The half-port that passes the wall (`rho`+`beta_u` ported, `alpha`
> native) is **refused in advance** by R1 §3; it is a diagnostic, never a candidate.

| # | port | why this position (the measurement) | what it must move |
|---|---|---|---|
| 1 | **pQ + wages** (companion + speeds + `tau_GST`; D3 measured, with its own K2) | ⬆ **MOVED UP by R1**: the rate response is the rule READING the price block, and P54 measured that the rule's ported inflation leg breaks the PF terminal condition while this block is native (`au_ecm_pac_pq` 0.0491 vs production's 0.2577). The D3 loop is where the 5.8× lives — now measured, not assumed | `pQ` 4, `wages` 5; and it must make row 2 admissible |
| 2 | **policy** (speeds — the rule's activity leg is ALREADY exactly production's, verified at P54; ⛔ **C-3's "exogenous `pibar_au`" is FALSE against the compiled model** — `pibar_au` is ENDOGENOUS at `au_pac.mod:2335` and the twin's `AU_PIBAR` is already that law term for term, see `FINDINGS_P54.md` §4) | ⬇ **MOVED DOWN by R1**. Content unchanged and already written (`p54_code.patch`); it was killed by its INPUT block, not by its own object. P52's five new DEFECTs still sit on `eps_s`/`eps_pibar_au`/`eps_wdr`, where the twin's policy rate is 2–16× production's | `policy` 13 → lower; the 2 `eps_pibar_au` rate DEFECTs. ⚠ P54-B measured that most of the `eps_s` gap is **employment's** (u_gap 3.8× too large), so predict the ratchet 13 → 13 ± 2, not 13 → low |
| 3 | **consumption INCOME OBJECT re-applied** = `p52_p53_code.patch` with `AU_WB_L` RE-CENTRED to its launch value (a constant, no economics — kills the §1.-88 cold-init kick that fired P53's K1). Pre-register that P52's five DEFECTs do NOT reappear now that rows 1–2 have landed; if any does, that is a NEW measurement about rows 1–2, not a licence | P52 delivered the phase closure (Q10 = Q10) and the `eps_g` retirement; it is re-applied only once its mask is gone. Position UNCHANGED by R1 — the reason is about rows 1–2 as a PAIR, not their internal order | `eps_g`/C stays retired; `consumption-remainder` 2 → ≤ 1; no unported pin rises |
| 4 | **mining** (companion + speeds + pcom bar/gap split + the mining-capacity state that also pays P52's φ_fo slice) | S-size; owes the income base its mining slice | `mining` 1 → 0; `eps_tot_perm` IB leg |
| 5 | **housing** (companion + speeds + `a_ih_ph`/`a_ih_pnew`) | 4 of the original 14 DEFECTs are dwelling sign flips | `housing` 5 → lower; 4 DEFECTs |
| 6 | **ib_nm** (companion + speeds + `tau_CIT`) | `eps_g`/IB DEFECT | `ib_nm` 9 → lower |
| 7 | **exports + imports** (speeds 7.9×; `w_x_res`/`w_x_ag`; import basis EXCLUDING government consumption) | 5 DEFECTs ride on trade | `exports` 11, `imports` 10 |
| 8 | **employment** (companion + speeds; participation leg) ⚠ predict WALL 6 from ρ (§1.-99 ceiling) | largest ratchet | `employment` 15 |
| 9 | **financial/FX** (real `s_gap` with ToT/world-rate/NFA legs; `ibar_us`; production's 10y form) | `eps_wdr`/RER DEFECT; retires the `eps_ibar_us` NULL PORT | `financial` 8 |
| 10 | **fiscal** (C-2 `phi_g = 0` target respec; speeds) | the G share rule leaks into every level object that nets G (P52's base) | `fiscal` 10 |
| — | **belief architecture** (`b_*` copies / insulated VAR) | after the companions exist | tier-3 residue |

The order may be re-derived again from a measurement, never from convenience; a re-order is a rule
(pre-registered, named in the register). **DONE = `DEFECT 0` on the certificate band B-STRICT** →
write `research/dd_twin_irf_equiv_<date>/EQUIVALENCE_COMPLETE.md`.

## §2 THE TEMPLATE PER ROW — P52's, verbatim, plus what P52/P53 added

1. Baseline: eleven sealed tokens + Check W + guards T/U/V/W/X/Y + Check Z at its pinned state +
   `git hash-object dd_twin/model/consumption_joint.mod` = the twin object's stamp.
2. Pre-register `DECISION_RULE_P5n.md` in `research/dd_twin_irf_replication_<date>/`
   — **numbering tracks RUNS in order**, as P52/P53 did; the original parenthetical "P54 is row 3"
   is superseded, P54 was the policy run (§1.-142) and **the next rule is P55**: the block's ratchet number AFTER the port, which DEFECT
   lines it retires, WALL 6's verdict from the companion's perceived persistence, and **K3 as written
   in P52 §2** (any unported count above its pin or any DEFECT not on the pin kills).
3. Read every value from `model_object.json`; tag for Check V; archive natives; visible bridges;
   Zimic-rename live laws; never a belief-form combo in the LIVE target (§1.-137(2)).
4. Re-run the CHAIN (`run_pilot.m`), never a block driver. Then `run_pf_battery` → `run_rb3a_probe`
   → `run_shock_battery` → `run_phase_attribution` → `export_twin_model_object` →
   `freeze_parity_record.py` → `--seal` → Check W → T/V/X/Y → `run_equivalence_battery` →
   pin DOWNWARD only → Check Z → S02 dims (Check U) → register entry naming every changed token.
   ⚠ Each MATLAB run is 6–10 min and they cannot overlap; a background task caps at 10 min — run
   the chain and the PF battery as SEPARATE background jobs.
5. **Kill = stop + diagnose + preserve** (P52/P53 precedent): copy the killed pass's reports to
   `research/…/p5n_killed/`, save the code as a patch, restore `dd_twin/` and `documentation/` to
   HEAD, write `FINDINGS_P5n.md`. Never pin, lower or license off a killed run. The SAME row failing
   twice → S-4, a ruling.

## §3 STANDING TRAPS — the P52/P53 additions on top of PORT_ORDER §3 (which all still stand)

- ⚠⚠⚠ **Two wrong things can cancel into the right sign.** A port can be right by the compiled
  model and still fail Check Z, because the wall reads the SUM. Before porting an object that
  REPLACES a channel, measure what that channel was masking (the P52 finding: the labour-income
  target was masking a 5× rate response). Row 3 is placed after rows 1–2 for exactly this.
- ⚠⚠ **Two `diff()` terms in a PAC host crash the preprocessor** (§1.-73, met a FOURTH time at P53);
  an inline `diff(log(X(-1)/exp(Y(-1))))` spawns a unary-op auxiliary the PF seed returns `Inf` on.
  Use a DECLARED variable — **and a mean-zero / re-centred one**: a level auxiliary at −5.7 with a
  zero cold-init kicks the host by coefficient × 5.7 (P53's K1; the §1.-88 class).
- ⚠⚠ The stage-1 harness's consumption-input list (`equivalence_battery.m`, `case 'consumption_pct'`:
  gdp / u_gap / policy rate / cpi) is a CONSUMER of the block's inputs. Once row 3 makes G an input
  of the consumption target, that list is stale by construction — amend it in a pre-registered rule
  BEFORE the run, never after a verdict.
- ⚠ The `monetary_irf.m:460` stale `b2_c = −0.0137` bullet is still queued (the fix is in
  `p52_p53_code.patch`); land it in row 1's seal cycle and name the token.
- ⚠ Twin dims move with preprocessor auxiliaries (a lagged `diff` adds two): predict the endo count
  from the encoding, not from the economics; Check U reads S02's numbers.
- ⚠ MATLAB exit 137 at teardown is the known segfault (§1.-66) — judge by report tokens only.

## §4 NON-NEGOTIABLES — unchanged from PORT_ORDER §4

No wall widened, band moved or sign licensed; production not edited or re-run; every rule
pre-registered, every kill on the symptom; the sealed record moves only under the seal protocol
(with the twin-object re-export); halts S-1..S-4 as before; **nothing committed unless the principal
asks** — report the dirty tree.

## §5 LOOP PROTOCOL

Verify baseline → pre-register → ONE row → chain → seal cycle → equivalence + Check Z → record
(register, this file's §1 table in place, memory) → re-invoke. On `DEFECT 0`: write
`EQUIVALENCE_COMPLETE.md`, and stop with the certificate-mode token and the per-block
distance-to-certificate list — that certificate is the re-estimation phase's admission ticket.
