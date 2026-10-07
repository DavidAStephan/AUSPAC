% dp1_tier0 -- DP1.1 (R138, WORKFLOW_DEPLOYMENT_DECISIONS.md): Tier 0 of theta_h = 0.323 on the backward model, no build.
% The dh3_tier0.m pattern, overriding au_theta_h DIRECTLY (the parameter exists on the record since DH3) at {0.0909 record, 0.323 S3}.
% eps_g (res_AU_G, the class table's impulse, READ) and eps_i (+0.25 on res_AU_I_GAP and its belief partner): GDP, u, N_MKT, rate,
% CPI y/y peaks over Q1-40, and the u-gap decomposition of the identity
%   AU_U_GAP = 100*(1 - UBAR_EFF/100)*(1 - exp(AU_N_LEVEL - au_phi_lfp*AU_LFP_GAP)) + res
% into the heads leg (-100*dN_LEVEL) and the participation leg (+100*phi_lfp*dLFP_GAP), first order, at the u peak.
% Run: matlab -batch "addpath('research/model_build/programmes/dd_form_deployment_decisions_2026-09-28/tools'); dp1_tier0"  (CWD = repo root)
repo = pwd; root = fullfile(repo, 'auspac');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model'));
out = fullfile(repo, 'research', 'model_build/programmes/dd_form_deployment_decisions_2026-09-28', 'evidence', 'dp1', 'tier0.txt');
ctab = fileread(fullfile(root, 'probes', 'class_table_report.txt'));
tk = regexp(ctab, 'ARM eps_g\s+kind=res\s+exo=\{res_AU_G\} impulse=([0-9.eE+-]+)', 'tokens', 'once'); gimp = str2double(tk{1});
cd(fullfile(root, 'model')); global M_ options_ oo_ %#ok<GVMIS>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid)); rep = @(varargin) fprintf(fid, varargin{:});
rep('dp1_tier0 | %s | model %s | eps_g impulse %.9g (class table)\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), ...
    strtrim(evalc('system(''git hash-object consumption_joint.mod'');')), gimp);
ip = @(n) find(strcmp(M_.param_names, n)); P0 = M_.params; phi = P0(ip('au_phi_lfp'));
rep('record au_theta_h = %.6f ; au_phi_lfp = %.6f\n', P0(ip('au_theta_h')), phi);
H = 80; W = 40;
cases = {{'theta_h 0.0909 (record, R133 class value)', P0(ip('au_theta_h'))}, {'theta_h 0.3230 (R138: S3 ex-2020/21)', 0.3230}};
rep('\n%-44s | %-66s | %-66s\n', 'case', 'eps_g: GDP pk / u pk / N_MKT pk / rate pk / CPIyy argmax', 'eps_i: GDP pk / u pk / N_MKT pk / rate pk / CPIyy argmax');
DEC = {};
for c = 1:numel(cases)
    M_.params = P0; cs = cases{c}; M_.params(ip('au_theta_h')) = cs{2};
    [init, innov0, exon, last] = auspac_baseline(H); s0 = simul_backward_model(init, H, innov0); rs = (last+1):(last+H);
    jg = find(strcmp(exon, 'res_AU_G')); ji = find(strcmp(exon, 'res_AU_I_GAP')); jp = find(strcmp(exon, 'res_bs_i_gap'));
    Xg = innov0.data; Xg(1, jg) = Xg(1, jg) + gimp; sg = simul_backward_model(init, H, dseries(Xg, last+1, exon));
    Xi = innov0.data; Xi(1, [ji jp]) = Xi(1, [ji jp]) + 0.25; si = simul_backward_model(init, H, dseries(Xi, last+1, exon));
    txt = cell(1, 2); S = {sg, si}; nm = {'eps_g', 'eps_i'};
    for a = 1:2
        s = S{a};
        y = 100*(log(s.AU_YER(rs).data) - log(s0.AU_YER(rs).data)); u = s.AU_U_GAP(rs).data - s0.AU_U_GAP(rs).data;
        n = 100*(log(s.AU_N_MKT(rs).data) - log(s0.AU_N_MKT(rs).data)); r = 4*(s.AU_I_AU(rs).data - s0.AU_I_AU(rs).data);
        p = movsum(100*diff([0; log(s.AU_PQ(rs).data) - log(s0.AU_PQ(rs).data)]), [3 0]);
        at = @(v) find(abs(v(1:W)) == max(abs(v(1:W))), 1); pk = @(v) v(at(v));
        txt{a} = sprintf('%+.3f@%d %+.3f@%d %+.3f@%d %+.3f@%d %+.4f@%d', pk(y), at(y), pk(u), at(u), pk(n), at(n), pk(r), at(r), pk(p), at(p));
        q = at(u); dn = -100*(s.AU_N_LEVEL(rs(q)).data - s0.AU_N_LEVEL(rs(q)).data);
        dl = 100*phi*(s.AU_LFP_GAP(rs(q)).data - s0.AU_LFP_GAP(rs(q)).data);
        DEC{end+1} = sprintf('  %-44s %-6s u pk %+.4f @Q%-3d = heads -100*dN_LEVEL %+.4f  + participation +100*phi*dLFP_GAP %+.4f  (first order, x(1-UBAR/100) omitted; N_MKT %+.4f, N_TARGET %+.4f)', ...
            cs{1}, nm{a}, u(q), q, dn, dl, n(q), 100*(s.AU_N_TARGET(rs(q)).data - s0.AU_N_TARGET(rs(q)).data)); %#ok<AGROW>
    end
    rep('%-44s | %-66s | %-66s\n', cs{1}, txt{1}, txt{2});
end
rep('\n==== u-gap decomposition at the u peak\n'); rep('%s\n', DEC{:});
fprintf('dp1_tier0 -> %s\n', out);
