<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | written: 2026-10-06 (IR2.D5: M19; R165 measure only; nothing built) -->
# ROW IR2.D5 (M19) — the real-gap state and the price-deflated real exchange rate diverge

Evidence: `state_vs_price_rer.txt` (IR1 CSV, R0).
- Code `[stated]`: `AU_E_L = E_L(−1) + ΔS_GAP + ΔS_BAR − λ_ppp·(PCM_AUD − PQ_NM_CYC − S_BAR)(−1)` (:2663). In a steady state the PPP term
  drives `PCM_AUD − PQ_NM_CYC` to `S_BAR`, whatever `S_GAP` is held at: the price-deflated real rate returns to `−S_BAR` while the gap STATE
  stays where it is held. Exports read BOTH: the short-run leg the state (`au_x_fx·AU_S_GAP`), the target the price-based rate
  (`au_xnr_gamma·AU_RER_PQ_GAP`, :2744).
- **The production scenario tool reaches this regime** `[stated]`: its exchange-rate leg conditions the STATE `AU_S_GAP` (DISCLOSURES
  line 14). The comparator's `fx_10pct_16q_ruleoff_fxfix` is exactly such a held-state path: the state is +10 for 16 q while the price-
  deflated real appreciation decays +9.97 → +5.84 @4 → +2.23 @15 (the nominal rate +10 → +3.16); exports read the state and stay −3.3..−4.5;
  at release (h16) the state drops to 0 and the price-based rate swings to −7.8. Under a long NOMINAL hold (the retired `_neer` arms) the
  gap grows to +11 at h99 (IR1.7).
- Which rate SHOULD exports read: competitiveness is the price-based rate (the target already reads it); the short-run leg reads the state,
  a UIP/financial object. A specification question, not a code defect.
- Menu for IR3.D: (a) disclose — extend DISCLOSURES line 14: "a conditioned real-gap path is the model's gap state; the price-deflated real
  exchange rate decays back within the window (+10 held 16 q → +2.2 by Q15) while exports respond to the state" (recommended); (b) scope a
  short-run export leg on the price-based real rate — a specification row touching the export host and every FX arm; (c) offer a nominal
  (E_L) leg in the scenario tool via `res_AU_E_L` with the gap law live.
