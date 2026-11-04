<!-- model-sha1: 668810a0e826f43a5692582a437a73ab352459af | written: 2026-11-04 -->
# Programme IRD: findings (ruling R408, register §1.-1130)

Plan and bars: `IRD_WORKFLOW.md`. **Outcome: the marked divergence is diagnosed; both pre-registered designs fail their bars; NO model row lands. The model is unchanged (record 668810a0e826).**

## 1. The read
`tools/divergence_read.py` scores the Glance page's 17 figures (215 R0 panels, `glance_irfs.json`, the FWVC1 full comparator) against the paper's lead variant (`evidence/divergence.txt`, `evidence/divergence_by_family.txt`).
- **Marked and NEW:** the exchange-rate shock (FR-BDF 2026 Fig 4.3.1), 2–4× on GDP (2.48), CPI (4.27), consumption (2.49), business investment (2.90) and wages (3.71).
- **Marked and ruled or disclosed** (not re-opened):
  - term premium (R382, line 43);
  - oil (R361, §1.-1115);
  - world demand (R358, line 12);
  - the cost-push unemployment sign (line 45);
  - productivity exports and imports. These scale with domestic supply by row N1.10's landed design (§1.-487..-489): exports +0.83 against FR-BDF's +0.40, which goes through a real depreciation of −0.49 instead. GDP is close (+0.75 against +0.81).

## 2. The exchange-rate diagnosis `[stated]` (`auspac_ddform.csv`, R0)
1. **Sizing.** The arm moves AUSPAC's NEER 10 %. FR-BDF's euro move is a French NEER +5.67 %, which the arm map already notes. Per 1 % of NEER the impact responses are 1.1× (exports) to 1.4× (GDP).
2. **Persistence.** At Q40 the nominal rate is back to +0.34 %, while exports are −3.9 % and GDP −1.4 %. The paper's are +0.6 % and +0.1 %.
3. **Two real exchange rates.** `AU_E_L` follows changes of `AU_S_GAP + AU_S_BAR` plus a PPP error correction (λ 0.0937) towards the VA-price-deflated rate. The trade equations read the latent `AU_S_GAP`: non-resource and resource exports, tradables inflation, NFA revaluation, the belief VAR, and the A$ commodity price (R368).
   - **Under the comparator's nominal pin**, the latent absorbs the cumulated PPP correction: −(S_GAP + S_BAR) is +12.5 % at Q40 against a PPP real rate of −0.2 %. On the full-horizon pin it is still +9.7 % at Q100 (NFA −39 pp).
   - **Under the model's own unpinned exchange-rate shock**, the two part by up to 6.1 pp (Q1–40), but the responses revert: GDP is +0.10 % at Q40.
   - **So the comparator's persistence is the nominal pin acting on this structure**, not a slow mode. M18 (§1.-719) ruled the after-window reversion; the in-window parting was not named there.

## 3. The two designs and their bars (fixed before each run)
- **IRD1, the identity with the VA price** (`tools/fx_t0.m`, `tools/make_fxid_variant.py`, `evidence/fx_t0.txt`). `AU_E_L = AU_S_GAP + AU_S_BAR + AU_PQ_NM_CYC − AU_PCM_F_L + res`.
  - **(a) FAIL.** The history residual has AR root 0.970 and Dickey–Fuller t −1.41 (bar < −2.9); its mean drifts from −20.9 (1997) to −4.9 (2026).
  - **(b0) FAIL.** The no-shock path moves (GDP 3.9 % by Q200), because the record's no-shock nominal path is still closing a launch PPP gap through λ.
  - **(b) Measured, for the record.** The latent and the PPP rate coincide by construction. On the model's own 8-quarter hold, GDP peaks deeper (−2.18 against −1.65) and reverts (Q40 −0.06).
  - **(c) Not readable.** The record and the variant fail it identically (GDP +0.22 / +0.20 at T, where the battery's LR4 reads +0.004), so the one-off arm is not `lr_probe`'s construction.
- **IRD1b, the identity with the CPI** (`tools/fx_hist_cpi.m`, `evidence/fx_hist_cpi.txt`). The domestic price is the VA cycle plus the consumer-to-VA relative price.
  - **(a′) FAIL.** sd 9.87, mean 47.2 → 67.0, Dickey–Fuller t −1.15 (bar: t < −2.9 or sd < 1).
  - **What it means.** With neither deflator does "nominal + relative prices" reproduce the model's own history of `AU_S_GAP + AU_S_BAR`. Both residuals drift steadily, by about +16 and +20 points over 1997–2026.
  - **The likely source is a detrending convention** (E_L is net of the steady-state inflation differential, AU_PCM_F_L of π_ss_us, the price cycles of the target path). This is `[inferred]`, not tested.
- **A data test voided.** `tools/ird1b_data_t0.py` on `FXRTWI` covered only 14 quarters (`evidence/ird1b_data_t0_FXRTWI_14q.txt`). On `FXRTWI_full` it is a tautology, because that series is the NOMINAL TWI (RBA F11) that `twi_nom` is built from (`evidence/ird1b_data_t0.txt`, PASS void). The real TWI (F15) enters only through `pf_tp`.

## 3b. IRD1c: what drifts `[stated]` (`tools/fx_hist_cpi.m`, `evidence/fx_hist_cpi.txt`; bar fixed before the run: r_cpi + AU_S_BAR DF t < −2.9 or sd < 1 pp)
**`AU_S_GAP`'s history is the WHOLE RBA real TWI**: `build_dbase.m:1044`, `−(100·log F15 − mean)`. It is not the real TWI net of `AU_S_BAR`. Yet the nominal law and R368's A$ commodity price treat `AU_S_GAP + AU_S_BAR` as the total real rate.

**`AU_S_BAR`'s own history is most of the identity's drift:** sd 7.80, from +9.1 (1997) to −2.3 (2026). Adding it back cuts the residual's sd from 7.88 to 2.36 (VA price) and from 9.87 to 2.83 (CPI).

**What is left still drifts:** VA −11.8 → −7.2, DF t −1.86; CPI 56.4 → 64.7, DF t −1.14. **IRD1c FAILS its bar; not built.** That remainder is the deflators' detrending convention `[inferred]`.

**The structural point for the principal.** In simulation `AU_S_BAR` (the commodity and FEER equilibrium) rides on top of a gap whose history already contains the whole real rate. A coherent identity needs a choice the principal owns:
- (i) re-define `AU_S_GAP`'s history as real TWI minus `AU_S_BAR`, so the gap is a gap; or
- (ii) drop `AU_S_BAR` from the laws that add it to `AU_S_GAP`.

Either touches R368 and the UIP/NFA legs estimated on today's history, so it is a programme, not a row.

## 4. For the principal
- **The finding to disclose (done, line 47).** On the comparator's exchange-rate arm, the 2–4× is about 1.76× instrument sizing, with the rest the nominal pin acting on two real rates that the model does not tie together.
- **IRD1c, measured (§3b).** Most of the drift is `AU_S_BAR` riding on a gap whose history is already the whole real TWI. What is left is detrending. The choice of (i) or (ii) is the principal's, and it reaches R368.
- **Not done:** re-sizing the FR-BDF 2026 arm to 5.67 %. IR1 kept 10 % with the gap noted; a change of the instrument is the principal's.
