function v = pnames()
% pnames — the LIVE compiled parameter-name list, read from the global M_.
% The pval.m sibling, and it exists for the SAME reason: a caller that reaches for
% M_ directly either captures it by value or needs a mid-script `global` declaration,
% which MATLAB refuses once the name is in scope. Added 2026-09-02 for PHASE C's
% CONTROL C1-C6, which sweeps every compiled parameter name for Check D substring
% collisions and therefore needs the list as it stands AFTER the re-mint, not before.
global M_
assert(~isempty(M_) && isfield(M_, 'param_names'), 'pnames: no compiled M_ available');
v = cellstr(M_.param_names);
end
