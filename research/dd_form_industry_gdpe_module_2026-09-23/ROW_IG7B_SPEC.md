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
