function [sbar, pcdv, pcib, K] = sbar_two_part(pcb, norm, theta_com)
% sbar_two_part -- ROW RV2 (RDP review 2026-12-02, comment 85, decision D2; register 1.-1236). THE HISTORY OF THE EQUILIBRIUM REAL EXCHANGE RATE
% BUILT WITH THE MODEL'S OWN TWO-PART COMMODITY LAW, the ONE place the history formula lives (build_dbase.m, financial_anchors.m, financial.m and
% apply_review_rows.m all call it; two copies of a formula are a drift hazard, row 12.7's lesson).
%   The projection's law (consumption_joint.mod AU_S_BAR, rows AB and UF):
%       AU_S_BAR  = -100*theta_com*(AU_PCOM_BAR - norm) - 100*K.theta*AU_PCIB_L + (legs that are zero on history)
%       AU_PCIB_L = K.rho*AU_PCIB_L(-1) + (1-K.rho)*AU_PCDV_L          (the slower commodity part, a three-year half-life)
%       AU_PCDV_L = AU_PCDV_L(-1) + AU_PCOM_BAR - AU_PCOM_BAR(-1)      (the commodity trend's cumulated change)
%   [superseded: history carried the immediate part alone, -100*theta_com*(AU_PCOM_BAR - norm), with AU_PCDV_L = AU_PCIB_L = 0, so a commodity move
%   before the launch was priced at 0.214 for ever and one after it at 0.40 (R470's stated limit)]. Now AU_PCDV_L = AU_PCOM_BAR - norm on history (so its
%   law holds with a zero residual and the projection continues it), and AU_PCIB_L is its smooth from the first finite quarter (initialised at AU_PCDV_L),
%   both less one centring constant (below).
% pcb: the commodity trend's history (FRACTION log level; = AU_PCOM_L on history); norm: au_pcom_norm (its finite mean); theta_com: au_theta_rer_com.
% K: the slower part's two constants. ⚠ They are the joint's literals au_pcib_theta (row UF, R479, CALIBRATED) and au_pcib_rho (row AB, CALIBRATED);
% apply_review_rows.m ASSERTS the joint carries exactly these, so a recalibration that changes one place and not the other stops the pilot.
K = struct('theta', 0.185552, 'rho', 0.944);
pcb = pcb(:); ok = isfinite(pcb);
pcdv = NaN(size(pcb)); pcdv(ok) = pcb(ok) - norm;
pcib = NaN(size(pcb)); f = find(ok, 1);
assert(~isempty(f) && all(ok(f:find(ok, 1, 'last'))), 'sbar_two_part: the commodity trend has a gap inside its sample');
pcib(f) = pcdv(f);
for t = f+1:find(ok, 1, 'last'), pcib(t) = K.rho*pcib(t-1) + (1 - K.rho)*pcdv(t); end
% CENTRED (prices PHASE B, B-C5: AU_S_BAR's history must be mean-zero, the PPP anchor's base). The immediate part is mean-zero by au_pcom_norm; the slower
% part is centred by ONE constant c taken off BOTH states (the smooth of a constant is that constant), so AU_PCDV_L's law (in differences) still holds with a
% zero residual and AU_PCIB_L's law still holds exactly. c = the smooth's sample mean.
c = mean(pcib(ok)); pcdv = pcdv - c; pcib = pcib - c; K.c = c;
sbar = -100*theta_com*(pcb - norm) - 100*K.theta*pcib;
end
