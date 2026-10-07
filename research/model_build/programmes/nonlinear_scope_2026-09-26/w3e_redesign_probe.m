% w3e_redesign_probe -- SPEC_W3E_R.md §3 + Amendment 1, under ruling R109 (register §1.-641). NO MODEL CHANGE.
% Measures the redesigned W3e (W3E-R) on the UNCHANGED record: each PAC host's target-growth deviation dg under the
% gate's permanent +10 % commodity-trend shock, on the FIXED geometry G-B (M Q96-105, L1 Q146-155, L2 Q196-205, DW 50)
% at T* = 320 with witness 380. rho1 = (E(L1)/E(M))^(1/50), rho2 = (E(L2)/E(L1))^(1/50), E(W) = max|dg| over
% [W_start, L2_end]. R109: rho_bar = min(0.995, sqrt(max rho of the controls IH and N_MKT)) -- the root with twice
% the slower control's half-life, capped. G-A and G-B at 260 are MEASURED and REPORTED only; they select nothing.
%
% ⚠ CWD = auspac/model, called BY NAME, under caffeinate, one MATLAB at a time, never beside a battery:
%   matlab -batch "addpath('<dynare>/matlab'); addpath('<this dir>'); w3e_redesign_probe"
% ⚠ Construction byte-identical to pf_gates_auspac.m (setup :38, ramp control :51, permanent :123-131, W2 :92-93);
%   controls at 260/320/380 are GROWN by pf_grow_continue in 60-q steps (the gate's own W1 chain-B device, :60).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'w3e_redesign_probe: CWD must be auspac/model');
root = fileparts(pwd);
addpath(root); addpath(fullfile(root, 'parity'));
outdir = fileparts(mfilename('fullpath'));
out = fullfile(outdir, 'w3e_redesign_probe_report.txt');
fid = fopen(out, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('w3e_redesign_probe (W3E-R) | %s | SPEC_W3E_R.md sec3 + Amendment 1, R109 | CWD=%s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), pwd);
[~, sha] = system('git hash-object consumption_joint.mod'); sha = strtrim(sha);
[~, dirty] = system('git status --porcelain -- ../model ../blocks ../simulation ../data ../gates');
frep('consumption_joint.mod %s\n', sha);
stopmsg = '';
if ~startsWith(sha, '4a329d5e18f9'), stopmsg = 'K0 blob is not the record 4a329d5e18f9'; end
if ~isempty(strtrim(dirty)), frep('  tree status (model/blocks/simulation/data/gates):\n%s\n', dirty); stopmsg = 'dirty tree'; end
frep('K0 record blob and clean tree : %s\n\n', string(isempty(stopmsg)));

global M_
hosts = {'AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_N_MKT','AU_PQ_NM'};
ctrls = {'AU_IH','AU_N_MKT'};
GB = [96 105; 146 155; 196 205]; DWB = 50; GA = [56 65; 86 95; 116 125]; DWA = 30;
Wrev = 186:190; pshk = log(1.10);
% K1 targets: w3e_horizon_probe_report.txt ARM H-a (the shipped construction on this blob)
K1T = struct('AU_HH_COR', 1.2549e-02, 'AU_IB_M', 3.0125e-09, 'AU_IB_NM', 4.9477e-02, 'AU_IH', 9.7753e-04, ...
             'AU_N_MKT', 3.9040e-02, 'AU_PQ_NM', 8.2682e-04);
% K2 targets: gates/pf_gates_auspac_report.txt (run stamp 2026-09-26 17:23:08, L155A) W3d2 rows, printed "Q50/Q100/Q190"
% = diff(dv)(n) = dg_{n+1}
K2T = struct('AU_HH_COR', [1.567e-06 -1.886e-05 -5.914e-06], 'AU_IB_M', [5.430e-05 2.799e-07 2.132e-11], ...
             'AU_IB_NM', [-1.072e-04 -6.878e-05 -8.683e-06], 'AU_IH', [-2.508e-06 -2.991e-06 -3.206e-07], ...
             'AU_N_MKT', [2.285e-05 1.165e-05 6.250e-06], 'AU_PQ_NM', [-4.193e-07 -1.497e-07 9.288e-09]);
tim = {};

if isempty(stopmsg)
try
    % ---------------------------------------------------------------- P0/P1: T = 200, the gate's construction
    t0 = tic; S = pf_exhibit_setup(200); tim(end+1,:) = {'setup(200)', toc(t0)};
    ipc = find(strcmp(S.xnames, 'res_AU_PCOM_BAR')); assert(~isempty(ipc), 'res_AU_PCOM_BAR');
    aP = S.a; aP.Xall(1, ipc) = aP.Xall(1, ipc) + pshk;
    pen = M_.endo_names(S.a.ipe);
    rel = [];
    t0 = tic; [C200, d] = pf_solve_ramp(200, S.a, S.fullb); rel(end+1) = d.relres; tim(end+1,:) = {'control 200 (ramp)', toc(t0)};
    b = S.fullb; b.guess = C200.endo_simul;
    t0 = tic; [P200, d] = pf_solve_auspac(200, aP, b); rel(end+1) = d.relres; tim(end+1,:) = {'permanent 200', toc(t0)};
    sol = struct('T', 200, 'C', C200.endo_simul, 'P', P200.endo_simul);
    % ---------------------------------------------------------------- P2: the chain 260 / 320 / 380
    Cprev = C200.endo_simul; Tprev = 200;
    for Tn = [260 320 380]
        b = S.fullb; b.guess = pf_grow_continue(Cprev, S.mlP, Tprev, Tn, S.a.mldP);
        t0 = tic; [Cn, d] = pf_solve_auspac(Tn, S.a, b); rel(end+1) = d.relres; tim(end+1,:) = {sprintf('control %d (grown)', Tn), toc(t0)}; %#ok<AGROW>
        b = S.fullb; b.guess = Cn.endo_simul;
        t0 = tic; [Pn, d] = pf_solve_auspac(Tn, aP, b); rel(end+1) = d.relres; tim(end+1,:) = {sprintf('permanent %d', Tn), toc(t0)}; %#ok<AGROW>
        sol(end+1) = struct('T', Tn, 'C', Cn.endo_simul, 'P', Pn.endo_simul); %#ok<AGROW>
        Cprev = Cn.endo_simul; Tprev = Tn;
    end
    frep('RELRES (every solve): max %.3e (wall 1e-10) : %s\n', max(rel), string(max(rel) < 1e-10));
    if max(rel) >= 1e-10, error('W3ER:stop', 'a solve relres >= 1e-10 (VOID arm)'); end

    % ---------------------------------------------------------------- per-solve dg and legacy ratio
    G = cell(numel(sol), numel(hosts)); LV = G; LEG = nan(numel(sol), numel(hosts)); EC = nan(1, numel(hosts));
    for s = 1:numel(sol)
        for k = 1:numel(hosts)
            [G{s,k}, LV{s,k}, LEG(s,k), EC(k)] = host_dg(sol(s), S, hosts{k}, pen, Wrev);
        end
    end
    % K1
    frep('\nK1 legacy ratios at T=200 vs ARM H-a (rel 2e-4 or abs 1e-12):\n');
    k1 = true;
    for k = 1:numel(hosts)
        tgt = K1T.(hosts{k}); ok = abs(LEG(1,k) - tgt) <= max(2e-4*abs(tgt), 1e-12); k1 = k1 && ok;
        frep('  %-10s %.4e vs %.4e : %s\n', hosts{k}, LEG(1,k), tgt, string(ok));
    end
    % K2
    frep('K2 dg(51/101/191) at T=200 vs the gate''s W3d2 Q50/Q100/Q190 (rel 1e-3):\n');
    k2 = true;
    for k = 1:numel(hosts)
        g = G{1,k}; v = g([51 101 191]); tgt = K2T.(hosts{k}); ok = all(abs(v - tgt) <= 1e-3*abs(tgt) + 1e-14); k2 = k2 && ok;
        frep('  %-10s %+.4e %+.4e %+.4e vs %+.3e %+.3e %+.3e : %s\n', hosts{k}, v, tgt, string(ok));
    end
    % K3 (s = 2 is T = 260)
    kib = find(strcmp(hosts, 'AU_IB_NM')); g = G{2,kib};
    k3a = abs(g(190) - (-1.3896e-05)) <= 1e-4*1.3896e-05 + 5e-10; k3b = abs(LEG(2,kib) - 1.1039e-01) <= 1e-4*1.1039e-01 + 5e-6;
    frep('K3 at T=260: dg_IBNM(190) %.5e vs -1.3896e-05 : %s | legacy IB_NM %.5e vs 1.1039e-01 : %s\n', g(190), string(k3a), LEG(2,kib), string(k3b));
    if ~(k1 && k2 && k3a && k3b), error('W3ER:stop', 'a K control failed (K1 %d K2 %d K3 %d/%d)', k1, k2, k3a, k3b); end

    % ---------------------------------------------------------------- P4: statistics per geometry and horizon
    ST = struct();
    frep('\nSTATISTICS (dg = the host TARGET''s growth deviation, permanent minus control; E = forward envelope max|dg|)\n');
    for s = 1:numel(sol)
        for gi = 1:2
            if gi == 1, W = GB; DW = DWB; gn = 'GB'; else, W = GA; DW = DWA; gn = 'GA'; end
            if W(3,2) > sol(s).T - 40 && gi == 1 && sol(s).T < 260, continue; end
            if gi == 2 && sol(s).T > 260, continue; end
            key = sprintf('%s_%d', gn, sol(s).T);
            ST.(key) = win_stats(G(s,:), W, DW);
            frep('  %s (T=%d):\n', key, sol(s).T);
            print_stats(fid, hosts, ST.(key), EC);
        end
    end
    invf = @(a, b) inv_of(ST.(a), ST.(b));
    [iGA, dmA] = invf('GA_200', 'GA_260'); [iB1, dm1] = invf('GB_260', 'GB_320'); [iB2, dm2] = invf('GB_320', 'GB_380');
    frep('\nINVARIANCE (max over scored hosts and windows of |E(T2)-E(T1)|/E(T2); bar 1e-2; DUST mismatch voids):\n');
    frep('  G-A (200,260) %.3e dust-mismatch %d [REPORTED]\n  G-B (260,320) %.3e dust-mismatch %d [REPORTED]\n', iGA, dmA, iB1, dm1);
    wit = iB2 < 1e-2 && ~dm2;
    frep('  G-B (320,380) %.3e dust-mismatch %d : %s   <== the ruled witness\n', iB2, dm2, ternary(wit, 'INVARIANT', 'NOT INVARIANT'));
    st = ST.GB_320; s380 = ST.GB_380;
    frep('  implied contamination root per host from the (320,380) envelope pair (|dE|/E ~ q^60): ');
    for k = 1:numel(hosts)
        if ~st.dust(k), dE = max(abs(s380.E(k,:) - st.E(k,:)) ./ s380.E(k,:)); frep('%s %.4f; ', hosts{k}, dE^(1/60)); end
    end
    frep('\n');
    if ~wit, error('W3ER:stop', 'witness not invariant at (320,380)'); end

    % ---------------------------------------------------------------- R109: the bar from the controls
    ic = find(ismember(hosts, ctrls));
    assert(~any(st.dust(ic)), 'a control is DUST');
    rc = max(max(st.rho(ic,:)));
    rbar = min(0.995, sqrt(rc));
    hlc = log(0.5)/log(rc); hlb = log(0.5)/log(rbar);
    frep('\nR109 BAR: slower control max rho %.5f (half-life %.1f q) -> sqrt %.5f (half-life %.1f q), cap 0.995 -> rho_bar = %.5f\n', ...
         rc, hlc, sqrt(rc), 2*hlc, rbar);
    frep('  [the pre-R109 "comfort" line (controls max rho <= 0.990), REPORTED: IH %.5f, N_MKT %.5f]\n', ...
         max(st.rho(strcmp(hosts,'AU_IH'),:)), max(st.rho(strcmp(hosts,'AU_N_MKT'),:)));

    % ---------------------------------------------------------------- P6: controls at T* = 320
    s320 = find([sol.T] == 320);
    kbm = find(strcmp(hosts, 'AU_IB_M'));
    iels = find(strcmp(M_.endo_names, 'AU_ELS_L'), 1);
    dels = max(abs(sol(s320).P(iels, S.mlP+(1:320)) - sol(s320).C(iels, S.mlP+(1:320))));
    lam = pval('au_lambda_pcom');
    g = G{s320,kbm}; lv = LV{s320,kbm};
    rk5 = (max(abs(g(56:60)))/max(abs(g(21:60))))^(1/35); k5 = abs(rk5 - (1 - lam)) <= 1e-3 && dels < 1e-12;
    rk5n = (max(abs(lv(56:60)))/max(abs(lv(21:60))))^(1/35); k5n = rk5n > 0.999;
    frep('\nK5 known root AU_IB_M %.5f vs 1-au_lambda_pcom %.5f (condition: max|dev AU_ELS_L| %.2e < 1e-12) : %s\n', rk5, 1-lam, dels, string(k5));
    frep('K5-neg (arithmetic sanity: the LEVEL fed in, reads 1.0 for any monotone level) %.5f > 0.999 : %s\n', rk5n, string(k5n));
    % NC4 (arithmetic): a synthetic permanent component on every scored host
    nsc = 0; nf = 0;
    for k = 1:numel(hosts)
        if st.dust(k), continue; end
        nsc = nsc + 1; g = G{s320,k};
        gs = g + 20*st.E(k,2)*sign(g(GB(3,2)));
        z = win_stats({gs}, GB, DWB); nf = nf + (max(z.rho) > rbar);
    end
    nc4 = nsc > 0 && nf == nsc;
    frep('NC4 (arithmetic) synthetic permanent component: %d of %d scored hosts FAIL : %s\n', nf, nsc, ternary(nc4, 'FIRES', 'DOES NOT FIRE'));
    % NC-S2: Aitken returns an injected constant (exact by translation) where conditioned
    frep('NC-S2 Aitken on an injected c = 0.5 E(L2): ');
    for k = 1:numel(hosts)
        if st.dust(k), continue; end
        g = G{s320,k}; c0 = 0.5*st.E(k,3); z0 = win_stats({g}, GB, DWB); z1 = win_stats({g + c0}, GB, DWB);
        if z1.cond, frep('%s dc/c %.3f; ', hosts{k}, (z1.chat - ternary(z0.cond, z0.chat, 0))/c0); else, frep('%s ill-conditioned; ', hosts{k}); end
    end
    frep('\n');
    % NC-R: a REAL permanent pcom growth change through the whole model (the gate's data-path negative control)
    aR = aP; aR.Xall(1:end, ipc) = aR.Xall(1:end, ipc) + 2.5e-4;
    b = S.fullb; b.guess = sol(s320).P;
    t0 = tic; [PR, d] = pf_solve_auspac(320, aR, b); tim(end+1,:) = {'NC-R permanent growth 320', toc(t0)};
    frep('NC-R relres %.3e\n', d.relres);
    if d.relres >= 1e-10, error('W3ER:stop', 'NC-R solve relres >= 1e-10'); end
    solR = struct('T', 320, 'C', sol(s320).C, 'P', PR.endo_simul);
    GR = cell(1, numel(hosts));
    for k = 1:numel(hosts), GR{k} = host_dg(solR, S, hosts{k}, pen, Wrev); end
    zR = win_stats(GR, GB, DWB);
    frep('  NC-R per host (max rho; N2 c-hat):\n'); print_stats(fid, hosts, zR, EC);
    ncr = max(zR.rho(kbm,:)) >= 0.999;
    frep('  NC-R AU_IB_M max rho %.5f >= 0.999 : %s | N2 c-hat %.4e vs 0.9949*2.5e-4 = %.4e [inferred elasticity; REPORTED]\n', ...
         max(zR.rho(kbm,:)), ternary(ncr, 'FIRES', 'DOES NOT FIRE'), zR.chat(kbm), 0.9949*2.5e-4);
    % PC: W2's transitory monetary shock at T* -- every host must PASS or be DUST
    b = S.fullb; b.shock = true; b.guess = sol(s320).C;
    t0 = tic; [SPC, d] = pf_solve_auspac(320, S.a, b); tim(end+1,:) = {'PC transitory 320', toc(t0)};
    if d.relres >= 1e-10, error('W3ER:stop', 'PC solve relres >= 1e-10'); end
    solS = struct('T', 320, 'C', sol(s320).C, 'P', SPC.endo_simul);
    GS = cell(1, numel(hosts));
    for k = 1:numel(hosts), GS{k} = host_dg(solS, S, hosts{k}, pen, Wrev); end
    zS = win_stats(GS, GB, DWB);
    frep('  PC (transitory monetary shock) per host:\n'); print_stats(fid, hosts, zS, EC);
    pc = all(zS.dust | max(zS.rho, [], 2) <= rbar);
    frep('  PC every host PASS or DUST under rho_bar %.5f : %s\n', rbar, string(pc));
    % K-G: ramp-built control at 320 vs the chained one -> the dg noise floor
    t0 = tic; [CG, d] = pf_solve_ramp(320, S.a, S.fullb); tim(end+1,:) = {'K-G control 320 (ramp)', toc(t0)};
    Y1 = CG.endo_simul(:, S.mlP+(1:320)); Y2 = sol(s320).C(:, S.mlP+(1:320));
    % W1's OWN metric (pf_gates_auspac.m:70-75): per variable, max|diff| / max(1, max|path|). Run 1 of this probe used an
    % element-wise |diff|/max(|y|,1e-8) instead -- NOT W1's metric -- and STOPPED on it (5.1e-6); kept REPORTED below.
    kgrel = 0;
    for kgi = 1:size(Y1, 1), kgrel = max(kgrel, max(abs(Y1(kgi,:) - Y2(kgi,:))) / max(1, max(abs(Y2(kgi,:))))); end
    kgel = max(abs(Y1(:) - Y2(:)) ./ max(abs(Y2(:)), 1e-8));
    frep('\nK-G ramp vs chained control at 320: relres %.3e, worst W1-metric deviation %.3e (W1 bar 1e-8) : %s\n', d.relres, kgrel, string(kgrel < 1e-8));
    frep('  [REPORTED: the run-1 element-wise metric |diff|/max(|y|,1e-8) = %.3e]\n', kgel);
    kgok = kgrel < 1e-8; floorok = true;
    frep('  dg noise floor per host (max|dg(ramp ctrl) - dg(chained ctrl)| over Q1-Q205) vs E(L2):\n');
    solG = struct('T', 320, 'C', CG.endo_simul, 'P', sol(s320).P);
    for k = 1:numel(hosts)
        gg = host_dg(solG, S, hosts{k}, pen, Wrev); fl = max(abs(gg(1:205) - G{s320,k}(1:205)));
        ok = st.dust(k) || st.E(k,3) >= 100*fl; floorok = floorok && ok;
        frep('    %-10s floor %.3e  E(L2) %.3e  (>= 100x floor or DUST) : %s\n', hosts{k}, fl, st.E(k,3), string(ok));
    end

    % ---------------------------------------------------------------- P7: the verdict on the record
    frep('\n================================================================================\n');
    frep('VERDICT TABLE (record L155A, G-B T*=320, rho_bar %.5f from R109):\n', rbar);
    rec = true;
    for k = 1:numel(hosts)
        mr = max(st.rho(k,:));
        if st.dust(k), v = 'DUST (converged)'; else, ok = mr <= rbar; rec = rec && ok; v = ternary(ok, 'PASS', 'FAIL'); end
        lab = lobe_label(G{s320,k}, GB);
        frep('  %-10s ec %.4f rho1 %.5f rho2 %.5f margin %+.5f  %-17s | lobe reading: %s | legacy T=200 %.3e  T*=320 %.3e\n', ...
             hosts{k}, EC(k), st.rho(k,1), st.rho(k,2), rbar - mr, v, lab, LEG(1,k), LEG(s320,k));
    end
    frep('\nTIMING (seconds):\n');
    for i = 1:size(tim,1), frep('  %-28s %8.1f\n', tim{i,1}, tim{i,2}); end
    frep('  battery delta for G-B (grown controls 260/320/380 + permanents 320/380 + NC-R): %.1f s\n', ...
         sum(cell2mat(tim(contains(tim(:,1), {'control 260','control 320 (grown)','control 380','permanent 320','permanent 380','NC-R'}), 2))));
    frep('\nSELECTED: geometry=G-B T*=320 witness=380 M=96-105 L1=146-155 L2=196-205 DW=50 RHO=%.5f\n', rbar);
    ctrlok = k5 && k5n && nc4 && ncr && pc && kgok && floorok;
    if ~ctrlok
        stopmsg = sprintf('control failed (K5 %d K5neg %d NC4 %d NC-R %d PC %d K-G %d floor %d)', k5, k5n, nc4, ncr, pc, kgok, floorok);
    elseif ~rec
        stopmsg = 'record FAIL';
    end
catch ME
    if isempty(stopmsg), stopmsg = strrep(ME.message, newline, ' '); end
    frep('\nABORT: %s\n', getReport(ME, 'basic', 'hyperlinks', 'off'));
end
end
if isempty(stopmsg)
    frep('W3E-R PROBE: VALID | record: PASS\n');
else
    frep('W3E-R PROBE: STOP -- %s\n', stopmsg);
end
fclose(fid);
fprintf('w3e_redesign_probe -> %s\n', out);

% ============================================================================ local functions
function [g, dv, leg, ec] = host_dg(sl, S, h, pen, Wrev)
global M_
k = find(strcmp(S.binfo.hosts, h), 1); assert(~isempty(k), 'host %s', h);
ec = M_.params(strcmp(M_.param_names, S.binfo.ec{k}));
it = find(strcmp(M_.endo_names, S.binfo.target{k}), 1); assert(~isempty(it), 'target %s', S.binfo.target{k});
dv = sl.P(it, S.mlP+(1:sl.T)) - sl.C(it, S.mlP+(1:sl.T));
g = [dv(1), diff(dv)];
jm = find(strcmp(pen, ['PE_MCE_' h]), 1); assert(~isempty(jm), 'PE state %s', h);
dpe = sl.P(S.a.ipe(jm), S.mlP+(1:sl.T)) - sl.C(S.a.ipe(jm), S.mlP+(1:sl.T));
if max(abs(dpe)) >= 1e-8, leg = mean(abs(dpe(Wrev)))/max(abs(dpe)); else, leg = NaN; end
end

function z = win_stats(Gc, W, DW)
n = numel(Gc); z.E = nan(n,3); z.rho = nan(n,2); z.dust = false(n,1); z.chat = nan(n,1); z.cond = false(n,1); z.cE = nan(n,1);
for k = 1:n
    g = Gc{k}; e2 = W(3,2);
    pk = max(abs(g(1:e2)));
    for w = 1:3, z.E(k,w) = max(abs(g(W(w,1):e2))); end
    z.rho(k,:) = [z.E(k,2)/z.E(k,1), z.E(k,3)/z.E(k,2)].^(1/DW);
    z.dust(k) = pk < 1e-10 || z.E(k,2) <= 1e-6*pk || z.E(k,3) < 1e-12;
    m = [mean(g(W(1,1):W(1,2))), mean(g(W(2,1):W(2,2))), mean(g(W(3,1):W(3,2)))];
    den = m(1) + m(3) - 2*m(2);
    z.cond(k) = numel(unique(sign(m))) == 1 && abs(den) >= 1e-3*abs(m(1));
    if z.cond(k), z.chat(k) = (m(1)*m(3) - m(2)^2)/den; z.cE(k) = z.chat(k)/z.E(k,3); end
end
if n == 1, z.chat = z.chat(1); z.cond = z.cond(1); end
end

function print_stats(fid, hosts, z, EC)
for k = 1:numel(hosts)
    if z.cond(min(k, numel(z.cond))), n2 = sprintf('%.3f', z.cE(k)); else, n2 = 'ill-conditioned'; end
    fprintf(fid, '    %-10s ec %.4f rho1 %.5f rho2 %.5f E(M) %.3e E(L1) %.3e E(L2) %.3e N2 c/E(L2) %-15s %s\n', ...
            hosts{k}, EC(k), z.rho(k,1), z.rho(k,2), z.E(k,1), z.E(k,2), z.E(k,3), n2, ternary(z.dust(k), 'DUST', ''));
end
end

function [iv, dm] = inv_of(a, b)
iv = 0; dm = false;
for k = 1:size(a.E,1)
    if a.dust(k) ~= b.dust(k), dm = true; continue; end
    if a.dust(k), continue; end
    iv = max(iv, max(abs(b.E(k,:) - a.E(k,:)) ./ b.E(k,:)));
end
end

function s = lobe_label(g, W)
am = zeros(1,3); sg = zeros(1,3);
for w = 1:3
    [~, j] = max(abs(g(W(w,1):W(w,2)))); am(w) = W(w,1) + j - 1; sg(w) = sign(mean(g(W(w,1):W(w,2))));
end
if am(2) > W(2,1) && am(2) < W(2,2) && numel(unique(sg)) > 1
    tag = 'LOBE-CANDIDATE';
elseif numel(unique(sg)) == 1 && all(am == W(:,1)')
    tag = 'GROWTH-CANDIDATE';
else
    tag = '-';
end
s = sprintf('argmax Q%d/Q%d/Q%d sign %+d/%+d/%+d %s', am, sg, tag);
end

function s = ternary(c, a, b)
if c, s = a; else, s = b; end
end
