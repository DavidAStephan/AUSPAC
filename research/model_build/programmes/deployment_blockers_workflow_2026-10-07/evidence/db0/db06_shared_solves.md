<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 17fd2eb | flags:  | written: 2026-10-07 -->
# DB0.6 (i) — class-table paths shared with the LR probe: NOT BUILDABLE under its own equality test (code read, 2026-10-07)

**The proposal** (`WORKFLOW_DEPLOYMENT_BLOCKERS.md` §2 DB0.6 (i); `auspac/BATTERY_TIERS.md` §5 item 2): the class-table probe saves each
arm's solved paths per regime and the LR probe reads them for its eight shared LR3 arms (`eps_c, eps_i, eps_g, eps_s, eps_pibar_au,
eps_ustar_B, eps_tp, eps_pQ_nm`), solving only its eight supply/permanent arms. **Equality required:** `lr_neutrality_report.txt`
byte-identical to a solve-everything run on the same key.

**Finding `[stated]`: the two probes do not solve the same forward problem for those arms, so the LR report cannot be byte-identical
by construction. Only the R0 solves are shared, and R0 takes seconds.**

| regime | class-table probe | LR probe | consequence for the LR3 rows |
|---|---|---|---|
| R0 | `auspac_baseline(T)` + `simul_backward_model` (`class_table_probe.m:113`) | the same (`lr_probe.m:201`) | identical paths; a cache would save seconds |
| MCE | `S0 = pf_exhibit_setup(T)`, T = 200: the terminal condition PESTAR derived at 2T = 400 (`class_table_probe.m:265`) | `S0 = pf_exhibit_setup(T/2)`: PESTAR derived at 2·(T/2) = 200 and held fixed (`lr_probe.m:240`) | a different terminal condition changes the path, most at the horizon end, which is exactly where LR3's dev@T, dev@T−SETW and dev@T/2 are read |
| HY | no-shock baseline `auspac_baseline(2*T)` (`:384`); arms by `pf_solve_ramp(T, …)` (`:445`) | baseline `auspac_baseline(T)` (`:319`); arms by `pf_solve_pereq` seeded, `pf_solve_ramp` as fallback (`:347, :351`) | different baseline length and different primary route; the printed `LRARM … SOLVED | <route>` line would also differ |

The LR probe's own text says why it is built this way: its LR3 walls were calibrated on a PESTAR derived at the LR horizon (N2.1b, N2.2
rows), and it already reads the class table only for the arms' normalised impulse SIZES (`parse_imp`, `lr_probe.m:91`), not their paths.
Aligning the LR probe's forward setup to the class table's would be a MEASUREMENT change to a D0 instrument, not a tool trim, and is
outside DB0.6's licence ("an equality run against the unchanged battery … every consumer-parsed line byte-identical").

**Verdict for (i): CLOSED NEGATIVE, not built.** The expected 4–5 min saving is not available without changing what the LR probe measures.
No equality battery was spent on it (the result is determined by the code, not by a run). A cache of the R0 paths alone was not built
either: the R0 leg of the LR probe is seconds.

**(ii) (`hyb_monetary_irf` landing tier A/D) IS built** — see the register entry and `tools/db046_equality.py`.
