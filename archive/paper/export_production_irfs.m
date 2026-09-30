% export_production_irfs.m -- full-variable IRF export for the standard shocks,
% production model (REGIME=0, backward VAR), one CSV per shock, for cross-model comparison.
%
% For each standard shock this writes the response path of EVERY reported model variable
% (Dynare oo_.irfs), not just GDP/unemployment. Output goes to archive/irf_production/:
%   irf_<shock>.csv    rows = quarter h=0..H (h=0 = impact); cols = quarter + every variable
%   irf_units.csv      per-variable unit class (shared across all shocks)
%   irf_shocks.csv     the shock catalogue: name, label, size, scaling
%   README.md          provenance + how to read
%
% Scaling is the doctrine-honest convention (= regen_all_artifacts.m / make_rdp_irf_figs.m):
% each shock is scaled to a policy-relevant size (target / sigma_shock). Display units are
% class-aware: interest rates & inflation in QUARTERLY percentage points (x4 to annualise);
% every other variable in per-cent deviation from steady state.
%
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch export_production_irfs
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

H = 100;   % horizon in quarters (captures slow commodity/wealth dynamics: commodity ln_Q ~Q42, wealth_gap ~Q71)

% standard shocks + doctrine-honest target sizes (percent-class 0.25/1.0/10.0; fraction-class 0.01)
shocks = {
    'eps_i',         '100bp monetary tightening',        0.25
    'eps_tp',        '100bp term-premium shock',         0.25
    'eps_q_us',      '1pp foreign-demand shock',         0.01
    'eps_g',         '1pp government-spending shock',     0.01
    'eps_pcom',      '10% commodity-price shock',        10.0
    'eps_pQ_nm',     '1pp cost-push (VA-price) shock',    1.0
    'eps_lambdaN_LR','1% permanent TFP (Harrod-neutral)', 0.01
};

outdir = 'irf_production';
if ~exist(outdir,'dir'); mkdir(outdir); end

% ---- solve the production model once (REGIME=0) ----
dynare au_pac.mod -DREGIME=0 nograph nolog;
assert(isfield(oo_,'irfs') && ~isempty(fieldnames(oo_.irfs)), 'no oo_.irfs produced');

% unit class: interest rates & inflation -> quarterly pp (x1 display); gaps in pp; else % deviation (x100)
RATE_PP = {'i_au','i_us','i_10y','i_lh','ibar','ibar_us','tp','cp_gap','ustp_gap','spread_lh'};
GAP_PP  = {'u_gap','u_star_gap','u_meas_rep','nairu_rep','lfp_gap','h_gap','DSR_gap', ...
           'tau_GST_gap','tau_PAYG_gap','tau_CIT_gap','uc_k','BLR_hat','MAPI_hat','MAPU_hat'};
is_rate = @(nm) startsWith(nm,'pi') || any(strcmp(nm,RATE_PP));      % quarterly-rate pp
is_gap  = @(nm) any(strcmp(nm,GAP_PP));                             % level pp
is_pct  = @(nm) is_rate(nm) || is_gap(nm);                          % displayed x1 (not x100)

fn = fieldnames(oo_.irfs);

% ---- per-shock CSVs ----
catalogue = {};
for s = 1:size(shocks,1)
    sh = shocks{s,1}; lbl = shocks{s,2}; target = shocks{s,3};
    xi = strcmp(M_.exo_names, sh);
    if ~any(xi), fprintf('  [skip] shock %s not in model\n', sh); continue; end
    sc = target / sqrt(M_.Sigma_e(xi,xi));                          % 1-std -> policy size
    suf = ['_' sh]; vi = fn(endsWith(fn, suf));
    vars = sort(cellfun(@(x) x(1:end-numel(suf)), vi, 'UniformOutput', false));

    fid = fopen(fullfile(outdir, sprintf('irf_%s.csv', sh)), 'w');
    fprintf(fid, 'quarter');
    for c = 1:numel(vars), fprintf(fid, ',%s', vars{c}); end
    fprintf(fid, '\n');
    for h = 0:H
        fprintf(fid, '%d', h);
        for c = 1:numel(vars)
            x = oo_.irfs.([vars{c} suf]);
            v = x(min(h+1, numel(x)));                              % hold last value if path shorter than H
            v = v * sc * (1 + 99*~is_pct(vars{c}));                 % scale + class-aware display units
            fprintf(fid, ',%.6g', v);
        end
        fprintf(fid, '\n');
    end
    fclose(fid);
    fprintf('wrote %s/irf_%s.csv  (%d vars x %d quarters)\n', outdir, sh, numel(vars), H+1);
    catalogue(end+1,:) = {sh, lbl, target, sc}; %#ok<SAGROW>
end

% ---- units file (from the last shock's var set = full reported set) ----
fid = fopen(fullfile(outdir,'irf_units.csv'), 'w'); fprintf(fid, 'variable,unit\n');
allvars = sort(unique(cellfun(@(x) x(1:find(x=='_',1,'last')-1), fn, 'UniformOutput', false)));
for c = 1:numel(vars)
    if is_rate(vars{c}), u = 'pp_quarterly_rate (x4 to annualise)';
    elseif is_gap(vars{c}), u = 'pp_level';
    else, u = 'pct_deviation_from_SS'; end
    fprintf(fid, '%s,%s\n', vars{c}, u);
end
fclose(fid);

% ---- shock catalogue ----
fid = fopen(fullfile(outdir,'irf_shocks.csv'), 'w');
fprintf(fid, 'shock,label,target_size,scale_applied\n');
for r = 1:size(catalogue,1)
    fprintf(fid, '%s,%s,%g,%.4f\n', catalogue{r,1}, catalogue{r,2}, catalogue{r,3}, catalogue{r,4});
end
fclose(fid);

fprintf('\nDone. %d shock CSVs + irf_units.csv + irf_shocks.csv in archive/%s/\n', size(catalogue,1), outdir);
