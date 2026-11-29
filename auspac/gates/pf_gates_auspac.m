% pf_gates_auspac — the PF HALF OF §6.5: production's §1.-66 PF gate constructions
% (pf_gates.m R4/G4) ported to AUSPAC. Register §1.-86 (stage 1(c) of the roadmap).
% Decision rule PRE-REGISTERED in research/model_build/dd_twin_port/dd_twin_pf_parity_2026-08-21/DECISION_RULE_65.md.
%
% WHAT PORTS AND WHAT DOES NOT. Production's R4 (zero-path returns the steady state)
% ports as GUESS-INDEPENDENCE — AUSPAC has no steady state (§1.-72), so the portable
% content is that the no-shock solve is unique-in-practice and at the solver's floor.
% G4 (jumpers revert, I(1) accumulators park) ports directly: AUSPAC's jumpers are
% its ten PE_MCE states and its I(1) accumulator is AU_PCOM_L (a driftless RW since
% §1.-82, production's own pcom_bar device). T400-vs-T600 does NOT port: LEG C at
% T = 200/400 already IS that wall (§1.-85) — duplicating it here is out of scope.
%
% R6: these gates assert the PF MACHINERY, never the model against a PF path. Nothing
% here is conformance evidence for production, and no pin may cite any number below.
% CWD = auspac/model/, called BY NAME with gates/ on the path. Judge by the token
% (§1.-66 — MATLAB segfaults at teardown after PF runs).
% ⚖ W3E-R (register 1.-641, R109): W3e certifies a MODEL property -- after a permanent LEVEL shock each PAC host's
% TARGET GROWTH returns (dg -> 0) -- on fixed calendar windows at a horizon whose witness T*+60 must agree to 1 %.
% The pre-W3E-R speed ratio is REPORTED at T = 200 and T*. R6's rule (no pin cites a number here) stands.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_gates_auspac: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'gates', 'pf_gates_auspac_report.txt');
W3R_T = 320; W3R_TW = W3R_T + 60;                  % W3E-R verdict horizon and invariance witness (W3E-R (register 1.-641, R109))
W3R_W = [96 105; 146 155; 196 205]; W3R_DW = 50;   % the fixed calendar windows M, L1, L2
W3R_RHO = 0.99288;                               % R109: twice the slower control's (IH/N_MKT) half-life, cap 0.995 -- the probe's number
W3R_FAIL = 0.999;                                 % ⚖ R462 (the principal, 2026-11-21; register §1.-1198): a host over R109's bar and under this reads WARN (slow decay,
                                                  % disclosed) and does not fail the wall; at or over it FAIL. It is NC-R's own threshold: what a permanent growth change reads.
