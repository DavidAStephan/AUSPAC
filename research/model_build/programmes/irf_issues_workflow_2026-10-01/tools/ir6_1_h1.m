function ir6_1_h1()
% ir6_1_h1 -- IR6.1 (R171), DIAGNOSIS ONLY: what moves unemployment in the FIRST forecast quarter once the employment host starts at its
% target (AUSPAC_REBASE_NTGT_DECAY = 0.9; h1 does not depend on rho). The launch quarter (init at `last`) against h1 and h2 of the no-shock
% forecast, for every link of AU_U = AU_UBAR_EFF + AU_U_GAP, AU_U_GAP = 100(1 - UBAR_EFF/100)(1 - exp(N_LEVEL - phi*LFP_GAP)) + res,
% N_LEVEL = log AU_N - NSTAR_L, AU_N = N_MKT + N_M + N_NMK + N_AG; and the terms of the market-employment host at h1.
% Writes evidence/ir6/h1.txt. CWD: auspac/model.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ir6_1_h1: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity'));
here = fileparts(mfilename('fullpath')); fd = fopen(fullfile(here, '..', 'evidence', 'ir6', 'h1.txt'), 'w'); c1 = onCleanup(@() fclose(fd));
global M_ options_ %#ok<GVMIS,NUSED>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
c0 = onCleanup(@() cellfun(@(v) setenv(v, ''), {'AUSPAC_LAUNCH', 'AUSPAC_REBASE_NTGT_DECAY'}));
P = @(n) M_.params(strcmp(M_.param_names, n));
H = 12; V = {'AU_U', 'AU_UBAR_EFF', 'AU_U_GAP', 'AU_N_LEVEL', 'AU_LFP_GAP', 'AU_NSTAR_L', 'AU_N_MKT', 'AU_N_M', 'AU_N_NMK', 'AU_N_AG', 'AU_N'};
fprintf(fd, 'ir6_1_h1 | %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
for o = {'2010Q1', '2015Q4', '2017Q4', '2023Q2', '2026Q2'}
    for mode = {'', '0.9'}
        if strcmp(o{1}, '2026Q2'), setenv('AUSPAC_LAUNCH', ''); else, setenv('AUSPAC_LAUNCH', o{1}); end
        setenv('AUSPAC_REBASE_NTGT_DECAY', mode{1});
        evalc('[init, innov0, exon, last] = auspac_baseline(H, struct(''res_carry'', ''rebase'', ''trend'', true));');
        s = auspac_simul_bw(init, H, innov0); lab = mode{1}; if isempty(lab), lab = 'off'; end
        fprintf(fd, '\n== %s  convention %s\n', o{1}, lab);
        for k = 1:numel(V)
            x0 = init.(V{k})(last).data; x1 = s.(V{k})(last+1).data; x2 = s.(V{k})(last+2).data;
            if any(strcmp(V{k}, {'AU_N_MKT', 'AU_N_M', 'AU_N_NMK', 'AU_N_AG', 'AU_N'}))
                fprintf(fd, '   %-12s launch %10.4f | 100*dlog h1 %+8.4f h2 %+8.4f\n', V{k}, x0, 100*log(x1/x0), 100*log(x2/x1));
            else
                fprintf(fd, '   %-12s launch %+10.5f | d h1 %+9.5f h2 %+9.5f\n', V{k}, x0, x1 - x0, x2 - x1);
            end
        end
        jr = strcmp(exon, 'res_AU_U_GAP');
        rl = NaN; if ismember('res_AU_U_GAP', init.name), rl = init.res_AU_U_GAP(last).data; end
        fprintf(fd, '   res_AU_U_GAP launch (history; NaN = not in init) %+.5f | projection h1 %+.5f\n', rl, innov0.data(1, jr));
        % the market-employment host's terms at h1 (consumption_joint.mod:2531)
        g = @(v, t) s.(v)(last+t).data; gi = @(v) init.(v)(last).data;
        ecm = P('au_ecm_pac_n') * (gi('AU_N_TARGET') - log(gi('AU_N_MKT')));
        mom = P('au_n_pac_L1') * (log(gi('AU_N_MKT')) - log(init.AU_N_MKT(last-1).data));
        l2 = P('au_n_pac_L2') * g('AU_DLN_N2', 1) + P('au_n_pac_L3') * gi('AU_DLN_N2');
        peo = g('pe_n_o', 1); gn = P('pac_n_component1_pac_growth_neutrality_correction') * (gi('AU_N_O') - init.AU_N_O(last-1).data);
        peh = P('au_n_hat_w') * g('pe_n_hat', 1); yg = P('au_n_ygap_sr') * g('AU_YHAT_NM_DEM', 1);
        dq = P('au_n_dy') * (log(g('AU_Q_NM', 1)) - log(gi('AU_Q_NM'))); rr = innov0.data(1, strcmp(exon, 'res_AU_N_MKT'));
        tot = log(g('AU_N_MKT', 1)) - log(gi('AU_N_MKT'));
        fprintf(fd, '   N_MKT host h1 (x100): ECM %+.4f | momentum L1 %+.4f | L2/L3 %+.4f | pe_n_o %+.4f | GN %+.4f | pe_n_hat %+.4f | ygap_sr %+.4f | dy %+.4f | res %+.4f | sum %+.4f vs dlog %+.4f\n', ...
                100*[ecm mom l2 peo gn peh yg dq rr], 100*(ecm+mom+l2+peo+gn+peh+yg+dq+rr), 100*tot);
    end
end
fprintf(fd, '\nIR6.1 H1: DONE\n');
end
