function d = bw_resid_auspac(sim, X, last, T)
% bw_resid_auspac — the relative residual of a BACKWARD simulation path (§1.-93, the
% §1.-81 doctrine extended to the backward Newton). `sim` is the dseries returned by
% simul_backward_model (it carries the initial conditions and the T simulated
% quarters but DROPS the AUX family — reconstructed here through the model's own
% dynamic_set_auxiliary_series, the pf_map_auspac pattern); `X` is the exogenous dseries
% over last+1..last+T; the CURRENT compile (lead 0) is the model evaluated — PF ≡
% backward with no leads (§1.-80 Phase 0), so perfect_foresight_problem IS the
% backward residual. Returns d.absres (what Dynare's wall sees), d.relres (every
% equation divided by the scale of the variables it contains — what correctness
% means), the worst equation/period of each, and the full RR/R/S fields for
% diagnosis.
%
% ⚠⚠⚠ THIS IS A DIAGNOSTIC, NOT A WALL, AND THAT IS A MEASURED RULING (§1.-93).
% It was built to underwrite a DERIVED absolute `dynatol.f` for the backward Newton
% (the §1.-81 doctrine ported from the PF solver) and it REFUTED that design: the
% per-quarter backward Newton stops at the absolute ∞-norm wall for EVERY equation,
% so any wall loose enough for the largest level (8*eps of AU_N ~1e8 → ~1.5e-5 at
% T = 346) leaves ~10% RELATIVE error on the 1e-4-scale PAC auxiliaries. Floor needs
% >= 1.5e-5; auxiliaries need <= 1e-10; no single absolute tolerance serves the
% AUSPAC's 1e8..1e-4 span. The fix is SCALE HYGIENE at the bridge, not a cleverer
% tolerance — see research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/FINDINGS_AB.md and the
% driver research/sessions_archive/NEXT_SESSION_dd_twin_scale_hygiene.md. Do NOT wire this as a gate
% wall while the scale span stands.
%
% ⚠ STATED LIMIT: an equation whose variables are all ~0 on the path (e.g.
% AU_PIW_GAP at scale 5.8e-09 on a no-shock projection) reads relres ~ 1 by
% construction. Floor the scale at a unit-class minimum before reading such a row
% as a defect.
global M_ options_
ny  = M_.endo_nbr; mlP = M_.maximum_lag;
fname = M_.fname;
full = feval([fname '.dynamic_set_auxiliary_series'], sim, M_.params);
rng_ = (last-mlP+1):(last+T);
Y = zeros(ny, mlP+T);
for e = 1:ny
    nm = M_.endo_names{e};
    assert(any(strcmp(full.name, nm)), 'bw_resid_auspac: %s not on the path', nm);
    Y(e,:) = full{nm}(rng_).data';
end
nx = M_.exo_nbr; E = zeros(mlP+T, nx);
for k = 1:nx
    nm = M_.exo_names{k};
    if any(strcmp(X.name, nm)), E(mlP+1:end, k) = X{nm}.data(1:T); end
end
for k = 1:mlP, E(k,:) = E(mlP+1,:); end
y0 = Y(:, mlP); yT = NaN(ny,1); yy = Y(:, mlP+1:mlP+T);
res = perfect_foresight_problem(yy(:), y0, yT, E, M_.params, zeros(ny,1), T, M_, options_);
R = reshape(res, ny, T); Rw = R; Rw(~isfinite(Rw)) = Inf;
[d.absres, lin] = max(abs(Rw(:))); [e1, t1] = ind2sub([ny T], lin);
% equation -> variables, from the sparse Jacobian (pf_map_auspac's construction)
eqvars = cell(ny,1);
rv = double(M_.dynamic_g1_sparse_rowval); cp = double(M_.dynamic_g1_sparse_colptr);
for j = 1:min(3*ny, numel(cp)-1)
    rows = rv(cp(j):cp(j+1)-1); v = mod(j-1, ny) + 1;
    for r = rows(:)', eqvars{r}(end+1) = v; end
end
S = ones(ny, T); A = abs(Y);
for ee = 1:ny
    vs = unique(eqvars{ee}); if isempty(vs), continue; end
    m = max(A(vs,:), [], 1);
    S(ee,:) = max([m(1:end-mlP); m(mlP+1:end)], [], 1);
end
S(S == 0 | ~isfinite(S)) = 1;
RR = abs(Rw) ./ S;
[d.relres, lin2] = max(RR(:)); [e2, t2] = ind2sub([ny T], lin2);
eqn = @(e) bw_eqname(e, ny);
d.eq = eqn(e1); d.per = t1; d.releq = eqn(e2); d.relper = t2;
d.RR = RR; d.R = R; d.S = S; d.eqnames = arrayfun(eqn, 1:ny, 'UniformOutput', false);
end

function nm = bw_eqname(e, ny)
global M_
nm = sprintf('eq#%d', e);
if isfield(M_, 'equations_tags') && ~isempty(M_.equations_tags)
    tg = M_.equations_tags;
    for r = 1:size(tg,1)
        if strcmp(tg{r,2}, 'name') && tg{r,1} == e && e <= ny, nm = tg{r,3}; return, end
    end
end
end
