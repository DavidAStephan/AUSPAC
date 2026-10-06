<!-- model-sha1: 76a0d45c6116 (the record, L158A) | written 2026-09-27, BEFORE any build | register §1.-645 onward -->
# Pre-registration: the NL6-C1b re-land on L158A under W3E-R (workstream 5)

Written before any build. Nothing here is amended after a result; a missed prediction is disclosed.

## What changes against the first build (§1.-634)
- **Same row and apply script:** `apply_NL6C1b.py`, with its anchors verified on a D1+D3 tree copy at §1.-645.
- **New base:** the record is now L158A (D1 + D3 in), so the compiled model is NEW. There is no blob to match, and the full protocol runs.
- **The wall that reverted it is gone:** it was killed only by the legacy W3e ratio (5.025e-2). W3e is now W3E-R (R109).

## Chain (stops on any failed step)
1. **Pre-build snapshot:** `NL_SNAP=save NL_TAG=NL6C1bpre nl_baseline_snap` on L158A.
2. **Apply** `apply_NL6C1b.py`, then the **pilot**, judged by its log.
3. **Controls:** `nl6_c1b_controls.m` (C-NL6-4 block-side share count, C-NL6-6, the no-shock bounds).
4. **Mini:** all 15 walled LR arms plus eps_tot_perm (REPORT). 0 FAIL/MOVING outside lr_pin's OPEN set; every arm solves.
5. **The NL6 phase battery**, once C1c is either built or confirmed blocked. If C1c is not built this session, the battery runs on C1b alone.

## Predictions
| # | object | prediction | basis |
|---|---|---|---|
| P1 | pilot | ALL PASS by its log | §1.-634 |
| P2 | C-NL6-4 / C-NL6-6 | true / true | §1.-634 |
| P3 | no-shock against L158A (calibration HELD). The spec's original bounds (0.005 % / 0.002 pp / 0.1 pp) were MISSED and attributed at §1.-634 and are **not kill clauses**. Predicted as the measured reproduction [I: D1/D3 do not touch the trade legs] | max\|ΔYER\| 0.0047 % ± 0.002; max\|ΔU_GAP\| 0.0025 pp ± 0.001; max\|ΔNFA\| 0.67 pp ± 0.10 near Q36 | §1.-634; `nl6_c1b_attrib.txt` |
| P4 | mini | 0 new unpinned; the first build's 6-arm mini was 426/426 | §1.-634 |
| **P5** | **battery W3E-R** | every host PASS under ρ̄ 0.99288. HH_COR within ±5e-4 of L158A's 0.99182; the others within ±3e-4 [I]. On the legacy statistic C1b shrank the early peak 1.8 % and the late mean 0.2 %; W3E-R reads no early window | SPEC_W3E_R §2 |
| P6 | battery D0–D4 | as L156A: D0 no new failure; D1 PASS; D3 17 standing; D2′ PASS; class table ≈ 1 cell moved | §1.-634 |

## Kill clauses (SPEC_NL6-C §4, unchanged)
- STOP: a pilot ABORT, or a failing C-NL6-4 / C-NL6-6.
- REVERT: a mini with a new unpinned FAIL/MOVING.
- REVERT at the phase battery: a new D0 outside R96/R99, a lost D3 sign, a D2′ implausible cell, **any D5 wall** (W3E-R FAIL or VOID), or LR1/LR2 not exact.
