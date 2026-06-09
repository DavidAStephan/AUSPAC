function [yq, vals, col] = load_abs_series(file, sheet, mustHave, mustNot, need)
%LOAD_ABS_SERIES  Robust header-text column matcher for ABS Excel series — the
%   port of read_series() in estimate_nmk_gap.py / estimate_nmk_employment.py.
%   Immune to the Series-Type / Trend-vs-SA column bug because it selects the
%   column by HEADER TEXT, not a fragile index.
%
%   [yq, vals] = load_abs_series(file, sheet, mustHave)
%   [yq, vals] = load_abs_series(file, sheet, mustHave, mustNot, need)
%
%   Builds, per column, a header string = the non-empty cells in rows 1:11 joined
%   by spaces, then selects the SINGLE column whose header contains every term in
%   mustHave and in need and none in mustNot. Asserts exactly one match. Data are
%   rows whose column 1 is a datetime and whose chosen cell is numeric.
%   Defaults: mustNot = {Percentage, Trend, Contributions, Index Points, Revision};
%             need    = {'$ Millions'}.
if nargin < 4 || isempty(mustNot)
    mustNot = {'Percentage','Trend','Contributions','Index Points','Revision'};
end
if nargin < 5 || isempty(need), need = {'$ Millions'}; end
mustHave = string(mustHave); mustNot = string(mustNot); need = string(need);

C = readcell(file, 'Sheet', sheet);
[nrow, ncol] = size(C);
hdr = strings(1, ncol);
for c = 1:ncol
    parts = strings(0, 1);
    for r = 1:min(11, nrow)
        s = cell2str_safe(C{r, c});
        if strlength(s) > 0, parts(end+1, 1) = s; end %#ok<AGROW>
    end
    hdr(c) = strjoin(parts, ' ');
end

% NB: contains(str, stringArray) returns ANY-match (an OR), so test each term
% individually to require ALL of mustHave/need and exclude ANY of mustNot.
hasAll = @(h, terms) all(arrayfun(@(t) contains(h, t), terms));
hasAny = @(h, terms) any(arrayfun(@(t) contains(h, t), terms));
cand = [];
for c = 1:ncol
    if hasAll(hdr(c), mustHave) && hasAll(hdr(c), need) && ~hasAny(hdr(c), mustNot)
        cand(end+1) = c; %#ok<AGROW>
    end
end
assert(numel(cand) == 1, 'load_abs_series: %s[%s] {%s}: matched %d cols [%s]', ...
    file, sheet, strjoin(mustHave, ','), numel(cand), num2str(cand));
col = cand;

yq = nan(nrow, 1); vals = nan(nrow, 1);
for r = 1:nrow
    x = C{r, 1};
    if isdatetime(x) && ~isnat(x)
        y = C{r, col};
        if isnumeric(y) && isscalar(y) && ~isnan(y)
            yq(r) = year(x)*4 + quarter(x);
            vals(r) = y;
        end
    end
end
keep = ~isnan(yq);
yq = yq(keep); vals = vals(keep);
end
