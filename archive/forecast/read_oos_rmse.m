function R = read_oos_rmse(path, expect_nobs)
%READ_OOS_RMSE  Load results_forecast_eval_mh.csv (machine-readable OOS RMSE emitter added to
% forecast_backtest_mh.m, P1 publisher-fix plan Item C.2, 2026-07-26). HARD-FAILS on a missing,
% wrong-mode, or stale (wrong panel size) artefact rather than letting a forecast round calibrate
% itself against a superseded evaluation -- there is deliberately NO fallback constant.
%
%   R = read_oos_rmse(path, expect_nobs)
%
% Inputs:
%   path         path to results_forecast_eval_mh.csv
%   expect_nobs  the CURRENT run's panel length (Tn); must match the artefact's nobs= header field
%
% Output struct R:
%   R.hdr    struct with fields mode (char), nobs, origins, rho_af (double), generated (char)
%   R.rows   struct array, one row per (var,h,split) cell: var,h,split,N,rmse_model_units,dsc,
%            rmse_display,m_rw,m_ar1
%   R.rmse   function handle: R.rmse(varname, h, splitname) -> rmse_model_units (double),
%            errors loudly if the (var,h,split) triple is not present in the file.
    assert(isfile(path), ['%s not found -- run  matlab -sd archive -batch "forecast_backtest_mh"  first ' ...
           '(the fan calibration is derived from it; there is no fallback constant).'], path);

    fid = fopen(path, 'r');
    hdr_line = fgetl(fid);
    col_line = fgetl(fid); %#ok<NASGU> -- header row, columns are fixed below; read to advance the pointer
    raw = textscan(fid, '%s%d%s%d%f%f%f%f%f', 'Delimiter', ',');
    fclose(fid);

    assert(ischar(hdr_line) && ~isempty(hdr_line) && hdr_line(1) == '#', ...
        'read_oos_rmse:bad_header', '%s does not start with a "#" provenance header -- not a read_oos_rmse artefact.', path);
    hdr = struct();
    kvs = regexp(hdr_line(2:end), '([a-zA-Z_]+)=([^,]*)', 'tokens');
    for i = 1:numel(kvs)
        key = kvs{i}{1}; val = kvs{i}{2};
        switch key
            case {'nobs','origins'}
                hdr.(key) = str2double(val);
            case 'rho_af'
                hdr.(key) = str2double(val);
            otherwise
                hdr.(key) = val;
        end
    end
    assert(isfield(hdr,'mode') && isfield(hdr,'nobs'), 'read_oos_rmse:bad_header', ...
        '%s header is missing mode= or nobs= -- cannot validate provenance.', path);
    assert(strcmp(hdr.mode,'production'), 'read_oos_rmse:wrong_mode', ...
        'OOS artefact %s is mode=%s, not the 11-observable production mode -- regenerate with forecast_backtest_mh.m.', path, hdr.mode);
    assert(hdr.nobs == expect_nobs, 'read_oos_rmse:stale_panel', ...
        'OOS artefact %s was built on a %d-obs panel; this round uses %d obs -- regenerate it (run forecast_backtest_mh.m against the current estimation_data.mat).', ...
        path, hdr.nobs, expect_nobs);

    % D fix 2026-07-27: the artefact's add-factor convention MUST equal the caller's, or a fan
    % calibrated on this yardstick mixes two conventions (the failure mode that blocked the round).
    assert(isfield(hdr,'rho_af') && ~isnan(hdr.rho_af), 'read_oos_rmse:no_rho_af', ...
        '%s header has no parsable rho_af= field -- regenerate with forecast_backtest_mh.m.', path);
    assert(abs(hdr.rho_af - forecast_cfg().rho_af) < 1e-9, 'read_oos_rmse:rho_af_mismatch', ...
        ['OOS artefact %s was built at rho_af=%.4f but forecast_cfg() says %.4f. The fan calibration ' ...
         'would mix two add-factor conventions -- regenerate it (forecast_backtest_mh.m).'], ...
        path, hdr.rho_af, forecast_cfg().rho_af);

    n = numel(raw{1});
    rows = struct('var', raw{1}, 'h', num2cell(double(raw{2})), 'split', raw{3}, 'N', num2cell(double(raw{4})), ...
                   'rmse_model_units', num2cell(raw{5}), 'dsc', num2cell(raw{6}), 'rmse_display', num2cell(raw{7}), ...
                   'm_rw', num2cell(raw{8}), 'm_ar1', num2cell(raw{9}));
    assert(n > 0, 'read_oos_rmse:empty', '%s has a header but zero data rows.', path);

    R.hdr = hdr;
    R.rows = rows;
    R.rmse = @(v,h,s) lookup_rmse(rows, v, h, s, path);
end

function val = lookup_rmse(rows, v, h, s, path)
    idx = find(strcmp({rows.var}, v) & [rows.h] == h & strcmp({rows.split}, s), 1);
    assert(~isempty(idx), 'read_oos_rmse:not_found', ...
        'no row for var=%s h=%d split=%s in %s.', v, h, s, path);
    val = rows(idx).rmse_model_units;
end
