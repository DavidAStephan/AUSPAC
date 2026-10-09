function comfx_impact_probe()
% comfx_impact_probe -- R204 (R199 build) step 0: the commodity->AUD IMPACT ELASTICITY measured as the data statistic names it.
% PROBE-ONLY (no .mod edit, no pin, no wall). R0, T=200, the record's data-launched baseline, auspac_simul_bw (R180 route).
% The data statistic (research/sessions_archive/session_2026-07-27/A_comfx_phaseA.md): impact response of dln TWI to dln pcom, pcom the
% REALISED US$ commodity index; tightest 0.2206 (HAC se 0.074), range 0.22-0.27 over nine spec x sample cells; appreciation-positive.
% The model's AU_PCOM_L reads AU_PCOM_BAR(-1), so a trend jump leaves the REALISED price unchanged at Q1: DB5.2's 0.174 divided the
% Q1 AUD move by the TREND jump. Three arms, each +10 %:
%   A trend      res_AU_PCOM_BAR +0.1 at Q1                                 (the class table's eps_tot_perm)
%   B realised   res_AU_PCOM_BAR +0.1 at Q1, res_AU_PCOM +0.1 at Q1 and -rho_pcom*0.1 at Q2 (AU_DPCOM = 0.1 at Q1 then 0: the
%                realised level up 10 % from Q1 and held, the trend with it -- a permanent realised move, the data's dominant case)
%   C realised-only res_AU_PCOM +0.1 at Q1 and -rho_pcom*0.1 at Q2, trend unchanged (the realised level reverts at lambda_pcom)
% Statistic per arm: el(h) = -(dAU_E_L(h)/100) / dAU_PCOM_L(h) at h = 1 (impact), and the Q1..Q4 path; CPI q/q (dAU_P_C_L) Q1..Q4;
% AU_RER_PQ_GAP and AU_E_L at Q200. CWD: auspac/model. Token: 'COMFX IMPACT PROBE: MEASURED'.
global M_ options_ %#ok<NUSED>
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'comfx_impact_probe: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root); here = fileparts(mfilename('fullpath'));
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'aux'));
out = fullfile(here, '..', 'evidence', 'db5', 'r204'); if ~isfolder(out), mkdir(out); end
T = 200;
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
rho = M_.params(strcmp(M_.param_names, 'au_rho_pcom'));
[init, innov0, exon, last] = auspac_baseline(T);
ib = find(strcmp(exon, 'res_AU_PCOM_BAR')); ip = find(strcmp(exon, 'res_AU_PCOM'));
assert(~isempty(ib) && ~isempty(ip), 'comfx_impact_probe: residuals not exogenous');
s0 = auspac_simul_bw(init, T, innov0);
arms = {'A_trend', 'B_realised_perm', 'C_realised_only'};
[~, sha] = system(sprintf('cd "%s" && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
fr = fopen(fullfile(out, 'comfx_impact_report.txt'), 'w');
fprintf(fr, 'COMFX IMPACT PROBE (R204 step 0) | model %s | %s | R0 T=%d | rho_pcom %.4f\n', strtrim(sha(1:min(12,end))), ...
        char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, rho);
fprintf(fr, 'el(h) = -(dAU_E_L/100)/dAU_PCOM_L, appreciation-positive; data impact 0.22-0.27 (tightest 0.2206, HAC se 0.074)\n\n');
fprintf(fr, '%-16s | %8s %8s %8s %8s | %8s %8s %8s %8s | %8s %8s %8s | %8s %8s | %9s %9s\n', 'arm', 'dPCOM1', 'dPCOM2', 'dPCOM4', 'dPCOM8', ...
        'el1', 'el2', 'el4', 'el8', 'dE1 %', 'dSBAR1', 'dSGAP1', 'dCPI1', 'dCPI4', 'RER200', 'E200 %');
L = M_.maximum_lag;
for a = 1:numel(arms)
    X = innov0.data;
    switch a
        case 1, X(1, ib) = X(1, ib) + 0.1;
        case 2, X(1, ib) = X(1, ib) + 0.1; X(1, ip) = X(1, ip) + 0.1; X(2, ip) = X(2, ip) - rho*0.1;
        case 3, X(1, ip) = X(1, ip) + 0.1; X(2, ip) = X(2, ip) - rho*0.1;
    end
    s1 = auspac_simul_bw(init, T, dseries(X, last+1, exon));
    d = @(v, h) s1.(v)(last+h).data - s0.(v)(last+h).data;   % quarter h of the projection (dates, as ir_probe)
    H = [1 2 4 8]; dp = arrayfun(@(h) d('AU_PCOM_L', h), H); de = arrayfun(@(h) d('AU_E_L', h), H);
    el = -(de/100) ./ dp;
    fprintf(fr, '%-16s | %8.4f %8.4f %8.4f %8.4f | %8.4f %8.4f %8.4f %8.4f | %8.4f %8.4f %8.4f | %8.4f %8.4f | %9.4f %9.4f\n', arms{a}, dp, el, ...
            de(1), d('AU_S_BAR', 1), d('AU_S_GAP', 1), d('AU_P_C_L', 1) - 0, d('AU_P_C_L', 4) - d('AU_P_C_L', 3), d('AU_RER_PQ_GAP', T), d('AU_E_L', T));
    nm = s1.name(:)'; rr = (last+1-L):(last+T); D1 = s1(rr).data; D0 = s0(rr).data;
    fd = fopen(fullfile(out, sprintf('dump_%s.csv', arms{a})), 'w'); fprintf(fd, 'h'); fprintf(fd, ',%s', nm{:}); fprintf(fd, '\n');
    fprintf(fd, ['%d', repmat(',%.17g', 1, numel(nm)), '\n'], [(-L:T-1)' + 1, D1 - D0]'); fclose(fd);
end
fprintf(fr, '\nnotes: dCPI1 is the Q1 change in log CPI level deviation (AU_P_C_L units); dCPI4 the Q4 quarterly change. Dumps: deviations, every series.\n');
fprintf(fr, 'COMFX IMPACT PROBE: MEASURED\n'); fclose(fr);
type(fullfile(out, 'comfx_impact_report.txt'));
end
