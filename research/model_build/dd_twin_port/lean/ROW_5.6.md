<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-07 -->
# ROW 5 (ledger 5.6) — THE PF EXHIBIT GOES MULTI-SHOCK (probe-only; HY filed separately)
Tag: L44P (PROBE-ONLY — no `.mod` change, no battery owed; the 4c-H1/L36P precedent)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: dd_twin/model/pf_exhibit_setup.m, dd_twin/probes/pf_class_shocks_probe.m, dd_twin/probes/pf_class_shocks_report.txt, research/model_build/dd_twin_port/lean/ROW_5.6.md
Snapshot: research/model_build/dd_twin_port/lean/snap_5.6/

## Object
5.6 is the only OPEN row on the critical path `5.6 → 5.2 → 5.3 → 5.4 → 6` (acceptance items 3–5). §7.6(1)
wants the shock set under all three regimes; **R0 already has it**, while `pf_monetary_irf.m` and
`hyb_monetary_irf.m` are **monetary-only** — both hardcode `eps_i` and read `eps_i.csv`.
**Why a new probe, not a refactor.** `pf_monetary_irf.m` is 536 lines and **wall-bearing** (`fx_ok`, the
`fx_phase` ratchet, the terminal classification, two pin writes); generalising it in place would put
eight shocks behind walls pinned for one. Instead **a NEW REPORTING-ONLY probe** beside it — no wall,
pin or ratchet — which is what §7.6(2) asks and R9-P (§1.-314) ruled. `pf_exhibit_setup` hardcodes
`res_AU_I_GAP` (`:73`) and bakes it into the PF map (`:92`), so it gains an **OPTIONAL** shock argument;
**all ten callers must stay byte-identical** (P51-A idiom).
⚠ **`level`/`decay` arms are MEASURED, not assumed** — PESTAR is derived once on the **no-shock** path
(`:27`), so a permanent shock's terminal condition is not the one it is solved against. A refusal is a
**RESULT, never a thing to fix** (clause 4). **HY NOT attempted** — filed as row **`5.6b`**.

## Edits
1. `dd_twin/model/pf_exhibit_setup.m` — optional 3rd arg `shk`; the default reproduces today's exactly.
2. `dd_twin/probes/pf_class_shocks_probe.m` (NEW) + report — per arm of `shock_defs('class')`: no-shock
   and shocked PF solve, differenced, peak/Q1 for the D-table series; convergence per arm.

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | ⭐ with no 3rd arg, `S.ishk`/`S.shock` equal today's values EXACTLY — all **ten** callers unchanged | a moved default silently re-points every PF exhibit and gate, walled ones included |
| P2 | every `res` arm converges under the shared terminal condition (relres < 1e-10) | a res innovation decays, so the no-shock PESTAR is its own; a refusal means the generalisation broke the map |
| P3 | ⚠ MEASURED, not predicted: each `level`/`decay` arm reported CONVERGED or REFUSED with its relres | **a refusal is the finding; widening anything to cure it is the clause-4 offence** |
| P4 | ⭐ CONTROL: for `eps_i` the probe reproduces `pf_monetary_irf_report.txt`'s own numbers | different physics on the one shock that already has a walled exhibit ⇒ the generalisation is wrong |
| P5+P6 | no wall/pin/ratchet (`fx_phase_pin`, `fx_q1_pos_pin` byte-identical); `mod_sha1` UNCHANGED `737d70bf9331`; `dynare/` clean; 0 of 145 legs move | this row must add no blocking surface, and it is probe-only |

