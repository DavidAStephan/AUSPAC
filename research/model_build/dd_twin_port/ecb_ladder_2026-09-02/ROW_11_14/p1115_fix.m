% p1115_fix -- ROW 11.15: p1114_fwd.m re-run UNDER THE apply_11_15.py HARNESS REPAIR (R1 refused-step, R2 rung split). Was: ROW 11.14 forward-regime diagnosis (L75A: HY no-shock ramp fails; PF eps_i Newton stalls at 1.31e-10).
% Scratch clone S1114 (11.14 applied, pilot re-run). For each regime: the no-shock reference and the eps_i arm
% (class_table_probe.m's own arm construction), primary route then pf_solve_pereq, and BOUNDEDNESS of the path
% (the ROW 11.13 lesson: relres inside the wall is not a solution). MEASUREMENT ONLY.
assert(exist('SCR','var') == 1 && exist('LAB','var') == 1); addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fullfile(SCR,'auspac'); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'model')); addpath(fullfile(root,'gates'));
cd(fullfile(root,'model')); global M_ options_ oo_ %#ok<GVMIS>
fid = fopen(['/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_14/p1115_fix_report_' LAB '.txt'],'w'); rep = @(varargin) fprintf(fid, varargin{:});
T = 200; ARMS = shock_defs('class'); sh = ARMS(find(strcmp({ARMS.cert},'eps_i') & [ARMS.primary],1));
% ---------------- PF (the MCE file of record), class-table idiom
S0 = pf_exhibit_setup(T);
b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul; [oo0, d0] = pf_solve_auspac(T, S0.a, b0);
rep('PF no-shock: ok %d relres %.3e | max|AU_S_GAP| %.3f max|AU_PQ_NM_CYC| %.3f\n', d0.ok, d0.relres, bnd(T,oo0,S0.mlP,'AU_S_GAP'), bnd(T,oo0,S0.mlP,'AU_PQ_NM_CYC'));
a = S0.a; a.ishk = find(ismember(S0.xnames, sh.exo)); a.shock = 0.25; a.shape = [1; zeros(T-1,1)];
b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul; [oo1, d1] = pf_solve_auspac(T, a, b1);
rep('PF eps_i primary: ok %d iter %g relres %.3e polish %d\n', d1.ok, d1.iter, d1.relres, d1.polish);
b2 = b1; b2.pereq = 0; [oo1b, d1b] = pf_solve_pereq(T, a, b2);
rep('PF eps_i pereq: mode %s iter %g relres %.3e\n', d1b.pereq_mode, d1b.iter, d1b.relres);
for pair = {{oo1,'primary'},{oo1b,'pereq'}}
  o = pair{1}{1}; lab = pair{1}{2};
  en = M_.endo_names; x = @(nm) o.endo_simul(strcmp(en,nm), S0.mlP+(1:T)) - oo0.endo_simul(strcmp(en,nm), S0.mlP+(1:T));
  rer = x('AU_S_GAP'); pic = x('AU_PI_C'); cyc = x('AU_PQ_NM_CYC');
  [tr,tq] = min(rer(1:60));
  rep('  %-7s RER trough %+.4f @Q%d, Q60/Q120/Q200 %+.4f %+.4f %+.4f | AU_PI_C Q4/8/12 %+.4f %+.4f %+.4f | CYC Q8/Q40/Q200 %+.4f %+.4f %+.4f\n', ...
      lab, tr, tq, rer(60), rer(120), rer(200), pic(4), pic(8), pic(12), cyc(8), cyc(40), cyc(200));
