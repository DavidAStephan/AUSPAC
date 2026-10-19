function v = h2a_pick(col, k, kq)
% h2a_pick -- ROW SP.H2a (register §1.-917): the value of a data column at quarter key kq (year*4 + quarter - 1), NaN if absent or empty.
i = find(k == kq, 1);
if isempty(i), v = NaN; return, end
v = col(i); if ~isnumeric(v), v = str2double(v); end
if isempty(v) || ~isfinite(v), v = NaN; end
end
