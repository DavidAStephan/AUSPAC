<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | written: 2026-10-06 (IR2.E1: M12; Tier 0; nothing built) -->
# ROW IR2.E1 (M12) — VA price → GDP deflator pass-through; the nominal discrepancy

Evidence: `identity_h0.txt` (dump `evidence/probe/b1_base`, `costpush_1pct_ruleoff`, R0).
- Identity `[stated]`: `AU_PGDP = AU_YEN/AU_YER` (:3290), `AU_YEN` = real GDP × the expenditure components' nominal/real ratio (:3287),
  `AU_SD_N = AU_YEN − AU_GVAN − AU_TLS_N` (:3347): two independently built sides, the discrepancy their residual.
- Measurement `[stated]`: a +1 % non-mining VA price at h0 raises nominal VA +3.70 $bn and nominal expenditure only +2.03; **`AU_SD_N` falls
  −1.77, absorbing 48 % of the nominal VA rise**; the GDP deflator passes +0.27 % @0, +0.41 % @1–4 as the expenditure deflators follow with
  lags (CPI +0.31 @0, +0.50 @1). SD_N's no-shock level is 2.8 % of nominal GDP.
- IR1 re-framing: on the like-for-like object (FR-BDF's VA price) the 5.2.6 magnitude reading was the wrong object (VA inflation +1.00 @0).
  ECB-BASE D.9 sized on its stated GDP-deflator +1 pp needs VA inflation +3.58 pp ann. (pass-through 0.28).
- Classification `[inferred]`: (a) correct by design — expenditure deflators follow their own laws with lags and the nominal discrepancy, an
  ex-post residual (not a modelled object), absorbs the timing gap; not an accounting bug (the identity holds by construction). Whether the
  expenditure deflators SHOULD pass VA prices through contemporaneously (an IO link) is (b), a design question.
- The −60..−73 $bn `AU_SD_N` in early truncated forecast builds is F8's mechanism (the nominal layer re-based at a reference year a cut
  build cannot see; IR2.E5), not this row's.
- Menu: (a) disclose the pass-through and the discrepancy's share (recommended); (b) an IO pass-through from VA prices to expenditure
  deflators — a design row.
