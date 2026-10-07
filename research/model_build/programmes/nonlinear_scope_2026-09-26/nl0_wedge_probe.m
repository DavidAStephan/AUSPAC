% nl0_wedge_probe -- PHASE NL0 (register §1.-620/-621): the size of three linearisation wedges on the standard shocks, R0, T = 200,
% CWD auspac/model, the record. For each arm the EXACT object is computed EX POST from the same simulated inputs the model's LINEAR object
% is built from, so the wedge is what the linear object gets wrong along that path (no feedback -- that is the row's own Tier 0):
%   A1  dwelling capital: 100*dlog AU_KH (exact PIM, live) against 100*d AU_KDW_L (the linear chain AU_Q_DW reads);
%   A2  mining capital: 100*dlog KM_exact, KM_exact = (1-delta_m)KM(-1) + AU_IB_M from a launch stock KM0 = IB_M(launch)/0.0172
%       ([assumed] the launch I/K the inventory measured), against 100*d AU_KM_L (the log-linear PIM AU_NLEAF_M and AU_QNM_CYC read);
%   B1  unemployment gap: the exact 100(1-u*/100)(1-exp(N_LEVEL - phi*LFP_GAP)) against the linear 100(phi*LFP_GAP - N_LEVEL) (pp).
% Arms: eps_i +0.25 %/q; eps_g, eps_tot_perm, eps_s and eps_pop_bar at the class table's own normalisation (shock_base_of = 1).
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nl0: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; out = fullfile(fileparts(root), 'research', 'model_build/programmes/nonlinear_scope_2026-09-26', 'nl0_wedge_probe.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P = @(n) M_.params(find(strcmp(M_.param_names, n), 1));
fprintf(fid, 'nl0_wedge_probe | %s | R0 | T=%d | model %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, strtrim(evalc('system(''git hash-object consumption_joint.mod'');')));
[initB, innov0B, exonB, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
ARMS = shock_defs('class'); Q = [1 2 4 8 12 20 40 100 200];
qlab = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false); qh = sprintf(' %9s', qlab{:});
dm = P('au_delta_k_m'); phi = P('au_phi_lfp');
ibm0 = initB.AU_IB_M(lastB).data; KM0 = ibm0/0.0172;
% history of B1 on the base path (a level check): exact vs linear at launch and over the projection
fprintf(fid, 'B1 levels on the NO-SHOCK path: linear u-gap %+.4f / exact %+.4f at Q1; max |linear - exact| over 200 q %.4f pp\n', ...
        ulin(s0, rs(1), phi), uexact(s0, rs(1), phi), max(abs(ulin(s0, rs, phi) - uexact(s0, rs, phi))));
for arm = {'eps_i', 'eps_g', 'eps_tot_perm', 'eps_s', 'eps_pop_bar'}
    sh = ARMS(strcmp({ARMS.cert}, arm{1}) & strcmp({ARMS.arm}, ''));
    if isempty(sh), fprintf(fid, '\n==== %s: not in shock_defs(class) -- skipped\n', arm{1}); continue, end
    try
        if strcmp(arm{1}, 'eps_i')
            sc = 0.25; s1 = shock_run_arm(sh(1), sc, innov0B, exonB, initB, T, lastB);
        else
            p1 = 1.0;
            while true
                try, s1 = shock_run_arm(sh(1), p1, innov0B, exonB, initB, T, lastB); if all(isfinite(s1.AU_YER(rs).data)), break, end, catch, end
                p1 = p1/10; assert(p1 > 1e-8);
            end
            sc = p1/shock_base_of(sh(1).base_kind, s1, s0, rs, lastB);
            for pass = 1:4
                s1 = shock_run_arm(sh(1), sc, innov0B, exonB, initB, T, lastB); bb = shock_base_of(sh(1).base_kind, s1, s0, rs, lastB);
                if abs(bb - 1) < 0.01, break, end, sc = sc/bb;
            end
        end
    catch ME
        fprintf(fid, '\n==== %s: did not solve (%s)\n', arm{1}, ME.message); continue
    end
    a = @(v) s1{v}(rs).data; b = @(v) s0{v}(rs).data;
    row = @(lbl, x) fprintf(fid, '  %-46s%s\n', lbl, sprintf(' %+9.4f', x(Q)));
    fprintf(fid, '\n==== %s (impulse %.6g)\n%-48s%s\n', arm{1}, sc, '', qh);
    kh = 100*(log(a('AU_KH')) - log(b('AU_KH'))); kdw = 100*(a('AU_KDW_L') - b('AU_KDW_L'));
    row('A1 dwelling K: exact 100*dlog AU_KH', kh); row('A1 linear 100*d AU_KDW_L', kdw); row('A1 wedge (linear - exact)', kdw - kh);
    kme = 100*(log(pim(a('AU_IB_M'), KM0, dm)) - log(pim(b('AU_IB_M'), KM0, dm))); kml = 100*(a('AU_KM_L') - b('AU_KM_L'));
    row('A2 mining K: exact PIM 100*dlog', kme); row('A2 linear 100*d AU_KM_L', kml); row('A2 wedge (linear - exact)', kml - kme);
    ue = uexact(s1, rs, phi) - uexact(s0, rs, phi); ul = ulin(s1, rs, phi) - ulin(s0, rs, phi);
    row('B1 u-gap: exact (pp)', ue); row('B1 linear (pp)', ul); row('B1 wedge (linear - exact)', ul - ue);
    row('GDP % (context)', 100*(log(a('AU_YER')) - log(b('AU_YER'))));
end
fprintf(fid, '\nNL0 WEDGE PROBE: DONE\n'); fprintf('nl0 -> %s\n', out);

function km = pim(ib, KM0, dm)   % exact PIM from the launch stock
km = zeros(numel(ib), 1); k = KM0;
for t = 1:numel(ib), k = (1 - dm)*k + ib(t); km(t) = k; end
end
function u = uexact(s, r, phi)
u = 100*(1 - s.AU_UBAR_EFF(r).data/100).*(1 - exp(s.AU_N_LEVEL(r).data - phi*s.AU_LFP_GAP(r).data));
end
function u = ulin(s, r, phi)
u = 100*(phi*s.AU_LFP_GAP(r).data - s.AU_N_LEVEL(r).data);
end
