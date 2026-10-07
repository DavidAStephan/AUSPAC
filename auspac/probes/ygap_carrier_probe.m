% ygap_carrier_probe — step (ii) step 1: WHAT CARRIES THE RESIDUAL Y_GAP DRIFT, and
% what the two common-trend repairs are worth (register §1.-84; decision rule
% pre-registered at research/model_build/dd_twin_port/dd_twin_step_ii_2026-08-21/DECISION_RULE_step1.md,
% written before this file and not edited after).
%
% After the §1.-84 window ruling the shipped trend-ON baseline still carries
% d(AU_Y_GAP) = +0.0489 %/q. The prompt's step 1 names the job: targets must inherit a
% common trend. Production's OWN device was READ this session (au_pac.mod:1194-1201):
% every real drift is IMPOSED equal to g_y — including g_world (:1198) — with history's
% faster world-trade growth riding eps_wdr shocks (:2956). AUSPAC's exogenous carry
% exactly TWO common-trend violators on the projection: AU_WDR_L (extrapolated at a
% measured window >> g_y*) and AU_REST_DEM (held FLAT, the offsetting violator).
%
% STAGE 1 decomposes the wedge by demand component (identity-anchored, the §1.-81
% restated adding-up device); STAGES 2-3 measure the two repairs side by side.
% The FLIP RULE is pre-registered: defaults move only if C0 + P-1a + P-1b all hold.
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with parity/ on the path.
% Judge by ygap_carrier_probe_report.txt's final token, never the exit code (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ygap_carrier_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'ygap_carrier_probe_report.txt');
fid    = fopen(report, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC Y_GAP CARRIER PROBE — step (ii) step 1: the common trend (§1.-84)\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('decision rule PRE-REGISTERED at research/dd_twin_step_ii_2026-08-21/DECISION_RULE_step1.md\n');
frep('production authority READ: au_pac.mod:1194-1201 imposes every real drift = g_y,\n');
frep('including g_world (:1198); history rides eps_wdr (:2956) — the §1.-82 pcom device.\n\n');

dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');

% C0 — INERTNESS: neither new option may touch the trend-OFF path (every gate and
% parity exercise reads it). Written to the report BEFORE the assert (§1.-84 pattern).
[~, iv_a] = auspac_baseline(40, struct('res_carry','none', 'trend', false, 'wdr_window', 'half2', 'rest_growth', 'flat'));
[~, iv_b] = auspac_baseline(40, struct('res_carry','none', 'trend', false, 'wdr_window', 'bgp',   'rest_growth', 'bgp'));
c0 = max(abs(iv_a.data(:) - iv_b.data(:)));
frep('C0  INERTNESS: trend=false innov0, (half2,flat) vs (bgp,bgp) — max|diff| = %.3e (must be EXACTLY 0) : %s\n\n', ...
     c0, string(c0 == 0));
assert(c0 == 0, 'ygap_carrier_probe: an option is NOT inert under trend=false — revert the wiring');

CFGS  = {struct('res_carry','none', 'trend', true, 'wdr_window', 'half2', 'rest_growth', 'flat'), ...
         struct('res_carry','none', 'trend', true, 'wdr_window', 'bgp',   'rest_growth', 'flat'), ...
         struct('res_carry','none', 'trend', true, 'wdr_window', 'bgp',   'rest_growth', 'bgp')};
CNAME = {'A  half2+flat (shipped)', 'B  bgp+flat', 'C  bgp+bgp'};
COMP  = {'AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_X','AU_M','AU_G','AU_REST_DEM'};
SIGN  = [1 1 1 1 1 -1 1 1];
ISCAR = logical([0 1 1 1 1 0 0 1]);    % carriers: ELS-keyed + X (WDR) + REST; followers: HH, M, G
R = struct('name', {}, 'T', {}, 'dygap', {}, 'contrib', {}, 'addgap', {}, ...
           'dX', {}, 'dM', {}, 'dpi', {}, 'gY', {}, 'gYS', {});
for c = 1:3
    Tc = 0; simc = []; ivc = []; lastc = [];
    for cand = [400 300 240 160]
        try
            [initc, ivc, ~, lastc] = auspac_baseline(cand, CFGS{c});
            simc = simul_backward_model(initc, cand, ivc);
            Tc = cand; break
        catch
        end
    end
    if Tc == 0
        frep('⚠⚠ configuration %s does not solve at any probe horizon — VOID per the rule.\n', CNAME{c});
        frep('\nYGAP CARRIER PROBE: VOID\n'); fclose(fid); type(report); return
    end
    prc  = (lastc+1):(lastc+Tc);
    simn = simc.name; exn = ivc.name;
    getv = @(nm) local_get(nm, simc, ivc, prc, simn, exn);
    Y  = getv('AU_YER'); YS = getv('AU_YSTAR_L'); PQ = getv('AU_PQ');
    w  = (Tc-40):Tc;                          % late window
    dY  = diff(log(Y(w)));  dYS = diff(YS(w));
    % per-period contributions with each period's own shares (the §1.-81 restated
    % control: launch shares against average growth assert something false)
    tt   = w(2:end);
    ctab = zeros(numel(COMP), 1); recon = zeros(numel(dY), 1);
    for i = 1:numel(COMP)
        Xi = getv(COMP{i});
        dXi = diff(log(Xi(w)));
        si  = SIGN(i) * Xi(tt) ./ Y(tt);
        recon = recon + si .* dXi;
        ctab(i) = mean(si .* (dXi - dYS));
    end
    addgap = max(abs(recon - dY));
    % path-arithmetic controls on the trend wiring itself
    jE = find(strcmp(exn, 'AU_EFF_L'), 1); jL = find(strcmp(exn, 'AU_LSUP_L'), 1);
    jW = find(strcmp(exn, 'AU_WDR_L'), 1);
    incE = ivc.data(2, jE) - ivc.data(1, jE); incL = ivc.data(2, jL) - ivc.data(1, jL);
    incW = ivc.data(2, jW) - ivc.data(1, jW);
    ELS  = getv('AU_ELS_L'); els_gap = abs(mean(diff(ELS(w))) - (incE + incL));
    piq  = 100 * diff(log(PQ));
    dpi  = mean(diff(piq(w(2:end)-1)));
    Xx   = getv('AU_X'); Mm = getv('AU_M');
    R(c) = struct('name', CNAME{c}, 'T', Tc, 'dygap', mean(dY) - mean(dYS), ...
                  'contrib', ctab, 'addgap', addgap, ...
                  'dX', mean(diff(log(Xx(w)))) - mean(dY), ...
                  'dM', mean(diff(log(Mm(w)))) - mean(dY), ...
                  'dpi', dpi, 'gY', mean(dY), 'gYS', mean(dYS));
    frep('%s — solves to Q%d; late window last 40 quarters\n', CNAME{c}, Tc);
    frep('  gY %+9.5f  gYstar %+9.5f  d(AU_Y_GAP) %+9.5f  (%%/q)\n', ...
         100*R(c).gY, 100*R(c).gYS, 100*R(c).dygap);
    frep('  adding-up control: worst |reconstruction gap| = %.3e (wall 5e-4) : %s\n', ...
         addgap, string(addgap < 5e-4));
    % wall 1e-7, ABOVE the Newton dynatol.f = 1e-9: AU_ELS_L is solved as a model
    % identity, so its per-period residual is only <= 1e-9 — a 1e-12 wall here would
    % be the §1.-73 absolute-tolerance mistake pointed the other way.
    frep('  ELS arithmetic control: |g(ELS) - (incEFF+incLSUP)| = %.3e (wall 1e-7) : %s\n', ...
         els_gap, string(els_gap < 1e-7));
    if strcmp(CFGS{c}.wdr_window, 'bgp')
        wgap = abs(incW - (incE + incL));
        frep('  ''bgp'' wiring control: |incWDR - (incEFF+incLSUP)| = %.3e (wall 1e-12) : %s\n', ...
             wgap, string(wgap < 1e-12));
    end
    frep('  contributions to d(Y_GAP), %%/q  [carrier?]\n');
    for i = 1:numel(COMP)
        frep('    %-14s %+9.5f  %s\n', COMP{i}, 100*ctab(i), string(ISCAR(i)));
    end
    frep('  sum of contributions %+9.5f vs d(Y_GAP) %+9.5f (identity, to the wall above)\n\n', ...
         100*sum(ctab), 100*R(c).dygap);
    if addgap >= 5e-4 || els_gap >= 1e-12
        frep('  VOID — a control failed; nothing below may be read.\n');
        frep('\nYGAP CARRIER PROBE: VOID\n'); fclose(fid); type(report); return
    end
