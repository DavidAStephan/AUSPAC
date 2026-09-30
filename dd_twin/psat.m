function v = psat(satfile, name)
% PSAT  Read a parameter value out of one of production's BELIEF SATELLITES.
%
%   v = psat('aux_housing_inv.mod', 'a_ih_i')
%
% WHY THIS EXISTS, and it is not a convenience (register §1.-176, PORT_SPEC_ih.md §8.2).
% ⛔ `pprod(...)` reads dd_twin/aux/../model_object.json — the COMPILED LIVE model. For a
% BELIEF equation that is the WRONG OBJECT. The live model retires `a_ih_i` to 0 because the
% live housing target routes the rate through the composite `uc_h_gap`; the COMPANION carries
% no `uc_h_gap` and reproduces the same channel through `a_ih_i = -0.004966`. Check N
% adjudicates the divergence DELIBERATE (archive/aux/satellite_fidelity_pin.txt:57-58).
% ⇒ `pprod('a_ih_i')` returns 0 and silently re-creates the defect the ih port exists to fix.
%
% archive/ is READ-ONLY: this only READS the .mod text and never compiles or runs it.
%
% ⚠ THE SCAN IS NOT LINE-ANCHORED, DELIBERATELY. These satellites pack several assignments onto
% one line (`rho_ih_aux = 0.699;   a_ih_y = 0.3010;   a_ih_i = -0.004966;`), and a line-anchored
% pattern silently returns only the FIRST — which lost `sigma_q` in the Python sibling of this
% reader on 2026-08-26.
    here = fileparts(mfilename('fullpath'));
    p    = fullfile(here, '..', 'archive', 'aux', satfile);
    assert(exist(p, 'file') == 2, 'psat: satellite %s not found at %s', satfile, p);
    txt = fileread(p);
    txt = regexprep(txt, '/\*.*?\*/', ' ');          % block comments
    txt = regexprep(txt, '//[^\n]*', ' ');           % line comments
    txt = regexprep(txt, '(?<![A-Za-z0-9_])%[^\n]*', ' ');
    % LAST assignment wins, exactly as the .mod is processed top to bottom.
    m = regexp(txt, ['(?<![A-Za-z0-9_])' name '\s*=\s*([^;=]+);'], 'tokens');
    assert(~isempty(m), 'psat: %s carries no assignment to `%s`', satfile, name);
    v = str2double(strtrim(m{end}{1}));
    assert(isfinite(v), 'psat: %s = %s in %s is not a finite literal', name, m{end}{1}, satfile);
end
