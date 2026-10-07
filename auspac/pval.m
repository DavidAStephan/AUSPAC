function v = pval(nm)
% pval — read a compiled parameter value by name from the LIVE global M_.
% Exists because an anonymous handle (@(nm) M_.params(...)) captures M_ BY VALUE
% at creation, so it keeps returning the pre-re-mint numbers and silently turns
% any invariance check into a vacuous one (§1.-56: a control that does not
% visibly FAIL proves nothing). Measured on the first Design II run, 2026-08-20.
global M_
i = strcmp(M_.param_names, nm);
assert(any(i), 'pval: no compiled parameter named %s', nm);
v = M_.params(i);
end
