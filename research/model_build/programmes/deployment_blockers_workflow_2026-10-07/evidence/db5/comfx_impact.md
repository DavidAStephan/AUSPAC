<!-- written 2026-10-07 23:40, row DB5.2 first half (re-measure before any mechanism): every number from the files named -->
# DB5.2 — the commodity→AUD impact channel on the dd model, re-measured

**The ll-era number does not apply.** Register §4 4.3's "~12× under" was measured on the archived ll model (C16, 2026-07). On the dd model
of record (DB1.1 dump `evidence/probe/db1_eps_tot_perm`, R0, `res_AU_PCOM_BAR` +0.1 = the class table's +10 % permanent commodity-price
arm): the nominal exchange-rate level `AU_E_L` moves **−1.74 % at Q1** (appreciation), −1.59 at Q2, −1.55 at Q3; the FEER anchor
`AU_S_BAR` jumps **−2.14 %** at once (its commodity term) and the gap `AU_S_GAP` opens +0.40 % at Q1 (the level lags the anchor and is
pulled toward it); the real exchange rate reaches −2.14/−2.32/−2.34 % at the horizon in R0/MCE/HY (class table line 548, band −1.5..−1,
OUTSIDE, inherited). The DB4.4 reading agent read the same −1.74 at Q1 for all three regimes.

**Against the data elasticity.** The register's impact commodity→AUD elasticity is **0.22–0.27** (`research/sessions_archive/session_2026-07-27/
A_comfx_phaseA.md`: tightest 0.2206, HAC s.e. 0.074, t 2.99, nine spec × sub-sample cells). The dd model's impact elasticity is 0.174
(−1.74 % per +10 %): an undershoot of **about 20–35 %**, i.e. a factor 1.3–1.6, not 12. The long-run response (−2.1..−2.3 %, elasticity
0.21–0.23) sits inside the data range; what the model lacks is the IMPACT share of the long-run move (the level reaches the anchor over
several quarters because the gap law closes at its own speed), not the size of the anchor.

**Not done here:** the regression was not re-run on the 2026Q2 panel (the commodity-price and exchange-rate series are not in
`data/manual_data_quarterly.csv`'s eleven columns; the phase-A series live in the older `data/` builders); the DB4.3 mining-boom
replication's AUD path is open. **Reading for R-DB9:** the mechanism menu of §4 4.3 (an impact term on the commodity price in the
exchange-rate law's short run) addresses a 25 % gap, so the workflow's bar "the control's measured value × 3" would be far above the data
and the test should be re-stated as "the impact elasticity within the data's 0.22–0.27 range with no new D3 loss and no new LR3 loss
on the RER" — a ruling question, stated here before any build.
