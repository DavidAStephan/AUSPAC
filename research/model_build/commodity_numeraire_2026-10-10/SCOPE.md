<!-- model-sha1: 77c2f1ad926877221eadcebe3f44e65c5fc63d2f | repo-head: 55b6ded | flags:  | written: 2026-10-10 -->
# The commodity numeraire — scope (filed by R204, register §1.-781/-782)

## The defect

The history of `AU_PCOM_L` is the log of the RBA commodity price index in **Australian dollars** (GRCPAIAD;
`auspac/data/build_dbase.m:152–153`). `AU_PCOM_BAR` equals it on history (`:972`) and `AU_DPCOM` is its difference (`:973`).
In simulation the same variable is used two ways:

- **As a foreign-currency price** `[stated]`. These equations add `AU_E_L` to convert it to dollars: the AUD fuel, oil and
  foreign-competitor levels (joint `:2671/2674/2701`), the mining deflator `AU_PI_Q_M` (`:2695`) and tradables CPI (`:2635`).
- **As an Australian-dollar income or profitability object, with no conversion** `[inferred]`. These are mining cash flow
  `AU_CF_IBM_GAP` (`:2272`), outward income `AU_INC_OUT_GAP` and `AU_GNI_GAP` (`:2449/2458`), the foreign-asset anchor `AU_NFA_BAR`
  (`:2443`) and the FX anchor `AU_S_BAR` (`:2422`).

The same setup is in the archived reference (`research/model_build/ll_production/PORT_ESTIMATION_TO_MATLAB_PLAN.md:58`).

## What the history touches in the dd model (inventory, 2026-10-10)

- **Every behavioural commodity coefficient is ported**, not estimated on dd history. That covers λ, ρ and the US/China legs of
  the commodity process, β_fp, β_pcmf, the mining-deflator α's, δ_trad_pcom, θ_rer_com, au_s_tot, ψ_qm (0), w_x_res, φ_fo,
  au_ib_m_pcom_sr and s_rent. All are read from `auspac/ported/model_object.json` in `mining.m`, `prices.m`, `financial.m` and
  `exports.m`.
- **Estimated on dd history:**
  - `au_mining_tar_const` (dyn_ols, `mining.m:334`, on 0.9949·AU_PCOM_L);
  - `au_imp_tar_const` (`imports.m:192`, through the AUD fuel and import-price gaps).
  - The host NLS fits are comparators that the ports overwrite.
- **Launch and level constants:**
  - `au_pcom_norm` = mean(AU_PCOM_L) (`financial.m:653/802`, `financial_anchors.m:27`), entering S_BAR, the NFA_BAR and GNI_GAP
    histories;
  - the fiscal launch constants `au_gosm_y0` and `au_vnm_y0` (`fiscal.m:228–238`);
  - the AU_E_L launch seed (`prices.m:427`; AU_E_L history is model-generated, not data);
  - the rebase add-factor on mining (`auspac_baseline.m:359`) and the rebase calibration scalars.
- **Belief layer:** h-vector and PV terms in `100·AU_DPCOM(-1)` carry ported or minted loadings, not data fits.

## Options

1. **History-only switch to US dollars.** Changes the constants and the launch only, and no shock response. It makes the
   foreign-currency uses consistent. But mining cash flow, outward income and GNI would become US-dollar objects, which is wrong
   for Australian profitability, and the ported slopes (estimated in production on the AUD index) would then apply to a different
   object. **Not recommended.**
2. **US-dollar history plus explicit conversion in the AUD objects** (cash flow, outward income, GNI, the NFA anchor):
   `AU_PCOM_L + AU_E_L/100` (the visible ×100 bridge; AU_E_L up = depreciation raises the AUD price). This adds a real
   transmission the model lacks today: an appreciation lowers AUD mining cash flow and national income.
   - **Consistent with the ports:** production estimated those slopes on the AUD index, which is the US-dollar price plus the
     *bilateral* rate.
   - **Prerequisites:** a data history for the exchange rate in those objects. AU_E_L history is model-generated, so either a
     TWI or bilateral data series or an explicit, disclosed approximation is needed. The mining target constant must also be
     re-estimated.
   - **Pre-registered test (proposed):**
     - **purpose:** on `eps_s` (appreciation) mining investment and GNI fall in R0;
     - **no new D3 loss and no new D0 failure** on the battery;
     - **C-Q1 at Tier 0** before recalibration.
3. **Leave and disclose** (DISCLOSURES line 4 already does).

**Recommendation:** option 2, as a full row on a clone: Tier 0 (R0 decomposition), then the clone pilot, the mini and the
landing battery. It is the next model row after the two contained items in progress (partial credibility in the scenario tool;
the fuel→dwellings real-rate channel).

## Addendum (2026-10-18, R272/R277: the audit's H5 is licensed; written before any run)
**Measured (MATLAB-free, `data/model_data_quarterly.csv`, 1982Q3–2026Q3):** the A$ index (GRCPAIAD) against the US$ index (GRCPAIUSD) converted at the nominal TWI
(FXRTWI_full) differs by sd **8.9 %** in level (range −21 % … +18 %), 2.5 % in quarterly changes; corr(Δlog A$, Δlog(US$/TWI)) 0.919 vs 0.693 for Δlog US$ alone.
One exchange rate cannot reproduce the A$ data, so option 2's conversion `AU_PCOM_L + AU_E_L/100` alone would be a new proxy.
**Construction proposed (the SP.H4 pattern: data, no new behaviour):** AU_PCOM_L history = log GRCPAIUSD; an A$ commodity price
`AU_PCOM_AUD_L = AU_PCOM_L + AU_E_L/100 + AU_XUSD_W` with AU_XUSD_W an exogenous cross-rate wedge whose history makes AU_PCOM_AUD_L = log GRCPAIAD exactly, held
at launch forward; AU_E_L's history becomes the actual nominal TWI (it is generated by the ported PPP law today; `prices.m:410` — a further proxy the audit did
not list, R272 applies). **Object classification (to be checked equation by equation in the prereg):** US$ (world price): the AU_DPCOM law, oil/fuel USD,
AU_PCM_F_L, the RER terms-of-trade leg and S_BAR's FEER term, AU_QM_GAP, AU_TB_GAP (currency-free ratio). A$: mining cash flow and the mining target/expectation
cash-flow term, au_ib_m_pcom_sr, AU_INC_OUT_GAP, AU_GNI_GAP, AU_NFA_BAR, the fiscal resource-revenue constants. Open design point: the mining PAC expectation of
an A$ target needs the companion to carry the exchange rate; to be scoped before the prereg. Sequenced after SP.W1, SP.H4, SP.H7.
**The open design point, resolved on paper (2026-10-18):** the mining PAC (`mining.mod:224-229`, kind dl, companion esat_mining over AU_IB_M_O, AU_PCOM_GAP,
AU_PCOM_BAR, AU_DPCOM) forecasts future CHANGES of its target. With the A$ target `theta·(AU_PCOM_L + AU_E_L/100 + AU_XUSD_W)` and the exchange rate a random walk in
the companion's beliefs (and the wedge exogenous), the expected future changes of the A$ target equal those of the US$ part, so the minted h-vector is
unchanged; the exchange rate's LEVEL reaches investment through the error-correction term (target(−1) − log I_M(−1)) and the short-run leg. Disclosed as a belief
assumption ("firms do not forecast the exchange rate"), which is the standard random-walk benchmark. No companion change, no re-mint.
