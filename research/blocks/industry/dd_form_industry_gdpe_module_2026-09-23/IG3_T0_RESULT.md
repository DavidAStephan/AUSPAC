# IG3-T0 — can the mining and farm inventory buffers reach GDP(E) as a BOUNDED buffer? (register §1.-542)
<!-- 2026-09-23. Tier 0, R0 backward, SCRATCH copies of the landed IG2 model (consumption_joint.mod 19d25fa24e8e, L119B), deleted after the run.
     Scripts: make_ig3t0_scratch.py, ig3t0_diag.m. Evidence: evidence/ig3t0_ig3t0{c,p,e}.txt -->

**Written for:** the principal, before IG3 is built. **Verdict: the right accounting on shocks, the wrong accounting on the no-shock path.
Neither plain wiring is a bounded buffer, so a design choice is needed.**

## What was run
Every copy adds a scratch residual `res_AU_QM_GAP`, which gives mining a supply arm like farm's. Each copy is re-calibrated (YUP, NADD, MUP),
and each arm is a one-quarter +0.01 on the sector's own residual.
- **control:** the IG2 model as landed.
- **(P) production's form** (`au_pac.mod` `ln_Q_E`/`yhat_dom`): `AU_IV_L = (AU_IV_GAP + AU_IV_M + AU_IV_AG)·exp(AU_YSTAR_L)`, on the twin's
  existing coefficients.
- **(E) exact IO buffer:** inventory = sector GVA less `au_xr·Σ_j content_j·D_j` over C, IB, IH, G, IG and X. It uses the bridge's
  `mn_*`/`ag_*` rows, with the ratio set so that the buffer is 0 at launch (the `AU_XR_TLS` idea).

## The numbers
| | no-shock buffer flow, % GDP, Q1 → Q100 → Q400 | cumulative stock at Q400, % GDP | mining arm Q1, per $: GDP / market / inventories / exports | mining arm, cumulative to Q40: market $bn (sector +2.08) | farm arm Q1: GDP / market / inventories |
|---|---|---|---|---|---|
| control | 0 | 0 | +1.00 / −0.02 / 0 / +1.12 | **−1.26** | +0.40 / −0.61 / 0 |
| (P) | +0.89 → +0.75 → +0.73 | **+119** | +1.22 / +0.20 / +0.22 / +1.12 | −1.00 | +1.20 / +0.21 / +0.78 |
| (E) | −0.16 → −0.30 → −0.31 | **−49** | +1.54 / +0.53 / +0.53 / +1.12 | **−0.14** | +1.23 / +0.24 / +0.81 |

The discrepancy is zero in every copy (IG2 holds), and every re-calibration converges. **(P)**'s calibration needs YUP −0.011, 100 times the
record's, to offset its permanent inventory flow.

## What it means
1. **(P) is rejected outright.** `au_chi_ivmcap = 1` loads mining CAPACITY, which is a level, into a flow. Inventories then accumulate for
   ever (119 % of GDP by Q400). Production carries these terms in its diagnostic `ln_Q_E` only, where no stock is ever built.
2. **(E) does what IG3 asks on shocks.** Supply moves reach GDP, and the market residual's cumulative displacement falls from 61 % of the
   mining gain to 7 %. Farm delivery at Q1 rises from 40 % to 123 %; the excess over 100 % is the export response's own non-farm content.
   The arms' stocks are bounded: they decay to 0.03 % of GDP by Q400.
3. **(E) fails on the no-shock path.** Mining capacity declines from launch (−0.62 pp of GDP, the inherited capex fall of §1.-535), while
   the IO demand for mining content does not. Nothing in the model closes that mismatch, so the buffer becomes a permanent run-down of
   −0.3 % of GDP a quarter. An inventory cannot do that; it is the drift IG1 left to IG3, now on a stock.
4. **Found on the way:** exports already respond to the mining gap on impact (+1.12 $ gross per $ of mining GVA). (E) values their mining
   content at the ALL-exports average `mn_x` 0.41, not the resource rate `mn_xres` 0.735, because the twin has one aggregate export host. That
   overstates the Q1 buffer (0.53; about 0.18 on `mn_xres`). A build needs the resource/non-resource split of the export response.

## Options (the principal's call; recommendation first)
- **E-ref: (E) with the no-shock mismatch referenced out (recommended).** The ratio `au_xr_m(t)` is a PATH, calibrated with YUP/NADD/MUP so
  that the no-shock buffer is 0 at every quarter. The inherited composition drift stays with the market residual, as P-8 and today have it;
  only SHOCK-induced mismatches become inventories, so the buffer is bounded on the no-shock path by construction. The export content uses
  the resource rate for the export response that the mining gap drives. **Before building: a Tier-0 check on a PERMANENT arm**
  (`eps_tot_perm`, which raises mining capacity), because a permanent mismatch would still accumulate a stock.
- **Farm only now, mining later.** Farm's no-shock drift is small (+0.02 pp), so its buffer may be bounded as it stands (to be measured).
  Mining's displacement stays disclosed until E-ref.
- **Defer IG3 and go to IG4** (`kappa_qh = 1`), keeping the 61 % mining displacement as a disclosure.
