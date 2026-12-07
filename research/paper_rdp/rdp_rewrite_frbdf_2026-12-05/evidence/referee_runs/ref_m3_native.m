% ref_m3_native -- referee run M3 (programme RW, 2026-12-08): the RESPONSE effect of the one-lead (m=1) PAC expectation recursion against
% Dynare's native order-m form, for the 100 bp shock (eps_i) in the MCE regime. The builder has NO order-m option (build_joint_mce.m writes
% the m=1 PE_MCE_* recursion only), so this is NOT a re-solve of an order-m model. It is a FIXED-POINT RESIDUAL EXPERIMENT inside the MCE solve:
%   no-shock path Y0 (the MCE model of record, unchanged);
%   shocked path Y1^k: eps_i plus, on each of the six PAC hosts' additive residual res_AU_<host> (coefficient 1, the same place PE_MCE_ enters),
%   the anticipated path r_h = [native(Y1^{k-1}) - native(Y0)] - [hand(Y1^{k-1}) - hand(Y0)],
% where native() is mce_wedge_probe's order-m backward substitution (its own functions, copied verbatim below) and hand() is the solved
% PE_MCE_ term plus the MCE build's own GN term. At the fixed point the shocked path's host equations carry the native expectation's RESPONSE
% in place of the m=1 response; the LEVEL wedge on the no-shock path is deliberately not fed (it is a baseline object, not a response).
% Limits: the native term is evaluated on the solved path with mce_wedge_probe's terminal extrapolation (mean growth of the last 20 quarters);
% the native form's expectation is not a model variable, so the solver does not see its dependence on the path inside one Newton solve (the
% fixed-point iteration supplies it). CWD = auspac/model of the SCRATCH CLONE. ENV: REF_OUT, REF_REPORT, REF_PATHS, REF_MT (default 100),
% REF_ITER (default 6). Token 'REF M3: DONE' (or 'REF M3: NOT CONVERGED').
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ref_m3: CWD must be auspac/model');
assert(~contains(pwd, '/Documents/AUSPAC/'), 'ref_m3: runs on the scratch clone only');
setenv('AUSPAC_REF_BACKWARD', '');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<GVMIS,NUSED>
outd = getenv('REF_OUT'); impf = getenv('REF_REPORT'); pthf = getenv('REF_PATHS');
MT = str2double(getenv('REF_MT')); if ~isfinite(MT), MT = 100; end
NIT = str2double(getenv('REF_ITER')); if ~isfinite(NIT), NIT = 6; end
f = fopen(fullfile(outd, 'M3_native_response.txt'), 'w'); rep = @(varargin) fprintf(f, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod'); sha = strtrim(sha); if numel(sha) < 12, sha = 'unknown_____'; end
rep('REF M3 -- eps_i (100 bp) in MCE, m=1 hand recursion vs native order-m expectation RESPONSE fed as a fixed-point residual | joint %s | MT %d | run %s\n\n', ...
    sha(1:min(12, end)), MT, char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
txt = fileread(impf);
tk = regexp(txt, '(?m)^ARM eps_i\s+kind=res\s+exo=\{([^}]*)\} impulse=(\S+)', 'tokens', 'once'); assert(~isempty(tk), 'ref_m3: ARM eps_i');
EXO = strtrim(strsplit(tk{1}, ',')); IMP = str2double(tk{2});
% ---- host table: mce_wedge_probe.m's (rows copied; asserted against the joints below)
H = struct('name', {}, 'host', {}, 'ec', {}, 'lags', {}, 'target', {}, 'comps', {}, 'kinds', {}, 'coef', {}, 'gn', {}, 'pe', {});
H(end+1) = struct('name','consumption','host','AU_HH_COR','ec','au_ecm_pac_consumption','lags',{{'au_hh_cor_pac_L1'}},'target','AU_HH_TARGET', ...
    'comps',{{'AU_HH_OCOR_L','AU_I_GAP','AU_PI_GAP','AU_YH_RATIO'}},'kinds',{{'dd','dl','dl','dl'}}, ...
    'coef',{{'1','au_c_tw_i','au_c_tw_pi','au_c_tw_yh'}},'gn','pac_consumption_component1_pac_growth_neutrality_correction','pe','PE_MCE_AU_HH_COR');
H(end+1) = struct('name','mining','host','AU_IB_M','ec','au_ecm_pac_mining','lags',{{'au_ib_m_pac_L1'}},'target','AU_IB_M_O', ...
    'comps',{{'AU_IB_M_O'}},'kinds',{{'dd'}},'coef',{{'1'}},'gn','pac_mining_pac_growth_neutrality_correction','pe','PE_MCE_AU_IB_M');
H(end+1) = struct('name','business_inv','host','AU_IB_NM','ec','au_ecm_pac_binv','lags',{{'au_ib_nm_pac_L1','au_ib_nm_pac_L2'}},'target','AU_IB_NM_TARGET', ...
    'comps',{{'AU_IB_NM_O','AU_IB_NM_HAT'}},'kinds',{{'dd','dl'}},'coef',{{'1','au_binv_hat_w'}},'gn','pac_binv_component1_pac_growth_neutrality_correction','pe','PE_MCE_AU_IB_NM');
H(end+1) = struct('name','dwelling','host','AU_IH','ec','au_ecm_pac_ih','lags',{{'au_ih_pac_L1'}},'target','AU_IH_TARGET', ...
    'comps',{{'AU_IH_O','AU_IH_HAT'}},'kinds',{{'dd','dl'}},'coef',{{'1','au_ih_hat_w'}},'gn','pac_ih_component1_pac_growth_neutrality_correction','pe','PE_MCE_AU_IH');
H(end+1) = struct('name','employment','host','AU_L_MKT','ec','au_ecm_pac_l','lags',{{'au_l_pac_L1','au_l_pac_L2','au_l_pac_L3'}},'target','AU_L_TARGET', ...
    'comps',{{'AU_L_O','AU_L_HAT'}},'kinds',{{'dd','dl'}},'coef',{{'1','au_l_hat_w'}},'gn','pac_l_component1_pac_growth_neutrality_correction','pe','PE_MCE_AU_L_MKT');
H(end+1) = struct('name','prices','host','AU_PQ_NM','ec','au_ecm_pac_pq','lags',{{'au_pq_pac_L1'}},'target','AU_PQ_TARGET', ...
    'comps',{{'AU_PQ_O','AU_PQ_HAT'}},'kinds',{{'dd','dl'}},'coef',{{'1','au_pq_hat_tw'}},'gn','pac_pq_component1_pac_growth_neutrality_correction','pe','PE_MCE_AU_PQ_NM');
r0Txt = fileread('consumption_joint.mod');
GVAR = cell(1, numel(H));
for h = 1:numel(H)
    g = regexp(r0Txt, [regexptranslate('escape', H(h).gn) '\*diff\((\w+)\(-1\)\)'], 'tokens', 'once'); assert(~isempty(g), 'ref_m3: GN term of %s', H(h).name); GVAR{h} = g{1};
end
% ---- set-up, no-shock, eps_i (the model of record's MCE)
t0 = tic; evalc('S = pf_exhibit_setup(MT);'); mlP = S.mlP; nm = M_.endo_names; pn = M_.param_names; pv = @(p) M_.params(find(strcmp(pn, p), 1));
mceTxt = fileread('consumption_joint_mce.mod');
b0 = S.fullb; b0.guess = S.ooT0.endo_simul; evalc('[oo0, d0] = pf_solve_auspac(MT, S.a, b0);'); assert(d0.ok && d0.relres < 1e-10, 'no-shock relres %.2e', d0.relres);
Y0 = oo0.endo_simul(:, mlP+(1:MT)); P = @(Y, n) Y(find(strcmp(nm, n), 1), :); L0 = @(oo, n) oo.endo_simul(find(strcmp(nm, n), 1), mlP);
ish = find(ismember(S.xnames, EXO)); assert(numel(ish) == numel(EXO) && all(S.a.x2p(ish) > 0), 'ref_m3: eps_i exo not mapped');
ires = zeros(1, numel(H));
for h = 1:numel(H)
    ires(h) = find(strcmp(S.xnames, ['res_' H(h).host]), 1); assert(S.a.x2p(ires(h)) > 0, 'ref_m3: res_%s not mapped', H(h).host);
    assert(~ismember(ires(h), ish), 'ref_m3: res_%s is part of the eps_i arm', H(h).host);
    ln = regexp(mceTxt, ['(?m)^\s*diff\(log\(' H(h).host '\)\)\s*=[^;]*;'], 'match', 'once'); assert(~isempty(ln), 'ref_m3: host line %s', H(h).host);
    assert(contains(ln, ['+' H(h).pe '+']) && endsWith(strtrim(ln), ['+res_' H(h).host ';']), 'ref_m3: %s: PE term and residual not both additive with coefficient 1', H(h).host);
    gm = regexp(ln, [H(h).pe '\+(au_gn_mce_\w+)\*diff\((\w+)\(-1\)\)'], 'tokens', 'once');
    if isempty(gm), H(h).gnm = ''; H(h).gnv = ''; else, H(h).gnm = gm{1}; H(h).gnv = gm{2}; end
end
solve1 = @(R, guess) solve_(S, MT, ish, IMP, ires, R, guess);
[oo1, d1] = solve1(zeros(MT, numel(H)), oo0.endo_simul); assert(d1.ok && d1.relres < 1e-10, 'eps_i relres %.2e', d1.relres);
rep('set-up + no-shock + eps_i: %.0f s | relres no-shock %.1e eps_i %.1e\n', toc(t0), d0.relres, d1.relres);
% ---- control 1: the GDP response against class_table_paths.csv (eps_i, gdp_pct, MCE), Q1-80
Y1 = oo1.endo_simul(:, mlP+(1:MT)); dY = 100*(log(P(Y1, 'AU_YER')) - log(P(Y0, 'AU_YER')));
ct = readlines(pthf); row = ct(startsWith(ct, 'eps_i,gdp_pct,MCE,')); assert(isscalar(row), 'ref_m3: class-table row');
cv = str2double(strsplit(extractAfter(row, 'eps_i,gdp_pct,MCE,'), ',')); nq = min(80, numel(cv));
c1 = max(abs(dY(1:nq) - cv(1:nq))); rep('CONTROL 1: max|GDP response - class_table_paths.csv (eps_i, gdp_pct, MCE)| Q1-%d = %.3e : %s\n', nq, c1, string(c1 < 1e-3));
% ---- the native and hand terms on a path
NPAD = 200;
TA = {H, GVAR, P, L0, pv, MT, NPAD, nm, mlP};
[N0, H0, ctl0, HR0] = terms(oo0, Y0, TA{:});
[~, ~, ~, HR1] = terms(oo1, Y1, TA{:}); PEi = cellfun(@(p) find(strcmp(nm, p), 1), {H.pe});
dHR = (HR1 - HR0) - (Y1(PEi, :) - Y0(PEi, :)); [~, qc] = max(abs(HR0 - Y0(PEi, :)), [], 2);
rep('CONTROL 2 (index): max|probe hand recursion on the solved target - solved PE_MCE_| on the no-shock path, per host: %s at Q %s\n', mat2str(ctl0, 3), mat2str(qc'));
rep('CONTROL 2b (index, RESPONSE): max|response of the probe hand recursion - response of the solved PE_MCE_| on eps_i, per host, Q1-80: %s | Q1-%d: %s\n', mat2str(max(abs(dHR(:, 1:80)), [], 2)', 3), MT, mat2str(max(abs(dHR), [], 2)', 3));
% ---- fixed point
R = zeros(MT, numel(H)); ooK = oo1; hst = {};
for k = 1:NIT
    YK = ooK.endo_simul(:, mlP+(1:MT)); [NK, HK] = terms(ooK, YK, TA{:});
    Rn = ((NK - N0) - (HK - H0))';
    chg = max(abs(Rn(:) - R(:))); hst{end+1} = sprintf('iter %d: max|change in fed residual| %.3e', k, chg); %#ok<AGROW>
    rep('%s\n', hst{end});
    if k == 1
        rep('  the IRF wedge at iteration 1 (native minus hand RESPONSE of the expectation term, fraction per quarter), max over Q1-%d and Q1/2/4/8/20:\n', MT);
        for hh = 1:numel(H), rep('    %-13s max %.3e | %s | max|hand response| %.3e\n', H(hh).name, max(abs(Rn(:, hh))), mat2str(Rn([1 2 4 8 20], hh)', 2), max(abs(HK(hh, :) - H0(hh, :)))); end
    end
    R = Rn; if chg < 1e-8 && k > 1, break, end
    [ooK, dK] = solve1(R, ooK.endo_simul); assert(dK.ok && dK.relres < 1e-10, 'fed solve relres %.2e', dK.relres);
end
conv = chg < 1e-7;
% ---- the responses
resp = @(oo) deal(P(oo.endo_simul(:, mlP+(1:MT)), 'AU_U') - P(Y0, 'AU_U'), ...
                  100*(log(P(oo.endo_simul(:, mlP+(1:MT)), 'AU_YER')) - log(P(Y0, 'AU_YER'))), ...
                  yy(100*(log(P(oo.endo_simul(:, mlP+(1:MT)), 'AU_PQ')) - log(P(Y0, 'AU_PQ')))));
[uA, yA, pA] = resp(oo1); [uB, yB, pB] = resp(ooK); W = round(0.8*MT);
rep('\nRESPONSES to eps_i (MCE), deviations from the no-shock path | A = model of record (m=1 recursion), B = native order-m expectation response fed (fixed point)\n');
rep('%-30s %-20s %-20s %s\n', 'leg', 'A peak @Q', 'B peak @Q', 'B - A at A''s peak quarter | max|B-A| Q1-W');
legs = {'GDP %', yA, yB; 'unemployment rate pp', uA, uB; 'CPI year-ended pp', pA, pB};
for j = 1:3
    a = legs{j, 2}; b = legs{j, 3}; [~, qa] = max(abs(a(1:W))); [~, qb] = max(abs(b(1:W)));
    rep('%-30s %+9.4f @Q%-4d     %+9.4f @Q%-4d     %+9.4f | %.4f\n', legs{j, 1}, a(qa), qa, b(qb), qb, b(qa) - a(qa), max(abs(b(1:W) - a(1:W))));
end
Q = [1 2 3 4 5 6 8 10 12 16 20 30 40];
rep('\n%-6s %10s %10s | %10s %10s | %10s %10s\n', 'Q', 'GDP A', 'GDP B', 'U A', 'U B', 'CPIyy A', 'CPIyy B');
for q = Q, rep('Q%-5d %+10.4f %+10.4f | %+10.4f %+10.4f | %+10.4f %+10.4f\n', q, yA(q), yB(q), uA(q), uB(q), pA(q), pB(q)); end
save(fullfile(outd, 'mat', 'M3_native.mat'), 'R', 'uA', 'uB', 'yA', 'yB', 'pA', 'pB', 'MT');
tokn = 'DONE'; if ~conv, tokn = 'NOT CONVERGED'; end
rep('\nREF M3: %s (fixed point %s after %d iterations, %.0f s)\n', tokn, string(conv), k, toc(t0)); fclose(f); fprintf('REF M3: %s\n', tokn);

function [N, Hd, ctl, HR] = terms(oo, Y, H, GVAR, P, L0, pv, MT, NPAD, nm, mlP)
    N = zeros(numel(H), MT); Hd = N; ctl = zeros(1, numel(H)); HR = N;
    for hh = 1:numel(H)
        x = H(hh); m = numel(x.lags) + 1; ec = pv(x.ec); a = [ec; cellfun(pv, x.lags(:))]; alpha = a2alpha(a); alpha = alpha(:)'; beta = 0.98; cc = pv(x.gn);
        A1 = zeros(1, MT);
        for j = 1:numel(x.comps)
            if strcmp(x.coef{j}, '1'), cf = 1; else, cf = pv(x.coef{j}); end
            xx = P(Y, x.comps{j}); x0 = L0(oo, x.comps{j});
            switch x.kinds{j}
                case 'dd', tr = P(Y, GVAR{hh}); tr0 = L0(oo, GVAR{hh}); A = bwdDDm(xx, x0, alpha, beta, ec, cc, tr, tr0, NPAD);
                case 'dl', A = bwdDDm(xx, x0, alpha, beta, ec, 0, xx, x0, NPAD);
            end
            A1 = A1 + cf*A;
        end
        pe = P(Y, x.pe); gnT = zeros(1, MT);
        if ~isempty(x.gnm), g = [oo.endo_simul(find(strcmp(nm, x.gnv), 1), mlP), P(Y, x.gnv)]; dg = diff(g); gnT = pv(x.gnm)*[0, dg(1:MT-1)]; end   % t=1 term (X_0 - X_-1) set to 0: identical on both paths, cancels in the response
        N(hh, :) = A1; Hd(hh, :) = pe + gnT;
        HR(hh, :) = bwdHand(P(Y, x.target), L0(oo, x.target), ec, beta, NPAD); ctl(hh) = max(abs(HR(hh, :) - pe));   % index control: the probe's hand recursion vs the solved PE_MCE_
        assert(m == numel(alpha), 'ref_m3: order');
    end
end
function v = yy(d), v = d - [zeros(1, 4), d(1:end-4)]; end
function [oo, d] = solve_(S, MT, ish, IMP, ires, R, guess)
    a = S.a; a.ishk = ish; a.shock = IMP; a.shape = [1; zeros(MT-1, 1)];
    for h = 1:numel(ires), a.Xall(1:MT, ires(h)) = a.Xall(1:MT, ires(h)) + R(:, h); end
    b = S.fullb; b.shock = true; b.guess = guess; evalc('[oo, d] = pf_solve_auspac(MT, a, b);');
end
function PE = bwdHand(y, y0, ec, beta, Npad)
% mce_wedge_probe.m's, verbatim: the shipped m=1 recursion PE_t = (1-ec)*beta*PE(t+1) + ec*Delta y_t
    N = numel(y); g = mean(diff(y(max(1,N-19):N))); yE = [y0, y, y(N) + g*(1:Npad+2)]; dY = diff(yE); Ntot = N + Npad;
    PE = zeros(1, Ntot+1); for t = Ntot:-1:1, PE(t) = (1-ec)*beta*PE(t+1) + ec*dY(t); end, PE = PE(1:N);
end
function Z = bwdDDm(y, y0, alpha, beta, A1, cc, trend, trend0, Npad)
% mce_wedge_probe.m's, verbatim: the native differenced arm of order m (write_pac_mce_expectations.m)
    m = numel(alpha); N = numel(y); g = mean(diff(y(max(1,N-19):N))); gt = mean(diff(trend(max(1,N-19):N)));
    yE = [y0, y0, y, y(N) + g*(1:Npad+m+1)]; trE = [trend0, trend0, trend, trend(N) + gt*(1:Npad+m+1)]; dY = diff(yE); dTr = diff(trE);
    w = zeros(1, max(m-1, 0)); for k = 1:m-1, w(k) = sum(alpha(k+1:m) .* beta.^((k+1:m))); end
    Ntot = N + Npad; Z = zeros(1, Ntot + m);
    for t = Ntot:-1:1
        lead = 0; for i = 1:m, lead = lead - alpha(i)*beta^i*Z(t+i); end
        fwd = dY(t+1); for k = 1:m-1, fwd = fwd - w(k)*dY(t+1+k); end
        Z(t) = lead + A1*fwd + cc*dTr(t);
    end
    Z = Z(1:N);
end
