function c_base_object(regime)
% c_base_object(regime) -- is the live c_hat income BASE the same object as the income
% aggregation the consumption companion writes out and multiplies by a_c_y = 0?
%
% THE QUESTION. §1.-54 read the companion's a_c_y = 0 (live 1.0) as a wired-but-weightless
% omission of a unit-loaded income driver -- the §1.-53 shape. That reading assumes the two
% sides are the same object. They are not, and this measures it:
%
%   LIVE base       (ln_QN_cyc - ln_QN_g - phi_fo*w_qn_m*ln_QN_m_cyc)/norm_c_inc
%                   ln_QN_cyc accumulates (dln_y_star - g_y), i.e. DE-DRIFTED POTENTIAL
%                   OUTPUT -- a production-function object (capital, population, TFP,
%                   participation, hours). Supply side.
%
%   COMPANION agg   (1-phi_fo)*w_qn_m*q_m_gap + w_qn_nm*yhat_nm
%                     + w_qn_nmk*yhat_nmk_gap + w_qn_dw*yhat_dw_gap
%                   a VA-weighted sum of output GAPS. Demand side.
%
% If they are the same object their paths should track. If the live base is a trend object,
% a demand shock (eps_i) moves it far less than it moves the gap aggregation, while a supply
% shock (eps_lambdaN, TFP) does the reverse. That is a falsifiable test, and it decides
% whether "restoring" a_c_y would reproduce the live channel or wire a different one.
%
%   matlab -sd dynare -batch "addpath('../research/model_build/expectations_pac/pac_companions_2026-08-18'); c_base_object(0)"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
evalin('base', sprintf('dynare au_pac.mod -DREGIME=%d nograph nolog noclearall', regime));
M_ = evalin('base','M_'); oo_ = evalin('base','oo_');

H = 60;
dr = oo_.dr; iv = dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else, ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx = iv(ns+(1:(np+nb)));
en = cellstr(M_.endo_names); pn = cellstr(M_.param_names);
P = @(p) M_.params(find(strcmp(pn,p),1));
exn = cellstr(M_.exo_names);

OUTD = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(OUTD, sprintf('results_c_base_object_R%d.txt',regime)),'w');
pr = @(varargin) fprintf(fid, varargin{:});
pr('c_base_object -- REGIME=%d. Is the live c_hat income BASE the companion''s gap aggregation?\n\n', regime);
pr('LIVE base      = (ln_QN_cyc - ln_QN_g - phi_fo*w_qn_m*ln_QN_m_cyc)/norm_c_inc   [x a_c_y = %.3f]\n', P('a_c_y'));
pr('COMPANION agg  = (1-phi_fo)*w_qn_m*q_m_gap + w_qn_nm*yhat_nm + w_qn_nmk*yhat_nmk_gap + w_qn_dw*yhat_dw_gap\n');
pr('               (the aggregation aux_consumption.mod:194 writes and multiplies by a_c_y = 0)\n\n');
pr('All series x100. norm_c_inc = %.6f, phi_fo = %.2f\n\n', P('norm_c_inc'), P('phi_fo'));

shocks = {'eps_i', 'monetary (DEMAND)'; 'eps_lambdaN','TFP trend (SUPPLY)'; 'eps_pop_bar','population trend (SUPPLY)'};

for s = 1:size(shocks,1)
    sh = shocks{s,1};
    is = find(strcmp(exn,sh),1);
    if isempty(is), pr('[shock %s not in this build -- skipped]\n\n', sh); continue; end
    u = zeros(M_.exo_nbr,1); u(is) = 0.25;
    Y = zeros(M_.endo_nbr,H); Y(iv,1) = dr.ghu*u;
    for t = 2:H, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
    g = @(v) Y(find(strcmp(en,v),1),:).';

    base = 100*( g('ln_QN_cyc') - g('ln_QN_g') - P('phi_fo')*P('w_qn_m')*g('ln_QN_m_cyc') ) / P('norm_c_inc');
    agg  = 100*( (1-P('phi_fo'))*P('w_qn_m')*g('q_m_gap') + P('w_qn_nm')*g('yhat_nm') ...
                 + P('w_qn_nmk')*g('yhat_nmk_gap') + P('w_qn_dw')*g('yhat_dw_gap') );

    [~,qb] = max(abs(base)); [~,qa] = max(abs(agg));
    pr('--------------------------------------------------------------------------------\n');
    pr('SHOCK %s -- %s\n', sh, shocks{s,2});
    pr('--------------------------------------------------------------------------------\n');
    pr('  LIVE base       peak %+10.5f @Q%-3d\n', base(qb), qb);
    pr('  COMPANION agg   peak %+10.5f @Q%-3d\n', agg(qa), qa);
    if abs(agg(qa)) > 1e-12
        pr('  ratio |base peak| / |agg peak| = %8.4f\n', abs(base(qb))/abs(agg(qa)));
    end
    % correlation of the two paths -- same object => near 1
    b0 = base - mean(base); a0 = agg - mean(agg);
    if norm(b0)>1e-12 && norm(a0)>1e-12
        pr('  correlation of the two paths over %d quarters: %+.4f\n', H, (b0'*a0)/(norm(b0)*norm(a0)));
    end
    pr('\n   Q %16s %16s\n','LIVE base','COMPANION agg');
    for t = [1 2 4 8 12 20 40 60]
        pr('  %3d %16.6f %16.6f\n', t, base(t), agg(t));
    end
    pr('\n');
end
fclose(fid);
type(fullfile(OUTD, sprintf('results_c_base_object_R%d.txt',regime)));
end
