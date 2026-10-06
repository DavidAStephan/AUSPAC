<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-04 -->
# ADJUDICATION — ladder row 4b-M8 (stage S3, PROBE), run 1 of `pf_ih_regressor_drift_probe.m` (2026-09-04) — analyst (Opus); orchestrator-checked
<!-- report: dd_twin/probes/pf_ih_regressor_drift_probe_report.txt (archived RUN1 copy in this folder); twin state L29B: endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63 -->
<!-- ⚠ register number: §1.-303 (the analyst's draft said -302; that is row 2.4c's) -->

## §5 OUTCOME
| # | predicted | measured | verdict |
|---|---|---|---|
| M8-P1 | gObs +5.0738e-3, gOwn +5.5602e-3, dist 0.173 | `gObs +5.0738e-03 … g 5.5602e-03 … dist 0.173` (rpt:9) | HIT |
| M8-P2 | pnew leg 85–105 % of gapdrift, central 98 | 99.07 % (dLj −4.8183e-4 of gapdrift −4.8635e-4) (rpt:26) | HIT |
| M8-P3 | uc+hd+ph `\|Σ\| ≤ 6 %` | 0.93 % (Σ = −4.52e-6/q) (rpt:23-25) | HIT |
| M8-P4 | PI_IH − PI_C sustained +0.20..+0.36, central +0.280 | +0.2776 %/q (rpt:39) | HIT |
| M8-P5 | identity < 1e-12 | 2.272e-13 (rpt:45) | HIT |
| M8-P6 | PI_IH within 0.10 of the star drift; ≥ 0.5 above pi_ss | 1.8882 vs star 1.5733 = 0.3149 (miss); 1.2632 above pi_ss (hit) | MISS, disclosed — the prediction compared a PERCENT rate to a LEVEL drift across the base wedge `AU_PIBAR − au_piss_au = 0.9431 − 0.6250 = 0.3181`; on like bases `diff(AU_P_IH_L) = 1.5701` vs star 1.5733, gap −0.0032/q: the substance held by 30× [inferred, arithmetic from rpt:37-43] |
| M8-P7 | pnew drift sustained, spread(1:3)/\|mean\| < 0.30 | 0.145 (profile −4.234/−4.891/−4.913e-4) (rpt:26) | HIT |
| M8-P8 | wall 5.5–6.0× away; differential ≈ 1.62 %/q | 5.783×; 1.6205 %/q (rpt:52-53) | HIT |

## Controls — 7/7 PASS
M8-C1 `res_carry=hosts res_window=12 trend=true : true` (rpt:14). M8-C2 sum control 2.229e-15 over 3:400 (rpt:20). M8-C3 8.348e-18; `pf_own_rate` reproduces the shipped row to 1e-12 (rpt:34). M8-C4 identity 2.272e-13 whole series (rpt:45). M8-C5 six params via `pv`; `au_ih_pnew = 0.1735616 > 0` (rpt:16). M8-C6 `au_dwl_scale = 1` exactly (rpt:47) — upgraded [inferred] → [stated]. M8-C7 `consumption_joint.mod` sha1 `6d584195df63…` unchanged (rpt:62).

## R1 / R2 (the coder's resolutions)
R1 — sound as a SUSTAINEDNESS test (SPRW 0.30 reused, no new number), not by itself the R9-class reading; the class attribution is B3's anchor chain: `AU_P_IH_STAR_L`'s drift 1.5733 = `0.9626*1.5736 + 0.0374*1.5665`, the AU_PQ_NM own rate row 4b-M5 referred to R9. Ledger wording takes the two-part form. R2 — sound: 3:400 is the entire domain on which the identity is defined; the control sweeps 398 quarters including both path ends.

## Decide statement (rpt:58-60, verbatim)
> pnew share 99.07 % (>= 50 : true) ; differential sustained positive (spread(1:3) 0.145 < 0.30) : true => R9-class : true. The term DOES NOT NEED its own anchor before the margin is reached (wall at 5.783x today's gap-drift, i.e. a differential of 1.6205 %/q), because the pnew leg carries essentially all of the gap-drift and its sustained AU_PI_IH-AU_PI_C differential is the same joint-model nominal-side object row 4b-M5 referred to R9.
Follows from the pre-registered rule (≥ 50 % AND R9-class).

## What it says about R9
`AU_PI_IH` error-corrects (`prices.mod:1213-1218`) to `AU_P_IH_STAR_L = au_pih_wq*AU_P_QNM_L + (1−au_pih_wq)*AU_P_M_L` (`:1226`, 96.26 % / 3.74 %); `AU_P_C_L` (`:1231-1232`) has NO error-correction reader (LAUNCH-ZERO, `b_ECM_pc` absent since §1.-268). Two levels, two anchors ⇒ the differential is STRUCTURAL: `diff(AU_P_IH_L)` 1.5701 vs star 1.5733 against `diff(AU_P_C_L)` 1.2925; difference 0.2776 %/q, flat across windows 2–4. Both rates sit above pi_ss 0.625 for R9's reason: `AU_PIBAR` sustains +0.9431 and `100*dlog(AU_PQ_NM)` +1.5736 on the no-shock PF path. The dwelling target inherits it, it does not create it. Disclosure: the classifier is drift-based, so the pnew leg's LEVEL offset (−0.0198 → −0.1631 log points at Q372, growing) never trips `pf_termpe`; the 5.783× margin is a margin on a RATE.

## Pin moves: NONE. Ledger: row 4b-M8 LANDED, battery = the twin state L29B (the row-0.3 precedent: a probe cites the state it was measured against), register §1.-303. SYNTHESIS addendum sentence (A1.11): "Row 4b-M8: the AU_IH gap-drift at 0.173 of the wall is 99.07 % one term — `−au_ih_pnew*(AU_P_IH_L(-1)−AU_P_C_L(-1))/100`, drifting at exactly `−au_ih_pnew*(AU_PI_IH − AU_PI_C)/100 = −4.82e-4`/q — and that differential (+0.2776 %/q, sustained) is the AU_PQ_NM own-rate excess R9 owns arriving through the dwelling deflator's ECM anchor, so the term is measured, disclosed, and left to R9 with a 5.783× margin."

## VERDICT: LANDED (probe MEASURED, all seven controls PASS; no model change was made).
