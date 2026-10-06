% floor_diag — PASS 30 AFTERMATH. K1 fired on all four legs. Before any replacement is
% designed, MEASURE WHY: is the 1e-8 discrepancy MY enumeration, or is it the floor the
% backward solver leaves in the simulated path itself?
% Writes only to research/dd_twin_finish_2026-08-23/ (rule P30 K5). CWD = dd_twin/model/.
assert(isfile(fullfile(pwd,'consumption_joint.mod')));
root = fileparts(pwd); repo = fileparts(root);
out = fullfile(repo,'research','dd_twin_finish_2026-08-23','floor_diag.txt');
fid = fopen(out,'w'); f = @(varargin) fprintf(fid,varargin{:});
f('PASS 30 AFTERMATH — WHY DID K1 FIRE? measured, not guessed\nrun stamp: %s\n\n', ...
  char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 60;
[init, innov0, exon, last] = twin_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
X1 = innov0.data; X1(1, strcmp(exon,'res_AU_I_GAP')) = X1(1, strcmp(exon,'res_AU_I_GAP')) + 0.25;
sim1 = simul_backward_model(init, T, dseries(X1, last+1, exon));
rng = (last+1):(last+T);

% THE DIRECT TEST: evaluate the CONSUMPTION HOST EQUATION on the RAW simulated path, in
% levels, with no differencing and no recursion of mine. Whatever is left is the solver's.
g  = @(s,v) s.(v)(rng).data;
gt = @(s,v) subsref(s.(v)(rng).data, substruct('()', {2:T, 1}));   % Q2..QT, no ()() chaining
lc1 = log(g(sim1,'AU_HH_COR')); tg1 = g(sim1,'AU_HH_TARGET');
oc1 = g(sim1,'AU_HH_OCOR_L');
lhs1 = lc1(2:end) - lc1(1:end-1);
rhs1 = pval('au_ecm_pac_consumption')*(tg1(1:end-1) - lc1(1:end-1)) ...
     + pval('au_hh_cor_pac_L1')*[0; lc1(2:end-1)-lc1(1:end-2)] ...
     + gt(sim1,'pe_ocor') ...
     + pval('pac_consumption_component1_pac_growth_neutrality_correction')*[0; oc1(2:end-1)-oc1(1:end-2)] ...
     + pval('a_c_i')*gt(sim1,'pe_i_gap') + pval('a_c_pi')*gt(sim1,'pe_pi_gap') ...
     + pval('a_c_pv_yh')*gt(sim1,'pe_yh') + pval('a_c_pv_ygap')*gt(sim1,'pe_c_ygap') ...
     + pval('a_c_pv_ugap')*gt(sim1,'pe_c_ugap');
r_eq = lhs1 - rhs1;
f('CONSUMPTION HOST RESIDUAL on the RAW simulated path (levels, no differencing, no recursion):\n');
f('  max |lhs - rhs| over Q2..Q%d = %.4e\n', T, max(abs(r_eq)));
f('  median                       = %.4e\n', median(abs(r_eq)));
f('  worst quarter                = Q%d\n\n', find(abs(r_eq)==max(abs(r_eq)),1)+1);
f('  ⭑ IF THIS IS ~1e-8 THEN NO ENUMERATION CAN REPRODUCE THE PATH BETTER, and the 1e-10\n');
f('    wall in DECISION_RULE_P30 K1 was set BELOW THE ACHIEVABLE FLOOR.\n\n');

f('SCALE, which is what turns a level tolerance into a log error:\n');
f('  AU_HH_COR level Q1 = %.6g\n', max(g(sim1,'AU_HH_COR')));
f('  AU_IB_NM level Q1  = %.6g\n', max(g(sim1,'AU_IB_NM')));
f('  AU_IH level Q1     = %.6g\n', max(g(sim1,'AU_IH')));
f('  AU_PQ level Q1     = %.6g\n\n', max(g(sim1,'AU_PQ')));

f('THE SOLVER''S OWN SETTINGS, read from options_ (never typed):\n');
global options_
try, f('  options_.dynatol.f  = %.4e\n', options_.dynatol.f); catch, f('  options_.dynatol.f  UNSET\n'); end
try, f('  options_.dynatol.x  = %.4e\n', options_.dynatol.x); catch, f('  options_.dynatol.x  UNSET\n'); end
try, f('  options_.simul.maxit = %d\n', options_.simul.maxit); catch, end
try, f('  options_.solve_tolf = %.4e\n', options_.solve_tolf); catch, f('  options_.solve_tolf UNSET\n'); end
try, f('  options_.solve_tolx = %.4e\n', options_.solve_tolx); catch, f('  options_.solve_tolx UNSET\n'); end

% AND THE SECOND HYPOTHESIS, tested rather than assumed: is any ENUMERATED TERM WRONG?
% Drop each term in turn and see how much worse the residual gets. A term that is genuinely
% in the equation must make things ORDERS worse when removed.
f('\nDROP-ONE-TERM CONTROL on the same raw residual — a term that belongs makes it worse:\n');
terms = {'pe_ocor', gt(sim1,'pe_ocor'); ...
         'GN*diff(AU_HH_OCOR_L(-1))', pval('pac_consumption_component1_pac_growth_neutrality_correction')*[0; oc1(2:end-1)-oc1(1:end-2)]; ...
         'a_c_i*pe_i_gap', pval('a_c_i')*gt(sim1,'pe_i_gap'); ...
         'a_c_pi*pe_pi_gap', pval('a_c_pi')*gt(sim1,'pe_pi_gap'); ...
         'a_c_pv_yh*pe_yh', pval('a_c_pv_yh')*gt(sim1,'pe_yh'); ...
         'a_c_pv_ygap*pe_c_ygap', pval('a_c_pv_ygap')*gt(sim1,'pe_c_ygap'); ...
         'a_c_pv_ugap*pe_c_ugap', pval('a_c_pv_ugap')*gt(sim1,'pe_c_ugap')};
f('  %-30s %14s %10s\n', 'term dropped', 'max|resid|', 'x full');
for k = 1:size(terms,1)
    f('  %-30s %14.4e %10.1f\n', terms{k,1}, max(abs(r_eq + terms{k,2})), ...
      max(abs(r_eq + terms{k,2}))/max(abs(r_eq)));
end
f('\nFLOOR DIAG: DONE\n');
fclose(fid);
fprintf('floor_diag: wrote %s\n', out);
