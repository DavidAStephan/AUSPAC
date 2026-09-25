<!-- twin mod_sha1: 12468d041339 (consumption_joint.mod, battery L135A) | written 2026-09-25 | register §1.-583 -->
# ROW P0.5 — implement R88 in the scoreboard: D2 on all banded cells, R64's D2c removed

**Object.** R88 (§1.-579; STANDING_CLAUSES v21): D2 is scored on ALL banded cells per regime. Production's value is printed as a
comparator. The cause labels INHERITED / TWIN-OWN are disclosure only. D2c (R64) is retired, and the ratchet re-bases on L135A's
16 / 21 / 15 of 40. Acceptance: "the scoreboard prints one D2 count per regime, ratcheted from L135A's numbers; the R64 branch
REMOVED, not bypassed".

**Change (guard only; no model change)** — `dd_twin/aux/check_three_regime.py`:
- The D2c computation, its print line, its "exit criterion" line and its two 80 % disclosures are **deleted**. The 80 % framing on the
  raw count goes too, because charter v6 retired the 80 % count as an exit test. D2 prints one `INSIDE n / N banded` line per regime
  and, beside it, how many OUTSIDE cells carry a COMPUTED INHERITED label (disclosure).
- The pin writer no longer writes `COND` rows. The reader still parses and drops any it finds, so an old pin loads.
  `three_regime_pin.txt` was re-pinned (`--repin`) from L135A's artefacts. The diff is exactly the three `COND` rows and their
  comment; `INSIDE | R0 | 16 | 40`, `MCE | 21 | 40`, `HY | 15 | 40` are unchanged.
- **Self-test controls replaced, not deleted.** R64's C16 ("a COMPUTED INHERITED cell leaves D2c's denominator") and C17 ("an
  ASSERTED one stays in") are replaced by R88's pair. C16: a COMPUTED INHERITED OUTSIDE cell STAYS in the denominator
  (`MCE INSIDE 3 / 4`), and neither `D2c` nor a `TWIN-OWN` count line appears. C17: a TWIN-OWN OUTSIDE cell gives the SAME
  denominator. The harness gained an `expect_out` check so C16 can see the branch is gone, not merely unprinted. C1's needle moved
  from `D2 EXIT CRITERION` to `D2 (R88)`.

**Measured (2026-09-25):** self-test **PASS 24 / 24**. Live scoreboard on L135A: R0 16/40 (24 OUTSIDE, 15 INHERITED-labelled), MCE
21/40 (19, 10), HY 15/40 (25, 15); ratchet +0 in every regime; 2×-edge 8 pinned, 0 new. Token: `NO KILL. OPEN: D0 OPEN; D4 HY
outside the R0/MCE bracket`. The two D2c / 80 % disclosures no longer appear. Guard sweep: every guard PASS.

**Verdict: RULED (built).**
