% permanent_fx_irf.m — authoritative permanent exchange-rate pass-through.
% Shocks eps_e_perm (the permanent-FX accumulator in e_level) and reports the
% @Q200 LEVEL response of each FX-bearing price level, normalised by the @Q200
% permanent move in e_level itself => the long-run pass-through coefficient.
%   import (non-energy) p_M_ne_level, energy import p_M_e_level, export p_X_level,
%   VA price pQ_level_nm, consumer price p_C_level.
% Also confirms real-neutrality: ln_Q and s_gap revert to ~0 at Q200.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod;

ev = oo_.dr.eigval; n_exp = sum(abs(ev) > 1 + 1e-9);

idx   = find(strcmp(M_.exo_names,'eps_e_perm'));
sd    = sqrt(M_.Sigma_e(idx,idx));               % 1.0 by construction
% Dynare IRFs are already scaled to a 1-std shock; e_level @Q200 = the permanent FX move.
fx = oo_.irfs.e_level_eps_e_perm;
H  = numel(fx);
fxLR = fx(H);                                     % permanent depreciation size (log pts)

prices = {'p_M_ne_level','import (non-energy)'; ...
          'p_M_e_level' ,'energy import'; ...
          'p_X_level'   ,'export'; ...
          'pQ_level_nm' ,'VA price (non-mining)'; ...
          'p_C_level'   ,'consumer'};

fid = fopen('diagnostics/permanent_fx_irf_report.txt','w');
prn = @(varargin) fprintf(fid,varargin{:}) + fprintf(varargin{:});
prn('===== Permanent exchange-rate pass-through (eps_e_perm, +1 std depreciation) =====\n');
prn('Dynare %s | BK n_exp=%d max|eig|=%.5f | IRF horizon H=%d\n', dynare_version, n_exp, max(abs(ev)), H);
prn('Permanent FX move e_level @Q200 = %.5f (normaliser)\n', fxLR);
prn('%-26s  %12s  %12s  %14s\n','price level','@Q40','@Q200','passthru@Q200');
for k = 1:size(prices,1)
    fn = [prices{k,1} '_eps_e_perm'];
    if ~isfield(oo_.irfs,fn), prn('%-26s  [missing]\n', prices{k,2}); continue; end
    x = oo_.irfs.(fn);
    prn('%-26s  %+12.5f  %+12.5f  %14.4f\n', prices{k,2}, x(40), x(H), x(H)/fxLR);
end
prn('--- real-neutrality (should revert to ~0 @Q200) ---\n');
for v = {'ln_Q','s_gap','yhat_au'}
    fn = [v{1} '_eps_e_perm'];
    if isfield(oo_.irfs,fn), x = oo_.irfs.(fn); prn('  %-10s  @Q40=%+.5f  @Q200=%+.5f\n', v{1}, x(40), x(H)); end
end
prn('================================================================================\n');
fclose(fid);
fprintf('Wrote permanent_fx_irf_report.txt\n');
type permanent_fx_irf_report.txt
