function [yq, vals, seriesType] = load_abs_xlsx_col(file, sheet, colIndex, assertNeedle, requireType)
%LOAD_ABS_XLSX_COL  Read a FIXED 1-based column from an ABS .xlsx series sheet,
%   optionally asserting a header substring AND/OR the ABS Series Type at that column.
%   Mirrors the Python fixed-index xlsx readers (abs_5206_ipd.xlsx, abs_5206_taxes.xlsx,
%   abs_5204_gfcf_by_industry.xlsx) that hard-code a column and assert a header.
%   colIndex is 1-BASED MATLAB (= Python index + 1). Data rows are those whose
%   column 1 is a datetime and whose chosen cell is numeric.
%
%   [yq, vals] = load_abs_xlsx_col(file, sheet, colIndex)
%   [yq, vals] = load_abs_xlsx_col(file, sheet, colIndex, assertNeedle)
%   [yq, vals, seriesType] = load_abs_xlsx_col(file, sheet, colIndex, assertNeedle, requireType)
%
%   DATA-AUDIT 2026-06-22 hardening (Series-Type guard, mirrors load_abs_csv_col's SA-assert):
%   pass requireType (e.g. 'Seasonally Adjusted' / 'Original' / 'Trend') to ASSERT the column's
%   ABS Series Type — the single uncaught type-safety hole (this xlsx path bypasses the csv guard,
%   the surface where the TX-F1 Trend-vs-SA bug lived). seriesType is also returned so callers can
%   inspect/branch. Backward-compatible: existing 3/4-arg callers are unchanged.
if nargin < 2 || isempty(sheet)
    C = readcell(file);
else
    C = readcell(file, 'Sheet', sheet);
end
nrow = size(C, 1);
if nargin >= 4 && ~isempty(assertNeedle)
    hdr = "";
    for r = 1:min(11, nrow), hdr = hdr + " " + cell2str_safe(C{r, colIndex}); end
    assert(contains(hdr, assertNeedle), ...
        'load_abs_xlsx_col: col %d header "%s" lacks "%s"', colIndex, strtrim(hdr), assertNeedle);
end
% locate the ABS Series-Type row (col-1 label == 'Series Type'; standard ABS Data1 row 3)
seriesType = '';
for r = 1:min(11, nrow)
    if strcmpi(strtrim(cell2str_safe(C{r, 1})), 'Series Type')
        seriesType = strtrim(cell2str_safe(C{r, colIndex})); break
    end
end
if nargin >= 5 && ~isempty(requireType)
    assert(contains(seriesType, requireType), ...
        'load_abs_xlsx_col: col %d Series Type = "%s", required "%s" (%s)', ...
        colIndex, seriesType, requireType, file);
end
yq = nan(nrow, 1); vals = nan(nrow, 1);
for r = 1:nrow
    x = C{r, 1};
    if isdatetime(x) && ~isnat(x)
        y = C{r, colIndex};
        if isnumeric(y) && isscalar(y) && ~isnan(y)
            yq(r) = year(x)*4 + quarter(x);
            vals(r) = y;
        end
    end
end
keep = ~isnan(yq);
yq = yq(keep); vals = vals(keep);
end
