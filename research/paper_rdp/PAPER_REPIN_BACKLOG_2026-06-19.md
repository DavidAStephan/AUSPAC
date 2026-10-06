> **⚠ RETIRED 2026-07-25 — DO NOT WORK.** This backlog targets the markdown working paper
> (`documentation/AUSPAC_WORKING_PAPER.md`) at commit `b207efc` (dims 373/80/553), which is
> itself superseded: `documentation/rdp/` — the native-LaTeX RBA-RDP rewrite (started
> 2026-07-20, `929854f`) — is now the live paper (dims 405/92/657, `main.pdf` rebuilt as
> recently as today). The markdown working paper has not been touched since `35e1409`
> (2026-07-19), i.e. before the RDP rewrite began, and is not being maintained. Every item
> below was mooted by two later events: (1) the RDP rewrite, which replaced the target document
> entirely, and (2) the 2026-07-25 single-source re-pin (`repin_irf.m` regenerating
> `dynare/CURRENT_IRF_PINS.txt` end-to-end — see `research/open project issues.md` §"Current
> status"), which superseded the ad hoc per-section re-pin approach this backlog was written
> against. This is the same stale-authoritative-artefact failure class flagged in
> `research/open project issues.md` §5.7 (a superseded tool/doc that still reads as live). Kept
> for historical record only — if the RDP ever needs a re-pin pass, open a fresh backlog against
> it, don't resurrect this one.

# Working-Paper Re-Pin Backlog (post 2026-06-19 full update)
*Residual secondary numbers the paper-update workflow did NOT re-pin (the GROUND_TRUTH manifest only
re-pinned dims + the aggregate ln_Q/yhat_au/piQ IRFs). None are headline; all are scattered secondary
figures. Correct reference values are already generated — see the SOURCE column. A targeted re-pin pass
(or a focused workflow) clears these.*

Status: the paper TEXT (22 sections), DIMENSIONS (endo 373 / exo 80 / param 553), the wealth/consumption
arc (§4.5), the headline monetary IRF (−0.2718%@Q8), the 3-regime framing, and the embedded monetary
GRAPH are all CURRENT on main (commit `b207efc`). This backlog is the long tail only.

## 1. Per-component IRF text peaks — SOURCE: `dynare/paper_irf_peaks.txt` (REGIME=0 production, regenerated correct)
The regime CSVs carry only ln_Q/yhat_au/piQ, so component peaks were KEPT from the old −0.36% regime.
Correct current values (100bp monetary, REGIME=0):

| Var | OLD paper value | CURRENT (paper_irf_peaks.txt) | Where |
|---|---|---|---|
| ln_N (employment level) | −0.730% @Q40 (Q200 −0.188) | **−0.4241% @Q6** | §4.4.2 |
| ln_IB (business-inv level) | −3.61% @Q15 | **−3.3117% @Q13** | §4.6 |
| dln_ib | — | −0.2785% @Q5 | §4.6 |
| ln_IH (housing-inv level) | −0.82% @Q5 | −0.8098% @Q5 (≈same) | §4.7 |
| dln_ih | −0.29% @Q3 | −0.2889% @Q3 | §4.7 |
| dln_c / ln_C | −0.16% / — | −0.1644% @Q2 / −0.9048% @Q15 | §4.5 / §7 |
| pi_w / pi_c / piQ | various | −5.0094% @Q7 / −1.3569% @Q9 / −2.1010% @Q4 | §7 |
| i_10y | — | −1.5991% @Q16 | §7 |

Also: non-monetary per-component peaks (investment to commodity ΔlnI^B, house-price ≈−0.6%/100bp, §4.3.4
cost-push yhat_au −0.09%/ln_Q +0.09%) — re-pin from a per-component IRF extract (the fixed `gen_paper_irfs.m`
at REGIME=0 now prints these for eps_i; extend its `shocks`/`vars` lists for the others).

## 2. Stale `au_pac.mod` line-number citations (model grew 250→373 endo, refs shifted)
§2.1 additive-narrowing eq `:1512`; Table 2.2 `pi_m_ne :2047`, `def_p_C_star_level :1551`, `pi_c :2075`;
commodity-currency `s_gap :1934`; Table 3.4 intro `:1357`; E-SAT employment-aux `:2669`. Re-grep each
symbol in the current `au_pac.mod` and update (or drop the line numbers — they are fragile by construction).

## 3. Permanent-FX pass-through coefficients — NEED a fresh run
Tables 2.3, 4.13.1, §5.4 (border 0.571/0.805/0.688, VA 0.025, consumer 0.151) are from a Jun-11
`permanent_fx_irf_report.txt`, NOT regenerated this session (the post-b3_x + wealth-arc model may have
moved them). Run a fresh `eps_e_perm` (or `eps_tot_perm`) IRF to Q200 and re-pin, or confirm unchanged.

## 4. Deflator-block + intro deflator-port numbers (out of this update's scope)
§4.9 Tables 4.9.1–4.9.5 + the intro deflator-port figures (−8.59 wrong-signed flow regression, 0.55/0.56
border pass-through, 0.23 consumption-deflator import weight) are from the prior pricing-port session;
re-pin only if the deflator ECMs were re-estimated since.

## 5. Minor ambiguities to adjudicate
- full-MCE n_exp: paper uses **5** (BK-realized explosive roots, the report-authoritative count); the
  `au_pac.mod` header comment says "(n_exp=10)" (declared/aspirational forward-object count). Confirm which to quote.
- Table 3.4 c_hat display convention: model `a_c_i=−0.48 / a_c_pi=+0.48` on (gap/100); prior draft cell showed
  −0.043/+0.043. Reconcile the table's scaling convention across rows.
- Resource-fiscal satellite (+0.20pp revenue, −0.86 debt; chi_CIT=0.011, chi_roy=0.009), WACC-at-SS,
  mortgage/DSR estimates — from prior sessions, not re-pinned; confirm against the live model if cited.

## How to clear this
1. `matlab -batch "cd dynare; gen_paper_irfs"` → current `paper_irf_peaks.txt` (already done; extend `vars`/`shocks` for non-monetary components).
2. Fresh permanent-FX IRF for §3.
3. Grep-and-replace the stale line numbers for §2.
4. A focused re-pin workflow (one agent per affected section, fed `paper_irf_peaks.txt` + the live model) would clear §§1–2 mechanically.