W3R_FLOOR_REL = 1e-4;                             % ⚖ R492 (the principal, 2026-11-29; register §1.-1219): THE MATERIALITY FLOOR. A host at or over W3R_FAIL fails the wall only if
                                                  % its late envelope E(L2) (the largest |dg| of its target over the last window) is at least this share of the SHOCK per quarter
                                                  % (1e-4 x log(1.1) = 9.5e-06 a quarter, 0.004 % a year after a 10 % level shock). Under it the host reads SMALL: disclosed, does
                                                  % not fail the wall. WHY: the rate is scale-free (its only size test was dust, 1e-6 of the host's own peak), so a slow cycle of
                                                  % 1e-06 a quarter failed exactly as a permanent growth change does, while the passing record carries late movements of the same
                                                  % size (LGL1: 7e-08 to 3.5e-06). NC-R must still FIRE on rate AND size. BLIND below the floor: a permanent growth change smaller
                                                  % than 9.5e-06 a quarter (0.38 % of level per century). [superseded 2026-11-29, R492] FAIL on the rate alone.

p2 = fileread(fullfile(root, 'probes', 'pf_phase2_report.txt'));
assert(contains(p2, 'PF PHASE-2 PROBE: PASS'), ...
       'pf_gates_auspac: PF PHASE-2 PROBE is not at PASS — regression, stop the session');

fid  = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF GATES — §6.5 PF half: zero-path/guess-independence, jumper reversion,\n');
frep('permanent-shock I(1) parking. Register §1.-86; rule DECISION_RULE_65.md.\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('R6: PF certifies EXISTENCE only; machinery gates, never conformance evidence.\n');
frep('HORIZON DISCLOSURE (§1.-85): forward numbers carry ~1.2e-04 relative. Trend-ON\n');
frep('baseline (§1.-88); T = 200 (W1-W3d, legacy W3e ratio), W3E-R at T* = %d (witness %d); coarse T_valid = 520; fine-Q59 caveat disclosed.\n\n', W3R_T, W3R_TW);

allpass = true; void = false;
T = 200;

S = pf_exhibit_setup(T);
global M_
frep('SETUP: %d PAC hosts, beta %.4f; PESTAR at 2T = %d (fp %d iters, last move %.1e),\n', ...
     S.binfo.n_hosts, S.binfo.beta, 2*T, numel(S.fpPS), S.fpPS(end));
frep('held fixed in every run below.\n\n');

% ============================ W1: zero-path / guess-independence =================
% ⚠ RESTATED at §1.-88, not widened: under the trend-ON default a COLD flat guess at
% T = 200 DIVERGES (measured — relres Inf at maxit 500; the trended solution is ~2.7x
% the launch level by Q200 and sim1's Newton has no line search), so "cold vs warm"
% is not a demonstrable pair on this geometry. The same guess-independence content is
% carried by two INDEPENDENT GUESS PROVENANCES: A = the 50-quarter ramp
% (pf_solve_ramp), B = a chain through a T = 100 solve grown to 200.
[ooC, dC] = pf_solve_ramp(T, S.a, S.fullb);
% WARM: T = 100 solve (seeded from the setup's own T = 200 path), grown to 200.
b100 = S.fullb; b100.guess = S.ooT0.endo_simul(:, 1:S.mlP+100+S.a.mldP);
[oo100, d100] = pf_solve_auspac(100, S.a, b100);
bW = S.fullb;
% P63: the seed is accepted by the CORRECTNESS criterion (relres < 1e-10), not by the Newton's
% stopping rule alone — register §1.-95: dynatol.f is a STOPPING rule, d.relres the CORRECTNESS
% test. Measured: the T=100 seed read ok=false at relres 3.22e-11 and the exhibit fell back to the
% cold flat guess that §1.-88 measured as divergent, reading VOID for a seed that was correct.
if d100.ok || d100.relres < 1e-10, bW.guess = pf_grow_continue(oo100.endo_simul, S.mlP, 100, T, S.a.mldP); end
[ooW, dW] = pf_solve_auspac(T, S.a, bW);
% §1.-95/R4-4 RE-POINTED 2026-08-31 (the class's next instance — P63 above applied it to
% the SEED and these three gates were missed, the same defect caught in one place and
% missed in another): d.ok is the STOPPING rule, d.relres the CORRECTNESS test. On the
% post-BGP2 model chain-B stalls at relres 2.85e-12 — CORRECT, inside the wall by 35x —
% and the conflated gate read the whole run VOID. d.ok stays PRINTED (disclosure); the
% wall is relres alone, and NC3 below shows it firing.
okw1solve = dC.relres < 1e-10 && dW.relres < 1e-10;

w1dev = 0;
for i = 1:size(ooC.endo_simul, 1)
    xc = ooC.endo_simul(i, S.mlP+(1:100));
    xw = ooW.endo_simul(i, S.mlP+(1:100));
    w1dev = max(w1dev, max(abs(xc - xw)) / max(1, max(abs(xw))));
end
w1 = okw1solve && w1dev <= 1e-8;
frep('W1 ZERO-PATH / GUESS-INDEPENDENCE (production R4''s analogue — no steady state to\n');
frep('return to, so the portable content is that the no-shock solve is guess-independent\n');
frep('and at the solver''s floor). ⚠ RESTATED at §1.-88: a cold flat guess DIVERGES under\n');
frep('the trend-ON default (measured), so the pair is two independent guess PROVENANCES\n');
frep('(A = 50q ramp, B = chain via T=100), the same content on the reachable geometry:\n');
frep('  ramp-A solve: converged %s, rel resid %.2e | chain-B (via T=100): %s, %.2e\n', ...
     string(dC.ok), dC.relres, string(dW.ok), dW.relres);
frep('  (chain-B''s T=100 warm seed: converged %s, rel resid %.2e — P63: printed so a seed failure is not read as a grown-solve failure)\n', ...
     string(d100.ok), d100.relres);
frep('  worst relative A-vs-B deviation over Q1-100 = %.3e (wall 1e-8) : %s\n', w1dev, string(w1));
% ROW CO-W1 (programme CO, register 1.-1174, 2026-11-13): W1 gets a `WALL W1` line so the scoreboard's D5 row can read it. It had none, D5 parsed
% W2 and W3a-W3e only, and W1 failed unseen at COAF1 (8.286e-08) and COF1 (6.979e-07): review row 4.1's lead AU_PI_GAP(+1) had no terminal
% treatment. The solver's generic flat terminal set (pf_solve_auspac, d.flatfp) is printed so a new untreated lead is named here.
w1tf = [NaN NaN]; w1mv = [NaN NaN];   % fixed-point passes and last boundary move, A then B (NaN where the solver did not report one)
if isfield(dC, 'termfp'), w1tf(1) = dC.termfp; end, if isfield(dW, 'termfp'), w1tf(2) = dW.termfp; end
if isfield(dC, 'fpmv'), w1mv(1) = dC.fpmv; end, if isfield(dW, 'fpmv'), w1mv(2) = dW.fpmv; end
if isfield(dW, 'flatfp')
    frep('  generic flat terminal (pf_solve_auspac ROW CO-W1), %d variable(s): %s | fixed point passes A %d, B %d; last boundary move A %.1e, B %.1e\n', ...
         dW.nflatfp, strjoin(cellstr(dW.flatfp), ', '), w1tf(1), w1tf(2), w1mv(1), w1mv(2));
end
frep('WALL W1 : %s\n', string(w1));
frep('  (pf_blip CONTROL G measured 3.6e-13 pp on this construction at rung level)\n\n');
if ~okw1solve, void = true; end
if ~w1, allpass = false; end

% ============================ W2: jumper reversion (transitory shock) ============
bs = S.fullb; bs.shock = true; bs.guess = ooC.endo_simul;
[ooS, dS] = pf_solve_auspac(T, S.a, bs);
okS = dS.relres < 1e-10;   % §1.-95/R4-4 re-point 2026-08-31 (see W1's note)
if ~okS, void = true; end

Wrev = 186:190;
frep('W2 JUMPER REVERSION — the ten PE_MCE states under the transitory +100bp monetary\n');
frep('shock (production walls jumpers @Q395/T400; same late-window construction here):\n');
frep('  %-34s %-12s %-12s %-10s %s\n', 'PE state', 'peak |dev|', 'late |dev|', 'ratio', 'wall 1e-2');
w2 = true;
pen = M_.endo_names(S.a.ipe);
for k = 1:numel(S.a.ipe)
    dev = ooS.endo_simul(S.a.ipe(k), S.mlP+(1:T)) - ooC.endo_simul(S.a.ipe(k), S.mlP+(1:T));
    pk = max(abs(dev));
    lt = mean(abs(dev(Wrev)));
    if pk < 1e-8
        frep('  %-34s %-12.3e %-12.3e %-10s below the 1e-8 dust floor — not walled\n', pen{k}, pk, lt, '-');
        continue
    end
    r = lt / pk;
    ok1 = r <= 1e-2;
    w2 = w2 && ok1;
    frep('  %-34s %-12.3e %-12.3e %-10.3e %s\n', pen{k}, pk, lt, r, string(ok1));
end
iCn = find(strcmp(M_.endo_names, 'AU_HH_COR'), 1);
irfC = 100*(log(ooS.endo_simul(iCn, S.mlP+(1:T))) - log(ooC.endo_simul(iCn, S.mlP+(1:T))));
frep('  consumption IRF: peak %.4f%%, |Q190| = %.2e%% (reported)\n', max(abs(irfC)), abs(irfC(190)));
frep('WALL W2 : %s\n\n', string(w2));
if ~w2, allpass = false; end

% ============================ W3: permanent-shock parking ========================
% the same construction as parity 2 (tot_parking): +10% permanent commodity level
pshk = log(1 + 0.10);
ipc  = find(strcmp(S.xnames, 'res_AU_PCOM_BAR'));   % P63 (R3): the permanent shock is the TREND residual
assert(~isempty(ipc), 'pf_gates_auspac: res_AU_PCOM_BAR not an exogenous of the joint model');
aP = S.a;
aP.Xall = S.a.Xall;
aP.Xall(1, ipc) = S.a.Xall(1, ipc) + pshk;
bP = S.fullb; bP.guess = ooC.endo_simul;
[ooP, dP] = pf_solve_auspac(T, aP, bP);
okP = dP.relres < 1e-10;   % §1.-95/R4-4 re-point 2026-08-31 (see W1's note)
if ~okP, void = true; end

% P63 RESTATEMENT (the T4/T6 precedent): the object that PARKS FLAT is the TREND AU_PCOM_BAR;
% AU_PCOM_L converges to it at lambda_pcom (0.9^100 x shock = 2.5e-6 at Q100, so W3b on the
% level would fail by construction, not by defect). W3a/W3b read the BAR; W3c reads the LEVEL.
ipcL = find(strcmp(M_.endo_names, 'AU_PCOM_BAR'), 1);
ipcLv = find(strcmp(M_.endo_names, 'AU_PCOM_L'), 1);
dpc  = ooP.endo_simul(ipcL, S.mlP+(1:T)) - ooC.endo_simul(ipcL, S.mlP+(1:T));
w3a = abs(dpc(190) - pshk) <= 1e-9;
w3b = abs(dpc(190) - dpc(100)) <= 1e-9;
dpcv = ooP.endo_simul(ipcLv, S.mlP+(1:T)) - ooC.endo_simul(ipcLv, S.mlP+(1:T));
w3c = abs(dpcv(190)) >= 0.5*pshk;
frep('W3 PERMANENT-SHOCK PARKING (+10%% commodity level on res_AU_PCOM_BAR, the TREND residual since P63; parity 2''s shock;\n');
frep('AU_PCOM_L is AUSPAC''s driftless-RW I(1) accumulator, §1.-82 = production pcom_bar):\n');
frep('  W3a permanent : |d(Q190) - shock| = %.3e (wall 1e-9) : %s\n', abs(dpc(190) - pshk), string(w3a));
frep('  W3b parks FLAT: |d(Q190) - d(Q100)| = %.3e (wall 1e-9) : %s\n', abs(dpc(190) - dpc(100)), string(w3b));
frep('  W3c parks NONZERO (the LEVEL): |d(Q190)| = %.4f >= 0.5*shock %.4f : %s\n', abs(dpcv(190)), 0.5*pshk, string(w3c));
if ~(w3a && w3b && w3c), allpass = false; end

iibm = find(strcmp(M_.endo_names, 'AU_IB_M'), 1);
dibm = log(ooP.endo_simul(iibm, S.mlP+(1:T))) - log(ooC.endo_simul(iibm, S.mlP+(1:T)));
% ⛔⛔⛔ SYNTAX FIX 2026-08-30 — THIS FILE HAD NEVER PARSED, AND ITS REPORT LOOKED LIKE A VERDICT.
% The frep() below ended in a `...` continuation and the explanatory block was inserted BETWEEN
% the continuation and its arguments. A comment line after `...` TERMINATES the continuation, so
% MATLAB failed at `Unexpected end of line` and pf_gates_auspac never ran. Its committed report was
% two days stale and read `not fire; nothing is adjudicated from this run` -- a sentence that
% parses as a soft verdict and was actually the residue of a script that could not be loaded.
% ⭐ CLAUDE.md's own warning, realised: "a gate report is not proof the gate ran". NOTHING about
% the wall's logic is changed here -- the commentary is moved ABOVE the call, which is the only
% place MATLAB allows it.
% ⭐⭐ M6 STAGE 7 STEP L1 RECOMPOSES THIS, AND THE REASON IS A REAL CONSEQUENCE OF THAT STEP.
% The mining live target used to read a single folded coefficient theta_ibm; STEP L1 UNFOLDED it
% into production's own two factors, au_ibm_cf_load (= theta_ibm_cf) and au_s_rent_m (= s_rent_m),
% via the named cash-flow object AU_CF_IBM_GAP. theta_ibm still exists -- but only in mining.mod's
% BELIEF law, which is deliberately NOT cherrypicked, so it NO LONGER REACHES THE JOINT MODEL and
% pval('theta_ibm') now errors. ⛔ THIS WALL'S PREMISE WAS INVALIDATED BY AN EDIT IN ANOTHER FILE,
% and it was caught by the COLD run_pilot probe aborting here, not by any guard.
% ⭐ THE NUMBER IS UNCHANGED, BIT FOR BIT: mining.m asserts au_ibm_cf_load*(1-au_s_rent_m) ==
% theta_ibm with `==` rather than a tolerance, and the unfold is exact in IEEE-754 (halving is
% exact and nearest(1.9898)/2 == nearest(0.9949)). The imposed long-run elasticity this wall tests
% is the PRODUCT, so writing the product is the faithful expression of the same wall.
frep('  W3d mining long-run elasticity @Q190 = %.4f vs imposed theta_ibm = %.4f — REPORTED,\n', ...
     dibm(190)/pshk, pval('au_ibm_cf_load')*(1 - pval('au_s_rent_m')));
frep('    not walled (slow EC: parity 2 needed Q346 for 5.4e-08 agreement; the transition\n');
frep('    is incomplete at Q190 by construction)\n');

% ⭐⭐⭐ W3d2 — DOES THE PERMANENT SHOCK PERMANENTLY CHANGE A TARGET'S *DRIFT*?
% This is the diagnostic W3e needs and did not have. A permanent LEVEL shock must shift a
% target's LEVEL and leave its GROWTH RATE untouched: that is nominal/real neutrality, and it
% is what makes PE revert (PE is the PV of FUTURE dTARGET, so a permanent drift change gives a
% permanent PE deviation that no discounting can remove). If the drift deviation is ~0 at Q190
% and PE still has not reverted, the fault is in PE's own recursion; if the drift deviation
% PERSISTS, the model is not neutral to this shock and W3e is reporting a real economic defect
% rather than a numerical one. ⛔ REPORTED, NOT WALLED — it is a new measurement and it must
% earn a wall before it gets one.
frep('  W3d2 does the PERMANENT shock permanently change a target''s DRIFT? (deviation in\n');
frep('  dTARGET, permanent-shock path minus control; a NEUTRAL model returns to ~0)\n');
frep('    %-12s %-13s %-13s %-13s %s\n', 'host', 'd(dTGT) Q50', 'd(dTGT) Q100', 'd(dTGT) Q190', 'Q190/Q50');
for k = 1:S.binfo.n_hosts
    it = find(strcmp(M_.endo_names, S.binfo.target{k}), 1);
    if isempty(it), continue; end
    tp = ooP.endo_simul(it, S.mlP+(1:T));
    tc = ooC.endo_simul(it, S.mlP+(1:T));
    dp = diff(tp); dc = diff(tc); dd = dp - dc;          % deviation in the DRIFT
    q = @(n) dd(min(n, numel(dd)));
    if abs(q(50)) > 0, rr = q(190)/q(50); else, rr = NaN; end
    frep('    %-12s %-13.3e %-13.3e %-13.3e %.3f\n', S.binfo.hosts{k}, q(50), q(100), q(190), rr);
end
% ⭐⭐⭐ W3d3 — DECOMPOSE THE PRICE TARGET'S DRIFT DEVIATION INTO ITS TWO FACTORS.
% AU_PQ_O = const + au_pq_ulc*(log(AU_W(-1)) - AU_PROD_TR(-1)) with au_pq_ulc = 1, so
%     d(dTARGET_PQ)  ==  d(dlog AU_W)  -  d(dAU_PROD_TR)      (+ tw*d(dAU_PQ_HAT), tw = 0.01)
% exactly. W3d2 shows the LHS grows after a permanent shock while every other host's dies.
% This says WHICH factor does it. ⛔ AU_PROD_TR is the prior suspect on two independent
% grounds: it is the ONLY object appearing in BOTH the wage law (au_w_prod_sr*diff(AU_PROD_TR))
% and AU_PQ_O, and its own no-shock drift was measured still in transition (four-window spread
% 0.45-0.55, RISING 4.8e-4 -> 9.0e-4) where every other real trend is flat to 0.00.
% ⭑ The identity is also a CONTROL: the two factors must reconstruct the total to ~1e-12, and
% if they do not then AU_PQ_O is not what this file believes it is.
frep('  W3d3 which FACTOR of the price target does it? (au_pq_ulc = 1, so the target''s\n');
frep('  drift IS d(dlog AU_W) - d(dAU_PROD_TR), up to tw*d(dAU_PQ_HAT) at tw = 0.01)\n');
frep('    %-16s %-13s %-13s %-13s %s\n', 'factor', 'Q50', 'Q100', 'Q190', 'Q190/Q50');
iW  = find(strcmp(M_.endo_names, 'AU_W'), 1);
iPT = find(strcmp(M_.endo_names, 'AU_PROD_LAB'), 1);   % ROW 11.26: the wage block's productivity object
iPO = find(strcmp(M_.endo_names, 'AU_PQ_O'), 1);
iPH = find(strcmp(M_.endo_names, 'AU_PQ_HAT'), 1);
w3d3 = struct('nm', {}, 'v', {});
if ~isempty(iW)
    dw = diff(log(ooP.endo_simul(iW, S.mlP+(1:T)))) - diff(log(ooC.endo_simul(iW, S.mlP+(1:T))));
    w3d3(end+1) = struct('nm', 'd(dlog AU_W)', 'v', dw);
end
if ~isempty(iPT)
    dp = diff(ooP.endo_simul(iPT, S.mlP+(1:T))) - diff(ooC.endo_simul(iPT, S.mlP+(1:T)));
    w3d3(end+1) = struct('nm', 'd(dAU_PROD_LAB)', 'v', dp);
end
if ~isempty(iPH)
    dh = diff(ooP.endo_simul(iPH, S.mlP+(1:T))) - diff(ooC.endo_simul(iPH, S.mlP+(1:T)));
    w3d3(end+1) = struct('nm', 'd(dAU_PQ_HAT)', 'v', dh);
end
if ~isempty(iPO)
    do_ = diff(ooP.endo_simul(iPO, S.mlP+(1:T))) - diff(ooC.endo_simul(iPO, S.mlP+(1:T)));
    w3d3(end+1) = struct('nm', 'd(dAU_PQ_O)', 'v', do_);
end
for k = 1:numel(w3d3)
    v = w3d3(k).v; q = @(n) v(min(n, numel(v)));
    if abs(q(50)) > 0, rr = q(190)/q(50); else, rr = NaN; end
    frep('    %-16s %-13.3e %-13.3e %-13.3e %.3f\n', w3d3(k).nm, q(50), q(100), q(190), rr);
end
% the identity control: d(dAU_PQ_O) must equal d(dlog AU_W) - d(dAU_PROD_TR) to machine zero
if ~isempty(iW) && ~isempty(iPT) && ~isempty(iPO)
    % ⛔ AU_PQ_O READS ITS FACTORS AT LAG -1 (consumption_joint.mod: au_pq_ulc*(log(AU_W(-1))
    % - AU_PROD_TR(-1))), so the identity holds SHIFTED BY ONE PERIOD. The first version of
    % this control differenced contemporaneously and reported 2.498e-05 -- which was MY
    % misalignment, not a property of AU_PQ_O. The control was right to fire; the defect was
    % in the control. Aligned here, and the residual is the real test.
    % ⭐ LEDGER ROW 11.14 (2026-09-13): AU_PQ_O is now log(AU_PQ_NM) - AU_PQ_NM_CYC/100, whose drift is the
    % CONSTANT au_piss_au/100 in BOTH paths, so its drift DEVIATION is identically zero and the ULC factors below
    % are reported for the wage law only. [superseded] the control asserted d(dAU_PQ_O) == d(dlog AU_W) -
    % d(dAU_PROD_TR), the ULC form's identity.
    idres = max(abs(w3d3(end).v));
    frep('    CONTROL (row 11.14 identity): max |d(dAU_PQ_O)| = %.3e -- if this is not ~0, AU_PQ_O is not\n', idres);
    frep('      log(AU_PQ_NM) - AU_PQ_NM_CYC/100 (its drift is au_piss_au/100 in both paths)\n');
end
% ⭐⭐⭐ W3d4 — WHICH TERM OF THE WAGE LAW DIVERGES? W3d3 shows d(dlog AU_W) TRIPLES between
% Q50 and Q190 while d(dAU_PROD_TR) dies, so the non-neutrality enters through the WAGE
% equation. consumption_joint.mod's wage law is
%   dlog(AU_W) = au_w_pac_L1*dlog(AU_W(-1)) + au_w_anchor*AU_PIBAR/100
%              + au_w_prod_sr*diff(AU_PROD_TR) - au_w_kappa*(AU_PV_U/100)     [LADDER ROW 4a-B3]
%              - au_w_rw_gap*diff(AU_RW_L(-1)) - au_ecm_pac_w*AU_RW_L(-1)
%              + au_wage_mspill*(diff(log(AU_IB_M)) - au_g_y/100 - AU_DLN_KM) + res_AU_W
% ⭑ THE PRIOR IS AU_RW_L, ON A MEASUREMENT ALREADY IN HAND: pf_phase2's nominal-levels table
% has AU_RW_L marching LINEARLY with a last/first step ratio of 0.95 -- a unit root. A level
% with a unit root entering at -au_ecm_pac_w gives a LINEARLY GROWING drag on wage growth,
% which is the shape W3d4's parent row actually has. ⛔ REPORTED, NOT WALLED.
frep('  W3d4 which TERM of the WAGE law diverges? (each term''s own deviation, permanent\n');
frep('  minus control; the wage law is where W3d3 localised the non-neutrality)\n');
frep('    %-22s %-13s %-13s %-13s %s\n', 'term', 'Q50', 'Q100', 'Q190', 'Q190/Q50');
% ⛔ NO LOCAL FUNCTION HERE. A local function in a MATLAB *script* has its OWN workspace and
% cannot see `frep`, the script's anonymous handle -- which is exactly how the first version of
% this block aborted the battery ("Undefined function 'frep'"). An inline loop has no scope to
% get wrong.
dev = @(i) ooP.endo_simul(i, S.mlP+(1:T)) - ooC.endo_simul(i, S.mlP+(1:T));
iRW = find(strcmp(M_.endo_names, 'AU_RW_L'), 1);
iUG = find(strcmp(M_.endo_names, 'AU_U_GAP'), 1);
iPVU = find(strcmp(M_.endo_names, 'AU_PV_U'), 1);   % LADDER ROW 4a-B3
iPB = find(strcmp(M_.endo_names, 'AU_PIBAR'), 1);
iBM = find(strcmp(M_.endo_names, 'AU_IB_M'), 1);
iKM = find(strcmp(M_.endo_names, 'AU_DLN_KM'), 1);
pv_ = @(n) M_.params(strcmp(M_.param_names, n));
w4 = {};
if ~isempty(iRW)
    w4(end+1,:) = {'AU_RW_L (the LEVEL)', dev(iRW)};
    w4(end+1,:) = {'  x -au_ecm_pac_w', -pv_('au_ecm_pac_w')*dev(iRW)};
end
if ~isempty(iPVU), w4(end+1,:) = {'  -au_w_kappa*(AU_PV_U/100)', -pv_('au_w_kappa')*dev(iPVU)/100}; end
if ~isempty(iPB), w4(end+1,:) = {'  au_w_anchor*PIBAR/100', pv_('au_w_anchor')*dev(iPB)/100}; end
if ~isempty(iBM) && ~isempty(iKM)
    mb = diff(log(ooP.endo_simul(iBM, S.mlP+(1:T)))) - diff(log(ooC.endo_simul(iBM, S.mlP+(1:T))));
    km = dev(iKM);
    w4(end+1,:) = {'  mspill bracket', pv_('au_wage_mspill')*(mb - km(2:end))};
end
for k4 = 1:size(w4,1)
    v4 = w4{k4,2};
    g50 = v4(min(50, numel(v4))); g100 = v4(min(100, numel(v4))); g190 = v4(min(190, numel(v4)));
    if abs(g50) > 0, rr4 = g190/g50; else, rr4 = NaN; end
    frep('    %-22s %-13.3e %-13.3e %-13.3e %.3f\n', w4{k4,1}, g50, g100, g190, rr4);
end
% ⭐⭐⭐ W3d5 — WHY DOES THE GAP'S FORCING GROW? AU_U_GAP = 100*(phi*AU_LFP_GAP - AU_N_LEVEL)
% and AU_LFP_GAP = rho*AU_LFP_GAP(-1) + alpha*AU_U_GAP(-1)/100, a CLOSED LOOP whose own AR root
% is rho + phi*alpha = 0.85 + 0.5*(-0.15) = 0.775 -- MEASURED from the compiled model and
% comfortably stable. ⛔ A STABLE SYSTEM'S DEVIATION CAN ONLY GROW IF ITS FORCING GROWS, and the
% forcing is AU_N_LEVEL = log(AU_N) - AU_NSTAR_L. §1.-219 imposed au_emp_scale = 1 so AU_N's
% TARGET now drifts at exactly AU_NSTAR_L's rate (4.485e-03, measured) -- and the gap STILL
% diverges. So exactly one of two things is true, and they are MUTUALLY EXCLUSIVE:
%   log(AU_N) grows while AU_NSTAR_L is flat -> the PAC host overshoots its own target
%   AU_NSTAR_L grows                         -> potential employment is itself non-neutral and
%                                               the defect is UPSTREAM, in the supply block
% ⛔ REPORTED, NOT WALLED.
frep('  W3d5 the gap''s FORCING: AU_N_LEVEL = log(AU_N) - AU_NSTAR_L, and its two halves\n');
frep('  (the U_GAP<->LFP_GAP loop root is 0.775, so a growing deviation must come from here)\n');
frep('    %-22s %-13s %-13s %-13s %s\n', 'series', 'Q50', 'Q100', 'Q190', 'Q190/Q50');
iNL = find(strcmp(M_.endo_names, 'AU_N_LEVEL'), 1);
iNS = find(strcmp(M_.endo_names, 'AU_NSTAR_L'), 1);
iNN = find(strcmp(M_.endo_names, 'AU_L_MKT'), 1);   % ROW IG5: the employment HOST is market employment (AU_N is their identity sum)
iNT = find(strcmp(M_.endo_names, 'AU_L_TARGET'), 1);
w5 = {};
if ~isempty(iNL), w5(end+1,:) = {'AU_N_LEVEL (forcing)', dev(iNL)}; end
if ~isempty(iNN), w5(end+1,:) = {'  log(AU_L_MKT)', log(ooP.endo_simul(iNN,S.mlP+(1:T))) - log(ooC.endo_simul(iNN,S.mlP+(1:T)))}; end
if ~isempty(iNS), w5(end+1,:) = {'  AU_NSTAR_L', dev(iNS)}; end
if ~isempty(iNT), w5(end+1,:) = {'  AU_L_TARGET', dev(iNT)}; end
if ~isempty(iUG), w5(end+1,:) = {'AU_U_GAP (for scale)', dev(iUG)}; end
for k5 = 1:size(w5,1)
    v5 = w5{k5,2};
    h50 = v5(min(50,numel(v5))); h100 = v5(min(100,numel(v5))); h190 = v5(min(190,numel(v5)));
    if abs(h50) > 0, r5 = h190/h50; else, r5 = NaN; end
    frep('    %-22s %-13.3e %-13.3e %-13.3e %.3f\n', w5{k5,1}, h50, h100, h190, r5);
end
% ⭐⭐⭐ W3d6 — THE EMPLOYMENT HOST, TERM BY TERM (ROW SP.C2: the host is MARKET TOTAL HOURS, AU_L_MKT; heads are its residual). W3d5 shows log(AU_N) diverging from a target
% that RETURNS to baseline (0.087) while AU_NSTAR_L is EXACTLY neutral (0.000e+00). A PAC host
% with an ECM speed of 0.5034 cannot drift away from its own target unless some OTHER term in
% it carries a growing deviation. The MCE host is
%   diff(log(AU_N)) = au_ecm_pac_l*(TARGET(-1) - log(AU_N(-1))) + au_n_pac_L1*diff(log(AU_N(-1)))
%                   + au_n_pac_L2*AU_DLN_N2 + au_n_pac_L3*AU_DLN_N2(-1)
%                   + au_l_ygap_sr*AU_YHAT_NM_DEM + au_n_dy*diff(log(AU_Q_NM))   (ROW DP5, R142: market GVA growth; was diff(log(AU_YER)))
%                   + PE_MCE_AU_N + res_AU_N
% ⭑ THE PRIOR IS AU_YHAT_NM_DEM, AND IT IS DOCUMENTED RATHER THAN GUESSED: prices.mod records
% from M5 STEP E that "AUSPAC's AU_YHAT_NM_DEM TRENDS -10.85 pp across the sample where
% production's is stationary by construction" -- a demand GAP that trends. ⚠ BUT A TREND IS NOT
% A DEVIATION: the same trend in both paths cancels. This measures the DEVIATION, which is the
% only thing that can drive the permanent-minus-control gap. ⛔ REPORTED, NOT WALLED.
frep('  W3d6 the EMPLOYMENT HOST, term by term -- which one carries a growing deviation?\n');
frep('    %-24s %-13s %-13s %-13s %s\n', 'term', 'Q50', 'Q100', 'Q190', 'Q190/Q50');
iYND = find(strcmp(M_.endo_names, 'AU_YHAT_NM_DEM'), 1);
iYER = find(strcmp(M_.endo_names, 'AU_YER'), 1);
iPEN = find(strcmp(M_.endo_names, 'PE_MCE_AU_L_MKT'), 1);   % ROW IG5
w6 = {};
if ~isempty(iNT) && ~isempty(iNN)
    ecmerr = dev(iNT) - (log(ooP.endo_simul(iNN,S.mlP+(1:T))) - log(ooC.endo_simul(iNN,S.mlP+(1:T))));
    w6(end+1,:) = {'ECM error (TGT - logN)', ecmerr};
    w6(end+1,:) = {'  x au_ecm_pac_l', pv_('au_ecm_pac_l')*ecmerr};
end
if ~isempty(iYND)
    w6(end+1,:) = {'AU_YHAT_NM_DEM', dev(iYND)};
    w6(end+1,:) = {'  x au_l_ygap_sr', pv_('au_l_ygap_sr')*dev(iYND)};
end
if ~isempty(iYER)
    dy = diff(log(ooP.endo_simul(iYER,S.mlP+(1:T)))) - diff(log(ooC.endo_simul(iYER,S.mlP+(1:T))));
    w6(end+1,:) = {'diff(log(AU_YER))', dy};
end
if ~isempty(iPEN), w6(end+1,:) = {'PE_MCE_AU_L_MKT', dev(iPEN)}; end
for k6 = 1:size(w6,1)
    v6 = w6{k6,2};
    j50 = v6(min(50,numel(v6))); j100 = v6(min(100,numel(v6))); j190 = v6(min(190,numel(v6)));
    if abs(j50) > 0, r6 = j190/j50; else, r6 = NaN; end
    frep('    %-24s %-13.3e %-13.3e %-13.3e %.3f\n', w6{k6,1}, j50, j100, j190, r6);
end
frep('    ⭑ The ECM error is the SYMPTOM (it is TARGET minus the diverging host). A term whose\n');
frep('    own deviation GROWS while the target''s dies is the CAUSE.\n');
frep('    ⭑ log(AU_N) growing while AU_NSTAR_L is flat = the PAC host overshoots its target.\n');
frep('    ⭑ AU_NSTAR_L growing = potential employment is itself non-neutral, and the defect is\n');
frep('    UPSTREAM in the supply block rather than in the employment host at all.\n');
frep('    ⭑ A term whose Q190/Q50 is >= 1 while the others die IS the non-neutrality''s route\n');
frep('    ⭑ Q190/Q50 near 0 = the drift deviation dies and the model IS neutral to this shock;\n');
frep('    near 1 = a permanent LEVEL shock is permanently changing a GROWTH RATE, which no PE\n');
frep('    recursion can revert and which W3e would then be correctly reporting as an economic\n');
frep('    defect rather than a numerical one.\n');

% ⭐⭐⭐ W3d7 — WHICH HALF OF THE GAP? W3d6 localises the employment host's non-neutrality on
% AU_YHAT_NM_DEM (Q190/Q50 = 1.277), and register §1.-220 rules that the fix is ALIGNMENT and
% never au_theta_dem (which is LOCKED at 0 by Check A, auspac/aux/check_zero_lock.py). But the
% gap is a DIFFERENCE OF TWO INDEPENDENTLY-BUILT OBJECTS,
%   AU_YHAT_NM_DEM = const + AU_Q_NM_DEM_L - au_w_qn_nm*AU_QN_NM_L
%                    - au_kappa_mqc*AU_QNM_ABS + au_w_qn_nm*AU_EPS_Q
% and nothing measured says WHICH ONE MOVES.
% ⛔ THE HISTORY ANSWER DOES NOT TRANSFER. §1.-220 measured the SAMPLE drift at -7.85 pp and
% exonerated the potential side (0.7549 %/q against au_g_qnm 0.75) -- but every g_j and g_qnm
% CONSTANT cancels in a deviation experiment, so that verdict has NO FORCE here. This measures
% the deviation split directly.
% ⚠ AND AU_NSTAR_L's EXACT NEUTRALITY IS NOT EVIDENCE FOR AU_QN_NM_L's. They are different
% objects: AU_QN_NM_L is a CES in AU_ELS_L AND log(AU_KB_NM), and capital responds to a permanent
% shock where trend employment does not.
% ⛔ REPORTED, NOT WALLED. ⚠ Inline loop, never a local function (trap 20: a local function has
% its own workspace and cannot see frep).
frep('  W3d7 WHICH HALF of AU_YHAT_NM_DEM carries the growing deviation? The gap is a\n');
frep('  DIFFERENCE of two independently-built objects, and the HISTORY verdict does NOT\n');
frep('  transfer -- every g_j / g_qnm CONSTANT cancels in a deviation experiment (§1.-220).\n');
frep('    %-32s %-13s %-13s %-13s %s\n', 'term', 'Q50', 'Q100', 'Q190', 'Q190/Q50');
iQDM = find(strcmp(M_.endo_names, 'AU_Q_NM_DEM_L'), 1);
iQNL = find(strcmp(M_.endo_names, 'AU_QN_NM_L'), 1);
iQAB = find(strcmp(M_.endo_names, 'AU_QNM_ABS'), 1);
iEPQ = find(strcmp(M_.endo_names, 'AU_EPS_Q'), 1);
w7   = {};
rec7 = zeros(1, T);
% ⭐ ROW IG2 (register 1.-539): since IG2 the gap is DERIVED from market GVA, the exact demand residual, not built from the accumulator:
% the gap = au_w_qn_nm times (log market GVA less market potential less the market add-factor).
% The add-factor AU_QADJ_NM is a varexo, identical in both runs, so its deviation
% is zero and the gap's deviation is the DEMAND half (the residual) less the POTENTIAL half. The accumulator is a REPORTING object on this
% model and au_kappa_mqc is no longer compiled; the accumulator split below runs only on a pre-IG2 model.
ig2_7 = ismember('AU_SD', M_.exo_names);
iQNM7 = find(strcmp(M_.endo_names, 'AU_Q_NM'), 1);
dlg7 = @(i) log(ooP.endo_simul(i, S.mlP+(1:T))) - log(ooC.endo_simul(i, S.mlP+(1:T)));
if ig2_7
    t7 = pv_('au_w_qn_nm')*dlg7(iQNM7);    w7(end+1,:) = {'au_w_qn_nm*log(AU_Q_NM) (DEMAND)', t7}; rec7 = rec7 + t7;
    t7 = -pv_('au_w_qn_nm')*dev(iQNL);     w7(end+1,:) = {'- au_w_qn_nm*AU_QN_NM_L (POTL)', t7};  rec7 = rec7 + t7;
else
if ~isempty(iQDM)
    t7 = dev(iQDM);                          w7(end+1,:) = {'AU_Q_NM_DEM_L (DEMAND)', t7};      rec7 = rec7 + t7;
end
if ~isempty(iQNL)
    t7 = -pv_('au_w_qn_nm')*dev(iQNL);       w7(end+1,:) = {'- au_w_qn_nm*AU_QN_NM_L (POTL)', t7}; rec7 = rec7 + t7;
end
if ~isempty(iQAB)
    t7 = -pv_('au_kappa_mqc')*dev(iQAB);     w7(end+1,:) = {'- au_kappa_mqc*AU_QNM_ABS', t7};   rec7 = rec7 + t7;
end
if ~isempty(iEPQ)
    t7 = pv_('au_w_qn_nm')*dev(iEPQ);        w7(end+1,:) = {'+ au_w_qn_nm*AU_EPS_Q', t7};       rec7 = rec7 + t7;
end
end   % ROW IG2: pre-IG2 accumulator split
if ~isempty(iYND), w7(end+1,:) = {'= AU_YHAT_NM_DEM (the gap)', dev(iYND)}; end
for k7 = 1:size(w7,1)
    v7 = w7{k7,2};
    j50 = v7(min(50,numel(v7))); j100 = v7(min(100,numel(v7))); j190 = v7(min(190,numel(v7)));
    if abs(j50) > 0, r7 = j190/j50; else, r7 = NaN; end
    frep('    %-32s %-13.3e %-13.3e %-13.3e %.3f\n', w7{k7,1}, j50, j100, j190, r7);
end
% ⭑ THE FLOW TEST. A LEVEL deviation can only GROW while its FLOW deviation is non-zero. If a
% level is still climbing at Q190 its flow has not died, and THAT is the object that never stops.
frep('    FLOWS -- a LEVEL deviation can only grow while its FLOW deviation is NON-ZERO:\n');
frep('    %-32s %-13s %-13s %-13s %s\n', 'flow', 'Q50', 'Q100', 'Q190', 'Q190/Q50');
f7 = {};
if ig2_7, f7(end+1,:) = {'au_w_qn_nm*d(log AU_Q_NM)', pv_('au_w_qn_nm')*diff(dlg7(iQNM7))};   % ROW IG2: the residual's flow
elseif ~isempty(iQDM), f7(end+1,:) = {'d(AU_Q_NM_DEM_L)', diff(dev(iQDM))}; end
if ~isempty(iQNL), f7(end+1,:) = {'au_w_qn_nm*d(AU_QN_NM_L)', pv_('au_w_qn_nm')*diff(dev(iQNL))}; end
if ~isempty(iYND), f7(end+1,:) = {'d(AU_YHAT_NM_DEM)', diff(dev(iYND))}; end
for k7 = 1:size(f7,1)
    v7 = f7{k7,2};
    j50 = v7(min(50,numel(v7))); j100 = v7(min(100,numel(v7))); j190 = v7(min(190,numel(v7)));
    if abs(j50) > 0, r7 = j190/j50; else, r7 = NaN; end
    frep('    %-32s %-13.3e %-13.3e %-13.3e %.3f\n', f7{k7,1}, j50, j100, j190, r7);
end
% ⭐⭐ CONTROL (the identity itself) plus a NEGATIVE CONTROL that must FIRE. An identity test
% designed to pass is not a control; forcing au_w_qn_nm to 1.0 proves the test HAS POWER.
if ~isempty(iYND)
    r7ok = max(abs(dev(iYND) - rec7));
    bad7 = zeros(1, T);
    if ig2_7   % ROW IG2: the same negative control on the new identity -- au_w_qn_nm forced to 1.0 on both halves
        bad7 = dlg7(iQNM7) - 1.0*dev(iQNL);
    else
    if ~isempty(iQDM), bad7 = bad7 + dev(iQDM); end
    if ~isempty(iQNL), bad7 = bad7 - 1.0*dev(iQNL); end
    if ~isempty(iEPQ), bad7 = bad7 + pv_('au_w_qn_nm')*dev(iEPQ); end
    end
    r7bad = max(abs(dev(iYND) - bad7));
    frep('    CONTROL (the identity itself): max |dev(AU_YHAT_NM_DEM) - sum of terms| = %.3e\n', r7ok);
    frep('    NEGATIVE CONTROL (au_w_qn_nm forced to 1.0): residual = %.3e -- MUST be >> the\n', r7bad);
    frep('      line above, or the identity test has no power and neither does the split.\n');
    frep('    au_theta_dem = %.1f (LOCKED, Check A / §1.-220) -- the demand EC leg is INERT here\n', pv_('au_theta_dem'));
end
frep('    ⭑ DEMAND term grows while POTENTIAL dies = the expenditure accumulator never stops,\n');
frep('    and §2A is a demand-side alignment job.\n');
frep('    ⭑ POTENTIAL term grows = the CES supply block is itself non-neutral and §2A moves\n');
frep('    UPSTREAM, which AU_NSTAR_L being exactly 0.000e+00 does NOT rule out (different object).\n');
frep('    ⭑ BOTH flows ~0 at Q190 while the LEVEL still grows = the object is misunderstood; STOP.\n');

% ⭐⭐⭐ W3d8 — WHICH DEMAND LEG NEVER STOPS? W3d7 puts the whole growing deviation on
% AU_Q_NM_DEM_L (ratio 1.259, against 0.940 and 4%% of the magnitude for the potential side), so
% the accumulator is the object. AU_Q_NM_DEM_L is a SUM OF WEIGHTED COMPONENT GROWTH DEVIATIONS.
% ⛔ AFTER A PERMANENT LEVEL SHOCK EVERY COMPONENT'S GROWTH RATE MUST RETURN TO BASELINE, so
% every leg's deviation must go to 0. A leg whose deviation does NOT die is a component whose
% GROWTH RATE has been permanently changed, and that is the defect.
% ⭑ THIS IS THE SIMULATION ANALOGUE OF §1.-220's HISTORY DECOMPOSITION (where IMPORTS dominated
% at -17.28 pp of -7.85 pp total). ⚠ The two need not agree and agreement is not assumed: the
% history measures MIS-SET CONSTANTS g_j, which CANCEL here. A leg can be the history culprit and
% innocent here, or the reverse.
% ⚠ Every g_j/100 and the g_qnm/100 re-add are CONSTANTS and cancel in the deviation, so they are
% omitted from each leg below rather than written and subtracted.
% ⛔ REPORTED, NOT WALLED. ⚠ Inline loop, never a local function (trap 20).
frep('  W3d8 WHICH DEMAND LEG never stops? AU_Q_NM_DEM_L is a SUM of weighted component growth\n');
frep('  deviations; after a PERMANENT LEVEL shock every one must die. A leg that does not is a\n');
frep('  component whose GROWTH RATE is permanently changed. (g_j and g_qnm CONSTANTS cancel.)\n');
frep('    %-34s %-13s %-13s %-13s %s\n', 'leg', 'Q50', 'Q100', 'Q190', 'Q190/Q50');
gi_ = @(n) find(strcmp(M_.endo_names, n), 1);
dlv = @(i) diff(log(ooP.endo_simul(i, S.mlP+(1:T)))) - diff(log(ooC.endo_simul(i, S.mlP+(1:T))));
lvd = @(i) dev(i);
iC_=gi_('AU_DLN_C'); iIB=gi_('AU_IB'); iIBM=gi_('AU_IB_M'); iIH=gi_('AU_IH');
iG_=gi_('AU_G');     iIG=gi_('AU_IG'); iX_=gi_('AU_X');     iM_=gi_('AU_M');
iKDW=gi_('AU_K_DW_USE'); iXRS=gi_('AU_X_RES_USE'); iXAG=gi_('AU_X_AG_USE');
iIAD=gi_('AU_IAD'); iIADE=gi_('AU_IAD_E');
% ⛔⛔ TIMING, AND I GOT IT WRONG THE FIRST TIME -- K1 FIRED (identity residual 4.163e-05
% against a flow of ~1e-06). diff(dev(X))(k) = dev(k+1) - dev(k), so element k is period
% k+1. dlv() is already a difference and lands on k+1 by construction, but a LEVEL-type
% regressor (AU_DLN_C, the three *_USE, the two absorption indices) had to be taken at
% k+1 too and I sliced it 1:T-1, which is period k. ⭑ THAT IS CHECK Y's OWN DEFECT CLASS
% -- a date misalignment inside a diagnostic -- met in a gate script Check Y does not scan.
% tr_ = contemporaneous (k+1); lg_ = lagged one period (k), for the theta_dem leg alone,
% which reads AU_YHAT_NM_DEM(-1). lg_ is x0 today and is written correctly anyway.
w8 = {}; rec8 = zeros(1, T-1); tr_ = @(v) v(2:T); lg_ = @(v) v(1:T-1);
w8(end+1,:) = {'CONSUMPTION w_c*m_cnr*dln_c', pv_('au_w_c')*pv_('au_m_cnr')*tr_(lvd(iC_))};
w8(end+1,:) = {'  rent w_c*s_crent*(dm)*K_DW_USE', pv_('au_w_c')*pv_('au_s_crent')*(pv_('au_m_crent')-pv_('au_m_cnr'))*tr_(lvd(iKDW))};
w8(end+1,:) = {'BUS INV w_ib*m_ib*(dln_ib-wm*dib_m)', pv_('au_w_ib')*pv_('au_m_ib')*(dlv(iIB)-pv_('au_w_ib_m')*dlv(iIBM))};
w8(end+1,:) = {'  mining capex w_ib*phi*w_ib_m*dib_m', pv_('au_w_ib')*pv_('au_phi_mcapex_dom')*pv_('au_w_ib_m')*dlv(iIBM)};
w8(end+1,:) = {'DWELLINGS w_ih*m_ih*dln_ih', pv_('au_w_ih')*pv_('au_m_ih')*dlv(iIH)};
w8(end+1,:) = {'GOVT CONS w_gc*m_g*dln_g', pv_('au_w_gc')*pv_('au_m_g')*dlv(iG_)};
w8(end+1,:) = {'GOVT INV w_gi*m_gi*dln_ig', pv_('au_w_gi')*pv_('au_m_gi')*dlv(iIG)};
w8(end+1,:) = {'EXPORTS w_x*m_xoth*dln_x', pv_('au_w_x')*pv_('au_m_xoth')*dlv(iX_)};
w8(end+1,:) = {'  res exp w_x*w_x_res*(dm)*X_RES_USE', pv_('au_w_x')*pv_('au_w_x_res')*(pv_('au_m_xres')-pv_('au_m_xoth'))*tr_(lvd(iXRS))};
w8(end+1,:) = {'  ag exp w_x*w_x_ag_val*(dm)*X_AG_USE', pv_('au_w_x')*pv_('au_w_x_ag_val')*(pv_('au_m_xag')-pv_('au_m_xoth'))*tr_(lvd(iXAG))};
w8(end+1,:) = {'IMPORTS -phi_msub*w_m*(dln_m-absorp)', -pv_('au_phi_msub')*pv_('au_w_m')*(dlv(iM_)-(pv_('au_w_m_ne')*tr_(lvd(iIAD))+pv_('au_w_m_e')*tr_(lvd(iIADE))))};
w8(end+1,:) = {'theta_dem leg (LOCKED at 0)', -pv_('au_theta_dem')*lg_(lvd(iYND))};
for k8 = 1:size(w8,1), rec8 = rec8 + w8{k8,2}; end
if ~isempty(iQDM), w8(end+1,:) = {'= d(AU_Q_NM_DEM_L) (the flow)', diff(dev(iQDM))}; end
for k8 = 1:size(w8,1)
    v8 = w8{k8,2};
    j50 = v8(min(50,numel(v8))); j100 = v8(min(100,numel(v8))); j190 = v8(min(190,numel(v8)));
    if abs(j50) > 0, r8 = j190/j50; else, r8 = NaN; end
    frep('    %-34s %-13.3e %-13.3e %-13.3e %.3f\n', w8{k8,1}, j50, j100, j190, r8);
end
% ⭐⭐ CONTROL plus a NEGATIVE CONTROL that must FIRE, same doctrine as W3d7: an identity test
% designed to pass is not a control. Dropping the IMPORTS leg must blow the residual up.
if ~isempty(iQDM)
    r8ok  = max(abs(diff(dev(iQDM)) - rec8));
    kimp = find(strncmp(w8(:,1), 'IMPORTS', 7), 1);   % ⛔ BY NAME, never a hardcoded index
    assert(~isempty(kimp), 'W3d8: IMPORTS leg not found -- the negative control has no subject');
    r8bad = max(abs(diff(dev(iQDM)) - (rec8 - w8{kimp,2})));
    frep('    CONTROL (the identity itself): max |d(dev AU_Q_NM_DEM_L) - sum of legs| = %.3e\n', r8ok);
    frep('    NEGATIVE CONTROL (IMPORTS leg dropped): residual = %.3e -- MUST be >> the line\n', r8bad);
    frep('      above, or the leg decomposition has no power.\n');
end
frep('    ⭑ A leg whose Q190 is at the solver floor has DIED and is innocent. The leg still\n');
frep('    carrying magnitude at Q190 is the component whose growth rate never returned.\n');
frep('    ⚠ The history culprit (IMPORTS, -17.28 pp, §1.-220) need NOT be the culprit here:\n');
frep('    the history measures MIS-SET CONSTANTS g_j, and every constant CANCELS in a deviation.\n');

% ⭐⭐⭐ W3d9 — WHY DOES POTENTIAL ABSORB ONLY 4%%? W3d7 measures a permanent shock raising the
% demand aggregate by 1.539e-03 and the potential term by 6.190e-05. A gap that PARKS non-zero is
% a PERMANENT forcing on the employment host, which is W3d6's exact standoff, and in the long run
% potential should absorb essentially ALL of a permanent demand increase. AU_QN_NM_L is
%   au_ces_gamma_l + AU_ELS_L
%   + (s/(s-1))*log( a*exp(((s-1)/s)*(log(AU_KB_NM) - AU_ELS_L)) + (1-a) )
%   + au_kappa_xq*((1 - au_chi_wdrcap)*AU_WDR_DD + au_chi_wdrcap*AU_WDR_CAP)
% so it has exactly THREE channels: labour, sectoral CAPITAL, and world-demand capacity.
% ⛔ THE CES IS NONLINEAR, SO THERE IS NO ADDITIVE DECOMPOSITION. This attributes by
% COUNTERFACTUAL: recompute potential with ONE input on its permanent path and the others held at
% their CONTROL path. The three need not sum to the total and the shortfall is reported as an
% INTERACTION term rather than asserted to be zero.
% ⚠ AU_NSTAR_L being exactly 0.000e+00 is NOT evidence about any of these -- different object.
% ⛔ REPORTED, NOT WALLED. ⚠ Inline loop, never a local function (trap 20).
frep('  W3d9 WHY does POTENTIAL absorb only 4%% of a permanent demand increase? AU_QN_NM_L has\n');
frep('  THREE channels: labour, sectoral CAPITAL, world-demand capacity. The CES is NONLINEAR,\n');
frep('  so this attributes by COUNTERFACTUAL (one input permanent, the rest at control).\n');
frep('    %-34s %-13s %-13s %-13s %s\n', 'channel', 'Q50', 'Q100', 'Q190', 'Q190/Q50');
iELS = gi_('AU_ELS_L'); iKBN = gi_('AU_KB_NM'); iWDC = gi_('AU_WDR_CAP'); iWDD = gi_('AU_WDR_DD');
sg_ = pv_('au_ces_sigma'); al_ = pv_('au_ces_alpha');
kx_ = pv_('au_kappa_xq');  cw_ = pv_('au_chi_wdrcap');
k0_ = 0; if any(strcmp(M_.param_names, 'au_ces_kl0_nm')), k0_ = pv_('au_ces_kl0_nm'); end   % ROW 11.27: the normalised sector CES
rng9 = S.mlP+(1:T);
elsP = ooP.endo_simul(iELS,rng9); elsC = ooC.endo_simul(iELS,rng9);
kbnP = log(ooP.endo_simul(iKBN,rng9)); kbnC = log(ooC.endo_simul(iKBN,rng9));
wdcP = ooP.endo_simul(iWDC,rng9); wdcC = ooC.endo_simul(iWDC,rng9);
wddP = ooP.endo_simul(iWDD,rng9); wddC = ooC.endo_simul(iWDD,rng9);
ces9 = @(e,k,wd,wc) e + (sg_/(sg_-1))*log( al_*exp(((sg_-1)/sg_)*(k - e - k0_)) + (1-al_) ) ...
                      + kx_*((1-cw_)*wd + cw_*wc);
base9 = ces9(elsC,kbnC,wddC,wdcC);
w9 = {};
w9(end+1,:) = {'LABOUR only (AU_ELS_L)',      ces9(elsP,kbnC,wddC,wdcC) - base9};
w9(end+1,:) = {'CAPITAL only (log AU_KB_NM)', ces9(elsC,kbnP,wddC,wdcC) - base9};
w9(end+1,:) = {'WORLD CAP only (AU_WDR_*)',   ces9(elsC,kbnC,wddP,wdcP) - base9};
sum9 = w9{1,2} + w9{2,2} + w9{3,2};
tot9 = ces9(elsP,kbnP,wddP,wdcP) - base9;
w9(end+1,:) = {'  INTERACTION (nonlinear)', tot9 - sum9};
w9(end+1,:) = {'= AU_QN_NM_L (reconstructed)', tot9};
if ~isempty(iQNL), w9(end+1,:) = {'= AU_QN_NM_L (from the solve)', dev(iQNL)}; end
w9(end+1,:) = {'RAW dev(AU_ELS_L)',       elsP - elsC};
w9(end+1,:) = {'RAW dev(log AU_KB_NM)',   kbnP - kbnC};
w9(end+1,:) = {'RAW dev(AU_WDR_CAP)',     wdcP - wdcC};
% ⛔⛔ AU_KB_NM ACCUMULATES FROM AU_IB_NM (supply.mod:464), NOT AU_IB. I compared capital to
% AU_IB first and nearly published a 50x "broken accumulation chain" off it -- AU_IB carries
% MINING capex, which is exactly what a commodity shock moves most. The comparable object is
% AU_IB_NM, and AU_IB / AU_IB_M are kept beside it so the composition is VISIBLE rather than
% assumed. Long run K* = I_NM/delta, so dev(log AU_KB_NM) must equal dev(log AU_IB_NM).
iIBN = gi_('AU_IB_NM');
if ~isempty(iIBN), w9(end+1,:) = {'RAW dev(log AU_IB_NM) <- accumulates', log(ooP.endo_simul(iIBN,rng9)) - log(ooC.endo_simul(iIBN,rng9))}; end
if ~isempty(iIB),  w9(end+1,:) = {'RAW dev(log AU_IB) total for scale', log(ooP.endo_simul(iIB,rng9))  - log(ooC.endo_simul(iIB,rng9))}; end
if ~isempty(iIBM), w9(end+1,:) = {'RAW dev(log AU_IB_M) mining', log(ooP.endo_simul(iIBM,rng9)) - log(ooC.endo_simul(iIBM,rng9))}; end
if ~isempty(iQDM), w9(end+1,:) = {'RAW dev(AU_Q_NM_DEM_L) target', dev(iQDM)}; end
for k9 = 1:size(w9,1)
    v9 = w9{k9,2};
    j50 = v9(min(50,numel(v9))); j100 = v9(min(100,numel(v9))); j190 = v9(min(190,numel(v9)));
    if abs(j50) > 0, r9 = j190/j50; else, r9 = NaN; end
    frep('    %-34s %-13.3e %-13.3e %-13.3e %.3f\n', w9{k9,1}, j50, j100, j190, r9);
end
% ⭐⭐ CONTROL plus a NEGATIVE CONTROL that must FIRE. The reconstruction must reproduce the
% solve's own AU_QN_NM_L; and a deliberately wrong CES share must break it.
if ~isempty(iQNL)
    r9ok  = max(abs(tot9 - dev(iQNL)));
    bad9  = @(e,k,wd,wc) e + (sg_/(sg_-1))*log( 0.5*exp(((sg_-1)/sg_)*(k - e)) + 0.5 ) ...
                           + kx_*((1-cw_)*wd + cw_*wc);
    r9bad = max(abs((bad9(elsP,kbnP,wddP,wdcP) - bad9(elsC,kbnC,wddC,wdcC)) - dev(iQNL)));
    frep('    CONTROL (CES reconstruction): max |recon - dev(AU_QN_NM_L)| = %.3e\n', r9ok);
    frep('    NEGATIVE CONTROL (au_ces_alpha forced to 0.5): residual = %.3e -- MUST be >> the\n', r9bad);
    frep('      line above, or the reconstruction is not reading the CES at all.\n');
    frep('    au_ces_alpha = %.4f  au_ces_sigma = %.4f  au_kappa_xq = %.4f  au_chi_wdrcap = %.1f\n', al_, sg_, kx_, cw_);
end
frep('    ⭑ CAPITAL flat while demand parks 1.5e-03 = the accumulation chain does not transmit,\n');
frep('    and §2A moves to investment -> AU_KB_NM -> AU_QN_NM_L rather than to the demand block.\n');
frep('    ⭑ CAPITAL rising but potential still short = the CES ELASTICITY is the binding term.\n');
frep('    ⭑ ALL THREE flat = potential is exogenous to demand BY CONSTRUCTION, which is a\n');
frep('    SPECIFICATION verdict and not a coefficient one.\n');

% ⚖ W3E-R (W3E-R (register 1.-641, R109)): W3e certifies NEUTRALITY -- each PAC host's TARGET-GROWTH deviation dg under the
% permanent shock decays -- on fixed calendar windows of a T* solve whose witness T*+60 must agree to 1 %. The
% pre-W3E-R speed ratio is kept below as a REPORTED line. Inline loops only: a script-local function cannot see frep.
assert(W3R_TW == W3R_T + 60 && W3R_TW <= 2*T && W3R_W(3,2) <= W3R_T - 40 && mod(W3R_T - T, 60) == 0, ...
       'pf_gates_auspac: W3E-R geometry');
frep('  LEGACY speed ratio (REPORTED since W3E-R; the pre-W3E-R wall was 5e-2 for ec >= 0.05) at T = %d:\n', T);
w3h = S.binfo.hosts; w3n = S.binfo.n_hosts; w3leg = nan(2, w3n); w3ec = nan(1, w3n);
for w3k = 1:w3n
    w3ec(w3k) = M_.params(strcmp(M_.param_names, S.binfo.ec{w3k}));
    w3jm = find(strcmp(pen, ['PE_MCE_' w3h{w3k}]), 1);
    assert(~isempty(w3jm), 'pf_gates_auspac: no PE state matches host %s', w3h{w3k});
    w3dp = ooP.endo_simul(S.a.ipe(w3jm), S.mlP+(1:T)) - ooC.endo_simul(S.a.ipe(w3jm), S.mlP+(1:T));
    if max(abs(w3dp)) >= 1e-8, w3leg(1, w3k) = mean(abs(w3dp(Wrev))) / max(abs(w3dp)); end
end
% the T* and witness solves: controls GROWN in 60-q steps (W1's chain-B device), permanents warm from them
w3ok = true; w3sol = cell(0, 3); w3C = ooC.endo_simul; w3Tc = T; w3s26 = {};   % R287: w3s26 = the truncation control's permanent at T* - 60
for w3T = (T+60):60:W3R_TW
    w3b = S.fullb; w3b.guess = pf_grow_continue(w3C, S.mlP, w3Tc, w3T, S.a.mldP);
    [w3oc, w3d] = pf_solve_auspac(w3T, S.a, w3b); w3C = w3oc.endo_simul; w3Tc = w3T; w3ok = w3ok && w3d.relres < 1e-10;
    if any(w3T == [W3R_T W3R_TW])
        w3b = S.fullb; w3b.guess = w3C;
        [w3op, w3d] = pf_solve_auspac(w3T, aP, w3b); w3ok = w3ok && w3d.relres < 1e-10;
        w3sol(end+1, :) = {w3T, w3C, w3op.endo_simul}; %#ok<AGROW>
    end
    if w3T == W3R_T - 60   % ⚖ R287: the in-gate truncation control -- the permanent at T* - 60, warm from the grown control
        w3b = S.fullb; w3b.guess = w3C;
        [w3op, w3d] = pf_solve_auspac(w3T, aP, w3b); w3ok = w3ok && w3d.relres < 1e-10;
        w3s26 = {w3T, w3C, w3op.endo_simul};
    end
end
assert(~isempty(w3s26), 'pf_gates_auspac R287: the T* - 60 truncation control was not solved');
% ⚖ R365 (register §1.-1059, R371/R372 §1.-1061): THE PLANTED TERMINAL-WEDGE CONTROL. With RV1.3's fixed-point UIP-PV terminal the solves are ~140x less
% horizon-dependent, so the T* - 60 truncation control (R287) can no longer show the witness failing (3.45e-4 against its 2e-2 bar,
% register §1.-1052). The control is restated on the defect itself: the T* PERMANENT re-solved with the record's 0 pin on the UIP PV
% (opt.uip_pin0, the contaminated terminal), the control path left on the fixed point, so permanent-minus-control carries the wedge;
% ⚖ R407 (register §1.-1129; R394's change, §1.-1098, re-taken on the FWVL1 record): the wall is TIGHTENED to 3e-3, witness and plant alike: the plant, divided by
% AU_HH_COR's E(M), read 9.64e-03 < 1e-2 on FWVL1, so at 1e-2 the wall would MISS the defect. [superseded 1e-2]
% the same v2 statistic against the T* solve must FIRE at the WALL's OWN bar (>= 3e-3, R371/R407: a negative control shows the wall
% fires on a known defect, so its floor IS the wall's tolerance, not a second number -- C-H12's doctrine). The truncation control stays, REPORTED.
w3b = S.fullb; w3b.guess = w3sol{1, 3}; w3b.uip_pin0 = true;
[w3opz, w3d] = pf_solve_auspac(W3R_T, aP, w3b); w3ok = w3ok && w3d.relres < 1e-10;
w3pz = {W3R_T, w3sol{1, 2}, w3opz.endo_simul};
% ⚖ R410 (register §1.-1132; research/model_build/programmes/rba_exchange_rate_2026-11-05/PREREG_RX1.md Addendum A): A SECOND PLANTED TERMINAL DEFECT, the same
% class: row 7.5(i)'s superseded lead-auxiliary terminal 'flat', seeded from the T* CONTROL (the pre-7.5(i) gate's warm start; 7.5(i): "a permanent shock
% seeded from the no-shock path kept the no-shock policy gap", L86A W3e 0.387). The planted control FIRES iff the larger plant >= 3e-3, the wall's own bar
% (C-H12/R371/R407, unchanged). WHY: with one real exchange rate (row RX1) the UIP-PV plant reverts with the gap and read 1.27e-03 (the record 9.64e-03).
% A plant-2 solve that does not converge is REPORTED and does not void the gate's other legs; the control then rests on plant 1.
w3b = S.fullb; w3b.guess = w3sol{1, 2}; w3b.leadterm = 'flat';
[w3opf, w3d] = pf_solve_auspac(W3R_T, aP, w3b); w3pfs = w3d.relres < 1e-10;
w3pf = {W3R_T, w3sol{1, 2}, w3opf.endo_simul};
% NC-R, the data-path negative control: a REAL permanent growth change in the commodity trend (+2.5e-4 every quarter)
w3aR = aP; w3aR.Xall(1:end, ipc) = w3aR.Xall(1:end, ipc) + 2.5e-4;
w3b = S.fullb; w3b.guess = w3sol{1, 3};
[w3or, w3d] = pf_solve_auspac(W3R_T, w3aR, w3b); w3ok = w3ok && w3d.relres < 1e-10;
w3sol(end+1, :) = {W3R_T, w3sol{1, 2}, w3or.endo_simul};          % rows: 1 = T*, 2 = witness, 3 = NC-R
w3E = nan(3, w3n, 3); w3rho = nan(3, w3n, 2); w3dust = false(3, w3n); w3c = nan(3, w3n); w3G = cell(1, w3n); w3LV = w3G;
for w3s = 1:3
    w3Ts = w3sol{w3s, 1};
    for w3k = 1:w3n
        w3it = find(strcmp(M_.endo_names, S.binfo.target{w3k}), 1);
        assert(~isempty(w3it), 'pf_gates_auspac: target %s', S.binfo.target{w3k});
        w3dv = w3sol{w3s, 3}(w3it, S.mlP+(1:w3Ts)) - w3sol{w3s, 2}(w3it, S.mlP+(1:w3Ts));
        w3g = [w3dv(1), diff(w3dv)];
        if w3s == 1, w3G{w3k} = w3g; w3LV{w3k} = w3dv; end
        w3pk = max(abs(w3g(1:W3R_W(3,2)))); w3M = zeros(1, 3);
        for w3w = 1:3
            w3E(w3s, w3k, w3w) = max(abs(w3g(W3R_W(w3w,1):W3R_W(3,2))));
            w3M(w3w) = mean(w3g(W3R_W(w3w,1):W3R_W(w3w,2)));
        end
        w3rho(w3s, w3k, :) = [w3E(w3s,w3k,2)/w3E(w3s,w3k,1), w3E(w3s,w3k,3)/w3E(w3s,w3k,2)].^(1/W3R_DW);
        w3dust(w3s, w3k) = w3pk < 1e-10 || w3E(w3s,w3k,2) <= 1e-6*w3pk || w3E(w3s,w3k,3) < 1e-12;
        w3den = w3M(1) + w3M(3) - 2*w3M(2);
        if numel(unique(sign(w3M))) == 1 && abs(w3den) >= 1e-3*abs(w3M(1))
            w3c(w3s, w3k) = (w3M(1)*w3M(3) - w3M(2)^2) / w3den;           % N2, the Aitken limit (REPORTED)
        end
        if w3s == 1
            w3jm = find(strcmp(pen, ['PE_MCE_' w3h{w3k}]), 1);
            w3dp = w3sol{1,3}(S.a.ipe(w3jm), S.mlP+(1:w3Ts)) - w3sol{1,2}(S.a.ipe(w3jm), S.mlP+(1:w3Ts));
            if max(abs(w3dp)) >= 1e-8, w3leg(2, w3k) = mean(abs(w3dp(Wrev))) / max(abs(w3dp)); end
        end
    end
end
for w3k = 1:w3n
    frep('    %-12s ec %.4f legacy speed ratio (REPORTED) T=%d %.3e | T*=%d %.3e\n', w3h{w3k}, w3ec(w3k), T, w3leg(1,w3k), W3R_T, w3leg(2,w3k));
end
frep('  W3E-R NEUTRALITY: dg of each PAC host''s TARGET, permanent minus control; windows M=Q%d-%d L1=Q%d-%d L2=Q%d-%d;\n', W3R_W');
frep('  W3E-R T* %d, witness %d; PASS iff max(rho1,rho2) <= %.5f (half-life %.0f q; ruling R109); over it and under %.3f WARN, which does not fail the wall; FAIL at or over %.3f (ruling R462)\n', ...
     W3R_T, W3R_TW, W3R_RHO, log(0.5)/log(W3R_RHO), W3R_FAIL, W3R_FAIL);
w3floor = W3R_FLOOR_REL*pshk;
frep('  W3E-R MATERIALITY FLOOR (ruling R492): a host at or over %.3f FAILS only if E(L2) >= %.3e a quarter (%.0e of the shock %.4f); under it SMALL, which does not fail the wall\n', W3R_FAIL, w3floor, W3R_FLOOR_REL, pshk);
w3e = w3ok; w3inv = 0; w3invok = true; w3warn = {}; w3small = {}; w3abs = 0;   % R493: w3abs = the witness's largest ABSOLUTE move
for w3k = 1:w3n
    if w3dust(1,w3k) ~= w3dust(2,w3k), w3invok = false; end
    if ~w3dust(1,w3k) && ~w3dust(2,w3k)
        % ⚖ R287 (register §1.-923): v2 -- the move as a fraction of the host's PEAK envelope E_T*(M). [superseded 2026-10-19, R287] v1:
        % max(abs(squeeze(w3E(2,w3k,:) - w3E(1,w3k,:))) ./ squeeze(w3E(2,w3k,:))), each window against itself.
        w3inv = max(w3inv, max(abs(squeeze(w3E(2,w3k,:) - w3E(1,w3k,:)))) / w3E(1,w3k,1));
        w3abs = max(w3abs, max(abs(squeeze(w3E(2,w3k,:) - w3E(1,w3k,:)))));
    end
    if isnan(w3c(1,w3k)), w3n2 = 'ill-conditioned'; else, w3n2 = sprintf('%.3f', w3c(1,w3k)/w3E(1,w3k,3)); end
    if w3dust(1,w3k)
        w3v = 'DUST (converged)';
    else
        % ⚖ R462: three-way. [superseded 2026-11-21, R462] w3ok1 = max(rho) <= W3R_RHO, PASS or FAIL: every host over R109's bar failed the wall.
        % ⚖ R492: four-way. [superseded 2026-11-29, R492] w3ok1 = w3mx < W3R_FAIL: every host at or over 0.999 failed the wall, whatever its size.
        w3mx = max(w3rho(1,w3k,:)); w3sm = w3mx >= W3R_FAIL && w3E(1,w3k,3) < w3floor;   % a NaN rate is neither < the threshold nor SMALL: FAIL
        w3ok1 = w3mx < W3R_FAIL || w3sm; w3e = w3e && w3ok1;
        if w3mx <= W3R_RHO, w3v = 'PASS'; elseif w3mx < W3R_FAIL, w3v = 'WARN'; w3warn{end+1} = sprintf('%s %.5f', w3h{w3k}, w3mx); %#ok<AGROW>
        elseif w3sm, w3v = 'SMALL'; w3small{end+1} = sprintf('%s %.5f E(L2) %.2e', w3h{w3k}, w3mx, w3E(1,w3k,3)); %#ok<AGROW>
        else, w3v = 'FAIL'; end
    end
    frep('    %-12s ec %.4f rho1 %.5f rho2 %.5f E(M) %.3e E(L1) %.3e E(L2) %.3e N2 c/E(L2) %-15s %s\n', ...
         w3h{w3k}, w3ec(w3k), w3rho(1,w3k,1), w3rho(1,w3k,2), w3E(1,w3k,1), w3E(1,w3k,2), w3E(1,w3k,3), w3n2, w3v);
    % ROW LS1 (register §1.-921): the witness PER HOST, so a W3e failure names its host (R283's examination needed it on every run)
    frep('      witness %-12s dust %d/%d  E(T*) %.3e %.3e %.3e  E(T*+60) %.3e %.3e %.3e  rel move %.3e  v2 %.3e\n', w3h{w3k}, w3dust(1,w3k), w3dust(2,w3k), ...
         squeeze(w3E(1,w3k,:)), squeeze(w3E(2,w3k,:)), max(abs(squeeze(w3E(2,w3k,:) - w3E(1,w3k,:))) ./ squeeze(w3E(2,w3k,:))), ...
         max(abs(squeeze(w3E(2,w3k,:) - w3E(1,w3k,:)))) / w3E(1,w3k,1));   % rel move = v1 (REPORTED), v2 = the wall's statistic (R287)
end
% R452: the witness's verdict is taken BELOW, after the planted wedges are read (its bar is half the larger plant). [superseded 2026-11-18, R452] here: w3inv < 3e-3 (R407)
% ⚖ R287: the truncation control -- v2 between T* - 60 and T* must FIRE (>= 2e-2), or the witness cannot see the case it exists for
w3tc = 0;
for w3k = 1:w3n
    if w3dust(1,w3k), continue, end
    w3it = find(strcmp(M_.endo_names, S.binfo.target{w3k}), 1);
    w3dv = w3s26{3}(w3it, S.mlP+(1:w3s26{1})) - w3s26{2}(w3it, S.mlP+(1:w3s26{1})); w3g = [w3dv(1), diff(w3dv)];
    w3E26 = arrayfun(@(w) max(abs(w3g(W3R_W(w,1):W3R_W(3,2)))), 1:3);
    w3tc = max(w3tc, max(abs(squeeze(w3E(1,w3k,:))' - w3E26)) / w3E26(1));
end
w3tcok = w3tc >= 2e-2;   % R365: REPORTED (the wall's control is the planted wedge below)
w3pc = 0;
for w3k = 1:w3n
    if w3dust(1,w3k), continue, end
    w3it = find(strcmp(M_.endo_names, S.binfo.target{w3k}), 1);
    w3dv = w3pz{3}(w3it, S.mlP+(1:w3pz{1})) - w3pz{2}(w3it, S.mlP+(1:w3pz{1})); w3g = [w3dv(1), diff(w3dv)];
    w3Epz = arrayfun(@(w) max(abs(w3g(W3R_W(w,1):W3R_W(3,2)))), 1:3);
    w3pc = max(w3pc, max(abs(squeeze(w3E(1,w3k,:))' - w3Epz)) / w3E(1,w3k,1));
end
w3pcf = NaN;   % R410: plant 2, the 'flat' lead terminal seeded from the control
if w3pfs
    w3pcf = 0;
    for w3k = 1:w3n
        if w3dust(1,w3k), continue, end
        w3it = find(strcmp(M_.endo_names, S.binfo.target{w3k}), 1);
        w3dv = w3pf{3}(w3it, S.mlP+(1:w3pf{1})) - w3pf{2}(w3it, S.mlP+(1:w3pf{1})); w3g = [w3dv(1), diff(w3dv)];
        w3Epf = arrayfun(@(w) max(abs(w3g(W3R_W(w,1):W3R_W(3,2)))), 1:3);
        w3pcf = max(w3pcf, max(abs(squeeze(w3E(1,w3k,:))' - w3Epf)) / w3E(1,w3k,1));
    end
end
w3pcok = max(w3pc, w3pcf) >= 3e-3;   % R371/R407: the plant's floor, UNCHANGED by R452; R410: either plant (max ignores a NaN plant 2)
% ⚖ R452 (register §1.-1186; the principal, 2026-11-18: "change the witness wall to be less strict"): the witness is INVARIANT iff its v2 is below HALF THE LARGER
% PLANTED WEDGE'S OWN v2 IN THIS RUN, capped at R109's 1e-2. [superseded 2026-11-18, R452] the fixed 3e-3 (R407). WHY THIS FORM: the witness and the plants are the
% same statistic over the same normaliser (each host's peak envelope E(M)), so the witness is read against a defect of KNOWN size in the same solve, not against a
% number taken on an earlier model. A row that makes a host settle sooner shrinks E(M) and raises witness and plant alike (programme A3: the witness's numerator
% moved 5.5e-08 to 6.8e-08 while its reading went 2.88e-03 to 3.51e-03). The bar TIGHTENS when the plant is weak (a plant at its floor gives 1.5e-3) and cannot
% pass R109's 1 %. The plant's floor above still has to hold on its own fixed number, so the control cannot pass by scaling.
frep('  W3E-R WARN (R462: over R109''s bar %.5f and under %.3f -- decaying, with a half-life over %.0f quarters; DISCLOSED, does not fail the wall): %d host(s) %s\n', ...
     W3R_RHO, W3R_FAIL, log(0.5)/log(W3R_RHO), numel(w3warn), strjoin(w3warn, ', '));
frep('  W3E-R SMALL (R492: at or over %.3f with E(L2) under the floor %.3e a quarter; DISCLOSED, does not fail the wall): %d host(s) %s\n', W3R_FAIL, w3floor, numel(w3small), strjoin(w3small, ', '));
w3bar = min(1e-2, max(w3pc, w3pcf) / 2);
% ⚖ R493 (the principal, 2026-11-29, register §1.-1221: "yes, apply the floor to the witness"): the witness is also INVARIANT when its largest ABSOLUTE move, any host,
% any window, is under R492's materiality floor, whatever its share of the host's peak envelope. [superseded 2026-11-29, R493] w3inv < w3bar alone. WHY: v2 is a share
% of envelopes of the order of 1e-05 a quarter, so 2e-03 of one is a move of 1e-08; the floor is the size below which the wall does not read a host at all. The planted
% wedge's own floor (3e-3, R371/R407) is unchanged, and a dust mismatch between the two horizons still fails.
w3invok = w3invok && (w3inv < w3bar || w3abs < w3floor);
if w3pfs, w3pft = sprintf('v2 %.2e', w3pcf); else, w3pft = 'NOT SOLVED (relres >= 1e-10)'; end
frep('  W3E-R WITNESS-NEG (R365) PLANTED terminal wedge 1 (UIP-PV 0 pin in the T* permanent) vs T*: v2 %.2e | wedge 2 (R410: lead terminal ''flat'' seeded from the control) %s -- max >= 3e-3 (the plant''s floor, R371/R407): %s\n', w3pc, w3pft, strrep(strrep(char(string(w3pcok)), 'true', 'FIRES'), 'false', 'DOES NOT FIRE'));
frep('  W3E-R truncation control (R287; REPORTED since R365) T* - 60 vs T*: v2 %.2e >= 2e-2 -- %s\n', w3tc, strrep(strrep(char(string(w3tcok)), 'true', 'FIRES'), 'false', 'DOES NOT FIRE'));
frep('  W3E-R WITNESS (v2, R287: the move as a fraction of each host''s PEAK envelope) T* vs T*+60: %.2e (bar %.2e = min(1e-2, half the larger planted wedge), R452); largest absolute move %.2e a quarter against the floor %.2e (R493) -- %s\n', w3inv, w3bar, w3abs, w3floor, ...
     strrep(strrep(char(string(w3invok)), 'true', 'INVARIANT'), 'false', 'NOT INVARIANT, VOID'));
w3kb = find(strcmp(w3h, 'AU_IB_M'), 1); w3iel = find(strcmp(M_.endo_names, 'AU_ELS_L'), 1);
w3del = max(abs(w3sol{1,3}(w3iel, S.mlP+(1:W3R_T)) - w3sol{1,2}(w3iel, S.mlP+(1:W3R_T))));
w3gk = w3G{w3kb}; w3lk = w3LV{w3kb};
% ⚖ R285 (register §1.-922, PREREG_K5_AUD.md): K5 RE-DERIVED for a target that may read the real A$ commodity price (SP.H5). [superseded 2026-10-19,
% R285] K5 measured the root of AU_IB_M's target directly against 1 - au_lambda_pcom, which assumes the target is the commodity component ALONE.
w3cf = pval('au_ibm_cf_load')*(1 - pval('au_s_rent_m')); w3dvx = @(nm) w3sol{1,3}(strcmp(M_.endo_names, nm), S.mlP+(1:W3R_T)) - w3sol{1,2}(strcmp(M_.endo_names, nm), S.mlP+(1:W3R_T));
w3aud = any(strcmp(M_.endo_names, 'AU_PCOM_AUD_L'));
w3cP = w3cf*w3dvx('AU_PCOM_L'); w3cS = 0*w3cP; if w3aud, w3cS = w3cf*(w3dvx('AU_S_GAP') + w3dvx('AU_S_BAR'))/100; end   % R368: the TOTAL real rate
w3rec = w3cP + w3cS; w3sc = max(abs(w3lk));
w3k5a = max(abs(w3lk - w3rec)) <= 1e-10*w3sc;                                      % K5a: the target IS the formula's reconstruction
w3k5an = ~w3aud || max(abs(w3lk - w3cP)) > 1e-6*w3sc;                                % K5a-neg (A$ only): dropping the FX term breaks it
w3kn = find(strcmp(w3h, 'AU_IB_NM'), 1); w3k5ai = max(abs(w3LV{w3kn} - w3rec)) > 1e-6*w3sc;   % K5a-idx: another host's target does not match
w3gP = [w3cP(1), diff(w3cP)];
w3r5 = (max(abs(w3gP(56:60))) / max(abs(w3gP(21:60))))^(1/35);                       % K5b: the commodity component's root
w3k5 = w3k5a && w3k5an && w3k5ai && abs(w3r5 - (1 - pval('au_lambda_pcom'))) <= 1e-3 && w3del < 1e-12;
frep('  W3E-R K5a target = reconstruction %.1e (rel) -- %s | K5a-neg (A$ term dropped) %s | K5a-idx (AU_IB_NM) %s\n', max(abs(w3lk - w3rec))/w3sc, ...
     strrep(strrep(char(string(w3k5a)), 'true', 'PASS'), 'false', 'FAILS'), ternary_s(w3aud, w3k5an, 'FIRES', 'DOES NOT FIRE', 'n/a (no A$ term)'), ...
     strrep(strrep(char(string(w3k5ai)), 'true', 'FIRES'), 'false', 'DOES NOT FIRE'));
% ⚖ R473 (register §1.-1206, the principal 2026-11-25: "Ok"): the level-fed control reads the US$ COMMODITY COMPONENT (w3cP), a level by
% construction, not the whole target (w3lk). [superseded] w3lk: since row EM the target's A$ term (S_GAP + S_BAR, R368) falls back as the
% spread integral appreciates the real exchange rate, so the whole target is no longer flat (EMC1: root 0.99797, record 0.99974) and the
% control tested the model, not the instrument.
w3r5n = (max(abs(w3cP(56:60))) / max(abs(w3cP(21:60))))^(1/35); w3k5n = w3r5n > 0.999;
frep('  W3E-R K5 known root (commodity component of AU_IB_M''s target) %.5f vs %.5f (max|dev AU_ELS_L| %.1e) -- %s | level-fed (arithmetic sanity) %.5f -- %s\n', ...
     w3r5, 1 - pval('au_lambda_pcom'), w3del, strrep(strrep(char(string(w3k5)), 'true', 'PASS'), 'false', 'FAILS'), ...
     w3r5n, strrep(strrep(char(string(w3k5n)), 'true', 'FIRES'), 'false', 'DOES NOT FIRE'));
w3sc = 0; w3nf = 0;
for w3k = 1:w3n
    if w3dust(1,w3k), continue; end
    w3sc = w3sc + 1; w3gs = w3G{w3k} + 20*w3E(1,w3k,2)*sign(w3G{w3k}(W3R_W(3,2))); w3Es = zeros(1,3);
    for w3w = 1:3, w3Es(w3w) = max(abs(w3gs(W3R_W(w3w,1):W3R_W(3,2)))); end
    w3nf = w3nf + (max([w3Es(2)/w3Es(1), w3Es(3)/w3Es(2)].^(1/W3R_DW)) > W3R_RHO);
end
w3nc4 = w3sc > 0 && w3nf == w3sc;
frep('  W3E-R NC4 (arithmetic sanity) synthetic permanent component: %d of %d scored hosts FAIL -- %s\n', w3nf, w3sc, ...
     strrep(strrep(char(string(w3nc4)), 'true', 'FIRES'), 'false', 'DOES NOT FIRE'));
w3ncr = max(w3rho(3,w3kb,:)) >= 0.999 && w3E(3,w3kb,3) >= w3floor;   % R492: on rate AND size, so the floor cannot swallow this growth change
frep('  W3E-R NC-R (a real permanent commodity-trend growth change, +2.5e-4/q): AU_IB_M max rho %.5f >= 0.999 and E(L2) %.2e >= the floor (R492) -- %s; N2 c %.3e\n', ...
     max(w3rho(3,w3kb,:)), w3E(3,w3kb,3), strrep(strrep(char(string(w3ncr)), 'true', 'FIRES'), 'false', 'DOES NOT FIRE'), w3c(3,w3kb));
if ~(w3ok && w3invok && w3pcok && w3k5 && w3k5n && w3nc4 && w3ncr), void = true; w3e = false; end   % R287: + the truncation control
frep('  WALL W3e : %s\n\n', string(w3e));
if ~w3e, allpass = false; end

% ============================ the negative controls ==============================
% NC1: the permanent shock's AU_PCOM_L leg must FAIL W2's reversion criterion.
ncr = mean(abs(dpc(Wrev))) / max(abs(dpc));
nc1 = ncr > 1e-2;
% NC2: the transitory shock's AU_PCOM_L response must FAIL W3c's parks-nonzero leg.
dpcT = ooS.endo_simul(ipcL, S.mlP+(1:T)) - ooC.endo_simul(ipcL, S.mlP+(1:T));
nc2 = abs(dpcT(190)) < 0.5*pshk;
% NC3: solver control, COLD with maxit = 3 (instance #5 of the class).
nc = S.fullb; nc.maxit = 3; ncA = aP;
[~, dNC] = pf_solve_auspac(T, ncA, nc);
nc3 = dNC.relres >= 1e-10;
frep('NEGATIVE CONTROLS (every wall seen firing somewhere):\n');
frep('  NC1 permanent AU_PCOM_L under W2''s reversion criterion: ratio %.3f > 1e-2 — FIRES : %s\n', ncr, string(nc1));
frep('  NC2 transitory AU_PCOM_L under W3c''s parks-nonzero: |d(Q190)| = %.2e < %.4f — FIRES : %s\n', ...
     abs(dpcT(190)), 0.5*pshk, string(nc2));
frep('  NC3 cold maxit-3 solve: rel resid %.2e >= 1e-10 — FIRES : %s\n\n', dNC.relres, string(nc3));
if ~(nc1 && nc2 && nc3), void = true; end

frep('\n');
if void
    frep('PF GATES (auspac, §6.5 PF half): VOID — a correctness leg failed or a control did\n');
    frep('not fire; nothing is adjudicated from this run\n');
elseif allpass
    frep('PF GATES (auspac, §6.5 PF half): ALL WALLS PASS\n');
else
    frep('PF GATES (auspac, §6.5 PF half): WALLS MISS — MEASURED, ATTRIBUTED\n');
end
fclose(fid);
fprintf('pf_gates_auspac: report written to %s\n', report);
type(report);
