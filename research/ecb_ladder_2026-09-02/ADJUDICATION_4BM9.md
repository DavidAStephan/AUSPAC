<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-04 -->
# ADJUDICATION — ladder row 4b-M9 (stage S4, PROBE), run 2 of `pf_hosts_loo_probe.m` (2026-09-04) — analyst (Opus); orchestrator-checked
<!-- report: dd_twin/probes/pf_hosts_loo_probe_report.txt (RUN2 archived here; RUN1_FAIL archived here); twin state L29B: endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63; register §1.-304 -->

## §5 OUTCOME
| # | predicted | measured | verdict |
|---|---|---|---|
| M9-P1 | `ALL` = `S.d2T0.termpe_tbl(kPQ).gObs` to 1e-10; gObs ≈ 1.5734e-2 | +1.5734e-02, excess +9.4838e-03 (rpt:12), C1 true | HIT |
| M9-P2 | `NONE-11` removes 72–92 % | 87.07 % (rpt:14) | HIT (stale L23B comparator 83.0 %, disclosed) |
| M9-P3 | `PAIR` removes 2–15 % | 6.03 % (rpt:16) | HIT (comparator 7.7 %) |
| M9-P4 | largest single REAL-side, ≥ 20 %; N + HH_COR ≥ 30 % | largest = `res_AU_W` 70.64 % (nominal); N + HH_COR = 25.23 % (rpt:42) | MISS, both legs |
| M9-P5 | non-additive, gap ≥ 5 pp | Σ singles 86.52 vs NONE-11 87.07, gap −0.55 pp (rpt:41) | MISS — the system is linear |
| M9-P6 | 0–3 REFUSED rows | 0 REFUSED, 0 NOCONV, every relres ~1e-15 (rpt:43) | HIT on the band; the substantive expectation did not occur, disclosed |
| M9-P7 | AU_IH gap-drift moves with CPI | 14 rows, monotone in CPI (rpt:44-58) | REPORTED |

## What the misses teach
(a) `res_AU_W` = +1.8339e-3 is the smallest-but-one constant and the largest effect: it enters wage GROWTH (`consumption_joint_mce.mod:2259`) and compounds through the PAC lag, `AU_PIW_GAP` (`:2153`), the ULC leg `au_pq_ulc_sr/100` (`:2147`) and the `omega_pibar` anchor loop (`:1957`); anchor 0.9431 → 0.7310 when dropped, 0.6733 at NONE-11 [stated]; the loop-gain decomposition [inferred]. (b) `res_AU_PQ_NM` = −7.8453e-3 enters the same price line with the opposite sign: dropping it raises gObs 1.5734e-2 → 2.1842e-2 (share −64.40 %); the pair reproduces its two singles to 0.21 pp — §1.-292's "nominal pair 7.7 %" was a NET the set-wise measurement could not see. (c) Additivity to −0.55 pp: the excess is linear in the carried constants; a `res_carry` decision is a budget (`hosts_real` 6 %, `res_AU_W` alone 71 %, `none` 87 %, ~13 % non-residual). Nothing here proposes an option.

## Controls — 7/7 PASS (rpt:63)
C1 `ALL` gObs +1.5734e-02 (not the stale 1.3509e-2); C2 `NONE-11` vs `twin_baseline('none')` and `PAIR` vs `'hosts_real'` max|d| = 0 (rpt:8), in BOTH runs; C3 passes in run 2 (run 1 failed on the three multi/zero-column rows only — an assertion-shape defect fixed to `isequal(sort(find(...)))` with an explicit empty branch; every measurement row byte-identical between runs, verified row by row against the archived RUN1 report); C4 eleven discovered columns = the named list (rpt:5-6); C5 relres ≤ 1.482e-15 on every row; C6 statistics from `d.termpe_tbl` (share normalisation `pf_hosts_loo_probe.m:229`, additivity `:260-264` over the eleven singles, NaN-skipping); C7 both `.mod` sha1 unchanged (rpt:61).

## The 4b-M8 cross-check
`AU_IH` gap-drift −4.8635e-4 (ALL, 0.173 of the wall) → −1.5766e-4 (`res_AU_W` dropped, 0.056) → −4.081e-5 (NONE-11, 0.015); `res_AU_PQ_NM` dropped → −7.8678e-4 (0.280, inside the wall). Monotone in CPI across all 14 rows — co-movement, not proportionality (|gapdrift|/CPI 2.87e-4 at ALL vs 5.27e-5 at NONE-11), disclosed.

## Clauses: not applicable (a probe scores no leg). R8 block untouched. Comparators (83.0 / 7.7 / 17 %, L23B vintage) disclosed as WARNINGS. INSIDE/TOTALGAP untouched. Pin moves: NONE. NOTHING RULED: R9 OPEN; no `res_carry` change proposed; the `'hosts'` default (§1.-118/§1.-120) and `res_decay` untouched.

## VERDICT: LANDED (probe MEASURED; 7/7 controls PASS; P4 and P5 scored MISS and are the stage's findings). Ledger row 4b-M9 LANDED (battery = twin state L29B), register §1.-304, R9 §8 note pointer added, SYNTHESIS A1.12.