end

% ================================ THE VERDICT, read through the PRE-REGISTERED rule
frep('STAGE 1 VERDICT (config A, shipped), by the rule and nothing else\n');
cA   = R(1).contrib;
iX   = find(strcmp(COMP, 'AU_X'));  iR = find(strcmp(COMP, 'AU_REST_DEM'));
iELS = find(ismember(COMP, {'AU_IB_M','AU_IB_NM','AU_IH'}));
carpos = cA(ISCAR' & cA > 0); carneg = cA(ISCAR' & cA < 0);
fW = ~isempty(carpos) && cA(iX) == max(carpos) && cA(iX) >= 0.5*sum(carpos);
fR = ~isempty(carneg) && cA(iR) == min(carneg);
fE = any(abs(cA(iELS)) >= 0.5*abs(R(1).dygap));
if fW, frep('  FIRES: W — X (the WDR key) is the dominant positive carrier (%+.5f of %+.5f %%/q positive-carrier total)\n', 100*cA(iX), 100*sum(carpos)); end
if fR, frep('  FIRES: R — the flat AU_REST_DEM is the dominant negative carrier (%+.5f %%/q)\n', 100*cA(iR)); end
if fE, frep('  FIRES: E — an ELS-keyed block fails to inherit potential; STOP, attribute, NO FLIP\n'); end
if ~fW && ~fR && ~fE, frep('  NONE of the pre-registered signatures — reported as such, not improvised\n'); end

