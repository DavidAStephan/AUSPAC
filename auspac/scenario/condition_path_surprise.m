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
% ROW PC1 (register §1.-783): PARTIAL CREDIBILITY. opts.credibility = c in [0, 1] (default 0) with opts.Uann, the ANNOUNCED run's
% instrument path (its a1.Xall minus F.a.Xall, rows = quarters): in problem k agents expect c x Uann for quarters k+1..K (certainty-
% equivalent expectation of an announcement believed with weight c), while quarter k is still driven to the announced level. c = 0 is
% the surprise sequence (the code path is unchanged) and c = 1 reproduces the announced run (the announced path solves every problem
% along it); probes/surprise_probe.m walls both (C-CRED0, C-CRED1).
% INPUTS  F as condition_path_fwd (T, a, mlP, enames, xnames, solve, oo0); legs with mode 'delta' and window [1 K] (every leg the same
%         window; one or more legs); opts.beliefs REQUIRED ('partnered'|'naive'), opts.tol (1e-10); opts.credibility, opts.Uann (PC1).
% OUTPUT  oos.endo_simul (the realised surprise path, the shape of F.oo0.endo_simul: initial columns, quarters 1..T, terminal columns);
%         info: K, per-step solves / passes / worst relres / leg hits, the total solve count.
% COST    per quarter k: one no-shock-from-state solve + condition_path_fwd's own (1 Jacobian column per leg + <= 8 Newton passes).
assert(isfield(opts, 'beliefs'), 'condition_path_surprise: opts.beliefs is required');
assert(all(strcmp({legs.mode}, 'delta')), 'condition_path_surprise: a forward regime accepts only mode ''delta'' (R9-P)');
w1 = arrayfun(@(g) g.window(1), legs); w2 = arrayfun(@(g) g.window(2), legs);
assert(all(w1 == 1) && all(w2 == w2(1)), 'condition_path_surprise: every leg must carry the window [1 K] with the same K');
K = w2(1); mlP = F.mlP;
cred = 0; if isfield(opts, 'credibility') && ~isempty(opts.credibility), cred = opts.credibility; end   % ROW PC1
assert(isscalar(cred) && cred >= 0 && cred <= 1, 'condition_path_surprise: credibility must lie in [0, 1]');
if cred > 0, assert(isfield(opts, 'Uann') && size(opts.Uann, 1) >= K && size(opts.Uann, 2) == size(F.a.Xall, 2), ...
                    'condition_path_surprise: credibility > 0 needs opts.Uann, the announced run''s instrument path (rows >= K)'); end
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
% ROW PC1b (register §1.-783): the ORIGINAL run's output-gap and real-wage reference by quarter, for the hand-over (pf_solve_auspac's
% a.refInit): quarter q <= 1 reads the launch value (the state at column mlP of the original problem), q >= 2 the reference at q-1.
lrefnm = 'AU_Y_GAP'; ilrm = find(strcmp(M_.param_names, 'au_l_ref_m'), 1); if ~isempty(ilrm) && M_.params(ilrm) == 1, lrefnm = 'AU_YHAT_NM_DEM'; end   % REVIEW ROW 3.1 (register §1.-1169): the hours target's own gap object
iyg = find(strcmp(F.enames, lrefnm), 1); irw = find(strcmp(F.enames, 'AU_RW_L'), 1);
refq = @(col, launch, q) (q <= 1)*launch + (q > 1)*uref0(max(q - 1, 1), col);
ilrt = find(strcmp(M_.param_names, 'au_l_ref_t'), 1); lrt = 0; if ~isempty(ilrt), lrt = M_.params(ilrt); end   % R375 (register §1.-1070): the gapt target
if lrt == 2   % its output-gap column is ref_q - rho*ref_(q-1) with ref at t (ref_q = the launch value for q <= 0); the real-wage column is unchanged
    rho_lh = M_.params(strcmp(M_.param_names, 'au_l_hat_rho')); reft = @(launch, q) (q <= 0)*launch + (q > 0)*uref0(max(q, 1), 2);
    refq = @(col, launch, q) (col == 2)*(reft(launch, q) - rho_lh*reft(launch, q - 1)) + (col ~= 2)*((q <= 1)*launch + (q > 1)*uref0(max(q - 1, 1), col));
end
for k = 1:K
    ak = F.a;
    cols = (k - 1) + (1:mlP);                                % the mlP quarters before quarter k, on the realised path
    ak.Binit = real(F.a.e2p, cols);
    if isfield(ak, 'auxIdx') && ~isempty(ak.auxIdx), ak.auxVal = real(ak.auxIdx, cols); end
    if k >= 2, ak.initAll = real(:, cols); end              % ROW PC1b: every variable's realised initial columns (pf_solve_auspac)
    Tn = size(F.a.Xbase, 1);
    ak.Xall  = [F.a.Xbase(k:Tn, :); repmat(F.a.Xbase(Tn, :), k - 1, 1)];   % the no-shock innovations from quarter k on
    ak.Xbase = ak.Xall;
    if cred > 0 && k < K                                   % ROW PC1: the window quarters still to come, expected at c x the announced instruments
        ak.Xall(2:(K - k + 1), :) = ak.Xall(2:(K - k + 1), :) + cred*opts.Uann((k + 1):K, :);
    end
    if ~isempty(uref0), nu = size(uref0, 1); ak.uref = [uref0(k:nu, :); repmat(uref0(nu, :), k - 1, 1)]; end
    if ~isempty(uref0) && k >= 2 && size(uref0, 2) >= 3 && ~isempty(iyg) && ~isempty(irw)   % ROW PC1b: the original run's reference columns
        qs = (k - mlP):k; y0 = F.oo0.endo_simul(iyg, mlP); r0 = F.oo0.endo_simul(irw, mlP);
        ak.refInit = struct('ygap', arrayfun(@(q) refq(2, y0, q), qs), 'rw', arrayfun(@(q) refq(3, r0, q), qs));
    end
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
info = struct('K', K, 'credibility', cred, 'beliefs', opts.beliefs, 'solves', nsolves, 'steps', steps, 'worst_relres', max([steps.worst_relres]), 'worst_hit', max([steps.hit]), ...
              'passes', max(passes), 'condJ', max(condJ));
for j = 1:numel(legs)                                        % per-leg report in condition_path_fwd's shape: the worst step's hit, every step's S3
    h = max(arrayfun(@(k) legi{k}(j).hit, 1:K));
    info.leg(j) = struct('hit', h, 'S2', h < 1e-9, 'S3', all(arrayfun(@(k) legi{k}(j).S3, 1:K)), 'partner', legi{1}(j).partner);
end
end
