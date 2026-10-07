function [k0, lab] = auspac_data_end()
% auspac_data_end -- E1 of the forecast evaluation (research/forecasting/forecast_evaluation_2026-10-01/, register §1.-715): the ONE data cut-off.
%   [k0, lab] = auspac_data_end()   k0 = the 0-based quarter key year*4 + (q-1) of AUSPAC_DATA_END=<YYYYQn> (build_dbase.m's qkey
%   convention), lab = 'YYYYQn'; k0 = Inf and lab = '' when the variable is unset, so every caller is a no-op in production.
% Every raw read in the pilot path truncates through auspac_cut.m (tables) or get_series.m (which reads the variable itself, because
% data/ must not depend on auspac/). A malformed value is an error, never a silent full-sample run.
lab = strtrim(getenv('AUSPAC_DATA_END'));
if isempty(lab), k0 = Inf; return, end
tk = regexp(lab, '^(\d{4})Q([1-4])$', 'tokens', 'once');
assert(~isempty(tk), 'auspac_data_end: AUSPAC_DATA_END must be YYYYQn, got ''%s''', lab);
k0 = str2double(tk{1})*4 + str2double(tk{2}) - 1;
end
