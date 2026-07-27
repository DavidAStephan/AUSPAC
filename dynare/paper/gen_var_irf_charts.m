% gen_var_irf_charts.m -- regenerate the paper's IRF chart PNGs AND print caption
% peaks from the PRODUCTION VAR-dl (REGIME=0) model. REGIME=0 is purely backward, so
% Dynare populates no oo_.irfs; we propagate the linearised backward transition
% T=-J0\Jm1 (as gen_var_irfs.m / check_bk_var.m) and plot/print per-1-std*scale IRFs.
% Writes the SAME filenames the paper references (irf_<shock>_v3.png) so the build picks
% up the VAR-dl charts in place of the retired hybrid ones.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss, ...
   M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo); stdv=sqrt(diag(M_.Sigma_e));
art_dir='paper/paper_artifacts';

shocks = { 'eps_i','100bp monetary tightening',0.25;
           'eps_q_us','1pp foreign demand',1.0;
           'eps_pcom','10% commodity price',10.0;
           'eps_pQ_nm','1pp cost-push',1.0;
           'eps_g','1pp govt spending',1.0;
           'eps_tp','100bp term premium',0.25; };
panel_vars={'ln_Q','yhat_au','pi_au','dln_c','dln_ib','dln_ih','s_gap','i_10y','piQ','pi_w','pi_c','dln_n'};
panel_lbl ={'ln Q (real GDP)','Output gap','CPI inflation','\Delta ln C','\Delta ln I_B','\Delta ln I_H','s gap (AUD)','10Y yield','\pi_Q (VA price)','\pi_w (wages)','\pi_c (CPI defl.)','\Delta ln N'};
% UNITS FIX (2026-06-09, §4.2): MIXED-SCALE model -- rate/inflation vars (pi_*, i_*) are PERCENT/q (display x1);
% quantity levels/gaps/growths are FRACTIONS (display x100). Prior blanket *100 over-stated inflation/rate rows
% 100x (pi_au +80.89 vs TRUE +0.81%/q). Per-variable scale below.
isPercent=@(v) startsWith(v,'pi') || startsWith(v,'i_');
scl      =@(v) 100 - 99*isPercent(v);

fprintf('\n===== VAR-dl (REGIME=0) caption peaks (policy-relevant scales) =====\n');
for s=1:size(shocks,1)
    sh=shocks{s,1}; lbl=shocks{s,2}; target=shocks{s,3};
    j=find(strcmp(M_.exo_names,sh),1);
    if isempty(j), fprintf('  shock %s not found\n',sh); continue; end
    scale=target/stdv(j); H=200; Y=zeros(n,H); Y(:,1)=R(:,j)*stdv(j)*scale;
    for t=2:H, Y(:,t)=T*Y(:,t-1); end
    % --- chart ---
    fh=figure('visible','off','Position',[100 100 1200 700]);
    for v=1:numel(panel_vars)
        subplot(3,4,v); ii=find(strcmp(M_.endo_names,panel_vars{v}),1);
        if ~isempty(ii)
            x=Y(ii,1:40)*scl(panel_vars{v}); plot(0:39,x,'b-','LineWidth',1.3); hold on; yline(0,'k:');
            grid on; title(panel_lbl{v},'FontSize',9); xlabel('Q');
            if isPercent(panel_vars{v}), ylabel('%/q'); else, ylabel('%'); end
        end
    end
    sgtitle(sprintf('AU-PAC IRFs -- %s (production VAR trending-dl)',lbl),'FontSize',11);
    saveas(fh,fullfile(art_dir,sprintf('irf_%s_v3.png',sh))); close(fh);
    % --- caption peaks ---
    fprintf('-- %s (%s, scale %.3f) --\n', sh, lbl, scale);
    for v=1:numel(panel_vars)
        ii=find(strcmp(M_.endo_names,panel_vars{v}),1); if isempty(ii), continue; end
        x=Y(ii,1:40)*scl(panel_vars{v}); [~,q]=max(abs(x));
        u='%'; if isPercent(panel_vars{v}), u='%/q'; end
        fprintf('   %-8s %+9.4f %-3s @Q%-2d\n', panel_vars{v}, x(q), u, q);
    end
    fprintf('  wrote irf_%s_v3.png\n', sh);
end
% --- overview (output gap, all shocks) ---
fh=figure('visible','off','Position',[100 100 900 400]); colors=lines(size(shocks,1));
for s=1:size(shocks,1)
    sh=shocks{s,1}; target=shocks{s,3}; j=find(strcmp(M_.exo_names,sh),1);
    scale=target/stdv(j); H=40; Y=zeros(n,H); Y(:,1)=R(:,j)*stdv(j)*scale;
    for t=2:H, Y(:,t)=T*Y(:,t-1); end
    ii=find(strcmp(M_.endo_names,'yhat_au'),1);
    plot(0:39,Y(ii,:)*100,'LineWidth',1.3,'Color',colors(s,:)); hold on;
end
yline(0,'k:'); grid on; legend(shocks(:,2),'Location','best','FontSize',8);
title('Output gap responses to all shocks (production VAR trending-dl)','FontSize',11);
xlabel('Quarters'); ylabel('% deviation');
saveas(fh,fullfile(art_dir,'irf_overview_output_v3.png')); close(fh);
fprintf('  wrote irf_overview_output_v3.png\ndone.\n');
