<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: f0d889d0778b (untouched) | repo-head: 3b98d56a | written: 2026-09-11 -->
# ROW M12 — PRODUCTION'S OWN s_gap ON eps_g, LEG BY LEG: IS ITS APPRECIATION THE UIP TERM OR THE LONG-RATE LEG?
Tag: M12P (measurement; READ-ONLY on production — no model file, no pin, no battery)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: research/model_build/dd_twin_port/ecb_ladder_2026-09-02/m12_prod_sgap_probe.m
Snapshot: research/model_build/dd_twin_port/lean/snap_M12/
## Object
M11 (§1.-387) put 87 % of 3.2's wrong-sign `eps_g/RER` at Q17 on the UIP literal's `AU_U_GAP` term (the twin's REALISED
gap) and inferred that production avoids it by reading the insulated `b_u_gap(-1)` (`au_pac.mod:2864`) — but named what it
could not exclude: production's `s_gap` (`:2878`) also carries `alpha_s_rlong` and `alpha_s_nfa`, which the twin lacks.
**This row measures production's own split**, on the certified object: `m12_prod_sgap_probe.m` compiles `au_pac.mod` at
REGIME=0 exactly as `make_shock_csvs.m` does (the certified csv's generator), rebuilds `eps_g` by the same state-space
recursion and normalisation, splits `s_gap` into its accumulated legs (UIP · PRICE · TOT · RLONG · NFA, each through
ρ_s), and splits the UIP leg by belief term — the `pv_i_uip` literal PARSED from `:2864`. Nothing under `dynare/` is edited.
⚠ **Cross-model scope:** this is production-internal. It re-opens nothing of §1.-368 (the FX-Q1 cross-model comparison).
## Predictions
| # | prediction (band); ⇒ what else would produce it |
|---|---|
| P1 | ⭐ **M11's inference, tested:** production's `b_u_gap` on `eps_g` does **NOT** overshoot — **no positive quarter in Q1–Q40** — while its realised `u_gap` does (+0.273 @Q17, the csv) ⇒ an overshooting `b_u_gap` REFUTES the realised-for-belief reading of M11 |
| P2 | production's **UIP leg at Q17 is on the APPRECIATING side (≤ 0)** in RER units ⇒ a depreciating UIP leg means production's UIP term does what the twin's does, and a different leg carries the certified appreciation |
| P3 | the **largest appreciating leg at Q17 is RLONG** (3.3's object), ≥ 50 % of the `s_gap` part ⇒ if UIP carries it, the insulated-belief port is the whole fix for this leg; if NFA/PRICE, neither 3.2 nor 3.3 is |
| P4 | `s_bar` = 0 on `eps_g` (its law reads `pcom_bar` only) |
## Controls — each with what would make it fire
- **C0** the probe's RER path reproduces the certified csv `eps_g.csv` (regime 0) over Q1–Q120 to < 1e-5 — fires if the
  probe's shock, normalisation or model vintage is not the certificate's.
- **C1** the parsed literal (expect 16 terms, no unparsed residue) reproduces `pv_i_uip` < 1e-10 — fires on a missed term.
- **C2** the accumulated legs sum to `s_gap` < 1e-10 — fires on an `s_gap` leg the probe does not list (e.g. a COMFX wedge).
## Kill clauses
None as kills: no twin or production file is edited; `git status -- dynare/` must be clean after the run (only gitignored
build directories are rewritten). Clause 4 in full.
## VERDICT — measurement (`M12P`); evidence `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_M12_evidence/m12_prod_sgap_probe_report.txt`
| # | MET? + evidence |
|---|---|
| P1 | ⛔ **FALSIFIED AS WRITTEN** — `b_u_gap` has positive quarters **Q22–Q40** (+0.0016 @Q24). What the band was for holds at the certified quarter: **Q17 `b_u_gap` −0.0066 against the realised `u_gap` +0.2728** — opposite sign, 41× smaller; the belief gap does not carry the realised overshoot |
| P2 | **MET** — the UIP leg at Q17 is **−0.0389** (appreciating, 30.5 % of the s_gap part); by belief term `b_i_gap(-1)` −0.0258, `b_u_gap(-1)` −0.0092, `b_g_gap(-1)` −0.0020, `b_yhat_nm(-1)` −0.0018 |
| P3 | **HALF** — RLONG is the largest leg at Q17 (**−0.0614**) but **48.2 %**, short of the ≥ 50 % band; UIP 30.5 %, PRICE 15.3 %, NFA 6.0 %, TOT 0 |
| P4 | **MET** — `s_bar` max\|·\| = 0 |
**Controls.** C0 ✅ RER vs the certified csv, Q1–Q120, 4.97e-07 · C1 ✅ 16 terms, 8.7e-19, no residue · C2 ✅ 7.2e-18 ·
`dynare/` tracked changes **0**. ⚠ Trial 1 aborted BEFORE any measurement (Dynare not on the path under `-sd dynare`;
`trial1_abort_nopath.log`); the one `addpath` `standard_shocks_run.m` itself carries was added. ⚖ **KEEP (measurement).**
**Settles.** (1) ⭐⭐ **Production's certified appreciation at Q17 is RLONG 48 % + UIP 31 % + PRICE 15 % + NFA 6 %** — 3.3's
leg is the largest, and the twin carries neither RLONG nor NFA. (2) ⭐⭐⭐ **A CORRECTION TO M11 (§1.-387):** its "H2 = 1.1 %" counted only the DIRECT `b_g_gap` term (−0.0020
here, reproduced). `eps_g`'s only DIRECT belief-VAR entry is `b_g_gap` (`au_pac.mod:2078`) `[stated]`, and the belief terms
it feeds (`b_i_gap`, `b_u_gap`, `b_yhat_nm`: −0.0368 of the −0.0389 UIP leg) propagate it — ⛔ **but not only it:**
`b_pi_au_gap` (`:2103`) reads realised `piQ`, `pi_m` and `pibar_au` (α_pc −0.0002, β_pc_m 0.0193; `pibar_au` reads realised
`pi_au`), which `eps_g` moves, and feeds `b_i_gap` and `b_yhat_nm`. **The split is UNMEASURED.** ⇒ what a belief-state 3.2
with `AU_G_GAP` frozen would deliver on `eps_g` is **not known**: the `b_g_gap` path would be gone, the realised-price
feed would remain `[inferred]`. (3) M11's substitution reading gains
a measurement: production's UIP leg APPRECIATES at Q17 (−0.039) where the twin's depreciates (+0.054). **NEXT:** scope the
insulated belief states as simulated twin states (read by nothing first — no leg can move), with the `b_g_gap` freeze
named as a ruling that bears on what they deliver on `eps_g` (beside the realised-price feed); 3.3's RLONG is the larger missing leg.
