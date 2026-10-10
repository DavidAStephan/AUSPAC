% ri_b_rer_legs -- ROW RI.B (diagnosis, R0 first): the real exchange rate's late path decomposed into the legs of its laws.
%   RER = AU_S_GAP + AU_S_BAR (lr_probe.m's own object, percent class).
%   AU_S_GAP = rho*S(-1) + [-uip*100*PV_I_UIP] + [-tot*(PCOM_L-PCOM_BAR)] + [pi*(PI_GAP-PI_US_GAP)] + [-nfa*100*(NFA(-1)-NFA_BAR(-1))] + res
%     each bracket is a FLOW leg; its contribution to the deviation of S_GAP is the leg cumulated through the AR filter,
%     C_j(t) = rho*C_j(t-1) + leg_j(t), C_j(0) = 0, so sum_j C_j = dS_GAP exactly (printed: the identity residual).
%   AU_S_BAR = -100*theta_rer_com*(PCOM_BAR-norm) - 100*theta_feer*FEER_L  (two level legs, no filter).
%   AU_NFA_GDP = (1-theta_nfa)*NFA(-1) + TB_GAP - INC_OUT_GAP + reval*dS_GAP + res: the stock's legs cumulated through (1-theta_nfa).
% Deviations from the no-shock path, the LR probe's arms and sizes (class_table_report.txt ARM lines; lr_probe.m:201-230 machinery).
% ENV: RIB_T (default 200, the LR row's horizon; 400 for the tail), RIB_ARMS (default eps_pibar_au,eps_i,eps_s,eps_tot_perm),
%      RIB_SET 'name=value,...' post-compile parameter switches (knock-outs; DIAGNOSIS), RIB_TAG report suffix.
% Touches no model file. CWD = auspac/model; called BY NAME with this folder on the path.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'ri_b_rer_legs: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
here = fileparts(mfilename('fullpath')); evd = fullfile(fileparts(here), 'evidence', 'ri_b'); if ~isfolder(evd), mkdir(evd); end
global M_ options_ %#ok<NUSED>
T = 200; if ~isempty(getenv('RIB_T')), T = str2double(getenv('RIB_T')); end
arms = strsplit(getenv('RIB_ARMS'), ','); if isempty(arms{1}), arms = {'eps_pibar_au','eps_i','eps_s','eps_tot_perm'}; end
tag = getenv('RIB_TAG'); if isempty(tag), tag = sprintf('T%d', T); end
out = fullfile(evd, ['ri_b_rer_legs_' tag '.txt']); fid = fopen(out,'w'); c = onCleanup(@() fclose(fid));
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
mdc = java.security.MessageDigest.getInstance('SHA-1'); fm = fopen('consumption_joint.mod','r'); mdc.update(fread(fm, Inf, '*uint8')); fclose(fm);
fprintf(fid,'ri_b_rer_legs | %s | consumption_joint.mod sha1 %s | R0 | T=%d | arms %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), ...
        sprintf('%02x', typecast(mdc.digest(),'uint8')), T, strjoin(arms, ','));
st = getenv('RIB_SET');
if ~isempty(st)
    kv = strsplit(st, ',');
    for i = 1:numel(kv)
        p = strsplit(kv{i}, '='); ip = find(strcmp(M_.param_names, strtrim(p{1})), 1); assert(~isempty(ip), 'RIB_SET: %s not a parameter', p{1});
        fprintf(fid,'  SET %s : %.8g -> %s   (DIAGNOSIS -- a knock-out, not the record)\n', p{1}, M_.params(ip), p{2}); M_.params(ip) = str2double(p{2});
    end
end
pv = @(n) M_.params(strcmp(M_.param_names, n));
rho = pv('au_s_rho'); uip = pv('au_s_uip'); tot = pv('au_s_tot'); spi = pv('au_s_pi'); snfa = pv('au_s_nfa');
thn = pv('au_theta_nfa'); rev = pv('au_nfa_reval'); trc = pv('au_theta_rer_com'); tfe = pv('au_theta_feer');
fprintf(fid,'params: au_s_rho %.4g, au_s_uip %.4g, au_s_tot %.4g, au_s_pi %.4g, au_s_nfa %.4g, au_theta_nfa %.4g, au_nfa_reval %.4g, au_theta_rer_com %.4g, au_theta_feer %.6g\n', ...
        rho, uip, tot, spi, snfa, thn, rev, trc, tfe);
ctab = fileread(fullfile(root,'probes','class_table_report.txt'));
imp = @(cert) str2double(regexp(ctab, ['^ARM ' cert '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'], 'tokens', 'once', 'lineanchors'));
[initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
sim0 = simul_backward_model(initB, T, innov0B);
Q = unique([1 2 4 8 12 20 40 60 80 100 120 160 T-40 T]); Q = Q(Q <= T);
for a = 1:numel(arms)
    arm = arms{a};
    switch arm
        case 'eps_pibar_au', ex = {'res_AU_PIBAR'}; sz = imp('eps_pibar_au'); shp = [1; zeros(T-1,1)];
        case 'eps_i',        ex = {'res_AU_I_GAP','res_bs_i_gap'}; sz = imp('eps_i'); shp = [1; zeros(T-1,1)];
        case 'eps_s',        ex = {'res_AU_S_GAP','res_bs_s_gap'}; sz = imp('eps_s'); shp = [1; zeros(T-1,1)];
        case 'eps_tot_perm', ex = {'res_AU_PCOM_BAR'}; sz = log(1.10); shp = [1; zeros(T-1,1)];
        otherwise, error('ri_b_rer_legs: unknown arm %s', arm);
    end
    X1 = innov0B.data;
    for e = 1:numel(ex), ii = find(strcmp(exonB, ex{e}), 1); assert(~isempty(ii), '%s not exogenous', ex{e}); X1(:,ii) = X1(:,ii) + sz*shp; end
    s1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));
    d = @(n) s1{n}(rs).data - sim0{n}(rs).data;
    dl = @(n) lag1(d(n));   % lag-1 deviation (the launch quarter is history: zero deviation)
    dex = @(n) X1(rs - lastB, strcmp(exonB, n)) - innov0B.data(rs - lastB, strcmp(exonB, n));
    S = d('AU_S_GAP'); B = d('AU_S_BAR'); RER = S + B;
    assert(all(isfinite(RER)), 'ri_b_rer_legs: non-finite RER on %s', arm);
    Lg.uip = -uip*100*d('AU_PV_I_UIP');
    Lg.tot = -tot*(d('AU_PCOM_L') - d('AU_PCOM_BAR'));
    Lg.pi  =  spi*(d('AU_PI_GAP') - d('AU_PI_US_GAP'));
    Lg.nfa = -snfa*100*(dl('AU_NFA_GDP') - dl('AU_NFA_BAR'));
    Lg.res = zeros(T,1); if any(strcmp(exonB,'res_AU_S_GAP')), Lg.res = dex('res_AU_S_GAP'); end
    fn = fieldnames(Lg); C = struct();
    for j = 1:numel(fn), x = Lg.(fn{j}); cc = filter(1, [1 -rho], x); C.(fn{j}) = cc; end
    idres = S - (C.uip + C.tot + C.pi + C.nfa + C.res);
    Bc = -100*trc*d('AU_PCOM_BAR'); Bf = -100*tfe*d('AU_FEER_L');
    nf = d('AU_NFA_GDP'); N.tb = d('AU_TB_GAP'); N.inc = -d('AU_INC_OUT_GAP'); N.rev = rev*[S(1); diff(S)];
    N.res = zeros(T,1); if any(strcmp(exonB,'res_AU_NFA_GDP')), N.res = dex('res_AU_NFA_GDP'); end
    nfn = fieldnames(N); NC = struct(); for j = 1:numel(nfn), NC.(nfn{j}) = filter(1, [1 -(1-thn)], N.(nfn{j})); end
    nres = nf - (NC.tb + NC.inc + NC.rev + NC.res);
    fprintf(fid,'\n=== ARM %s  (exo %s, size %+.6g) ===\n', arm, strjoin(ex, '+'), sz);
    qlab = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false); fprintf(fid,'%-30s', 'quarter'); fprintf(fid,'%11s', qlab{:}); fprintf(fid,'\n');
    row = @(lab, x) fprintf(fid,'%-30s%s\n', lab, sprintf('%+11.5f', x(Q)));
    row('RER = S_GAP + S_BAR (%)', RER); row('  S_GAP', S); row('  S_BAR', B);
    row('    S_BAR <- theta_rer_com*PCOM_BAR', Bc); row('    S_BAR <- theta_feer*FEER_L', Bf);
    row('  C(uip)  -uip*100*PV_I_UIP', C.uip); row('  C(tot)  -tot*(PCOM_L-BAR)', C.tot); row('  C(pi)   pi*(PI_GAP-PI_US)', C.pi);
    row('  C(nfa)  -nfa*100*NFA gap(-1)', C.nfa); row('  C(res)  own residual', C.res); row('  identity residual S-sum(C)', idres);
    row('NFA_GDP (%GDP)', nf); row('  NC(tb)   TB_GAP', NC.tb); row('  NC(inc)  -INC_OUT_GAP', NC.inc); row('  NC(rev)  reval*dS', NC.rev);
    row('  NC(res)', NC.res); row('  identity residual', nres); row('NFA_BAR', d('AU_NFA_BAR'));
    row('TB_GAP flow', d('AU_TB_GAP')); row('X_GAP (x100)', 100*d('AU_X_GAP')); row('M_O-log(M) (x100)', 100*(d('AU_M_O') - log(s1{'AU_M'}(rs).data) + log(sim0{'AU_M'}(rs).data)));
    row('PI_GAP', d('AU_PI_GAP')); row('PV_I_UIP', d('AU_PV_I_UIP')); row('AU_KB_NM (x100 log)', 100*(log(s1{'AU_KB_NM'}(rs).data) - log(sim0{'AU_KB_NM'}(rs).data)));
    % shares of the RER at the late quarters
    for q = Q(Q >= 80)
        fprintf(fid,'  share of RER @Q%-4d: uip %+6.2f tot %+6.2f pi %+6.2f nfa %+6.2f res %+6.2f | S_BAR com %+6.2f feer %+6.2f  (RER %+.5f)\n', q, ...
            C.uip(q)/RER(q), C.tot(q)/RER(q), C.pi(q)/RER(q), C.nfa(q)/RER(q), C.res(q)/RER(q), Bc(q)/RER(q), Bf(q)/RER(q), RER(q));
    end
end
fprintf(fid,'\nRI_B RER LEGS: DONE\n'); fprintf('ri_b_rer_legs -> %s\n', out);
function y = lag1(x), y = [0; x(1:end-1)]; end
