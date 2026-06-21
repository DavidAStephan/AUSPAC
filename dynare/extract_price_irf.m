% extract_price_irf.m — monetary (100bp eps_i) inflation IRFs, correctly scaled, per regime.
% Regime via env REG (0/1/2). Scaling matches check_bk: sc = 0.25/std(eps_i) (100bp annual = 0.25%/q).
% RATE-class vars (pi_*, i_au) are already in PERCENT/quarter -> scale x sc only.
% FRACTION-class vars (yhat_au) -> x sc x 100 (cross-check vs check_bk -0.44%).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
reg = getenv('REG'); if isempty(reg), reg = '2'; end
dynare(['au_pac.mod'], ['-DREGIME=' reg], 'nograph', 'noclearall')

stdv = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'), strcmp(M_.exo_names,'eps_i')));
sc = 0.25/stdv;   % 1-std IRF -> 100bp annual cash-rate shock

% rate-class (percent/quarter): inflation + cash rate
rate_v = {'pi_au','pi_c','piQ','pi_Q_m','pi_Q_dw','pi_w','pi_au_trim','pi_au_trad','pi_au_nontrad','i_au'};
rate_l = {'CPI pi_au','C-defl pi_c','VA-defl piQ','VA mining','VA dwell','wage pi_w','trimmed CPI','tradeable','nontradeable','cash i_au'};

fprintf('\n================ 100bp eps_i, REGIME=%s, std(eps_i)=%.4f, sc=%.3f ================\n', reg, stdv, sc);
fprintf('RATE-class (percent): q-peak = quarterly%%, annual = x4, cumPL = price-level%% (Sigma pi)\n');
fprintf('%-14s %10s %6s %10s %10s %12s\n','variable','qpeak%/q','@Q','annual%','Q12%/q','cumPL%');
for k=1:numel(rate_v)
  f=[rate_v{k} '_eps_i']; if ~isfield(oo_.irfs,f), fprintf('%-14s (no IRF)\n',rate_l{k}); continue; end
  v = oo_.irfs.(f)*sc;                       % percent/quarter, 100bp-scaled
  [~,ip]=max(abs(v)); fprintf('%-14s %10.4f %6d %10.4f %10.4f %12.4f\n', rate_l{k}, v(ip), ip, v(ip)*4, v(min(12,end)), sum(v));
end
% fraction-class cross-check
yv = oo_.irfs.yhat_au_eps_i*sc*100; [~,iy]=max(abs(yv));
fprintf('%-14s %10.4f %6d   (fraction-class x100; cross-check vs check_bk)\n','GDP gap yhat', yv(iy), iy);
fprintf('SHOCK: 100bp annual cash rate (0.25%%/q). pi_ss_au=0.625%%/q (~2.5%%/yr). annual = qtr x4.\n');
