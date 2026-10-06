<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-06 -->

# DIGEST — row 4c-H1 HYBRID EXHIBIT PROBE (tag L36P, run 3 of record)

Report of record: `hybrid_exhibit_report_L36P.txt` (111 lines, run stamp 2026-09-06 06:42:46, token `HYBRID EXHIBIT PROBE: PASS`, L110-111).

## (1) Controls (all citations = report-of-record line numbers)

- C6(i) true (L9-10) | C6(ii) true (L11) | C6(iii) true, sidecar `built 2026-09-06T06:42:46` (L12-13) | C6 : true (L14)
- C1: mce 2549 lines, hyb 2530 lines (L19); C1 : true (L24)
- C2 counts: PE_MCE_ = 0 (want 0) | au_i10y_i0/i1 = 4 (want == Form-A mce 4 == fin-OFF 6−2) | pac_expectation_pac_/pe_ = 56 (want ≥6) (L27); AU_I10Y_GAP equation line carries no `au_i10y_` token : true, equation printed L28; fin-OFF comparator PE_MCE_=30, au_i10y_i0/i1=6, pe_=42 (L30); C2 : true (L31)
- C3: info.fin.H = 40 (want 40); `H = 40 quarters` in financial_block_report.txt : true; leading factor (1/40)* present : true (L33-34); C3 : true (L37)
- C4: maximum_lead=1 (want 1) | orig_maximum_endo_lead=39 (want 39) | AUX_ENDO_LEAD count=38 (want 38) | maximum_lag=1 unchanged : true | PE_MCE_* count=0 : true (L45-46); C4 : true (L47)
- C5: no-shock converged true, iter 5, relres 6.864e-16 (wall 1e-10) : true (L52); shocked converged true, iter 5, relres 7.378e-16 : true (L53); NEGATIVE CONTROL (cold, maxit=3) relres 4.510e-03, wall FIRES : true (L54); C5 : true (L55)
- C-MF2: perceived-law copy matches FORM_A_PAT : false (want false); PE_MCE-contaminated copy contains PE_MCE_ : true (want true); real hyb file FORM_A true (want true), PE_MCE_ present false (want false) (L85-87); C-MF2 : true (L88)
- C9: consumption_joint_mce.mod byte-identical to entry copy : true; check_mce_form.py exits 0 with S1 PASS : true (L90-91); C9 : true (L92)
- C7: consumption_joint.mod hash entry=6d584195df63a1a45db6a94d5c807707a0c2e082 exit=6d584195df63a1a45db6a94d5c807707a0c2e082 : true (L94); new git-status lines (dd_twin/model) beyond generated/gitignored set: none (empty list, L95); DISCLOSED not asserted: dd_twin/parity+gates status entry [] exit [] (L96); C7 : true (L97)
- C8 pin hashes (entry=exit each): fx_q1_pos_pin.txt 8b46c7dfa9bc (L100) | fx_phase_pin.txt 09a9de2cca02 (L101) | equivalence_pin.txt 9c62db951890 (L102) | coverage_map_pin.txt beb9f07196c4 (L103) | minted_loadings_pin.txt ac45cec79a6b (L104); C8 : true (L105)

## (2) The eight legs (L61-68) + backward reference

leg | hyb-PF peak | R1 (@Q) | rel-R1 | sign | R2 | rel-R2 | sign
--- | --- | --- | --- | --- | --- | --- | ---
consumption | -1.2718% @Q19 | -0.5267 @Q8 | 1.4147 | true | -0.7450 | 0.7072 | true
business inv | -3.3907% @Q10 | -2.3207 @Q10 | 0.4611 | true | -2.4469 | 0.3857 | true
dwelling inv | -0.8146% @Q6 | -0.9703 @Q6 | 0.1605 | true | -0.9288 | 0.1229 | true
prices (pi) | -0.0309%/q @Q13 | -0.0951 @Q4 | 0.6752 | true | -0.0750 | 0.5884 | true
unemployment | +0.1530pp @Q7 | +0.2880 @Q10 | 0.4687 | true | +0.3719 | 0.5886 | true
term structure | +0.4437pp ann | +0.2753 | 0.6116 | true | +0.2609 | 0.7005 | true
exchange rate | -0.1184% @Q8 | -1.7500 @Q7 | 0.9323 | true | -1.5670 | 0.9244 | true
GDP | -0.7420% @Q14 | -0.5991 @Q8 | 0.2385 | true | -0.7006 | 0.0592 | true

Backward reference (R0): consumption peak -1.3131% @Q18 (L43).

## (3) H5/H6/H7/H9/employment

