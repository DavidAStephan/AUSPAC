<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | written: 2026-10-06 (IR2.D3: M8; Tier 0 by reading; nothing built) -->
# ROW IR2.D3 (M8) — world demand has no effect on exports in the impact quarter

- Finding `[stated]`: exports +0.000 @0 (real-held) / +0.005..+0.045 (nominal-held) in every regime; papers' EXPORTS at impact +0.82..+0.97 (FR-BDF),
  GDP +0.11..+0.26 (FR-BDF) and +1.06 (REBASE).
- Code `[stated]`: `diff(log AU_X_NR) = … + au_ecm_pac_x·AU_X_NR_GAP(−1) + … + (AU_YHAT_US·au_x_us/100 + AU_S_GAP·au_x_fx/100 + …)/(1−w)` (:2741);
  world demand enters ONLY the target `AU_X_NR_O = … + au_xnr_wdr·AU_WDR_L` (:2744), read through the LAGGED gap (ECM 0.375/q), so the
  impact-quarter effect is zero by construction and +0.17 @1 is the ECM's first step. The contemporaneous foreign-demand term reads the US
  output gap (`au_x_us` 0.022), which the world-demand arms do not move.
- INHERITED and ESTIMATED: the frozen reference's export equation has the same timing (`archive/au_pac.mod:2967`, "EC to trending ln_wdr"),
  and its contemporaneous foreign-demand coefficient `b2_x` = 0.022 is annotated "(insig)" (:1319) — the AU data did not identify a
  contemporaneous elasticity. Class (iv): an estimation outcome.
- The half-delivery (DISCLOSURES line 12) is RULED and not touched; this row is the timing only.
- Menu: (a) disclose the zero impact effect and its basis (recommended); (b) an estimation row for a contemporaneous world-demand
  elasticity in the export host — needs an identification argument the reference did not have.
