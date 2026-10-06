<!-- twin mod_sha1: 5c9fa636ec65 (record after L1, battery L140A) | written 2026-09-25 | register §1.-594 -->
# Rows L1b, F2, F3, F4 — re-measured on the record after F1 and L1 (measurement only; no model change)

All numbers `[stated]` from the L140A class table, `evidence/l1b_ugap_decomp.txt` (R0, every closure 0.0000), `evidence/f3_t0.txt`,
the block reports' own NLS / OLS fits, and the twin's history (`dd_twin/data/dbase_updated.mat`, NW(4)).

## L1b — why unemployment over-reacts
- **Identity decomposition (R0).** eps_g @Q2: u −0.634 = employment −0.677 + participation +0.043. Employment +0.68 % = market
  +0.47 (own +0.72 %) + non-market +0.21 (own +0.68 %, on non-market output +2.7 %). eps_i @Q12: u +0.313 = employment +0.407
  + participation −0.094; market employment −0.60 % own. Hours per head move as well (+1.04 @Q4 on eps_g; −0.56 on eps_i). Labour
  input (heads × hours) moves 1.5–2× GDP on both shocks.
- **Hypotheses measured and REJECTED:** (i) market employment double-counts non-market output — the market sector's own gap is
  +1.23 % against the aggregate +1.16 %, so re-reading the target on the market gap gains nothing; (ii) participation's slope —
  the lagged discouraged-worker slope is unidentified (−0.006, t −0.13); persistence 0.86 (t 16) confirms the imposed 0.85; a
  contemporaneous slope (−0.13, t −2.33) is a form change and would cut the impact by ~6 % only.
- **Against Australian history.** Gap form u_gap on y_gap −0.49 (t −3.6; circular — both are model gaps); raw difference form
  ΔU on ΔGDP (y/y) −0.31 (t −6.2), −0.24 ex-2020/21. The IRF ratio (~−0.55) sits with the gap form and is ~2× the raw-data one.
- **Verdict: RULED (measurement).** No data-identified parameter carries the over-response; the host speeds estimate FASTER
  (L1). What remains is a labour-hoarding DESIGN choice — how far hours absorb before heads move — **for the principal**.

## F2 — eps_g CPI (−0.062 / −0.025 / −0.042 vs +0.147..+0.445)
- The early lobe carries the class sign (+0.046 @Q6, R0); the argmax is a late negative lobe driven by the rate path (P0.6).
- The price host's own NLS (1996Q2–2025Q4): EC speed 0.0028 (t 0.45; live 0.2577), ULC leg −0.071 (t −1.03; live 0.3488) —
  **neither identified**; only the lag (0.491, t 3.20; live 0.3037) is. The production-ported gap leg `au_pq_ygap_sr` −0.0013
  (production's own "wrong-signed and insignificant" b2_pQ) is numerically negligible (~−0.00001 %/q on a 0.7 % gap).
- **Verdict: RULED (measurement).** The small CPI response is what the Australian price/wage data support (the flat AU Phillips);
  raising it to the class band would impose a stylised fact without an estimate. The price host's significant lag belongs to
  Phase P6 (prices).

## F3 — eps_g policy rate (+0.397 / +0.202 / +0.336 vs +0.22..+0.28)
- P0.6: the rate is ~all the u-gap input. The twin's own fit of the rule: ρ 0.9641 (s.e. 0.019), π-weight 0.0436 (t 3.03),
  u-weight −0.0114 (t −1.02, unidentified). Conditional on the imposed u-weight (−0.0273): ρ 0.9504 (t 55), π 0.0349 (t 2.45).
  **Tier 0 (override, R0):** eps_g rate +0.397 → +0.387; eps_i GDP −0.546 → −0.535 — a negligible move.
- The lever is the UNIDENTIFIED u-weight (long run 0.64 %/q per pp u-gap, ~2.6 annualised). The workflow's "ECB-MC 1.5 / 0.5 /
  0.85" is unsourced: ECB-BASE's rule (WP2315 eq. 48) responds to the CHANGE in the output gap with parameters "calibrated in line
  with the NAWM", not printed; ECB-MC prints none.
- **Verdict: RULED (measurement).** The two significant estimates go to Phase P6 (policy block). The u-weight is a
  **principal's choice** (a sourced class value, or production's).

## F4 — eps_g imports: CLOSED, MET
- eps_g imports +0.536 / +0.420 / +0.527 — INSIDE +0.41..+1.13 in all three regimes (D3 regained at F1, L139A); eps_i imports
  −0.79 / −0.58 / −0.94, inside. **Verdict: RULED — met by F1.**
