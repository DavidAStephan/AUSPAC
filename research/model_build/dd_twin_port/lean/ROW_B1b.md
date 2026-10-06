<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: edb52c32cefd (unchanged by this row) | repo-head: fc61a1f6 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-11 -->
# ROW B1b — THE CERTIFIED SHOCKS FIRE THE BELIEF RESIDUALS (a scoring-instrument row; still a null)
Tag: L65A
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: dd_twin/belief_partner.m, dd_twin/parity/shock_defs.m, dd_twin/parity/monetary_irf.m, dd_twin/parity/hyb_monetary_irf.m, dd_twin/parity/cutover_package.m, dd_twin/model/pf_exhibit_setup.m, dd_twin/parity/pf_monetary_irf.m, dd_twin/parity/pf_e2_e3.m, dd_twin/probes/pf_phase2_probe.m, dd_twin/probes/rb3a_probe.m, dd_twin/probes/b1b_partner_probe.m, dd_twin/probes/run_b1b_partner_probe.m, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_B1b.py
Snapshot: research/model_build/dd_twin_port/lean/snap_B1b/
## Object
Production writes ONE innovation into a live law AND a belief law (`eps_i`: `i_gap` `au_pac.mod:2291` + `b_i_gap` `:2097`;
`eps_s`: `s_gap` `:2882` + `b_s_gap` `:2081`), so its certified shocks update beliefs. The twin cannot share a varexo
(calibrateresiduals), so `dd_twin/belief_partner.m` holds the ONE table — `res_AU_I_GAP → res_bs_i_gap`, `res_AU_S_GAP →
res_bs_s_gap`, 1:1 — and `apply_B1b.py` (16 anchors asserted) makes every battery IMPULSE site fire the partner: the
`eps_s`/`eps_i` arms of `shock_defs.m` (equivalence, shock battery, phase attribution); R0 `monetary_irf` (+ an
in-exhibit outcome assert); PF via `pf_exhibit_setup` (`S.ibs`) into `pf_map_twin`'s impulse columns, `pf_monetary_irf`'s
backward reference and `pf_e2_e3`'s four impulses; HY; `cutover_package`; `pf_phase2_probe`; `rb3a_probe`.
**Deliberately NOT partnered:** `pf_e2_e3`'s TR/E2 anchor-path residuals (production's `eps_ibar` path never enters the
belief VAR — they stay on `S.ishk`, the live column alone); `eps_g` (`b_g_gap` frozen, M5/CLOSED); `eps_q`/`eps_q_us`/
`eps_pi`/`eps_q_dw`/`eps_q_m` (production belief innovations with NO arm in `shock_defs.m` — the prompt's candidate map
named five of them, but nothing in the scored set fires them); 35 diagnostic probes outside `run_step.sh` that index
`res_AU_I_GAP` themselves (not battery legs; each still fires the live residual alone — disclosed).
**The history question, MEASURED by reading production:** the certified IRFs are state-space recursions from **zero**
(`make_shock_csvs.m:94-96`: `Y = zeros(...)` — every `b_*` at its SS 0); the forecast harness replays history from zero
through an 11-observable inversion (`run_forecast.m:57-63`). The twin's scored objects are IRF DIFFERENCES, so a belief
history enters only through the baseline's nonlinearity ⇒ zeros are the certificate's own construction; **B2's dry run
measures** the leg sensitivity to a non-zero (law-run) history before its battery.
## Predictions
| # | prediction (band); ⇒ what else would produce it |
|---|---|
| P1 | no model file edited: 386 / 134 / 738, `mod_sha1 edb52c32cefd` UNCHANGED ⇒ any move = an edit outside scope |
| P2 | ⭐ **THE NULL AGAIN:** both scored CSVs byte-identical to HEAD (floor as B1: \|Δ\| ≤ 2.0e-05·max(1,\|x\|), beyond ⇒ STOP) — nothing reads `AU_BS_*` and every normalisation base reads a live state |
| P3 | reports move only in TEXT: the R0 report's new `C-B1b R0` line (dAU_BS_I_GAP(Q1) = +0.25); the instrument lines `res_AU_S_GAP + res_bs_s_gap` / `res_AU_I_GAP + res_bs_i_gap` in the shock-battery / equivalence reports |
| P4 | clauses 1–3 exactly as `L64A` (PF's standing "RE-PIN candidate" included); guards as `L64A`'s sweep |
## Controls — each with what would make it fire
- **C1** `ROW_B1b_evidence/b1b_table.py`: both pairs loaded at coefficient 1 in production (evaluated) AND in the joint
  model; classes paired per the CORE table (PASS pre-run). Fires on a loading ≠ 1 or a class seam.
- **C2** `b1b_partner_probe.m` via `clause3_dryrun.sh --probe`: every `shock_defs('equivalence')` arm at scale 1e-3 —
  **F1** dAU_BS_X(Q1) = the scale for each named partner and EXACTLY 0 elsewhere; **F2** the arm without its partner gives
  the same path (rel 1e-12) for every non-`AU_BS_*` state and the same `shock_base_of` base; **N** F1's test on the
  stripped arm must FAIL (2 of 2).
- **C3** the R0 exhibit's own assert (fires unless dAU_BS_I_GAP(Q1) equals the shock); HY/PF assert both columns exist.
- **C4 NULL:** `ROW_B1_evidence/b1_null.py` vs HEAD.
## Kill clauses
Clause 1 · 2 · 3 · 4 · 5. Row-specific STOP: C4 beyond the floor. Revert: file copy from `snap_B1b/` + rm of the 3 new dd_twin files.
## VERDICT — batteries `L65A` (first) and `L65B` (**of record**, after the verifier's fix below); evidence `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_B1b_evidence/`
| # | MET? + evidence |
|---|---|
| P1 | **MET** — `endo 386 (aux 66) \| exo 134 \| param 738 \| mod_sha1 edb52c32cefd`, unchanged |
| P2 | **MET, exactly** — `b1b_null_output.txt`: 3264 fields, worst \|d\| 0.000e+00; `diff_legs.py` IDENTICAL (dry run 181 s agreed) |
| P3 | **MET** — non-stamp report changes are exactly the instrument lines and R0's `C-B1b R0 … dAU_BS_I_GAP(Q1) = +2.500000e-01`; pf/hyb/e2e3/cutover/rb3a/pf_phase2/pf_gates/phase-attribution: 0 non-stamp lines |
| P4 | **MET** — clause 3 PASS; TOTALGAP 103, INSIDE 22, Z 41; walls as `L64A`; sweep as `L64A` bar a Check T trip (below) |
**Controls.** C1 ✅ `b1b_table_output.txt`. C2 ✅ `dryrun/b1b_partner_probe_report.txt`: 11 arms F1/F2 pass (F2 worst 0.0), N 2/2.
C3 ✅ R0 assert + line; HY/PF shown by asserts and code only — ⚠ no PF/HY belief-state path is printed. C4 ✅ (P2).
⛔ **Check T caught a FALSE comment of mine** (`monetary_irf.m:176`: it reads `AU_BS_U_GAP` contemporaneously) — rewritten; T PASS.
⛔ **Verifier STOP, fixed:** (1) the Object's "35 probes … each still fires the live residual alone" was FALSE — probes taking
arms from `shock_defs` or a map from `pf_exhibit_setup` DO fire the partner. Restated: of 37 probes naming `res_AU_I_GAP`, 23
index it themselves and fire live-only; 14 also use `shock_defs`/`pf_exhibit_setup` and are partnered on those paths, at least
one mixed (`pf_hosts_loo_probe.m:199` rebuilds a live-only map beside a partnered `S.a`); none is a battery leg, none audited.
(2) `pf_exhibit_setup` handed `pf_map_twin` a ROW, which would fail `pf_class_shocks_probe.m`'s C0 (`isequaln` vs a column
clone) on shape alone → now a COLUMN; `cutover_package.m` now tests the LIVE residual exists (`isempty(ix)` could not).
Both are post-`L65A` code edits ⇒ **`L65B` re-ran the whole battery on the committed tree**; C0 re-run: see `pf_class_C0.txt`.
**Clause line:** 1 PASS · 2 PASS · 3 PASS · 4 clean · 5 Check H PASS. ⚖ **LAND.** Two arms now carry production's shared shock.
