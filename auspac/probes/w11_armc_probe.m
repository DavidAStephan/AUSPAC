% w11_armc_probe — completion workflow TIER 1, rows W1.1 (ARM C) and W1.3 (the eps_ustar policy-rule
% decomposition). research/model_build/dd_twin_port/lean/ROW_W1.1.md. A MEASUREMENT: no model change, no battery, no token.
%
% ⭐ ARM C gives AUSPAC production's OWN eps_ustar OBJECT: production fires
%   u_star_gap = 0.97*u_star_gap(-1) + eps_ustar   (au_pac.mod:2714), normalised on u_star_gap @Q1
%   (research/comparators/standard_shocks_2026-08-19/make_shock_csvs.m:104, target -1.00)
% and AUSPAC has carried that law since M6 STAGE 7 STEP K (supply.mod:454, au_rho_ustar = 0.97),
% fired by res_AU_USTAR, which NO certified arm fires (supply.mod:482). ARM A (the PRIMARY, a wall)
% steps the exogenous LEVEL AU_UBAR permanently; ARM B decays AU_UBAR at 0.97 from outside.
%
% ⛔ THE PRE-REGISTERED STRUCTURAL PREDICTION, and it is meant to be able to fail. In the compiled joint
% model AU_UBAR and AU_USTAR_GAP are each READ ONLY through AU_UBAR_EFF = AU_UBAR + AU_USTAR_GAP (plus
% the report-only AU_NAIRU_REP). So ARM C (res through the AR law) and ARM B (the same 0.97 decay,
% imposed from outside) put the IDENTICAL AU_UBAR_EFF path into every equation, and ARM C at rho = 1
% puts ARM A's. K2 and K3 test that; a difference means some equation reads the two objects apart.
%
% CWD CONTRACT: CWD = auspac/model, called BY NAME with parity/ on the path (run_w11_armc_probe.m).
% OUTPUT: probes/w11_armc_probe_report_<W11_TAG>.txt, default tag LIVE -- never a dated file by default
% (the P38_AUSPAC_TAG lesson: a default path once overwrote cited evidence).
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'w11_armc_probe: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
csvdir = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv');
tag = getenv('W11_TAG'); if isempty(tag), tag = 'LIVE'; end
report = fullfile(root, 'probes', ['w11_armc_probe_report_' tag '.txt']);
fid = fopen(report, 'w'); P = @(varargin) fprintf(fid, varargin{:});
P('W1.1 ARM C + W1.3 POLICY-RULE DECOMPOSITION (research/model_build/dd_twin_port/lean/ROW_W1.1.md) -- tag %s -- %s\n', tag, ...
  char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
[~, twh] = system(sprintf('cd %s && git hash-object auspac/model/consumption_joint.mod', repo));
P('AUSPAC .mod: git hash-object = %s\n', strtrim(twh));

% ---- C0: the new mode is ADDITIVE -- the battery's own modes are untouched prefixes ----
S0 = shock_defs(); SE = shock_defs('equivalence'); SC = shock_defs('armC');
% ⚠ isequalN, NOT isequal: every arm carries decay = NaN, and isequal(NaN, NaN) is FALSE -- the first
% trial run of this probe aborted on a C0 that could never have passed. And every conjunct is PRINTED
% (§H trap 7): that first abort printed one `false` for a four-way && and said nothing about which.
c0a = numel(SC) == numel(S0) + 1; c0b = isequaln(SC(1:numel(S0)), S0);
c0c = numel(SE) == numel(S0) + 3; c0d = isequaln(SE(1:numel(S0)), S0);
c0 = c0a && c0b && c0c && c0d;
P('C0 numel(armC) = numel() + 1 : %s ; armC(1:%d) == shock_defs() : %s ; numel(equivalence) = numel() + 3 : %s ; equivalence(1:%d) == shock_defs() : %s  => %s\n', ...
  string(c0a), numel(S0), string(c0b), string(c0c), numel(S0), string(c0d), string(c0));
assert(c0, 'w11_armc_probe: C0 FAILED -- the new mode is not additive');

T = 200;
[init, innov0, exon, last, ~] = auspac_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
rs = (last+1):(last+T);
[LEGS, ~] = shock_legs(rs);
IX = readtable(fullfile(csvdir, 'shock_index.csv'), 'TextType', 'string');
target = IX.target_size(strcmp(IX.shock, 'eps_ustar'));
C = readtable(fullfile(csvdir, 'eps_ustar.csv')); C = shock_cert_derived(C); C = C(C.regime == 0, :);
U = SC(strcmp({SC.cert}, 'eps_ustar'));
arms = {U.arm};
P('eps_ustar arms: %s ; certified target %+.4f (READ from shock_index.csv) ; T = %d\n', strjoin(arms, ', '), target, T);

% ---- two-pass normalisation per arm, the equivalence battery's own loop (up to four passes) ----
rho0 = pval('au_rho_ustar');
runs = struct('name', {}, 'sim', {}, 'scale', {}, 'err', {});
armlist = {'A', 'B', 'C', 'C1'};
for a = 1:numel(armlist)
    nm = armlist{a};
    if strcmp(nm, 'C1')
        sh = U(strcmp(arms, 'C')); set_param_value('au_rho_ustar', 1.0);
    else
        sh = U(strcmp(arms, nm));
    end
    s1 = shock_run_arm(sh, 1.0, innov0, exon, init, T, last);
    b1 = shock_base_of(sh.base_kind, s1, sim0, rs, last);
    scale = target / b1; npass = 1;
    while true
        s1 = shock_run_arm(sh, scale, innov0, exon, init, T, last);
        b2 = shock_base_of(sh.base_kind, s1, sim0, rs, last); npass = npass + 1;
        err = abs(b2 - target) / abs(target);
        if err < 1e-3 || npass >= 4, break, end
        scale = scale * target / b2;
    end
    if strcmp(nm, 'C1'), set_param_value('au_rho_ustar', rho0); end
    runs(end+1) = struct('name', nm, 'sim', s1, 'scale', scale, 'err', err); %#ok<SAGROW>
    P('  ARM %-2s base %-18s scale %+.8g  achieved err %.2e after %d passes\n', nm, sh.base_kind, scale, err, npass);
end
P('  au_rho_ustar restored to %.4f after the rho = 1 arm (read back: %.4f)\n', rho0, pval('au_rho_ustar'));
assert(abs(pval('au_rho_ustar') - rho0) < 1e-15, 'w11_armc_probe: rho_ustar not restored');
R = containers.Map(armlist, num2cell(1:numel(armlist)));
d = @(nm, v) runs(R(nm)).sim.(v)(rs).data - sim0.(v)(rs).data;

% ---- K1: ARM C rides the channel the legs ride, and ONLY through it ----
P('\nK1 ARM C moves AU_UBAR_EFF and AU_NSTAR_L (else it is not the channel the legs ride):\n');
P('   max|dAU_UBAR_EFF| %.6e  max|dAU_NSTAR_L| %.6e  max|dAU_USTAR_GAP| %.6e  max|dAU_UBAR| %.3e (must be 0)\n', ...
  max(abs(d('C','AU_UBAR_EFF'))), max(abs(d('C','AU_NSTAR_L'))), max(abs(d('C','AU_USTAR_GAP'))), max(abs(d('C','AU_UBAR'))));
P('   ARM A for contrast: max|dAU_USTAR_GAP| %.3e (must be 0)  max|dAU_UBAR| %.6e\n', ...
  max(abs(d('A','AU_USTAR_GAP'))), max(abs(d('A','AU_UBAR'))));
k1 = max(abs(d('C','AU_UBAR_EFF'))) > 0.5 && max(abs(d('C','AU_NSTAR_L'))) > 1e-4 && max(abs(d('C','AU_UBAR'))) == 0 ...
     && max(abs(d('A','AU_USTAR_GAP'))) == 0;
P('   K1 : %s\n', string(k1));
effBC = max(abs(d('B','AU_UBAR_EFF') - d('C','AU_UBAR_EFF')));
effAC1 = max(abs(d('A','AU_UBAR_EFF') - d('C1','AU_UBAR_EFF')));
P('   the INSTRUMENT PATHS: max|dAU_UBAR_EFF(B) - dAU_UBAR_EFF(C)| %.3e ; max|(A) - (C, rho = 1)| %.3e\n', effBC, effAC1);

% ---- the legs, every arm, at the CERTIFIED peak quarter and at AUSPAC argmax ----
P('\nTHE eps_ustar LEGS -- auspac at the CERTIFIED peak quarter (the object clause 3''s t1b reads), then argmax\n');
P('  %-24s %-18s | %-11s %-11s %-11s %-11s | argmax A / B / C\n', 'leg', 'cert @Q', 'A@cQ', 'B@cQ', 'C@cQ', 'C(rho=1)@cQ');
maxBC = 0; maxAC1 = 0; LV = struct();
for j = 1:size(LEGS, 1)
    cname = LEGS{j,1};
    if isempty(LEGS{j,3}) || ~ismember(cname, C.Properties.VariableNames), continue, end
    cv = C.(cname); [~, cq] = max(abs(cv)); cp = cv(cq);
    x = struct();
    for a = 1:numel(armlist), x.(armlist{a}) = LEGS{j,3}(runs(a).sim, sim0); end
    maxBC = max(maxBC, max(abs(x.B - x.C))); maxAC1 = max(maxAC1, max(abs(x.A - x.C1)));
    am = @(v) sprintf('%+.4f@Q%d', v(find(abs(v) == max(abs(v)), 1)), find(abs(v) == max(abs(v)), 1));
    P('  %-24s %+9.6f @Q%-4d | %+11.6f %+11.6f %+11.6f %+11.6f | %s / %s / %s\n', cname, cp, cq, ...
      x.A(cq), x.B(cq), x.C(cq), x.C1(cq), am(x.A), am(x.B), am(x.C));
    LV.(cname) = struct('cert', cp, 'cq', cq, 'A', x.A(cq), 'C', x.C(cq));
end
P('\nK2 ARM B vs ARM C, max |leg difference| over every leg and quarter : %.3e\n', maxBC);
P('   (the workflow''s control reads "ARM B and ARM C must DIFFER, or the new arm adds nothing")\n');
P('K3 ARM C at rho = 1 vs ARM A, max |leg difference|                  : %.3e\n', maxAC1);

% ---- W1.1's verdict object: the three ROOT-A legs under the commensurable instrument ----
% DELTA = the move row 3.8C's (beta) port produced on each leg UNDER ARM A (L55A, research/model_build/dd_twin_port/lean/ROW_3.8C.md
% P3) -- the move that killed it. A leg is NOT FRAGILE under ARM C iff it is sign-correct AND its margin
% exceeds that move. [inferred] transfer: the move under ARM C itself is UNMEASURED (no stage on the tree).
DELTA = struct('exports_pct', -0.014238 - 0.035158, 'policy_rate_ann_pp', 0.054985 - (-0.166263), ...
               'policy_rate_qtr_pp', 0.013746 - (-0.041566), 'real_exchange_rate_pct', -0.004181 - 0.026623);
