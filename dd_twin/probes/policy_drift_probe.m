% policy_drift_probe — D1 step 4 (rule research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/DECISION_RULE_C.md,
% pre-registered): WHICH TERM OF THE TAYLOR RULE CARRIES THE NO-SHOCK POLICY-GAP DRIFT that
% killed R-B3(a) at §1.-101 (AU_I_GAP(Q201) = +2.0 %/q and rising, trend-ON baseline)?
% Report-only; backward model; no harness change. CWD = dd_twin/model, called BY NAME.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'policy_drift_probe: CWD must be dd_twin/model');
root = fileparts(pwd);
report = fullfile(root, 'probes', 'policy_drift_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin POLICY-GAP DRIFT ATTRIBUTION (D1 step 4; rule DECISION_RULE_C.md, pre-registered)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
rho = pval('au_taylor_rho'); pir = pval('au_taylor_pi_r'); ur = pval('au_taylor_u_r');
frep('rule (READ from M_): i = %.4f i(-1) + %.4f PI_GAP(-1) + %.4f U_GAP(-1); sustained i = (pi_r PI + u_r U)/(1-rho)\n', rho, pir, ur);
frep('a +2.0 %%/q sustained gap needs pi_r*PI + u_r*U = %.4f: PI ~ %+.2f %%/q alone, or U ~ %+.2f pp alone\n\n', ...
     2.0*(1-rho), 2.0*(1-rho)/pir, 2.0*(1-rho)/ur);
T = 400; WINS = {1:20, 21:40, 181:200, 381:400};
cfgs = {struct('trend', true), struct('trend', false)}; cname = {'trend-ON (shipped default)', 'trend-OFF (control)'};
verdict = ''; voidflag = false;
for c = 1:2
    Tc = 0;
    for cand = [400 300 240 160]
        try
            [init, iv, ~, last] = twin_baseline(cand, cfgs{c});
            sim = simul_backward_model(init, cand, iv(last+1:last+cand));
            Tc = cand; break
        catch
        end
    end
    frep('=== %s — solved to T = %d ===\n', cname{c}, Tc);
    if Tc == 0, frep('  does not solve at any probe horizon — VOID\n'); voidflag = true; continue; end
    rng_ = (last+1):(last+Tc);
    g = @(nm) sim{nm}(rng_).data;
    h = @(nm) init{nm}(last).data;
    frep('  LAUNCH (last historical quarter %s): I_GAP %+.4f  PI_GAP %+.4f  U_GAP %+.4f  Y_GAP %+.4f  PIBAR %+.4f\n', ...
         char(last), h('AU_I_GAP'), h('AU_PI_GAP'), h('AU_U_GAP'), h('AU_Y_GAP'), h('AU_PIBAR'));
    ig = g('AU_I_GAP'); pg = g('AU_PI_GAP'); ug = g('AU_U_GAP'); yg = g('AU_Y_GAP'); pb = g('AU_PIBAR');
    pq = sim.AU_PQ(last:last+Tc).data; infl = 100*diff(log(pq));
    frep('  %-10s %9s %9s %9s %9s %9s %9s | %11s %11s %8s\n', 'window', 'I_GAP', 'PI_GAP', 'U_GAP', 'Y_GAP', 'PIBAR', 'infl', 'pi_r-leg', 'u_r-leg', 'adds-up');
    for w = 1:numel(WINS)
        ww = WINS{w}; ww = ww(ww <= Tc); if isempty(ww), continue; end
        mI = mean(ig(ww)); mP = mean(pg(ww)); mU = mean(ug(ww)); mY = mean(yg(ww)); mB = mean(pb(ww)); mF = mean(infl(ww));
        legP = pir*mP/(1-rho); legU = ur*mU/(1-rho);
        addok = abs(legP + legU - mI) <= 0.05*max(abs(mI), 0.25);
        frep('  Q%-3d-%-4d %+9.4f %+9.4f %+9.4f %+9.4f %+9.4f %+9.4f | %+11.4f %+11.4f %8s\n', ...
             ww(1), ww(end), mI, mP, mU, mY, mB, mF, legP, legU, string(addok));
        if c == 1 && w == 3
            sh = legP/(legP+legU);
            if sh > 2/3, verdict = 'PI_GAP (D3)'; elseif sh < 1/3, verdict = 'U_GAP (D1)'; else, verdict = 'MIXED'; end
            frep('  Q181-200 share of the sustained gap carried by the inflation leg = %.3f -> CARRIER: %s\n', sh, verdict);
            pc2 = mP > 0 && mP < 1;
            frep('  P-C2 (0 < PI_GAP < 1 %%/q): %s\n', string(pc2));
        end
        if c == 2
            if abs(mI) >= 0.25, voidflag = true; end
        end
    end
    if c == 2, frep('  P-C3 (control |i_gap| < 0.25 %%/q in every window): %s\n', string(~voidflag)); end
    frep('\n');
end
frep('P-C1 (carrier = U_GAP, D1): %s\n', string(strcmp(verdict, 'U_GAP (D1)')));
if voidflag
    frep('\nPOLICY DRIFT PROBE: VOID — the trend-OFF control does not sit at the stationary point\n');
else
    frep('\nPOLICY DRIFT PROBE: MEASURED — carrier %s\n', verdict);
end
fclose(fid); type(report);
