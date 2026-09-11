function names = belief_state_arrival(incdir, declfile)
% belief_state_arrival — ROW B1's C-control (register §1.-390): every AU_BS_* state declared in the
% GENERATED belief_state_decl.inc must reach the cherrypicked model.inc WITH ITS OWN EQUATION.
%
% WHY A TAG AND NOT THE NAME. cherrypick() writes only the equations named in its list, and a dropped
% state then reaches consumption_joint.mod as a VAREXO with every gate green (Check F's F3 leak, Check S's
% founding case). A test for the NAME in model.inc cannot see that here: AU_BS_U_GAP is read by
% AU_BS_I_GAP's law, so its name survives in model.inc when its own equation is gone. So the control
% asserts the equation TAG and the LHS definition, and that the name is in endogenous.inc.
% ⚠ The expected set is read from the DECLARATION file, never from the cherrypick list, so dropping a
% name from that list cannot also drop it from what is expected.
% ⚠ Check S (check_cherrypick.py) and Check X-S2 read the block .mod TEXT and cannot see names that
% arrive through @#include, which is why this block carries its own copy.
decl = fileread(declfile);
vb   = regexp(decl, '(?m)^var\s*(.*?);', 'tokens', 'once');
assert(~isempty(vb), 'belief_state_arrival: no var block in %s', declfile);
vb   = regexprep(vb{1}, '//[^\n]*', '');
names = regexp(vb, 'AU_BS_\w+', 'match');
assert(numel(names) == 12, 'belief_state_arrival: expected 12 AU_BS_* declarations in %s, found %d', ...
       declfile, numel(names));
if isempty(incdir), return; end   % ROW B2: names only (consumption.m sets the histories before cherrypick)
minc = fileread(fullfile(incdir, 'model.inc'));
einc = fileread(fullfile(incdir, 'endogenous.inc'));
bad  = {};
for k = 1:numel(names)
    nm  = names{k};
    tag = ~isempty(strfind(minc, ['[name=''' nm '''']));
    lhs = ~isempty(regexp(minc, ['(?m)^\s*' nm '\s*='], 'once'));
    end_ = ~isempty(regexp(einc, ['(?<![A-Za-z0-9_])' nm '(?![A-Za-z0-9_])'], 'once'));
    if ~(tag && lhs && end_)
        bad{end+1} = sprintf('%s (tag %d, LHS %d, endogenous.inc %d)', nm, tag, lhs, end_); %#ok<AGROW>
    end
end
assert(isempty(bad), ['C-B1 ARRIVAL: %d AU_BS_* state(s) did not reach the cherrypicked model.inc with ' ...
       'their own equation -- each would enter consumption_joint.mod as a VAREXO: %s'], numel(bad), strjoin(bad, '; '));
fprintf('C-B1 ARRIVAL: all %d AU_BS_* states reached %s with their own equation (tag + LHS + endogenous.inc)\n', ...
        numel(names), fullfile(incdir, 'model.inc'));
end
