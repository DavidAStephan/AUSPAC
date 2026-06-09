function s = cell2str_safe(x)
%CELL2STR_SAFE  Convert a readcell cell value to a string, "" for empty/missing.
%   Handles the mixed cell contents readcell returns (char, string, numeric, NaN,
%   datetime, NaT, missing, []). Used to build ABS header blocks without tripping
%   on blank header cells (the Python `if cell is not None` guard).
if isempty(x)
    s = ""; return;
end
if isa(x, 'missing')
    s = ""; return;
end
if isnumeric(x)
    if all(isnan(x(:))), s = ""; else, s = string(x); end
    return;
end
if isdatetime(x)
    if all(isnat(x(:))), s = ""; else, s = string(x); end
    return;
end
s = string(x);
if ismissing(s), s = ""; end
end
