% e1_hy_diag -- why does the HY no-shock perfect-foresight reference stop converging under NL4-E1 (register 1.-648)?
% Reproduces lr_probe.m's HY reference (:295-336) line for line, prints the solver's full diagnostics, then tries
% three alternative routes: (A) the ramp with accept_relres, (B) a Newton seeded from the R0 backward no-shock path,
% (C) pf_solve_pereq seeded from (B)'s or the ramp's best iterate. A route that converges to relres < 1e-10 means the
% model HAS the solution and the harness's warm start is what failed (a basin problem); none converging points at
% the model. Also prints the equations with the largest residual at the ramp's last iterate.
% CWD = <tree>/auspac/model, called BY NAME. Run in a SCRATCH CLONE with E1 applied (and, as control, without).
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'e1_hy_diag: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
outdir = fileparts(mfilename('fullpath'));
tag = getenv('E1DIAG_TAG'); if isempty(tag), tag = 'run'; end
fid = fopen(fullfile(outdir, ['e1_hy_diag_' tag '.txt']), 'w');
frep = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
frep('e1_hy_diag [%s] | %s | CWD=%s | consumption_joint.mod %s\n', tag, char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), pwd, strtrim(sha));
global M_ options_ oo_
T = 200;
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initH, innov0H, exonH, lastH] = auspac_baseline(T);
sR0 = simul_backward_model(initH, T, innov0H);          % the R0 no-shock path (route B's seed)
enames = M_.endo_names; xnamesB = M_.exo_names;
ishkH = find(strcmp(exonH, 'res_AU_I_GAP'));
BinitH = zeros(numel(enames), M_.maximum_lag);
for i = 1:numel(enames), BinitH(i,:) = initH{enames{i}}(lastH-M_.maximum_lag+1:lastH).data; end
XallH = zeros(T, numel(xnamesB));
for j = 1:numel(xnamesB), XallH(:,j) = innov0H{xnamesB{j}}.data; end
bHyb = build_joint_mce(struct('mode', 'hybrid', 'fin', true));
frep('HY model built: mode=%s fin.on=%d\n', bHyb.mode, bHyb.fin.on);
dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
a0h = pf_map_auspac(enames, xnamesB, initH, lastH, BinitH, XallH, ishkH, 0.25);
opt = struct('tolmode', 'relative', 'auxinit', true);
t0 = tic; [oo0h, d0h] = pf_solve_ramp(T, a0h, opt); tt = toc(t0);
okH = ~isfield(d0h, 'rampfail') && d0h.ok && d0h.relres < 1e-10;
frep('\nREFERENCE (lr_probe construction): ok %d relres %.3e rampfail %d : %s  (%.0f s)\n', d0h.ok, d0h.relres, isfield(d0h,'rampfail'), string(okH), tt);
fn = fieldnames(d0h);
for i = 1:numel(fn)
    v = d0h.(fn{i});
    if isnumeric(v) && numel(v) <= 12, frep('  d.%s = %s\n', fn{i}, mat2str(v, 5));
    elseif isstring(v) || ischar(v), frep('  d.%s = %s\n', fn{i}, strjoin(cellstr(string(v)), ' | '));
    elseif islogical(v) && numel(v) <= 12, frep('  d.%s = %s\n', fn{i}, mat2str(v));
    else, frep('  d.%s = <%s %s>\n', fn{i}, class(v), mat2str(size(v))); end
end
% where does the last iterate violate the model most? (Dynare's own dynamic residual at each period)
if ~okH && isfield(oo0h, 'endo_simul')
    try
        Y = oo0h.endo_simul; ny = size(Y,1); ml = M_.maximum_lag;
        worst = zeros(numel(M_.equations_tags) > 0, 1); %#ok<NASGU>
        res = perfect_foresight_problem(Y(:, ml+1:end-M_.maximum_lead), Y(:,1:ml), Y(:,end-M_.maximum_lead+1:end), ...
                                        oo_.exo_simul, M_.params, oo_.steady_state, T, M_, options_);
        R = reshape(res, ny, T);
        [mx, ie] = max(abs(R), [], 2); [~, ord] = sort(mx, 'descend');
        frep('  largest residuals at the ramp''s last iterate (equation #, max|res|, at quarter):\n');
        for q = 1:min(12, numel(ord))
            frep('    eq %4d  %.3e  @Q%d\n', ord(q), mx(ord(q)), ie(ord(q)));
        end
        frep('  equation names: see M_.equations_tags for these indices\n');
        tg = M_.equations_tags;
        for q = 1:min(12, numel(ord))
            nm = tg(cell2mat(tg(:,1)) == ord(q) & strcmp(tg(:,2), 'name'), 3);
            if ~isempty(nm), frep('    eq %4d = %s\n', ord(q), nm{1}); end
        end
    catch ME
        frep('  residual map not available: %s\n', ME.message);
    end
end
% ---- route A: the ramp with accept_relres
try
    oA = opt; oA.accept_relres = 1e-10;
    [ooA, dA] = pf_solve_ramp(T, a0h, oA);
    frep('\nROUTE A (ramp, accept_relres 1e-10): ok %d relres %.3e rampfail %d\n', dA.ok, dA.relres, isfield(dA,'rampfail'));
catch ME, frep('\nROUTE A threw: %s\n', ME.message); ooA = []; dA = struct('relres', Inf); end
% ---- route B: Newton seeded from the R0 backward no-shock path
try
    G = oo0h.endo_simul;
    for i = 1:numel(enames)
        r = find(strcmp(M_.endo_names, enames{i}), 1);
        if ~isempty(r) && ismember(enames{i}, sR0.name)
            v = sR0.(enames{i})((lastH+1):(lastH+T)).data';
            G(r, a0h.mlP+(1:T)) = v;
        end
    end
    oB = opt; oB.guess = G;
    [ooB, dB] = pf_solve_auspac(T, a0h, oB);
    frep('ROUTE B (Newton seeded from the R0 backward path): ok %d relres %.3e\n', dB.ok, dB.relres);
catch ME, frep('ROUTE B threw: %s\n', ME.message); ooB = []; dB = struct('relres', Inf); end
% ---- route C: per-equation solve seeded from the better of A/B
try
    if isfinite(dB.relres) && (~isfinite(dA.relres) || dB.relres <= dA.relres) && ~isempty(ooB), seed = ooB.endo_simul;
    elseif ~isempty(ooA), seed = ooA.endo_simul; else, seed = oo0h.endo_simul; end
    oC = opt; oC.guess = seed; oC.pereq = 0;
    [~, dC] = pf_solve_pereq(T, a0h, oC);
    frep('ROUTE C (pf_solve_pereq seeded): mode %s relres %.3e\n', string(dC.pereq_mode), dC.relres);
catch ME, frep('ROUTE C threw: %s\n', ME.message); end
frep('\ne1_hy_diag: DONE\n'); fclose(fid);
fprintf('e1_hy_diag -> %s\n', fullfile(outdir, ['e1_hy_diag_' tag '.txt']));
