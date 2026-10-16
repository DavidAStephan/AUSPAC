<!-- model-sha1: 101ee68e5c8c217441ede43f1e0279fd2fc3e3c5 | repo-head: 43f6b32 | flags:  | written: 2026-10-16 -->
# PREREG SP.K4b Tier 0 — business investment's PAC consistency in the ECB-BASE sense (the disclosure-34 double count; no model change)

Written 2026-10-16 before the run. Plan §1.-852 item K4 (scoping). Tool `tools/sp_k4b_t0.m`, output `evidence/sp_k/sp_k4b_t0.txt`, token
`SP_K4B T0: DONE`. The live record (101ee68e), the K0b h grid (the h depends on EC/L1 and the belief VAR only, so it is valid for every target
variant; asserted at the record point), L1 0.33 held (R240), legs L2 and the final-demand accelerator (history-mean trend, R244), ex-2020/21 dummies
primary.

**The question.** In ECB-BASE (and ECB-MC) the PAC expectation is the PV of the SAME target's future changes that the error correction closes on
(WP 2315 eq. 14). AUSPAC's live target is TARGET = O + σ·RKB(−1) while the expectation is formed on the components O (dd) and AU_IB_NM_HAT (dl),
HAT = AR(0.694) of (YHAT_NM + σ·RKB) — so the error correction and the expectation see different objects (disclosure 34). Variants for the EC target:
(r) the record; (c) the block's composite O + HAT (the object the expectation forecasts — PAC-consistent in ECB-BASE's sense); (u) O only (the user
cost acts through the expectation alone). For each: the EC profile (optimum, interval, the record EC 0.07's LR), BIC, the legs.

**Reading (fixed now).** Measurement for the principal, no adoption rule: a build of (c) would put a smoothed output gap in the target, which in
SP.K6's unsmoothed form broke W3e — so any build owes the PF leg in its clone. The fit decides nothing on its own (consumption/K6 precedents: the
data are often indifferent); it says whether the PAC-consistent form costs fit.

## Addendum A (2026-10-16, after the Tier 0, BEFORE the clone) — R257
Tier 0 (`evidence/sp_k/sp_k4b_t0.txt`): ex-2020/21 BIC record −669.20, composite −669.27, O-only −667.49; the record EC 0.07 has LR 2.79 (record) and 1.44
(composite). The principal ruled R257: clone-test the composite target, the PF leg first. Build `apply_SP_K4b.py`: the live target
`AU_IB_NM_TARGET_tmp = AU_IB_NM_O + sigma_nm_w*AU_RKB_GAP(-1)` becomes `AU_IB_NM_O + au_binv_hat_w*AU_IB_NM_HAT` — the block's own composite, the
object the PAC expectation forecasts (the error correction reads TARGET(−1), i.e. HAT(−1)). Clone `tools/sp_k4b_clone.sh` bars: pilot ALL PASS; C1 no
declaration change; P1 the joint target carries AU_IB_NM_HAT; Check RC PASS; the PF leg (W3e true, PF GATES ALL WALLS PASS, HY exhibit TIER 1 PASS) and
Check MF — a failure STOPS the chain; then the R0 knock-out control row and the mini (+eps_i, eps_pibar_au), FAIL|MOVING collected, no new row outside
the R96 family. The result goes to the principal before any live chain.
