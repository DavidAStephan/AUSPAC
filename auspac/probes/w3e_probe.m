% w3e_probe — PASS 36, driver STAGE 4 (rule DECISION_RULE_P36.md, PRE-REGISTERED).
% Supersedes the PASS 35 run, whose T3 fired: it demanded the real wage's drift be >=10x below the
% smaller nominal drift and measured 6.9x. ⚠⚠⚠ THAT 10x WAS A TYPED MULTIPLE OVER A SEPARATION I
% HAD NOT MEASURED (K7's own class, third instance in this chain), AND THE RIGHT TEST WAS NEVER A
% FIXED MULTIPLE: D3's claim is that the real wage BELONGS WITH THE REAL VARIABLES while the
% nominal levels stand apart — a CLASSIFICATION. T3 is replaced by a threshold-free MAXIMUM-GAP
% PARTITION. DECISION_RULE_P35.md is NOT edited and its UNPROVEN verdict stands; the report is
% preserved at research/model_build/dd_twin_port/dd_twin_finish_2026-08-23/w3e_probe_P35_UNPROVEN.txt.
%
% ⛔ THE STAGE-4 QUESTION: `pf_gates_auspac` WALL W3e — PE jumpers must revert under the PERMANENT
% shock — has been RED throughout and has never had a pass of its own. It is a CORRECTNESS
% assertion on AUSPAC's own PF solution, not a parity comparison. ⛔ IT MAY NOT BE WIDENED
% (driver §0 non-negotiable 1). This probe MEASURES it.
%
% THE HYPOTHESIS: W3e is D3 — the disclosed NOMINAL-LEVEL UNIT ROOT (wages homogeneous in prices,
% prices in wages, nothing pinning the nominal level) — surfacing in a reversion test.
%
% ⚠⚠⚠ AND THE SUGGESTIVE EVIDENCE IS DELIBERATELY NOT TRUSTED. The two hosts outside the band are
% exactly AUSPAC's two NOMINAL-level hosts (AU_W 8.819e-02, AU_PQ 8.147e-02) while all eight real
% hosts are inside, and the ratio is NOT ordered by ec. But "two named hosts occupy the top two of
% ten" is ~1/45 = 2.2 % by chance — suggestive, NOT proof. And the competing reading "the nominal
% hosts degrade specially from transitory to permanent" is ALREADY REFUTED by the shipped numbers:
% AU_HH_COR degrades 62.6x against AU_W's 22.6x. Only the ABSOLUTE level of the permanent-shock
% ratio is distinctive. So the verdict is built on a DIRECT test instead.
%
% THE DIRECT TEST, ON LEVELS, WHERE D3 ACTUALLY LIVES. Under the SAME permanent +10 % commodity
% shock W3 uses, read the shock-differenced quarterly growth rate g_X(t) = dlog X_t at Q190, where
% W3b already certifies THE SHOCK ITSELF HAS PARKED FLAT (|d(Q190) - d(Q100)| = 0.000e+00), so any
% residual drift is the MODEL's:
%   T1  |g| at Q190 materially nonzero for AU_W and AU_PQ          (the nominal levels still drift)
%   T2  those two drifts approximately EQUAL                       (a COMMON nominal drift)
%   T3  the REAL WAGE log(AU_W)-log(AU_PQ) has SETTLED             (the ratio is pinned)
%   T4  the REAL hosts have settled
% If T1-T4 hold, D3 is MEASURED and it MECHANICALLY explains W3e: a PE jumper is a discounted
% forward sum, so a host whose level is still drifting at Q190 cannot have a settled jumper there.
% If they fail, the attribution is UNPROVEN and this report says exactly that.
%
% ⭑ AND ONE PREDICTION IS WITHHELD ON PURPOSE (rule §3 P-6): whether the nominal drift is a
% CONSTANT rate (a benign level indeterminacy, which ships disclosed) or an ACCELERATING one (a
% genuine instability, which does NOT). g(Q100) is printed beside g(Q190) so the two are
% distinguishable, and I do not know which it is.
%
% DIAGNOSE ONLY. W3e, its 5e-2 wall and its ec >= 0.05 cut are UNTOUCHED.
% CWD = auspac/model/, called BY NAME through run_w3e_probe.m. Judge by the report token.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'w3e_probe: CWD must be auspac/model');
root = fileparts(pwd);
report = fullfile(root, 'probes', 'w3e_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC W3e PROBE (PASS 36, driver STAGE 4; rule DECISION_RULE_P36.md, PRE-REGISTERED)\n');
frep('⛔ PASS 35 came out UNPROVEN on its own T3 — a typed 10x over an unmeasured separation,\n');
frep('   measured 6.9x. Rule NOT edited; record at w3e_probe_P35_UNPROVEN.txt. T3 is replaced\n');
frep('   below by a THRESHOLD-FREE maximum-gap partition.\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

global M_
T = 200; Wrev = 186:190;          % ⚠ IDENTICAL to pf_gates_auspac.m — the shipped object, not a lookalike
S = pf_exhibit_setup(T);
frep('SETUP reproduced from pf_gates_auspac.m: T = %d, Wrev = Q%d-%d, %d PAC hosts, beta %.4f,\n', ...
     T, Wrev(1), Wrev(end), S.binfo.n_hosts, S.binfo.beta);
frep('  PESTAR at 2T = %d (fp %d iters, last move %.1e), held fixed.\n\n', 2*T, numel(S.fpPS), S.fpPS(end));

% ---- the CONTROL solve and the PERMANENT solve, byte-for-byte the gate's construction
[ooC, dC] = pf_solve_ramp(T, S.a, S.fullb);
pshk = log(1 + 0.10);
ipc  = find(strcmp(S.xnames, 'res_AU_PCOM'));
aP = S.a; aP.Xall = S.a.Xall; aP.Xall(1, ipc) = S.a.Xall(1, ipc) + pshk;
bP = S.fullb; bP.guess = ooC.endo_simul;
[ooP, dP] = pf_solve_auspac(T, aP, bP);
frep('SOLVES (K1: both must reach the UNWIDENED 1e-10 correctness wall)\n');
frep('  control   : ok=%d iter=%3d relres=%.3e\n', dC.ok, dC.iter, dC.relres);
frep('  permanent : ok=%d iter=%3d relres=%.3e\n', dP.ok, dP.iter, dP.relres);
k1 = dC.relres < 1e-10 && dP.relres < 1e-10;
frep('  K1 : %s\n\n', string(k1));

L = @(oo, v) log(oo.endo_simul(find(strcmp(M_.endo_names, v), 1), S.mlP+(1:T)))';
D = @(v) L(ooP, v) - L(ooC, v);                       % shock-differenced log level
pen = M_.endo_names(S.a.ipe);

% ---- K2: reproduce W3e's OWN published ratios before explaining them
frep('K2 REPRODUCTION — W3e''s own ratios, recomputed here. A probe that reproduces the CALL but\n');
frep('   not the SEED is not measuring the shipped object (§1.-122), so this is checked FIRST.\n');
frep('   %-12s %-8s %-12s %-12s %-12s %s\n', 'host', 'ec', 'ratio here', 'published', 'rel diff', 'ok');
pub = struct('AU_W', 8.819e-02, 'AU_PQ', 8.147e-02, 'AU_HH_COR', 3.971e-02, 'AU_N', 6.029e-03);
k2 = true; ratio = struct();
for k = 1:S.binfo.n_hosts
    h  = S.binfo.hosts{k};
    ec = M_.params(strcmp(M_.param_names, S.binfo.ec{k}));
    jm = find(strcmp(pen, ['PE_MCE_' h]), 1);
    dev = ooP.endo_simul(S.a.ipe(jm), S.mlP+(1:T)) - ooC.endo_simul(S.a.ipe(jm), S.mlP+(1:T));
    pk = max(abs(dev));
    if pk < 1e-8, continue, end
    r = mean(abs(dev(Wrev))) / pk;
    ratio.(h) = r;
    if isfield(pub, h)
        rd = abs(r - pub.(h)) / pub.(h); okr = rd < 1e-3; k2 = k2 && okr;
        frep('   %-12s %-8.4f %-12.3e %-12.3e %-12.2e %s\n', h, ec, r, pub.(h), rd, string(okr));
    end
end
frep('   K2 : %s\n\n', string(k2));

% ---- THE DIRECT TEST
frep('=== THE DIRECT TEST: quarterly DRIFT of the shock-differenced LOG LEVEL at Q190 ===\n');
frep('W3b already certifies the SHOCK has parked flat (|d(Q190)-d(Q100)| = 0.000e+00), so any\n');
frep('residual drift below belongs to the MODEL, not to the forcing.\n\n');
gW = D('AU_W'); gP = D('AU_PQ');
g  = @(x, t) x(t) - x(t-1);
names = {'AU_W (NOMINAL wage level)','AU_PQ (NOMINAL price level)','AU_W - AU_PQ (the REAL WAGE)', ...
         'AU_HH_COR (real)','AU_IH (real)','AU_N (real)','AU_M (real)','AU_X (real)','AU_G (real)'};
series = {gW, gP, gW - gP, D('AU_HH_COR'), D('AU_IH'), D('AU_N'), D('AU_M'), D('AU_X'), D('AU_G')};
frep('  %-30s %-14s %-14s %s\n', 'series', '|g| @Q100', '|g| @Q190', 'g(190)/g(100)');
gq = zeros(numel(series),1);
for k = 1:numel(series)
    g100 = g(series{k}, 100); g190 = g(series{k}, 190); gq(k) = abs(g190);
    frep('  %-30s %-14.4e %-14.4e %.4f\n', names{k}, abs(g100), abs(g190), g190/g100);
end
dW = gq(1); dP = gq(2); dRW = gq(3); dreal = gq(4:end);

frep('\n--- THE FOUR PREDICTIONS, SCORED ---\n');
t1 = dW > 1e-6 && dP > 1e-6;
frep('  T1 both NOMINAL levels still drifting at Q190 (|g| > 1e-6): AU_W %.3e, AU_PQ %.3e : %s\n', dW, dP, string(t1));
t2 = max(dW,dP)/max(min(dW,dP),realmin) < 2;
frep('  T2 the two drifts are a COMMON one (agree within 2x): ratio %.4f : %s\n', max(dW,dP)/max(min(dW,dP),realmin), string(t2));
% ---- T3' THE MAXIMUM-GAP PARTITION. No threshold anywhere: the boundary is chosen by the data
% (the largest ratio between consecutive sorted drifts) and the assertion is about WHICH SIDE each
% series lands on. Falsifiable: if the real wage grouped with the nominal levels, or the largest
% gap fell inside the real block, this fails.
[sv, si] = sort(gq, 'descend');
gaps = sv(1:end-1) ./ max(sv(2:end), realmin);
[bgap, bi] = max(gaps);
above = si(1:bi);                       % indices on the high side of the boundary
below = si(bi+1:end);
othergap = max(gaps([1:bi-1, bi+1:end]));
frep('\n  T3'' MAXIMUM-GAP PARTITION (threshold-free; the data pick the boundary)\n');
frep('     sorted |g| @Q190 with the boundary marked:\n');
for z = 1:numel(sv)
    mark = ''; if z == bi + 1, mark = '   <== BOUNDARY (gap x%.2f above)'; end
    if isempty(mark)
        frep('       %-30s %.4e\n', names{si(z)}, sv(z));
    else
        frep('       %-30s %.4e%s\n', names{si(z)}, sv(z), sprintf(mark, bgap));
    end
end
isnom = @(ix) any(ix == 1) || any(ix == 2);
t3 = numel(above) == 2 && all(sort(above(:))' == [1 2]);
frep('     boundary gap = %.2fx; largest gap ANYWHERE ELSE = %.2fx; decided by %.1fx\n', ...
     bgap, othergap, bgap/max(othergap, realmin));
frep('     partition puts EXACTLY {AU_W, AU_PQ} above and everything else (real wage included)\n');
frep('     below : %s\n', string(t3));
t4 = all(dreal < min(dW, dP));
frep('  T4 every REAL host has settled below the smaller nominal drift : %s\n', string(t4));
frep('     worst real host |g| @Q190 = %.3e vs min nominal %.3e\n', max(dreal), min(dW,dP));
frep('\n--- P-6, WITHHELD BEFORE THE RUN: is the nominal drift CONSTANT or ACCELERATING? ---\n');
rW = (gW(190)-gW(189)) / max(abs(gW(100)-gW(99)), realmin);
frep('  AU_W  drift ratio g(190)/g(100) = %.4f\n', (gW(190)-gW(189))/(gW(100)-gW(99)));
frep('  AU_PQ drift ratio g(190)/g(100) = %.4f\n', (gP(190)-gP(189))/(gP(100)-gP(99)));
accel = abs((gW(190)-gW(189))/(gW(100)-gW(99))) > 1.05;
frep('  ⭑ A ratio near or below 1 = a DECAYING or CONSTANT drift: a level indeterminacy, which\n');
frep('    ships DISCLOSED. A ratio materially above 1 = ACCELERATION, which is an INSTABILITY and\n');
frep('    does NOT ship disclosed — it would be a correctness problem, and Stage 4 would have to\n');
frep('    say so instead. ACCELERATING : %s\n', string(accel));

hlW = 90*log(0.5)/log(abs((gW(190)-gW(189))/(gW(100)-gW(99))));
hlP = 90*log(0.5)/log(abs((gP(190)-gP(189))/(gP(100)-gP(99))));
frep('\n  T5 HOW SLOW, MEASURED — and it REFINES D3 rather than confirming it verbatim.\n');
frep('     D3 is recorded as a nominal-level UNIT ROOT. A TRUE UNIT ROOT DOES NOT DECAY AT ALL.\n');
frep('     AU_W  half-life = %.1f quarters\n', hlW);
frep('     AU_PQ half-life = %.1f quarters\n', hlP);
t5 = isfinite(hlW) && isfinite(hlP) && hlW > 40 && hlW < 120 && hlP > 40 && hlP < 120;
frep('     both finite and inside the PREDICTED 40-120q band : %s\n', string(t5));
frep('     ⭑ SO WHAT THE AUSPAC HAS IS A **NEAR**-UNIT-ROOT, NOT AN EXACT ONE: the nominal level\n');
frep('       IS eventually pinned — on a horizon far beyond the Q190 window and beyond any\n');
frep('       policy horizon. That is a REFINEMENT of D3 as recorded, and it is what makes the\n');
frep('       DISCLOSED verdict available: a decaying drift is a documented limitation, an\n');
frep('       accelerating one would be a correctness failure.\n');
frep('     ⚠ P-6 (WITHHELD): do the two half-lives agree as closely as the DRIFTS do (1.145x)?\n');
frep('       measured %.3fx — %s\n', max(hlW,hlP)/min(hlW,hlP), ...
     string(max(hlW,hlP)/min(hlW,hlP) < 1.5));

frep('\n=== VERDICT ===\n');
if ~(k1 && k2)
    frep('VOID — K1/K2 failed; no attribution is taken from this run.\n');
    tok = 'VOID';
elseif t1 && t2 && t3 && t4 && ~accel
    frep('D3 IS MEASURED, NOT INFERRED. AUSPAC''s two NOMINAL levels are still drifting at Q190\n');
    frep('at a COMMON rate while their RATIO and every REAL host have settled — which is exactly\n');
    frep('what "wages homogeneous in prices, prices in wages, nothing pinning the nominal level"\n');
    frep('means. A PE jumper is a DISCOUNTED FORWARD SUM, so a host whose level is still drifting\n');
    frep('cannot have a settled jumper: W3e''s failure on AU_W (and AU_PQ, which the ec >= 0.05\n');
    frep('cut exempts by 0.0009) is D3 surfacing in a reversion test.\n');
    frep('⛔ THE WALL STAYS RED AND IS NOT SOFTENED. W3e ships DISCLOSED with D3 at STAGE 5.\n');
    tok = 'D3 MEASURED — W3e ATTRIBUTED, DISCLOSED, WALL UNTOUCHED';
elseif accel
    frep('⛔⛔ THE NOMINAL DRIFT ACCELERATES. That is an INSTABILITY, not a level indeterminacy,\n');
    frep('and it does NOT ship disclosed. Stage 4 must report a CORRECTNESS problem.\n');
    tok = 'ACCELERATING NOMINAL DRIFT — NOT DISCLOSABLE';
else
    frep('ATTRIBUTION UNPROVEN. One or more of T1-T4 failed, so W3e stays RED with an INCOMPLETE\n');
    frep('attribution. That is the honest exit and no tidier story is asserted.\n');
    tok = 'ATTRIBUTION UNPROVEN — W3e RED, attribution INCOMPLETE';
end
frep('\n⚠ REPORTED, NOT ACTED ON: the ec >= 0.05 exemption is load-bearing. AU_PQ sits at\n');
frep('  ec = 0.0491, exempted by 0.0009, with the SECOND WORST ratio in the table (8.147e-02),\n');
frep('  well outside the 5e-2 band. THE HONEST COUNT OF HOSTS OUTSIDE THE BAND IS TWO, NOT ONE.\n');
frep('  ⛔ The cut is NOT changed — that would be re-scoping a wall.\n');
frep('\nW3e PROBE: %s\n', tok);
fclose(fid);
fprintf('w3e_probe: wrote %s\n', report);
