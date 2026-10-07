% p64_hist_probe — WHICH EQUATION breaks the trend-OFF (HISTORICAL) PF leg at P64?
% Rule P64 §4(2) predicted AU_QM_TREND-as-endogenous was the cause; pass 2 made it an
% exogenous trend driver and the leg went 2.048e-03 -> Inf. So the prediction was WRONG or
% incomplete, and this measures the answer instead of guessing a second time.
% Replicates pf_phase2_probe's HISTORICAL setup exactly (trend false, res_carry none) and
% reports the worst-residual EQUATION and period, plus the trade block's own paths.
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/p64_step/p64_hist_probe.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0,'DefaultFigureVisible','off');
root = '/Users/davidstephan/Documents/AUSPAC/auspac';
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity'));
addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
cd(fullfile(root,'model'));

rep = fullfile(fileparts(mfilename('fullpath')), 'p64_hist_probe_report.txt');
fid = fopen(rep,'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('P64 HISTORICAL (trend-OFF) PF LEG — WHICH EQUATION BREAKS IT\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 200;
% ⚠ ORDER MATTERS, and getting it wrong cost this probe a run: auspac_baseline inverts
% residuals on the BACKWARD joint, so the MCE variant (whose PE_MCE_* states have no
% history) must not be the compiled model when it is called. pf_phase2_probe compiles
% consumption_joint first for exactly this reason.
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
enames = M_.endo_names; xnames = M_.exo_names; mlB = M_.maximum_lag;

% --- the two baselines, side by side -------------------------------------------------
[initL, innovL, ~, lastL] = auspac_baseline(2*T);                                       % trend ON  (live)
[initH, innovH, ~, lastH] = auspac_baseline(2*T, struct('trend', false, 'res_carry', 'none'));  % trend OFF

frep('=== 1. THE PROJECTED EXOGENOUS PATHS: does anything still drift under trend-OFF? ===\n');
frep('%-16s %14s %14s   %s\n', 'exogenous', 'trendON d/q', 'trendOFF d/q', 'flat under trend-OFF?');
WATCH = {'AU_WDR_L','AU_QM_TREND','AU_NSUP_L','AU_LSUP_L','AU_EFF_L','AU_REST_DEM','AU_G','AU_YHAT_US'};
for k = 1:numel(WATCH)
    nm = WATCH{k};
    if ~ismember(nm, innovH.name), frep('%-16s   (not an exogenous of the joint model)\n', nm); continue; end
    dL = mean(diff(innovL{nm}.data)); dH = mean(diff(innovH{nm}.data));
    frep('%-16s %14.3e %14.3e   %s\n', nm, dL, dH, string(abs(dH) < 1e-14));
end

% --- the historical solve, WITHOUT the assert, reporting the worst equation ------------
frep('\n=== 2. THE HISTORICAL SOLVE — worst RELATIVE residual, by equation ===\n');
BinitH = zeros(numel(enames), mlB);
for i = 1:numel(enames), BinitH(i,:) = initH{enames{i}}(lastH-mlB+1:lastH).data; end
XallH = zeros(2*T, numel(xnames));
for j = 1:numel(xnames), XallH(:,j) = innovH{xnames{j}}.data; end
% pf_map_auspac maps the BACKWARD model's names into the MCE variant, so the MCE variant must
% be the compiled model by now — pf_phase2_probe compiles it between the baselines and the map.
dynare('consumption_joint_mce','nopreprocessoroutput','notime');
aH = pf_map_auspac(enames, xnames, initH, lastH, BinitH, XallH, [], []);

BinitL = zeros(numel(enames), mlB);
for i = 1:numel(enames), BinitL(i,:) = initL{enames{i}}(lastL-mlB+1:lastL).data; end
XallL = zeros(2*T, numel(xnames));
for j = 1:numel(xnames), XallL(:,j) = innovL{xnames{j}}.data; end
aL = pf_map_auspac(enames, xnames, initL, lastL, BinitL, XallL, [], []);

for LEG = {{'LIVE  (trend ON )', aL}, {'HIST  (trend OFF)', aH}}
    lab = LEG{1}{1}; aa = LEG{1}{2};
    try
        [oo_leg, d_leg] = pf_solve_auspac(T, aa, struct('tolmode','relative','auxinit',true));
        frep('%s T=%d : relres %.4e on %-26s @Q%d   (absres %.3e, ok %s, %d iter)\n', ...
             lab, T, d_leg.relres, d_leg.releq, d_leg.relper, d_leg.absres, string(d_leg.ok), d_leg.iter);
        if startsWith(lab, 'HIST'), ooH = oo_leg; end
    catch ME_leg
        frep('%s T=%d : SOLVE THREW — %s\n', lab, T, ME_leg.message);
    end
end
if ~exist('ooH','var'), ooH = struct('endo_simul', nan(numel(enames), mlB+2*T)); end

% --- are the trade blocks the carrier? read their own paths off the seed solve ---------
frep('\n=== 3. THE TRADE BLOCK PATHS ON THE HISTORICAL SEED SOLVE ===\n');
gi = @(nm) find(strcmp(enames, nm), 1);
Y = ooH.endo_simul;
for nm = {'AU_X','AU_M','AU_X_O','AU_M_O','AU_IAD_L','AU_XDD','AU_QM_GAP','AU_YER','AU_HH_COR'}
    j = gi(nm{1});
    if isempty(j), frep('  %-12s NOT AN ENDOGENOUS\n', nm{1}); continue; end
    v = Y(j, :);
    frep('  %-12s Q1 %+13.6f  Q%d %+13.6f  Q%d %+13.6f   finite %s\n', ...
         nm{1}, v(mlB+1), T, v(mlB+T), 2*T, v(min(mlB+2*T, numel(v))), string(all(isfinite(v))));
end

% --- the arithmetic the amendment argued: the drift the trend-OFF target cannot supply --
frep('\n=== 4. THE EXPLICIT-DRIFT ARITHMETIC (the amendment''s §4(2) reasoning, checked) ===\n');
frep('  au_g_x/100  = %+.6f  (production g_x, an EXPLICIT constant in the ported host)\n', pval('au_g_x')/100);
frep('  au_g_m/100  = %+.6f  (production g_m, ditto)\n', pval('au_g_m')/100);
frep('  au_g_iad    = %+.6f  (the index''s own steady growth, netted in the import host)\n', pval('au_g_iad'));
frep('  Under trend-OFF the export TARGET is flat, so the host''s steady state solves\n');
frep('    0 = g_x/100 + b0_x*gap + b1_x*(0 - g_x/100)  ->  gap = %+.6f (a FINITE parking level)\n', ...
     -(pval('au_g_x')/100)*(1-pval('au_x_pac_L1'))/pval('au_ecm_pac_x'));
frep('    0 = g_m/100 + b0_m*gap + b1_m*(0 - g_m/100) - g_iad -> gap = %+.6f\n', ...
     -((pval('au_g_m')/100)*(1-pval('au_m_pac_L1')) - pval('au_g_iad'))/pval('au_ecm_pac_m'));
frep('  A finite parking level is NOT by itself a divergence — so if the leg still fails,\n');
frep('  the carrier is whatever section 2 names, not the drift constants on their own.\n');

frep('\nP64 HISTORICAL PROBE: COMPLETE\n');
fclose(fid);
type(rep);
