<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: f0d889d0778b (HEAD; 3.2 applied only inside the harness) | repo-head: b648ad50 | written: 2026-09-11 -->
# ROW M11 — WHICH TERM OF THE PORTED UIP OBJECT TURNS eps_g's EXCHANGE RATE?
Tag: M11P (measurement + instrument; no battery, no `.done`, no landing)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: dd_twin/probes/clause3_dryrun.sh, dd_twin/probes/clause3_dryrun_selftest.sh, dd_twin/probes/w32g_uip_probe.m, dd_twin/probes/run_w32g_uip_probe.m, dd_twin/probes/w32g_parse_literal.m
Snapshot: research/model_build/dd_twin_port/lean/snap_M11/
## Object
Row 3.2 (§1.-386) killed on `eps_g/real_exchange_rate_pct`: `twin_at_cert_peak` −0.00072 → **+0.0537** against cert
−0.1276, and on `eps_g/exports_pct`. **Phase 3 has one revert left**, so the cause is measured before any further
Phase-3 build. Two candidates were named: **(H1) 3.6's object** — the twin's policy rate FALLS on `eps_g` (§1.-324), so
the literal's `0.432*AU_I_GAP(-1)` term, through `−au_s_uip*100`, DEPRECIATES; **(H2)** production's `b_g_gap` term,
frozen in the twin — ⚠ already sized by arithmetic on production's compiled parameters (ρ_s 0.775, α_s_uip 0.0185,
loading 0.2537, ρ_g 0.7399, the certified `eps_g` impulse 0.016843): **1.1 %** of the Q17 gap. H2 is not the cause.
**Instrument:** `clause3_dryrun.sh --probe FILE` runs a MATLAB run-file after the pilot on the stage-applied model and
before the restore, passing `C3DRY_OUT` so the report survives it; a failed or aborted probe ⇒ exit 3, NO VERDICT.
**Measurement:** `apply_3_2.py --apply` → `clause3_dryrun.sh --probe dd_twin/probes/run_w32g_uip_probe.m` → the two
`financial` files restored from `snap_3.2/` by file copy. ⚠ **NOT A BUILD:** 3.2 is already REVERTED (§1.-386); nothing
lands, no battery runs, and **Phase 3's revert count does not move** — this row cannot land the stage it measures.
## Predictions
| # | prediction (band); ⇒ what else would produce it |
|---|---|
| Q1 | ⭐ **H1:** at the certified quarter the largest WRONG-SIGN (positive) accumulated term is `UIP 0.432*AU_I_GAP(-1)`, **≥ +0.05** — `AU_I_GAP` below baseline at Q16 ⇒ a demand term (`AU_YHAT_NM`, `AU_U_GAP`) carrying it instead means the flip is the realised-state substitution, not 3.6's object |
| Q2 | at the twin's early APPRECIATION lobe the `AU_YHAT_NM` and `AU_U_GAP` terms dominate (both negative contributions) ⇒ else the literal's demand loadings are not what moves the FX on `eps_g` |
| Q3 | `dAU_S_BAR` = 0 exactly on `eps_g` (3.3's object, not built) |
| Q4 | the harness REPRODUCES 3.2's dry run: CLAUSE 3 KILL (3), `eps_g/RER` twin at the certified quarter **+0.0537225 ± 1e-7** |
## Controls — each with what would make it fire
- **C1** the literal PARSED from `financial.mod` reproduces the compiled `AU_PV_I_UIP` path, max|·| < 1e-10 — fires on a
  term the parser missed or mis-scaled.  **C2** the accumulated term paths sum to `dS`, < 1e-10 — fires on a term of
  `AU_S_GAP` the probe does not list.  **C3** the probe's `eps_g/RER` at the certified quarter equals the battery's
  (Q4) to 1e-6 — fires if the probe's shock or scaling is not the battery's.
- **C4 THE HOOK, SEEN TO FIRE:** `clause3_dryrun_selftest.sh` S22 (a probe runs → PASS), **S23 (exit 1 → NO VERDICT)**,
  **S24 (ABORTED → NO VERDICT)**, **S25 (a missing file → refused)**, and S1–S21 unchanged.
## Kill clauses
None as kills: no model file is committed; the stage is applied only inside the harness and restored. Clause 4 in full.
## VERDICT — measurement (`M11P`); evidence `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_M11_evidence/` — each number names its source
| # | MET? + evidence |
|---|---|
| Q1 | ⛔ **FALSIFIED AS PRE-REGISTERED — the DIRECT term at the certified quarter:** at Q17 `AU_I_GAP(-1)`'s term is **−0.0075** (−13.9 % of dS); the wrong sign is carried by the `AU_U_GAP` term **+0.0467 (86.9 % of dS = +0.0537)** plus `AU_YHAT_NM` +0.0137 (probe report). ⚠ **Scope:** an accounting split CONDITIONAL on endogenous drivers — it cannot exclude 3.6's rate path acting THROUGH `AU_U_GAP` (the rate rose first, +0.0125 @Q8); at the twin's RER argmax (Q21) `AU_I_GAP` carries 29.1 % |
| Q2 | **NOT MEASURED** — the split was printed at Q17 and Q21 only |
| Q3 | **MET** — `dAU_S_BAR` max\|·\| = 0 (probe report) |
| Q4 | **MET** — KILL (3) reproduced, `eps_g/RER` at the cert quarter **+0.0537225037** (harness stdout) |
**Controls.** C1 ✅ 1.1e-16 (15 terms) · C2 ✅ 1.2e-15 · C3 ✅ probe +0.053723 vs battery +0.0537225 (6-dp print — at the 1e-6 tolerance's edge, not inside it) · C4 ✅ self-test
**25/25** (S25 first failed on the self-test's own `grep` reading a `--`-led pattern as an option; `-e` added). ⛔ **Two trials
aborted first, and each harness printed `PROBE-FAILED -- NO VERDICT`** (`trial1/2_harness_stdout.txt`): (1) the inline parse —
split into `w32g_parse_literal.m` and tested alone; (2) a fixed pass-1 scale 1.0 (production's government ECM, P66) — the
battery's step-down, verbatim. ⚠ The hook checks the probe RAN, not that its own controls passed — read its report. **Clause
line:** nothing landed; `financial.mod`/`.m` == HEAD after every trial; clause 4 clean. ⚖ **KEEP (instrument + measurement; nothing lands).**
**Settles.** (1) Production's certified `u_gap` overshoots **+0.2728 @Q17** (positive Q13–Q26, csv) while its RER is −0.1276.
Production's `pv_i_uip` reads **`b_u_gap(-1)`** (`au_pac.mod:2864`); the twin's literal reads the realised `AU_U_GAP`
(`consumption_joint.mod:2682`), because the joint model does not include `belief_core_eqns.inc`. ⇒ `[inferred]` the `eps_g/RER`
flip at Q17 is **consistent with** the realised-for-belief substitution — ⛔ **NOT SHOWN:** production's UIP-term path on `eps_g`
is unmeasured, and production's `s_gap` carries `alpha_s_rlong` / `alpha_s_nfa` legs (`au_pac.mod:2878`) the twin lacks, which
could carry its appreciation even if its UIP term depreciated. The twin's `u_gap` is PHASE-SHIFTED against the certificate
(Q4 −0.099 vs −0.317; Q12 +0.085 vs −0.005; Q24 −0.028 vs +0.093) — not compared further. (2) H2 = 1.1 % (arithmetic).
(3) **Undecomposed:** `eps_g/exports_pct` (argmax AWAY) and `eps_pibar_au/exports_pct`. Re-building the same literal reproduces
all three kills (Q4) ⇒ it would spend Phase 3's last revert on a known kill. **NEXT:** production's own `s_gap` split on `eps_g`
(UIP vs rlong/nfa/price) before choosing a design; an insulated-belief port is a candidate for `eps_g/RER` only.
