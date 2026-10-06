% f1b_acceptance.m -- the TWO acceptance tests register §1.-43 demands, plus the
% population-channel regression test the kind='dl' switch makes necessary.
%
% Run from the repo root:
%   matlab -sd dynare -batch "addpath('../research/blocks/industry/mining_pac_2026-08-14'); f1b_acceptance"
%
% Test 1  permanent-ToT IRF SIGN : eps_tot_perm -> yhat_au must END POSITIVE.
% Test 2  long-run EC RATIO      : ln_ib_m_cyc/ib_m_hat -> 1 at Q399 under eps_tot_perm.
% Test 3  population channel     : same ratio under eps_pop_bar. This is the one the 'dl'
%                                  switch puts at risk -- 'dl' cancels the EC's target term,
%                                  so a target driver the companion does not carry would lose
%                                  its long run entirely if the target-lag slot were fed the
%                                  FULL target rather than the commodity component only.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph noclearall

global M_ oo_
T = 400;

dr    = oo_.dr;
iv    = dr.order_var;
if isfield(dr,'nstatic'), ns = dr.nstatic; np = dr.npred; nb = dr.nboth;
else,                     ns = M_.nstatic; np = M_.npred; nb = M_.nboth; end
sidx  = iv(ns + (1:(np + nb)));

OUT = fullfile(fileparts(mfilename('fullpath')), 'F1b_acceptance.txt');
fid = fopen(OUT, 'w');

hdr = sprintf(['F1b ACCEPTANCE -- mining PAC companion: pcom_bar state + kind=''dl''\n' ...
               'REGIME=0 | %s\ndims: %d endo / %d exo / %d param\n\n'], ...
               datestr(now,'yyyy-mm-dd HH:MM'), M_.endo_nbr, M_.exo_nbr, M_.param_nbr);
fprintf('%s', hdr); fprintf(fid, '%s', hdr);

shocknames = {'eps_tot_perm', 'eps_pcom', 'eps_pop_bar'};
shocksizes = [0.05, 6.4933, 0.001];
vars = {'pcom_bar','pcom_level','pcom_gap','ib_m_hat','ln_Leff_cyc', ...
        'pac_expectation_pac_ib_m','dln_ib_m','ln_ib_m_cyc','yhat_au'};
cols = [1 2 4 8 20 40 100 399];

for s = 1:numel(shocknames)
    nm = shocknames{s};
    js = find(strcmp(cellstr(M_.exo_names), nm));
    if isempty(js)
        L = sprintf('=== %s : NOT IN MODEL, skipped ===\n\n', nm);
        fprintf('%s', L); fprintf(fid, '%s', L); continue
    end

    Y = zeros(M_.endo_nbr, T);
    u = zeros(M_.exo_nbr, 1); u(js) = shocksizes(s);
    Y(iv,1) = dr.ghu * u;
    for t = 2:T
        Y(iv,t) = dr.ghx * Y(sidx, t-1);
    end

    L = sprintf('=== manual IRF to %s (size %.6g) ===\n', nm, shocksizes(s));
    fprintf('%s', L); fprintf(fid, '%s', L);
    L = sprintf('%-28s', 'variable');
    for c = cols, L = [L sprintf('%11s', sprintf('Q%d', c))]; end
    L = [L sprintf('\n')];
    fprintf('%s', L); fprintf(fid, '%s', L);

    for v = 1:numel(vars)
        j = find(strcmp(cellstr(M_.endo_names), vars{v}));
        L = sprintf('%-28s', vars{v});
        if isempty(j)
            L = [L sprintf('%11s','n/a')];
        else
            for c = cols, L = [L sprintf('%11.6f', Y(j,c))]; end
        end
        L = [L sprintf('\n')];
        fprintf('%s', L); fprintf(fid, '%s', L);
    end

    jt = find(strcmp(cellstr(M_.endo_names),'ib_m_hat'));
    jx = find(strcmp(cellstr(M_.endo_names),'ln_ib_m_cyc'));
    jy = find(strcmp(cellstr(M_.endo_names),'yhat_au'));
    tgt = Y(jt,399); x = Y(jx,399);
    if abs(tgt) > 1e-12
        L = sprintf('  --> LONG-RUN EC RATIO ln_ib_m_cyc/ib_m_hat @Q399 = %.4f   (ACCEPT = 1.0000)\n', x/tgt);
    else
        L = sprintf('  --> target %.3e at Q399 (transitory): ratio not applicable\n', tgt);
    end
    fprintf('%s', L); fprintf(fid, '%s', L);

    [~, ip] = max(abs(Y(jy,:)));
    L = sprintf('  --> yhat_au: peak %+.4f%% @Q%d   end(Q399) %+.4f%%\n\n', Y(jy,ip), ip, Y(jy,399));
    fprintf('%s', L); fprintf(fid, '%s', L);
end

fclose(fid);
fprintf('\nwritten: %s\n', OUT);
