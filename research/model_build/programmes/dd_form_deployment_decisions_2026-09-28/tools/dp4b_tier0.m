% dp4b_tier0 -- DP4b (R145, specs/SPEC_DP4b_decision_rule.md, committed before this ran): the two pre-named R141 candidates against the
% workflow's purpose test, R0, no build. Emulated on the baseline innovations (the dp4_tier0.m pattern):
%   (c) host-residual carry : res_AU_N_MKT += au_ecm_pac_n * D * rhoN.^(1:T)   rhoN = RHO_N READ from evidence/dp4/rho_n.txt (0.806394)
%   (b) target carry        : res_AU_N_O   += D * 0.913.^(1:T)                  0.913 = S2 of the same file (READ)
% D = the 12-q launch-window mean of log AU_N_MKT - AU_N_TARGET on the dbase (mode 'T''s formula). THE TEST (every leg must hold):
%   L1 max |u-gap| Q1-40 <= 0.30 pp; L2 max |Y-gap| Q1-40 <= record + 0.05 pp; L3 terminal u and Y within 0.001 of the record;
%   L4 eps_i and eps_g u-gap peaks (differenced) within 0.01 of the record. Prints PASS/FAIL per leg and the RULE line.
repo = pwd; root = fullfile(repo, 'auspac');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model'));
rt = fileread(fullfile(repo, 'research', 'model_build/programmes/dd_form_deployment_decisions_2026-09-28', 'evidence', 'dp4', 'rho_n.txt'));
t1 = regexp(rt, 'RHO_N=([0-9.]+)', 'tokens', 'once'); rhoN = str2double(t1{1});
t2 = regexp(rt, 'S2 excluding 2020Q1-2021Q4\s+rho \+([0-9.]+)', 'tokens', 'once'); rhoB = round(str2double(t2{1}), 3);
out = fullfile(repo, 'research', 'model_build/programmes/dd_form_deployment_decisions_2026-09-28', 'evidence', 'dp4b', 'tier0.txt');
ctab = fileread(fullfile(root, 'probes', 'class_table_report.txt'));
tg = regexp(ctab, 'ARM eps_g\s+kind=res\s+exo=\{res_AU_G\} impulse=([0-9.eE+-]+)', 'tokens', 'once'); gimp = str2double(tg{1});
db = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
cd(fullfile(root, 'model')); global M_ options_ oo_ %#ok<GVMIS>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
ecm = M_.params(strcmp(M_.param_names, 'au_ecm_pac_n'));
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid)); rep = @(varargin) fprintf(fid, varargin{:});
T = 200; W = 40; Q = [1 2 3 4 6 8 12 20 40 200];
[init, innov0, exon, last] = auspac_baseline(T); rs = (last+1):(last+T);
w = (last - 11):last; D = mean(log(db.AU_N_MKT(w).data) - db.AU_N_TARGET(w).data);
rep('dp4b_tier0 | %s | model %s | D %+.6f | rhoN %.6f (c) | rhoB %.3f (b) | ecm %.4f\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), ...
    strtrim(evalc('system(''git hash-object consumption_joint.mod'');')), D, rhoN, rhoB, ecm);
jN = find(strcmp(exon, 'res_AU_N_MKT')); jO = find(strcmp(exon, 'res_AU_N_O'));
ji = find(strcmp(exon, 'res_AU_I_GAP')); jp = find(strcmp(exon, 'res_bs_i_gap')); jg = find(strcmp(exon, 'res_AU_G'));
X0 = innov0.data;
Xc = X0; Xc(:, jN) = Xc(:, jN) + ecm*D*rhoN.^(1:T)';
Xb = X0; Xb(:, jO) = Xb(:, jO) + D*rhoB.^(1:T)';
C = {{'record', X0}, {'(c) host-residual carry', Xc}, {'(b) target carry rho 0.913', Xb}};
S = struct();
for c = 1:numel(C)
    X = C{c}{2}; b = simul_backward_model(init, T, dseries(X, last+1, exon));
    u = b.AU_U_GAP(rs).data; y = 100*b.AU_Y_GAP(rs).data;
    Xi = X; Xi(1, [ji jp]) = Xi(1, [ji jp]) + 0.25; si = simul_backward_model(init, T, dseries(Xi, last+1, exon));
    Xg = X; Xg(1, jg) = Xg(1, jg) + gimp; sg = simul_backward_model(init, T, dseries(Xg, last+1, exon));
    ui = si.AU_U_GAP(rs).data - u; ug = sg.AU_U_GAP(rs).data - u; [~, a1] = max(abs(ui(1:W))); [~, a2] = max(abs(ug(1:W)));
    S(c).mu = max(abs(u(1:W))); S(c).my = max(abs(y(1:W))); S(c).uT = u(end); S(c).yT = y(end); S(c).ui = ui(a1); S(c).ug = ug(a2);
    rep('\n==== %s\n  u-gap pp %s\n  Y-gap %%  %s\n', C{c}{1}, sprintf('%+8.4f', u(Q)), sprintf('%+8.4f', y(Q)));
    rep('  max|u| Q1-40 %.4f | max|Y| Q1-40 %.4f | terminal u %+.5f Y %+.5f | eps_i u pk %+.4f | eps_g u pk %+.4f\n', S(c).mu, S(c).my, S(c).uT, S(c).yT, S(c).ui, S(c).ug);
end
rep('\n==== THE PURPOSE TEST (specs/SPEC_DP4b_decision_rule.md)\n');
pass = false(1, 3);
for c = 2:3
    L1 = S(c).mu <= 0.30; L2 = S(c).my <= S(1).my + 0.05; L3 = abs(S(c).uT - S(1).uT) <= 0.001 && abs(S(c).yT - S(1).yT) <= 0.001;
    L4 = abs(S(c).ui - S(1).ui) <= 0.01 && abs(S(c).ug - S(1).ug) <= 0.01; pass(c) = L1 && L2 && L3 && L4;
    rep('  %-28s L1 %d (%.4f <= 0.30) | L2 %d (%.4f <= %.4f) | L3 %d | L4 %d (eps_i %+.4f vs %+.4f, eps_g %+.4f vs %+.4f) => %s\n', C{c}{1}, L1, S(c).mu, L2, S(c).my, ...
        S(1).my + 0.05, L3, L4, S(c).ui, S(1).ui, S(c).ug, S(1).ug, char(string(ifel(pass(c), 'PASS', 'FAIL'))));
end
if pass(2) && pass(3), if S(2).mu <= S(3).mu, pick = '(c)'; else, pick = '(b)'; end
elseif pass(2), pick = '(c)'; elseif pass(3), pick = '(b)'; else, pick = '(a) -- keep the hump, disclosed; nothing is built'; end
rep('RULE: %s\n', pick);
fprintf('dp4b_tier0 -> %s\n', out);
function v = ifel(c, a, b), if c, v = a; else, v = b; end, end
