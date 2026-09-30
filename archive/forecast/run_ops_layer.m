% run_ops_layer.m -- W7 operational layer (F1 Kalman inversion + F2 shock decomposition).
% Builds the unit-scaled data file, runs au_pac.mod with -DOPS=1 -DREGIME=0, and reports the
% smoothed structural shocks + a shock decomposition. PRODUCTION (OPS=0) is untouched.
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "run_ops_layer"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
here = fileparts(mfilename('fullpath'));

% --- BLOCKING units fix: estimation_data.mat is in PERCENT units; the model's 5 fraction-class
%     observables (yhat_au,yhat_us,dln_c,dln_ib,dy_bar_gap) must be /100 to match (the 5 rate/
%     inflation observables pi_au,pi_us,pi_w,i_au,i_10y are percent-class, 1:1). Mirrors check_moments.m.
% CWD CONVENTION (CLAUDE.md "archive/ layout"): LOAD bare -- resolved via the MATLAB path that
% archive/startup.m sets up -- and write where the consumer expects it. This was BROKEN by the
% 2026-07-27 restructure: both lines used fullfile(here,...), which after the move resolved to
% archive/forecast/, where estimation_data.mat does not live (it is at archive/), so the script
% died on load. The .mod reads the scaled file BARE at :4641
% (calib_smoother(datafile='estimation_data_scaled.mat')), i.e. relative to CWD = archive/, so
% the write must go to CWD, not beside this script.
D = load('estimation_data.mat');
fracvars = {'yhat_au','yhat_us','dln_c','dln_ib','dy_bar_gap'};
for k = 1:numel(fracvars), if isfield(D,fracvars{k}), D.(fracvars{k}) = D.(fracvars{k})/100; end; end
save('estimation_data_scaled.mat', '-struct', 'D');
fprintf('[ops] wrote estimation_data_scaled.mat to %s (5 fraction-class observables /100)\n', pwd);

% --- run the OPS==1 branch (REGIME=0 backward VAR, the invertible version) ---
ok = true;
try
    eval('dynare au_pac.mod -DOPS=1 -DREGIME=0 nograph nolog');
catch ME
    ok = false; fprintf('[ops] archive/calib_smoother threw: %s\n', ME.message);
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
        % GROUPS ARE GENERATED, NOT MIRRORED (register §1 item (g), 2026-07-28). The previous
        % hand-maintained `grp` struct had drifted out of sync with the shock_groups(name=ops)
        % block, so the printed GROUP SUM silently dropped shocks and could never be trusted.
        % SOURCE: M_.shock_groups.ops -- the PREPROCESSED groups, not the .mod text.
        % A text parser was tried first and was wrong: it cannot evaluate @#if, so it read both
        % branches of the BEVERIDGE guard on 'Supply/prices' and the second silently overwrote the
        % first, dropping eps_v. The coverage assert below caught it. M_ is the only source that
        % reflects the flags the build actually used.
        G = M_.shock_groups.ops; gf = fieldnames(G);
        grp = struct(); gn = cell(1, numel(gf));
        for g = 1:numel(gf)
            lab = regexprep(G.(gf{g}).label, '[^A-Za-z0-9]', '');
            grp.(lab) = G.(gf{g}).shocks;
            gn{g} = lab;
        end
        T = size(SD,3); tt = max(1,T-19):T;   % last ~5y average

        % Coverage assert: every declared shock must be either grouped or explicitly accounted
        % for. This is what makes GROUP SUM meaningful.
        % The eps_var_* belief-VAR duplicates are excluded from the groups ON PURPOSE (au_pac.mod,
        % header above shock_groups) to avoid double-counting. They are therefore an EXPECTED
        % residual, not an omission -- reporting them as "ungrouped" would train the reader to
        % ignore this line, which is how the nine genuine omissions survived.
        allgrouped = {}; for g = 1:numel(gn), allgrouped = [allgrouped, grp.(gn{g})]; end %#ok<AGROW>
        deliberate = M_.exo_names(~cellfun(@isempty, regexp(M_.exo_names, '^eps_var_', 'once')));
        missing = setdiff(setdiff(M_.exo_names, allgrouped), deliberate);
        if ~isempty(missing)
            L{end+1} = sprintf('  ** UNGROUPED SHOCKS (%d) -- GROUP SUM is INCOMPLETE: %s', ...
                numel(missing), strjoin(missing(:)', ', '));
        else
            L{end+1} = sprintf(['  group coverage: %d/%d declared shocks grouped; %d eps_var_* ' ...
                'excluded by design (no unexplained omissions)'], ...
                numel(allgrouped), numel(M_.exo_names), numel(deliberate));
        end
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
