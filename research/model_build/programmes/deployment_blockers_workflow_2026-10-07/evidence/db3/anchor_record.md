<!-- written 2026-10-07, DB3.1 second half: the register's OWN record of why AUSPAC anchors the VA price to the inflation-target price-level path -->
# Why AUSPAC's price host anchors to the target price-LEVEL path — the register's record (pointers, read in full before quoting)

- **The live target** `[stated]`: `AU_PQ_O = res_AU_PQ_O + log(AU_PQ_NM) − AU_PQ_NM_CYC/100` (`consumption_joint.mod:2564`), i.e. the VA price level net
  of its cyclical de-trending relative to the target path; the composite `AU_PQ_TARGET = AU_PQ_O + au_pq_hat_tw*AU_PQ_HAT` (`:2567`); the host
  error-corrects to it at `au_ecm_pac_pq` and reads unit labour cost only through the short-run leg `AU_PIW_GAP*au_pq_ulc_sr/100` (`:2561`).
- **§1.-491 (ROW N3.1, 2026-09-20, R85's family):** LR4 (monetary superneutrality) had 20 failures in R0 traced to ONE defect — `AU_PQ_NM_CYC`
  de-trended the price level by the CONSTANT `au_piss_au` inside the price ECM, so any steady inflation other than the old π_ss made that
  level grow without bound. The fix made the inflation target an exogenous policy variable (`AU_PITAR_DEV`) and the de-trending follow it:
  LR4 went R0 20 → 5, HY 20 → 9, MCE 23 → 9. Two plausible fixes (including the workflow's own Fisher-intercept prescription) were tested
  and rejected first.
- **§1.-563..-567 (IG7a, PC0′, R83/R85, 2026-09-24):** the "LR4 price-level non-neutrality" is the convention under which net-of-anchor
  levels are compared; PC0′ landed under R83/R85 with every deflator unchanged ("we can't deflate by a de-anchored price level").
- **§1.-75/-76 (the dd price block's original design, now README-superseded):** the dd form needs a TREND driver in the target; trend ULC
  was that driver and the wage and price targets had to share one productivity concept. The live model replaced it by the price-level path.
- **What it was compared against:** the register records LR4 wall counts before/after (§1.-491), not a side-by-side with a ULC-markup
  target; DB3.2 is the first such comparison (clone, Tier 0).
- **What the class does** (`class_price_targets.md`): FR-BDF a markup over trend-ULC (factor-price frontier, wp736 eq. 38); ECB-MC/BASE an
  inflation Phillips curve around π̄ with no level target; none anchors the level to a target path; FR-BDF's level is pinned by the long-run
  real exchange rate. AUSPAC's anchor is unique in the class — the fact R-DB7 weighs.
