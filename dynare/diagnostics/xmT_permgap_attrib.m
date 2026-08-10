%% xmT_permgap_attrib -- XM-T (2026-08-10): WHICH LEG makes yhat_au non-reverting?
%
% check_bk_var passed before XM-T2/T3 with every non-monetary gap target reverting
% (eps_pcom: yhat_au peak -0.500% @Q15, end +0.007%). After them it FAILS:
% eps_pcom peak +0.378% @Q44, end +0.156% -- a PERMANENT output gap where there was none,
% and the Dutch-disease sign flipped.
%
% Attribute it: re-solve at the compiled parameters with gamma_x and/or gamma_m_pne zeroed.
% Zeroing the coefficient removes that leg's contribution exactly (both enter linearly), so
% the four cells decompose the permanence without a recompile.
%
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "xmT_permgap_attrib"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr;
ix_gx = find(strcmp(M_.param_names,'gamma_x'),1);
ix_gm = find(strcmp(M_.param_names,'gamma_m_pne'),1);
p0 = M_.params;

fid = fopen('diagnostics/xmT_permgap_attrib.txt','w');
fprintf(fid, 'XM-T permanent-gap attribution (REGIME=0). gamma_x=%.4f gamma_m_pne=%.4f compiled.\n\n', p0(ix_gx), p0(ix_gm));

cells = { 'BOTH LIVE (as committed)      ', p0(ix_gx), p0(ix_gm)
          'EXPORT leg only (gm_pne = 0)  ', p0(ix_gx), 0
          'IMPORT leg only (gamma_x = 0) ', 0,         p0(ix_gm)
          'NEITHER (both zero)           ', 0,         0 };

shocks = {'eps_pcom','eps_e_perm','eps_q_us','eps_tot_perm'};
H = 800;

for c = 1:size(cells,1)
    pp = p0; pp(ix_gx) = cells{c,2}; pp(ix_gm) = cells{c,3};
    ys = oo_.dr.ys;                      % SS is unchanged: both legs are SS=0 objects
    yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
    g1 = full(au_pac.dynamic_g1(yy0, x0, pp, ys, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    Jm1 = g1(:,1:n); J0 = g1(:,n+1:2*n); Jexo = g1(:,3*n+1:3*n+ne);
    T = -(J0\Jm1); R = -(J0\Jexo);
    fprintf(fid, '--- %s ---\n', cells{c,1});
    fprintf(fid, '%-14s %12s %12s %12s %12s %12s\n','shock','yhat peak','@Q','yhat end','|end|/|pk|','x/m LR %');
    for s = 1:numel(shocks)
        jk = find(strcmp(M_.exo_names,shocks{s}),1);
        Y = zeros(n,H); Y(:,1) = R(:,jk)*10.0; for t=2:H, Y(:,t)=T*Y(:,t-1); end
        gv = @(v) Y(find(strcmp(M_.endo_names,v),1),:)*100;
        y = gv('yhat_au'); w = 1:min(400,H);
        [pk,pq] = max(abs(y(w))); pk = y(pq);
        lxv = gv('ln_x_level'); lmv = gv('ln_m_level');
        fprintf(fid, '%-14s %12.4f %12d %12.4f %12.4f  x %+.3f / m %+.3f\n', ...
            shocks{s}, pk, pq, y(H), abs(y(H))/max(abs(pk),1e-12), ...
            lxv(H), lmv(H));
    end
    fprintf(fid,'\n');
end
fclose(fid);
type('diagnostics/xmT_permgap_attrib.txt');
