function r = anchor_test(fid, name, native, t0, anchor, nobs, sample, note)
% anchor_test -- ROW DB2.2 (register §1.-76x): THE NATIVE-VERSUS-ANCHOR TEST, printed per block (memory: test an estimate against the anchor it
% replaces, not only against zero). Given a block's NATIVE estimate, its t-statistic against ZERO (as the estimator returns it) and the
% ported or calibrated value the model actually carries, it prints the native value, the standard error (|native / t0|), the t-statistic
% AGAINST THE ANCHOR ((native - anchor) / s.e.), the sample, and the reading:
%   'not distinguishable from the anchor' (|t| < 1.96), 'differs from the anchor' (|t| >= 1.96), or 'no s.e.' when the estimator gave no t.
% The line carries NO '=' so Check V (check_provenance.py) cannot read it as a value line; it is a comparator, never an adopted value.
%   r = anchor_test(fid, 'au_ecm_pac_n', nat_ec_n, nat_t_n, pval('au_ecm_pac_n'), numel(rangePAC), '1995Q2..2026Q2', 'NLS, annealing')
if nargin < 8, note = ''; end
se = abs(native / t0); if ~isfinite(t0) || t0 == 0, se = NaN; end
ta = (native - anchor) / se;
if ~isfinite(ta), verdict = 'no s.e. from the estimator';
elseif abs(ta) < 1.96, verdict = 'not distinguishable from the anchor';
else, verdict = 'DIFFERS from the anchor at 5 %'; end
fprintf(fid, '  ANCHOR TEST %-22s native %+.6f  s.e. %.6f  anchor %+.6f  t vs anchor %+6.2f  T %d (%s%s) -> %s\n', ...
        name, native, se, anchor, ta, nobs, sample, ternary_(isempty(note), '', ['; ' note]), verdict);
r = struct('name', name, 'native', native, 'se', se, 'anchor', anchor, 't_anchor', ta, 'nobs', nobs, 'verdict', verdict);
end
function v = ternary_(c, a, b), if c, v = a; else, v = b; end, end
