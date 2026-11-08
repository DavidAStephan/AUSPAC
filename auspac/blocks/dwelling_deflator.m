% dwelling_deflator — LADDER ROW 2.3b (2026-09-03, PREREG_2_3B_A_IH_PNEW_ORDERING.md): the dwelling
% block's STEP F HISTORY (dln_ih_1, pi_Q_dw, p_Qdw_level; au_pac.mod:2816/:2539/:2541), HOISTED to
% PILOT step 7a so that prices (7c, which reads AU_PI_Q_DW in the rent term of AU_PI_AU) can run
% BEFORE the dwelling block (now 7d), which from row 2.3b reads prices' AU_P_IH_L and AU_P_C_L in its
% live target. The EQUATIONS stay in dwelling.mod (ownership and cherrypick unchanged); only the
% history moves. dwelling.m rebuilds the same three series and ASSERTS them identical to 1e-12
% (control 2.3b-C2), so a coefficient changed in one place and not the other is caught.
% Inputs: step-1 data only (AU_IH, AU_PIW_GAP from build_dbase.m); the two law parameters are ESTIMATED here since ROW DW-E (R419; the
% ported pprod values are read only as the comparator). Runs with CWD = auspac/blocks/.
dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
rho_pdw   = pprod('rho_pdw');
phi_w_pdw = pprod('phi_w_pdw');
ih_l  = log(dbase.AU_IH.data);
d_ih  = [NaN; 100*diff(ih_l)];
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
dw_mk = pdw_market(dbase, pprod);   % ROW R426 (ruling R426, register §1.-1157): the market VA price's detrended inflation on history
[pq, pl, h2b_res_dw] = h2b_dwelling_overlay(pq, pl, pw, rho_pdw, phi_w_pdw, d0, d1, dbase, dw_mk);   % ROW SP.H2b: the data overlay
% ⭐ ROW DW-E (ruling R419, register §1.-1148): rho / phi ESTIMATED on the series the overlay just put in pq (pdw_ols.m: OLS with a constant, NW(4)); the overlay is re-run
% on the estimates, which leaves pq / pl unchanged (they are data) and re-derives the residual. [superseded 2026-11-07, ROW DW-E] the ported
% pprod values 0.6848 / 0.0967 (about 3.4 se from the dd estimate, PREREG_ISB Addendum L).
% RULING R420 (register §1.-1149): phi IMPOSED at 0, rho re-estimated with it fixed. [superseded 2026-11-07, R420] pdw_ols(pq, pw, d0, d1), phi estimated -0.0757 (t -2.01).
dwe_rho0 = rho_pdw; dwe_phi0 = phi_w_pdw; [rho_pdw, phi_w_pdw, dwe_st] = pdw_ols(pq - dw_mk, pw, d0, d1, 'phi0');   % ROW R426 (ruling R426, register §1.-1157): on the RELATIVE series (dwelling minus market detrended inflation)
fprintf('dwelling_deflator ROW DW-E (R420: phi IMPOSED 0; unrestricted phi %.4f, NW t %.2f): rho %.4f (NW t %.2f) phi %.4f const %+.4f, n %d, %s..%s, residual sd %.3f %%/q; ported %.4f / %.4f\n', dwe_st.u.b(3), dwe_st.u.t(3), rho_pdw, dwe_st.t(2), phi_w_pdw, dwe_st.b(1), dwe_st.n, char(dbase.dates(dwe_st.first)), char(dbase.dates(dwe_st.last)), dwe_st.sd, dwe_rho0, dwe_phi0);
[pq, pl, h2b_res_dw] = h2b_dwelling_overlay(pq, pl, pw, rho_pdw, phi_w_pdw, d0, d1, dbase, dw_mk);   % ROW DW-E (ruling R419, register §1.-1148): the residual on the estimates
dbase.AU_PI_Q_DW     = dseries(pq, dbase.dates(1), 'AU_PI_Q_DW');
dbase.AU_P_QDW_LEVEL = dseries(pl, dbase.dates(1), 'AU_P_QDW_LEVEL');
dbase.res_AU_PI_Q_DW = dseries(h2b_res_dw, dbase.dates(1), 'res_AU_PI_Q_DW');   % ROW SP.H2b: data minus the law
assert(std(pq(isfinite(pq))) > 1e-10, 'dwelling_deflator: AU_PI_Q_DW has no variation — the pi_w_gap leg is dead');
dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('dwelling_deflator (row 2.3b; R367: AU_DLN_IH_L1 deleted): AU_PI_Q_DW / AU_P_QDW_LEVEL built ahead of prices (rho_pdw %.6f, phi_w_pdw %.6f)\n', rho_pdw, phi_w_pdw);
