function a = pf_map_twin(enames, xnames, init, last, Binit, Xall, ishk, shock)
% pf_map_twin — the by-name map between the twin's backward model and its MCE variant,
% plus everything a PF solve needs that is not the guess. Register §1.-81.
% Call with the MCE model COMPILED and current in the globals.
%
% ⚠⚠⚠ THE MAP IS NOT A BIJECTION IN EITHER DIRECTION, AND ONLY ONE DIRECTION HAD BEEN
% CHECKED. §1.-80 recorded that the transform DELETES 41 backward endogenous (each a
% Dynare auxiliary whose only reader was a retired growth-neutrality term) and built its
% map around that. Measured at §1.-81, the other direction is worse: the MCE model
% declares **49 endogenous with no counterpart name in the backward model, of which only
% 10 are the PE states** — Dynare numbers its auxiliaries by equation index and the
% transform adds ten equations, so `AUX_DIFF_106` in one model and `AUX_DIFF_102` in the
% other can be the same object under different names. **39 variables were therefore
% entering every Phase-2 solve with no initial condition at all.** That is the third
% instance of §1.-80's own harness defect #3 ("an ismember map assuming the MCE model was
% a superset").
%
% The fix does not attempt to match auxiliaries by name. It reconstructs them from the
% MCE model's OWN generated definitions — `+<fname>/dynamic_set_auxiliary_series.m`,
% which Dynare writes precisely so that a database of the original variables can be
% completed — so the initial condition of every auxiliary is the one that model's own
% equations imply, whatever it is called.
%
% Returned in `a`: e2p/x2p (the by-name map, §1.-80's, kept so the staged attribution in
% pf_phase2_probe can run without it), auxIdx/auxVal (the reconstructed auxiliary initial
% conditions), ipe, mlP/mldP, Binit, Xall, the shock, and the equation-name and
% equation-variable maps `pf_resid_twin` needs to divide a residual by its own scale.

global M_
ny = M_.endo_nbr;

[~, e2p] = ismember(enames, M_.endo_names);
[~, x2p] = ismember(xnames, M_.exo_names);
keep = e2p > 0;

a = struct();
a.e2p     = e2p(keep);
a.Binit   = Binit(keep, :);
a.dropped = enames(~keep);
a.x2p     = x2p;
a.Xall    = Xall;
a.ishk    = ishk;
a.shock   = shock;
a.ipe     = find(startsWith(M_.endo_names, 'PE_MCE_'));
a.mlP     = M_.maximum_lag;
a.mldP    = M_.maximum_lead;
a.ny      = ny;
onlyMCE   = setdiff(M_.endo_names, enames);
a.mceOnly = onlyMCE;
a.mceOnlyNonPE = onlyMCE(~startsWith(onlyMCE, 'PE_MCE_'));

% ---- equation names, from the model's own tags ----------------------------------
a.eqname = cell(ny, 1);
for e = 1:ny, a.eqname{e} = sprintf('eq#%d', e); end
if isfield(M_, 'equations_tags') && ~isempty(M_.equations_tags)
    tg = M_.equations_tags;
    for r = 1:size(tg, 1)
        if strcmp(tg{r,2}, 'name') && tg{r,1} >= 1 && tg{r,1} <= ny
            a.eqname{tg{r,1}} = tg{r,3};
        end
    end
end

% ---- which endogenous appear in which equation, from the sparse Jacobian ---------
a.eqvars = cell(ny, 1);
rv = double(M_.dynamic_g1_sparse_rowval);
cp = double(M_.dynamic_g1_sparse_colptr);
for j = 1:min(3*ny, numel(cp)-1)
    rows = rv(cp(j):cp(j+1)-1);
    v = mod(j-1, ny) + 1;
    for r = rows(:)'
        a.eqvars{r}(end+1) = v;
    end
end
for e = 1:ny, a.eqvars{e} = unique(a.eqvars{e}); end

% ⚠ ONLY THE CHERRYPICKED EQUATIONS CARRY A name TAG — `aggregate()` cannot parse comments in
% simulation/identities/*.inc, so the hand-written identities arrive untagged. An
% untagged equation reported as "eq#104" is not a locatable finding, so name it by the
% endogenous variables it actually contains, read from the same sparse structure.
for e = 1:ny
    if ~startsWith(a.eqname{e}, 'eq#'), continue; end
    vs = a.eqvars{e};
    vs = vs(~startsWith(M_.endo_names(vs), 'AUX_'));
    if isempty(vs), continue; end
    nn = M_.endo_names(vs(1:min(3, numel(vs))));
    a.eqname{e} = sprintf('eq#%d{%s}', e, strjoin(nn', ','));
end

% ---- auxiliary initial conditions, from the MCE model's OWN definitions -----------
a.auxIdx = zeros(0,1);
a.auxVal = zeros(0, size(Binit,2));
a.auxShared = 0; a.auxSharedChanged = 0; a.auxNew = 0;
try
    ds = feval([M_.fname '.dynamic_set_auxiliary_series'], init, M_.params);
catch ME
    warning('pf_map_twin: dynamic_set_auxiliary_series failed (%s) — auxinit unavailable', ME.message);
    return
end
dsn = ds.name;
for i = 1:ny
    nm = M_.endo_names{i};
    % only the Dynare-generated auxiliaries: those are what this generated file defines,
    % and they are the only names whose meaning can move when equations are added.
    if ~startsWith(nm, 'AUX_') || ~ismember(nm, dsn), continue; end
    v = ds{nm}(last-a.mlP+1:last).data;
    if any(~isfinite(v)), continue; end
    a.auxIdx(end+1,1) = i;                       %#ok<AGROW>
    a.auxVal(end+1,:) = v(:)';                   %#ok<AGROW>
    ib = find(strcmp(enames, nm), 1);
    if isempty(ib)
        a.auxNew = a.auxNew + 1;
    else
        a.auxShared = a.auxShared + 1;
        % ⚠ A SHARED NAME IS NOT A SHARED DEFINITION. Dynare's auxiliary numbering moves
        % when equations are added, so a name present in both models can denote different
        % objects. Counted rather than assumed away.
        if max(abs(v(:)' - Binit(ib, :))) > 1e-8 * max(1, max(abs(Binit(ib,:))))
            a.auxSharedChanged = a.auxSharedChanged + 1;
        end
    end
end
end
