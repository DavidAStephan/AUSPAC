function [names, D] = scenario_extra_cols(S, s1, s0, rs, names, D)
% scenario_extra_cols -- OPTIONAL extra deviation columns for scenario_run.m (R0) and scenario_run_fwd.m (MCE/HY): programme RW's MARTIN
% comparison (register §1.-1244; the principal 2026-12-06: overlay AUSPAC on the RDP 2019-07 MARTIN responses), which needs series the
% standard output set does not carry (wages, non-resource and resource exports, the real house-price gap).
% INERT WHEN ABSENT: a spec without the field "extra" returns names and D unchanged, so every existing spec writes byte-identical outputs.
% Spec: "extra": [{"name": "<column>", "var": "<endogenous>", "transform": "log" | "level" | "level100"}]
%   log      -> 100*(log a - log b)   (per cent; a level series)
%   level    -> a - b                 (the variable's own units)
%   level100 -> 100*(a - b)           (a FRACTION-class gap reported in per cent)
if ~isfield(S, 'extra') || isempty(S.extra), return, end
X = S.extra; if ~iscell(X), X = num2cell(X); end
for k = 1:numel(X)
    e = X{k};
    assert(isfield(e, 'name') && isfield(e, 'var') && isfield(e, 'transform'), 'scenario_extra_cols C-SPEC: extra(%d) needs name, var, transform', k);
    assert(~any(strcmp(names, e.name)), 'scenario_extra_cols C-SPEC: extra column %s duplicates an existing column', e.name);
    a = s1.(e.var)(rs).data; b = s0.(e.var)(rs).data;
    switch e.transform
        case 'log',      v = 100*(log(a) - log(b));
        case 'level',    v = a - b;
        case 'level100', v = 100*(a - b);
        otherwise, error('scenario_extra_cols C-SPEC: unknown transform %s', e.transform);
    end
    names{end+1} = e.name; D(:, end+1) = v; %#ok<AGROW>
end
end
