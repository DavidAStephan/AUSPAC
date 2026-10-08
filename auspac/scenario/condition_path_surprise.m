function [oos, info] = condition_path_surprise(F, legs, opts)
% condition_path_surprise -- ROW DB8.1 (register §1.-766): a conditioned path in a FORWARD regime (MCE / HY) imposed as a SEQUENCE OF
% SURPRISES, the class papers' second convention (ECB-(RE)BASE draws it beside the announced path). condition_path_fwd.m imposes the
% whole path as ANNOUNCED at launch (agents see every quarter's residual at t = 1). Here, for a path over quarters 1..K, K perfect-
% foresight problems are solved: the k-th is launched at quarter k from the REALISED state of the (k-1)-th (its lagged endogenous
% columns, the MCE model's own auxiliaries, the shifted no-shock innovations and reference paths), with ONLY quarter k's leg value known
% and the rest of the path at its no-shock value; the realised first quarter of each problem is kept and the K first quarters are
% concatenated; after the last surprise the path continues as the K-th problem's solution.
%
% THE LEG VALUE IS A LEVEL TARGET AGAINST THE ORIGINAL NO-SHOCK PATH, as in the announced run: in problem k the conditioned variable is
% driven to F.oo0(quarter k) + path(k). The surprise and announced paths therefore carry the SAME conditioned levels and differ only in
% what agents knew when -- the difference between them is the forward-guidance effect (wall C-SEQ prints it). For K = 1 the two problems
% are identical by construction (wall C-EQ-S, the control: equality to 1e-9).
%
% INPUTS  F as condition_path_fwd (T, a, mlP, enames, xnames, solve, oo0); legs with mode 'delta' and window [1 K] (every leg the same
%         window; one or more legs); opts.beliefs REQUIRED ('partnered'|'naive'), opts.tol (1e-10).
% OUTPUT  oos.endo_simul (the realised surprise path, the shape of F.oo0.endo_simul: initial columns, quarters 1..T, terminal columns);
%         info: K, per-step solves / passes / worst relres / leg hits, the total solve count.
% COST    per quarter k: one no-shock-from-state solve + condition_path_fwd's own (1 Jacobian column per leg + <= 8 Newton passes).
assert(isfield(opts, 'beliefs'), 'condition_path_surprise: opts.beliefs is required');
assert(all(strcmp({legs.mode}, 'delta')), 'condition_path_surprise: a forward regime accepts only mode ''delta'' (R9-P)');
w1 = arrayfun(@(g) g.window(1), legs); w2 = arrayfun(@(g) g.window(2), legs);
assert(all(w1 == 1) && all(w2 == w2(1)), 'condition_path_surprise: every leg must carry the window [1 K] with the same K');
K = w2(1); mlP = F.mlP;
real = F.oo0.endo_simul;                                   % ny x (mlP + T + mldP): overwritten quarter by quarter
iv = arrayfun(@(g) find(strcmp(F.enames, g.var), 1), legs);
assert(all(arrayfun(@(g) ~strcmp(g.var, g.instr), legs)), 'condition_path_surprise: exogenous-driver legs are not surprises (set them directly)');
assert(numel(iv) == numel(legs), 'condition_path_surprise: a conditioned variable is not an endogenous of the forward model');
steps = struct('k', {}, 'solves', {}, 'passes', {}, 'worst_relres', {}, 'hit', {}, 'target', {});
global M_ %#ok<GVMIS>
uref0 = [];                                                % the wage-slack reference path (pf_uref_auspac): the ORIGINAL one, shifted per quarter,
if isfield(F.a, 'uref') && ~isempty(F.a.uref), uref0 = F.a.uref;        % so both conventions read the same calendar reference (a recompute
elseif any(strcmp(M_.exo_names, 'X_AU_UREF')), uref0 = pf_uref_auspac(F.a); end   % from the shocked state would move the terminal)
Fk = F; nsolves = 0; legi = cell(K, 1); passes = zeros(K, 1); condJ = zeros(K, 1);
for k = 1:K
    ak = F.a;
    cols = (k - 1) + (1:mlP);                                % the mlP quarters before quarter k, on the realised path
    ak.Binit = real(F.a.e2p, cols);
    if isfield(ak, 'auxIdx') && ~isempty(ak.auxIdx), ak.auxVal = real(ak.auxIdx, cols); end
    Tn = size(F.a.Xbase, 1);
    ak.Xall  = [F.a.Xbase(k:Tn, :); repmat(F.a.Xbase(Tn, :), k - 1, 1)];   % the no-shock innovations from quarter k on
    ak.Xbase = ak.Xall;
    if ~isempty(uref0), nu = size(uref0, 1); ak.uref = [uref0(k:nu, :); repmat(uref0(nu, :), k - 1, 1)]; end
    Fk.a = ak;
    [oo0k, d0k] = F.solve(ak); nsolves = nsolves + 1;        % the no-shock path FROM THIS STATE (the problem's own reference)
    assert(d0k.relres < 1e-10, 'condition_path_surprise: the no-shock solve from the quarter-%d state failed its wall (relres %.3e)', k, d0k.relres);
    Fk.oo0 = oo0k;
    legk = legs; tgt = zeros(numel(legs), 1);
    for j = 1:numel(legs)
        tgt(j) = F.oo0.endo_simul(iv(j), mlP + k) + legs(j).path(k);            % the announced run's level at quarter k
        legk(j).path = tgt(j) - oo0k.endo_simul(iv(j), mlP + 1);                 % as a delta on the from-state no-shock path
        legk(j).window = [1 1];
    end
    [ook, ~, infok] = condition_path_fwd(Fk, legk, opts); nsolves = nsolves + infok.solves;
    real(:, mlP + k) = ook.endo_simul(:, mlP + 1);                               % realise quarter k
    if k == K
        n = size(real, 2) - (mlP + K);                                           % the remainder: problem K's own continuation
        real(:, mlP + K + 1:end) = ook.endo_simul(:, mlP + 1 + (1:n));
    end
    steps(end+1) = struct('k', k, 'solves', infok.solves + 1, 'passes', infok.passes, 'worst_relres', max(infok.worst_relres, d0k.relres), ...
                          'hit', max([infok.leg.hit]), 'target', tgt); %#ok<AGROW>
    legi{k} = infok.leg; passes(k) = infok.passes; condJ(k) = infok.condJ;
end
oos = struct('endo_simul', real);
info = struct('K', K, 'beliefs', opts.beliefs, 'solves', nsolves, 'steps', steps, 'worst_relres', max([steps.worst_relres]), 'worst_hit', max([steps.hit]), ...
              'passes', max(passes), 'condJ', max(condJ));
for j = 1:numel(legs)                                        % per-leg report in condition_path_fwd's shape: the worst step's hit, every step's S3
    h = max(arrayfun(@(k) legi{k}(j).hit, 1:K));
    info.leg(j) = struct('hit', h, 'S2', h < 1e-9, 'S3', all(arrayfun(@(k) legi{k}(j).S3, 1:K)), 'partner', legi{1}(j).partner);
end
end
