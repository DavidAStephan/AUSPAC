<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4875e556 | twin mod_sha1: 96e41f2110c7 | written: 2026-09-14 -->
# ROW 11.16 — R50's quarter clause made reachable on R0 cells (instrument). Run `L77I` (class-table leg only). ✅ LANDED §1.-421
Snapshot `research/model_build/dd_twin_port/lean/snap_11.16/` (HEAD `check_three_regime.py`, HEAD `class_table_probe.m`, pre-row pin). Evidence `ROW_11_16/`.

**Defect (row 11.15 M7).** R0 cells print production's certificate quarter, so `check_three_regime.py` R50 clause (iii) read Q15 → Q15 on a
cell whose twin argmax moved Q4 → Q23.
**Change.** `class_table_probe.m` prints `@Q15(cert-q,twin-qN)` (twin argmax; `ph_un` cells unchanged). `check_three_regime.py`: `q_of` returns
`twin-q` when present; the pin carries `D3_VAL_R0_Q | twin`; **R50 exempts an R0 cell only if BOTH the pin declares twin quarters AND the table
prints twin-q** (fail closed). Selftest **14/14**, incl. new C11b (pin without declaration ⇒ kill) and C11c (table without twin-q ⇒ kill); C9–C11
moved to the new format with cert-q fixed so only the twin quarter can move.
**Measured on the base (`L77I`).** Class table identical to `L76H` modulo the `twin-qN` tags and the stamp; scoreboard `NO KILL`, D-lines unchanged.
**Re-pin (`--repin`) — ⚠ DISCLOSED: the pre-row pin was STALE.** Beyond the R0 quarters and the declaration, 68 `D3_VAL` values and one `EDGE2X`
row (`MCE eps_i consumption_pct`, no longer beyond 2×) moved to the landed base: the pin had not been re-pinned after 8.4/8.2. INSIDE counts and
`D3_OPEN` unchanged. Decision (autonomous, provisional): re-pinning to the landed `NO KILL` base is correct — a D3 "before" must be the base the
next stage is applied to.
