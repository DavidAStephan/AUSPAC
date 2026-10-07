% w37_nfa_probe -- ladder row 3.7 (research/model_build/dd_twin_port/lean/ROW_3.7.md; rulings R32, R35, R36): production's NFA block and its
% [superseded, ROW NL6-C1b/NL6-C1c (2026-09-26, SPEC_NL6-C.md sec6.3(i))]: part (A)'s CONTROL C2 below (line
% ~68) re-derives AU_TB_GAP/AU_INC_OUT_GAP/AU_NFA_GDP's OLD LINEAR laws in deviation form and checks them
% against the compiled paths to 1e-10. Since this row the compiled AU_TB_GAP is the EXACT SHE_X/SHE_M form;
% C2's algebra is NOT updated here -- this probe is in no runner (SPEC_NL6-C.md's own finding). Re-derive
% before trusting C2's number again.
% FEER leg, measured UNDER row 3.7's build inside clause3_dryrun.sh --probe. Three parts:
%   (A) CLOSED-LOOP SPLIT of AUSPAC's dAU_S_GAP into its compiled legs (shortcut, ToT, price, the new NFA leg),
%       each accumulated through the same au_s_rho recursion. C1: the legs sum to dS (1e-10). C1-N, a NEGATIVE
%       control that must be SEEN TO FAIL: the same sum WITHOUT the NFA leg misses dS on eps_ustar by > 1e-6.
%       C2: production's NFA law (au_pac.mod:2934-2938), re-evaluated in deviation form on the compiled paths of its
%       inputs, reproduces the compiled AU_TB_GAP / AU_INC_OUT_GAP / AU_NFA_GDP paths (1e-10).
%   (B) R36's GROUND, MEASURED: IRF dependence on the NFA gap's starting value (+10 pp of GDP at the launch quarter).
%   (C) R35's GROUND, R0: the monetary_irf.m exhibit's own shock (res_AU_I_GAP + its belief partner, the pin
%       file's size, T = 60), fx_phase ratio of dAU_S_GAP WITH and WITHOUT the NFA leg's accumulated contribution.
% ⚠ An ACCOUNTING split conditional on endogenous drivers (M11's scope note): it names which TERM carries a quarter.
% CWD CONTRACT: CWD = auspac/model, called BY NAME (run_w37_nfa_probe.m).
% OUTPUT: $C3DRY_OUT/w37_nfa_probe_report.txt inside the dry run, else probes/w37_nfa_probe_report_LIVE.txt.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'w37_nfa_probe: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
od = getenv('C3DRY_OUT');
if isempty(od), report = fullfile(root, 'probes', 'w37_nfa_probe_report_LIVE.txt');
else, report = fullfile(od, 'w37_nfa_probe_report.txt'); end
fid = fopen(report, 'w'); P = @(varargin) fprintf(fid, varargin{:});
P('ROW 3.7 -- the NFA block and its FEER leg (research/model_build/dd_twin_port/lean/ROW_3.7.md) -- %s\n', ...
  char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
for v = {'AU_NFA_GDP', 'AU_TB_GAP', 'AU_INC_OUT_GAP'}
    assert(any(strcmp(M_.endo_names, v{1})), 'w37_nfa_probe: %s is not in the compiled model -- 3.7 not applied', v{1});
end
rho = pval('au_s_rho'); uip = pval('au_s_uip'); spi = pval('au_s_pi'); stot = pval('au_s_tot'); snfa = pval('au_s_nfa');
th = pval('au_theta_nfa'); chi = pval('au_chi_nfa_i'); iss = pval('au_i_ss'); tps = pval('au_tp_ss');
wx = pval('au_w_x'); wm = pval('au_w_m'); wxr = pval('au_w_x_res'); pfo = pval('au_phi_fo'); wqm = pval('au_wqn_m');
rev = pval('au_nfa_reval');
P('compiled: au_s_rho %.4f au_s_uip %.6f au_s_pi %.4f au_s_tot %.4f au_s_nfa %.6e au_nfa_reval %.4f\n', rho, uip, spi, stot, snfa, rev);
L1 = @(x) [0; x(1:end-1)];
acc = @(x) filter(1, [1 -rho], x);          % C(t) = rho*C(t-1) + x(t), C(0) = 0

% ================================================================ (A)
T = 200;
[init, innov0, exon, last, ~] = auspac_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
rs = (last+1):(last+T);
IX = readtable(fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'shock_index.csv'), 'TextType', 'string');
SE = shock_defs('equivalence');
okA = true;
SHK = {'eps_ustar', 'eps_pop_bar', 'eps_i', 'eps_g', 'eps_c', 'eps_wdr'};
for shk = SHK
    sh = SE(strcmp({SE.cert}, shk{1}) & [SE.primary]); target = IX.target_size(strcmp(IX.shock, shk{1}));
    p1 = 1.0; s1 = [];
    while true
        try
            s1try = shock_run_arm(sh, p1, innov0, exon, init, T, last);
            if all(isfinite(s1try.AU_YER(rs).data)), s1 = s1try; break; end
        catch
        end
        p1 = p1 / 100; assert(p1 >= 1e-8, 'w37_nfa_probe: pass-1 failed for %s', shk{1});
    end
    b1 = shock_base_of(sh.base_kind, s1, sim0, rs, last) / p1;
    scale = target / b1; npass = 1;
    while true
        s1 = shock_run_arm(sh, scale, innov0, exon, init, T, last);
        b2 = shock_base_of(sh.base_kind, s1, sim0, rs, last); npass = npass + 1;
        err = abs(b2 - target) / abs(target);
        if err < 0.01 || npass >= 4, break, end
        scale = scale * target / b2;
    end
    d = @(v) s1.(v)(rs).data - sim0.(v)(rs).data;
    dl = @(v) log(s1.(v)(rs).data) - log(sim0.(v)(rs).data);
    dS = d('AU_S_GAP'); dSB = d('AU_S_BAR'); dN = d('AU_NFA_GDP'); dNB = d('AU_NFA_BAR');
    legs = [-uip*d('AU_I10Y_GAP'), -stot*(d('AU_PCOM_L') - d('AU_PCOM_BAR')), ...
            spi*d('AU_PI_GAP') - spi*d('AU_PI_US_GAP'), -snfa*100*(L1(dN) - L1(dNB))];
    names = {'SHORTCUT -au_s_uip*I10Y', 'TOT', 'PRICE', 'NFA (FEER) leg'};
    C = [acc(legs(:,1)), acc(legs(:,2)), acc(legs(:,3)), acc(legs(:,4))];
    c1r = max(abs(dS - sum(C, 2)));
    c1n = max(abs(dS - sum(C(:, 1:3), 2)));
    % C2: production's NFA law in deviation form on the compiled input paths
    tb = 100*(-wx*d('AU_X_GAP') + wm*(d('AU_M_O') - dl('AU_M'))) + wxr*wx*100*(d('AU_PCOM_L') - d('AU_PCOM_BAR'));
    inc = pfo*wqm*(100*d('AU_PCOM_L') + 100*d('AU_QM_GAP')) - chi*((iss + tps)/100)*L1(dN);
    nfa = zeros(T, 1); prev = 0; sprev = 0;
    for t = 1:T
        nfa(t) = (1 - th)*prev + tb(t) - inc(t) + rev*(dS(t) - sprev); prev = nfa(t); sprev = dS(t);
    end
    c2r = max([max(abs(tb - d('AU_TB_GAP'))), max(abs(inc - d('AU_INC_OUT_GAP'))), max(abs(nfa - dN))]);
    CE = readtable(fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', [shk{1} '.csv']));
    ce = CE.real_exchange_rate_pct(CE.regime == 0);
    [~, cq] = max(abs(ce(1:min(60, numel(ce)))));
    rer = dS + dSB;
    P('\n==== %s (scale %+.6g, %d passes, norm err %.2e) ; C1 %.2e ; C1-N (no NFA leg) %.2e ; C2 %.2e\n', ...
      shk{1}, scale, npass, err, c1r, c1n, c2r);
    P('RER: cert %+.6f @Q%d ; auspac %+.6f ; NFA leg %+.6f (%.1f %% of cert, %.1f %% of dS) ; nfa gap %+.4f pp\n', ...
      ce(cq), cq, rer(cq), C(cq, 4), 100*C(cq, 4)/ce(cq), 100*C(cq, 4)/dS(cq), dN(max(cq-1,1)) - dNB(max(cq-1,1)));
    for j = 1:4, P('   %-26s %+.6f\n', names{j}, C(cq, j)); end
    P('   RER Q1..Q20: %s\n', sprintf('%+.5f ', rer(1:20)));
    P('   tb/inc/nfa-gap at Q4/Q8/Q12/Q20/Q40: %s\n', sprintf('[%+.4f %+.4f %+.4f] ', ...
      [tb([4 8 12 20 40]), inc([4 8 12 20 40]), dN([4 8 12 20 40]) - dNB([4 8 12 20 40])]'));
    okA = okA && c1r < 1e-10 && c2r < 1e-10;
    if strcmp(shk{1}, 'eps_ustar'), c1n_ustar = c1n; end
end
P('\n(A) C1/C2 on all six shocks: %s ; C1-N NEGATIVE on eps_ustar (must FAIL, > 1e-6): %.3e -> %s\n', ...
  tern(okA, 'PASS', 'FAIL'), c1n_ustar, tern(c1n_ustar > 1e-6, 'SEEN TO FAIL (the NFA leg is non-zero and the split sees it)', 'DID NOT FAIL -- the leg is inert'));

% ================================================================ (B) R36
TB_ = 60; Q = 40;
[initB, innovB, exonB, lastB] = auspac_baseline(TB_);
rsB = (lastB+1):(lastB+TB_);
X = initB.data; nm = initB.name; kN = find(strcmp(nm, 'AU_NFA_GDP'), 1);
assert(~isempty(kN), 'w37_nfa_probe: AU_NFA_GDP not in init');
X(end, kN) = X(end, kN) + 10;
initB2 = dseries(X, initB.dates(1), nm);
z0 = simul_backward_model(initB,  TB_, innovB);
s0 = simul_backward_model(initB2, TB_, innovB);
cB = abs(s0.AU_NFA_GDP(rsB).data(1) - z0.AU_NFA_GDP(rsB).data(1));
P('\n(B) R36 -- a +10 pp of GDP NFA gap at %s; C: the displaced baseline starts displaced |dAU_NFA_GDP(Q1)| = %.3e : %s\n', ...
  char(lastB), cB, string(cB > 1));
worstB = 0;
for w = {'eps_i', 'eps_ustar', 'eps_pop_bar', 'eps_g'}
    sh = SE(find(strcmp({SE.cert}, w{1}) & [SE.primary], 1));
    z1 = shock_run_arm(sh, 1e-2, innovB, exonB, initB,  TB_, lastB);
    s1b = shock_run_arm(sh, 1e-2, innovB, exonB, initB2, TB_, lastB);
    for v = {'AU_S_GAP', 'AU_X', 'AU_PI_AU'}
        if strcmp(v{1}, 'AU_X')
            iz = 100*(log(z1.AU_X(rsB).data) - log(z0.AU_X(rsB).data)); is = 100*(log(s1b.AU_X(rsB).data) - log(s0.AU_X(rsB).data));
        else
            iz = z1.(v{1})(rsB).data - z0.(v{1})(rsB).data; is = s1b.(v{1})(rsB).data - s0.(v{1})(rsB).data;
        end
        dd = max(abs(is(1:Q) - iz(1:Q))); mm = max(abs(iz(1:Q)));
        worstB = max(worstB, dd / max(mm, eps));
        P('   %-12s %-9s max|IRF_S - IRF_Z| %.3e vs max|IRF_Z| %.3e (rel %.2e)\n', w{1}, v{1}, dd, mm, dd / max(mm, eps));
    end
end
P('(B) worst relative IRF dependence on a +10 pp NFA-gap start: %.2e\n', worstB);

% ================================================================ (C) R35 ground, R0
pintxt = fileread(fullfile(repo, 'auspac', 'ported', 'CURRENT_IRF_PINS.txt'));   % monetary_irf.m:25's own source
tok = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
assert(~isempty(tok), 'w37_nfa_probe: shock convention not found in CURRENT_IRF_PINS.txt');
shock_size = str2double(tok{1});
Tc = 60;
[initC, innovC, exonC, lastC] = auspac_baseline(Tc);
rsC = (lastC+1):(lastC+Tc);
c0 = simul_backward_model(initC, Tc, innovC);
ishk = find(ismember(exonC, [{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')]));
assert(numel(ishk) == 2, 'w37_nfa_probe (C): expected res_AU_I_GAP and its belief partner');
X1 = innovC.data; X1(1, ishk) = X1(1, ishk) + shock_size;
c1 = simul_backward_model(initC, Tc, dseries(X1, lastC+1, exonC));
irf_s = c1.AU_S_GAP(rsC).data - c0.AU_S_GAP(rsC).data;
dNc = c1.AU_NFA_GDP(rsC).data - c0.AU_NFA_GDP(rsC).data; dNBc = c1.AU_NFA_BAR(rsC).data - c0.AU_NFA_BAR(rsC).data;
nfa_c = acc(-snfa*100*(L1(dNc) - L1(dNBc)));
ratio = @(x) max(max(x), 0) / max(abs(min(x)), eps);
phpin = fileread(fullfile(root, 'aux', 'fx_phase_pin.txt'));
t0 = regexp(phpin, '(?m)^R0 \|\s*([-+0-9.eE]+)\s*\|\s*([-+0-9.eE]+)', 'tokens', 'once');
P('\n(C) R35 ground, R0 (monetary_irf.m''s shock %.4f/q on res_AU_I_GAP + partner, T = %d; AU_S_GAP as that exhibit):\n', shock_size, Tc);
P('   fx_phase ratio WITH the NFA leg %.6f (hump %+.6f @Q%d, trough %+.6f @Q%d) ; WITHOUT it %.6f ; pinned R0 %s tol %s\n', ...
  ratio(irf_s), max(irf_s), find(irf_s == max(irf_s), 1), min(irf_s), find(irf_s == min(irf_s), 1), ratio(irf_s - nfa_c), t0{1}, t0{2});
P('   R35 (i) without-leg ratio <= pinned : %s ; (ii) with-leg ratio < 1.0 : %s ; FX_Q1 dS(1) %+.6e (NFA leg at Q1 %+.1e)\n', ...
  string(ratio(irf_s - nfa_c) <= str2double(t0{1}) + 1e-12), string(ratio(irf_s) < 1), irf_s(1), nfa_c(1));
P('\nW37 PROBE: (A) %s\n', tern(okA && c1n_ustar > 1e-6, 'PASS', 'FAIL'));
fclose(fid); type(report);
if ~(okA && c1n_ustar > 1e-6), error('w37_nfa_probe: part (A) controls failed -- see the report'); end

function s = tern(c, a, b), if c, s = a; else, s = b; end, end
