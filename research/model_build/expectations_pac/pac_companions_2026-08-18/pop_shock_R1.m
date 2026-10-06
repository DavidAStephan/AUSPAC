function pop_shock_R1()
% pop_shock_R1 -- REGIME=1 benchmark for the rho_pop adjudication.
%
% R1 solves pac_expectation forward EXACTLY, so it is the yardstick for whether syncing the
% employment companion's rho_pop (0.95 -> live 0.5579) moves the frozen h-vector expectation
% TOWARD the truth or away from it. R0 numbers come from results_pop_shock_R0.txt:
%     committed (rho_pop 0.95)   +17.65697 @Q2
%     synced    (rho_pop 0.5579) +15.02116 @Q3
%
%   matlab -sd dynare -batch "addpath('../research/model_build/expectations_pac/pac_companions_2026-08-18'); pop_shock_R1"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
evalin('base', 'dynare au_pac.mod -DREGIME=1 nograph nolog noclearall');
M_ = evalin('base','M_'); oo_ = evalin('base','oo_');

H = 60;
dr = oo_.dr; iv = dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else, ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx = iv(ns+(1:(np+nb)));
u = zeros(M_.exo_nbr,1); u(strcmp(cellstr(M_.exo_names),'eps_pop_bar')) = 0.25;
Y = zeros(M_.endo_nbr,H); Y(iv,1) = dr.ghu*u;
for t = 2:H, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
en = cellstr(M_.endo_names);
g = @(v) Y(find(strcmp(en,v),1),:).';

pe = 100*g('pac_expectation_pac_n_nm');
nh = 100*g('n_hat');
nl = 100*g('ln_n_level_nm');

OUTD = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(OUTD,'results_pop_shock_R1.txt'),'w');
pr = @(varargin) fprintf(fid, varargin{:});
pr('pop_shock_R1 -- REGIME=1 (EXACT forward solution), eps_pop_bar 0.25. Series x100.\n\n');
[~,q] = max(abs(pe)); [~,qn] = max(abs(nh)); [~,ql] = max(abs(nl));
pr('  pac_expectation_pac_n_nm  EXACT  %+9.5f @Q%d\n', pe(q), q);
pr('  n_hat  (target)                  %+9.5f @Q%d\n', nh(qn), qn);
pr('  ln_n_level_nm                    %+9.5f @Q%d\n\n', nl(ql), ql);
pr('  BENCHMARK COMPARISON of the employment PAC expectation peak:\n');
pr('    R0 committed (companion rho_pop 0.95)    +17.65697 @Q2\n');
pr('    R0 synced    (companion rho_pop 0.5579)  +15.02116 @Q3\n');
pr('    R1 EXACT                                 %+9.5f @Q%d\n\n', pe(q), q);
pr('    |committed - exact| = %9.5f\n', abs(17.65697 - pe(q)));
pr('    |synced    - exact| = %9.5f\n', abs(15.02116 - pe(q)));
if abs(15.02116-pe(q)) < abs(17.65697-pe(q))
    pr('    => the SYNC MOVES THE APPROXIMATION TOWARD the exact solution.\n');
else
    pr('    => the sync moves the approximation AWAY from the exact solution.\n');
end
pr('\n   Q    R1 exact expectation      R1 n_hat      R1 ln_n_level_nm\n');
for t = [1 2 3 4 8 12 20 30 40 60]
    pr('  %3d   %18.6f %14.6f %18.6f\n', t, pe(t), nh(t), nl(t));
end
fclose(fid);
type(fullfile(OUTD,'results_pop_shock_R1.txt'));
end
