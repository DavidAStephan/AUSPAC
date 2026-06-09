function [yqc, varargout] = align_quarters(varargin)
%ALIGN_QUARTERS  Inner-join several (yq, value) series on common quarter keys.
%   [yqc, v1c, v2c, ...] = align_quarters(yq1, v1, yq2, v2, ...)
%   returns the sorted intersection of all quarter-key vectors and each value
%   series sampled on it. Replaces the Python `keys = sorted(set(a) & set(b))`
%   inner-joins. Each yq_i must be unique within its series (use qavg first).
assert(mod(nargin, 2) == 0, 'align_quarters: arguments must be (yq, val) pairs');
npair = nargin / 2;
yqs  = varargin(1:2:end);
vals = varargin(2:2:end);
yqc = yqs{1}(:);
for i = 2:npair
    yqc = intersect(yqc, yqs{i}(:));
end
yqc = sort(yqc);
varargout = cell(1, npair);
for i = 1:npair
    [tf, loc] = ismember(yqc, yqs{i}(:));
    assert(all(tf), 'align_quarters: internal key mismatch');
    v = vals{i}(:);
    varargout{i} = v(loc);
end
end
