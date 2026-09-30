%% xmT_fxswitch_probe -- XM-T (2026-08-10) imports/exports cross-model pass.
%
% QUESTION (do not assert it, measure it): AUSPAC's trade-volume TARGETS read the REAL
% EXCHANGE RATE objects s_bar + s_gap (au_pac.mod:3206 exports, :3253 imports), plus an
% import-deflator EC RESIDUAL (p_M_ne - p_M_ne_star). All four comparators instead read a
% persistent RELATIVE TRADE PRICE:
%   ECB-MC eq.16  mtr* = wer + a1*(meed - yed),        a1 = -0.30 (se 0.024, all 5 countries)
%   ECB-MC eq.19  xtr* = wdr + a1*(xtd - cxd),         a1 = -1.03..-1.16 (se 0.16)
%   PEER-B  tradeblock:78/135  (pmgs_nc - py_nc) and 2*(pxgs_nc/wpnc)*rtwi
%   FR-BDF eq.74  m* = d_MO + 1.11*(pX - pMO);  eq.70  x* = dW - 1.27*(pX - pCX)
%
% s_bar = -theta_rer_com*pcom_bar (au_pac.mod:2597) and s_gap is stationary, so NEITHER moves
% under a permanent NOMINAL FX shock. The relative trade prices DO move, and stay moved for as
% long as domestic prices lag (theta_rer = 0.0067 => half-life ~103q).
%
% If the hypothesis holds we should see, under eps_e_lvl (permanent 10% depreciation):
%   s_gap, s_bar          ~ 0 at every horizon
%   p_M_ne - pQ_nm        persistently elevated (decades)
%   p_M_ne - p_M_ne_star  back to ~0 within a few quarters   <-- the only price the target reads
%   m_ne_gap / ln_m       ~no expenditure-switching after the first few quarters
%
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "xmT_fxswitch_probe"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr; ys = oo_.dr.ys;
yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1 = g1(:,1:n); J0 = g1(:,n+1:2*n); Jexo = g1(:,3*n+1:3*n+ne);
T = -(J0\Jm1); R = -(J0\Jexo);

H  = 2000;
gvraw = @(Y,v) Y(find(strcmp(M_.endo_names,v),1),:);

fid = fopen('diagnostics/xmT_fxswitch_probe.txt','w');
pr = @(varargin) fprintf(fid, varargin{:});

qs = [1 2 4 8 12 20 40 80 200 400 1000 2000];

for shk = {'eps_e_lvl','eps_pcm_f','eps_tot_perm','eps_pcom','eps_i'}
  jk = find(strcmp(M_.exo_names,shk{1}),1);
  Y  = zeros(n,H); Y(:,1) = R(:,jk)*10.0; for t=2:H, Y(:,t) = T*Y(:,t-1); end
  g  = @(v) gvraw(Y,v);

  % percent-class deflator levels are already in percent; fraction-class volumes x100
  rows = {
    's_gap (x100 = pp)',            100*g('s_gap')
    's_bar (pp)',                        g('s_bar')
    'e_level (pp)',                      g('e_level')
    'pcm_aud_level (pp)',                g('pcm_aud_level')
    'p_M_ne_level (pp)',                 g('p_M_ne_level')
    'pQ_level_nm (pp)',                  g('pQ_level_nm')
    'RELPRICE p_M_ne-pQ_nm (pp)',        g('p_M_ne_level') - g('pQ_level_nm')
    'ECRESID p_M_ne-p_M_ne_star (pp)',   g('p_M_ne_level') - g('p_M_ne_star_level')
    'p_X_level (pp)',                    g('p_X_level')
    'p_oil_aud_level (pp)',              g('p_oil_aud_level')
    'RELPRICE p_X-p_oil_aud (pp)',       g('p_X_level') - g('p_oil_aud_level')
    'ln_m_level (x100=%)',          100*g('ln_m_level')
    'ln_x_level (x100=%)',          100*g('ln_x_level')
    'yhat_au (x100=%)',             100*g('yhat_au')
    'tbn_gdp (pp)',                      g('tbn_gdp')
    'dln_x (%/q)',                  100*g('dln_x')
    'dln_m (%/q)',                  100*g('dln_m')
    'pi_c (%/q)',                        g('pi_c')
  };

  % 'permanent' dropped 2026-08-11: eps_e_lvl is a 10%% LEVEL shock and is no longer permanent
  % (PPPANCHOR unwinds it); eps_pcm_f / eps_tot_perm still are. The label must not assert otherwise.
  pr('\n================ %s x10 (10%% level shock), REGIME=0 ================\n', shk{1});
  pr('%-34s', 'variable'); for q = qs, pr('%10s', sprintf('Q%d',q)); end; pr('\n');
  for i = 1:size(rows,1)
    s = rows{i,2};
    pr('%-34s', rows{i,1}); pr('%10.4f', s(qs)); pr('\n');
  end

  % half-lives of the two competing price signals
  rel = abs(g('p_M_ne_level') - g('pQ_level_nm'));
  ecr = abs(g('p_M_ne_level') - g('p_M_ne_star_level'));
  for nm = {'RELPRICE p_M_ne-pQ_nm','ECRESID p_M_ne-p_M_ne_star'}
     if strcmp(nm{1}(1:3),'REL'), s = rel; else, s = ecr; end
     [pk,pq] = max(s);
     k = find(s(pq:end) < pk/2, 1);
     if isempty(k)
        pr('%-34s peak %+.4f @Q%d  half-life NOT reached by Q%d\n', nm{1}, pk, pq, H);
     else
        pr('%-34s peak %+.4f @Q%d  half-life %d q (%.1f yr)\n', nm{1}, pk, pq, k, k/4);
     end
  end
end
fclose(fid);
type('diagnostics/xmT_fxswitch_probe.txt');
