function diag_pv_u_scale(mode)
% diag_pv_u_scale.m -- companion-implied lambda = slope(pv_u_gap on u_gap); kappa_w = 34.32/lambda.
%
% Two estimators, both computed every run:
%   LEGACY (Monte-Carlo, T=30000, rng(7)) -- kept for continuity; prints the original
%     'SCALE lambda=...' line unchanged. ~0.706% relative sampling sd across seeds (see
%     research/model_build/ll_production/long_horizon_2026-07-25/A2_kappa_w_regime2_design.md C3) -- NOT suitable for a
%     commit-time drift gate.
%   EXACT (stationary-covariance / Lyapunov-doubling) -- deterministic to machine precision.
%     Prints 'LAMBDA_EXACT = ...' unconditionally; this is the line
%     archive/aux/check_tier3_sync.sh Leg D parses.
%
% mode:
%   ''        (default) -- run both estimators, print both, do not touch the cache file.
%   '--cache' -- also (re)write archive/aux/kappa_w_lambda_cache.txt from the exact result.
%
% Usage:
%   matlab -sd archive/aux -batch "diag_pv_u_scale"            % legacy MC + exact, no cache write
%   matlab -sd archive/aux -batch "diag_pv_u_scale('--cache')" % also (re)writes the cache file

if nargin < 1, mode = ''; end

global M_ options_ oo_

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare aux_consumption.mod nograph nolog
[A0,~,AR,~] = get_companion_matrix('esat_consumption','var');
names = cellfun(@(x) strtrim(char(x)), M_.var.esat_consumption.list_of_variables_in_companion_var, 'UniformOutput', false);
k = numel(names); if ndims(AR)==3, AR1=AR(:,:,1); else, AR1=AR; end
if isempty(A0), A0=eye(k); end
Phi = A0(1:k,1:k)\AR1(1:k,1:k);
beta_w = 0.98; wt = 0.02;
iu = find(strcmp(names,'u_gap'));
eu = zeros(1,k); eu(iu) = 1;
h = wt * eu * ((eye(k) - beta_w*Phi) \ Phi);

sd = containers.Map({'yhat_nm','q_m_gap','yhat_dw_gap','yhat_us','i_gap','pi_au_gap'}, ...
                    [0.005356, 0.01797, 0.00239, 0.011118, 0.1105, 0.4867]);

% ================= legacy Monte-Carlo path (unchanged) =================
% direct companion simulation with LIVE-model shock stds on own-state rows
T = 30000; x = zeros(k,1); U = zeros(T,1); PV = zeros(T,1);
rng(7);
for t = 1:T
    e = zeros(k,1);
    for nm = keys(sd), j = find(strcmp(names, nm{1})); if ~isempty(j), e(j) = sd(nm{1})*randn; end, end
    PV(t) = h * x;              % pv_t uses x_{t-1}
    x = Phi*x + e;
    U(t) = x(iu);
end
Uc = U(200:end); PVc = [PV(201:end); h*x];
b = [ones(size(Uc)) Uc] \ PVc;
fprintf('SCALE lambda=%.4f corr=%.3f -> kappa_w = 34.32/lambda = %.1f\n', b(2), corr(Uc,PVc), 34.32/b(2));

