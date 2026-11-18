% pf_e2_e3 — §6.3: E2 DOUBLE SHOCK + E3 FORWARD GUIDANCE, the §1.-67 PF exhibits
% ported to AUSPAC. Register §1.-86 (stage 1(b) of the roadmap). Decision rule
% PRE-REGISTERED in research/model_build/dd_twin_port/dd_twin_pf_parity_2026-08-21/DECISION_RULE_63.md.
%
% E2 (FR-BDF section-6.4 stylised AUSPAC, production's pf_e2_double_shock_run ported):
%   SR = +100bp policy innovation at Q1; TR = the rate path FORCED to +100bp held
%   Q1-16 then decaying at production's lambda_ibar (READ, never typed); E2 = both.
%   ⚠ OBJECT DIFFERENCE, disclosed: production's TR shifts the PERCEIVED anchor ibar;
%   AUSPAC has no ibar object (§1.-79 data-side anchors; §5.47 closed the Fisher
%   wiring), so AUSPAC forces the REALIZED rate path by residuals — production's
%   realized i_au under its TR leg is ~1.0006 of the anchor, so the paths match to
%   ~1e-3 while the mechanism differs. TR shares are COMPARATORS, never walls.
% E3 (production's pf_e3_forward_guidance_run ported): +100bp dated quarter k,
%   announced Q1 (inherent in PF), k = 1/4/8/12/16; the no-FG-puzzle wall; and the
%   anticipation control PAIR — backward AUSPAC must NOT react before k, PF AUSPAC must.
%
% R6 travels with every number; §1.-85 horizon disclosure ~1.2e-04 relative.
% CWD = auspac/model/, called BY NAME. Judge by the report token (§1.-66 teardown).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_e2_e3: CWD must be auspac/model');
root   = fileparts(pwd);
repo   = fileparts(root);
report = fullfile(root, 'parity', 'pf_e2_e3_report.txt');

p2 = fileread(fullfile(root, 'probes', 'pf_phase2_report.txt'));
assert(contains(p2, 'PF PHASE-2 PROBE: PASS'), ...
       'pf_e2_e3: PF PHASE-2 PROBE is not at PASS — regression, stop the session');

fid  = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PARITY EXHIBIT §6.3 — E2 double shock + E3 forward guidance (auspac-R0 and\n');
frep('auspac-PF). Register §1.-86; rule DECISION_RULE_63.md, pre-registered.\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('R6: PF certifies EXISTENCE only, never parity/uniqueness; scenario exhibit, never\n');
frep('gate evidence. HORIZON DISCLOSURE (§1.-85): forward numbers carry ~1.2e-04 relative.\n');
% [superseded] "Baseline trend-OFF" — true at §1.-86, false since the §1.-87 ruling was
% executed at §1.-88, and it stood five sessions past that. Corrected at §1.-119 by NOT
% describing the baseline here: it is printed below from S.bdesc, where it is resolved.
frep('Baseline: reported below from auspac_baseline''s own resolved options, never typed.\n');
frep('T = 200 inside coarse T_valid = 520; fine-Q59 caveat disclosed.\n\n');

allpass = true; void = false;
T = 200; W40 = 1:40; W60 = 1:60; W12 = 1:12;   % W12: R85 (register §1.-567), E2a's inflation sign is read over the impact phase

% lambda_ibar READ from the compiled production object, never typed
mo = jsondecode(fileread(fullfile(repo, 'auspac', 'ported', 'model_object.json')));
pnames = {mo.param.name};
lam = mo.param(strcmp(pnames, 'lambda_ibar')).value;
frep('TR decay: lambda_ibar = %.4f (READ from auspac/ported/model_object.json)\n', lam);

% production's own E2 TR shares, READ from its report as comparators (never typed)
e2txt = fileread(fullfile(repo, 'archive', 'pf', 'pf_e2_report.txt'));
prodshare = struct();
for rg = [0 2 1]
    % ⚠ the lookahead must anchor to LINE STARTS: the table's own column header
    % contains "TR share", and an unanchored lookahead stops the lazy match there
    % (measured on this exhibit's first run — the section captured only the header row)
    sec = regexp(e2txt, sprintf('== REGIME=%d ==(.*?)(?=\\n== REGIME|\\nTR share =)', rg), 'tokens', 'once');
    v = regexp(sec{1}, 'yhat_au\s+\S+ @Q\d+\s+\S+ @Q\d+\s+\S+ @Q\d+\s+([0-9.]+)', 'tokens', 'once');
    prodshare.(sprintf('r%d', rg)) = str2double(v{1});
end
frep('Comparators (WARNINGS): FR-BDF TR leg ~ half of peak GDP/inflation; production GDP\n');
frep('TR shares R0 %.2f / R2 %.2f / R1 %.2f (READ from archive/pf/pf_e2_report.txt)\n\n', ...
     prodshare.r0, prodshare.r2, prodshare.r1);

% the forced-rate deviation target: +shock held Q1-16, then decay at lambda_ibar
% (shock size READ from the pin inside pf_exhibit_setup; %/q units — x4 = annualised)
tgtfn = @(shock) [repmat(shock, 16, 1); shock * lam.^((17:T)' - 16)];

% ================================ setup + backward legs ==========================
S = pf_exhibit_setup(T, @(Sp) pf_e23_bw(Sp, tgtfn));
frep('BASELINE (READ from auspac_baseline, never typed): res_carry = ''%s'', res_window = %d,\n', ...
     S.bdesc.res_carry, S.bdesc.res_window);
frep('  res_decay = %.3g, trend %s, eff_regime %s, rest_g %s. The residual carry is INERT for\n', ...
     S.bdesc.res_decay, string(S.bdesc.trend), S.bdesc.eff_regime, S.bdesc.rest_g);
frep('  this exhibit — every leg differences a shocked run against the same baseline.\n\n');
global M_
frep('SETUP: %d PAC hosts, beta %.4f; PESTAR at 2T = %d (fp %d iters, last move %.1e),\n', ...
     S.binfo.n_hosts, S.binfo.beta, 2*T, numel(S.fpPS), S.fpPS(end));
frep('held fixed in every run. Shock = +%.4f %%/q (pin convention; x4 = +100bp ann.)\n', S.shock);
frep('⚠ TR CONSTRUCTION RESTATED AFTER RUNS 1-2 OF THIS EXHIBIT, recorded not re-scored:\n');
frep('the pre-registered CLOSED-LOOP forcing (residuals fixed-pointed so the realized rate\n');
frep('EQUALS the anchor path) disables the rule''s reaction legs for the whole horizon, and\n');
frep('AUSPAC MEASURABLY cannot absorb that: the backward Newton dies at Q47 of the first\n');
frep('pass (a sustained pinned-above-neutral rate with no stabilizer — the deflationary\n');
frep('spiral production''s E2 never meets, because ITS rule stays live and tracks the\n');
frep('shifted ibar). The restatement IS production''s own mechanism: an OPEN-LOOP anchor\n');
frep('path res(t) = tgt(t) - rho*tgt(t-1), rho = %.4f (the estimated au_taylor_rho, READ),\n', S.bw.rho);
frep('reaction legs LIVE, realized rate = anchor + the rule''s endogenous reaction.\n');
frep('Backward realized-rate tracking: peak dev %+.4f vs anchor peak %+.4f %%/q (the gap is\n', ...
     S.bw.trPeak, S.shock);
frep('the rule REACTING to the downturn — the mechanism, not an error term).\n\n');

% ================================ PF legs ========================================
% ---- S3 (2026-08-31, PREREG_S3_EXHIBITS.md): the four solve gates and the k-sweep gate
% below are re-pointed to the CORRECTNESS residual alone under R4-4 (§1.-226(1) — the
% class ruling that re-pointed pf_gates_auspac.m:62/:88/:126): the solver's stopping flag
% is a VALUE, not a correctness statement (§1.-111), and gating on `d.ok &&` voided a
% k-leg whose residual was 5.046e-11, INSIDE the 1e-10 wall. The stopping flags stay
% REPORTED (the §1.-192(5) disclosure), never gated on.
b0 = S.fullb; b0.guess = S.ooT0.endo_simul;
[oo0, d0] = pf_solve_auspac(T, S.a, b0);
ok = d0.relres < 1e-10;

% SR: the plain Q1 impulse
b1 = S.fullb; b1.shock = true; b1.guess = oo0.endo_simul;
[ooSR, dSR] = pf_solve_auspac(T, S.a, b1);
ok = ok && dSR.relres < 1e-10;

% TR: the SAME open-loop anchor residuals as the backward leg (the construction is the
% anchor path; what differs between regimes is the expectations, exactly as in
% production's E2 where the same eps_ibar path runs under R0/R2/R1)
tgt  = tgtfn(S.shock);
igix = find(strcmp(M_.endo_names, 'AU_I_GAP'), 1);
base_ig = oo0.endo_simul(igix, S.mlP+(1:T))';
resTR = S.bw.resTR;
aTR   = S.a;
aTR.Xall = S.a.Xall;
aTR.Xall(1:T, S.ishk) = S.a.Xall(1:T, S.ishk) + resTR;
bt = S.fullb; bt.guess = ooSR.endo_simul;
[ooTR, dTR] = pf_solve_auspac(T, aTR, bt);
trPFok = dTR.relres < 1e-10;      % R4-4: correctness alone; dTR.ok reported below
if trPFok
    devPF = ooTR.endo_simul(igix, S.mlP+(1:T))' - base_ig;
    [~, qtp] = max(abs(devPF(W40)));
    frep('PF realized-rate tracking: peak dev %+.4f %%/q @Q%d vs anchor peak %+.4f (rule live)\n', ...
         devPF(qtp), qtp, S.shock);
end
if ~trPFok, void = true; end

% E2: the TR residual path PLUS the Q1 impulse
aE2 = S.a;
aE2.Xall = S.a.Xall;
aE2.Xall(1:T, S.ishk) = S.a.Xall(1:T, S.ishk) + resTR;
b2 = S.fullb; b2.shock = true; b2.guess = ooTR.endo_simul;
[ooE2, dE2] = pf_solve_auspac(T, aE2, b2);
ok = ok && dE2.relres < 1e-10;    % R4-4: correctness alone

% negative control — instance #4 of the class: the E2 solve stopped at 3 iterations,
% COLD start (a warm-started control can genuinely converge in 3 and cannot fire —
% measured on §6.2's first run, restated there; same construction here from the start)
nc = S.fullb; nc.shock = true; nc.maxit = 3;
[~, dNC] = pf_solve_auspac(T, aE2, nc);
ncfired = dNC.relres >= 1e-10;
frep('SOLVES: base/SR/TR/E2 relative residuals %.2e / %.2e / %.2e / %.2e (wall 1e-10)\n', ...
     d0.relres, dSR.relres, dTR.relres, dE2.relres);
frep('NEGATIVE CONTROL (maxit = 3 on E2): rel resid %.2e — the wall FIRES : %s\n\n', ...
     dNC.relres, string(ncfired));
if ~ok || ~ncfired, void = true; end

% ================================ the E2 tables ==================================
mlP = S.mlP;
gv  = @(nm, oo) oo.endo_simul(find(strcmp(M_.endo_names, nm), 1), mlP+(1:T))';
lgd = @(nm, oo) 100*(log(gv(nm, oo)) - log(gv(nm, oo0)));
dgd = @(nm, oo) gv(nm, oo) - gv(nm, oo0);
pfleg = @(oo) e23_vars(lgd, dgd, gv, oo, oo0);

VN = {'GDP %','pi %/q','i_gap %/q','i_10y pp ann','s_gap %','ln_C %','ln_IB %','u_gap pp'};
pf  = {pfleg(ooSR), pfleg(ooTR), pfleg(ooE2)};
bwl = {S.bw.SR, S.bw.TR, S.bw.E2};

frep('=== E2, auspac-R0 (backward) — peaks over Q1-40 ===\n');
frep('%-14s %18s %18s %18s %10s\n', 'var', 'SR', 'TR (forced path)', 'E2 (both)', 'TR share');
sgn = struct(); sgnI = struct();
for regime = 1:2
    if regime == 1, L = bwl; else, L = pf; end
    if regime == 2
        frep('\n=== E2, auspac-PF (m=1 MCE) — peaks over Q1-40 ===\n');
        frep('%-14s %18s %18s %18s %10s\n', 'var', 'SR', 'TR (forced path)', 'E2 (both)', 'TR share');
    end
    for v = 1:numel(VN)
        pk = zeros(1,3); pq = zeros(1,3);
        for s3 = 1:3
            x = L{s3}(:, v);
            [~, q] = max(abs(x(W40)));
            pk(s3) = x(q); pq(s3) = q;
        end
        pkI = zeros(1,3); for s3 = 1:3, xI = L{s3}(W12, v); [~, qI] = max(abs(xI)); pkI(s3) = xI(qI); end   % R85: the IMPACT-phase extremum
        sgnI.(sprintf('r%d_v%d', regime, v)) = pkI;
        share = 1 - abs(pk(1)) / max(abs(pk(3)), 1e-12);
        frep('%-14s %+10.4f @Q%-3d %+10.4f @Q%-3d %+10.4f @Q%-3d %8.2f\n', ...
             VN{v}, pk(1), pq(1), pk(2), pq(2), pk(3), pq(3), share);
        sgn.(sprintf('r%d_v%d', regime, v)) = pk;
    end
end

% W-E2a: GDP and CPI inflation fall in all three legs, both regimes.
% ⚖ R85 (register §1.-567, the principal's ruling 2026-09-24): CPI inflation's sign is read over the IMPACT phase Q1-12, GDP's over Q1-40
% as before. The wall tests the DIRECTION of the response to a tightening. Under ROW PC0' a late positive inflation overshoot (R0 E2
% +0.0176 @Q23 against -0.0176 @Q4) is the price-level CATCH-UP that makes relative prices neutral, not the response's direction.
% The Q1-40 extremum is still printed and disclosed below.
wE2a = true;
for regime = 1:2
    wE2a = wE2a && all(sgn.(sprintf('r%d_v1', regime)) < 0) && all(sgnI.(sprintf('r%d_v2', regime)) < 0);
end
for regime = 1:2
    frep('R85 disclosure: regime %d CPI inflation, SR/TR/E2 -- impact (Q1-12) extremum %+.4f %+.4f %+.4f | Q1-40 extremum %+.4f %+.4f %+.4f\n', ...
         regime, sgnI.(sprintf('r%d_v2', regime)), sgn.(sprintf('r%d_v2', regime)));
end
% W-E2b: |E2 GDP peak| >= |SR GDP peak|, both regimes
wE2b = abs(sgn.r1_v1(3)) >= abs(sgn.r1_v1(1)) && abs(sgn.r2_v1(3)) >= abs(sgn.r2_v1(1));
frep('\nWALL E2a GDP (Q1-40) and CPI inflation (impact Q1-12, R85) FALL in SR, TR and E2, both regimes : %s\n', string(wE2a));
frep('WALL E2b |E2 GDP peak| >= |SR GDP peak|, both regimes : %s\n', string(wE2b));
if ~wE2a, allpass = false; end
if ~wE2b, allpass = false; end

% the front-loading read (REPORTED, not walled — rule's regime-ranking-flip section)
fl = zeros(1,2);
for regime = 1:2
    if regime == 1, x = bwl{2}(:,4); else, x = pf{2}(:,4); end
    [~, q] = max(abs(x(W40)));
    fl(regime) = x(1) / x(q);
end
frep('\nFRONT-LOADING (reported, not walled): 10y TR-leg impact/peak = %.3f (R0) vs %.3f (PF).\n', fl(1), fl(2));
frep('Production''s flip: 10y under TR peaks @Q19 in R0 but @Q1 in R1/R2. AUSPAC-R0 10y is\n');
frep('a truncated perceived-AR sum (an object production R0 does not have), so only the PF\n');
frep('side is form-comparable; a PF ratio near 1 reproduces the forward regimes'' front-load.\n');
frep('GDP TR share vs production (comparator): auspac-R0 %.2f vs prod R0 %.2f; auspac-PF %.2f vs\n', ...
     1-abs(sgn.r1_v1(1))/max(abs(sgn.r1_v1(3)),1e-12), prodshare.r0, ...
     1-abs(sgn.r2_v1(1))/max(abs(sgn.r2_v1(3)),1e-12));
frep('prod R1 %.2f. FR-BDF comparator: TR ~ half of peak GDP/inflation. WARNINGS only.\n\n', prodshare.r1);

% ================================ E3: the k-sweep ================================
KS = [1 4 8 12 16];
E3 = cell(numel(KS), 1);
E3ok = true;
% ⭑⭑⭑ M6 STAGE 3: THIS LOOP USED TO `break` ON A FAILED SOLVE AND THEN THE REPORT BELOW
% INDEXED E3{ki} FOR EVERY k ANYWAY, so a single non-converging k-leg took the WHOLE PF
% BATTERY down with "Index in position 2 exceeds array bounds" — a stack trace where a
% measurement belonged. It was latent from the day it was written and only fired when
% gate G4 changed the model enough to stall one leg.
% ⛔ THE REPAIR IS NOT TO MAKE THE FAILURE QUIET. `void` still fires, the failing k is
% NAMED with its own residual, and its column reports NaN — an instrument that dies tells
% you less than one that says which leg died and why (driver §4.3).
k3ok = true(1, numel(KS));  k3res = nan(1, numel(KS));
k3stop = true(1, numel(KS)); k3wall = true(1, numel(KS));
for ki = 1:numel(KS)
    k = KS(ki);
    if k == 1
        E3{ki} = pfleg(ooSR);            % k=1 IS the SR leg
        k3res(ki) = 0;
        continue
    end
    a3 = S.a;
    a3.Xall = S.a.Xall;
    a3.Xall(k, [S.ishk(:); S.ibs(:)]') = S.a.Xall(k, [S.ishk(:); S.ibs(:)]') + S.shock;   % ROW B1b: the dated IMPULSE is shared
    b3 = S.fullb; b3.guess = ooSR.endo_simul;
    [o3, d3] = pf_solve_auspac(T, a3, b3);
    k3stop(ki) = d3.ok;                  % the solver's STOPPING flag — REPORTED, not gated
    k3wall(ki) = d3.relres < 1e-10;      % the CORRECTNESS wall
    k3ok(ki)  = k3wall(ki);              % R4-4 (§1.-226(1)): correctness alone gates
    k3res(ki) = d3.relres;
    E3ok = E3ok && k3ok(ki);
    if k3wall(ki)
        E3{ki} = pfleg(o3);              % a stalled-but-correct path is a CORRECT path
    else
        E3{ki} = nan(size(E3{1}));       % keep the shape so the report can still print
    end
end
if ~E3ok, void = true; end
frep('\nE3 k-sweep SOLVES (a failed leg is NAMED, not a stack trace — M6 STAGE 3):\n');
% ⭑⭑⭑ THE TWO FLAGS ARE REPORTED SEPARATELY, AND THE DISTINCTION IS §1.-111's.
% `stopping` is the solver's own termination flag; `wall` is this exhibit's CORRECTNESS
% residual test. §1.-111 established that AUSPAC's PF stopping rule is a VALUE, not a
% correctness statement — a leg can stall by the stopping rule with a residual comfortably
% inside the wall. Collapsing the two into one boolean is what made the M6 STAGE 3
% regression read as "PF fails to solve" when the residual said otherwise.
% [superseded] "THE VOID CONDITION IS UNCHANGED: it is still stopping AND wall" — the M6
% STAGE 3 stance, correct THEN (no class ruling stood, and self-serving relaxation is
% forbidden). §1.-226(1) then RULED the class (R4-4) and re-pointed the identical
% conflation in pf_gates_auspac.m; S3 (PREREG_S3_EXHIBITS.md) applies the same ruling here:
% the void condition is the CORRECTNESS wall alone, and the stopping flag is disclosure.
for ki = 1:numel(KS)
    frep('  k=%-3d stopping %-5s  correctness wall %-5s  relative residual %.3e\n', ...
         KS(ki), string(k3stop(ki)), string(k3wall(ki)), k3res(ki));
end
if any(~k3stop & k3wall)
    frep('  ⚠ at least one k-leg STALLED BY THE STOPPING RULE while its residual was INSIDE\n');
    frep('  the correctness wall — §1.-111''s class. Under R4-4 (§1.-226(1), applied here at\n');
    frep('  S3) the leg is CORRECT and adjudicates; the stall is disclosed, not gated on.\n');
end
if ~E3ok
    % ⛔ M6 STAGE 3: THIS LINE USED TO SAY "did not meet the 1e-10 correctness wall", AND
    % ONCE THE TWO FLAGS WERE REPORTED SEPARATELY IT CONTRADICTED THE TABLE THREE LINES
    % ABOVE IT — k=8 MEETS the correctness wall and fails only the STOPPING flag. That is
    % the identical defect this stage found in govt_shock.m: a hardcoded sentence about
    % numbers printed beside it. Stated as the void CONDITION, which is what it tests.
    frep('  ⛔ at least one k-leg failed the CORRECTNESS wall (relres >= 1e-10, the R4-4 void\n');
    frep('  condition), so E3 is VOID. Its column below is NaN. A DISCLOSURE, not a pass.\n');
end

VN3 = {'GDP %','pi %/q','ln_C %','ln_IB %','i_10y pp ann','s_gap %'};
c3  = [1 2 6 7 4 5];
frep('=== E3, auspac-PF: +100bp dated quarter k, announced Q1 — peaks over Q1-60 ===\n');
frep('%-14s', 'var'); for ki = 1:numel(KS), frep(' %10s', sprintf('k=%d', KS(ki))); end; frep('\n');
pk3 = zeros(numel(VN3), numel(KS));
for v = 1:numel(VN3)
    frep('%-14s', VN3{v});
    for ki = 1:numel(KS)
        x = E3{ki}(:, c3(v));
        [~, q] = max(abs(x(W60)));
        pk3(v, ki) = x(q);
        frep(' %+10.4f', x(q));
    end
    frep('\n');
end
frep('\nIMPACT (Q1, announcement-quarter) response:\n');
frep('%-14s', 'var'); for ki = 1:numel(KS), frep(' %10s', sprintf('k=%d', KS(ki))); end; frep('\n');
for v = 1:numel(VN3)
    frep('%-14s', VN3{v});
    for ki = 1:numel(KS), frep(' %+10.4f', E3{ki}(1, c3(v))); end
    frep('\n');
end

% W-E3a: the no-FG-puzzle wall
ratG = max(abs(pk3(1, 2:end))) / abs(pk3(1, 1));
ratP = max(abs(pk3(2, 2:end))) / abs(pk3(2, 1));
grows = all(diff(abs(pk3(1, :))) > 0);
wE3a = ratG <= 1.5 && ratP <= 1.5;
frep('\nWALL E3a no-FG-puzzle: max_k>1 peak / k=1 peak — GDP %.3f, pi %.3f (wall <= 1.5) : %s\n', ...
     ratG, ratP, string(wE3a));
frep('  (production measured 1.060 / 1.021; monotone GROWTH in k would refute the family\n');
frep('  claim even under the wall — GDP peaks monotone increasing in k : %s)\n', string(grows));
if ~wE3a, allpass = false; end

% W-E3b/c: the anticipation control PAIR at k=8 (the exhibit's negative control)
bwPre = max(abs(S.bw.k8C(1:7)));
i8 = find(KS == 8, 1);
pfPre = max(abs(E3{i8}(1:7, 6)));
wE3b = bwPre <= 1e-12;
wE3c = pfPre > 1e-6;
frep('\nWALL E3b the BACKWARD auspac cannot react before a k=8 dated shock: max|ln_C dev| over\n');
frep('  Q1-7 = %.3e (wall 1e-12) : %s\n', bwPre, string(wE3b));
frep('WALL E3c the PF auspac DOES react before it (anticipation): max|ln_C IRF| over Q1-7 =\n');
frep('  %.3e %% (wall > 1e-6) : %s\n', pfPre, string(wE3c));
frep('  The pair is the visible-failing control: one construction, fires on exactly one side.\n');
if ~wE3b, allpass = false; end
if ~wE3c, allpass = false; end
frep('\n10y IMPACT declines with k (production 0.2755 -> 0.1478 ann.): auspac-PF %s\n', ...
     string(all(diff(abs(cellfun(@(E) E(1,4), E3))) < 0)));
frep('  ⚠ DESIGN STATEMENT, PERMANENT (R-B3 ruled §1.-89; probe KILLED at K6, §1.-101,\n');
frep('  research/dd_twin_rb3a_2026-08-22/): AUSPAC-PF term structure and FX run the PERCEIVED\n');
frep('  policy law under PF — a deliberate belief/realized wedge, production''s insulated-belief\n');
frep('  design read one way — so dated shocks are NOT anticipated by the 10y or s_gap (impacts\n');
frep('  exactly 0 for k > 1). The model-consistent EH object was built, anticipated correctly\n');
frep('  (10y impact 0.4020 -> 0.2915 over k = 1..16) and failed LEG C at 1.510e-03 on the\n');
frep('  drifting-policy-gap substrate (D1/D3), so option (b) is the recorded stance, not interim.\n');

frep('\n');
if void
    % ⭑ M6 STAGE 3: the token names WHICH condition failed rather than asserting the
    % correctness one, for the same reason as the line above.
    if exist('k3stop', 'var') && any(~k3stop & k3wall)
        frep(['PF E2/E3 (§6.3): VOID — a k-leg STALLED BY THE STOPPING RULE with its residual ' ...
              'INSIDE the wall (§1.-111); nothing adjudicated from this run\n']);
    else
        frep('PF E2/E3 (§6.3): VOID — a correctness leg failed; nothing adjudicated from this run\n');
    end
elseif allpass
    frep('PF E2/E3 (§6.3): ALL WALLS PASS\n');
else
    frep('PF E2/E3 (§6.3): WALLS MISS — MEASURED, ATTRIBUTED\n');
end
fclose(fid);
fprintf('pf_e2_e3: report written to %s\n', report);
type(report);

% ---- locals ---------------------------------------------------------------------
function V = e23_vars(lgd, dgd, gv, oo, oo0)
% the eight E2 columns: GDP, pi, i_gap, i10y(ann), s_gap, ln_C, ln_IB, u_gap
lvlP = lgd('AU_PQ', oo);
ib   = 100*(log(gv('AU_IB_M', oo) + gv('AU_IB_NM', oo)) - log(gv('AU_IB_M', oo0) + gv('AU_IB_NM', oo0)));
V = [lgd('AU_YER', oo), [lvlP(1); diff(lvlP)], dgd('AU_I_GAP', oo), 4*dgd('AU_I10Y_GAP', oo), ...
     dgd('AU_S_GAP', oo), lgd('AU_HH_COR', oo), ib, dgd('AU_U_GAP', oo)];
end

function bw = pf_e23_bw(S, tgtfn)
% the backward legs, run by pf_exhibit_setup while the backward model is current.
%
% ⚠ THE BACKWARD NEWTON NEEDS THE §1.-81 DERIVED WALL TOO — measured on THIS exhibit's
% first run. auspac_baseline pins dynatol.f = 1e-9, which is 0.54 ULP of the scale
% AU_COE (~1.5e7) is written on; every backward sim that has passed at 1e-9 passed on
% rounding luck (§1.-81's T=120/140 table), and the TR forced-path sim landed the
% wrong side of half an ULP: Newton "failed", and Dynare 7.0's failure-REPORTING path
% then crashes on a function that does not exist (dynamic_backward_model_for_simulation,
% the documented README trap). Derived wall, scale READ off the init data, never typed.
global options_
T = S.T;
scb = 0;
for jj = 1:numel(S.enames)
    scb = max(scb, max(abs(S.init{S.enames{jj}}.data)));
end
options_.dynatol.f = max(1e-9, 8*eps(scb));
rng_sim = (S.last+1):(S.last+T);
sim0 = auspac_simul_bw(S.init, T, S.innov0(rng_sim), [2 9 0]);   % ROW SB (programme A3, R449): the production wrapper (R180), block-recursive fallback first
X0 = S.innov0(rng_sim).data;

% SR
X1 = X0; X1(1, [S.ishk(:); S.ibs(:)]') = X1(1, [S.ishk(:); S.ibs(:)]') + S.shock;   % ROW B1b: the IMPULSE is shared (never the anchor path)
simSR = auspac_simul_bw(S.init, T, dseries(X1, S.last+1, S.exon), [2 9 0]);   % ROW SB

% TR: the OPEN-LOOP anchor path — res(t) = tgt(t) - rho*tgt(t-1) shifts the rule's
% implied anchor by tgt while the reaction legs stay LIVE (production's own E2
% mechanism). ⚠ The pre-registered closed-loop forcing was measured to destabilize:
% with the reaction legs neutralized for the whole horizon the backward Newton dies at
% Q47 (deflationary spiral) — recorded in the report, construction restated not
% re-scored. rho is the ESTIMATED rule persistence, READ from the compiled params.
tgt = tgtfn(S.shock);
base_ig = sim0.AU_I_GAP(rng_sim).data;
rho = pval('au_taylor_rho');
res = tgt;
res(2:end) = tgt(2:end) - rho*tgt(1:end-1);
X1 = X0; X1(1:T, S.ishk) = X1(1:T, S.ishk) + res;
simTR = auspac_simul_bw(S.init, T, dseries(X1, S.last+1, S.exon), [2 9 0]);   % ROW SB
devTR = simTR.AU_I_GAP(rng_sim).data - base_ig;
[~, qtp] = max(abs(devTR(1:40)));

% E2: the TR residual path plus the Q1 impulse
X1 = X0; X1(1:T, S.ishk) = X1(1:T, S.ishk) + res;
X1(1, [S.ishk(:); S.ibs(:)]') = X1(1, [S.ishk(:); S.ibs(:)]') + S.shock;   % ROW B1b: the IMPULSE is shared (never the anchor path)
simE2 = auspac_simul_bw(S.init, T, dseries(X1, S.last+1, S.exon), [2 9 0]);   % ROW SB

% the E3 backward control: a k=8 DATED shock (the backward model cannot see it coming)
X1 = X0; X1(8, [S.ishk(:); S.ibs(:)]') = X1(8, [S.ishk(:); S.ibs(:)]') + S.shock;   % ROW B1b
simK8 = auspac_simul_bw(S.init, T, dseries(X1, S.last+1, S.exon), [2 9 0]);   % ROW SB

bwvars = @(s1) e23_bwvars(s1, sim0, rng_sim);
bw = struct();
bw.SR = bwvars(simSR); bw.TR = bwvars(simTR); bw.E2 = bwvars(simE2);
bw.k8C = 100*(log(simK8.AU_HH_COR(rng_sim).data) - log(sim0.AU_HH_COR(rng_sim).data));
bw.resTR = res; bw.rho = rho; bw.trPeak = devTR(qtp);
bw.btol = options_.dynatol.f; bw.bscale = scb;
end

function V = e23_bwvars(s1, s0, rng_sim)
lg = @(nm) 100*(log(s1{nm}(rng_sim).data) - log(s0{nm}(rng_sim).data));
dg = @(nm) s1{nm}(rng_sim).data - s0{nm}(rng_sim).data;
lvlP = lg('AU_PQ');
ib = 100*(log(s1.AU_IB_M(rng_sim).data + s1.AU_IB_NM(rng_sim).data) - ...
          log(s0.AU_IB_M(rng_sim).data + s0.AU_IB_NM(rng_sim).data));
V = [lg('AU_YER'), [lvlP(1); diff(lvlP)], dg('AU_I_GAP'), 4*dg('AU_I10Y_GAP'), ...
     dg('AU_S_GAP'), lg('AU_HH_COR'), ib, dg('AU_U_GAP')];
end
