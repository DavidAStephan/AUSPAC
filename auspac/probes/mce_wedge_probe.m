% mce_wedge_probe -- ROW DB2.6 (register §1.-768): the wedge between AUSPAC's hand-rolled m=1 forward recursion (build_joint_mce.m, the
% MCE/HY joints' PE_MCE_* equations on the LIVE target) and Dynare 7.0's native PAC/MCE form (write_pac_mce_expectations.m: order m = lags+1,
% per component of the MINT's composite target, ll in levels, dd/dl differenced, GN on dd) -- for ALL SIX hosts at the SHIPPED lags, by
% backward substitution on the PF-of-record no-shock and eps_i paths (M7A's leg A, auspac/probes/mce_native_xcheck_probe.m, generalised).
% PREREG research/model_build/programmes/deployment_blockers_workflow_2026-10-07/PREREG_DB2_6.md (the host table, arms, gates, predictions).
% NO SHIPPED FILE IS EDITED; no model change; no battery. Token: 'MCE WEDGE PROBE (DB2.6): MEASURED | UNADJUDICABLE'.
% CWD contract: auspac/model (pf_exhibit_setup's). Judge by the report token, never the exit code.
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(auspac_paths('dynare')); dynare_config; set(0,'DefaultFigureVisible','off');
addpath(fullfile(root,'parity')); addpath(fullfile(root,'model')); addpath(fullfile(root,'probes'));
cd(fullfile(root,'model')); global M_ options_ oo_ %#ok<GVMIS>
fid = fopen(fullfile(root,'probes','mce_wedge_report.txt'),'w'); rep = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system(['git hash-object ' fullfile(root,'model','consumption_joint.mod')]); sha = strtrim(sha);
rep('MCE WEDGE PROBE -- ROW DB2.6 | model %s | run stamp %s\n', sha(1:12), datestr(now,'yyyy-mm-dd HH:MM:SS'));
rep('hand m=1 recursion (PE_MCE_*, live target) vs native Dynare form (order m per mint component; ll levels, dd/dl differenced, GN on dd), six hosts, PF-of-record paths\n\n');
% ---- host table (PREREG §1); every name is asserted against the compiled MCE joint and the two joint texts below
H = struct('name', {}, 'ec', {}, 'lags', {}, 'target', {}, 'comps', {}, 'kinds', {}, 'coef', {}, 'gn', {}, 'pe', {});
H(end+1) = struct('name','consumption','ec','au_ecm_pac_consumption','lags',{{'au_hh_cor_pac_L1'}},'target','AU_HH_TARGET', ...
    'comps',{{'AU_HH_OCOR_L','AU_I_GAP','AU_PI_GAP','AU_YH_RATIO'}},'kinds',{{'dd','dl','dl','dl'}}, ...   % ROW TX1: component 5 (AU_TAU_PAYG_GAP) retired
    'coef',{{'1','au_c_tw_i','au_c_tw_pi','au_c_tw_yh'}},'gn','pac_consumption_component1_pac_growth_neutrality_correction','pe','PE_MCE_AU_HH_COR');
H(end+1) = struct('name','mining','ec','au_ecm_pac_mining','lags',{{'au_ib_m_pac_L1'}},'target','AU_IB_M_O', ...
    'comps',{{'AU_IB_M_O'}},'kinds',{{'dd'}},'coef',{{'1'}},'gn','pac_mining_pac_growth_neutrality_correction','pe','PE_MCE_AU_IB_M');   % kind dl WITH growth = the differenced arm + GN; ROW AU2.G2: the GN term reads diff(AU_ELS_L(-1)) (GVAR below)
H(end+1) = struct('name','business_inv','ec','au_ecm_pac_binv','lags',{{'au_ib_nm_pac_L1','au_ib_nm_pac_L2'}},'target','AU_IB_NM_TARGET', ...
    'comps',{{'AU_IB_NM_O','AU_IB_NM_HAT'}},'kinds',{{'dd','dl'}},'coef',{{'1','au_binv_hat_w'}},'gn','pac_binv_component1_pac_growth_neutrality_correction','pe','PE_MCE_AU_IB_NM');
H(end+1) = struct('name','dwelling','ec','au_ecm_pac_ih','lags',{{'au_ih_pac_L1'}},'target','AU_IH_TARGET', ...
    'comps',{{'AU_IH_O','AU_IH_HAT'}},'kinds',{{'dd','dl'}},'coef',{{'1','au_ih_hat_w'}},'gn','pac_ih_component1_pac_growth_neutrality_correction','pe','PE_MCE_AU_IH');   % ROW AU2.G1 (register 1.-1177): the hat component is kind dl (it was ll)
H(end+1) = struct('name','employment','ec','au_ecm_pac_l','lags',{{'au_l_pac_L1','au_l_pac_L2','au_l_pac_L3'}},'target','AU_L_TARGET', ...   % ROW SP.C2: the hours host
    'comps',{{'AU_L_O','AU_L_HAT'}},'kinds',{{'dd','dl'}},'coef',{{'1','au_l_hat_w'}},'gn','pac_l_component1_pac_growth_neutrality_correction','pe','PE_MCE_AU_L_MKT');
H(end+1) = struct('name','prices','ec','au_ecm_pac_pq','lags',{{'au_pq_pac_L1'}},'target','AU_PQ_TARGET', ...
    'comps',{{'AU_PQ_O','AU_PQ_HAT'}},'kinds',{{'dd','dl'}},'coef',{{'1','au_pq_hat_tw'}},'gn','pac_pq_component1_pac_growth_neutrality_correction','pe','PE_MCE_AU_PQ_NM');
mceTxt = fileread(fullfile(root,'model','consumption_joint_mce.mod')); r0Txt = fileread(fullfile(root,'model','consumption_joint.mod'));
% ROW AU2.G2 (register 1.-1177): the variable whose lagged growth each host's GN term multiplies, READ from the R0 joint (it was assumed to be the
% dd component itself; mining's is AU_ELS_L since the row). Asserted per host, so a moved growth term stops the probe instead of being modelled the old way.
GVAR = cell(1, numel(H));
for h = 1:numel(H)
    tk = regexp(r0Txt, [regexptranslate('escape', H(h).gn) '\*diff\((\w+)\(-1\)\)'], 'tokens', 'once');
    assert(~isempty(tk), 'mce_wedge_probe: host %s carries no %s*diff(X(-1)) term in the R0 joint', H(h).name, H(h).gn);
    GVAR{h} = tk{1};
    assert(strcmp(GVAR{h}, H(h).comps{1}) || (strcmp(H(h).name, 'mining') && strcmp(GVAR{h}, 'AU_ELS_L')), ...
        'mce_wedge_probe: host %s: the GN term reads %s, neither its dd component %s nor a form this probe models', H(h).name, GVAR{h}, H(h).comps{1});
end
% the dwelling hat component's kind is asserted against the block that mints it (ROW AU2.G1)
dwTxt = fileread(fullfile(root,'blocks','dwelling.mod'));
assert(~isempty(regexp(dwTxt, 'kind\s+dl\s*;', 'once')) && isempty(regexp(dwTxt, 'kind\s+ll\s*;', 'once')), 'mce_wedge_probe: dwelling.mod does not carry one dl and no ll component (the host table says dd, dl)');
% ---- the paths (M7A leg A): pf_exhibit_setup's 2T no-shock path, re-solved as the control, and the eps_i path
t0 = tic; S = pf_exhibit_setup(200); T = S.T; Tn = 2*T; nm = M_.endo_names; pn = M_.param_names;
Y = S.oo2T0.endo_simul(:, S.mlP+(1:Tn));
b0 = S.fullb; b0.guess = S.oo2T0.endo_simul; [oo0, d0] = pf_solve_auspac(Tn, S.a, b0); Y0 = oo0.endo_simul(:, S.mlP+(1:Tn));
okNoShock = max(abs(Y0(:)-Y(:))) < 1e-6 && d0.relres < 1e-8;
b1 = S.fullb; b1.guess = S.oo2T0.endo_simul; b1.shock = true; [oo1, d1] = pf_solve_auspac(Tn, S.a, b1); Y1 = oo1.endo_simul(:, S.mlP+(1:Tn));
okShock = d1.relres < 1e-6;
rep('paths: no-shock re-solve reproduces the setup path max|d| %.2e relres %.2e : %s | eps_i (100 bp) relres %.2e : %s | %.0f s\n\n', max(abs(Y0(:)-Y(:))), d0.relres, string(okNoShock), d1.relres, string(okShock), toc(t0));
P = @(YY, v) YY(find(strcmp(nm, v), 1), :); P0 = @(oo, v) oo.endo_simul(find(strcmp(nm, v), 1), S.mlP);   % the path and its LAUNCH-LAG value (the last initial column)
pv = @(p) M_.params(find(strcmp(pn, p), 1)); NPAD = 200; FLOOR_A = @(rho, k) k*eps(1e-2)/(1-rho);
paths = {'noshock', 'epsi'}; YY = {Y0, Y1}; OO = {oo0, oo1}; D = struct(); allgates = okNoShock && okShock; tab = {};
rep('%-13s %2s %7s %-22s %-5s | %-8s %10s %10s %7s | %6s %6s %6s %6s | %9s %9s %9s\n', 'host','m','ec','lags','gates','path','max|WEDGE|','max|ARM1|','ratio','S1','S2','S3','S4','|ARM4-0|','|tgt-cmp|','WEDGE-S3');
for h = 1:numel(H)
    hh = H(h); m = numel(hh.lags) + 1;
    % anchors: the PE_MCE line carries this ec, 0.98 and this target; the R0 host line carries each coefficient on its pe_* term (or the dd component bare)
    peline = regexp(mceTxt, ['(?m)^\s*' hh.pe '\s*=\s*\(1-' hh.ec '\)\*0\.98\*' hh.pe '\(\+1\)\s*\+\s*' hh.ec '\*\(' hh.target '\s*-\s*' hh.target '\(-1\)\);'], 'match', 'once');
    assert(~isempty(peline), 'mce_wedge_probe: the PE_MCE line of %s is not in the form the probe reads (ec %s, 0.98, target %s)', hh.name, hh.ec, hh.target);
    for j = 1:numel(hh.comps), if ~strcmp(hh.coef{j}, '1'), assert(contains(r0Txt, [hh.coef{j} '*pe_']), 'mce_wedge_probe: %s coefficient %s not on a pe_ term in the R0 joint', hh.name, hh.coef{j}); end, end
    for j = 1:numel(hh.lags), assert(any(strcmp(pn, hh.lags{j})), 'mce_wedge_probe: lag %s missing', hh.lags{j}); end
    ec = pv(hh.ec); a = [ec; cellfun(pv, hh.lags(:))]; alpha = a2alpha(a); alpha = alpha(:)'; beta = 0.98; cc = pv(hh.gn);   % alpha a ROW: every .* below is elementwise, never an outer product
    assert(abs(1 + sum(alpha) - ec) < 1e-12, 'mce_wedge_probe: A(1) identity fails for %s', hh.name);
    coef = cellfun(@(c) ifelse_(strcmp(c, '1'), 1, pv(c)), hh.coef);
    rr = roots([flip(alpha .* beta.^(1:m)), 1]); rho = 1/min(abs(rr));   % the backward substitution's contraction: 1/min|r| over the roots of 1 + sum alpha_i beta^i r^i (m=1: (1-ec)*beta)
    % ---- gates on a pulse: C-P (m = 1 closed form), C-M (loop == direct linear solve at the host's own alpha), per host
    N = 120; ts = 40; yP = zeros(1, N); yP(ts:end) = 1; c1 = (1-ec)*beta; tv = 1:N; Zc = zeros(1, N); Zc(tv <= ts) = ec*c1.^(ts - tv(tv <= ts));
    fl = 16*eps(max(abs(Zc)))/(1 - c1);
    hP = bwdHand(yP, 0, ec, beta, NPAD); dP = bwdDDm(yP, 0, (ec-1), beta, ec, 0, yP, 0, NPAD);
    [~, pk1] = max(abs(hP)); [~, pk2] = max(abs(dP));
    okCP = max(abs(hP - Zc)) <= fl && max(abs(dP - Zc)) <= fl && pk1 == ts && pk2 == ts;
    dL = bwdDDm(yP, 0, alpha, beta, ec, 0, yP, 0, NPAD); dLin = linDDm(yP, 0, alpha, beta, ec, NPAD);
    lL = bwdLLm(yP, alpha, beta, ec, NPAD);             lLin = linLLm(yP, alpha, beta, ec, NPAD);
    okCM = max(abs(dL - dLin)) <= 1e-12 && max(abs(lL - lLin)) <= 1e-12;
    gates = okCP && okCM; okIDX = true;
    for p = 1:2
        y = P(YY{p}, hh.target); y0 = P0(OO{p}, hh.target);
        ARM0 = bwdHand(y, y0, ec, beta, NPAD);
        ARM4 = bwdDDm(y, y0, (ec-1), beta, ec, 0, y, y0, NPAD);
        ARM1 = zeros(1, Tn); ARM2 = ARM1; ARM3 = ARM1; comp = zeros(1, Tn); comp0 = 0;
        for j = 1:numel(hh.comps)
            x = P(YY{p}, hh.comps{j}); x0 = P0(OO{p}, hh.comps{j}); comp = comp + coef(j)*x; comp0 = comp0 + coef(j)*x0;
            switch hh.kinds{j}
                case 'dd', tr = P(YY{p}, GVAR{h}); tr0 = P0(OO{p}, GVAR{h});   % ROW AU2.G2: the GN term's own growth variable
                    A1 = bwdDDm(x, x0, alpha, beta, ec, cc, tr, tr0, NPAD); A2 = bwdDDm(x, x0, alpha, beta, ec, 0, x, x0, NPAD); A3 = bwdDDm(x, x0, (ec-1), beta, ec, 0, x, x0, NPAD);
                case 'dl', A1 = bwdDDm(x, x0, alpha, beta, ec, 0, x, x0, NPAD); A2 = A1; A3 = bwdDDm(x, x0, (ec-1), beta, ec, 0, x, x0, NPAD);
                case 'll', A1 = bwdLLm(x, alpha, beta, ec, NPAD); A2 = A1; A3 = bwdLLm(x, (ec-1), beta, ec, NPAD);
            end
            ARM1 = ARM1 + coef(j)*A1; ARM2 = ARM2 + coef(j)*A2; ARM3 = ARM3 + coef(j)*A3;
        end
        ARM4c = bwdHand(comp, comp0, ec, beta, NPAD);
        S1 = ARM1 - ARM2; S2 = ARM2 - ARM3; S4 = ARM3 - ARM4c; S3 = ARM4c - ARM4; W = ARM1 - ARM0;
        idx = max(abs(ARM4 - ARM0)); okIDX = okIDX && idx <= FLOOR_A(rho, 16);
        mW = max(abs(W)); sc = max(abs(ARM1)); res = max(abs(y - comp));
        rep('%-13s %2d %7.4f %-22s %-5s | %-8s %10.3e %10.3e %7.3f | %6.3f %6.3f %6.3f %6.3f | %9.2e %9.2e %9.3e\n', hh.name, m, ec, mat2str(a(2:end)', 3), ...
            ifelse_(gates, 'PASS', 'FAIL'), paths{p}, mW, sc, mW/sc, max(abs(S1))/mW, max(abs(S2))/mW, max(abs(S3))/mW, max(abs(S4))/mW, idx, res, max(abs(W - S3)));
        tab(end+1, :) = {hh.name, paths{p}, mW, sc, mW/sc, max(abs(S1)), max(abs(S2)), max(abs(S3)), max(abs(S4)), idx, res, max(abs(W - S3))}; %#ok<AGROW>
        [~, qW] = max(abs(W)); Q = [1 2 4 8 20 40 100];
        rep('      profile: max|WEDGE| @Q%d | ARM0 (hand) %s | ARM1 (native) %s | tgt-cmp %s at Q%s\n', qW, mat2str(ARM0(Q), 3), mat2str(ARM1(Q), 3), mat2str(y(Q) - comp(Q), 3), mat2str(Q));
        D.(hh.name).(paths{p}) = struct('y', y, 'comp', comp, 'ARM0', ARM0, 'ARM1', ARM1, 'ARM2', ARM2, 'ARM3', ARM3, 'ARM4c', ARM4c, 'S1', S1, 'S2', S2, 'S3', S3, 'S4', S4);
    end
    rep('   gates: C-P %s (closed form, floor %.1e) | C-M %s (loop vs linear solve, m=%d, max dd %.1e ll %.1e) | C-IDX %s (floor %.1e) | alpha %s | rho %.4f | cc %.5f | coef %s\n', ...
        string(okCP), fl, string(okCM), m, max(abs(dL - dLin)), max(abs(lL - lLin)), string(okIDX), FLOOR_A(rho, 16), mat2str(alpha, 5), rho, cc, mat2str(coef, 4));
    allgates = allgates && gates && okIDX;
end
rep('\nShares are max|S_k| / max|WEDGE| per path (the sources are additive pointwise; shares of maxima need not sum to 1). S1 growth neutrality; S2 the AR roots (order m vs 1);\nS3 the LIVE target minus the mint''s composite (the hand form forecasts the live target, the native form only the components); S4 component kind (ll levels vs differenced).\n');
rep('ratio = max|WEDGE| / max|ARM1| is the regime-comparability caveat: the share of the forward expectation term that the m=1 shortcut gets wrong on these paths.\n');
% ---- the IRF wedge: eps_i MINUS no-shock, the object the class table and the regime table show (the drift and launch terms cancel)
rep('\nIRF WEDGE (eps_i minus no-shock per quarter; the shock response of the expectation term): max over Q1-160 and over the interior Q5-160\n');
rep('%-13s %11s %11s %6s | %11s %11s %6s | %s\n', 'host', 'max|dWEDGE|', 'max|dARM1|', 'ratio', 'interior', 'max|dARM1|', 'ratio', 'dWEDGE at Q1/2/4/8/20 (native minus hand, fraction per quarter)');
irf = {};
for h = 1:numel(H)
    e = D.(H(h).name).epsi; n = D.(H(h).name).noshock; dW = (e.ARM1 - e.ARM0) - (n.ARM1 - n.ARM0); dA = e.ARM1 - n.ARM1; w = 1:160; in = 5:160;
    r1 = max(abs(dW(w)))/max(max(abs(dA(w))), 1e-300); r2 = max(abs(dW(in)))/max(max(abs(dA(in))), 1e-300);
    rep('%-13s %11.3e %11.3e %6.2f | %11.3e %11.3e %6.2f | %s\n', H(h).name, max(abs(dW(w))), max(abs(dA(w))), r1, max(abs(dW(in))), max(abs(dA(in))), r2, mat2str(dW([1 2 4 8 20]), 2));
    irf(end+1, :) = {H(h).name, max(abs(dW(w))), r1}; %#ok<AGROW>
end
[mxI, imI] = max(cell2mat(irf(:, 2)));
rep('IRF WEDGE LARGEST: %s %.3e (ratio %.2f); a ratio near 1 says the m=1 shortcut and the native form give expectation responses of the same size and different shape\n', irf{imI, 1}, mxI, irf{imI, 3});
[mx, im] = max(cell2mat(tab(:, 5)));
rep('LARGEST ratio: %s (%s) %.3f; dwelling WEDGE-S3 (M7A-comparable, 2026-10-07 report 1.061e-02 / 1.152e-02 at lag 0.5665): %s\n', tab{im, 1}, tab{im, 2}, mx, mat2str(cell2mat(tab(strcmp(tab(:, 1), 'dwelling'), 12))', 4));
rep('\nMCE WEDGE PROBE (DB2.6): %s -- 6 hosts, 2 paths | gates C-P, C-M, C-IDX and the path controls: %s\n', ifelse_(allgates, 'MEASURED', 'UNADJUDICABLE'), ifelse_(allgates, 'ALL PASS', 'A GATE FAILED'));
fclose(fid); fprintf('MCE WEDGE PROBE (DB2.6): %s\n', ifelse_(allgates, 'MEASURED', 'UNADJUDICABLE'));
save(fullfile(root, 'ledger', 'logs', 'mce_wedge_paths.mat'), 'D', 'H', 'nm', 'Y0', 'Y1');   % diagnostics only (ledger/logs is not tracked)

function v = ifelse_(c, a, b), if c, v = a; else, v = b; end, end
function PE = bwdHand(y, y0, ec, beta, Npad)
% the shipped m=1 recursion PE_t = (1-ec)*beta*PE(t+1) + ec*Delta y_t (M7A's index-fixed form: one leading point, dY(k) = Delta y_k)
    N = numel(y); g = mean(diff(y(max(1,N-19):N))); yE = [y0, y, y(N) + g*(1:Npad+2)]; dY = diff(yE); Ntot = N + Npad;
    PE = zeros(1, Ntot+1); for t = Ntot:-1:1, PE(t) = (1-ec)*beta*PE(t+1) + ec*dY(t); end, PE = PE(1:N);
end
function Z = bwdDDm(y, y0, alpha, beta, A1, cc, trend, trend0, Npad)
% the native differenced arm of order m (dd with cc = GN, dl with cc = 0): Z_t = -sum_i alpha_i beta^i Z_{t+i}
% + A1*(Delta y_t - sum_{k=1}^{m-1} (sum_{j=k}^{m-1} alpha_{j+1} beta^{j+1}) Delta y_{t+k}) + cc*Delta trend_{t-1}  (write_pac_mce_expectations.m)
% index convention (M7A's bwdDD): yE carries TWO leading points so dY(k) = Delta y_{k-1}; dY(t+1) = Delta y_t, dY(t+1+k) = Delta y_{t+k}, dTr(t) = Delta trend_{t-1}.
    m = numel(alpha); N = numel(y); g = mean(diff(y(max(1,N-19):N))); gt = mean(diff(trend(max(1,N-19):N)));
    yE = [y0, y0, y, y(N) + g*(1:Npad+m+1)]; trE = [trend0, trend0, trend, trend(N) + gt*(1:Npad+m+1)]; dY = diff(yE); dTr = diff(trE);
    w = zeros(1, max(m-1, 0)); for k = 1:m-1, w(k) = sum(alpha(k+1:m) .* beta.^((k+1:m))); end   % the double-sum weights on Delta y_{t+k}
    Ntot = N + Npad; Z = zeros(1, Ntot + m);
    for t = Ntot:-1:1
        lead = 0; for i = 1:m, lead = lead - alpha(i)*beta^i*Z(t+i); end
        fwd = dY(t+1); for k = 1:m-1, fwd = fwd - w(k)*dY(t+1+k); end
        Z(t) = lead + A1*fwd + cc*dTr(t);
    end
    Z = Z(1:N);
end
function Z = bwdLLm(y, alpha, beta, A1, Npad)
% the native level arm (kind ll): Z_t = -sum_i alpha_i beta^i Z_{t+i} + A1*A(beta)*y_t, A(beta) = 1 + sum alpha_i beta^i; flat extrapolation
    m = numel(alpha); N = numel(y); yE = [y, repmat(y(N), 1, Npad+m+1)]; Ab = 1 + sum(alpha(:)' .* beta.^(1:m)); Ntot = N + Npad; Z = zeros(1, Ntot + m);
    for t = Ntot:-1:1, lead = 0; for i = 1:m, lead = lead - alpha(i)*beta^i*Z(t+i); end, Z(t) = lead + A1*Ab*yE(t); end
    Z = Z(1:N);
end
function Z = linDDm(y, y0, alpha, beta, A1, Npad)
% C-M: the SAME differenced equations (cc = 0) as one banded linear system solved directly -- an independent check of the loop's lead indexing
    m = numel(alpha); N = numel(y); g = mean(diff(y(max(1,N-19):N))); yE = [y0, y0, y, y(N) + g*(1:Npad+m+1)]; dY = diff(yE);
    w = zeros(1, max(m-1, 0)); for k = 1:m-1, w(k) = sum(alpha(k+1:m) .* beta.^((k+1:m))); end
    Ntot = N + Npad; Mx = eye(Ntot); r = zeros(Ntot, 1);
    for t = 1:Ntot
        for i = 1:m, if t+i <= Ntot, Mx(t, t+i) = alpha(i)*beta^i; end, end     % Z_t + sum alpha_i beta^i Z_{t+i} = A1*fwd (Z beyond Ntot = 0: the settled terminal)
        fwd = dY(t+1); for k = 1:m-1, fwd = fwd - w(k)*dY(t+1+k); end, r(t) = A1*fwd;
    end
    Z = (Mx \ r)'; Z = Z(1:N);
end
function Z = linLLm(y, alpha, beta, A1, Npad)
    m = numel(alpha); N = numel(y); yE = [y, repmat(y(N), 1, Npad+m+1)]; Ab = 1 + sum(alpha(:)' .* beta.^(1:m)); Ntot = N + Npad; Mx = eye(Ntot); r = zeros(Ntot, 1);
    for t = 1:Ntot, for i = 1:m, if t+i <= Ntot, Mx(t, t+i) = alpha(i)*beta^i; end, end, r(t) = A1*Ab*yE(t); end
    Z = (Mx \ r)'; Z = Z(1:N);
end
