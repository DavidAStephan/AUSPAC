<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | written: 2026-10-06 after the row chain (evidence/ir62_chain.out), battery IR6 (dd_twin/ledger/IR6.done), and R145's test (evidence/ir62/r145.txt) | R184, R186 -->
# Adjudication: IR6.2 — the employment launch add-factor as the forecasting-mode default

**Verdict: LAND** (R184; confirmed after the battery by R186). Every named STOP passed. Each prediction is scored below.

## Digest (numbers only)
| item | measured | source |
|---|---|---|
| apply | 6 anchors; sentinel R184 | `evidence/ir62/apply.log` |
| P1 pilot | `PILOT GATE: ALL PASS`; no `PILOT: ABORTED` | `ir62_chain.out`, `ir62/pilot.log` |
| P2 Check H / Check T | PASS / PASS | `ir62_chain.out` |
| P3 C-PV + joint blob | strict PASS (70 `.inc`, 1040 literals); blob 3ccc44b8f675 unchanged; all-joints C-PV PASS at step 8 | the same |
| C-Q1 (reported) | `AU_YER` Q1 +0.0000 %, Q4 +0.0176, Q8 −0.0507; `AU_U_GAP` Q1 −0.130, Q4 −0.309, Q8 +0.079 | `ir62/nl_snap_IR62_vs_IR62pre.txt` |
| P4 recalibration + RC | YUP −0.029488073 → −0.029488736; NADD −0.0028797029 → −0.0028797114; Check RC PASS | `ir62/unconditional.log`, RC |
| P6 mini | 0 new kill-class rows; arms not SOLVED []; 0 R96/R99 family | `ir62/mini_score.txt` |
| P7 | PF PHASE-2 PROBE PASS; PF GATES ALL WALLS PASS | `ir62_chain.out` |
| battery IR6 | NO KILL; D1 / D2′ / D3 / D4 / D5 PASS, D0 OPEN, D6 RETIRED — identical to IR4; joint byte-identical | `dd_twin/ledger/IR6.done` |
| class table | 567 changed numbers with \|x\| > 0.05; worst 1.36 % (HY `unemployment_rate_pp` peak +0.2139 → +0.2110); R0 cells ≤ 0.74 %; the PF column ≤ 0.82 % | `ir62/classtable_movement.txt` |
| guards (battery) | FAIL: Check U (README §6.2: −1.8145 → −1.8126, −0.4487 → −0.448, 99.95 → 99.89), Check O (SYNTHESIS A59 since added → PASS), Check W (the sealed parity record: five PF/monetary reports moved, no token flip, IRF numbers ≤ 0.4 %, solver diagnostics ≤ 4.2 % — `evidence/ir62/parity_drift.txt`) and Check TT (the regime table stale on the re-run class table). W, TT and U are this prereg's hand acts; W and TT were also FAIL in IR4.done's block before that phase's hand acts. All others PASS. | `IR6.done` guard block |
| R145 test (record launch) | off: u-gap Q1/Q4/Q8 +0.262/+0.862/+1.190, max\|u\| Q1–40 1.190; on: +0.131/+0.553/+1.269, max 1.269; L1 FAIL for both; L2/L3/L4 PASS | `ir62/r145.txt` |

## Predictions scored
| prediction | outcome |
|---|---|
| forecast of record Δu h1 / h4 / h8 = +0.10 / +0.52 / +1.24 (±0.02) | **met in differences `[stated]`; the level is `[inferred]`** (IR6.1's off arm plus a 6.6e-7 recalibration drift; the forecast-of-record re-run prints Δu directly). In u-gap terms (r145.txt), the convention lowers Q1 by 0.131 and Q4 by 0.309 and raises Q8 by 0.079. That matches IR6.1's Δu deltas: −0.130 / −0.310 / +0.079. |
| YUP / NADD move < 1e-4 | **met** (6.6e-7 and 8.5e-9) |
| class-table R0 cells ≤ 1 % of peak | **met** (R0 worst 0.74 %) |
| class-table MCE / HY | no prediction (HY worst 1.36 %; the PF column worst 0.82 %) |
| D2 R0 ±1; D3 no flip | **met** (the scoreboard is unchanged) |
| mini unchanged class | **met** |
| the 13 example reports: walls hold; deviations within ~1 % | **walls: met** (all 13 walled). **The 6 scenario examples: met** (worst 0.33 %). **The 7 optimal-control examples: MISSED** (6–25 %, worst OC_EXAMPLE_MCE `rule_deviation_ann_pp` 25 %). Their loss is taken on the forecast of record, so the optimal plan responds to the baseline's unemployment profile, which this row changes on purpose. They are not shock IRFs, and the prereg wrongly grouped them with the examples. Not a STOP; disclosed (`evidence/ir62/specs_deviation_change.txt`). |
| forecast of record, re-run (`EXAMPLE_policy_rate/baseline.csv`) | AU_U 4.318 / 4.739 / 5.456 at h1 / h4 / h8 from launch 4.218, i.e. Δu +0.10 / +0.52 / +1.24: **met** (the level is now `[stated]`) |

## Clauses
- **D1, D3, D5 (KILL, by reference):** PASS. No STOP fired.
- **R145 (closed):** the built row re-times the record launch's swing: the Q8 peak is 0.08 pp higher. This is the measured fact the
  principal ruled on in R186. R145's property (the hump is disclosed, not removed) stands.
