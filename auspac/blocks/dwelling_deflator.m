% dwelling_deflator — LADDER ROW 2.3b (2026-09-03, PREREG_2_3B_A_IH_PNEW_ORDERING.md): the dwelling
% block's STEP F HISTORY (dln_ih_1, pi_Q_dw, p_Qdw_level; au_pac.mod:2816/:2539/:2541), HOISTED to
% PILOT step 7a so that prices (7c, which reads AU_PI_Q_DW in the rent term of AU_PI_AU) can run
% BEFORE the dwelling block (now 7d), which from row 2.3b reads prices' AU_P_IH_L and AU_P_C_L in its
% live target. The EQUATIONS stay in dwelling.mod (ownership and cherrypick unchanged); only the
% history moves. dwelling.m rebuilds the same three series and ASSERTS them identical to 1e-12
% (control 2.3b-C2), so a coefficient changed in one place and not the other is caught.
% Inputs: step-1 data only (AU_IH, AU_PIW_GAP from build_dbase.m) and two PORTED parameters read
% via pprod (no compiled model here). Runs with CWD = auspac/blocks/.
dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
rho_pdw   = pprod('rho_pdw');
phi_w_pdw = pprod('phi_w_pdw');
ih_l  = log(dbase.AU_IH.data);
d_ih  = [NaN; 100*diff(ih_l)];
dbase.AU_DLN_IH_L1 = dseries([NaN; d_ih(1:end-1)], dbase.dates(1), 'AU_DLN_IH_L1');
pw   = dbase.AU_PIW_GAP.data;
nT_d = dbase.nobs;
pq   = nan(nT_d,1); pl = nan(nT_d,1);
okd  = find(isfinite(pw)); d0 = okd(1); d1 = okd(end);
pq(d0-1+(d0==1)) = 0; pl(d0-1+(d0==1)) = 0;
if d0 > 1, pq(d0-1) = 0; pl(d0-1) = 0; end
for t = max(d0,2):d1
    pq(t) = rho_pdw*pq(t-1) + phi_w_pdw*pw(t);
    pl(t) = pl(t-1) + pq(t);
end
[pq, pl, h2b_res_dw] = h2b_dwelling_overlay(pq, pl, pw, rho_pdw, phi_w_pdw, d0, d1, dbase);   % ROW SP.H2b: the data overlay
dbase.AU_PI_Q_DW     = dseries(pq, dbase.dates(1), 'AU_PI_Q_DW');
dbase.AU_P_QDW_LEVEL = dseries(pl, dbase.dates(1), 'AU_P_QDW_LEVEL');
dbase.res_AU_PI_Q_DW = dseries(h2b_res_dw, dbase.dates(1), 'res_AU_PI_Q_DW');   % ROW SP.H2b: data minus the law
assert(std(pq(isfinite(pq))) > 1e-10, 'dwelling_deflator: AU_PI_Q_DW has no variation — the pi_w_gap leg is dead');
dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('dwelling_deflator (row 2.3b): AU_DLN_IH_L1 / AU_PI_Q_DW / AU_P_QDW_LEVEL built ahead of prices (rho_pdw %.6f, phi_w_pdw %.6f)\n', rho_pdw, phi_w_pdw);
