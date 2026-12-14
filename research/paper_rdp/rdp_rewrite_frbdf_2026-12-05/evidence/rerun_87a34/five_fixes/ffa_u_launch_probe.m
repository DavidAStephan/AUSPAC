function ffa_u_launch_probe()
% ⭐ RERUN_87A34 COPY (2026-12-14; evidence/rerun_87a34/five_fixes/): five_fixes/runs/ffa_u_launch_probe.m re-pointed at joint 87a34d84bad6.
% Changes, all marked RERUN_87A34: (1) row HM's hours-per-worker law (consumption_joint.mod:3607) reads the market sector's demand gap,
% au_alpha_h_y*AU_YHAT_NM_DEM/au_w_qn_nm, not au_alpha_h_y*AU_Y_GAP: the HGAP law residual (which section 4 HOLDS on the projection) and the
% section-3 print use it; (2) EXACTNESS GUARDS: every law/identity residual at Q1 (where the projection sets res_ = 0) and the hours-host
% residual at Q1 must be below 1e-9, and the section-3 decomposition must sum to the simulated change within 1e-10, or the probe ABORTS (a
% law written here that is not the model's cannot pass); (3) .mod line numbers in the printed labels are 87a34d84bad6's; (4) the token
% prints the workspace joint's git hash-object.
% ffa_u_launch_probe -- five-fixes RUN A (paper item 4): why does the unemployment rate fall from about 4.45 to 4.06 per cent in the
% FIRST projection quarter of the R0 no-shock baseline (auspac_baseline + auspac_simul_bw, the paper's Figure fig:rw_baseline)?
% READ-ONLY on the model. It runs in the Tier D workspace (FFA_WS, default ~/AUSPAC_devws), whose joint is asserted byte-identical to
% the live record (FFA_LIVE_JOINT) before anything is compiled. Writes FFA_OUT (report) and FFA_OUT_CSV (paths). Token: FFA PROBE: DONE.
%   1. the default baseline (the figure's), every term of the market-hours equation at the launch quarter and at Q1, the identities
%      from hours to employment to the unemployment rate, and an exact decomposition of the Q1 change in AU_U;
%   2. counterfactual R0 simulations that each restore ONE launch-quarter residual on the projection (constant), to test which part
%      is a launch artefact: the u-gap identity residual, the hours-host residual, the hours-per-worker gap residual, the
%      participation gap residual; and the baseline with the R184 employment-target add-factor OFF.
global M_ options_ oo_ %#ok<GVMIS,NUSED>
ws = getenv('FFA_WS'); if isempty(ws), ws = fullfile(getenv('HOME'), 'AUSPAC_devws'); end
root = fullfile(ws, 'auspac');
out = getenv('FFA_OUT'); outc = getenv('FFA_OUT_CSV');
assert(~isempty(out) && ~isempty(outc), 'FFA_OUT / FFA_OUT_CSV not set');
live = getenv('FFA_LIVE_JOINT');
assert(~isempty(live) && isfile(live), 'FFA_LIVE_JOINT not set');
wsj = fullfile(root, 'model', 'consumption_joint.mod');
a = fileread(live); b = fileread(wsj);
assert(strcmp(a, b), 'the workspace joint is NOT the live record: re-sync the Tier D workspace (null run) first');
fp = fopen(out, 'w'); c0 = onCleanup(@() fclose(fp));
say = @(varargin) fprintf_both(fp, varargin{:});
try
    addpath(root); addpath(auspac_paths('dynare')); dynare_config;
    set(0, 'DefaultFigureVisible', 'off');
    addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'gates')); addpath(fullfile(root, 'model'));
    cd(fullfile(root, 'model'));
    say('# FFA u-launch probe: workspace %s, joint byte-identical to %s\n', ws, live);
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
    T = 200;
    setenv('AUSPAC_REBASE_NTGT_DECAY', '');
    [init, innov0, exon, last] = auspac_baseline(T);
    sim0 = auspac_simul_bw(init, T, innov0);
    L = last; Q1 = last + 1;
    say('launch (last history quarter) %s, first projection quarter %s\n', char(L), char(Q1));
    P = @(n) M_.params(strcmp(M_.param_names, n));
    v = @(s, n, d) s.(n)(d).data;

    % ---------------------------------------------------------------- 0. the headline path
    say('\n## 0. The unemployment rate and its parts, default baseline\n');
    say('%-8s %9s %9s %9s %9s %9s\n', 'quarter', 'AU_U', 'U_GAP', 'UBAR_EFF', 'Y_GAP%', 'YHNMDEM%');
    for o = [-2 -1 0 1 2 3 4 8], d = L + o;
        say('%-8s %9.4f %9.4f %9.4f %9.4f %9.4f\n', char(d), v(sim0,'AU_U',d), v(sim0,'AU_U_GAP',d), v(sim0,'AU_UBAR_EFF',d), 100*v(sim0,'AU_Y_GAP',d), 100*v(sim0,'AU_YHAT_NM_DEM',d));
    end

    % ---------------------------------------------------------------- 1. the market-hours equation, term by term
    % consumption_joint.mod:2924. AU_DLN_L2 = dlog L_MKT(t-2) (:2933/:2936). The R184 add-factor shifts the WHOLE history of AU_L_O and
    % AU_L_TARGET in init (auspac_baseline.m:1084-1089), so the launch-quarter EC term is evaluated on the UNSHIFTED history (from the
    % R184-off baseline below) and the Q1 EC term on the shifted state the projection actually reads.
    setenv('AUSPAC_REBASE_NTGT_DECAY', '0');
    [initN, innovN] = auspac_baseline(T);
    simN = auspac_simul_bw(initN, T, innovN);
    setenv('AUSPAC_REBASE_NTGT_DECAY', '');
    ntshift = v(init, 'AU_L_TARGET', L) - v(initN, 'AU_L_TARGET', L);
    say('\nR184 launch shift on AU_L_O / AU_L_TARGET (default minus R184-off): %+.6f\n', ntshift);
    hterms = {'EC','error correction  ec*(L_TARGET(-1)-log L_MKT(-1))'; 'MOM','momentum  b1*dlog L_MKT(-1)'; 'L2','lag 2  b2*dlog L_MKT(-2)'; ...
              'L3','lag 3  b3*dlog L_MKT(-3)'; 'PEO','expectation pe_l_o (trend-hours target growth)'; 'GN','growth-neutrality  gn*diff(L_O(-1))'; ...
              'PEH','expectation au_l_hat_w*pe_l_hat (belief hat)'; 'YG','demand gap  au_l_ygap_sr*YHAT_NM_DEM'; 'DY','demand-gap change  au_l_dy*diff(YHAT_NM_DEM)'; ...
              'RES','residual res_AU_L_MKT'};
    say('\n## 1. Market hours equation (consumption_joint.mod:2944), dlog AU_L_MKT, per cent a quarter\n');   % RERUN_87A34: line number
    say('%-52s %12s %12s %12s\n', 'term', ['launch ' char(L)], ['Q1 ' char(Q1)], 'Q1 - launch');
    [hL, sL] = hours_terms(initN, L, P);      % the launch quarter on its own (unshifted) history
    [h1, s1] = hours_terms(sim0, Q1, P);       % Q1 as simulated
    for k = 1:size(hterms, 1)
        say('%-52s %+12.4f %+12.4f %+12.4f\n', hterms{k,2}, 100*hL.(hterms{k,1}), 100*h1.(hterms{k,1}), 100*(h1.(hterms{k,1}) - hL.(hterms{k,1})));
    end
    say('%-52s %+12.4f %+12.4f %+12.4f\n', 'SUM = dlog AU_L_MKT', 100*sL, 100*s1, 100*(s1 - sL));
    say('check: dlog AU_L_MKT from the levels: launch %+.6f, Q1 %+.6f (pp)\n', 100*(log(v(initN,'AU_L_MKT',L)) - log(v(initN,'AU_L_MKT',L-1))), ...
        100*(log(v(sim0,'AU_L_MKT',Q1)) - log(v(sim0,'AU_L_MKT',L))));
    say('the Q1 residual must be 0 (innov0 res_AU_L_MKT at Q1 = %+.3g); its computed value %+.3g\n', innov0.res_AU_L_MKT(Q1).data, h1.RES);
    say('launch-quarter hours data growth over the last 6 quarters (pp/q):');
    for o = -5:0, d = L + o; say(' %s %+.3f', char(d), 100*(log(v(initN,'AU_L_MKT',d)) - log(v(initN,'AU_L_MKT',d-1)))); end
    say('\nhistory hours-host residual (pp/q), last 6 quarters:');
    for o = -5:0, d = L + o; [~, ~, rr] = hours_terms(initN, d, P); say(' %s %+.3f', char(d), 100*rr); end
    say('\n');

    % ---------------------------------------------------------------- 2. the identities, launch vs Q1
    say('\n## 2. From hours to the unemployment rate (consumption_joint.mod:3856, 3871, 3601, 3502, 3604, 3607, 3517, 3520)\n');   % RERUN_87A34: line numbers
    nm = {'AU_L_MKT','AU_HRS_TR_L','AU_H_GAP','AU_HMKT_REL_L','AU_N_MKT','AU_N_M','AU_N_NMK','AU_N_AG','AU_N','AU_NSUP_L','AU_UBAR_EFF', ...
          'AU_NSTAR_L','AU_N_LEVEL','AU_LFP_GAP','AU_U_GAP','AU_U','AU_H_STAR_GAP','AU_USTAR_GAP','AU_UBAR','AU_L_TARGET','AU_L_O','AU_L_HAT','pe_l_o','pe_l_hat'};
    say('%-15s %16s %16s %16s\n', 'variable', char(L-1), char(L), char(Q1));
    for k = 1:numel(nm)
        say('%-15s %16.8f %16.8f %16.8f\n', nm{k}, v(sim0,nm{k},L-1), v(sim0,nm{k},L), v(sim0,nm{k},Q1));
    end
    % identity residuals at the launch and at Q1
    idr = @(s, d) struct( ...
        'NMKT', log(v(s,'AU_N_MKT',d)) - (log(v(s,'AU_L_MKT',d)) - v(s,'AU_HRS_TR_L',d) - v(s,'AU_H_GAP',d) - v(s,'AU_HMKT_REL_L',d)), ...
        'N', v(s,'AU_N',d) - (v(s,'AU_N_MKT',d) + v(s,'AU_N_M',d) + v(s,'AU_N_NMK',d) + v(s,'AU_N_AG',d)), ...
        'NLEV', v(s,'AU_N_LEVEL',d) - (log(v(s,'AU_N',d)) - v(s,'AU_NSTAR_L',d)), ...
        'NSTAR', v(s,'AU_NSTAR_L',d) - (v(s,'AU_NSUP_L',d) + log(1 - v(s,'AU_UBAR_EFF',d)/100)), ...
        'UGAP', v(s,'AU_U_GAP',d) - Gfun(v(s,'AU_UBAR_EFF',d), v(s,'AU_N_LEVEL',d), v(s,'AU_LFP_GAP',d), P('au_phi_lfp')), ...
        'U', v(s,'AU_U',d) - v(s,'AU_UBAR_EFF',d) - v(s,'AU_U_GAP',d), ...
        'LFP', v(s,'AU_LFP_GAP',d) - P('au_rho_lfp')*v(s,'AU_LFP_GAP',d-1) - P('au_alpha_lfp_u')*v(s,'AU_U_GAP',d-1)/100, ...
        'HGAP', v(s,'AU_H_GAP',d) - P('au_rho_h')*v(s,'AU_H_GAP',d-1) - P('au_alpha_h_y')*v(s,'AU_YHAT_NM_DEM',d)/P('au_w_qn_nm') + P('au_lambda_h')*(v(s,'AU_H_GAP',d-1) - v(s,'AU_H_STAR_GAP',d-1)), ...   % RERUN_87A34: row HM's law, consumption_joint.mod:3607
        'USTAR', v(s,'AU_USTAR_GAP',d) - P('au_rho_ustar')*v(s,'AU_USTAR_GAP',d-1));
    rL = idr(sim0, L); r1 = idr(sim0, Q1); fn = fieldnames(rL);
    say('\nidentity / law residuals (the data''s implied residual at the launch; 0 expected at Q1 where the projection sets res_ = 0):\n');
    for k = 1:numel(fn), say('  %-6s launch %+.6g   Q1 %+.6g\n', fn{k}, rL.(fn{k}), r1.(fn{k})); end
    % RERUN_87A34 exactness guard: at Q1 the projection sets every res_ to zero, so each law written above must hold there to round-off
    for k = 1:numel(fn), assert(abs(r1.(fn{k})) < 1e-9, 'RERUN_87A34 GUARD: the %s law/identity residual at Q1 is %+.3g, not 0 -- the probe''s law is not the model''s', fn{k}, r1.(fn{k})); end
    assert(abs(h1.RES) < 1e-9, 'RERUN_87A34 GUARD: the hours-host residual at Q1 is %+.3g, not 0 -- hours_terms is not consumption_joint.mod:2944', h1.RES);
    say('innov0 at Q1: res_AU_U_GAP %+.3g, res_AU_LFP_GAP %+.3g, res_AU_H_GAP %+.3g, res_AU_USTAR %+.3g, res_AU_L_O %+.6f, res_b_lhat %+.3g\n', ...
        innov0.res_AU_U_GAP(Q1).data, innov0.res_AU_LFP_GAP(Q1).data, innov0.res_AU_H_GAP(Q1).data, innov0.res_AU_USTAR(Q1).data, innov0.res_AU_L_O(Q1).data, innov0.res_b_lhat(Q1).data);

    % ---------------------------------------------------------------- 3. exact decomposition of dU(Q1)
    say('\n## 3. Exact decomposition of the change in AU_U from %s to %s (pp)\n', char(L), char(Q1));
    ub0 = v(sim0,'AU_UBAR_EFF',L); ub1 = v(sim0,'AU_UBAR_EFF',Q1);
    nl0 = v(sim0,'AU_N_LEVEL',L);  nl1 = v(sim0,'AU_N_LEVEL',Q1);
    lf0 = v(sim0,'AU_LFP_GAP',L);  lf1 = v(sim0,'AU_LFP_GAP',Q1);
    phi = P('au_phi_lfp');
    dU = v(sim0,'AU_U',Q1) - v(sim0,'AU_U',L);
    cUB = ub1 - ub0;
    cRES = r1.UGAP - rL.UGAP;   % the u-gap identity residual, data at the launch, zero at Q1
    cUBg = Gfun(ub1, nl0, lf0, phi) - Gfun(ub0, nl0, lf0, phi);
    cNL  = Gfun(ub1, nl1, lf0, phi) - Gfun(ub1, nl0, lf0, phi);
    cLF  = Gfun(ub1, nl1, lf1, phi) - Gfun(ub1, nl1, lf0, phi);
    cU_res = r1.U - rL.U;
    tot = cUB + cUBg + cNL + cLF + cRES + cU_res;
    say('%-62s %+9.4f\n', 'Delta AU_U (simulated)', dU);
    say('%-62s %+9.4f\n', '  NAIRU (AU_UBAR_EFF) change', cUB);
    say('%-62s %+9.4f\n', '  NAIRU change inside the u-gap identity (scale term)', cUBg);
    say('%-62s %+9.4f\n', '  employment relative to trend employment (AU_N_LEVEL)', cNL);
    say('%-62s %+9.4f\n', '  participation gap (AU_LFP_GAP, phi_lfp)', cLF);
    say('%-62s %+9.4f\n', '  u-gap identity residual: launch value dropped to zero', cRES);
    say('%-62s %+9.4f\n', '  AU_U identity residual', cU_res);
    say('%-62s %+9.4f   (difference %.2g)\n', '  SUM', tot, tot - dU);
    assert(abs(tot - dU) < 1e-10, 'RERUN_87A34 GUARD: the decomposition misses the simulated change by %.3g', tot - dU);
    % split the employment piece over the parts of dN_LEVEL (the exact piece allocated in proportion; G is linear to 1e-4 here)
    dNL = nl1 - nl0;
    N0 = [v(sim0,'AU_N_MKT',L) v(sim0,'AU_N_M',L) v(sim0,'AU_N_NMK',L) v(sim0,'AU_N_AG',L)];
    N1 = [v(sim0,'AU_N_MKT',Q1) v(sim0,'AU_N_M',Q1) v(sim0,'AU_N_NMK',Q1) v(sim0,'AU_N_AG',Q1)];
    dlogN = log(sum(N1)) - log(sum(N0));
    wN = (N1 - N0) / (sum(N1) - sum(N0)) * dlogN;     % exact log-mean allocation of dlog N to the four parts
    dNSUP = v(sim0,'AU_NSUP_L',Q1) - v(sim0,'AU_NSUP_L',L);
    dLUB = log(1 - ub1/100) - log(1 - ub0/100);
    dNLEVres = r1.NLEV - rL.NLEV; dNSTARres = r1.NSTAR - rL.NSTAR;
    parts = [wN, -dNSUP, -dLUB, dNLEVres, -dNSTARres];
    pnm = {'market employment AU_N_MKT', 'mining employment AU_N_M', 'non-market employment AU_N_NMK', 'farm employment AU_N_AG', ...
           'trend heads AU_NSUP_L (drift)', 'trend: log(1-NAIRU/100)', 'N_LEVEL identity residual', 'NSTAR identity residual'};
    say('\n  the employment piece %+.4f pp splits over dN_LEVEL = %+.6f (log points):\n', cNL, dNL);
    say('    check: sum of parts %+.6f\n', sum(parts));
    k_pp = cNL / dNL;   % pp of unemployment per log point of N_LEVEL (about -96)
    for k = 1:numel(parts), say('    %-40s %+10.6f log pts  -> %+8.4f pp\n', pnm{k}, parts(k), k_pp*parts(k)); end
    % market employment: dlog N_MKT = dlog L_MKT - d(HRS_TR_L + H_GAP + HMKT_REL_L) + identity residual change
    dlL = log(v(sim0,'AU_L_MKT',Q1)) - log(v(sim0,'AU_L_MKT',L));
    dHT = v(sim0,'AU_HRS_TR_L',Q1) - v(sim0,'AU_HRS_TR_L',L);
    dHG = v(sim0,'AU_H_GAP',Q1) - v(sim0,'AU_H_GAP',L);
    dHR = v(sim0,'AU_HMKT_REL_L',Q1) - v(sim0,'AU_HMKT_REL_L',L);
    dNMres = r1.NMKT - rL.NMKT;
    dlNM = log(N1(1)) - log(N0(1));
    say('\n  market employment: dlog AU_N_MKT %+.6f = dlog AU_L_MKT %+.6f - dHRS_TR_L %+.6f - dH_GAP %+.6f - dHMKT_REL_L %+.6f + identity residual change %+.6f (sum %+.6f)\n', ...
        dlNM, dlL, dHT, dHG, dHR, dNMres, dlL - dHT - dHG - dHR + dNMres);
    sh = wN(1) / dlNM;   % the log-mean weight of market employment in total employment
    say('  weight of market employment in dlog N: %.4f; so 1 log point of market hours = %+.4f pp of unemployment\n', sh, k_pp*sh);
    say('    market hours growth at Q1            %+.4f pp of U\n', k_pp*sh*dlL);
    for k = 1:size(hterms, 1) - 1
        say('      of which %-44s %+.4f pp of U\n', hterms{k,1}, k_pp*sh*h1.(hterms{k,1}));
    end
    say('    hours per worker gap AU_H_GAP        %+.4f pp of U\n', -k_pp*sh*dHG);
    say('    trend hours per head AU_HRS_TR_L     %+.4f pp of U\n', -k_pp*sh*dHT);
    say('    market hours-per-head level HMKT_REL %+.4f pp of U\n', -k_pp*sh*dHR);
    say('    N_MKT identity residual change       %+.4f pp of U\n', k_pp*sh*dNMres);
    % the hours-per-worker gap at Q1, term by term (consumption_joint.mod:3581)
    hgL = v(sim0,'AU_H_GAP',L);
    say('\n  AU_H_GAP law at Q1 (consumption_joint.mod:3607): rho_h*H_GAP(-1) %+.6f, alpha_h_y*YHAT_NM_DEM/w_qn_nm %+.6f, -lambda_h*(H_GAP(-1)-H_STAR_GAP(-1)) %+.6f, res 0; = %+.6f (launch %+.6f, launch residual %+.6f)\n', ...   % RERUN_87A34: row HM's law
        P('au_rho_h')*hgL, P('au_alpha_h_y')*v(sim0,'AU_YHAT_NM_DEM',Q1)/P('au_w_qn_nm'), -P('au_lambda_h')*(hgL - v(sim0,'AU_H_STAR_GAP',L)), v(sim0,'AU_H_GAP',Q1), hgL, rL.HGAP);
    say('  AU_LFP_GAP law at Q1: rho*LFP(-1) %+.6f, alpha*U_GAP(-1)/100 %+.6f, res 0; = %+.6f (launch %+.6f, launch residual %+.6f)\n', ...
        P('au_rho_lfp')*lf0, P('au_alpha_lfp_u')*v(sim0,'AU_U_GAP',L)/100, lf1, lf0, rL.LFP);

    % ---------------------------------------------------------------- 4. counterfactuals: hold ONE launch residual on the projection
    say('\n## 4. Counterfactual R0 simulations: AU_U at %s / %s / %s / %s (launch %.4f)\n', char(Q1), char(Q1+1), char(Q1+3), char(Q1+7), v(sim0,'AU_U',L));
    cf = {'default (the paper''s baseline)', '', 0; ...
          'u-gap identity residual held at its launch value', 'res_AU_U_GAP', rL.UGAP; ...
          'hours-host residual held at its launch value', 'res_AU_L_MKT', hL.RES; ...
          'hours-per-worker gap residual held at its launch value', 'res_AU_H_GAP', rL.HGAP; ...
          'participation gap residual held at its launch value', 'res_AU_LFP_GAP', rL.LFP};
    say('%-58s %9s %9s %9s %9s\n', 'variant', char(Q1), char(Q1+1), char(Q1+3), char(Q1+7));
    paths = struct();
    for k = 1:size(cf, 1)
        inn = innov0;
        if ~isempty(cf{k,2})
            x = inn{cf{k,2}}.data; x(:) = x(:) + cf{k,3}; inn{cf{k,2}} = dseries(x, inn.dates(1), cf{k,2});
            s = auspac_simul_bw(init, T, inn);
        else
            s = sim0;
        end
        say('%-58s %9.4f %9.4f %9.4f %9.4f   (held %s = %+.6g)\n', cf{k,1}, v(s,'AU_U',Q1), v(s,'AU_U',Q1+1), v(s,'AU_U',Q1+3), v(s,'AU_U',Q1+7), cf{k,2}, cf{k,3});
        paths.(sprintf('v%d', k)) = s;
    end
    say('%-58s %9.4f %9.4f %9.4f %9.4f\n', 'R184 employment-target add-factor OFF (NTGT_DECAY=0)', v(simN,'AU_U',Q1), v(simN,'AU_U',Q1+1), v(simN,'AU_U',Q1+3), v(simN,'AU_U',Q1+7));
    % all four residuals held together
    inn = innov0;
    for k = 2:size(cf, 1), x = inn{cf{k,2}}.data; x(:) = x(:) + cf{k,3}; inn{cf{k,2}} = dseries(x, inn.dates(1), cf{k,2}); end
    sAll = auspac_simul_bw(init, T, inn);
    say('%-58s %9.4f %9.4f %9.4f %9.4f\n', 'all four launch residuals held', v(sAll,'AU_U',Q1), v(sAll,'AU_U',Q1+1), v(sAll,'AU_U',Q1+3), v(sAll,'AU_U',Q1+7));

    % ---------------------------------------------------------------- 5. paths for the record
    fc = fopen(outc, 'w');
    vv = {'AU_U','AU_U_GAP','AU_UBAR_EFF','AU_N_LEVEL','AU_LFP_GAP','AU_N','AU_N_MKT','AU_N_M','AU_N_NMK','AU_N_AG','AU_L_MKT','AU_H_GAP','AU_HRS_TR_L', ...
          'AU_HMKT_REL_L','AU_NSUP_L','AU_NSTAR_L','AU_L_TARGET','AU_L_O','AU_L_HAT','pe_l_o','pe_l_hat','AU_Y_GAP','AU_YHAT_NM_DEM'};
    fprintf(fc, 'run,date'); fprintf(fc, ',%s', vv{:}); fprintf(fc, '\n');
    runs = {'default', sim0; 'r184off', simN; 'hold_ugapres', paths.v2; 'hold_hoursres', paths.v3; 'hold_hgapres', paths.v4; 'hold_lfpres', paths.v5; 'hold_all4', sAll};
    for r = 1:size(runs, 1)
        for o = -8:13, d = L + o;
            fprintf(fc, '%s,%s', runs{r,1}, char(d));
            for k = 1:numel(vv), fprintf(fc, ',%.10g', v(runs{r,2}, vv{k}, d)); end
            fprintf(fc, '\n');
        end
    end
    fclose(fc);
    [~, wsha] = system(['git hash-object ' wsj]); wsha = strtrim(wsha);   % RERUN_87A34: the hash of the joint that ran
    say('\nFFA PROBE: DONE -- model %s (workspace joint, asserted byte-identical to the live record), launch %s\n', wsha(1:min(12, end)), char(L));
catch e
    say('FFA PROBE: ABORTED -- %s\n', e.message);
    for k = 1:numel(e.stack), say('  at %s:%d\n', e.stack(k).name, e.stack(k).line); end
end
end

function g = Gfun(ub, nl, lf, phi)
% consumption_joint.mod:3517 without its residual (RERUN_87A34: 87a34d84bad6's line)
g = 100*(1 - ub/100)*(1 - exp(nl - phi*lf));
end

function [h, s, r] = hours_terms(S, d, P)
% every term of consumption_joint.mod:2944 (RERUN_87A34: 87a34d84bad6's line) at quarter d, from the dseries S; s = their sum excluding the residual, r = the residual
lm = @(dd) log(S.AU_L_MKT(dd).data);
dl = @(dd) lm(dd) - lm(dd-1);
h.EC  = P('au_ecm_pac_l')*(S.AU_L_TARGET(d-1).data - lm(d-1));
h.MOM = P('au_l_pac_L1')*dl(d-1);
h.L2  = P('au_l_pac_L2')*dl(d-2);
h.L3  = P('au_l_pac_L3')*dl(d-3);
h.PEO = S.pe_l_o(d).data;
h.GN  = P('pac_l_component1_pac_growth_neutrality_correction')*(S.AU_L_O(d-1).data - S.AU_L_O(d-2).data);
h.PEH = P('au_l_hat_w')*S.pe_l_hat(d).data;
h.YG  = P('au_l_ygap_sr')*S.AU_YHAT_NM_DEM(d).data;
h.DY  = P('au_l_dy')*(S.AU_YHAT_NM_DEM(d).data - S.AU_YHAT_NM_DEM(d-1).data);
s = h.EC + h.MOM + h.L2 + h.L3 + h.PEO + h.GN + h.PEH + h.YG + h.DY;
r = dl(d) - s;
h.RES = r;
s = s + r;   % the full right-hand side = dlog L_MKT
end

function fprintf_both(fp, varargin)
fprintf(varargin{:}); fprintf(fp, varargin{:});
end
