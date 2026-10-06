<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-22 -->
# Does the dd-form twin carry production's multi-industry detail? (register §1.-521)
<!-- ⚠ the stamp above is PRODUCTION's. The twin side is read against consumption_joint.mod at the md5 recorded in §1.-521. -->

**Short answer: the sectors, the weights and almost all the objects are there. Three things are not, and one of them is a
design difference that nobody had written down.**

## 1. The sector set is identical, and so are the weights `[stated]`
Both models carry exactly five sectors — mining, market (non-mining), non-market, dwellings, agriculture — and neither carries
ag capital, an ag deflator, dwelling employment or a dwelling wage (`grep` for `ln_K_ag`, `p_Qag_level`, `ln_N_dw`, `pi_w_dw` in
`dynare/au_pac.mod` returns nothing). Production's `w_qn_m/nm/nmk/dw/ag = 0.1180 / 0.5830 / 0.1849 / 0.0928 / 0.0213`
(au_pac.mod:1524-1527, :1607) are the twin's `au_w_qn_*` to the digit; the dwelling share is computed from levels
(`AU_VN_DW/AU_GVAN`) rather than held as a weight. The four employment shares match too (`0.98 − 0.31 − 0.026 = 0.644` against
`au_nmkt_share = 0.6439999999999999`).

## 2. Where the industry detail stands, by family
Of 377 production equations, 160 are PORT, 76 PARTIAL, 57 SUBST, 42 DDFORM, 11(+1) MINT and 30 ABSENT; **UNADJUDICATED is 0** and
every ABSENT row carries a final ground (Check C's NC5 asserts it). Across the ~129 sector-indexed equations:

| family | twin status |
|---|---|
| sector output levels | five levels + the wedge, exact and adding up to 3.4e-13 (M1) |
| sector nominal VA and shares | all five, exact levels (M2) |
| sector employment | three leaves + market as the residual, live in the u-gap (M3/M4) |
| **sector capital** | **four stocks plus the aggregate** — mining, non-mining, public, dwellings |
| sector investment | mining's full chain and a non-mining PAC host |
| sector deflators | mining, non-market, dwellings PORT; the VA composite substituted by the CPI |
| sector wages | both (mining, non-market) PORT |
| construction / goods / services | **7 of 10** — all three tilts, all three reporting gaps, the adding-up trap |
| sector potential | all five present; three of five are substituted objects |
| input-output intensities | the market and non-market demand accumulators carry every intensity at production's values |

## 3. The three real gaps

**G1 — the energy absorption index is exogenous in the twin, and the pin note said "same construction".** `AU_IAD_E_L` is a
`varexo` (consumption_joint.mod:1907) held at launch on the projection, so `AU_IAD_E` is **inert in every IRF**, where
production's `iad_e` (au_pac.mod:2996) is a live I-O-weighted function of seven endogenous demand growths. Bounded:
`au_w_m_e = 0.05`, so it is 5 % of the import-content add-back in market VA demand. Not blocked by the energy-import DATA row —
the equation reads no import volume. The note is corrected; the build is one equation mirroring `AU_IAD_L`. **Row MI6.**

**G2 — the aggregation direction is reversed, and three sector→GDP edges are severed.** Production builds GDP **bottom-up**:
`ln_Q = Σ w_qn_i·ln_Q_i + yhat_nm_dem + iv_gap` (au_pac.mod:2552). The twin's `AU_YER` is the **expenditure** identity and sector
value added is derived from it, with `AU_Q_WEDGE` closing. Verified on the reader graph: `AU_YHAT_NMK_DEM`'s only reader is
`AU_Q_NMK_L` — it never reaches GDP; `AU_YHAT_AG_GAP` reaches GDP only through farm exports and inventories;
`AU_YHAT_DW_GAP` only through the dwelling-services leg of consumption. In production each is a direct VA contribution at its
weight. **So a non-market, farm or dwelling supply shock moves aggregate output in production and does not here.** The twin's
direction has a real advantage — adding-up is exact and the statistical discrepancy is identically zero — and the SUBST verdict
on `ln_Q` was always right; what was missing is that its *consequence* was written nowhere. Now in the pin. **Row MI7:** whether
to give the non-market and dwelling gaps explicit delivery channels, as agriculture already has. A design decision, not a bug.

**G3 — the mining labour-supply leg.** `AU_QNM_CYC` carries production's fourteen time-to-build weights exactly and omits the
`(1 − kappa_qk_m) = 0.49` labour-supply leg of `dln_y_star_m` (au_pac.mod:2415-2419). Its inputs are themselves substituted, so
this is a chain of substitutions rather than a clean port, but it is the largest named omission inside a PARTIAL row and mining
capacity is read by five live twin objects. **Row MI8.**

## 4. What is absent on a final ground and should not be re-chased
The three divisional VA **levels** (`ln_q_cst/gds/svc_rep`), the non-farm and Divisia reporting levels, `dln_y_star_dw`,
`pcost_nm_rel` — all OUT-OF-CHARTER (reporting-only in production, no dd-form consumer, ruling R78). The four energy-import
**volume** equations — DATA-BLOCKED, no such series in the repo. `ln_QN_recon`, `sd_gap`, `sup_rec_E`, `ln_Q_nonfarm`,
`ln_N_nonfarm` — DESIGN (each would be a second, disagreeing copy of something the twin already carries exactly).

## 5. Also found: four stale pin notes, three corrected
`iad_e` (G1), `ln_Q` (G2) and `pQ_level` (its note said the twin has no sector price levels and no composite — false since M2:
`AU_PGVA` and `AU_PGDP` exist) are corrected in `coverage_map_pin.txt`. The fourth was a comment in `model.inc` and is §1.-520.
⚠ **`AU_PGVA` and `AU_PGDP` appear nowhere in the coverage pin.** A `pQ_level` SUBST → DDFORM upgrade is now arguable and
**nobody has adjudicated it** — that is an open question, not a claim.
