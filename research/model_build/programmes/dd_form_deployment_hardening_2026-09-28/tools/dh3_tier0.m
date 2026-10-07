% dh3_tier0 -- DH3.1: Tier 0 of the labour-hoarding design (R133) on the backward model, no build.
% The design multiplies the live employment target's output-gap loading by (1 - theta_h). On R0 that is EXACTLY the override
% au_n_hat_y -> au_n_hat_y*(1 - theta_h) (the belief companion's minted literals are frozen; the DH3 build is LIVE-ONLY and does NOT re-mint them either, PREREG_DH3 §0 (i)).
% Arms (R0, the live rebase baseline): eps_g (res_AU_G, the class table's normalised impulse, READ from class_table_report.txt) and
% eps_i (+0.25 on res_AU_I_GAP and its belief partner). Also: the heads host decomposed term by term at theta = 0, and a DISCLOSURE-ONLY
% sensitivity to the EC speed at FR-BDF's 0.06 (wp736 Table 4.5.6) -- not a candidate change (R133 rejected speed overrides).
repo = pwd; root = fullfile(repo, 'auspac');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model'));
out = fullfile(repo, 'research', 'model_build/programmes/dd_form_deployment_hardening_2026-09-28', 'evidence', 'dh3', 'tier0.txt');
ctab = fileread(fullfile(root, 'probes', 'class_table_report.txt'));
tk = regexp(ctab, 'ARM eps_g\s+kind=res\s+exo=\{res_AU_G\} impulse=([0-9.eE+-]+)', 'tokens', 'once'); gimp = str2double(tk{1});
cd(fullfile(root, 'model')); global M_ options_ oo_ %#ok<GVMIS>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid)); rep = @(varargin) fprintf(fid, varargin{:});
rep('dh3_tier0 | %s | model %s | eps_g impulse %.9g (class table)\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), ...
    strtrim(evalc('system(''git hash-object consumption_joint.mod'');')), gimp);
ip = @(n) find(strcmp(M_.param_names, n)); P0 = M_.params;
H = 80; W = 40;
cases = {{'theta_h 0 (record)', 0, NaN}, {'theta_h 0.091 (FR-BDF implied, R133 class value)', 0.091, NaN}, ...
         {'theta_h 0.30 (sensitivity)', 0.30, NaN}, {'theta_h 0.50 (sensitivity)', 0.50, NaN}, ...
         {'DISCLOSURE: EC speed 0.06 (FR-BDF), theta 0', 0, 0.06}};
rep('\n%-50s | %-58s | %-58s\n', 'case', 'eps_g: GDP pk / u pk / N_MKT pk / rate pk / CPIyy argmax', 'eps_i: GDP pk / u pk / N_MKT pk / rate pk / CPIyy argmax');
for c = 1:numel(cases)
    M_.params = P0; cs = cases{c};
    M_.params(ip('au_n_hat_y')) = P0(ip('au_n_hat_y'))*(1 - cs{2});
    if ~isnan(cs{3}), M_.params(ip('au_ecm_pac_n')) = cs{3}; end
    [init, innov0, exon, last] = auspac_baseline(H); s0 = simul_backward_model(init, H, innov0); rs = (last+1):(last+H);
    jg = find(strcmp(exon, 'res_AU_G')); ji = find(strcmp(exon, 'res_AU_I_GAP')); jp = find(strcmp(exon, 'res_bs_i_gap'));
    Xg = innov0.data; Xg(1, jg) = Xg(1, jg) + gimp; sg = simul_backward_model(init, H, dseries(Xg, last+1, exon));
    Xi = innov0.data; Xi(1, [ji jp]) = Xi(1, [ji jp]) + 0.25; si = simul_backward_model(init, H, dseries(Xi, last+1, exon));
    txt = cell(1, 2); S = {sg, si};
    for a = 1:2
        s = S{a};
        y = 100*(log(s.AU_YER(rs).data) - log(s0.AU_YER(rs).data)); u = s.AU_U_GAP(rs).data - s0.AU_U_GAP(rs).data;
        n = 100*(log(s.AU_N_MKT(rs).data) - log(s0.AU_N_MKT(rs).data)); r = 4*(s.AU_I_AU(rs).data - s0.AU_I_AU(rs).data);
        p = movsum(s.AU_PI_AU(rs).data - s0.AU_PI_AU(rs).data, [3 0]);
        pk = @(v) v(find(abs(v(1:W)) == max(abs(v(1:W))), 1)); at = @(v) find(abs(v(1:W)) == max(abs(v(1:W))), 1);
        txt{a} = sprintf('%+.3f@%d %+.3f@%d %+.3f@%d %+.3f@%d %+.4f@%d', pk(y), at(y), pk(u), at(u), pk(n), at(n), pk(r), at(r), pk(p), at(p));
        if c == 1 && a == 1, S0g = s; B0 = s0; RS = rs; end
    end
    rep('%-50s | %-58s | %-58s\n', cs{1}, txt{1}, txt{2});
end
% ---- the heads host decomposed at theta = 0 on eps_g (deviation from the no-shock path, each term's per-quarter contribution x100)
M_.params = P0; s = S0g; s0 = B0; rs = RS; pv = @(n) P0(ip(n)); d = @(v) s.(v)(rs).data - s0.(v)(rs).data;
dl = @(v, k) [zeros(k,1); d(v)]; lag = @(x, k) [zeros(k,1); x(1:end-k)];
lnm = log(s.AU_N_MKT(rs).data) - log(s0.AU_N_MKT(rs).data); dlnm = [lnm(1); diff(lnm)];
T = {'EC: ecm*(target(-1) - n(-1))', 100*pv('au_ecm_pac_n')*(lag(d('AU_N_TARGET'), 1) - lag(lnm, 1)); ...
     'own lag L1', 100*pv('au_n_pac_L1')*lag(dlnm, 1); ...
     'lags L2+L3', 100*(pv('au_n_pac_L2')*d('AU_DLN_N2') + pv('au_n_pac_L3')*lag(d('AU_DLN_N2'), 1)); ...
     'pe_n_o (target trend expectation)', 100*d('pe_n_o'); ...
     'au_n_hat_w*pe_n_hat (gap expectation)', 100*pv('au_n_hat_w')*d('pe_n_hat'); ...
     'GN correction', 100*pv('pac_n_component1_pac_growth_neutrality_correction')*lag([0; diff(d('AU_N_O'))], 1); ...
     'au_n_ygap_sr*YHAT_NM_DEM', 100*pv('au_n_ygap_sr')*d('AU_YHAT_NM_DEM'); ...
     'au_n_dy*dlog YER (short-run Okun)', 100*pv('au_n_dy')*diff([0; log(s.AU_YER(rs).data) - log(s0.AU_YER(rs).data)])};
Q = [1 2 3 4 6 8 12 16 20];
rep('\n==== the heads host on eps_g, theta 0: each term CUMULATED to a level contribution (%% of N_MKT)\n');
rep('  %-40s%s\n', 'quarter', sprintf('%9s', strcat('Q', string(Q))));
tot = zeros(H, 1);
for k = 1:size(T, 1), v = cumsum(T{k, 2}); tot = tot + v; rep('  %-40s%s\n', T{k, 1}, sprintf('%+9.4f', v(Q))); end
rep('  %-40s%s\n', 'SUM of terms', sprintf('%+9.4f', tot(Q)));
rep('  %-40s%s\n', '100*dlog N_MKT (actual)', sprintf('%+9.4f', 100*lnm(Q)));
dT = d('AU_N_TARGET'); dH = d('AU_N_HAT'); dG = d('AU_Y_GAP'); yv = 100*(log(s.AU_YER(rs).data) - log(s0.AU_YER(rs).data));
rep('  %-40s%s\n', 'target: 100*(N_TARGET dev)', sprintf('%+9.4f', 100*dT(Q)));
rep('  %-40s%s\n', '  of which 100*N_HAT dev', sprintf('%+9.4f', 100*dH(Q)));
rep('  %-40s%s\n', 'GDP %% dev', sprintf('%+9.4f', yv(Q)));
rep('  %-40s%s\n', 'Y_GAP x100 dev', sprintf('%+9.4f', 100*dG(Q)));
fprintf('dh3_tier0 -> %s\n', out);
