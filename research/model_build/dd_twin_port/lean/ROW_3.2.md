<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: f0d889d0778b (pre-build) | repo-head: fe0c3b92 | written: 2026-09-11 -->
# ROW 3.2 — AU_PV_I_UIP SOLO: PRODUCTION'S UIP OBJECT REPLACES THE CALIBRATED SHORTCUT
Tag: L63A (the landing battery; `L63R` restores on a revert)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: dd_twin/blocks/financial.mod, dd_twin/blocks/financial.m, dd_twin/parity/monetary_irf.m, dd_twin/parity/pf_monetary_irf.m, dd_twin/parity/hyb_monetary_irf.m, dd_twin/parity/repin_ruled_row.m, dd_twin/parity/repin_ruled_row_control.m
Snapshot: research/model_build/dd_twin_port/lean/snap_3.2/
## Object
**Tier 3's first row, solo** (§1.-324: never a joint stage). Build `apply_3_2.py --apply` (6 + 8 anchors, dry run clean
at `fe0c3b92`): `AU_PV_I_UIP` = production's `pv_i_uip` literal (15 terms, five visible bridges, **every domestic
regressor lagged**); `AU_S_GAP`'s UIP leg `−au_s_uip*AU_I10Y_GAP` → `−au_s_uip*(100*AU_PV_I_UIP)`, `au_s_uip` PORTED
0.0185 (the P64 calibration 0.3400 retired). `AU_I10Y_GAP` untouched (3.1 not built). **Instrument, same row:** the
ruled verb `repin_ruled_row.m` (R25; it reads only a `[repin: <file> <REGIMES>]` token) at the three FX-Q1 readers —
**unarmed, the old branch exactly**; HY's C-H10 re-referenced to its own run's start state (the fixed 4c-H3 snapshot
would VOID the HY exhibit on any legitimate R0/PF re-pin earlier in the battery); a printed HY Q1 FX decomposition.
⚖ **Phase 3's three-revert rule: #1 spent; this row spends #2 if it reverts — and a dry-run clause-3 KILL COUNTS AS A
REVERT** (stated before any run). R25 arms R0/PF only; **HY needs its own ruling (R30), and only on M0's ground.**
**Order:** M0 (HY exhibit at the HEAD model, instrument only) → R30 or STOP → apply → check_stage → C1 → dry run → L63A.
## Predictions
| # | prediction (band); ⇒ what else would produce it |
|---|---|
| M0 | HY at HEAD: `−au_s_uip*AU_I10Y_GAP` carries **100.0 % ± 0.1 %** of `irf.S(1)` (R0's is 100.04 %); price leg ≈ −0.04 %; ToT and US-inflation terms 0; residual < 1e-10 ⇒ R30 is taken on that ground. ⇒ a share < 99 % means HY's pin is NOT the shortcut: no R30, an HY breach is unlicensed, and **the row STOPS before the battery** |
| P1 | compile: original endo **+1** (`AU_PV_I_UIP`); exo 122 and param 738 **unchanged** ⇒ other counts mean an edit declared or retired something unnamed |
| P2 | `AU_PV_I_UIP(Q1) = 0` exactly on `eps_i` (HY print: UIP share 0 %); R0 `irf_s(1)` ∈ **[0, +1e-4]** (price leg alone, +1.76e-05 at HEAD); PF `fx(1)` and HY `irf.S(1)` ∈ **[−1e-3, +1e-3]**; **all three BREACH**; R0/PF re-pinned under R25, HY under R30, each stamped exactly once |
| P3 | `eps_i/RER` from 9.7 % of certified (−0.128) to **−0.45 ± 0.30 @Q4–Q12** (L34A's joint stage, same literal: −0.597 @Q8) ⇒ near −0.13 means the new leg is inert |
| P4 | ⭐ **clause 3: the dry run PASSES — no kill.** `--watch`: `eps_g/exports_pct` (L34A's kill, which I attribute to 1.3's ×100 price leg, NOT built here `[inferred]`), `eps_c/RER`, `eps_g/RER` (R14(ii) at L34A), `eps_pop_bar/RER`, `eps_ustar/RER`, `eps_ustar/exports_pct` (L35B's, attributed to 3.3 by M10 `[inferred]`) ⇒ a kill on any falsifies its attribution |
| P5 | `fx_ok` sign/window TRUE in R0/PF/HY (positive dust allowed at Q1 only, R10-P; peak negative). ⚠ **Named risk:** the `fx_phase` ratios R0/PF (pinned 0, tol 0.02) — a later positive overshoot breaches them and **R25 does not cover it** (clause 1) |
| P6 | clause 2: TOTALGAP **103 ± 6**, INSIDE **22 ± 4**, every INSIDE leaver named here; T6's median quoted (R29) |
| P7 | PILOT ALL PASS; BGP walls pass; every `pf_termpe` host OWN; coverage `pv_i_uip` SUBST → PORT after the battery |
## Controls — each with what would make it fire
- **C1** `repin_ruled_row_control.m`: Q1–Q6 refusals (each must raise its own id AND leave the file byte-identical),
  W1–W3 writes, N (a wrong expectation seen to FAIL). Fires on any refusal that does not refuse.
- **C2** the apply script's own asserts in `financial.m` (C2 law residual < 1e-12, C3 sd band, C4 finite, C7 compiled
  literal + five bridges, C16 one free OLS parameter) — each aborts the pilot.
- **C3 UNARMED INERTNESS:** M0 at HEAD must print `FX_Q1_POS_PIN: HOLDS` for HY and C-H10 PASS — the new branches are
  dead code unarmed. Fires if either moved.
- **C4** M0's decomposition residual < 1e-10 — fires on a term the list does not name.
## Kill clauses
Clause 1 (PILOT/PF/gate walls, `pf_termpe`, `fx_ok` ×3, `fx_phase` ×3, BGP, BK, identities) · clause 2 · clause 3
(`clause3_scan.py` @ `fe0c3b92`, R26 in force) · clause 4 · clause 5 (Check H: fix the construction). **Revert:** file
copy of the two `financial` files from `snap_3.2/`; the instrument (verb, control, call sites, C-H10, M0 print) is
**KEPT through a revert, declared** — inert unarmed, which C3 shows.
## VERDICT — the dry run (`clause3_dryrun.sh`, 139 s; NO battery spent, `L63A` unused); evidence `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_3_2_evidence/`
| # | MET? + evidence |
|---|---|
| M0 | **MET** — HY `−au_s_uip*AU_I10Y_GAP` = −3.457411e-02 = **100.0427 %** of −3.455935e-02; price leg −0.0427 %; residual −3.5e-17 (M0 report :92-97) ⇒ R30 filed |
| P1 | **MET on endo** — 375 endo / 122 exo (`dryrun_pilot.log:6112`) vs 374 / 122 (`dd_twin/L62A.done:35`); param **NOT MEASURED**; PILOT GATE ALL PASS; C1–C3 printed (`:4117`, `:4134`), none aborted |
| P2 | **R0 MET** — `irf_s(1) = +4.170741e-05` ∈ [0, 1e-4], BREACHED unarmed (`dryrun_pilot.log:6400-6401`) — the joint spec's own no-Part-D figure; PF and HY **NOT MEASURED** |
| P3 | **MET — the payload:** `eps_i/RER` −0.128 → **−0.526 @Q7** = 39.8 % of cert −1.320 @Q8 (was 9.7 %) |
| P4 | ⛔ **FALSIFIED — CLAUSE-3 KILL (3)** (`dryrun_clause3.txt:14-19`): `eps_g/exports_pct` argmax AWAY −0.0176 → **+0.0524** (cert −0.0578, INVERTED, ratio 0.612); `eps_g/RER` t1b 1→0 INVERTED −0.00072 → **+0.0537** (cert −0.1276; below the floor before, material after); `eps_pibar_au/exports_pct` t1b 1→0 (−0.0388 vs +0.5423). ⚠ **Attribution, narrowed:** 1.3 is **not necessary** and 3.2 is **sufficient at HEAD** (3.1 absent); L34A's flip was smaller (+0.0287, ratio 0.6645) on an EARLIER model (pre −0.0173, `6d584195df63`) and L35B's larger (+0.0852) — whether 3.1, 1.3 or the rows landed since moved it is **not separated** `[inferred]` |
| P5 | **R0 MET** — `fx_ok` predicate TRUE (positives at Q1 only, `:6393-6394`; peak −0.5255 @Q7 on the path line above); `fx_phase` HOLDS at 7.9e-05 (`:6405`); PF/HY **NOT MEASURED** · **P7 NOT MEASURED** |
| P6 | ⛔ **clause 2 TRIPPED** — TOTALGAP 103 → 105, INSIDE 22 → 20; both leavers named nowhere here (`eps_c/exports_pct` −0.0673 → −0.0729 vs −0.0681; `eps_pop_bar/dwelling_investment_pct` → ATTRIBUTED(housing)); T6 median 0.3229 → **0.3901** (×1.38 → ×1.48, R29) |
**Controls.** C1 ✅ **18/18** on fixtures after the verifier's fix (`C1b_matlab.log`; the first run was 14/14, `M0_C1_matlab.log`) · C2 ✅ · C4 ✅ · C3 ⚠ **narrower than the prereg's "the old branch exactly" (:13) and "inert" (:41) — corrected here, not there:** at HEAD nothing breaches, so M0 never called the verb (its report moved in stamps, the new decomposition block and the reworded C-H10 header); the only unarmed BREACH run is R0 (`:6400-6401`) — the same `fx_ok = false` and BREACHED line **plus one `RULED RE-PIN: NOT ARMED` line**; the PF and HY breach branches **never ran**.
**Clause line:** 1 — R0's pin breached as predicted (unarmed; R25a would re-pin it armed), the rest NOT MEASURED · 2 TRIPPED · 3 **TRIPPED (3)** · 4 clean · 5 not measured. ⚖ **REVERT — Phase 3's revert #2 SPENT** (pre-registered). `financial.mod`/`.m` restored from `snap_3.2/` (== HEAD); the instrument is KEPT, declared. **R25's token lives in an APPENDED amendment row, R25a** — a first draft edited R25's committed row in place against the file's APPEND-ONLY rule; restored, and the verb now refuses a struck/WITHDRAWN ruling or parent (Q7/Q7b). R25/R25a/R30 **UNSPENT**. ⚠ **Residuals, stated (verifier read 2):** a reversal recorded only in the register, with no strike in the rulings file, would leave R25a/R30 able to license (the strike is procedural, the file's own protocol); and the one-shot is keyed on the armed id, so a later amendment R25b could spend R25's licence again — appending one is itself a ruling act.
⛔ **Phase 3 has ONE revert left. NEXT — measure before building:** 3.6's object (the twin's policy rate FALLS on `eps_g`, §1.-324, so `AU_PV_I_UIP`'s lagged `I_GAP` term depreciates) and the frozen `b_g_gap` slot (production loading 0.254; M5/CLOSED pending a ruling about production).
