<!-- model-sha1: 0b94a2132b132c7b086a3a21e0db281b89e0f399 | repo-head: 5b5ca0cf | written: 2026-10-27 -->
# PREREG SP.DY2b — Tier 0: household financial wealth revalued on the cost of equity (principal's order after R345, register §1.-1029)

Written before any run. Scope: SCOPE_SP_DY2_WEALTH.md. **Part A — the estimate (`tools/sp_dy2b_est.m`, no model change):** on the history the fiscal block
builds (dbase_updated after the pilot: AU_FWSTOCK_GAP = the RBA/ABS financial-wealth HP gap since SP.M1a, AU_S_H_GAP the saving-gap history, AU_Y_GAP,
AU_I_GAP, AU_I_COE_GAP), the dependent variable y_t = FW_t − (1 − θ_fw)·FW_{t−1} − s_fw·S_H_{t−1} (θ_fw, s_fw structural, held), on the block's window.
Regressions (OLS, classical s.e.): (1) y = α_y·Y_GAP(−1) + α_i·I_GAP(−1)/100 (the record's form, both free); (2) y = α_y·Y_GAP(−1) + α_c·I_COE_GAP(−1)/100;
(3) both rate legs together. Reported: each coefficient's t against 0 and against the record's anchors (α_y 0.10, α_i −0.675), R², residual s.e.
**C0:** with α_y = 0.10 and α_i = −0.675 imposed, the residual computed here equals the block's stored res_AU_FW to 1e-10 on the window (same frame).
**Bar for Part B:** α_c negative with |t| ≥ 2 AND (2) fits at least as well as (1) (residual s.e. ≤ (1)'s); otherwise the row stops and is disclosed.
**Part B (only if A passes):** a scratch-clone knob — the FWSTOCK law reads α_c·AU_I_COE_GAP(−1)/100 in place of the short-rate leg — on the R0
term-premium arm (GDP, consumption against FR-BDF 2026 −0.19 / −0.22) and the class monetary arm (consumption, GDP), against the control. No outcome predicted.

## Result, Part A (evidence/sp_dy2b/sp_dy2b_est.txt) — C0 PASS (1.4e-17); BAR NOT MET → the row STOPS (Part B not run), disclosed
Window 1995Q3–2026Q2, N 124. (1) the record's form: α_i −0.479 (s.e. 0.403, t −1.19; against the record's −0.675, t +0.49), α_y −0.097 (t −0.50); residual
s.e. 0.02171. (2) the cost of equity: α_c **−0.653** (s.e. 0.386, **t −1.69**), α_y −0.099; residual s.e. **0.02159** (fits slightly better). (3) both: the
legs correlate 0.94; α_c −1.59 (t −1.55), α_i +1.05 (t +0.99). Neither rate leg is identified at |t| ≥ 2 — the record's −0.675 is a calibration the data
do not reject, and the cost-of-equity form is weakly preferred (smaller residual, larger |t|) without meeting the pre-registered bar. Choosing the
cost-of-equity object anyway would be a calibration decision, the principal's, not a measured one.