% ================= exact / Lyapunov path =================
% Companion x_t = Phi*x_{t-1} + e_t, e_t ~ (0,S), S diagonal (six own-state stds). The script's
% pairing is PV(t) = h*x_{t-1}, U(t) = x_t(iu), i.e. it regresses h*x_t on e_u'*x_t, contemporaneous.
% With Sx solving the discrete Lyapunov equation Sx = Phi*Sx*Phi' + S:
%   lambda_exact = (h*Sx*e_u') / (e_u*Sx*e_u')
%   corr_exact   = (h*Sx*e_u') / sqrt( (h*Sx*h') * (e_u*Sx*e_u') )
% Solved by doubling -- no Control System Toolbox / dlyap dependency (may not be licensed in a
% commit-time gate).
S = zeros(k,k);
for nm = keys(sd), j = find(strcmp(names, nm{1})); if ~isempty(j), S(j,j) = sd(nm{1})^2; end, end

Sx = S; Ak = Phi;
for it = 1:200
    Sx_new = Sx + Ak*Sx*Ak';
    Ak = Ak*Ak;
    if norm(Sx_new-Sx,'fro') <= 1e-18*max(1,norm(Sx,'fro')), Sx = Sx_new; break; end
    Sx = Sx_new;
end
resid = norm(Sx - Phi*Sx*Phi' - S,'fro')/norm(Sx,'fro');
assert(resid < 1e-12, 'Lyapunov doubling did not converge (rel resid %.3e)', resid);

lambda_exact = (h * Sx * eu') / (eu * Sx * eu');
corr_exact   = (h * Sx * eu') / sqrt( (h*Sx*h') * (eu*Sx*eu') );

fprintf('LAMBDA_EXACT = %.8f\n', lambda_exact);
fprintf('CORR_EXACT = %.6f\n', corr_exact);
kw_lit_print = read_kw_lit();
fprintf('kappa_w * lambda_exact = %.6f  (target 34.32)\n', kw_lit_print*lambda_exact);

if strcmp(mode,'--cache')
    write_cache(lambda_exact, corr_exact);
end

end

% ---- local helper: read the live kappa_w literal out of au_pac.mod (no hard-code here) ----
function kw = read_kw_lit()
mod_path = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'au_pac.mod');
lines = strsplit(fileread(mod_path), '\n');
hit = lines(~cellfun(@isempty, regexp(lines, '^kappa_w\s*=', 'once')));
assert(~isempty(hit), 'read_kw_lit: no ''^kappa_w'' line found in %s', mod_path);
tok = regexp(hit{1}, '=\s*([-0-9.eE+]+)\s*;', 'tokens', 'once');
assert(~isempty(tok), 'read_kw_lit: could not parse a numeric literal from: %s', hit{1});
kw = str2double(tok{1});
end

% ---- local helper: write archive/aux/kappa_w_lambda_cache.txt ----
function write_cache(lambda_exact, corr_exact)
kw_lit = read_kw_lit(); kw_tgt = 34.32;
kw_eff = kw_lit * lambda_exact;
kw_off = (kw_eff - kw_tgt) / kw_tgt;

fid = fopen(fullfile(fileparts(mfilename('fullpath')),'kappa_w_lambda_cache.txt'),'w');
fprintf(fid, '%% kappa_w_lambda_cache.txt -- pinned lambda baseline for the kappa_w slope-on-PV normalisation.\n');
fprintf(fid, '%% Written by: archive/aux/diag_pv_u_scale.m (exact/Lyapunov mode, --cache).\n');
fprintf(fid, '%% Read by:    archive/aux/check_tier3_sync.sh Leg D.\n');
fprintf(fid, '%% Re-pin with: matlab -sd archive/aux -batch "diag_pv_u_scale(''--cache'')"  then commit this file.\n');
fprintf(fid, '%%\n');
fprintf(fid, '%% INVARIANT GUARDED: kappa_w_literal * lambda_companion == kappa_w_effective_target (34.32),\n');
fprintf(fid, '%% where 34.32 = 0.3432 (ESAT-BVAR OLS wage-slack slope, %%/q per pp) x 100 (u_gap is FRACTION class).\n');
fprintf(fid, '%% kappa_w is a DERIVED literal: kappa_w = 34.32 / lambda_companion. If the belief companion moves\n');
fprintf(fid, '%% (rho_u_gap, okun_coeff, w_okun_*, h-pac regen, new belief states), lambda moves and the effective\n');
fprintf(fid, '%% wage-Phillips slack response changes with NO change to kappa_w. That is the hazard Leg D guards.\n\n');
fprintf(fid, 'kappa_w_literal        = %.4f;     %% au_pac.mod (grep ''^kappa_w'') -- AUTHORITATIVE, not set by this file.\n', kw_lit);
fprintf(fid, '%%                                       %% 4dp: at %%.1f this line read "417.2" for a 417.2426 literal (fixed 2026-08-11).\n');
fprintf(fid, 'kappa_w_effective_tgt  = %.2f;          %% 0.3432 OLS slope x100 (fraction-class u_gap)\n', kw_tgt);
fprintf(fid, 'lambda_companion       = %.8f;     %% EXACT stationary-covariance slope, esat_consumption companion\n', lambda_exact);
fprintf(fid, 'lambda_corr            = %.6f;       %% implied correlation at the exact covariance\n', corr_exact);
fprintf(fid, 'lambda_estimator       = exact_lyapunov; %% ''exact_lyapunov'' (deterministic) | ''mc_T30000'' (legacy, ~0.7%% rel sd)\n');
fprintf(fid, 'kappa_w_effective_now  = %.6f;      %% = kappa_w_literal * lambda_companion\n', kw_eff);
fprintf(fid, 'kappa_w_calib_offset   = %.5f;         %% relative: (kappa_w_effective_now - 34.32)/34.32\n', kw_off);
% ⚠ HISTORICAL PARAGRAPH -- FIXED AT SOURCE 2026-08-11. This block used to end with the hardcoded
% sentence "THE LITERAL STAYS 351.7", emitted verbatim on every regeneration REGARDLESS of the
% literal actually in au_pac.mod. It was already caught once (2026-08-10, register 1.-33) when the
% cache asserted 351.7 after the literal had become 416.9313 -- but only the OUTPUT was corrected,
% so rebuilding the cache on 2026-08-11 reinstated the false claim immediately. That is the
% "superseded tool that still runs is a hazard" doctrine: fix the generator, not its output.
% The paragraph is now explicitly dated as history, and every live number in it is READ, not
% asserted -- so it cannot contradict au_pac.mod again.
fprintf(fid, '\n%% LEGACY-OFFSET NOTE -- HISTORY, describing the 2026-07-04 pin. NOT a statement about the\n');
fprintf(fid, '%% CURRENT literal, which is read from au_pac.mod and reported as kappa_w_literal above.\n');
fprintf(fid, '%% kappa_w=351.7 was pinned 2026-07-04 off a Monte-Carlo lambda of\n');
fprintf(fid, '%% 0.0976 (diag_pv_u_scale.m, T=30000, rng(7)). That estimator has ~0.706%% relative sampling sd\n');
fprintf(fid, '%% (measured across seeds 7-11: 0.098249/0.098613/0.097281/0.098565/0.097200), so 0.0976 was within\n');
fprintf(fid, '%% ~1 sd of the exact value %.8f. The exact-lambda equivalent literal is\n', lambda_exact);
fprintf(fid, '%% 34.32/%.8f = %.4f.\n', lambda_exact, kw_tgt/lambda_exact);
fprintf(fid, '%% CURRENT STATE, measured at this run: kappa_w = %.4f, kappa_w_calib_offset = %.5f%%.\n', kw_lit, kw_off*100);
if abs(kw_off) < 1e-4
    fprintf(fid, '%% The literal IS the exact-lambda quotient (offset ~0), i.e. the legacy MC offset is retired.\n');
else
    fprintf(fid, '%% The literal is NOT the exact-lambda quotient -- a calibration offset is being carried.\n');
    fprintf(fid, '%% If that was not a deliberate ACCEPT decision, Leg D will say so on the next run.\n');
end
fprintf(fid, '%% Re-pinning kappa_w is a HUMAN decision, not a gate action.\n');
fprintf(fid, '\n%% ================= REGIME NOTE (measured 2026-07-25, diag_pv_u_scale_regime.m) =================\n');
fprintf(fid, '%% lambda_companion above is a BELIEF-INTERNAL object (belief PV / belief u). The belief VAR is\n');
fprintf(fid, '%% insulated, so it is IDENTICAL under REGIME 0/1/2 -- Leg D is regime-invariant by construction and\n');
fprintf(fid, '%% guards the CALIBRATION BASIS, not any regime''s realised slope.\n%%\n');
fprintf(fid, '%% The live model''s realised slope IS regime-dependent. Model-level measurement (exact MA/IRF\n');
fprintf(fid, '%% covariance, MATCH6 shock set = eps_q/eps_q_m/eps_q_dw/eps_q_us/eps_i/eps_pi, H=800):\n%%\n');
fprintf(fid, '%%   REGIME=0 VAR      pv_u_gap = VAR literal      lambda_model = 0.106617   kappa_w*lambda = 37.4973\n');
fprintf(fid, '%%   REGIME=2 HYBRID   pv_u_gap = VAR literal      lambda_model = 0.121606   kappa_w*lambda = 42.7689   (+14.1%% vs R0)\n');
fprintf(fid, '%%   REGIME=1 full-MCE pv_u_gap = forward recursion lambda_model = 0.078787  kappa_w*lambda = 27.7092   (-26.1%% vs R0)\n%%\n');
fprintf(fid, '%% STRUCTURAL CORRECTION to B13 2026-07-24: REGIME=2 does NOT switch pv_u_gap forward. au_pac.mod\n');
fprintf(fid, '%% L39-58 sets PVMODE_ugap=0 for BOTH REGIME=0 and REGIME=2; only REGIME=1 sets it to 1. The R2\n');
fprintf(fid, '%% differential (+14.1%%) comes entirely from the changed live u_gap process under the forward\n');
fprintf(fid, '%% FINANCIAL jumpers, with a byte-identical pv_u_gap equation.\n%%\n');
fprintf(fid, '%% RETIRED: the closed form lambda_HYBRID = (1-beta_w)/(1-beta_w*rho_u_gap) = 0.1888 ("+94%% stronger").\n');
fprintf(fid, '%% Measured forward-branch (REGIME=1) lambda is 0.078787 -- the approximation is off by a factor 2.4\n');
fprintf(fid, '%% AND has the differential''s sign backwards (the forward regime is WEAKER, not stronger). It failed\n');
fprintf(fid, '%% because it substituted the BELIEF AR(1) rho_u_gap=0.9123 for the model-solved live u_gap process,\n');
fprintf(fid, '%% and because a univariate AR(1) PV ratio is not the OLS slope. Do not re-derive from it.\n%%\n');
fprintf(fid, '%% ADJUDICATED-KEEP (2026-07-25, research/model_build/ll_production/stages012_2026-07-25/Q3_doctrine_ruling.md): AUSPAC pins\n');
fprintf(fid, '%% transmission normalisation constants to the belief companion''s own sustained/long-run moments\n');
fprintf(fid, '%% (the agents'' forecasting model), because that is the only pinning space that is deterministic,\n');
fprintf(fid, '%% shock-mix-free, and regime-invariant; realised live-simulation moments are diagnostics whose\n');
fprintf(fid, '%% divergence is documented as a consequence, never used as a pinning target.\n%%\n');
fprintf(fid, '%% Reproduced realised REGIME=0 MATCH6 slope: 37.4973 (+9.26%% vs kappa_w*lambda_companion=34.32,\n');
fprintf(fid, '%% incl. the +0.431%% frozen legacy MC offset above). LOO shock-set band [33.53, 42.01] CONTAINS\n');
fprintf(fid, '%% 34.32. Adding the wage curve''s own shock (eps_w) gives 30.34 -- the sign of the discrepancy\n');
fprintf(fid, '%% FLIPS. A rejected fixed-point re-pin kappa_w* = 315.771717 was computed and is recorded here\n');
fprintf(fid, '%% precisely so it is NOT re-derived: the companion-space doctrine means it must not be adopted.\n');
fprintf(fid, '%% lambda_model(REGIME=0)=0.106617 vs lambda_companion=%.8f (+8.8%%) is belief-u vs live-u, not\n', lambda_exact);
fprintf(fid, '%% regime dependence. (This regime note is a 2026-07-25 measurement; the sentence here used to\n');
fprintf(fid, '%% end "kappa_w stays 351.7", another hardcoded claim about a literal this file does not set -- removed\n');
fprintf(fid, '%% 2026-08-11.) Full adjudication of record:\n');
fprintf(fid, '%% research/model_build/ll_production/stages012_2026-07-25/Q3_doctrine_ruling.md (also see A2_kappa_w_regime2_design.md).\n');
fprintf(fid, '%% ===============================================================================================\n');
fclose(fid);
fprintf('Wrote kappa_w_lambda_cache.txt (lambda_companion=%.8f, offset=%.3f%%)\n', lambda_exact, kw_off*100);
end
