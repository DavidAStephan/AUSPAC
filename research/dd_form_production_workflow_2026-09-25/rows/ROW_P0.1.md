<!-- twin mod_sha1: 12468d041339 (consumption_joint.mod, battery L135A) | written 2026-09-25 | register §1.-580 -->
# ROW P0.1 (= N0.3) — retire the production-parity object from the battery and the guard sweep

**Object.** The charter (§1.-452, STANDING_CLAUSES v6 "RETIRED FROM THE EXIT LINE") retired production parity in every form and
said the instruments should leave `run_step.sh` "by register entry". Row N0.3 was never executed. Since then every battery
printed three legs that were failing or aborting, plus two guards that failed in every sweep:
`shock_battery` (TIER 1 MISS 14, TIER 2 MISS 70, 88/92 TIER-3 outside), `phase_attribution` (ABORTED since L124A:
`pval: no compiled parameter named au_x_wdr_eff`, since N1.10 replaced the export target), `equivalence_battery`
(DEFECT 36), Check Z (48 findings) and Check Q (31 hard-stale pin notes). `[stated: L135A.done; retired_parity_L135A/]`

**Change (harness only; no model change; `consumption_joint.mod` byte-unchanged, 12468d041339).**
1. `run_step_fast.sh`, `run_step.sh`: the three MATLAB legs removed; their reports removed from the token block.
2. `run_guard_sweep.sh`: Checks Z (`check_equivalence`) and Q (`check_pin_freshness`) removed.
3. **The last measured run is sealed.** The three reports plus `equivalence_legs.csv` are `git mv`'d into
   `dd_twin/parity/retired_parity_L135A/`, together with the Z and Q outputs run on 2026-09-25 against L135A's reports and
   the L135A phase-attribution log, under a `MANIFEST.txt` (sha256 per file). A hand re-run writes `dd_twin/parity/*.txt`,
   which nothing reads.
4. **Readers re-pointed, not left reading stale files** (found by grepping every consumer before the move):
   - `check_twin_irf.py` (Check U) stages 1 / 1b / class-bands block read the sealed copies. They guard doc claims that quote
     these numbers, which are now a sealed record.
   - `class_table_probe.m` (a battery leg) read `equivalence_legs.csv` (the CAUSE column) and `equivalence_report.txt`
     (production's per-cell comparator values, the P1 leg-name set, and the **P2 control**). Production's values are
     certified and fixed, so the sealed copy serves the comparator column (R88) and P1 unchanged. **P2 is demoted from a
     control to a disclosure.** It reproduced the equivalence battery's *live* R0 column. With that instrument retired,
     P2 would fail — and `error()` the class-table leg — the first time the model moved. The P2 comparison is still
     printed, labelled as drift since L135A.
   - `check_three_regime.py`: D6 reads nothing and prints `RETIRED` with the sealed location. The `equiv` and `magpin`
     artefacts are dropped from its freshness list. D6 was never in the exit conjunction (`lines[:6]`), so no verdict logic
     changes.
5. `dd_twin/README.md`: the Check Z passage is marked `[superseded]` with the retirement line.

**Acceptance (workflow §3 P0).** "The next battery's guard sweep has no standing FAIL and no ABORTED; `check_three_regime.py` no
longer prints D6's equivalence line as if it scored anything."

**Measured (2026-09-25, on the model of record):**
- `zsh dd_twin/aux/run_guard_sweep.sh`: **every guard PASS** (24 guards; Check A GREEN). Before the change: Z FAIL (48), Q FAIL
  (31 + 2 drift).
- `check_three_regime.py`: exit 0; D0 OPEN (21 standing, none new); D1–D5 as L135A; `D6 prod. parity RETIRED`.
- `class_table_probe.m`: `checkcode` reports 0 syntax errors. **Not yet executed.** Its first execution is the next landing
  battery (P0.3's L136A), which also confirms "no ABORTED" at battery level.
- Check U PASS against the sealed copies; Check TT PASS.

**Not done, on purpose.** `magnitude_scope.py` (hand tool, R41 pin) and `revert_replay.py` / `sweep_ratchets.py` /
`clause3_scan.py` (ladder-era hand tools) still name the old paths. None runs in any battery. They are runnable by hand after a
hand parity run, which is exactly the retained use.

**Verdict:** RULED (retirement executed by register §1.-580). Battery-level confirmation on L136A.