% ================================ THE PREDICTIONS AND THE FLIP RULE
frep('\nPREDICTIONS (pre-registered bands)\n');
p1a = (R(2).dygap < R(1).dygap) && (R(2).dygap > -0.00045) && (R(2).dygap < 0.00015);
frep('  P-1a  B: d(Y_GAP) %+9.5f < shipped %+9.5f AND in (-0.045, +0.015) %%/q : %s\n', ...
     100*R(2).dygap, 100*R(1).dygap, string(p1a));
p1b_gap = abs(R(3).dygap) <= 0.00015;
p1b_tr  = max(abs([R(3).dX, R(3).dM])) < 0.0008;
p1b_pi  = abs(R(3).dpi) < 0.003;
frep('  P-1b  C: |d(Y_GAP)| = %.5f <= 0.015 %%/q : %s\n', 100*abs(R(3).dygap), string(p1b_gap));
frep('        C: worst trade differential |%.5f|,|%.5f| < 0.08 %%/q : %s\n', ...
     100*R(3).dX, 100*R(3).dM, string(p1b_tr));
frep('        C: |inflation acceleration| = %.5f < 0.003 %%/q per q : %s\n', ...
     abs(R(3).dpi), string(p1b_pi));
flip = p1a && p1b_gap && p1b_tr && p1b_pi && ~fE;
frep('\nTHE FLIP RULE: C0 + P-1a + P-1b all hold and E does not fire -> defaults become\n');
frep('(''bgp'',''bgp''), disclosed at the point of default. VERDICT: %s\n', ...
     string(flip));
if ~flip
    frep('⚠ Defaults STAY (''half2'',''flat''); attribute the residual before anything moves.\n');
end

frep('\n⚠ This probe is DIAGNOSTIC. It walls nothing; the default flip it licenses is a\n');
frep('separate one-line change, made only if the verdict above is true. R6 stands;\n');
frep('production untouched.\n');
frep('\nYGAP CARRIER PROBE: MEASURED\n');
fclose(fid);
fprintf('ygap_carrier_probe: report written to %s\n', report);
type(report);

function x = local_get(nm, simc, ivc, prc, simn, exn)
    if ismember(nm, simn),     x = simc.(nm)(prc).data;
    elseif ismember(nm, exn),  x = ivc.(nm)(prc).data;
    else, error('ygap_carrier_probe: %s is in neither the simulation output nor the exogenous path', nm);
    end
end
