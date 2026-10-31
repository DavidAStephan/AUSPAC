<!-- model-sha1: 0b951ee2b478e019127d9e30833159b64aea3b34 | written: 2026-11-01 -->
# PREREG IOC2: nominal closure (R397, register §1.-1101)

**Row.** Nominal market value added becomes the residual of nominal GDP: `AU_VN_NM = AU_YEN*(1 - AU_SDN_S) - AU_VN_M - AU_VN_NMK - AU_VN_DW - AU_VN_AG - AU_TLS_N`. The discrepancy SHARE `AU_SDN_S` is exogenous: data on history, on the projection the fixed point of the no-shock path at which market value added equals its price-times-volume value `AU_VN_NM_H`, so the no-shock path does not move. The difference is the market margin `AU_MARGIN_NM`. Wages, prices and the real rate keep reading the host price `AU_P_QNM_L`. History keeps its data discrepancy.

**Tier 0** (`tools/ioc2_t0.m`, evidence `evidence/ioc2_t0.txt`): the share holds to 3e-14 pp on seven arms; GDP, consumption, unemployment and CPI inflation move only in the third or fourth decimal, most on the permanent arms.

**Declarations (C1).** var + AU_VN_NM_H, AU_MARGIN_NM; varexo + AU_SDN_S; parameters unchanged.

**Bars, set before the run.**
1. Row screen PASS, W3e TRUE on the standing 1e-2 bar.
2. Launch: YUP within 1e-5 of the record's, because the no-shock path must not move.
3. Check IOA S5: the discrepancy share's deviation stays inside 1e-10 pp on every arm.
4. Landing battery: NO KILL. A new D0 row is a stop for the principal.
5. Landing examples WALLS PASS, sentinel clean.

**Stated limits.** The share path is calibrated at recalibration on the launch and model of record: a baseline at another launch date holds the launch share and says so. A forecast baseline in another `res_carry` mode carries a small no-shock margin.
