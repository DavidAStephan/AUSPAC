function ir6_2_r145()
% ir6_2_r145 -- IR6.2 (R184) against R145's PURPOSE TEST, the legs of research/model_build/programmes/dd_form_deployment_decisions_2026-09-28/tools/dp4b_tier0.m
% (SPEC_DP4b_decision_rule.md) copied verbatim in their bars; that tool is NOT run (it writes R145's sealed evidence). R0, T = 200, no build:
%   L1 max |u-gap| Q1-40 <= 0.30 pp; L2 max |Y-gap| Q1-40 <= off + 0.05 pp; L3 terminal u and Y within 0.001 of off;
%   L4 eps_i (+0.25 on res_AU_I_GAP + res_bs_i_gap) and eps_g (the class-table impulse on res_AU_G) u-gap peaks within 0.01 of off.
% 'off' = AUSPAC_REBASE_NTGT_DECAY=0 (the pre-IR6.2 record behaviour); 'on' = the new default (unset, rho 0.9). Writes evidence/ir62/r145.txt.
% Run from the repo root (dp4b's convention).
repo = pwd; root = fullfile(repo, 'auspac'); assert(isfolder(root), 'ir6_2_r145: run from the repo root');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model'));
here = fileparts(mfilename('fullpath')); out = fullfile(here, '..', 'evidence', 'ir62', 'r145.txt');
ctab = fileread(fullfile(root, 'probes', 'class_table_report.txt'));
tg = regexp(ctab, 'ARM eps_g\s+kind=res\s+exo=\{res_AU_G\} impulse=([0-9.eE+-]+)', 'tokens', 'once'); gimp = str2double(tg{1});
cd(fullfile(root, 'model')); global M_ options_ oo_ %#ok<GVMIS,NUSED>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid)); rep = @(varargin) fprintf(fid, varargin{:});
c0 = onCleanup(@() setenv('AUSPAC_REBASE_NTGT_DECAY', ''));
T = 200; W = 40; Q = [1 2 3 4 6 8 12 20 40 200];
rep('ir6_2_r145 | %s | model %s | eps_g impulse %.6g (class table)\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), ...
    strtrim(evalc('system(''git hash-object consumption_joint.mod'');')), gimp);
C = {'off (AUSPAC_REBASE_NTGT_DECAY=0, the record)', '0'; 'on (the IR6.2 default, rho 0.9)', ''};
S = struct();
for c = 1:2
    setenv('AUSPAC_REBASE_NTGT_DECAY', C{c, 2});
    evalc('[init, innov0, exon, last] = auspac_baseline(T);'); rs = (last+1):(last+T); X = innov0.data;
    ji = find(strcmp(exon, 'res_AU_I_GAP')); jp = find(strcmp(exon, 'res_bs_i_gap')); jg = find(strcmp(exon, 'res_AU_G'));
    b = auspac_simul_bw(init, T, innov0); u = b.AU_U_GAP(rs).data; y = 100*b.AU_Y_GAP(rs).data;
    Xi = X; Xi(1, [ji jp]) = Xi(1, [ji jp]) + 0.25; si = auspac_simul_bw(init, T, dseries(Xi, last+1, exon));
    Xg = X; Xg(1, jg) = Xg(1, jg) + gimp; sg = auspac_simul_bw(init, T, dseries(Xg, last+1, exon));
    ui = si.AU_U_GAP(rs).data - u; ug = sg.AU_U_GAP(rs).data - u; [~, a1] = max(abs(ui(1:W))); [~, a2] = max(abs(ug(1:W)));
    [S(c).mu, S(c).qu] = max(abs(u(1:W))); S(c).my = max(abs(y(1:W))); S(c).uT = u(end); S(c).yT = y(end); S(c).ui = ui(a1); S(c).ug = ug(a2);
    rep('\n%s\n  u-gap (pp) at Q%s: %s\n  max|u-gap| Q1-40 %.3f pp (@Q%d, signed %+.3f) | max|Y-gap| Q1-40 %.3f pp | terminal u %+.5f Y %+.5f | eps_i u peak %+.4f | eps_g u peak %+.4f\n', ...
        C{c, 1}, mat2str(Q), sprintf('%+.3f ', u(Q)), S(c).mu, S(c).qu, u(S(c).qu), S(c).my, S(c).uT, S(c).yT, S(c).ui, S(c).ug);
end
L1 = S(2).mu <= 0.30; L2 = S(2).my <= S(1).my + 0.05; L3 = abs(S(2).uT - S(1).uT) <= 0.001 && abs(S(2).yT - S(1).yT) <= 0.001;
L4 = abs(S(2).ui - S(1).ui) <= 0.01 && abs(S(2).ug - S(1).ug) <= 0.01;
rep('\nR145 LEGS for "on" (bars verbatim from dp4b_tier0.m): L1 max|u-gap| <= 0.30: %d (%.3f; off %.3f) | L2: %d | L3: %d | L4: %d\n', L1, S(2).mu, S(1).mu, L2, L3, L4);
rep('swing WORSE than off (max|u-gap| Q1-40 larger): %d\n', S(2).mu > S(1).mu);
rep('\nIR6.2 R145: DONE\n');
end
