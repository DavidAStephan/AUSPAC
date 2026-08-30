% pf_gates_twin — the PF HALF OF §6.5: production's §1.-66 PF gate constructions
% (pf_gates.m R4/G4) ported to the twin. Register §1.-86 (stage 1(c) of the roadmap).
% Decision rule PRE-REGISTERED in research/dd_twin_pf_parity_2026-08-21/DECISION_RULE_65.md.
%
% WHAT PORTS AND WHAT DOES NOT. Production's R4 (zero-path returns the steady state)
% ports as GUESS-INDEPENDENCE — the twin has no steady state (§1.-72), so the portable
% content is that the no-shock solve is unique-in-practice and at the solver's floor.
% G4 (jumpers revert, I(1) accumulators park) ports directly: the twin's jumpers are
% its ten PE_MCE states and its I(1) accumulator is AU_PCOM_L (a driftless RW since
% §1.-82, production's own pcom_bar device). T400-vs-T600 does NOT port: LEG C at
% T = 200/400 already IS that wall (§1.-85) — duplicating it here is out of scope.
%
% R6: these gates assert the PF MACHINERY, never the model against a PF path. Nothing
% here is conformance evidence for production, and no pin may cite any number below.
% CWD = dd_twin/model/, called BY NAME with gates/ on the path. Judge by the token
% (§1.-66 — MATLAB segfaults at teardown after PF runs).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_gates_twin: CWD must be dd_twin/model');
root   = fileparts(pwd);
report = fullfile(root, 'gates', 'pf_gates_twin_report.txt');

p2 = fileread(fullfile(root, 'probes', 'pf_phase2_report.txt'));
assert(contains(p2, 'PF PHASE-2 PROBE: PASS'), ...
       'pf_gates_twin: PF PHASE-2 PROBE is not at PASS — regression, stop the session');

fid  = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin PF GATES — §6.5 PF half: zero-path/guess-independence, jumper reversion,\n');
frep('permanent-shock I(1) parking. Register §1.-86; rule DECISION_RULE_65.md.\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('R6: PF certifies EXISTENCE only; machinery gates, never conformance evidence.\n');
frep('HORIZON DISCLOSURE (§1.-85): forward numbers carry ~1.2e-04 relative. Trend-OFF\n');
frep('baseline; T = 200 inside coarse T_valid = 520; fine-Q59 caveat disclosed.\n\n');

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
[oo100, d100] = pf_solve_twin(100, S.a, b100);
bW = S.fullb;
% P63: the seed is accepted by the CORRECTNESS criterion (relres < 1e-10), not by the Newton's
% stopping rule alone — register §1.-95: dynatol.f is a STOPPING rule, d.relres the CORRECTNESS
% test. Measured: the T=100 seed read ok=false at relres 3.22e-11 and the exhibit fell back to the
% cold flat guess that §1.-88 measured as divergent, reading VOID for a seed that was correct.
if d100.ok || d100.relres < 1e-10, bW.guess = pf_grow_continue(oo100.endo_simul, S.mlP, 100, T, S.a.mldP); end
[ooW, dW] = pf_solve_twin(T, S.a, bW);
okw1solve = dC.ok && dW.ok && dC.relres < 1e-10 && dW.relres < 1e-10;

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
frep('  (pf_blip CONTROL G measured 3.6e-13 pp on this construction at rung level)\n\n');
if ~okw1solve, void = true; end
if ~w1, allpass = false; end

% ============================ W2: jumper reversion (transitory shock) ============
bs = S.fullb; bs.shock = true; bs.guess = ooC.endo_simul;
[ooS, dS] = pf_solve_twin(T, S.a, bs);
okS = dS.ok && dS.relres < 1e-10;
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
assert(~isempty(ipc), 'pf_gates_twin: res_AU_PCOM_BAR not an exogenous of the joint model');
aP = S.a;
aP.Xall = S.a.Xall;
aP.Xall(1, ipc) = S.a.Xall(1, ipc) + pshk;
bP = S.fullb; bP.guess = ooC.endo_simul;
[ooP, dP] = pf_solve_twin(T, aP, bP);
okP = dP.ok && dP.relres < 1e-10;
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
frep('W3 PERMANENT-SHOCK PARKING (+10%% commodity level on res_AU_PCOM, parity 2''s shock;\n');
frep('AU_PCOM_L is the twin''s driftless-RW I(1) accumulator, §1.-82 = production pcom_bar):\n');
frep('  W3a permanent : |d(Q190) - shock| = %.3e (wall 1e-9) : %s\n', abs(dpc(190) - pshk), string(w3a));
frep('  W3b parks FLAT: |d(Q190) - d(Q100)| = %.3e (wall 1e-9) : %s\n', abs(dpc(190) - dpc(100)), string(w3b));
frep('  W3c parks NONZERO (the LEVEL): |d(Q190)| = %.4f >= 0.5*shock %.4f : %s\n', abs(dpcv(190)), 0.5*pshk, string(w3c));
if ~(w3a && w3b && w3c), allpass = false; end

iibm = find(strcmp(M_.endo_names, 'AU_IB_M'), 1);
dibm = log(ooP.endo_simul(iibm, S.mlP+(1:T))) - log(ooC.endo_simul(iibm, S.mlP+(1:T)));
% ⛔⛔⛔ SYNTAX FIX 2026-08-30 — THIS FILE HAD NEVER PARSED, AND ITS REPORT LOOKED LIKE A VERDICT.
% The frep() below ended in a `...` continuation and the explanatory block was inserted BETWEEN
% the continuation and its arguments. A comment line after `...` TERMINATES the continuation, so
% MATLAB failed at `Unexpected end of line` and pf_gates_twin never ran. Its committed report was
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

% W3e: PE reversion under the permanent shock; slow-ec hosts reported, not walled
frep('  W3e PE jumpers revert under the PERMANENT shock (wall 5e-2 relative for hosts with\n');
frep('  ec >= 0.05; slower hosts REPORTED — the ~141q-sum family, §1.-84(6) arithmetic):\n');
frep('    %-12s %-8s %-34s %-12s %-10s %s\n', 'host', 'ec', 'PE state', 'peak |dev|', 'ratio', 'verdict');
w3e = true;
for k = 1:S.binfo.n_hosts
    ec = M_.params(strcmp(M_.param_names, S.binfo.ec{k}));
    % match the host to its PE state by EXACT NAME (PE_MCE_<host>), never by list
    % position — the map's ordering and the transform's host ordering are separate
    jm = find(strcmp(pen, ['PE_MCE_' S.binfo.hosts{k}]), 1);
    assert(~isempty(jm), 'pf_gates_twin: no PE state matches host %s', S.binfo.hosts{k});
    ip = S.a.ipe(jm);
    pename = pen{jm};
    dev = ooP.endo_simul(ip, S.mlP+(1:T)) - ooC.endo_simul(ip, S.mlP+(1:T));
    pk = max(abs(dev));
    if pk < 1e-8
        frep('    %-12s %-8.4f %-34s %-12.3e below dust floor — not walled\n', S.binfo.hosts{k}, ec, pename, pk);
        continue
    end
    r = mean(abs(dev(Wrev))) / pk;
    if ec >= 0.05
        ok1 = r <= 5e-2;
        w3e = w3e && ok1;
        frep('    %-12s %-8.4f %-34s %-12.3e %-10.3e %s\n', S.binfo.hosts{k}, ec, pename, pk, r, string(ok1));
    else
        frep('    %-12s %-8.4f %-34s %-12.3e %-10.3e REPORTED (ec < 0.05)\n', ...
             S.binfo.hosts{k}, ec, pename, pk, r);
    end
end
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
[~, dNC] = pf_solve_twin(T, ncA, nc);
nc3 = dNC.relres >= 1e-10;
frep('NEGATIVE CONTROLS (every wall seen firing somewhere):\n');
frep('  NC1 permanent AU_PCOM_L under W2''s reversion criterion: ratio %.3f > 1e-2 — FIRES : %s\n', ncr, string(nc1));
frep('  NC2 transitory AU_PCOM_L under W3c''s parks-nonzero: |d(Q190)| = %.2e < %.4f — FIRES : %s\n', ...
     abs(dpcT(190)), 0.5*pshk, string(nc2));
frep('  NC3 cold maxit-3 solve: rel resid %.2e >= 1e-10 — FIRES : %s\n\n', dNC.relres, string(nc3));
if ~(nc1 && nc2 && nc3), void = true; end

frep('\n');
if void
    frep('PF GATES (twin, §6.5 PF half): VOID — a correctness leg failed or a control did\n');
    frep('not fire; nothing is adjudicated from this run\n');
elseif allpass
    frep('PF GATES (twin, §6.5 PF half): ALL WALLS PASS\n');
else
    frep('PF GATES (twin, §6.5 PF half): WALLS MISS — MEASURED, ATTRIBUTED\n');
end
fclose(fid);
fprintf('pf_gates_twin: report written to %s\n', report);
type(report);
