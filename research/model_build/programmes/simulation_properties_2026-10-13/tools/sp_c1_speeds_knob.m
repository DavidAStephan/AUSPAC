function sp_c1_speeds_knob(clone_root, out)
% sp_c1_speeds_knob -- SP.C1 v1 diagnosis (R0, DIAGNOSTIC KNOB on the built clone; post-compile parameter switches only): is the heads
% oscillation and the launch swing the INCOHERENT speed set (native EC 0.066 with the heads host's held L1 0.798)? Variants: as built;
% (A) the heads host's whole set carried (EC 0.5034, L1 0.7980, dy 0.2314); (B) the hours host's own fit (EC 0.0661, L1 0.1468, dy 0.2255).
% Reads eps_g and eps_i (class impulses): u at Q2/Q4/Q6/Q8/Q10/Q12/Q16/Q20, the heads and hours-per-worker peak quarters, GDP per hour at
% Q1; and the no-shock u-gap at Q1/Q4/Q8/Q20/Q200 and heads at Q8. Token 'SP_C1 KNOB: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
cd(fullfile(clone_root, 'model')); addpath(clone_root); addpath(fullfile(clone_root, 'parity')); addpath(fullfile(clone_root, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params; T = 200; fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
ctab = fileread(fullfile(clone_root, 'probes', 'class_table_report.txt'));
V = {'as built (EC 0.0661 native, L1 0.7980 held, dy 0.2255)', {}; ...
     '(A) heads set carried: EC 0.5034, L1 0.7980, dy 0.2314', {'au_ecm_pac_l', 0.5034, 'au_l_pac_L1', 0.7979630648079559, 'au_l_dy', 0.2313605526606332}; ...
     '(B) hours conditional fit: EC 0.0661, L1 0.1468, dy 0.2255', {'au_l_pac_L1', 0.146797}; ...
     '(C) hours NATIVE JOINT fit (every member t >= 1.96): EC 0.0661, L1 0.0750, dy 0.6730', {'au_l_pac_L1', 0.0750284929, 'au_l_dy', 0.6729593891}};
Q = [2 4 6 8 10 12 16 20];
for k = 1:size(V,1)
    M_.params = P0; kv = V{k,2}; for j = 1:2:numel(kv), M_.params(strcmp(M_.param_names, kv{j})) = kv{j+1}; end
    evalc('[init, innov0, exon, last] = auspac_baseline(T);'); s0 = auspac_simul_bw(init, T, innov0); r = (last+1):(last+T); rs = last:(last+T);
    u0 = s0.AU_U_GAP(rs).data; n0 = 100*log(s0.AU_N_MKT(rs).data);
    p('\n=== %s ===\n  no-shock u-gap Q1/Q4/Q8/Q20/Q200: %s | market heads (log x100) Q8 - Q0 %+.3f\n', V{k,1}, sprintf('%+.3f ', u0([1 4 8 20 200]+1)), n0(9) - n0(1));
    for a = {'eps_g','eps_i'}
        sz = str2double(regexp(ctab, ['^ARM ' a{1} '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'], 'tokens', 'once', 'lineanchors'));
        ex = strsplit(char(regexp(ctab, ['^ARM ' a{1} '\s+kind=\S+\s+exo=\{([^}]*)\}'], 'tokens', 'once', 'lineanchors')), ',');
        X = innov0.data; for e = 1:numel(ex), ie = find(strcmp(exon, strtrim(ex{e})), 1); X(1, ie) = X(1, ie) + sz; end
        s1 = auspac_simul_bw(init, T, dseries(X, last+1, exon));
        du = s1.AU_U_GAP(r).data - s0.AU_U_GAP(r).data; dH = 100*(s1.AU_H_GAP(r).data - s0.AU_H_GAP(r).data);
        dN = 100*(log(s1.AU_N_MKT(r).data) - log(s0.AU_N_MKT(r).data)); dY = 100*(log(s1.AU_YER(r).data) - log(s0.AU_YER(r).data));
        dL = 100*(log(s1.AU_N(r).data) - log(s0.AU_N(r).data)) + dH; [~, ph] = max(abs(dH(1:20))); [~, pn] = max(abs(dN(1:20)));
        p('  %-6s u %s | heads peak Q%d, hours peak Q%d | GDP/hour Q1 %+.3f (GDP %+.3f) | u peak %+.4f, min-max over Q1..Q20 %+.3f..%+.3f\n', a{1}, sprintf('%+.3f ', du(Q)), pn, ph, dY(1) - dL(1), dY(1), du(find(abs(du(1:40)) == max(abs(du(1:40))), 1)), min(du(1:20)), max(du(1:20)));
    end
end
p('\nSP_C1 KNOB: DONE\n'); fclose(fid); type(out);
end
