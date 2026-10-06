<!-- twin mod_sha1: 5c9fa636ec65 (record after L3, battery L141A) | written 2026-09-25 | register §1.-598 -->
# Phase P5 rows MI7b, TD1, R86p — measured before any build; none is built

## MI7b (R90: an error-correction of the WEDGE SHARE at production's theta_E 0.1) — INERT AS RULED
`tools/mi7_remeasure.m` → `evidence/mi7_remeasure.txt` (R0, +1 % one-quarter sector gap). Since IG2 (L119B) market GVA is the
RESIDUAL (`AU_Q_NM = AU_YER − TLS − SD − Q_M − Q_NMK − Q_DW − Q_AG`, `consumption_joint.mod:3171`), so the wedge is taxes-less-subsidies
(the discrepancy is zero) and a sector supply gap is re-allocated inside VA, not into the wedge:
| gap | GDP | who absorbs | wedge share |
|---|---|---|---|
| farm +1 % | +0.0077 % @Q1 (~37 % of the gap's VA) | market VA −0.095 $bn | −0.0004 pp |
| dwellings +1 % | +0.108 → +0.135 % (above production's +0.093) | — (demand responds) | −0.007 pp |
| non-market +1 % | 0 @Q1, +0.009 @Q4 | — | +0.0004 pp |
An error-correction on the wedge share at θ = 0.1 would act on 1e-4..1e-2 pp: the device R90 adopted cannot see a supply gap, and
MI7b as ruled cannot meet its bars (MI7_SCOPE.md was written at L116B, before IG2). The non-market Okun incoherence persists, sign
flipped: u-gap +0.079 pp @Q1 with GDP flat. **For the principal:** re-scope MI7b's target (e.g. market VA against market capacity —
production's ln_Q carries the market DEMAND gap), or close MI7 as disclosed. Not built.

## TD1 (R91: reopen theta_dem) — CLOSED BY MEASUREMENT; theta_dem stays 0 (R60 stands)
`tools/td1_baseline.m` → `evidence/td1_baseline.txt`: under the LIVE DEFAULT `res_carry = 'rebase'` (`twin_baseline.m:272`, N1.6d/R74(a))
the no-shock market demand gap is +0.06 % @Q8, +0.06 @Q80, 0.00 @Q200 and the u-gap +0.55 / +0.04 / −0.00 pp — the forecast baseline
reads slack correctly with no model change. The parking (§1.-428) belongs to the NON-default `'hosts'` carry: demand gap −2.6 %, u-gap
+2.05 pp at Q200. **R95's premise ("'hosts' remains the production default") was read off a stale `FORECASTING_MODE.md`** — corrected
here to the code. FC1 therefore compares 'rebase' (default) with 'hosts'/'none'.

## R86p — the no-shock property-income gap: DISCLOSED WITH ITS MECHANISM (the Lintner payout would not move it)
`tools/r86p_decomp.m` → `evidence/r86p_decomp.txt` (exact): +6.49 % at Q200 = the distributable PROFIT-SHARE term +4.48 (share
0.438 → 0.457, permanent) + real distributable VA per effective worker +2.01. A Lintner payout smooths the path toward a payout of
profits; it cannot remove a Q200 level the profits themselves carry. Bar (< 3 % or disclosed): **disclosed**.
