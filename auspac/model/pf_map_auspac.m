function a = pf_map_auspac(enames, xnames, init, last, Binit, Xall, ishk, shock)
% pf_map_auspac — the by-name map between AUSPAC's backward model and its MCE variant,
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
% equation-variable maps `pf_resid_auspac` needs to divide a residual by its own scale.

global M_
ny = M_.endo_nbr;

[~, e2p] = ismember(enames, M_.endo_names);
[~, x2p] = ismember(xnames, M_.exo_names);
keep = e2p > 0;
% ⭐⭐⭐ ROW 8.1's BLOCKER, NAMED (2026-09-13, register §1.-414). THE TWO MAPS TREAT AN UNMATCHED
% NAME DIFFERENTLY, AND ONLY ONE OF THEM WAS EVER FIXED.
% `keep = e2p > 0` filters the ENDOGENOUS map's zeros — that is §1.-81's repair, and this file's own
% header is about it ("THE MAP IS NOT A BIJECTION IN EITHER DIRECTION, AND ONLY ONE DIRECTION HAD
% BEEN CHECKED"). The EXOGENOUS map is handed back WITH its zeros, and `pf_solve_auspac:127` then does
%     oo.exo_simul(a.mlP+1:a.mlP+Tn, a.x2p) = a.Xall(1:Tn, :);
% so a single unmatched exogenous name makes MATLAB throw `Index in position 2 is invalid` — an
% opaque index error, hundreds of lines from the cause, naming nothing.
% MEASURED: that is exactly how row 8.1 died in battery L55A (`class_table_probe:349` -> ramp ->
% pereq -> `pf_solve_auspac:127`). ⚠ THE CAUSE, TRACED (§1.-414): NOT a map defect in itself. 8.1 adds
% three exogenous to consumption_joint.mod; consumption_joint_hyb.mod is a GENERATED file that only
% hyb_monetary_irf regenerates (build_joint_mce mode 'hybrid'), and in L55A the PF battery had ABORTED
% before hyb_monetary_irf ran (pf_monetary_irf:443, apply_R49's own defect -- see apply_R49a.py). So the
% HY leg compiled the PREVIOUS battery's hybrid file, which lacks 8.1's names, and this map then carried
% three zeros for them. ⇒ **the failure is made SELF-DESCRIBING here rather than diagnosed again next
% time**: the missing names are carried on the struct and asserted with their own list, so a stale
% generated target is named as such instead of surfacing as an index error hundreds of lines away.
% ⛔ IT IS AN ASSERT, NOT A SILENT FILTER. Dropping the exogenous zeros the way `keep` drops the
%    endogenous ones would run the solve with a residual column silently zeroed — a shock that does
%    not reach the model, which is the Check J family and far worse than a stop. A map that cannot
%    carry a driver must SAY so.
x2p_missing = xnames(x2p == 0 & ~ismember(xnames, pf_x_drop()));   % R370 (register §1.-1059): a NAMED legitimate drop (pf_x_drop.m)
assert(isempty(x2p_missing), ['pf_map_auspac: %d exogenous name(s) of the source model have NO counterpart ' ...
    'in the compiled target model, so the by-name exogenous map carries a ZERO and any ' ...
    'oo.exo_simul(:, x2p) write fails with an opaque index error: %s. Either the target was built ' ...
    'from a different vintage of the source, or it legitimately drops these and the caller must ' ...
    'say which — never index with the zero.'], ...
    sum(x2p == 0), strjoin(x2p_missing, ', '));

a = struct();
a.e2p     = e2p(keep);
a.Binit   = Binit(keep, :);
a.dropped = enames(~keep);
a.x2p     = x2p;
a.xkeep   = x2p(:)' > 0;   % R370: the columns the target declares (the rest are pf_x_drop's named drops)
a.x2p_missing = x2p_missing;   % ROW 8.1: always empty once the assert above holds; kept for callers
a.Xall    = Xall;
a.Xbase   = Xall;   % ROW 10.2r: the UNSHOCKED exogenous matrix -- callers shock a.Xall (W3's permanent shock), never this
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
    warning('pf_map_auspac: dynamic_set_auxiliary_series failed (%s) — auxinit unavailable', ME.message);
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
