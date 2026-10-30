function mce_totperm_diag(out)
% mce_totperm_diag -- DIAGNOSTIC for R383 (option 4: the live consumption target's actual-income leg au_c_yinc*AU_YH_INC_AGG). R383's lean run
% (evidence/rvo/) failed D2' (MCE eps_tot_perm consumption +0.93 %, 3.9x the band's far edge) and D3 (MCE eps_tot_perm dwellings +0.076 @Q3,
% was -0.065 @Q9). Re-solves the class table's MCE eps_tot_perm arm (res_AU_PCOM_BAR +0.1 at Q1, pf_exhibit_setup(200), no-shock reference) with
% au_c_yinc at its value and at 0 (outside the PAC h-vector and pac_target_info, so a parameter switch is valid; the MCE recursion reads the
% target as compiled) and prints consumption, its target legs, income, output and the dwelling path. CONTROL C0: at the live value the consumption
% peak over the inner window reproduces the report's +0.9337 to 2e-3. Token 'MCE TOTPERM DIAG: DONE'.
addpath('/Users/davidstephan/Documents/AUSPAC/auspac'); addpath(auspac_paths('dynare')); dynare_config; set(0,'DefaultFigureVisible','off');
root = '/Users/davidstephan/Documents/AUSPAC/auspac'; for d = {'', 'probes', 'parity', 'gates', 'model'}, addpath(fullfile(root, d{1})); end
cd(fullfile(root, 'model')); global M_ %#ok<GVMIS>
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('MCE TOTPERM DIAG | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
ARMS = shock_defs('class'); sh = ARMS(strcmp({ARMS.cert}, 'eps_tot_perm'));
T = 200; W = 160; S0 = pf_exhibit_setup(T); mlP = S0.mlP; pn = cellstr(M_.param_names); iy = find(strcmp(pn, 'au_c_yinc')); P0 = M_.params; v0 = P0(iy);
en = cellstr(M_.endo_names); q = [1 2 3 4 6 8 10 12 16 20 30 40 60 100 160];
for vv = [v0 0]
    M_.params = P0; M_.params(iy) = vv;
    b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul; [oo0, d0] = pf_solve_auspac(T, S0.a, b0);
    a = S0.a; a.ishk = find(ismember(S0.xnames, sh.exo)); a.shock = 0.1; a.shape = [1; zeros(T-1,1)];
    b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul; [oo1, d1] = pf_solve_auspac(T, a, b1);
    g = @(oo, v) oo.endo_simul(strcmp(en, v), mlP+(1:T))'; dl = @(v) 100*(log(g(oo1, v)) - log(g(oo0, v))); dd = @(v) g(oo1, v) - g(oo0, v);
    pv = @(nm) M_.params(strcmp(pn, nm));
    p('\n======== au_c_yinc = %.4f | no-shock relres %.1e ok %d | shock relres %.1e ok %d ========\n%-32s %s\n', vv, d0.relres, d0.ok, d1.relres, d1.ok, 'quarter', sprintf(' %6d', q));
    cc = dl('AU_HH_COR'); [~, qm] = max(abs(cc(1:W)));
    if vv == v0, p('C0: consumption peak %+.4f @Q%d vs report +0.9337 -> %d\n', cc(qm), qm, abs(cc(qm) - 0.9337) < 2e-3); end
    R = {'consumption %', cc; 'GDP %', dl('AU_YER'); 'output gap pp', 100*dd('AU_Y_GAP'); 'TARGET x100', 100*dd('AU_HH_TARGET'); ...
         '  OCOR_L (potential + ToT) x100', 100*dd('AU_HH_OCOR_L'); '  PV_YH x100', 100*dd('AU_PV_YH'); '  income leg yinc*YH_INC_AGG x100', 100*vv*dd('AU_YH_INC_AGG'); ...
         '  real-rate legs x100', 100*(pv('au_c_tw_i_live')*dd('AU_I_GAP') + pv('au_c_tw_pi_live')*dd('AU_PI_GAP')); '  wealth leg (t-1) x100', 100*pv('au_c_w')*[0; dd('AU_WEALTH_GAP')]; ...
         'YH_INC_AGG (income gap) x100', 100*dd('AU_YH_INC_AGG'); 'dwelling investment %', dl('AU_IH'); 'policy rate pp ann', 4*dd('AU_I_GAP'); 'real exchange rate % (s gap)', dd('AU_S_GAP')};
    for i = 1:size(R,1), x = R{i,2}; p('%-32s %s\n', R{i,1}, sprintf(' %+6.3f', x(q))); end
    ih = dl('AU_IH'); [mx, qx] = max(ih(1:W)); [mn, qn] = min(ih(1:W)); p('dwellings: positive lobe %+.4f @Q%d | negative lobe %+.4f @Q%d\n', mx, qx, mn, qn);
end
M_.params = P0; p('\nMCE TOTPERM DIAG: DONE\n');
end