- H5 (L70-71): 10y impact (Q1, ×4) = +0.4437 pp ann (predicted [+0.44,+0.50]); NOT R2 front-load +0.2609. H6 ratio to R2 pin +0.2609 = 1.7005x (~1.8x predicted).
- Context (L72-73): ln_C -1.2718 (R2 -0.7450) | ln_IB -3.3907 (R2 -2.4469) | ln_IH -0.8146 (R2 -0.9288) | u_gap +0.1530 @Q7 (R2 +0.3719 @Q11) | s_gap -0.1184 @Q8 (R2 -1.5670 @Q7) | yhat_au (context, not in the 8 legs) R2 -0.6397 @Q8
- H9 (L75): all eight legs sign-correct vs both R1 and R2 : true
- H7 (L77-78): fx_ok (R10-P's form, printed only) : true; Q1/Q2/Q4/Q8/Q12 = -0.0377/-0.0653/-0.0989/-0.1184/-0.1129; predicted s_gap(Q1) ~ -0.041, peak ~ -0.13 @Q8
- fx_phase ratio (L80-81, full T=200, printed only) = 0.338312; hump +0.040054% @Q200 | trough -0.118392% @Q8
- Employment AU_N (L83): peak -0.1799% @Q8; sign leg employment FALLS : true

## (4) run-1 → run-3 deltas (diff, stamps not normalised)

- C6(ii): run1 `false (fin differs; )` → run3 `true`. Cause per PREREG amendment §2: `build_joint_mce.m:175` sets `fin.H = NaN` under fin-OFF; `isequal(NaN,NaN)` is false; fixed to `isequaln`.
- C2: run1 predicate "want 0", measured 4, `C2 : false` → run3 amended predicate "want == Form-A mce 4 == fin-OFF 6−2", plus new AU_I10Y_GAP-line-token assertion (true) and amendment note; `C2 : true`. run1 fin-OFF comparator line identical (PE_MCE_=30, au_i10y_i0/i1=6, pe_=42).
- C5 negative control: run1 `nc=b1` (warm-started via `pf_solve_twin.m:134`'s `opt.guess`) → relres 7.691e-16, wall did NOT fire, `C5 : false`. run3: cold guess-free base options, maxit=3, relres 4.510e-03, wall FIRES, `C5 : true`.
- C6 top-line / probe verdict: run1 `C6 : false` → `HYBRID EXHIBIT PROBE: CONTROL FAILURE at C6 -- clause 4 STOP`; run3 `C6 : true` → `HYBRID EXHIBIT PROBE: PASS`.
- Only other run1/run3 diffs: run stamp (L3) and sidecar built-time (L13) — cosmetic.
- run2 vs run3: diff shows exactly 3 hunks — line 3 (stamp), line 13 (sidecar built-time), and lines 28-519 (run2's C2 excerpt regexp `.*$` matched across newlines in MATLAB and dumped ~490 lines of the .mod, from the AU_I10Y_GAP equation through `end;]`; run3's fixed `[^\n]*` regexp prints only the single equation line). Confirmed: no eight-leg number, no H5/H6/H7/H9/employment/fx_phase number, and no other control value differs between run2 and run3.
- PREREG's INSTRUMENT AMENDMENTS section (verbatim facts): "Predictions H1–H11 are unchanged and were NOT read for verdict from run 1; run 2 is the run of record" [superseded by the C2 print-defect fix] — "run 3 is the run of record, numerically identical by construction." Also amended BEFORE run 1 (V2): C7's git-status scope narrowed to `dd_twin/model` with `dd_twin/parity`+`gates` PRINTED as disclosure (concurrent row 4a-B3 build).

## (5) git status + check_mce_form.py

`git status --short dd_twin/model dd_twin/aux .gitignore`:
```
 M .gitignore
 M dd_twin/aux/check_mce_form.py
 M dd_twin/model/build_joint_mce.m
```
(`dd_twin/model/consumption_joint_hyb.mod` and `consumption_joint_mce.PRODUCER.txt` are gitignored, per `.gitignore:324` / `:320`.)

`python3 dd_twin/aux/check_mce_form.py` (exit 0): S1 PASS (on-disk fin-OFF form matches declared form of record) | S2 PASS (sidecar FORM matches derived on-disk form) | S3 informational: hash-object == HEAD blob == 2dcf89807b482ae4fde97987e0f2308d6fb7511b | S4 ran as PASS, not SKIPPED — `consumption_joint_hyb.mod` exists on disk at run time (leftover generated artefact): S4a PASS (Form-A EH average), S4b PASS (no PE_MCE_ token), S4c PASS (sidecar reads FORM Hybrid) | CHECK MF overall: PASS.
