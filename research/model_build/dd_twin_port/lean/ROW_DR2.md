<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 3f741049191c (UNCHANGED — no model edit) | repo-head: a9bab148 | written: 2026-09-12 -->
# ROW DR2 — THE DELEGATED RULINGS AFTER §1.-394 (R32–R35), AND THE SCANNER'S PRINT FIX
Tag: DR2P (instrument + documentary; no MATLAB, no battery, no `.done`)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: dd_twin/aux/clause3_scan.py
Snapshot: research/model_build/dd_twin_port/lean/snap_DR2/
## Object
§1.-394 / `EXIT_BELIEF_STATES_2026-09-12.md` §4 filed five items for the principal. On 2026-09-12 the principal answered
**"implement your rulings then keep implementing"**, delegating the calls. Each ruling is taken in §5(4)'s shape.
None re-opens a CLAUDE.md closed item (`kappa_nfa = 0` included), §1.-368, or the `AU_G_GAP` freeze.
- **R32 — the FX chain after revert #3.** Options: (a) close the UIP-literal port negative now, shortcut kept (§1.-344's second
  route); (b) R8 entry for the two legs — REFUSED, measured (§1.-344, 0 of 2); (c) the NFA-first sequence. **Taken (c), (a) pre-stated
  as its failure outcome.** Phase 3 UN-PARKED for exactly two builds, in order: **3.7** (production's `tb_gap`, `inc_out_gap`, `nfa_gdp`
  and `−(1−rho_s)·alpha_s_nfa·(nfa_gdp(-1)−nfa_bar(-1))` in `AU_S_GAP`, `au_pac.mod:2878,2934-2938`; import leg on the twin's single
  aggregate import gap `AU_M_O − log(AU_M)`, `w_m_ne + w_m_e = 1`), then **3.2c** (3.2b's literal on the landed 3.7, under
  R25/R25a/R30 — same object, §1.-382). **One attempt each:** a 3.7 revert re-parks Phase 3; a 3.2c kill on either permanent-supply
  RER leg CLOSES the UIP-literal port NEGATIVE (shortcut stays, disclosed); a 3.2c revert for any other reason re-parks Phase 3.
  Ground: §1.-394 (the shortcut is the only right-signed term on both legs); M4 §1.-328 (NFA carries 77–82 % of production's
  certified value there); the twin already has `nfa_bar` (`financial.mod:644`), read by nothing. Falsifier: 3.7's pre-registration
  measurement puts the twin's NFA leg wrong-signed or < 5 % of certified on both legs — then 3.2c is not built. Reversal: a register entry.
- **R33 — HY `fx_phase` (§1.-393).** Options: (a) the NO-GROW ratchet holds (0.243354 stays; C-H2(fx_phase) prints false, disclosed);
  (b) a one-shot ruled UPWARD re-pin; (c) redefine C-H2. **Taken (a)** — `repin_hy_row.m` R3: "a pin that could be nudged up a little
  on each run is not a ratchet, it is a slow leak"; +0.0011 is inside tol 0.02 (`fx_phase_ok` TRUE); `ch2` (`hyb_monetary_irf.m:708`) is
  read by no `void`/`kill`/`allpass` line (C-H9, `:737`, never did). (b) widens a ratchet, (c) weakens a check. Falsifier: none sought —
  (a) is the ratchet's own rule. Reversal: a register entry authorising (b). The HY `fx_q1` TIGHTENING is not ruled: it is the
  routine path (`DD_TWIN_REPIN="fx_q1_pos_pin.txt"`), armed on the next landing battery.
- **R34 — R31 (zero belief histories) ADOPTED** as principal-delegated, with its falsifier and reversal unchanged.
- **R35 — the `fx_phase` ratchet under 3.7's FEER-leg port, pre-registered before any 3.7 BUILD** (a scratch open-loop computation on
  the `eps_i` arm of `b37_openloop_paths.csv` put the Q1–Q60 ratio at 0.0000 with and without the leg — disclosed, not a license).
  The pin's header: the twin's ratio differs from production's (0.93/0.77/0.37) because "the twin's FEER leg is unported"
  (`fx_phase_pin.txt:43`). Production's gate (`check_bk_var.m:191-194`): "ADJUDICATE AND RE-PIN -- do not widen the tolerance. Above 1.0 the published monetary FX peak becomes a DEPRECIATION even though the appreciation phase is intact. The FEER leg owns most of the hump; see register M7 before attributing this to whatever you just changed".
  Options: (a) the ratchet binds 3.7 as is (a breach is a clause-1 revert); (b) one ruled re-pin per breached regime; (c) re-pose it.
  **Taken (b), licensed ONLY if 3.7's dry-run probe prints BOTH legs of the ground before any battery:** (i) the path with the NFA
  leg's accumulated contribution removed has a ratio ≤ the PINNED value (no growth at all; the port owns the whole rise — HY's
  +0.0011 B2a drift therefore fails (i) and stays under R33); (ii) the new ratio is < 1.0. Token (amendment R35a) and the ruled verb in
  the three readers are added in row 3.7 only then. Falsifier: (i) or (ii) fails -> (a). Reversal: 3.7's revert restores the pins.
- **No ruling needed:** `AU_PV_U` stays on live states until 3.2c lands. Its re-point is then row B2b.
- **The scanner fix** (EXIT §4.5): the three `twin_at_cert_peak` print sites (`[:12]` kill row, `[:11]` watch row and
  knife-edge text) now go through `_peak()` = `'%.6g' % float(s)`. Scoring never read those strings.
## Predictions
| # | prediction; ⇒ what else would produce it |
|---|---|
| D1 | on 3.2b's dry-run fixture (`--post ROW_3_2b_evidence/dryrun/biphasic_legs.csv`, three `--watch` legs) the scanner's output changes ONLY on the lines that print `twin_at_cert_peak`; the `CLAUSE 3:` line and exit code (1) are identical; `eps_pop_bar/RER` prints −8.31143e-05 ⇒ any other diff line means the edit touched scoring |
| D2 | `clause3_knife_edge_control.py` prints True (its knife-edge TEXT path runs `_peak`) ⇒ False means the branch broke |
## Controls — each with what would make it fire
**N NEGATIVE, SEEN TO FAIL:** the pre-edit scanner (byte-equal to `snap_DR2/clause3_scan.py`, shasum `575efaa2`, git blob `6df7360b`; it runs
only in place) on the same fixture prints −8.311425917, the defect the fix must remove. D1 fires on any non-print diff line.
## Kill clauses
None as kills: no model file is edited. Clause 4 (any control fails ⇒ STOP) in full.
## VERDICT — instrument + documentary (`DR2P`); evidence `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_DR2_evidence/`
| # | MET? + evidence |
|---|---|
| D1 | **MET** — `scan_before.txt` vs `scan_after.txt`: 6 lines differ, all `twin_at_cert_peak` prints (−8.311425917 → −8.31143e-05; −2.33035494 → −2.33035e-05); `CLAUSE 3: KILL (2)` identical, exit 1 both |
| D2 | **MET** — `knife_edge_control.txt`: `CLAUSE-3 KNIFE-EDGE AND PATH CONTROLS: True` |
**Controls.** N ✅ `scan_before.txt:3` prints −8.311425917 (the defect, seen). `revert_replay_report.txt` (T2.1's evidence) is
not re-run; a re-run would reformat its two KNIFE-EDGE value strings and nothing else (its test is the substring `KNIFE`).
**Clause line:** no model file edited; clause 4 clean. ⚖ **LAND.** **NEXT: row 3.7** under R32.
