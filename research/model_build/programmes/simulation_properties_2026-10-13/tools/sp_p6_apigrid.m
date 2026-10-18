function sp_p6_apigrid(out, R)
% sp_p6_apigrid -- PREREG_SP_P3.md Addendum O: R0 grid over au_s_pi on the model at R: the class RER leg (AU_S_GAP + AU_S_BAR) on eps_eff_bar
% (+0.01 AU_EFF_L permanent) and eps_pQ_nm (class arm, unit impulse; sign-only). Post-compile switch; a diagnostic. Token 'SP_P6 APIGRID: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params; T = 120; [~, sha] = system('git hash-object consumption_joint.mod'); ip = find(strcmp(M_.param_names, 'au_s_pi'));
SD = shock_defs('class'); A = {'eps_eff_bar', 0.01; 'eps_pQ_nm', 1};
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
p('SP_P6 APIGRID (R0) | consumption_joint.mod %s | live au_s_pi %.4f\n  a_pi |  eps_eff_bar: peak (Q)  lead Q1-4 |  eps_pQ_nm: peak (Q)  lead Q1-4\n', strtrim(sha), P0(ip));
for api = 0:0.1:1
    M_.params = P0; M_.params(ip) = api; p('  %.1f ', api);
    evalc('[init, innov0, exon, last] = auspac_baseline(T);'); s0 = auspac_simul_bw(init, T, innov0); r = (last+1):(last+T);
    for a = 1:size(A,1)
        sh = SD(strcmp({SD.cert}, A{a,1}));
        try
            [s1, ~] = shock_run_arm(sh, A{a,2}, innov0, exon, init, T, last);
            rer = (s1.AU_S_GAP(r).data + s1.AU_S_BAR(r).data) - (s0.AU_S_GAP(r).data + s0.AU_S_BAR(r).data);
            [~, iq] = max(abs(rer(1:40))); [~, il] = max(abs(rer(1:4)));
            p('|   %+9.4f (Q%2d)  %+9.4f ', rer(iq), iq, rer(il));
        catch err, p('|   FAILED %s ', err.message(1:min(40,end))); end
    end
    p('\n');
end
p('SP_P6 APIGRID: DONE\n'); fclose(fid); type(out);
end
