<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4875e556 | base twin: L85R (= L84A) | written: 2026-09-14 -->
# ROW 10.4 — FIN inside the MCE-of-record (Form-A 10y forward under MCE). Tag `L86A`
Script `apply_10_4.py` (7 anchors). Snapshot `research/model_build/dd_twin_port/lean/snap_10.4/`. Base `L85R` (class table identical to L84A).
Object: `FIN_DEFAULT` false → true — the MCE build's 10-year rate becomes the model-consistent 40-quarter EH average of `AU_I_GAP(+h)` (+ term
premium), as production's REGIME=1 runs `pv_i` forward. Four instruments now restore/expect the DECLARED form instead of a typed fin-OFF.
⚠ rb3a's standing "KILL at K0" compares a 2026-08-22 `before/` archive (endo 373) with today's model (388): a stale vintage, not a FIN finding.
| # | prediction | a miss means |
|---|---|---|
| F1 | R0 and HY columns 0 cells changed; MCE (PF) moves on 10y-reading legs | leak |
| F2 | D1: MCE solves every arm; PESTAR converges; no refusal (LEG C horizon kill of §1.-101 was the old drifting baseline) | a refusal ⇒ REVERT |
| F3 | ⭐ D4 anticipation: E3 10y impact DECLINES with k under MCE (it was exactly 0 for k > 1 under the perceived-AR law) | flat ⇒ Form-A not reaching the exhibit |
| F4 | Check MF S1 PASS (on-disk = declared Form-A); C-H8 PASS; rb3a B7 restore assert holds | instrument defect ⇒ fix, re-run |
| F5 | D3/clause 6: no new kill; MCE D2 ≥ 14 | kill ⇒ REVERT |

## ⛔ `L86A` — REVERTED on one wall (register §1.-429). Evidence `ROW_10_4_L86A/`.
F1 MET (R0/HY unchanged). F2 MET (D1 PASS). ⭐ **F3 MET — MCE anticipation works:** "10y IMPACT declines with k: twin-PF true" (was exactly 0 for
k > 1 under the perceived-AR law). F5 MET: D3 PASS, clause 6 NEW 0, **MCE D2 15 → 16** (the best regime). ⛔ **D5: PF wall W3e False** — one host,
`PE_MCE_AU_IB_NM` terminal/peak **0.387** (wall 5e-2) on a 1.06e-4 deviation; and W1 guess-independence A-vs-B **8.867e-05** vs 1e-8 (ramp vs chain).
**Cause [inferred from which host fails]:** business investment reads the 10-year rate through its user cost; under a PERMANENT shock the 38 lead
auxiliaries' pre-registered FLAT terminal (policy gap held flat beyond T) leaves the forward 10y unsettled at the horizon, so that PE cannot revert,
and the same terminal makes the path horizon-dependent (the §1.-101 LEG C class). **Follow-up, not attempted under the stop rule:** row 7.5(i)'s
explicit one-step fixed-point terminal pin for lead auxiliaries (REPORTED, never landed) — it would move the HY exhibits too, which pass today.
Restored from `snap_10.4/` (FIN_DEFAULT false; three instruments == HEAD); restoration battery `L86R`.
