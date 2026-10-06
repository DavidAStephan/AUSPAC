# ROW IG7b — mining corporate cash flow from mining GOS (IG7 phase: "corporate cash flow = retained GOS (mining's AU_CF_IBM_GAP becomes GOS_m-based)")
<!-- written 2026-09-24 BEFORE the build, under "ok implement the remaining items ... skip review". Register §1.-571. -->

**Written for:** the session that builds it and the principal reading the result.

## Why
The mining investment target reads `au_ibm_cf_load·AU_CF_IBM_GAP` with `AU_CF_IBM_GAP = (1 − s_rent_m)·AU_PCOM_L`. That is production's proxy:
the commodity price, of which a share `1 − s_rent_m` accrues to reproducible capital. The income account now carries mining GOS
(`AU_GOS_M = AU_VN_M − AU_COE_M`), so the proxy can become the flow.

## The change
- **Identities:** `AU_CF_M = log(AU_GOS_M) − (AU_P_IB_L + AU_P_STAR_L + AU_PADJ_IB)/100 − AU_KM_L`. This is the mining profit rate on
  capital at investment-goods prices (log), with the actual investment deflator (PC0′'s convention).
- **`mining.mod`:** `AU_CF_IBM_GAP = (1 − au_s_rent_m)·(AU_CF_M − au_cfm_launch) + AU_CFADJ`.
  - The rent share is unchanged (production's own split of the windfall).
  - `au_cfm_launch` is `AU_CF_M` at launch.
  - `AU_CFADJ` is TIME-VARYING on history (`build_sector_layer`): the old proxy history minus the new term. So the CF history, and with it
    `mining.m`'s pilot-step-5 estimation and the target history, are UNCHANGED. It is held at launch on the projection, so the projection's
    cash flow moves with the profit rate from the proxy's launch level. The IG7a-D pattern.
- `au_ibm_cf_load` is unchanged (ported). The capital stock now feeds back: more mining capital lowers the profit rate, a self-limiting
  accumulation channel the proxy did not have. Disclosed.
- The coverage row for `cf_ibm_gap` becomes DDFORM.

## Bars (pre-registered)
- **B1:** pilot ALL PASS; history unchanged (CF history bit-identical to the proxy).
- **B2:** the calibration closes; no-shock inflation Q4–Q8 within 2.5 ± 0.5 %.
- **B3:** no-shock `AU_CF_IBM_GAP` drift |CF(Q200) − CF(Q100)| < 0.005 (fraction).
- **B4:** |ΔCF at Q200| < 0.005 on LR1, LR2 and LR4. LR4 is the nominal test: mining GOS against the actual investment deflator.
- **B5:** the mini holds its walls. The landing battery shows no new D0 failure (against the pinned rows), no lost D3 sign, D4/D5 PASS and D2′
  0 implausible — every D-row read.
- **Reported:**
  - the permanent commodity arm's mining investment path against the record (the proxy's channel);
  - the monetary cell.

## Kill clauses
B1–B5; a guard failing for a reason not named here.

## ⛔ IG7b: Tier 0 PASS, KILLED on the MINI (B5), REVERTED (patch `evidence/ig7b_reverted_mini/`, 2026-09-25)
- **Control (the record, `evidence/ig7b_t0_control.txt`):**
  - the proxy is flat on the no-shock path;
  - permanent commodity +10 % → CF +5.0, mining investment +9.95 %;
  - no monetary or LR response.
- **Built Tier 0 (`evidence/ig7b_t0_built.txt`):**

  | bar | result |
  |---|---|
  | B2 | PASS (13 passes; inflation Q4–Q8 2.33–2.48) |
  | B3 | PASS (drift Q100 → Q200 +0.0012) |
  | B4 | PASS (LR1/LR2/LR4 ΔCF at Q200 +0.000004 / +0.000004 / −0.0014) |

  - **Commodity arm:** CF +5.46 on impact (the proxy took 20 q); mining investment +7.1 % @Q4, LR +9.1 % (the capital feedback).
  - **New:** a monetary channel (mining investment −0.33 % @Q8).
  - **The no-shock baseline shifts:** CF about +0.055 above launch; YUP −0.0051 → −0.0163 (then −0.0178 after the calibration); no-shock u-gap
    peak 0.87 → 0.94.
- **Mini: FAIL**
  - HY `eps_pibar_perm` (LR4): `AU_KB_NM` +0.245 (MOVING), `AU_HH_COR` +0.051, against tol 0.05.
- **Cause, measured (`evidence/ig7b_lr4_decomp.txt`, R0, LR4 at Q200):**
  - mining nominal VA +48.85 = volume −0.12 + `AU_P_QM_L` −1.03 + `AU_PTREND_L` **+50.00** (the TARGET cumulation);
  - the actual domestic price level +49.33 (VA deflator and investment deflator alike);
  - mining's price level sits 0.36 % below the actual level, so the mining profit rate falls 0.27 % permanently, and HY amplifies it into
    business capital and consumption.
  - It is PC0′'s convention class, one level down: `AU_VN_M` values mining output on the target trend, not the actual price level.
  - **Prerequisite:** mining nominal VA on the actual-price convention, a principal-level choice (the mining price's nominal anchor: the
    domestic actual trend, or the exchange rate and foreign prices). Then IG7b is re-measured on the same bars.

## ⚖ Re-land with PM0 (the principal: "implement your recommended decisions", 2026-09-25) — built together, same bars
- **Tier 0 (`evidence/ig7b_t0_built_pm0.txt`):** B2, B3, B4 and B5 PASS.
- **LR4 at Q200:** ΔCF ×100 −0.0058 (IG7b alone −0.135); Δ mining investment −0.013 % (IG7b alone −0.27 %).
- **Commodity arm:** CF +5.46 on impact, mining investment +9.13 % long run.
- **Monetary arm:** mining investment −0.32 % @Q8.

### ⛔ PM0 + IG7b on L133A: TWO KILLS, REVERTED (patch `evidence/ig7b_reverted_L133A/pm0_ig7b.patch`)
- **Before the battery:** calibration YUP −0.0180; mini 288/0/0 (IG7b's earlier HY LR4 failure is gone: PM0 works).
- **D0:** 1 NEW, `LR3/eps_pibar_au/MCE/AU_KB_NM` −0.075, MOVING (the R83 slow-mode family; R83 pinned the HY cell, not this MCE one). 2 cells
  HEALED (`LR3/eps_pibar_au/MCE/AU_IG`, `AU_YER`).
- **D5:** PF wall **W2** (MCE jumper reversion) NEW FAILURE on `PE_MCE_AU_IB_M`, late/peak ratio 1.375e-2 against the 1e-2 wall. In the record
  that state was at 0: mining investment never responded to a monetary shock.
- D1–D4 PASS; D3 15 standing, 0 lost. Check Z 49 → 56 (a disclosure ratchet).
- **`[inferred]` Both kills are the new MINING CAPITAL FEEDBACK:**
  - the profit rate has mining capital in its denominator;
  - mining capital adjusts slowly;
  - so the cash flow, and with it the MCE mining expectation and non-mining business capital through the joint, carries a slow mode.
- **Next design, for the principal:** mining profits against the mining CAPACITY TREND (`AU_QM_TREND`) instead of the capital stock. That
  removes the stock feedback and keeps the commodity and monetary channels. Or accept the slow mode with W2 and the D0 row pinned (an
  R83-style ruling on a correctness wall).

## ⚖ ROW IG7b2 (the principal: "implement your decisions", 2026-09-25; register §1.-574) — PRE-REGISTERED BEFORE THE BUILD
- **The cash flow becomes UNIT PROFIT:** `AU_CF_M = log(AU_GOS_M) − log(AU_Q_M) − (AU_P_IB_L + AU_P_STAR_L + AU_PADJ_IB)/100`, mining gross operating
  surplus per unit of mining output at investment-goods prices.
- **Why not the capacity trend (§1.-573's suggestion):** `AU_QM_TREND` is exogenous. Under LR2 (efficiency +1 %) mining GOS scales up while the
  trend does not, so the cash flow would rise permanently and fail B4 by construction. Unit profit is scale-free (LR1/LR2 neutral), has no
  capital denominator (no slow stock feedback), and with PM0 is nominally homogeneous (LR4). It keeps the commodity channel (the mining VA
  price) and the wage channel (the profit margin).
- **Unchanged:** `AU_CF_IBM_GAP = (1 − s_rent)·AU_CF_M + AU_CFADJ` (the history stays the proxy); PM0 built with it.
- **Bars:** B1–B5 as above, and additionally **B6** — the landing battery shows no PF W2 failure and no new D0 row: the two kills of L133A, read
  explicitly.

### ⛔ IG7b2 (unit profit) + PM0 on L134A: KILLED, REVERTED (patch `evidence/ig7b2_reverted_L134A/`) — IG7b CLOSES NEGATIVE (recommended)
- **Tier 0** (`evidence/ig7b_t0_built_b2.txt`): all bars PASS.
  - LR1/LR2 cash flow within 0.001 (mining investment scales +1 %); LR4 −0.00003; no drift.
  - Monetary: mining investment −0.33 % @Q8.
  - Commodity +10 % permanent: CF +6.86 long run (proxy +5.0), mining investment +13.7 % (record +9.95), through the mining VA price leverage.
- **Mini:** 288/0/0.
- **L134A:**
  - **D0** 2 NEW: `LR3/eps_pibar_au/MCE/AU_KB_NM` −0.057 MOVING, `LR3/eps_pibar_au/R0/AU_YER` −0.011 MOVING.
  - **D5:** PF **W2** (`PE_MCE_AU_IB_M` ratio 1.6e-2 vs 1e-2) and **W3e** (the IB_NM and N_MKT expectation drifts) NEW.
  - **D2′:** 1 implausible, R0 `eps_tot_perm/policy_rate` +0.41 pp, 3.4× the far edge (the stronger commodity channel).
  - D3 REGAINED R0 `eps_tot_perm/dwelling_investment`.
- **Conclusion:** removing the capital denominator did NOT remove W2. `[inferred]` The slow mode is mining investment responding to MONETARY
  shocks at all, a channel production's commodity-only proxy does not have. The MCE mining expectation reverts too slowly for W2's late-window
  test. Two specifications failed on the same wall.
- **Recommendation:** close IG7b NEGATIVE; keep production's commodity-only cash-flow proxy. The alternative is an R83-style ruling pinning W2's
  mining state and the slow rows.
- **PM0 continues** with IG7c2: mining nominal VA feeds IG7c2's distributable base, so its LR4 homogeneity matters there.

## ⚖ R87 — IG7b CLOSED NEGATIVE (the principal, 2026-09-25; register §1.-577)
- **The ruling:** the mining cash flow stays production's commodity-only proxy `AU_CF_IBM_GAP = (1 − s_rent_m)·AU_PCOM_L`. The coverage row's PORT is final.
- **Not taken:** pinning W2's mining state. W2 is a correctness wall.
- **Evidence kept:** `apply_IG7B.py` and `apply_IG7B2.py` with their patches. They are not to be re-applied without a new ruling.
- **Verification (the principal: "just the small one"):** the mini on the model of record 12468d041339 gave ALL WALLS PASS, 288/0/0 (`evidence/r87_mini_lr_neutrality_report.txt`). No landing battery was run, because the model did not change.
