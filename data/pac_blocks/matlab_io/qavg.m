function [yq, qv] = qavg(d, v)
%QAVG  Quarterly mean of a higher-frequency series, keyed by yq = year*4+quarter.
%   [yq, qv] = qavg(d, v) with d datetime and v numeric. Byte-identical math to
%   the qavg() local function in estimate_rer_commodity.m (group by year*4+quarter,
%   mean within group), but returns the integer quarter key yq rather than a
%   datetime, for direct use with align_quarters / intersect.
d = d(:); v = v(:);
k = year(d)*4 + quarter(d);
[u, ~, g] = unique(k);
qv = accumarray(g, v, [], @mean);
yq = u;
end