## VERDICT — 2026-09-07 (numbers from `dd_twin/probes/pf_class_shocks_report.txt`)
| # | MET? | evidence |
|---|---|---|
| P1 | **MET** | the no-3rd-arg branch is HEAD's **seven statements** verbatim, same position, same consumer `pf_map_twin(…, S.ishk, S.shock)`; runtime `S.ishk = 47`, `S.shock = 0.250000`; all **ten** callers pass 1–2 args and are untouched. ⚠ the `git diff` is the evidence, not the probe's 3-statement regex |
| P2 | ⛔ **MISSED on 1 of 7 `res` arms — reported, NOT cured** | six converge in **5 iterations**; `eps_pQ_nm` takes **201**, hitting `maxit=200` with `d1.ok=false` and Dynare `error = 2.5977e-09`. ⚠ **But `relres = 2.301e-11` is INSIDE the pre-registered 1e-10 band**: `pf_solve_twin.m:210` makes `dynatol.f` a **stopping rule** and `d.relres` **the correctness test**. So Newton exhausted its iteration budget on a solution that meets the correctness wall. MISSED is the strict reading (`conv` needs `d1.ok` too) and is what is recorded; `maxit` was never raised (clause 4) |
| P3 | ⛔ **SUPERSEDED BY C2 — NOT DELIVERABLE** (finding 2) | all four ran and "CONVERGED", which is what made C2 worth printing |
| P4 | ⭐ **MET** | on four legs verified object-identical (same variable, same transform), the generalised path reproduces the **walled** `pf_monetary_irf_report.txt`: `ln_C` −0.617045 @Q12, `ln_IB` −2.142157 @Q28, `pi_au` −0.160699 @Q7, `s_gap` −0.130055 @Q8 — worst \|diff\| **4.509e-05** < 1e-4 (4-dp rounding) |
| P5+P6+C0 | **MET** | no wall, pin or ratchet added or touched; `mod_sha1` `737d70bf9331` entry and exit; `dynare/` clean; 0 of 145 legs move; and cloning `S0.a` over `ishk`/`shock` is `isequaln` to a fresh setup call, so only 2 of 12 arms recompile |

**Clause line:** clauses 1–5 **NOT MEASURED** (probe-only). ⚖ **LAND the `res`-arm exhibit.** Pins: none. **Settles:**
1. ⭐ **THE GENERALISATION IS THE SAME PHYSICS** (P4): on the one shock that already has a walled exhibit the new path reproduces it to 4.5e-05, inheriting none of its walls. That licenses reading the rest.
2. ⛔⭐⭐ **THE `level`/`decay` ARMS ARE NOT DELIVERABLE.** `eps_ustar` arm **A** (permanent) and arm **B**
   (the same shift decayed at ρ=0.97, an arm existing *precisely* to measure the convention mismatch)
   come out **BYTE-IDENTICAL** — C2: `max |A − B|` = **0.000e+00** over 11 legs. Two different shocks
   must not give one path ⇒ every `level`/`decay` number here answers a **Q1 blip, not the certified
   shock**. ⚠ **C2 IS A TAUTOLOGY CHECK, NOT A MEASUREMENT** — this probe never forwards `sh.kind`/
   `sh.decay`, so identity is forced by its own design and C2 would fire even after the injection were
   fixed. The shape-blindness is a **[stated] code fact** (`pf_solve_twin.m:129-131`, Q1-only), not an
   inference from C2. ⚠ They "converged" beautifully — convergence is not validity. Row **`5.6c`** is
   **TWO** edits: multi-quarter injection in `pf_solve_twin.m` **and** the probe forwarding the shape.
3. **`eps_pQ_nm`: Newton stopped at `maxit` with a solution INSIDE the correctness wall** (not "refuses"
   — `pf_solve_twin.m:210`). Its numbers are **deliverable as a diagnostic with that disclosure**, not
   as a certified exhibit line; settled by `5.6c`. ⚠ The probe's token is therefore **expected-FAIL**
   until then. **HY not attempted** (separate compile, own baseline) — row **`5.6b`**.
⚠ **5.2 stays BLOCKED**, now on `5.6b` + `5.6c` rather than on this row. **Next:** `4b-M1`, `3.8C`, `M10`, `5.6b`, `5.6c`.
