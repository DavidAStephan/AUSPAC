function f = belief_core_source(pprod)
% belief_core_source -- ROW BV2 (programme OB, register 1.-1238; research/model_build/programmes/open_economy_beliefs_2026-12-03/specs/BV_SPEC.md).
% Returns @(nm) the value auspac/aux/make_belief_core.py EMITTED for the reference name nm: the dd-frame estimate in belief_core_est.json (beside
% this file) where one was adopted, else the compiled reference's value pprod(nm). The bc_ok asserts of consumption.m, dwelling.m, business_inv.m,
% employment.m and prices.m and consumption.m's belmap compare the compiled core with THIS, so a generated file that stops being regenerated
% still fails them. Never a default: an estimate file that does not parse, or names a value twice, is an ERROR.
est = containers.Map('KeyType', 'char', 'ValueType', 'double');
p = fullfile(fileparts(mfilename('fullpath')), 'belief_core_est.json');
if isfile(p)
    J = jsondecode(fileread(p));
    assert(isfield(J, 'estimates'), 'belief_core_source: %s carries no estimates list', p);
    E = J.estimates;
    if iscell(E), E = [E{:}]; end
    for k = 1:numel(E)
        assert(~isKey(est, E(k).name), 'belief_core_source: %s is estimated twice in %s', E(k).name, p);
        est(E(k).name) = E(k).value;
    end
end
f = @(nm) local_value(nm, est, pprod);
end

function v = local_value(nm, est, pprod)
if isKey(est, nm)
    v = est(nm);
else
    v = pprod(nm);
end
end
