function [yq, vals] = load_rba_wide_csv(file, headerRow, colNeedle)
%LOAD_RBA_WIDE_CSV  Read one column (by header substring) from a wide RBA CSV and
%   average to quarters. Header is on row `headerRow`; the column whose header
%   contains colNeedle is taken; rows below are (date, value), daily/monthly ->
%   quarterly mean.
%
%   ** WARNING (per the port plan) ** the only live consumer is #15's L2 TWI read,
%   which RELIES on a date-parse FAILURE producing an empty series (the DD-Mmm-YYYY
%   vs expected format mismatch -> n=0 fallback branch). When porting that caller,
%   reproduce the failing branch; do NOT "fix" the parse for it.
C = readcell(file);
hdr = C(headerRow, :);
ci = [];
for c = 1:numel(hdr)
    if contains(cell2str_safe(hdr{c}), colNeedle), ci = c; break; end
end
assert(~isempty(ci), 'load_rba_wide_csv: no column matching "%s" in %s', colNeedle, file);

nrow = size(C, 1);
d = NaT(nrow, 1); v = nan(nrow, 1);
for r = headerRow+1 : nrow
    x = C{r, 1}; y = C{r, ci};
    if isdatetime(x), dt = x;
    elseif ischar(x) || isstring(x), try, dt = datetime(string(x)); catch, dt = NaT; end %#ok<NOCOM>
    else, dt = NaT; end
    if ~isnat(dt) && isnumeric(y) && isscalar(y) && ~isnan(y)
        d(r) = dt; v(r) = y;
    end
end
m = ~isnat(d);
if ~any(m), yq = []; vals = []; return; end
[yq, vals] = qavg(d(m), v(m));
end
