% report_nominal.m -- OFFLINE nominal-aggregate reporting for the production REGIME=0 model.
% Builds nominal GDP / exports / imports IRFs by combining the REAL-quantity levels (FRACTION-class,
% x100 -> percent) with the DEFLATOR levels (PERCENT-class, x1) in CONSISTENT units. This is the
% correct place for nominal P*Q aggregation -- the in-model ln_YEN/XN/MN hub adds the two unit
% classes DIRECTLY (deflator term inflated 100x; ln_YEN reports -12.5% vs the correct -0.38% under
% 100bp) and is report-only/buggy. This helper bypasses it; NO model change.
%
%   nominal_pct(t) = real_level_IRF(t) x 100  +  deflator_level_IRF(t) x 1
%
% It reconstructs the FULL-state IRF from the backward T/R map, so it can read ANY variable
% (ln_x_level / p_M_level / ...) regardless of the stoch_simul reporting list.
%
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "report_nominal"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr; ys = oo_.dr.ys;
rv = M_.dynamic_g1_sparse_rowval; cv = M_.dynamic_g1_sparse_colval; cp = M_.dynamic_g1_sparse_colptr;
g1 = full(au_pac.dynamic_g1([ys;ys;ys], zeros(1,ne), M_.params, ys, rv,cv,cp));
T = -(g1(:,n+1:2*n) \ g1(:,1:n)); R = -(g1(:,n+1:2*n) \ g1(:,3*n+1:3*n+ne));
vidx = @(v) find(strcmp(M_.endo_names,v),1);
sidx = @(s) find(strcmp(M_.exo_names,s),1);

% nominal aggregate := real-quantity level (x100) + deflator level (x1), both percent
AGG = { 'nominal GDP',     'ln_Q',       'pQ_level';
        'nominal exports', 'ln_x_level', 'p_X_level';
        'nominal imports', 'ln_m_level', 'p_M_level' };
% headline shocks at policy-relevant impulses (same convention as solve_backward_nl.m)
SH  = {'eps_i','eps_pcom','eps_tot_perm'};
IMP = [ 0.25,   3.0,       10.0 ];
LBL = {'100bp monetary','commodity (+3)','perm ToT (+10%)'};
H = 200;

L = {}; L{end+1} = '===== OFFLINE NOMINAL AGGREGATES (REGIME=0; real x100 + deflator x1, consistent percent) =====';
for si = 1:numel(SH)
    j = sidx(SH{si}); if isempty(j), continue; end
    Y = zeros(n,H); Y(:,1) = R(:,j)*IMP(si); for t=2:H, Y(:,t)=T*Y(:,t-1); end
    L{end+1} = sprintf('\n#### %s : %s ####', SH{si}, LBL{si});
    L{end+1} = sprintf('%-16s %12s %12s %12s %8s', 'aggregate','peak %','(real x100)','(defl x1)','@Q');
    for a = 1:size(AGG,1)
        ir = vidx(AGG{a,2}); id = vidx(AGG{a,3});
        if isempty(ir) || isempty(id), L{end+1}=sprintf('%-16s   [missing component %s/%s]', AGG{a,1}, AGG{a,2}, AGG{a,3}); continue; end
        realp = Y(ir,:)*100; deflp = Y(id,:)*1; nomp = realp + deflp;
        [~,q] = max(abs(nomp));
        L{end+1} = sprintf('%-16s %12.4f %12.4f %12.4f %8d', AGG{a,1}, nomp(q), realp(q), deflp(q), q);
    end
    % CSV (all horizons): nominal levels + their real/deflator split, + nominal GDP growth (annualized)
    fn = sprintf('report_nominal_%s.csv', SH{si});
    fid = fopen(fn,'w'); fprintf(fid,'quarter,nomGDP,nomX,nomM,GDP_real,GDP_defl,nomGDP_growth_ann\n');
    gdpr = Y(vidx('ln_Q'),:)*100; gdpd = Y(vidx('pQ_level'),:); ng = gdpr+gdpd;
    nx = colsum(Y,vidx('ln_x_level'),vidx('p_X_level'));
    nm = colsum(Y,vidx('ln_m_level'),vidx('p_M_level'));
    for t=1:H
        gr = NaN; if t>1, gr = 4*(ng(t)-ng(t-1)); end   % annualized nominal-GDP growth (pp)
        fprintf(fid,'%d,%.6g,%.6g,%.6g,%.6g,%.6g,%.6g\n', t, ng(t), nx(t), nm(t), gdpr(t), gdpd(t), gr);
    end
    fclose(fid);
    L{end+1} = sprintf('  wrote %s', fn);
end
txt = strjoin(L,'\n'); fprintf('\n%s\n', txt);
fid=fopen('report_nominal_report.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);

function s = colsum(Y, ir, id)
    if isempty(ir) || isempty(id), s = nan(1,size(Y,2)); else, s = Y(ir,:)*100 + Y(id,:)*1; end
end
