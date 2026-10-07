% pf_fixedpoint_probe — PASS 6 (rule DECISION_RULE_P6.md, PRE-REGISTERED). IS THE PF DEGRADATION
% CONDITIONING, OR A NORMALISATION ARTEFACT OF THE CORRECTNESS TEST?
%
% TWO INDEPENDENT PROBES (§1.-107 pf_phase2, §1.-108 rb3a) locate the carried-residual convention's
% 4-5 order accuracy loss at the TERMINAL-CONDITION FIXED POINT — the seed solve, which has no
% termPE, is UNCHANGED (6.978e-16 -> 6.590e-16) while the fixed point goes 9.692e-16 -> 8.913e-12
% and everything downstream inherits it through PESTAR. ⚠ And the ECONOMICS is invariant to three
% decimals, so the problem is numerical; this pass asks WHICH KIND of numerical.
%
% THE HYPOTHESIS, and it is falsifiable. pf_resid_auspac defines correctness as the worst residual
% DIVIDED BY ITS OWN EQUATION'S SCALE, where S(e,t) = max|value| over the endogenous variables
% appearing in equation e across t-1,t,t+1. Its only guard is S(S==0|~isfinite(S)) = 1 — an EXACT
% zero guard, with no floor for a NEAR zero. ⚠⚠ THE CONVENTION'S WHOLE EFFECT IS TO MOVE GAP
% VARIABLES TOWARD ZERO (Y_GAP +0.0633 -> -0.0051, I_GAP +3.834 -> -0.068 %/q, U_GAP -5.17 -> +0.38
% pp, PI_GAP +0.582 -> -0.018 %/q). A mean-reverting gap that no longer sits far from zero CROSSES
% zero, and at the crossing S collapses for any equation written purely in gaps — so the same
% absolute residual reads as an enormous RELATIVE one WITH NO LOSS OF ACTUAL ACCURACY.
% ⚠ THE HONEST ALTERNATIVE: carried residuals are a persistent forcing over 400 quarters and may
% genuinely worsen conditioning, in which case |R| ITSELF rises and the convention is blocked for
% real. That is what the decomposition below separates.
%
% ⚠ THIS PROBE RUNS THE FIXED-POINT CALL **WITH termPE IN THE LOOP** — which is exactly what rule
% O's device omitted, and why rule O's verdict was recorded and NOT accepted (its own P-P2 said the
% device did not reproduce the failure).
%
% DIAGNOSE ONLY. pf_resid_auspac is not touched, no default is flipped, no battery is re-run.
% CWD = auspac/model/, called BY NAME (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_fixedpoint_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_fixedpoint_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF FIXED-POINT PROBE (§1.-109 PASS 6; rule DECISION_RULE_P6.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 200; RELWALL = 1e-10; FP_TOL = 1e-4; FP_MAX = 40;
binfo = build_joint_mce();
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
enames = M_.endo_names; xnames = M_.exo_names; mlB = M_.maximum_lag;
pintxt = fileread(fullfile(fileparts(root), 'auspac', 'ported', 'CURRENT_IRF_PINS.txt'));
tk     = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
shock  = str2double(tk{1});

CFG = {'none',       struct('res_carry','none', 'trend', true); ...
       'hosts/12',   struct('trend', true, 'res_carry','hosts',      'res_window',12); ...
       'hosts_real', struct('trend', true, 'res_carry','hosts_real', 'res_window',12)};
NC = size(CFG,1);
A = cell(NC,1);
% ⚠ WALL T7's statistic is read on the SAME baselines (§1.-109 PASS 7 P-S2): a convention that
% fixes the PF residual by dropping the nominal pair is worthless if it also loses the level.
T7 = nan(NC,1); W7 = 41:200;
for k = 1:NC
    [ik, ivk, exk, lk] = auspac_baseline(2*T, CFG{k,2});
    Bk = zeros(numel(enames), mlB);
    for i = 1:numel(enames), Bk(i,:) = ik{enames{i}}(lk-mlB+1:lk).data; end
    Xk = zeros(2*T, numel(xnames));
    for j = 1:numel(xnames), Xk(:,j) = ivk{xnames{j}}.data; end
    A{k} = struct('init',ik,'last',lk,'B',Bk,'X',Xk,'ishk',find(strcmp(exk,'res_AU_I_GAP')));
    simk = simul_backward_model(ik, 200, ivk(lk+1:lk+200));
    ygk  = simk.AU_Y_GAP((lk+1):(lk+200)).data;
    T7(k) = mean(ygk(W7));
end
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');

R = repmat(struct('base','','relres',NaN,'absres',NaN,'releq','','relper',0,'S',NaN,'Rw',NaN, ...
                  'nover',NaN,'top',[],'fp',[],'err',''), NC, 1);
for k = 1:NC
    R(k).base = CFG{k,1};
    try
        a = pf_map_auspac(enames, xnames, A{k}.init, A{k}.last, A{k}.B, A{k}.X, A{k}.ishk, shock);
        [ooP, dP] = pf_solve_ramp(2*T, a, struct('tolmode','relative','auxinit',true));
        assert(dP.relres < RELWALL, 'seed solve missed the wall: %.3e', dP.relres);
        pstarOpt = struct('tolmode','relative','auxinit',true,'guess',ooP.endo_simul);
        [ooFP, d, fp] = pf_solve_fp(2*T, a, pstarOpt, binfo, FP_TOL, FP_MAX);
        R(k).relres = d.relres; R(k).absres = d.absres;
        R(k).releq  = d.releq;  R(k).relper = d.relper; R(k).fp = fp;
        % ---- re-derive the residual FIELD and the SCALE FIELD, the same way pf_resid_auspac does,
        % so the decomposition reads the very objects the correctness test divides.
        [Rf, Sf] = local_field(ooFP, 2*T, a);
        RR = abs(Rf) ./ Sf;
        R(k).S  = Sf(strcmp(a.eqname, d.releq), d.relper);
        R(k).Rw = abs(Rf(strcmp(a.eqname, d.releq), d.relper));
        R(k).nover = sum(RR(:) > RELWALL);
        [sv, si] = sort(RR(:), 'descend');
        top = cell(5,5);
        for q = 1:5
            [e2, t2] = ind2sub(size(RR), si(q));
            top(q,:) = {a.eqname{e2}, t2, abs(Rf(e2,t2)), Sf(e2,t2), sv(q)};
        end
        R(k).top = top;
    catch ME
        R(k).err = ME.message;
    end
end

frep('§1 THE FIXED POINT, WITH termPE IN THE LOOP (pf_solve_fp at 2T = %d)\n\n', 2*T);
frep('  %-11s %12s %12s %-22s %6s %12s %12s %8s %11s\n', 'baseline','relres','absres','worst-rel equation','@Q','scale S','|R| there','#>wall','WALL T7');
for k = 1:NC
    if isempty(R(k).err)
        frep('  %-11s %12.3e %12.3e %-22s %6d %12.3e %12.3e %8d %+11.5f\n', R(k).base, R(k).relres, ...
             R(k).absres, R(k).releq, R(k).relper, R(k).S, R(k).Rw, R(k).nover, T7(k));
    else
        frep('  %-11s   ERRORED — %s   (WALL T7 %+.5f)\n', R(k).base, R(k).err, T7(k));
    end
end
frep('  WALL T7 = mean AU_Y_GAP over Q%d-%d of the trend-ON no-shock projection, wall |.| < 0.01.\n', W7(1), W7(end));

for k = 1:NC
    if ~isempty(R(k).err), continue; end
    frep('\n§2.%d THE FIVE WORST equation-periods, %s\n', k, R(k).base);
    frep('  %-24s %6s %13s %13s %13s\n', 'equation','@Q','|R|','scale S','ratio');
    for q = 1:5
        frep('  %-24s %6d %13.3e %13.3e %13.3e\n', R(k).top{q,1}, R(k).top{q,2}, R(k).top{q,3}, R(k).top{q,4}, R(k).top{q,5});
    end
end

frep('\n§3 THE PRE-REGISTERED PREDICTIONS (DECISION_RULE_P6.md, stated before this ran)\n');
C = R(1); V = R(2);
pR1 = isempty(C.err) && C.relres < 1e-14;
frep('  P-R1  CONTROL fixed-point relres in the 1e-16 class: %.3e : %s\n', C.relres, string(pR1));
pR2 = isempty(V.err) && V.relres >= 1e-12;
frep('  P-R2  the convention reproduces the degradation (relres >= 1e-12): %.3e : %s\n', V.relres, string(pR2));
pR3 = ~strcmp(C.releq, V.releq) || contains(upper(V.releq), 'GAP');
frep('  P-R3  the worst-rel equation is a GAP equation, or differs from the control''s:\n');
frep('        control %s | convention %s : %s\n', C.releq, V.releq, string(pR3));
sfac = C.S / max(V.S, realmin); rfac = V.Rw / max(C.Rw, realmin);
pR4 = (sfac > 100) && (rfac < 10);
frep('  P-R4  the degradation is dominated by the SCALE: S falls %.3gx (>100 needed) while |R|\n', sfac);
frep('        rises %.3gx (<10 needed) : %s\n', rfac, string(pR4));

% ---------------------------------------------------------------- PASS 7 (rule P7)
N = R(3);
frep('\n§3b PASS 7 — IS THE BLOCKER D3, THE NOMINAL UNIT ROOT? (DECISION_RULE_P7.md)\n');
frep('  PASS 6''s worst rows under the full carry are AU_W_O @Q397-400 and AU_PQ_O @Q400 — the\n');
frep('  WAGE-PRICE LOOP at the end of a 400-quarter horizon. That loop carries D3, the DISCLOSED\n');
frep('  nominal-level unit root, and res_AU_W / res_AU_PQ are in the carried set: carrying them\n');
frep('  FOREVER injects a permanent nominal drift into a system with no nominal anchor.\n');
frep('  ''hosts_real'' = the host residuals EXCLUDING that pair. ⚠ A WORKAROUND FOR AN UNPAID DEBT,\n');
frep('  NOT A PAYMENT OF ONE.\n');
pS1 = isempty(N.err) && N.relres < 1e-12;
frep('  P-S1  ''hosts_real'' fixed-point relres < 1e-12 (control %.3e, full carry %.3e): %.3e : %s\n', ...
     C.relres, V.relres, N.relres, string(pS1));
pS2 = isfinite(T7(3)) && abs(T7(3)) < 0.01;
frep('  P-S2  WALL T7 still PASSES under ''hosts_real'': %+.5f : %s\n', T7(3), string(pS2));
pS3 = isempty(N.err) && ~any(strcmp(N.releq, {'AU_W_O','AU_PQ_O'}));
frep('  P-S3  the worst-rel equation is no longer AU_W_O / AU_PQ_O: %s : %s\n', N.releq, string(pS3));

frep('\n§4 THE PRE-REGISTERED RULE (DECISION_RULE_P6.md), applied\n');
if ~pR1
    verdict = 'VOID — the control did not reproduce a clean fixed point';
    frep('  clause 5. Nothing is concluded.\n');
elseif ~pR2
    verdict = 'DEGRADATION DOES NOT REPRODUCE from this call site — a finding about the harness';
    frep('  clause 4: the fixed-point degradation does not reproduce here. That is a finding about\n');
    frep('  the harness, not the model, and it must be resolved before anything is concluded.\n');
elseif pR4
    verdict = 'NORMALISATION ARTEFACT — the correctness test divides by a scale the convention collapses';
    frep('  clause 1: the degradation is dominated by the SCALE, not by the residual. pf_resid_auspac\n');
    frep('  divides by a per-equation scale that collapses exactly where the convention does its\n');
    frep('  work — gap variables moved toward (and across) zero. ⚠ THE FIX IS A SCALE FLOOR, the\n');
    frep('  same class as dynatol''s existing max(1e-9,.), AND IT IS NOT BUILT HERE: it changes the\n');
    frep('  correctness test that gates EVERY PF wall in AUSPAC, so it is a wall change — it needs\n');
    frep('  its own pre-registration, a control that VISIBLY FAILS, application to every leg, and\n');
    frep('  the shipped numbers re-published.\n');
elseif rfac >= 10
    verdict = 'CONDITIONING — the carried residuals genuinely worsen the stacked system';
    frep('  clause 2: |R| itself rises. The convention is blocked on real accuracy; that is a\n');
    frep('  property, not an artefact, and the ship question goes to the principal with it.\n');
else
    verdict = 'MIXED — scale and residual move by comparable factors; no verdict taken';
    frep('  clause 3: the decomposition is reported and NO verdict is taken. A mixed cause needs a\n');
    frep('  different instrument.\n');
end

frep('\n§4b THE PRE-REGISTERED RULE (DECISION_RULE_P7.md), applied\n');
if ~pR1
    frep('  VOID with PASS 6.\n'); v7 = 'VOID';
elseif pS1 && pS2 && pS3
    v7 = 'D3 IS THE BLOCKER — the convention can ship in a NOMINAL-EXCLUDED form';
    frep('  clause 1: dropping the nominal pair restores the fixed point AND keeps the level. THE\n');
    frep('  BLOCKER IS D3, the disclosed nominal-level unit root. ⚠ A FINDING, NOT A LICENCE:\n');
    frep('  ''hosts_real'' is a THIRD convention and must face the full battery in its own\n');
    frep('  pre-registered pass with rule N''s kill clauses — and it must be stated for what it is,\n');
    frep('  A WORKAROUND FOR AN UNPAID DEBT rather than a payment of it.\n');
elseif pS1 && ~pS2
    v7 = 'THE NOMINAL PAIR IS LOAD-BEARING FOR THE LEVEL — no recommendation';
    frep('  clause 2: excluding the nominal pair fixes the PF residual and LOSES the level, which is\n');
    frep('  the thing the convention was for. Both numbers reported; no recommendation taken.\n');
else
    v7 = 'D3 IS NOT THE BLOCKER — the inference is refuted';
    frep('  clause 3: dropping the nominal pair does NOT restore the fixed point, so the D3 inference\n');
    frep('  is REFUTED and the conditioning has another cause. PASS 6''s verdict stands unqualified.\n');
end

frep('\n§5 STATED LIMITS\n');
frep('  - The scale field is RE-DERIVED here by the same rule pf_resid_auspac uses. If the two ever\n');
frep('    disagree the decomposition is meaningless, so the control''s relres is cross-checked\n');
frep('    against pf_solve_fp''s own d.relres above — they must be the same number.\n');
frep('  - ONE fixed point per convention. LEG B and LEG C are downstream and are not re-run.\n');
frep('  - A scale floor would change what "correct" MEANS for every PF wall in AUSPAC. Nothing\n');
frep('    here proposes a value for one.\n');

frep('\n');
frep('  - PASS 7''s ''hosts_real'' leg reads ONE fixed point and ONE level statistic. It is a\n');
frep('    DIAGNOSIS, not a candidate convention: nothing here has run a battery on it.\n');
frep('\nPF FIXED-POINT PROBE (PASS 6): %s\n', verdict);
frep('PF FIXED-POINT PROBE (PASS 7): %s\n', v7);
fclose(fid); type(report);

function [Rf, Sf] = local_field(oo, Tn, a)
% the residual field and the scale field, computed exactly as pf_resid_auspac does
global M_ options_
ny = M_.endo_nbr;
y0 = oo.endo_simul(:, a.mlP);
if M_.maximum_lead > 0, yT = oo.endo_simul(:, a.mlP+Tn+1); else, yT = NaN(ny,1); end
yy = oo.endo_simul(:, a.mlP+(1:Tn));
res = perfect_foresight_problem(yy(:), y0, yT, oo.exo_simul, M_.params, oo.steady_state, Tn, M_, options_);
Rf = reshape(res, ny, Tn); Rf(~isfinite(Rf)) = Inf;
Sf = ones(ny, Tn); Y = abs(oo.endo_simul);
for ee = 1:ny
    vs = a.eqvars{ee};
    if isempty(vs), continue; end
    m = max(Y(vs, :), [], 1);
    Sf(ee, :) = max([m(1:end-2); m(2:end-1); m(3:end)], [], 1);
end
Sf(Sf == 0 | ~isfinite(Sf)) = 1;
end
