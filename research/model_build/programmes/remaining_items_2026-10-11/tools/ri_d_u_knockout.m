% ri_d_u_knockout -- ROW RI.D (diagnosis, R0): why +100 bp moves unemployment by only +0.07 pp (class 0.11..0.22, OPPOSED).
% (1) ACCOUNTING (exact, no re-equilibration): the market employment host's law
%       dlog N_MKT = ecm*(N_TARGET(-1) - log N_MKT(-1)) + L1*dlog N_MKT(-1) + L2*DLN_N2 + L3*DLN_N2(-1) + pe_n_o + gn*dN_O(-1)
%                    + hat_w*pe_n_hat + ygap_sr*YHAT_NM_DEM + dy*dlog Q_NM + res
%     each term's deviation cumulated (sum over quarters) = its contribution to the deviation of log N_MKT (identity residual printed);
%     the u-gap split: u = 100(1-UBAR/100)(1-exp(N_LEVEL - phi_lfp*LFP_GAP)) -> employment-level part vs participation part.
% (2) KNOCK-OUTS (general equilibrium, DIAGNOSIS): the eps_i cell (class impulse, belief partner fired) with one leg switched off at a time.
% Control: the record's R0 cell, +0.0683 pp read at Q10 (class_table_report.txt; auspac's own peak Q6).
% Touches no model file. CWD = auspac/model; called BY NAME with this folder on the path.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'ri_d_u_knockout: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
here = fileparts(mfilename('fullpath')); evd = fullfile(fileparts(here), 'evidence', 'ri_d'); if ~isfolder(evd), mkdir(evd); end
out = fullfile(evd, 'ri_d_u_knockout.txt'); fid = fopen(out,'w'); c = onCleanup(@() fclose(fid));
global M_ options_ %#ok<NUSED>
T = 200;
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params; pv = @(n) M_.params(strcmp(M_.param_names, n));
ctab = fileread(fullfile(root,'probes','class_table_report.txt'));
sz = str2double(regexp(ctab, '^ARM eps_i\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)', 'tokens', 'once', 'lineanchors'));
ex = {'res_AU_I_GAP','res_bs_i_gap'};
szs = str2double(regexp(ctab, '^ARM eps_s\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)', 'tokens', 'once', 'lineanchors')); exs = {'res_AU_S_GAP','res_bs_s_gap'};
mdc = java.security.MessageDigest.getInstance('SHA-1'); fm = fopen('consumption_joint.mod','r'); mdc.update(fread(fm, Inf, '*uint8')); fclose(fm);
fprintf(fid,'ri_d_u_knockout | %s | consumption_joint.mod sha1 %s | R0 | eps_i impulse %+.4g on %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), ...
        sprintf('%02x', typecast(mdc.digest(),'uint8')), sz, strjoin(ex,'+'));
Q = [1 2 3 4 6 8 10 12 16 20 30 40];
qlab = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false);
KO = { 'control (record)', {} ; ...
       'au_n_dy = 0 (GVA-growth leg)', {'au_n_dy', 0} ; ...
       'au_n_ygap_sr = 0', {'au_n_ygap_sr', 0} ; ...
       'au_n_hat_y = 0 (hat output-gap leg)', {'au_n_hat_y', 0} ; ...
       'au_n_rw = 0 (hat real-wage leg)', {'au_n_rw', 0} ; ...
       'au_alpha_lfp_u = 0 (participation)', {'au_alpha_lfp_u', 0} ; ...
       'au_phi_lfp = 0 (LFP into u)', {'au_phi_lfp', 0} ; ...
       'au_theta_h = 0 (hours share in hat)', {'au_theta_h', 0} };
