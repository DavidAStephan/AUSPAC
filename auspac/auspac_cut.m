function T = auspac_cut(T, src)
% auspac_cut -- E1 of the forecast evaluation (register §1.-715): drop every row of a raw-data table dated after AUSPAC_DATA_END.
%   T = auspac_cut(T, src)   src names the file for the error message. No-op (T returned untouched) when AUSPAC_DATA_END is unset.
% The date is found by column name, in the formats the pilot's raw files use (read 2026-10-01):
%   'date'         datetime, or text 'yyyy-MM-dd' / 'YYYYQn'      (manual panel, model_data, deflators, labour, sector VA, ...)
%   'q'            text 'YYYYQn'                                   (wdr_observable_q.csv)
%   'TIME_PERIOD'  text 'YYYY-Qn'                                  (ABS data-API files: BOP goods, labour account)
%   'year' + 'quarter' numeric                                     (dwelling_data_quarterly.csv)
% A table with none of these is an ERROR: an unrecognised file must fail loudly rather than pass through untruncated.
[k0, lab] = auspac_data_end();
if ~isfinite(k0), return, end
v = T.Properties.VariableNames;
if ismember('year', v) && ismember('quarter', v)
    k = T.year*4 + T.quarter - 1;
elseif ismember('TIME_PERIOD', v)
    s = string(T.TIME_PERIOD); k = str2double(extractBefore(s, 5))*4 + str2double(extractAfter(s, '-Q')) - 1;
elseif ismember('date', v) || ismember('q', v)
    if ismember('date', v), d = T.date; else, d = T.q; end
    if isdatetime(d)
        k = year(d)*4 + floor((month(d)-1)/3); undated = isnat(d);
    else
        s = string(d); k = nan(size(s)); undated = ismissing(s) | strlength(strtrim(s)) == 0;
        iq = ~undated & ~cellfun(@isempty, regexp(cellstr(s), '^\d{4}Q[1-4]$', 'once'));
        k(iq) = str2double(extractBefore(s(iq), 5))*4 + str2double(extractAfter(s(iq), 'Q')) - 1;
        id = ~undated & ~iq;
        dd = datetime(s(id), 'InputFormat', 'yyyy-MM-dd'); k(id) = year(dd)*4 + floor((month(dd)-1)/3);
    end
else
    error('auspac_cut: %s has no recognised date column (date / q / TIME_PERIOD / year+quarter) -- cannot apply AUSPAC_DATA_END=%s', src, lab);
end
if ~exist('undated', 'var'), undated = false(size(k)); end
assert(all(isfinite(k(~undated))), 'auspac_cut: %s has a dated row whose date does not parse -- refusing to guess', src);
keep = undated | k <= k0;   % an undated row carries no observation date and is kept
fprintf('auspac_cut: %-46s AUSPAC_DATA_END=%s keeps %d of %d rows\n', src, lab, sum(keep), numel(keep));
T = T(keep, :);
end