P('\nW1.1 VERDICT OBJECT -- NOT FRAGILE iff sign(C@cQ) = sign(cert) AND |C@cQ| > |3.8C''s ARM-A move|\n');
fl = fieldnames(DELTA); nf = 0; nw = 0;
for i = 1:numel(fl)
    v = LV.(fl{i}); sok = sign(v.C) == sign(v.cert); marg = abs(v.C) > abs(DELTA.(fl{i}));
    cls = 'NOT FRAGILE'; if ~sok, cls = 'SIGN-WRONG UNDER C'; nw = nw + 1; elseif ~marg, cls = 'FRAGILE'; nf = nf + 1; end
    P('  %-24s cert %+9.6f  A@cQ %+10.6f  C@cQ %+10.6f  (%5.1f %% of cert)  |3.8C move| %.6f  => %s\n', fl{i}, ...
      v.cert, v.A, v.C, 100*v.C/v.cert, abs(DELTA.(fl{i})), cls);
end

% ---- W1.3: the Taylor rule's legs, per arm. AU_I_GAP = rho*I(-1) + pi_r*PI_GAP(-1) + u_r*U_GAP(-1) + res.
% Each input's contribution is ACCUMULATED through the rule's own lag, so the parts sum to dI exactly.
rho = pval('au_taylor_rho'); pir = pval('au_taylor_pi_r'); ur = pval('au_taylor_u_r');
P('\nW1.3 THE POLICY RULE''S LEGS (au_taylor_rho %.4f, pi_r %.6f, u_r %.6f -- READ via pval)\n', rho, pir, ur);
for a = 1:3
    nm = armlist{a};
    dI = d(nm, 'AU_I_GAP'); dPI = d(nm, 'AU_PI_GAP'); dU = d(nm, 'AU_U_GAP');
    cp = zeros(T,1); cu = zeros(T,1);
    for t = 2:T, cp(t) = rho*cp(t-1) + pir*dPI(t-1); cu(t) = rho*cu(t-1) + ur*dU(t-1); end
    res = max(abs(dI(2:end) - cp(2:end) - cu(2:end)));
    [~, tq] = max(abs(dI)); cq = LV.policy_rate_ann_pp.cq;
    P('  ARM %s: identity residual max|dI - (pi part + u part)| over Q2..Q%d = %.3e\n', nm, T, res);
    P('         @Q%-3d (auspac argmax) dI %+.6f = pi %+.6f (%5.1f %%) + u %+.6f (%5.1f %%) ; dU_GAP(Q1) %+.6f\n', ...
      tq, dI(tq), cp(tq), 100*cp(tq)/dI(tq), cu(tq), 100*cu(tq)/dI(tq), dU(1));
    P('         @Q%-3d (cert peak)   dI %+.6f = pi %+.6f (%5.1f %%) + u %+.6f (%5.1f %%)\n', ...
      cq, dI(cq), cp(cq), 100*cp(cq)/dI(cq), cu(cq), 100*cu(cq)/dI(cq));
end
P('\nW1.1 ARM C PROBE: K1 %s ; K2 max|B-C| %.3e ; K3 max|A-C(rho=1)| %.3e ; fragile %d, sign-wrong %d of %d\n', ...
  string(k1), maxBC, maxAC1, nf, nw, numel(fl));
fclose(fid);
