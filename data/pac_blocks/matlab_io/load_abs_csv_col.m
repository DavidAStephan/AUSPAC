function [yq, vals, seriesType] = load_abs_csv_col(file, colIndex, requireSA)
%LOAD_ABS_CSV_COL  Read ONE column from a raw ABS time-series CSV, with the
%   Series-Type (Seasonally Adjusted) guard that prevents the documented
%   Trend-vs-SA column bug.
%
%   [yq, vals] = load_abs_csv_col(file, colIndex)            % asserts SA
%   [yq, vals] = load_abs_csv_col(file, colIndex, false)     % no SA assert
%   [yq, vals, seriesType] = load_abs_csv_col(...)
%
%   colIndex is 1-BASED MATLAB (= Python 0-based index + 1). Rows are returned
%   from the first data row (column 1 matches D/MM/YYYY) to the end, with vals
%   carrying NaN where a cell is blank/non-numeric, so two columns read from the
%   same file stay ROW-ALIGNED and the caller masks jointly (mirrors the Python
%   col()/mask pattern in estimate_inventories_ecm.py).
%
%   IMPLEMENTATION NOTE: parses the raw text (readlines + comma split), NOT
%   readcell — readcell auto-converts the ambiguous 'D/MM/YYYY' ABS dates with
%   MONTH-FIRST (US) semantics, which mislabels every quarter ('1/09/1959' ->
%   Jan 9 -> Q1) and silently breaks any cross-file quarter join. ABS data rows
%   are unquoted plain CSV, so the naive comma split is exact where it matters.
if nargin < 3, requireSA = true; end
% --- model-data redirect: source from the consolidated CSV (single source of truth) if this series ---
%     is in the manifest, keeping the (yq, vals, seriesType) return contract byte-for-byte. ---
[md_name, md_found] = model_data_lookup(file, 'abscol', num2str(colIndex));
if md_found
    if isempty(which('get_series')), addpath(fullfile(fileparts(mfilename('fullpath')),'..','..')); end
    [d, vals] = get_series(md_name);
    yq = year(d)*4 + quarter(d);
    seriesType = 'Seasonally Adjusted (model_data)';   % manifest-verified series type
    return;
end
lines = readlines(file);
nline = numel(lines);

% locate the Series-Type row (first field == 'Series Type'; fallback to line 3)
st = 3;
for i = 1:min(15, nline)
    f1 = first_field(lines(i));
    if strcmpi(strtrim(erase(f1, '"')), 'Series Type'), st = i; break; end
end
stf = split(lines(st), ',');
assert(numel(stf) >= colIndex, 'load_abs_csv_col: col %d beyond Series-Type row width (%s)', colIndex, file);
seriesType = char(strtrim(erase(stf(colIndex), '"')));
if requireSA
    assert(contains(seriesType, 'Seasonally Adjusted'), ...
        'load_abs_csv_col: col %d Series-Type = "%s" is not Seasonally Adjusted (%s)', ...
        colIndex, seriesType, file);
end

% data rows: first field is a D/MM/YYYY date — parsed DAY-FIRST, as the Python
% csv.reader ports do (year = parts[2], month = parts[1])
yq = nan(nline, 1); vals = nan(nline, 1);
for i = 1:nline
    tok = regexp(first_field(lines(i)), '^(\d{1,2})/(\d{1,2})/(\d{4})$', 'tokens', 'once');
    if isempty(tok), continue; end
    mo = str2double(tok{2}); yy = str2double(tok{3});
    yq(i) = yy*4 + floor((mo-1)/3) + 1;
    f = split(lines(i), ',');
    if numel(f) >= colIndex
        vals(i) = str2double(f(colIndex));   % blank/non-numeric -> NaN
    end
end
keep = ~isnan(yq);
yq = yq(keep); vals = vals(keep);
end

function s = first_field(line)
s = char(extractBefore(line + ",", ','));
end
