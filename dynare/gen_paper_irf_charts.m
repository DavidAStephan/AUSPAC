% gen_paper_irf_charts.m — regenerate IRF chart PNGs for the working paper from the
% PRODUCTION (REGIME=0 / VAR-backward) baseline, computed the same way as gen_var_irfs.m
% (backward transition T = -J0\Jm1, R = -J0\Jexo; no forward jumpers in REGIME=0).
% FIXES (2026-06-19): (1) -DREGIME=0 (was solving the default HYBRID regime); (2) shock
% eps_pQ -> eps_pQ_nm (renamed); (3) scaling — rate shocks (eps_i, eps_tp) normalised to
% 100bp (sc=0.25/stdv, matching check_bk_var / the paper text); the other shocks shown at
% 1 standard deviation (unit-agnostic, robust to the two-class shock-unit doctrine).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr; ss = zeros(n,1);
yy0 = repmat(ss,3,1); x0 = zeros(1,ne);
g1 = full(au_pac.dynamic_g1(yy0, x0, M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T = -(J0 \ Jm1); R = -(J0 \ Jexo);
fprintf('REGIME=0 backward: max|eig(T)|=%.5f\n', max(abs(eig(T))));
stdv = sqrt(diag(M_.Sigma_e));
art_dir = 'paper_artifacts';

% {shock, label, scaling-mode} — '100bp' => sc=0.25/stdv (rate); '1sd' => sc=1
shocks = {
    'eps_i',     '100bp monetary tightening',  '100bp';
    'eps_q_us',  'foreign demand (1 s.d.)',    '1sd';
    'eps_pcom',  'commodity price (1 s.d.)',   '1sd';
    'eps_pQ_nm', 'cost-push (1 s.d.)',         '1sd';
    'eps_g',     'govt spending (1 s.d.)',     '1sd';
    'eps_tp',    '100bp term premium',         '100bp';
};
panel_vars = {'ln_Q','yhat_au','pi_au','dln_c','dln_ib','dln_ih','s_gap','i_10y','piQ','pi_w','pi_c','dln_n'};
panel_lbl  = {'ln Q (real GDP)','Output gap','CPI inflation','\Delta ln C','\Delta ln I_B','\Delta ln I_H','s gap (AUD)','10Y yield','\pi_Q (VA price)','\pi_w (wages)','\pi_c (CPI deflator)','\Delta ln N'};
H = 40;
gidx = @(v) find(strcmp(M_.endo_names, v), 1);

irf_of = @(j, sc) prop_irf(T, R, j, stdv, sc, n, H);

for s = 1:size(shocks,1)
    shock = shocks{s,1}; lbl = shocks{s,2}; mode = shocks{s,3};
    j = find(strcmp(M_.exo_names, shock), 1);
    if isempty(j), fprintf('  shock %s not found, skip\n', shock); continue; end
    sc = strcmp(mode,'100bp') * (0.25/stdv(j)) + strcmp(mode,'1sd') * 1.0;
    Y = irf_of(j, sc);
    fh = figure('visible','off','Position',[100 100 1200 700]);
    for v = 1:numel(panel_vars)
        subplot(3,4,v); iv = gidx(panel_vars{v});
        if ~isempty(iv)
            x = Y(iv,:) * 100;   % -> percent
            plot(0:H-1, x, 'b-', 'LineWidth',1.3); hold on; yline(0,'k:');
            grid on; title(panel_lbl{v},'FontSize',9); xlabel('Q'); ylabel('%');
        end
    end
    sgtitle(sprintf('AU-PAC IRFs — %s (REGIME=0 production / VAR)', lbl),'FontSize',11);
    saveas(fh, fullfile(art_dir, sprintf('irf_%s_v3.png', shock))); close(fh);
    fprintf('  wrote irf_%s_v3.png\n', shock);
end

% output-gap overview (all shocks; rate shocks 100bp, others 1 s.d.)
fh = figure('visible','off','Position',[100 100 900 400]); colors = lines(size(shocks,1));
for s = 1:size(shocks,1)
    j = find(strcmp(M_.exo_names, shocks{s,1}), 1); if isempty(j), continue; end
    sc = strcmp(shocks{s,3},'100bp') * (0.25/stdv(j)) + strcmp(shocks{s,3},'1sd') * 1.0;
    Y = irf_of(j, sc);
    plot(0:H-1, Y(gidx('yhat_au'),:)*100, 'LineWidth',1.3, 'Color',colors(s,:)); hold on;
end
yline(0,'k:'); grid on; legend(shocks(:,2),'Location','best','FontSize',8);
title('Output-gap responses to all shocks (REGIME=0 production)','FontSize',11);
xlabel('Quarters'); ylabel('% deviation');
saveas(fh, fullfile(art_dir,'irf_overview_output_v3.png')); close(fh);
fprintf('  wrote irf_overview_output_v3.png\ndone.\n');

function Y = prop_irf(T, R, j, stdv, sc, n, H)
    Y = zeros(n,H); Y(:,1) = R(:,j)*stdv(j)*sc; for t=2:H, Y(:,t)=T*Y(:,t-1); end
end
