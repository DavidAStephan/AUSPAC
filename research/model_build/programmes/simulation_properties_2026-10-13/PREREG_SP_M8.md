<!-- model-sha1: 4322e661e7aa1d19a100e7fbac32c2543523313c | repo-head: 0394312 | flags:  | written: 2026-10-22 -->
# PREREG SP.M8 — the capital stocks anchored at the last benchmark year (R291 item 12; audit M8; RULING R311, register §1.-961)

Written 2026-10-22 before any run. On the landed record SPM2L1 (4322e661e7aa).

## What the history is now
`auspac/data/build_dbase.m:631-649`: AU_KB, AU_KH, AU_KB_NM = pim_stock of the model's own flows (IB_M + IB_NM, IH, IB_NM) at the compiled deltas, anchored ONCE
in the first quarter on ABS total non-farm capital × fixed 2025 shares. Against the ABS 5204 sector stocks (data/market_sector_capital.csv, annual 1960–2025):
business / market 1.23 (1994) → 1.00 (2003) → 0.96 (2012) → 1.02 (2025); dwellings 0.81 → 0.97; non-mining market 0.89 → 0.82 → 0.98.

## The row (`apply_SP_M8.py`)
pim_stock_end: the same identity, anchored at 2025Q2 to each stock's own ABS sector stock (business → k_market, dwellings → k_dwellings, non-mining →
k_nonmining_market;  CVM / 1000), forward from the anchor and backward by the exact inverse; the first finite quarter unchanged. The identity (WALL 7) stays
exact. CONSEQUENCE, pre-registered: AU_K = AU_KB + AU_KH now equals the market sector plus dwellings — the old total-non-farm anchor carried public capital
(about 11 % of the total in 2025), so AU_K's level falls; the CES scale γ = Y/K is re-derived at its base quarter (build_dbase), and au_ces_kl0_nm =
log(KB_NM/K) there moves. Simulation properties CAN move (potential output's capital term) — measured by the screen, no outcome predicted.

## Bars (fixed now)
Clone + apply: pilot ALL PASS (WALL 7 included); C1 no declaration change; **P1** (`tools/sp_m8_p1.py`): the three identities hold to 1e-10 relative over ≥ 120 q,
the 2025Q2 levels equal the ABS stocks to 1e-9, the first finite quarters unchanged; REPORTED the launch and first-quarter levels against the record, the CES
constants (γ, kl0_nm), the supply-block estimates that move, YUP. Then the ROW SCREEN. A KILL → the principal with an R272 rework.
Control C0 (the checker on the record): the identities hold to 0.0 — PASS (run 2026-10-22).

## Addendum A (2026-10-22, after the clone's ROW SCREEN stopped at S6 Check MF)
Every gated bar met before the screen's last step: pilot ALL PASS (WALL 7 included); C1 no change; P1 identities ≤ 2.2e-16, the 2025Q2 levels = ABS 0.0, the
first finite quarters unchanged. REPORTED: launch KB 4925.1 (record 5022.0), KH 3172.4 (3065.4), KB_NM 3770.3 (3684.7) $bn; first quarter KB 1640.8 (2223.8),
KH 1477.7 (1198.7), KB_NM 1910.4 (1395.3) — the 1993 levels move most, by design; au_ces_kl0_nm −0.8570 → −0.7772; YUP −0.05903. The screen: R0 2 sign (the
two near-zero cells of SP.M9's screen), 0 band, 49 moves against the clone's older record file; W3e true; PF gates ALL PASS; **Check MF FAIL on S5g**: the
re-anchored capital history moves the imports equation's EC t-statistic from 1.85 to 1.96, so R89 now ADOPTS the estimated au_ecm_pac_m 0.0249 (t 1.96) and
au_m_pac_L1 0.145 (t 2.09) in place of the ported 0.048 / 0.080 — a knife-edge adoption, disclosed — and the slowest au_ecm_pac_* half-life becomes 15.268 q
(imports, not an MCE host) against pf_termpe.m's checked 9.989. The apply now carries the prose correction (pf_termpe.m; its unchecked "below EVERY live ec"
clause was false too); Check MF re-run in the clone: PASS. The row's screen is otherwise PASS.
