% perm_income_anticipation.m -- do the LIVE expectation terms say anything under a PERMANENT shock?
%
%   matlab -sd dynare -batch "addpath('../research/blocks/industry/mining_pac_2026-08-14'); perm_income_anticipation"
%
% The question: consumers' PAC expectation is minted on a strictly-contracting companion, so it
% should be SILENT about a permanent shift (contributes ~0), whereas the mining companion now
% carries the trend and should speak. "Silent" and "wrong" are different failures, and the
% distinction is the whole reason mining needed fixing and consumption does not.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph noclearall
global M_ oo_
T = 400;
dr = oo_.dr; iv = dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else,                     ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx = iv(ns + (1:(np+nb)));
endo = cellstr(M_.endo_names); exo = cellstr(M_.exo_names);

shk  = {'eps_pop_bar','eps_gprod','eps_lambdaN_LR','eps_tot_perm'};
vars = {'pac_expectation_pac_c','c_hat','pv_yh','yh_ratio_hat', ...
        'pac_expectation_pac_n_nm','n_hat', ...
        'pac_expectation_pac_pQ_nm','piQ_hat', ...
        'pac_expectation_pac_ib_m','ib_m_hat'};

OUT = fullfile(fileparts(mfilename('fullpath')),'perm_income_anticipation.txt');
fid = fopen(OUT,'w');
function_out = @(L) fprintf('%s',L);

L = sprintf(['PERMANENT-SHOCK ANTICIPATION: what each PAC expectation term contributes\n' ...
   'REGIME=0 | %s\nColumns: Q1 (impact), Q8, Q40, Q399 (long run).\n' ...
   'A term that ->0 at Q399 is SILENT about the permanent shift; the EC does the level work.\n\n'], ...
   datestr(now,'yyyy-mm-dd HH:MM'));
fprintf('%s',L); fprintf(fid,'%s',L);

cols = [1 8 40 399];
for s = 1:numel(shk)
    j = find(strcmp(exo, shk{s}));
    if isempty(j), continue, end
    Y = zeros(M_.endo_nbr,T); u = zeros(M_.exo_nbr,1); u(j)=1.0;
    Y(iv,1) = dr.ghu*u;
    for t=2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
    L = sprintf('=== %s (unit impulse) ===\n%-30s%12s%12s%12s%12s\n', shk{s}, 'variable','Q1','Q8','Q40','Q399');
    fprintf('%s',L); fprintf(fid,'%s',L);
    for v = 1:numel(vars)
        k = find(strcmp(endo, vars{v}));
        L = sprintf('%-30s', vars{v});
        if isempty(k), L=[L sprintf('%12s','n/a')];
        else, for c=cols, L=[L sprintf('%12.6f', Y(k,c))]; end, end
        L=[L sprintf('\n')]; fprintf('%s',L); fprintf(fid,'%s',L);
    end
    fprintf(fid,'\n'); fprintf('\n');
end
fclose(fid);
fprintf('written: %s\n', OUT);