for k = 1:size(KO,1)
    M_.params = P0; kv = KO{k,2};
    for j = 1:2:numel(kv), ip = find(strcmp(M_.param_names, kv{j}), 1); assert(~isempty(ip), '%s not a parameter', kv{j}); M_.params(ip) = kv{j+1}; end
    [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
    sim0 = simul_backward_model(initB, T, innov0B);
    X1 = innov0B.data; for e = 1:numel(ex), ii = find(strcmp(exonB, ex{e}), 1); X1(1,ii) = X1(1,ii) + sz; end
    s1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));
    d = @(n) s1{n}(rs).data - sim0{n}(rs).data;
    du = d('AU_U_GAP'); dy = 100*(log(s1{'AU_YER'}(rs).data) - log(sim0{'AU_YER'}(rs).data));
    assert(all(isfinite(du)), 'non-finite u path under %s', KO{k,1});
    [mx, qm] = max(abs(du(1:40)));
    fprintf(fid,'\n=== %s ===  u@Q10 %+.4f | peak %+.4f @Q%d | GDP trough %+.4f | Okun (u peak / |GDP trough|) %.3f\n', KO{k,1}, du(10), du(qm), qm, min(dy(1:40)), du(qm)/abs(min(dy(1:40))));
    % RI.F: the eps_s lobe statistic exactly as db5_6_lobes.py names it (AU_U deviation; max h1..40 > 0, min h1..40 < 0, ratio |min|/max)
    X2 = innov0B.data; for e = 1:numel(exs), ii = find(strcmp(exonB, exs{e}), 1); X2(1,ii) = X2(1,ii) + szs; end
    s2 = simul_backward_model(initB, T, dseries(X2, lastB+1, exonB)); dUs = s2{'AU_U'}(rs).data - sim0{'AU_U'}(rs).data; dUs = dUs(1:40);
    [pmax, hmax] = max(dUs); [pmin, hmin] = min(dUs); rat = NaN; if pmax > 0 && pmin < 0, rat = abs(pmin)/pmax; end
    fprintf(fid,'    eps_s lobe: first peak %+.3f @h%d, opposed %+.3f @h%d, ratio %.3f (R198a bar 0.50; record 0.747)\n', pmax, hmax, pmin, hmin, rat);
    if k > 1, continue, end
    % ---------------- the accounting, on the record only ----------------
    fprintf(fid,'%-40s', 'quarter'); fprintf(fid,'%10s', qlab{:}); fprintf(fid,'\n');
    row = @(lab, x) fprintf(fid,'%-40s%s\n', lab, sprintf('%+10.5f', x(Q)));
    nm = 100*(log(s1{'AU_N_MKT'}(rs).data) - log(sim0{'AU_N_MKT'}(rs).data));
    lagd = @(x) [0; x(1:end-1)];
    dnm = [nm(1); diff(nm)];
    ecm = pv('au_ecm_pac_n'); L1 = pv('au_n_pac_L1'); L2 = pv('au_n_pac_L2'); L3 = pv('au_n_pac_L3'); gn = pv('pac_n_component1_pac_growth_neutrality_correction');
    hw = pv('au_n_hat_w'); ys = pv('au_n_ygap_sr'); ndy = pv('au_n_dy');
    F.ec  = 100*ecm*(lagd(d('AU_N_TARGET')) - lagd(nm)/100);
    F.lag = L1*lagd(dnm); F.L23 = 100*(L2*d('AU_DLN_N2') + L3*lagd(d('AU_DLN_N2')));
    F.pe_o = 100*d('pe_n_o'); no_ = d('AU_N_O'); F.gn = 100*gn*lagd([no_(1); diff(no_)]);
    F.pe_hat = 100*hw*d('pe_n_hat'); F.ygap = 100*ys*d('AU_YHAT_NM_DEM');
    qn = 100*(log(s1{'AU_Q_NM'}(rs).data) - log(sim0{'AU_Q_NM'}(rs).data)); F.dy = ndy*[qn(1); diff(qn)];
    fn = fieldnames(F); tot = zeros(T,1);
    row('market employment, 100*dlog N_MKT (%)', nm);
    for j = 1:numel(fn), cc = cumsum(F.(fn{j})); tot = tot + cc; row(['  cum ' fn{j}], cc); end
    row('  identity residual', nm - tot);
    row('  target N_TARGET (x100)', 100*d('AU_N_TARGET')); row('    N_O (x100)', 100*d('AU_N_O')); row('    N_HAT (x100)', 100*d('AU_N_HAT'));
    row('market GVA 100*dlog Q_NM', qn); row('GDP 100*dlog YER', dy);
    nl = d('AU_N_LEVEL'); lf = d('AU_LFP_GAP'); phi = pv('au_phi_lfp');
    row('u-gap (pp)', du); row('  N_LEVEL x100', 100*nl); row('  phi_lfp*LFP_GAP x100', 100*phi*lf);
    ub = sim0{'AU_UBAR_EFF'}(rs).data; base = s1{'AU_N_LEVEL'}(rs).data - phi*s1{'AU_LFP_GAP'}(rs).data;
    row('  u part from employment (pp)', -100*(1-ub/100).*exp(base).*nl); row('  u part from participation (pp)', 100*(1-ub/100).*exp(base).*phi.*lf);
    row('total employment 100*dlog N', 100*(log(s1{'AU_N'}(rs).data) - log(sim0{'AU_N'}(rs).data)));
    row('hours gap AU_H_GAP x100', 100*d('AU_H_GAP'));
    fprintf(fid,'market share of employment at launch: %.4f\n', s1{'AU_N_MKT'}(rs(1)).data / s1{'AU_N'}(rs(1)).data);
end
fprintf(fid,'\nRI_D U KNOCKOUT: DONE\n'); fprintf('ri_d_u_knockout -> %s\n', out);