end
% which equations carry the stalled residual? (the largest per-equation residual rows)
if isfield(d1, 'resid_by_eq') && ~isempty(d1.resid_by_eq), [~, ix] = sort(abs(d1.resid_by_eq), 'descend'); rep('  largest residual eqs: %s\n', strjoin(M_.endo_names(ix(1:min(6,end))), ', ')); end
% ---------------- HY
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
enames = M_.endo_names; xnamesB = M_.exo_names;
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initH, innov0H, exonH, lastH] = auspac_baseline(2*T); ishkH = find(strcmp(exonH,'res_AU_I_GAP'));
BinitH = zeros(numel(enames), M_.maximum_lag); for i = 1:numel(enames), BinitH(i,:) = initH{enames{i}}(lastH-M_.maximum_lag+1:lastH).data; end
XallH = zeros(2*T, numel(xnamesB)); for j = 1:numel(xnamesB), XallH(:,j) = innov0H{xnamesB{j}}.data; end
build_joint_mce(struct('mode','hybrid','fin',true));
dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
a0h = pf_map_auspac(enames, xnamesB, initH, lastH, BinitH, XallH, ishkH, 0.25);
opt = struct('tolmode','relative','auxinit',true);
[h0, e0] = pf_solve_ramp(T, a0h, opt); rf = ''; if isfield(e0,'rampfail'), rf = sprintf(' rampfail T=%g', e0.rampfail); end
rep('\nHY no-shock ramp: ok %d relres %.3e%s rungs %s\n', e0.ok, e0.relres, rf, strjoin(e0.rungmodes, ','));
if e0.ok
  ah = a0h; ah.shape = [1; zeros(T-1,1)]; o3 = opt; o3.shock = true; [h1, e1] = pf_solve_ramp(T, ah, o3);
  en = M_.endo_names; xh = @(nm) h1.endo_simul(strcmp(en,nm), a0h.mlP+(1:T)) - h0.endo_simul(strcmp(en,nm), a0h.mlP+(1:T));
  rer = xh('AU_S_GAP'); [tr,tq] = min(rer(1:60)); pic = xh('AU_PI_C');
  rep('HY eps_i ramp: ok %d relres %.3e rungs %s | RER trough %+.4f @Q%d Q200 %+.4f | AU_PI_C Q4/8/12 %+.4f %+.4f %+.4f\n', e1.ok, e1.relres, strjoin(e1.rungmodes, ','), tr, tq, rer(200), pic(4), pic(8), pic(12));
end
o2 = opt; o2.pereq = 0; [h0b, e0b] = pf_solve_pereq(T, a0h, o2);
rep('HY no-shock pereq: mode %s relres %.3e | max|AU_S_GAP| %.3f max|AU_PQ_NM_CYC| %.3f max|AU_I_GAP| %.3f ; AU_PQ_NM_CYC Q1/Q8/Q40/Q100/Q200 = %s\n', e0b.pereq_mode, e0b.relres, ...
    bnd(T,h0b,a0h.mlP,'AU_S_GAP'), bnd(T,h0b,a0h.mlP,'AU_PQ_NM_CYC'), bnd(T,h0b,a0h.mlP,'AU_I_GAP'), mat2str(h0b.endo_simul(strcmp(M_.endo_names,'AU_PQ_NM_CYC'), a0h.mlP+[1 8 40 100 200]),4));
rep('   AU_I_GAP Q1/Q8/Q40/Q100/Q200 = %s\n', mat2str(h0b.endo_simul(strcmp(M_.endo_names,'AU_I_GAP'), a0h.mlP+[1 8 40 100 200]),4));
% the launch state the ramp starts from: the CYC level at the last history quarter
rep('   launch AU_PQ_NM_CYC(last history) = %+.4f ; AU_PQ_HAT = %+.4f ; AU_PI_C = %+.4f\n', initH.AU_PQ_NM_CYC(lastH).data, initH.AU_PQ_HAT(lastH).data, initH.AU_PI_C(lastH).data);
fclose(fid); fprintf('done\n');
function v = bnd(T, oo, mlP, nm)
global M_
v = max(abs(oo.endo_simul(strcmp(M_.endo_names,nm), mlP+(1:T))));
end
