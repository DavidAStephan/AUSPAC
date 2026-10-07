% dp4_tier0 -- DP4 (R141, WORKFLOW_DEPLOYMENT_DECISIONS.md): Tier 0 of the rebase mode 'D' on the backward model, no build and no edit of
% auspac_baseline.m. Mode 'D' adds D * rho_N.^(1:T) to res_AU_N_O on the projection (res_AU_N_O enters AU_N_O and hence AU_N_TARGET 1:1,
% consumption_joint.mod), D = the launch-window (12 q) mean of log(AU_N_MKT) - AU_N_TARGET on the dbase history -- mode 'T''s own formula --
% and rho_N READ from evidence/dp4/rho_n.txt (the RHO_N= line written by tools/dp4_rho_n.py). Emulated here by adding the same term to the
% baseline innovations auspac_baseline returns. Reports, no-shock (R0, T 200): the u-gap and Y-gap paths with and without the carry, their
% peaks, Q1 and terminal values; the projection's Q1 distance of the host from its target; and eps_i / eps_g differenced u and GDP peaks
% with and without the carry (the IRF arms move only through the baseline's nonlinearity). Disclosure / prediction source, never a STOP.
repo = pwd; root = fullfile(repo, 'auspac');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model'));
ev = fullfile(repo, 'research', 'model_build/programmes/dd_form_deployment_decisions_2026-09-28', 'evidence', 'dp4');
tk = regexp(fileread(fullfile(ev, 'rho_n.txt')), 'RHO_N=([0-9.]+)', 'tokens', 'once'); rho = str2double(tk{1});
out = fullfile(ev, 'tier0.txt');
ctab = fileread(fullfile(root, 'probes', 'class_table_report.txt'));
tg = regexp(ctab, 'ARM eps_g\s+kind=res\s+exo=\{res_AU_G\} impulse=([0-9.eE+-]+)', 'tokens', 'once'); gimp = str2double(tg{1});
db = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
cd(fullfile(root, 'model')); global M_ options_ oo_ %#ok<GVMIS>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid)); rep = @(varargin) fprintf(fid, varargin{:});
T = 200; Q = [1 2 4 6 8 12 20 40 100 200];
[init, innov0, exon, last] = auspac_baseline(T); rs = (last+1):(last+T);
w = (last - 11):last; dist = log(db.AU_N_MKT(w).data) - db.AU_N_TARGET(w).data; nfin = sum(isfinite(dist)); D = mean(dist, 'omitnan');   % auspac_baseline's mode T takes mean() over the same window; a NaN there would be its own defect -- counted and printed
dist = dist(isfinite(dist));
rep('dp4_tier0 | %s | model %s | rho_N %.6f (READ) | D (12-q launch-window mean of log N_MKT - N_TARGET) %+.6f | launch-quarter distance %+.6f | finite quarters in window %d | launch %s\n', ...
    char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), strtrim(evalc('system(''git hash-object consumption_joint.mod'');')), rho, D, dist(end), nfin, char(last));
jr = find(strcmp(exon, 'res_AU_N_O'));
X0 = innov0.data; X1 = X0; X1(:, jr) = X1(:, jr) + D*rho.^(1:T)';
s0 = simul_backward_model(init, T, innov0); s1 = simul_backward_model(init, T, dseries(X1, last+1, exon));
rep('\n==== no-shock paths (R0)\n  %-40s%s\n', 'quarter', sprintf('%9s', strcat('Q', string(Q))));
for c = {{'record (no carry)', s0}, {'mode D carry', s1}}
    s = c{1}{2}; u = s.AU_U_GAP(rs).data; y = 100*s.AU_Y_GAP(rs).data; dn = s.AU_N_TARGET(rs).data - log(s.AU_N_MKT(rs).data);
    rep('  %s\n', c{1}{1});
    rep('    %-38s%s\n', 'u-gap pp', sprintf('%+9.4f', u(Q))); rep('    %-38s%s\n', 'Y-gap %', sprintf('%+9.4f', y(Q)));
    rep('    %-38s%s\n', 'N_TARGET - log N_MKT (log pts)', sprintf('%+9.4f', dn(Q)));
    [~, iu] = max(abs(u(1:40))); [~, iy] = max(abs(y));
    rep('    u-gap argmax Q1-40 %+.4f @Q%d | max |Y-gap| %.4f @Q%d | terminal u %+.5f Y %+.5f\n', u(iu), iu, abs(y(iy)), iy, u(end), y(end));
end
rep('  Q1 100*dlog AU_YER (carry - record) %+.6f %% | Q200 %+.6f %%\n', 100*(log(s1.AU_YER(rs(1)).data) - log(s0.AU_YER(rs(1)).data)), ...
    100*(log(s1.AU_YER(rs(end)).data) - log(s0.AU_YER(rs(end)).data)));
% ---- IRF arms, differenced against each case's own no-shock path
ji = find(strcmp(exon, 'res_AU_I_GAP')); jp = find(strcmp(exon, 'res_bs_i_gap')); jg = find(strcmp(exon, 'res_AU_G'));
rep('\n==== IRF arms (differenced), with and without the carry\n');
for c = {{'record', X0, s0}, {'mode D', X1, s1}}
    Xb = c{1}{2}; b = c{1}{3};
    Xi = Xb; Xi(1, [ji jp]) = Xi(1, [ji jp]) + 0.25; si = simul_backward_model(init, T, dseries(Xi, last+1, exon));
    Xg = Xb; Xg(1, jg) = Xg(1, jg) + gimp; sg = simul_backward_model(init, T, dseries(Xg, last+1, exon));
    for a = {{'eps_i', si}, {'eps_g', sg}}
        s = a{1}{2}; u = s.AU_U_GAP(rs).data - b.AU_U_GAP(rs).data; y = 100*(log(s.AU_YER(rs).data) - log(b.AU_YER(rs).data));
        [~, iu] = max(abs(u(1:40))); [~, iy] = max(abs(y(1:40)));
        rep('  %-8s %-6s u-gap %+.4f @Q%d | GDP %+.4f @Q%d\n', c{1}{1}, a{1}{1}, u(iu), iu, y(iy), iy);
    end
end
fprintf('dp4_tier0 -> %s\n', out);
