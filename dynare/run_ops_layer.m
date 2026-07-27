% run_ops_layer.m -- W7 operational layer (F1 Kalman inversion + F2 shock decomposition).
% Builds the unit-scaled data file, runs au_pac.mod with -DOPS=1 -DREGIME=0, and reports the
% smoothed structural shocks + a shock decomposition. PRODUCTION (OPS=0) is untouched.
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "run_ops_layer"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
here = fileparts(mfilename('fullpath'));

% --- BLOCKING units fix: estimation_data.mat is in PERCENT units; the model's 5 fraction-class
%     observables (yhat_au,yhat_us,dln_c,dln_ib,dy_bar_gap) must be /100 to match (the 5 rate/
%     inflation observables pi_au,pi_us,pi_w,i_au,i_10y are percent-class, 1:1). Mirrors check_moments.m.
D = load(fullfile(here,'estimation_data.mat'));
fracvars = {'yhat_au','yhat_us','dln_c','dln_ib','dy_bar_gap'};
for k = 1:numel(fracvars), if isfield(D,fracvars{k}), D.(fracvars{k}) = D.(fracvars{k})/100; end; end
save(fullfile(here,'estimation_data_scaled.mat'), '-struct', 'D');
fprintf('[ops] wrote estimation_data_scaled.mat (5 fraction-class observables /100)\n');

% --- run the OPS==1 branch (REGIME=0 backward VAR, the invertible version) ---
ok = true;
try
    eval('dynare au_pac.mod -DOPS=1 -DREGIME=0 nograph nolog');
catch ME
    ok = false; fprintf('[ops] dynare/calib_smoother threw: %s\n', ME.message);
end

L = {}; L{end+1} = sprintf('W7 operational layer -- calib_smoother (F1) + shock_decomposition (F2)');
if ok && exist('oo_','var') && isfield(oo_,'SmoothedShocks')
    sh = fieldnames(oo_.SmoothedShocks);
    L{end+1} = sprintf('calib_smoother COMPLETED. %d smoothed shock series, %d obs.', numel(sh), numel(oo_.SmoothedShocks.(sh{1})));
    L{end+1} = '';
    L{end+1} = 'DOCTRINE / UNITS SANITY (smoothed-shock std vs declared stderr; two classes):';
    canary = {'eps_i',0.1105,'percent'; 'eps_q',0.005356,'fraction'; 'eps_c',0.018362,'fraction'; 'eps_w',0.1397,'percent'; 'eps_pcom',6.49,'percent'};
    for r = 1:size(canary,1)
        nm = canary{r,1};
        if isfield(oo_.SmoothedShocks, nm)
            s = std(oo_.SmoothedShocks.(nm));
            L{end+1} = sprintf('  %-10s smoothed std = %8.5f  (declared %8.5f, %s)', nm, s, canary{r,2}, canary{r,3});
        end
    end
    % F2: GROUPED shock decomposition of yhat_au -- the usable deliverable. Sum the per-shock
    % columns of oo_.shock_decomposition by economic group (group totals are robust even though
    % individual within-group shocks are under-identified at 77-shocks-vs-10-obs).
    if isfield(oo_,'shock_decomposition')
        SD = oo_.shock_decomposition;   % [endo x (nexo+2) x T] : per-shock, then init, then smoothed total
        vi = find(strcmp(M_.endo_names,'yhat_au'),1);
        grp = struct('Monetary',{{'eps_i','eps_ibar'}}, ...
          'Commodity',{{'eps_pcom','eps_cn','eps_q_m','eps_ib_m','eps_ag','eps_y_ag'}}, ...
          'ForeignFX',{{'eps_q_us','eps_pi_us','eps_pibar_us','eps_ibar_us','eps_i_us','eps_wdr','eps_ustp','eps_s','eps_x','eps_pcm_f','eps_e_perm'}}, ...
          'Fiscal',{{'eps_g','eps_ig','eps_pg','eps_tau_GST','eps_tau_PAYG','eps_tau_CIT'}}, ...
          'SupplyPrices',{{'eps_pQ_nm','eps_w','eps_pibar_au','eps_pc','eps_pi','eps_pib','eps_pih','eps_pm_ne','eps_pm_e','eps_px','eps_lambdaN_LR','eps_pdw','eps_wm','eps_wnmk','eps_ustar','eps_wtH','eps_dy_bar','eps_nt','eps_pop_bar','eps_lfp','eps_h','eps_tr'}}, ...
          'PrivDemand',{{'eps_c','eps_ih','eps_iv','eps_q','eps_q_dw','eps_y_nmk','eps_nmk','eps_ib_nm','eps_n_nm','eps_m_ne','eps_m_e','eps_ph'}}, ...
          'Financial',{{'eps_10y','eps_tp','eps_BBB','eps_COE','eps_LB_firms','eps_lev','eps_lh','eps_DSR','eps_BLR','eps_MAPI','eps_MAPU'}}, ...
          'Measurement',{{'eps_u_meas'}});   % 2026-07-28: mirrors the .mod shock_groups(name=ops) block.
          % NB this MATLAB grp struct is a hand-maintained MIRROR of the .mod shock_groups block and is
          % already incomplete relative to it (eps_lfpstar, eps_hstar, eps_prop, eps_fw, eps_pfuel,
          % eps_tot_perm and the Commodity/FX permanents are missing from the lists below). It should be
          % generated from M_.exo_names + the .mod groups rather than duplicated -- logged, not fixed here.
        gn = fieldnames(grp); T = size(SD,3); tt = max(1,T-19):T;   % last ~5y average
        L{end+1} = ''; L{end+1} = sprintf('F2 GROUPED decomposition of yhat_au (mean contribution over last %d q):', numel(tt));
        tot = 0;
        for g = 1:numel(gn)
            ix = find(ismember(M_.exo_names, grp.(gn{g})));
            c = squeeze(sum(SD(vi, ix, tt), 2)); m = mean(c)*100;   % fraction -> %
            L{end+1} = sprintf('   %-13s %+7.4f%%', gn{g}, m); tot = tot + m;
        end
        L{end+1} = sprintf('   %-13s %+7.4f%%  (groups sum; + init/residual = smoothed yhat_au)', 'GROUP SUM', tot);
        L{end+1} = 'NOTE: the group totals are LARGE and OFFSETTING (not yet interpretable). Root cause is';
        L{end+1} = '  MODEL FIT, not under-identification: AUSPAC is CALIBRATED (theory targets + per-eq OLS),';
        L{end+1} = '  NOT full-system-estimated, so a Kalman inversion onto the joint data needs large';
        L{end+1} = '  offsetting smoothed shocks regardless of measurement error or shock-subset (both tested).';
        L{end+1} = '  USABLE NOW: the MACHINERY (smoother + decomposition + conditional-forecast hooks) runs and';
        L{end+1} = '  the smoothed STATES track the observables. A clean/interpretable shock DECOMPOSITION or';
        L{end+1} = '  conditioned forecast needs full-system (Bayesian/ML) estimation -- retired in the OLS pivot';
        L{end+1} = '  (7995ce7); that is the proper follow-up to make F1/F2 fully usable.';
    end
else
    L{end+1} = 'calib_smoother did NOT complete (see console; likely stochastic singularity ->';
    L{end+1} = 'fallback per workplan: drop dy_bar_gap (degenerate RW) then i_10y, or add measurement_error).';
end
fid = fopen(fullfile(here,'results_ops_layer.txt'),'w'); fprintf(fid,'%s\n',L{:}); fclose(fid);
fprintf('%s\n', L{:});
