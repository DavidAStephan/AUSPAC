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
**Checked in code (2026-10-18):** the joint expectation's target-state term is written explicitly by `auspac/blocks/mining.m:573`
(`h_pac_mining_var_AU_IB_M_O_lag_1*(au_ibm_cf_load*(1-au_s_rent_m)*AU_PCOM_L(-1))`), so with an A$ cash flow in the LIVE target (`AU_CF_IBM_GAP`,
mining.mod:406) the expectation stays on the US$ companion states with no change — the random-walk-exchange-rate belief above, implemented by construction.

## Addendum 2 (2026-10-18, while drafting the H5 prereg) — the concept is REAL, not nominal; the conversion is the REAL exchange rate
Reading every equation that uses the commodity price: in the model AU_PCOM_L is a REAL (trend-inflation-free) price — its law (mining.mod:325-328) has no
inflation drift, AU_PCOM_BAR is a driftless random walk, and the levels built from it (oil/fuel USD, AU_PCM_F_L) are deviations from trend paths (PCM_F reads
PIBAR_US − piss_us). Its HISTORY, however, is the NOMINAL A$ index (log GRCPAIAD), whose inflation drift the random-walk BAR absorbs on history. So the actual
data for the model's concept is the REAL world commodity price — the US$ index deflated by the US price level — and the A$ income objects (cash flow, outward
income, GNI, the NFA anchor) need the REAL A$ commodity price = real US$ price + the REAL exchange rate (AU_S_GAP/100, the RBA real TWI since SP.P6) + a cross-rate
wedge whose history makes it equal to the A$ index deflated by the Australian CPI. The NOMINAL AU_E_L is then not needed (it stays an H2 matter). Converting a
real price by the nominal rate is the CN1 v1 error (feedback-clone-chain-must-run-lr-probe). **Data gap:** the repo has no US price level (US inflation is a
model law, audit M7; FRED was blocked at the 2026Q2 vintage, §1.-700) — a US CPI source (BLS CUUR0000SA0 or BEA PCE via the OECD route) is a prerequisite.
**Decision for the principal (R-H5):** (a) the real US$ price with the real-rate conversion (recommended; needs US CPI); (b) the nominal US$ index with the
nominal-rate conversion (needs AU_E_L on the nominal TWI; keeps the real/nominal mismatch the model already has); (c) keep the A$ history, disclosed (today).
