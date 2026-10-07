% w32b_uip_probe — ladder row 3.2b: the UIP literal's split on the RER for eps_g, eps_i and eps_pibar_au, run UNDER
% row 3.2b's build (apply_3_2b.py applied) inside clause3_dryrun.sh --probe. w32g_uip_probe.m (row M11) generalised
% from eps_g alone to the three shocks 3.2b names as risks/payload; the method, controls and normalisation are M11's:
%   the literal is PARSED from blocks/financial.mod (w32g_parse_literal, unchanged -- it reads AU_BS_* names too);
%   C1 the parsed literal reproduces the compiled AU_PV_I_UIP path (1e-10); C2 every AU_S_GAP term accumulated
%   through the same rho recursion sums to dS (1e-10); the arm is scaled by the equivalence battery's own two-pass.
% ⚠ An ACCOUNTING split conditional on endogenous drivers (M11's scope note): it names which TERM carries a quarter,
% not why the driver moved.
% CWD CONTRACT: CWD = auspac/model, called BY NAME (run_w32b_uip_probe.m).
% OUTPUT: $C3DRY_OUT/w32b_uip_probe_report.txt inside the dry run, else probes/w32b_uip_probe_report_LIVE.txt.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'w32b_uip_probe: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
od = getenv('C3DRY_OUT');
if isempty(od), report = fullfile(root, 'probes', 'w32b_uip_probe_report_LIVE.txt');
else, report = fullfile(od, 'w32b_uip_probe_report.txt'); end
fid = fopen(report, 'w'); P = @(varargin) fprintf(fid, varargin{:});
P('ROW 3.2b -- the UIP literal on belief states, split by term (research/model_build/dd_twin_port/lean/ROW_3.2b.md) -- %s\n', ...
  char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
assert(any(strcmp(M_.endo_names, 'AU_PV_I_UIP')), 'w32b_uip_probe: AU_PV_I_UIP is not in the compiled model -- 3.2b not applied');
terms = w32g_parse_literal(fileread(fullfile(root, 'blocks', 'financial.mod')));
P('LITERAL PARSED from blocks/financial.mod: %d terms\n', numel(terms));
for j = 1:numel(terms), P('   %+.12f * %s\n', terms(j).coef, terms(j).txt); end
T = 200;
[init, innov0, exon, last, ~] = auspac_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
rs = (last+1):(last+T);
IX = readtable(fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'shock_index.csv'), 'TextType', 'string');
SE = shock_defs('equivalence');
okall = true;
SHK = {'eps_g', 'eps_i', 'eps_pibar_au'};
if ~isempty(getenv('W32B_SHOCKS')), SHK = strsplit(getenv('W32B_SHOCKS'), ','); end   % a diagnosis run names its own list
for shk = SHK
    sh = SE(strcmp({SE.cert}, shk{1}) & [SE.primary]); target = IX.target_size(strcmp(IX.shock, shk{1}));
    p1 = 1.0; s1 = [];
    while true
        try
            s1try = shock_run_arm(sh, p1, innov0, exon, init, T, last);
            if all(isfinite(s1try.AU_YER(rs).data)), s1 = s1try; break; end
        catch
        end
        p1 = p1 / 100; assert(p1 >= 1e-8, 'w32b_uip_probe: pass-1 failed for %s', shk{1});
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
    L1 = @(x) [0; x(1:end-1)];
    dPV = d('AU_PV_I_UIP'); pvk = zeros(T, numel(terms));
    for j = 1:numel(terms)
        x = dvar(terms(j).var, s1, sim0, rs, M_);
        if ~isempty(terms(j).var2), x = x - dvar(terms(j).var2, s1, sim0, rs, M_); end
        if terms(j).lag, x = L1(x); end
        pvk(:, j) = terms(j).coef * terms(j).mult * x;
    end
    c1r = max(abs(dPV - sum(pvk, 2)));
    dS = d('AU_S_GAP'); dSB = d('AU_S_BAR');
    rho = pval('au_s_rho'); uip = pval('au_s_uip'); spi = pval('au_s_pi'); stot = pval('au_s_tot');
    drive = [-uip*100*pvk, spi*d('AU_PI_GAP'), -spi*d('AU_PI_US_GAP'), -stot*(d('AU_PCOM_L') - d('AU_PCOM_BAR'))];
    names = [arrayfun(@(t) ['UIP ' t.txt], terms, 'UniformOutput', false), {'PRICE +au_s_pi*PI_GAP', 'PRICE -au_s_pi*PI_US_GAP', 'TOT'}];
    C = zeros(size(drive));
    for t = 1:T
        if t == 1, C(t, :) = drive(t, :); else, C(t, :) = rho*C(t-1, :) + drive(t, :); end
    end
    c2r = max(abs(dS - sum(C, 2)));
    CE = readtable(fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', [shk{1} '.csv']));
    ce = CE.real_exchange_rate_pct(CE.regime == 0);
    [~, cq] = max(abs(ce(1:min(60, numel(ce)))));
    rer = dS + dSB; [~, tq] = max(abs(rer(1:60)));
    P('\n==== %s  (scale %+.6g, %d passes, norm err %.2e) ; C1 %.2e ; C2 %.2e\n', shk{1}, scale, npass, err, c1r, c2r);
    P('RER: cert %+.6f @Q%d ; auspac at that quarter %+.6f ; auspac argmax %+.6f @Q%d ; au_s_uip %.4f\n', ...
      ce(cq), cq, rer(cq), rer(tq), tq, uip);
    P('RER path Q1..Q20: %s\n', sprintf('%+.5f ', rer(1:20)));
    P('RER over all %d quarters: max %+.5f @Q%d, min %+.5f @Q%d, any non-finite %d, any complex %d\n', T, max(rer), find(rer == max(rer), 1), ...
      min(rer), find(rer == min(rer), 1), any(~isfinite(rer)), ~isreal(rer));
    for qq = unique([cq, tq])
        [~, ord] = sort(abs(C(qq, :)), 'descend');
        P('  TERM PATHS AT Q%d (sum = dS %+.6f):\n', qq, dS(qq));
        for j = ord(1:min(6, numel(ord)))
            P('     %-44s %+.6f  (%7.1f %% of dS)\n', names{j}, C(qq, j), 100*C(qq, j)/dS(qq));
        end
    end
    P('  belief drivers at Q1/Q4/Q8/Q12/Q17/Q24:\n');
    for v = {'AU_BS_I_GAP', 'AU_BS_U_GAP', 'AU_BS_YHAT_NM', 'AU_BS_PI_GAP', 'AU_I_GAP', 'AU_U_GAP'}
        x = d(v{1}); P('     %-16s %+.5f %+.5f %+.5f %+.5f %+.5f %+.5f\n', v{1}, x(1), x(4), x(8), x(12), x(17), x(24));
    end
    okall = okall && c1r < 1e-10 && c2r < 1e-10;
end
P('\nW32B PROBE: C1/C2 on all three shocks %s\n', ternary(okall, 'PASS', 'FAIL'));
fclose(fid); type(report);

function x = dvar(v, s1, sim0, rs, M_)
% a simulated variable -> its deviation; a variable declared EXOGENOUS in the joint model -> 0 (never fires on these
% arms); anything else is an error, never a silent 0.
if any(strcmp(s1.name, v)), x = s1.(v)(rs).data - sim0.(v)(rs).data;
elseif any(strcmp(M_.exo_names, v)), x = zeros(numel(rs), 1);
else, error('w32b_uip_probe: %s is neither simulated nor exogenous', v); end
end
function s = ternary(c, a, b), if c, s = a; else, s = b; end, end
