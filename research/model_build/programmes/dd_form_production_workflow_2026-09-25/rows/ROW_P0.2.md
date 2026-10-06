<!-- twin mod_sha1: 12468d041339 (consumption_joint.mod, battery L135A) | written 2026-09-25 | register §1.-581 -->
# ROW P0.2 — close IG1, CPI1, 8.1 and N1.14 by measurement

No model change. Each closure below cites the artefact it reads, with the artefact's run stamp. All four read the model of record
(`git hash-object consumption_joint.mod` = 12468d041339; MD5 d426aa7b72cd in the probe stamps).

## IG1 (= MI7a) — the sector layer's projection must add up (wedge share flat on the no-shock path)
- **Bar, as the row stated it:** wedge share flat on the no-shock path. The precondition of MI7b (§1.-524).
- **Measured** (`dd_twin/probes/sector_layer_report.txt`, 2026-09-25 09:36, model_md5 d426aa7b72cd) `[stated]`:
  wedge share 6.396 / 6.360 / 6.298 / 6.293 % of GDP at Q1 / Q20 / Q100 / Q200. Drift Q1→Q200 **−0.103 pp** (+0.59 pp when
  the row opened, §1.-524; +0.65 after IG1s). Over **Q100→Q200 it moves −0.005 pp**, so it has settled. S1 adding-up
  3.98e-13 $bn; S2 shares sum to one to 4.4e-16; the discrepancy share moves +0.0000 pp (IG2's SD ≡ 0).
- **Verdict: RULED CLOSED.** What remains is a −0.10 pp level shift in the wedge (taxes less subsidies, since the discrepancy is
  zero) over the first ~100 quarters, not a drift. This is the level R90 took as meeting MI7b's precondition. (The sector shares
  move more — mining −0.69 pp, dwellings −0.52 pp, market +1.23 pp over 200 q — but that is composition, not adding-up.)

## CPI1 — headline CPI neutral to a permanent inflation-target shift
- **Bar:** LR4, headline CPI inflation moves one-for-one with the target (±0.05 pp, R67). Price LEVELS are reported, not walled
  (convention (i), §1.-452).
- **Measured** (`dd_twin/probes/lr_neutrality_report.txt`, L135A, 2026-09-25 09:34) `[stated]`: `LR4/eps_pibar_perm/cpi_infl`
  at Q200: R0 +1.000176, MCE +0.999700, HY +0.999775 (required +1, tol 0.05), **PASS in all three**; settled (Q160 values
  +1.000449 / +1.000616 / +1.000608).
- **What is still owed on headline CPI:** nothing walled. The headline-CPI *level* relative to the VA deflator
  (`cpi_rel_va`, REPORT) sits at −0.136 / −0.166 / −0.137 % at Q200 (Q100: −0.159 / −0.190 / −0.161) after a +50 % shift in
  the price level. That is 0.3 % of the move, and it is still closing slowly. PC0′ (L128C) cut it from −4.94 %. Disclosed
  here as the only headline residual; it is a relative price level, which the charter reports and does not wall.
- **Verdict: RULED CLOSED BY MEASUREMENT.** CPI1 and CPI1b were killed (§1.-558). The object was delivered by the IG7a/PC0′
  route, as the row's own re-routing note anticipated.

## 8.1 — NFA stock + FEER leg `alpha_s_nfa`, re-landed under the v2/v3 clause set
- **Superseded by N2.1, landed on L106A** (§1.-472/-473; `dd_twin/L106A.done` present) `[stated]`. The live model carries the
  FEER leg in production's form on the exchange-rate gap
  (`consumption_joint.mod:2355`: `… − au_s_nfa*100*AU_NFA_GDP(−1) + au_s_nfa*100*AU_NFA_BAR(−1) …`, `au_s_nfa = 0.0001899`).
  The stock-flow closure is production's `tb_gap − inc_out_gap` accumulation with the `theta_nfa` stock error-correction.
  `kappa_nfa = 0` is untouched (CLAUDE.md closed item).
- **Verdict: RULED — SUPERSEDED BY N2.1 (L106A).** 8.1's last attempt (L70A) was reverted. Its anchors are stale against the
  landed financial block, and the object it aimed at is live. The remaining NFA question, the `LR3/eps_i` NFA/GDP rows in
  HY/MCE, is row N2.2m's.

## N1.14 — ECB-MC's real-wage term in the R0/HY employment target
- **R92** (§1.-579): closed by measurement, not chosen. **Verified today** `[stated]`: `dd_twin/model/build_joint.m:27`
  `nleg = getenv('DD_TWIN_NLEG'); if isempty(nleg), nleg = 'ygap_rw'; end`. The compiled model carries the leg:
  `consumption_joint.mod:2129` `au_n_rw = -au_ces_sigma*(1-au_n_hat_rho)` with `au_ces_sigma = 0.5366` (`:1860`).
- **Verdict: RULED CLOSED.** The CES leg (−0.54) has been the model of record since N1.15/R79. The Okun over-response is L1's.
