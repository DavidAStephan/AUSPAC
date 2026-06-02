% verify_p37.m — one-compile verification of the P3.7 audit fixes (#1/#2/#4).
% Compiles au_pac.mod ONCE, then: (a) BK / steady-state tally -> check_bk_report.txt,
% (b) IRF peaks -> paper_irf_peaks.txt + saved_irfs_hybrid_writeback.mat + charts,
% (c) explicit PASS/FAIL verdict on the commodity-sign flip and monetary-IRF invariance.
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('/Users/davidstephan/Documents/AUSPAC/dynare/verify_p37.m')"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
dynare au_pac.mod

% ============================ (a) BK / steady-state =============================
ev     = oo_.dr.eigval;
n_exp  = sum(abs(ev) > 1 + 1e-9);
maxss  = max(abs(oo_.steady_state));
solved = isfield(oo_,'dr') && isfield(oo_.dr,'ghx') && ~isempty(oo_.dr.ghx) && all(isfinite(oo_.dr.ghx(:)));
lines = {};
lines{end+1} = sprintf('========== au_pac BK / steady-state diagnostic (P3.7) ==========');
lines{end+1} = sprintf('Dynare %s', dynare_version);
if solved, lines{end+1} = 'Decision rule solved: YES  ->  Blanchard-Kahn SATISFIED';
else,      lines{end+1} = 'Decision rule solved: NO   ->  *** BK / SOLVE FAILED ***'; end
lines{end+1} = sprintf('explosive eigenvalues (|.|>1): %d', n_exp);
if isfield(oo_.dr,'edim'), lines{end+1} = sprintf('oo_.dr.edim: %d', oo_.dr.edim); end
lines{end+1} = sprintf('largest |eig| = %.5f', max(abs(ev)));
lines{end+1} = sprintf('max|steady_state| = %.3e (gap model -> expect ~0)', maxss);
txt = strjoin(lines, '\n');
fprintf('\n%s\n', txt);
fid = fopen('check_bk_report.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);

% ============================ (b) IRF peaks + artifacts =========================
irfs = oo_.irfs;
save('saved_irfs_hybrid_writeback.mat','irfs');
fid = fopen('paper_irf_peaks.txt','w');
pk_shocks  = {'eps_i','eps_q_us','eps_pcom','eps_pQ_nm','eps_g','eps_tp'};
pk_lbl     = {'100bp monetary','1pp foreign demand','10pct commodity','1pp cost-push','1pp govt','100bp term premium'};
pk_targets = [0.25, 1.0, 10.0, 1.0, 1.0, 0.25];
pk_vars    = {'ln_Q','yhat_au','pi_au','dln_c','dln_ib','dln_ih','dln_n','s_gap','i_10y','piQ','pi_w','pi_c'};
for s = 1:length(pk_shocks)
    idx = find(strcmp(M_.exo_names, pk_shocks{s}));
    if isempty(idx), fprintf('  [skip] shock %s not in model\n', pk_shocks{s}); continue; end
    stderr = sqrt(M_.Sigma_e(idx,idx)); scale = pk_targets(s)/stderr;
    fprintf(fid, '\n=== %s (scale=%.2f) ===\n', pk_lbl{s}, scale);
    for k = 1:length(pk_vars)
        fn = [pk_vars{k} '_' pk_shocks{s}];
        if isfield(irfs, fn)
            x = irfs.(fn)*scale;
            [mn, qi] = min(x(1:min(40,length(x)))); [mx, qm] = max(x(1:min(40,length(x))));
            if abs(mn) > abs(mx), fprintf(fid, '  %-12s  %+.4f%%  Q%d\n', pk_vars{k}, mn, qi);
            else,                 fprintf(fid, '  %-12s  %+.4f%%  Q%d\n', pk_vars{k}, mx, qm); end
        end
    end
end
fclose(fid); fprintf('Wrote paper_irf_peaks.txt\n');

art_dir = 'paper_artifacts';
shocks = {'eps_i','100bp monetary tightening',0.25;'eps_q_us','1pp foreign demand',1.0; ...
    'eps_pcom','10% commodity price',10.0;'eps_pQ_nm','1pp cost-push',1.0; ...
    'eps_g','1pp govt spending',1.0;'eps_tp','100bp term premium',0.25};
panel_vars = {'ln_Q','yhat_au','pi_au','dln_c','dln_ib','dln_ih','s_gap','i_10y','piQ','pi_w','pi_c','dln_n'};
panel_lbl  = {'ln Q (real GDP)','Output gap','CPI inflation','\Delta ln C','\Delta ln I_B','\Delta ln I_H','s gap (AUD)','10Y yield','\pi_Q (VA price)','\pi_w (wages)','\pi_c (CPI deflator)','\Delta ln N'};
for s = 1:size(shocks,1)
    shock=shocks{s,1}; lbl=shocks{s,2}; target=shocks{s,3};
    idx=find(strcmp(M_.exo_names,shock)); if isempty(idx), continue; end; scale=target/sqrt(M_.Sigma_e(idx,idx));
    fh=figure('visible','off','Position',[100 100 1200 700]);
    for v=1:min(12,length(panel_vars))
        subplot(3,4,v); fn=[panel_vars{v} '_' shock];
        if isfield(irfs,fn)
            x=irfs.(fn)(1:min(40,length(irfs.(fn))))*scale;
            plot(0:length(x)-1,x,'b-','LineWidth',1.3); hold on; yline(0,'k:');
            grid on; title(panel_lbl{v},'FontSize',9); xlabel('Q'); ylabel('%');
        end
    end
    sgtitle(sprintf('AU-PAC IRFs — %s (P3.7 audit fixes #1/#2/#4)',lbl),'FontSize',11);
    saveas(fh,fullfile(art_dir,sprintf('irf_%s_v3.png',shock))); close(fh);
end
fprintf('Wrote IRF charts\n');

% ============================ (c) VERDICT =======================================
ei = find(strcmp(M_.exo_names,'eps_i'));    sc_m = 0.25/sqrt(M_.Sigma_e(ei,ei));
pc = find(strcmp(M_.exo_names,'eps_pcom')); sc_c = 10.0/sqrt(M_.Sigma_e(pc,pc));
lnQ_m   = irfs.ln_Q_eps_i(1:40)*sc_m;        [trough_m,qm] = min(lnQ_m);
lnQ_c   = irfs.ln_Q_eps_pcom*sc_c;
yhat_c  = irfs.yhat_au_eps_pcom*sc_c;
[mx_c,qmx] = max(lnQ_c(1:40)); [mn_c,qmn] = min(lnQ_c(1:40));
recon_err = max(abs(oo_.steady_state));  % SS recon proxy; identity checked below
% ln_QN_recon == ln_QN over the eps_pcom IRF (issue #4 guard)
if isfield(irfs,'ln_QN_recon_eps_pcom') && isfield(irfs,'ln_QN_eps_pcom')
    recon_irf_err = max(abs(irfs.ln_QN_recon_eps_pcom - irfs.ln_QN_eps_pcom));
else, recon_irf_err = NaN; end

vlines = {};
vlines{end+1} = '================ P3.7 VERIFICATION VERDICT ================';
vlines{end+1} = sprintf('BK            : n_exp=%d (expect 5), max|eig|=%.5f, solved=%d', n_exp, max(abs(ev)), solved);
vlines{end+1} = sprintf('MONETARY 100bp: ln_Q trough %+.4f%% @Q%d  (pre-fix -0.1117 @Q11)', trough_m, qm);
vlines{end+1} = sprintf('COMMODITY +10%%: ln_Q max(1:40) %+.4f%% @Q%d, min(1:40) %+.4f%% @Q%d', mx_c, qmx, mn_c, qmn);
vlines{end+1} = sprintf('COMMODITY +10%%: ln_Q @Q13=%+.4f%% (pre-fix -0.4407), @Q40=%+.4f%%, @Q200=%+.4f%%', lnQ_c(13), lnQ_c(40), lnQ_c(200));
vlines{end+1} = sprintf('COMMODITY +10%%: yhat_au @Q16=%+.4f%% (pre-fix -0.3889)', yhat_c(16));
vlines{end+1} = sprintf('RECON guard   : max|ln_QN_recon - ln_QN| over eps_pcom IRF = %.2e (expect ~0)', recon_irf_err);
% audit #7 GDP-E=GDP-P diagnostic: sd_gap = yhat_E - yhat_au (reporting-only)
if isfield(irfs,'sd_gap_eps_i') && isfield(irfs,'sd_gap_eps_pcom')
    sd_m = irfs.sd_gap_eps_i(1:40)*sc_m; sd_c = irfs.sd_gap_eps_pcom*sc_c;
    [~,im]=max(abs(sd_m)); [~,ic]=max(abs(sd_c(1:40)));
    vlines{end+1} = sprintf('SD_GAP (#7)   : monetary max|sd_gap|=%.4f%% @Q%d (expect ~0, mining inert); commodity sd_gap @Q40=%+.4f%%', abs(sd_m(im)), im, sd_c(40));
end
% expansionary if ln_Q is positive at its dominant turning point AND not net-negative early
if mx_c >= abs(mn_c) && lnQ_c(13) > 0
    vlines{end+1} = '>>> COMMODITY: NET-EXPANSIONARY  => FIX #1 PASS';
else
    vlines{end+1} = '>>> COMMODITY: still net-contractionary / mixed => REVIEW (may need #3 re-estimation)';
end
if abs(trough_m - (-0.1117)) < 0.03
    vlines{end+1} = '>>> MONETARY: ~unchanged (within 0.03pp) => headline PRESERVED';
else
    vlines{end+1} = sprintf('>>> MONETARY: shifted by %+.4fpp vs -0.1117 => INSPECT', trough_m - (-0.1117));
end
vlines{end+1} = '===========================================================';
vtxt = strjoin(vlines,'\n');
fprintf('\n%s\n', vtxt);
fid = fopen('verify_p37_report.txt','w'); fprintf(fid,'%s\n',vtxt); fclose(fid);
fprintf('Wrote verify_p37_report.txt\n');
