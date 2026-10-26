<!-- model-sha1: 0b94a2132b132c7b086a3a21e0db281b89e0f399 | repo-head: d68c72e7 | written: 2026-10-27 -->
# PREREG SP.LD4 — Tier 0: what lifts export and non-fuel import price inflation at the launch (principal's order after R345, register §1.-1030)

Written before any run. SP.LD3 (§1.-1024) left two laws jumping at the launch for reasons other than the error correction: exports +4.4 %/q and non-fuel
imports +4.5 %/q in Q1 (history −0.5..+1.9). **Method (`tools/sp_ld4_terms.m`, the record's R0 baseline, no model change):** each law split exactly into
its terms for Q1..Q6 — persistence ρ·π(−1), domestic pass-through α·100Δlog P_Q_NM, the anchor (1−ρ−α)·π̄, the commodity leg (exports: oil in A$; non-fuel
imports: commodity prices in A$, sr × the change), the EC term ecm·gap(−1), the residual (the launch add-factor) — beside the paths of the exchange rate
AU_E_L, foreign commodity prices AU_PCM_F_L and A$ oil AU_P_OIL_AUD_L. **C0:** the terms sum to the simulated inflation to 1e-10. No outcome predicted; the
row question (if any) is decided on the attribution.

## Result, part 1 (evidence/sp_ld4/sp_ld4_terms.txt) — the terms sum on the projected quarters (checked: exports Q1 4.429, non-fuel Q1 4.512; the
script's first column is the LAUNCH quarter from history and its add-factor column is one row off there, hence the printed C0 — a labelling defect,
not a mis-sum). **The driver is the commodity leg through the EXCHANGE RATE:** Q1 commodity term +3.99 %/q (exports, A$ oil) and +3.64 (non-fuel, A$
commodity prices) with foreign commodity prices ≈ flat (+0.7 log points in six quarters); AU_E_L rises +6.5 log points in the first projected quarter and
+19 over six — the baseline projects an A$ depreciation of ≈ 17 % in six quarters.
## Addendum A (before the run): `tools/sp_ld4_fx.m` — ΔAU_E_L split into ΔS_GAP, ΔS_BAR, the PPP leg and its residual; ΔS_GAP split into its law's terms
(persistence, UIP, terms of trade 3·(PCOM_L − PCOM_BAR), inflation differential, NFA, residual), launch quarter Q0 then Q1..Q6, labelled. C0: each split
sums to its variable on Q1..Q6 to 1e-10.
**Result, Addendum A (evidence/sp_ld4/sp_ld4_fx.txt) — C0 7e-15.** The real exchange-rate gap AU_S_GAP is **−22.5 at the launch** (the A$ ≈ 22 % above the model's
equilibrium bar on the data history, the real TWI since SP.P6); on history its residual holds it, at the launch the residual is zero and the gap DECAYS at
ρ 0.775: −17.2, −13.1, −9.9, −7.4, −5.4, −3.9 over Q1–Q6. ΔAU_E_L = +6.5, +4.6, +3.2, +2.2, +1.5, +1.0 — almost all ΔS_GAP (the bar flat, the PPP leg
+1.2 → −0.6); the terms-of-trade (the commodity gap ≈ 0.01), UIP, inflation and NFA terms are each ≤ 0.33. **The export and non-fuel import price jumps
are this projected depreciation (≈ 17 % in six quarters) passing through their commodity legs.** The same launch-disequilibrium class as SP.LD2/LD3, on a
host the baseline deliberately leaves pure model (auspac_baseline.m: "the labour market, prices, the policy rate and the exchange rate are the PURE model").
