% diag_pv_u_scale_regime.m -- MODEL-LEVEL analog of diag_pv_u_scale.m.
% Measures lambda = population OLS slope of solved pv_u_gap on solved u_gap under the
% au_pac.mod decision rule, per expectation regime. Exact (MA/IRF covariance identity,
% Sigma_e diagonal) -- no simulation, no rng, no seed.
%
% WHY THIS EXISTS: diag_pv_u_scale.m is companion-internal and has NO regime -- the belief
% VAR is insulated, so Phi is identical under REGIME 0/1/2 and re-running it under a REGIME
% flag returns the same number three times. The regime dependence lives in the LIVE model:
% pv_u_gap switches branch at PVMODE_ugap (forward ONLY under REGIME=1; REGIME=2 keeps the
% VAR literal -- au_pac.mod L39-58), and the solved u_gap process differs in all 3 regimes.
%
% Run (per regime, from archive/):
%   DYN_FLAGS="-DREGIME=0" matlab -sd archive -batch "diag_pv_u_scale_regime"
%   DYN_FLAGS="-DREGIME=2" matlab -sd archive -batch "diag_pv_u_scale_regime"
%   DYN_FLAGS="-DREGIME=1" matlab -sd archive -batch "diag_pv_u_scale_regime"
% Writes/appends archive/aux/kappa_w_lambda_regime.txt (one block per regime).
% NOT part of the commit-time Tier-3 gate -- see Leg D (check_tier3_sync.sh), which guards REGIME=0 only.
%
% ADJUDICATED KEEP 2026-07-25 (research/model_build/ll_production/stages012_2026-07-25/Q3_doctrine_ruling.md): the companion-space
% pin (Leg D) is the calibration basis; the MATCH6 kappa_w*lambda printed below is a shock-mix-CONDITIONAL
% diagnostic, not a target. Reproduced REGIME=0 MATCH6 slope 37.4973; LOO shock-set band [33.53, 42.01]
% contains 34.32; adding the wage curve's own shock (eps_w) gives 30.34 (sign of the discrepancy flips).

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS'); if isempty(flags), flags = '-DREGIME=0'; end
clear oo_ M_ options_;
t0 = tic;
eval(['dynare au_pac.mod ' flags ' nograph']);   % NB: 'noprint' is a stoch_simul option, NOT a
                                                 % dynare command option -- it aborts preprocessing.
tcomp = toc(t0);

en = M_.endo_names;  if ~iscell(en),  en  = cellstr(en);  end
exn = M_.exo_names;  if ~iscell(exn), exn = cellstr(exn); end
ipv = find(strcmp(en,'pv_u_gap'));  iu = find(strcmp(en,'u_gap'));
assert(~isempty(ipv) && ~isempty(iu), 'pv_u_gap / u_gap not found in M_.endo_names');

S = M_.Sigma_e;
offd = norm(S - diag(diag(S)),'fro');
assert(offd == 0, 'Sigma_e is NOT diagonal (off-diag norm %.3e) -- the MA covariance identity below assumes it', offd);

H    = 800;      % MA truncation
TOL  = 1e-3;     % u_gap tail/peak ratio above which a shock is treated as non-decaying
MATCH6 = {'eps_q','eps_q_m','eps_q_dw','eps_q_us','eps_i','eps_pi'};
KW   = M_.params(strcmp(M_.param_names,'kappa_w'));   % au_pac.mod literal (read from the compiled model,
                                                       % READ-ONLY here, never re-pinned by this script)
TGT  = 34.32;    % invariant: 0.3432 OLS slope x100 (u_gap fraction class)

PU = cell(M_.exo_nbr,1); UU = cell(M_.exo_nbr,1); tail = nan(M_.exo_nbr,1);
for j = 1:M_.exo_nbr
    sj = sqrt(S(j,j)); if sj == 0, continue; end
    e1 = zeros(M_.exo_nbr,1); e1(j) = sj;
    y  = irf(M_, options_, oo_.dr, e1, H, 0, 1, 1);   % order 1 -> exact MA seq, declaration order
    PU{j} = y(ipv,:); UU{j} = y(iu,:);
    tail(j) = abs(y(iu,end)) / max(1e-30, max(abs(y(iu,:))));
end

sel6   = cellfun(@(n) any(strcmp(n,MATCH6)), exn(:)') & ~cellfun(@isempty, UU(:)')  ;
selst  = (tail(:)' <= TOL) & ~cellfun(@isempty, UU(:)');
selall = ~cellfun(@isempty, UU(:)');

[l6,c6]     = deal_slope(PU,UU,sel6);
[lst,cst]   = deal_slope(PU,UU,selst);
[lall,call] = deal_slope(PU,UU,selall);

% H-stability: recompute MATCH6 at H=200 and H=400 by truncating the stored MA sequences.
l6_200 = deal_slope_H(PU,UU,sel6,200);
l6_400 = deal_slope_H(PU,UU,sel6,400);

fid = fopen(fullfile('aux','kappa_w_lambda_regime.txt'),'a');
for f = [1 fid]
fprintf(f,'\n===== diag_pv_u_scale_regime  %s  (%s) =====\n', flags, datestr(now,'yyyy-mm-dd HH:MM:SS'));
fprintf(f,'compile+solve %.1f s | endo=%d exo=%d nsfwrd=%d | H=%d | Sigma_e diagonal: yes\n', ...
        tcomp, M_.endo_nbr, M_.exo_nbr, M_.nsfwrd, H);
fprintf(f,'MATCH6          lambda=%.6f  corr=%.4f  kappa_w*lambda=%.4f   [belief-space calibration basis -- model lambda NOT expected to hit this; adjudicated KEEP 2026-07-25]\n', l6, c6, KW*l6);
fprintf(f,'  H-stability   H=200 %.6f | H=400 %.6f | H=800 %.6f\n', l6_200, l6_400, l6);
fprintf(f,'STATIONARY-ALL  lambda=%.6f  corr=%.4f  kappa_w*lambda=%.4f   [SENSITIVITY]\n', lst, cst, KW*lst);
fprintf(f,'ALL             lambda=%.6f  corr=%.4f  kappa_w*lambda=%.4f   [DIAGNOSTIC ONLY -- H-divergent]\n', lall, call, KW*lall);
bad = find(tail > TOL);
fprintf(f,'NON-DECAYING u_gap IRF (tail/peak > %.0e at H=%d): %d shocks\n', TOL, H, numel(bad));
for b = bad(:)', fprintf(f,'    %-16s tail/peak=%.3e\n', exn{b}, tail(b)); end
end
fclose(fid);

% ---- local helpers ----
function [l,c] = deal_slope(PU,UU,sel)
    C=0; V=0; P=0;
    for j = find(sel), C=C+PU{j}*UU{j}'; V=V+UU{j}*UU{j}'; P=P+PU{j}*PU{j}'; end
    l = C/V; c = C/sqrt(P*V);
end
function l = deal_slope_H(PU,UU,sel,Hs)
    C=0; V=0;
    for j = find(sel), C=C+PU{j}(1:Hs)*UU{j}(1:Hs)'; V=V+UU{j}(1:Hs)*UU{j}(1:Hs)'; end
    l = C/V;
end
