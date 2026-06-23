% gen_monetary_irf_csv.m -- IRF of a 1-qtr 100bp monetary-policy shock (eps_i), all reported model
% variables, one CSV per expectation regime (VAR / HYBRID / MCE), for cross-model comparison.
%
% Shock: a single-quarter eps_i innovation sized so the policy rate i_au rises +0.25 on impact
%        = +100bp annualized (the codebase's "100bp" convention; interest rates are quarterly %).
% Layout: rows = horizon h=0..H (h=0 is the impact quarter); columns = quarter + every reported
%        variable (Dynare oo_.irfs), common to all three regimes.
% Units (codebase classify_scale convention): interest rates & inflation in QUARTERLY percentage
%        points (multiply by 4 to annualize); all other variables in % deviation from steady state.
%        The per-variable unit class is written to irf_monetary_units.csv.
% Run:   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch gen_monetary_irf_csv
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

H    = 40;                                  % horizon (quarters after impact)
regs = {0,'VAR'; 2,'HYBRID'; 1,'MCE'};
store = struct('label',{},'vars',{},'M',{});

for r = 1:size(regs,1)
    R = regs{r,1}; lab = regs{r,2};
    eval(['dynare au_pac.mod -DREGIME=' num2str(R) ' nograph nolog']);
    assert(isfield(oo_,'irfs') && ~isempty(fieldnames(oo_.irfs)), 'no oo_.irfs for %s', lab);
    sc = 0.25 / sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'), strcmp(M_.exo_names,'eps_i')));  % 1-std -> 100bp
    fn = fieldnames(oo_.irfs);
    suf = '_eps_i'; vi = fn(endsWith(fn, suf));
    M = struct();
    for k = 1:numel(vi)
        v = vi{k}(1:end-numel(suf));
        s = oo_.irfs.(vi{k})(:).' * sc;     % response to a 0.25 eps_i (=100bp) innovation
        if numel(s) < H+1, s(end+1:H+1) = s(end); end
        M.(v) = s(1:H+1);                    % index 1 = impact (h=0)
    end
    store(r).label = lab; store(r).vars = fieldnames(M); store(r).M = M;
end

% common reported variables across all three regimes
common = store(1).vars;
for r = 2:numel(store), common = intersect(common, store(r).vars, 'stable'); end
common = sort(common);

% unit class: interest rates & inflation -> quarterly pp (x1); everything else -> % deviation (x100)
RATE_PP = {'i_au','i_us','i_10y','i_lh','ibar','ibar_us','tp','cp_gap','ustp_gap','spread_lh', ...
           'u_gap','u_star_gap','u_meas_rep','nairu_rep','lfp_gap','h_gap','DSR_gap', ...
           'tau_GST_gap','tau_PAYG_gap','tau_CIT_gap','uc_k','BLR_hat','MAPI_hat','MAPU_hat'};
is_pct = @(nm) startsWith(nm,'pi') || any(strcmp(nm, RATE_PP));

for r = 1:numel(store)
    M = store(r).M;
    fn = sprintf('irf_monetary_%s.csv', store(r).label);
    fid = fopen(fn,'w');
    fprintf(fid,'quarter');
    for c = 1:numel(common), fprintf(fid,',%s', common{c}); end
    fprintf(fid,'\n');
    for h = 0:H
        fprintf(fid,'%d', h);
        for c = 1:numel(common)
            val = M.(common{c})(h+1) * (1 + 99*~is_pct(common{c}));   % x1 if pct else x100
            fprintf(fid,',%.6g', val);
        end
        fprintf(fid,'\n');
    end
    fclose(fid);
    fprintf('wrote %s  (%d vars x %d quarters, regime %s)\n', fn, numel(common), H+1, store(r).label);
end

fid = fopen('irf_monetary_units.csv','w'); fprintf(fid,'variable,unit\n');
for c = 1:numel(common)
    u = 'pct_deviation_from_SS'; if is_pct(common{c}), if startsWith(common{c},'pi') || any(strcmp(common{c},{'i_au','i_us','i_10y','i_lh','ibar','ibar_us','tp','cp_gap','ustp_gap','spread_lh'})), u='pp_quarterly_rate(x4_to_annualize)'; else u='pp_level'; end; end
    fprintf(fid,'%s,%s\n', common{c}, u);
end
fclose(fid);
fprintf('wrote irf_monetary_units.csv\nShock = 1-qtr eps_i sized to i_au +0.25 impact = 100bp annualized policy rate.\n');
