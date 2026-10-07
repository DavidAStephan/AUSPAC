% brake_strength_probe — step 3a of the §1.-103 ruling (rule DECISION_RULE_E.md,
% PRE-REGISTERED before this ran). WHICH BRAKE, IF ANY, CAN MOVE THE +6 % PROJECTION LEVEL?
%
% ⚠ WHY THIS PROBE EXISTS, and it is a challenge to my own recommendation. FINDINGS_D §3
% recommended B-b (the wage slack leg) first, reasoning that slack moving wages would raise
% prices, lift the rule's inflation leg and self-limit the boom. Two reports already on disk
% put that in doubt and neither was consulted when the recommendation was written:
%   policy_drift_report.txt Q181-200 — I_GAP +3.79 %/q against PI_GAP +0.57 %/q, a REAL policy
%     gap of ~+3.2 %/q (13 %/yr), with Y_GAP STILL +5.97 %. The brake is already at full lock.
%   the same report — the rule's SLACK leg carries 0.83 of the sustained gap and the INFLATION
%     leg 0.17, so B-b's channel (slack -> wages -> prices -> PI_GAP -> au_taylor_pi_r) is
%     REDUNDANT WITH A LEG OF THE RULE THAT IS ALREADY 5x STRONGER and reads AU_U_GAP directly.
%   rkb_channel_probe_report.txt — the rate channel carries 13.6 % of the investment response.
% If that reading is right, B-b sends a bigger signal into a channel that does not transmit.
% That is an empirical question, so it is MEASURED before a coefficient is touched.
%
% THE STATISTIC IS WALL T7's, UNCHANGED (parity/tot_parking.m:555): mean AU_Y_GAP over Q41..200
% of the trend-ON no-shock projection, wall |.| < 0.01. The backward simulator is purely
% recursive, so Q1..200 of a T=200 solve is bit-identical to Q1..200 of tot_parking's T=346
% solve — L0 MUST reproduce +0.06330 or the probe is VOID. That is the control.
%
% THE MULTIPLIERS ARE DELIBERATELY FAR BEYOND ANYTHING THAT WOULD SHIP. The question is which
% family CAN move the level at all, not what a coefficient should be: a brake that cannot close
% the level at 25x will not close it at a defensible value. Nothing here is a proposal.
%
% ⚠ auspac_baseline is re-run INSIDE each leg, after the override, so each counterfactual
% re-inverts its own history rather than borrowing the shipped inversion.
%
% NOTHING IS CHANGED. Every override is restored and the restoration is ASSERTED at the end.
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with probes/ on the path.
% Judge by brake_strength_probe_report.txt's final token, never the exit code (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'brake_strength_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'brake_strength_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC BRAKE-STRENGTH PROBE (§1.-103 step 3a; rule DECISION_RULE_E.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T       = 200;
W7      = 41:200;                 % WALL T7's window, copied not re-derived
T7_WALL = 0.01;                   % WALL T7's number, copied not re-derived
T7_SHIPPED = 0.06330;             % tot_parking_report.txt:146, the control target

% ------------------------------------------------------------------ the wiring, READ
SLACK = {'au_w_kappa'};
RATE  = {'au_c_tw_i', 'sigma_nm_w', 'a_ih_uc_w'};
SIG   = {'au_taylor_u_r'};
ALLP  = [SLACK, RATE, SIG];
keep  = struct();
for k = 1:numel(ALLP), keep.(ALLP{k}) = pval(ALLP{k}); end

frep('§1 THE BRAKES, read from the live compiled model (pval, never typed):\n');
frep('  B-b  the wage Phillips slack leg\n');
frep('    au_w_kappa     = %+.10f   on AU_PV_U/100 in AU_WAGE_PC (LADDER ROW 4a-B3, FULL PV)\n', keep.au_w_kappa);
frep('  B-c  the demand-side rate loadings into the composite TARGETS\n');
frep('    au_c_tw_i          = %+.10f   AU_I_GAP  -> AU_HH_TARGET\n', keep.au_c_tw_i);
frep('    sigma_nm_w     = %+.10f   AU_RKB_GAP-> AU_IB_NM_TARGET\n', keep.sigma_nm_w);
frep('    a_ih_uc_w      = %+.10f   AU_I_GAP  -> AU_IH_TARGET\n', keep.a_ih_uc_w);
frep('  the SIGNAL, for the separator leg\n');
frep('    au_taylor_u_r  = %+.10f   AU_U_GAP(-1) -> the Taylor rule\n', keep.au_taylor_u_r);
allneg = keep.au_w_kappa > 0 && keep.au_c_tw_i < 0 && keep.sigma_nm_w < 0 && ...   % LADDER ROW 4a-B3: au_w_kappa's OWN sign flipped (the minus moved into the equation); every OTHER brake unaffected
         keep.a_ih_uc_w < 0 && keep.au_taylor_u_r < 0;
frep('  every brake loading is NEGATIVE, so a multiplier > 1 STRENGTHENS it : %s\n\n', string(allneg));

% ------------------------------------------------------------------ the legs
LEGS = { ...
  struct('id','L0','lab','SHIPPED (control)',                'fam','control', 'nms',{{}},   'mult',1), ...
  struct('id','L1','lab','au_w_kappa x 5',                    'fam','B-b',     'nms',{SLACK},'mult',5), ...
  struct('id','L2','lab','au_w_kappa x 25',                   'fam','B-b',     'nms',{SLACK},'mult',25), ...
  struct('id','L3','lab','au_w_kappa = 0 (NULL control)',     'fam','B-b',     'nms',{SLACK},'mult',0), ...
  struct('id','L4','lab','rate loadings x 5',                'fam','B-c',     'nms',{RATE}, 'mult',5), ...
  struct('id','L5','lab','rate loadings x 25',               'fam','B-c',     'nms',{RATE}, 'mult',25), ...
  struct('id','L6','lab','au_taylor_u_r x 3 (signal only)',  'fam','signal',  'nms',{SIG},  'mult',3) };

R = repmat(struct('id','','lab','','fam','','ok',false,'yg',NaN,'ug',NaN,'ig',NaN, ...
                  'pg',NaN,'yg200',NaN,'err',''), numel(LEGS), 1);

for k = 1:numel(LEGS)
    L = LEGS{k};
    R(k).id = L.id; R(k).lab = L.lab; R(k).fam = L.fam;
    for j = 1:numel(L.nms), set_param_value(L.nms{j}, keep.(L.nms{j}) * L.mult); end
    try
        [init, innov0, ~, last] = auspac_baseline(T);
        sim = simul_backward_model(init, T, innov0);
        rs  = (last+1):(last+T);
        yg  = sim.AU_Y_GAP(rs).data;
        R(k).yg    = mean(yg(W7));
        R(k).ug    = mean(sim.AU_U_GAP(rs).data(W7));
        R(k).ig    = mean(sim.AU_I_GAP(rs).data(W7));
        R(k).pg    = mean(sim.AU_PI_GAP(rs).data(W7));
        R(k).yg200 = yg(end);
        R(k).ok    = true;
    catch ME
        R(k).err = ME.message;
    end
    for j = 1:numel(L.nms), set_param_value(L.nms{j}, keep.(L.nms{j})); end
end

% ------------------------------------------------------------------ the table
frep('§2 THE LEGS — mean over Q%d-%d of the trend-ON no-shock projection (T = %d)\n', W7(1), W7(end), T);
frep('  %-3s %-30s %-8s %10s %10s %10s %10s %10s %6s\n', ...
     'leg','override','family','Y_GAP','U_GAP pp','I_GAP %/q','PI_GAP','Y_GAP@Q200','T7');
for k = 1:numel(R)
    if R(k).ok
        frep('  %-3s %-30s %-8s %+10.5f %+10.3f %+10.3f %+10.4f %+10.5f %6s\n', ...
             R(k).id, R(k).lab, R(k).fam, R(k).yg, R(k).ug, R(k).ig, R(k).pg, R(k).yg200, ...
             string(abs(R(k).yg) < T7_WALL));
    else
        frep('  %-3s %-30s %-8s   DIVERGED — %s\n', R(k).id, R(k).lab, R(k).fam, R(k).err);
    end
end

g = @(id) R(strcmp({R.id}, id));
L0 = g('L0'); L1 = g('L1'); L2 = g('L2'); L3 = g('L3'); L4 = g('L4'); L5 = g('L5'); L6 = g('L6');

% ------------------------------------------------------------------ the predictions
frep('\n§3 THE PRE-REGISTERED PREDICTIONS (DECISION_RULE_E.md, stated before this ran)\n');
pE0 = L0.ok && abs(L0.yg - T7_SHIPPED) < 1e-5;
frep('  P-E0  L0 reproduces WALL T7''s +%.5f (control; VOID otherwise): measured %+.5f, |d| %.2e : %s\n', ...
     T7_SHIPPED, L0.yg, abs(L0.yg - T7_SHIPPED), string(pE0));
pE1 = L3.ok && L0.ok && abs(L3.yg - L0.yg) > 1e-4;
frep('  P-E1  NULL CONTROL — L3 (slack = 0) differs from L0 by > 1e-4: |d| = %.3e : %s\n', ...
     abs(L3.yg - L0.yg), string(pE1));
frep('        ⚠ this is what makes P-E2 falsifiable: an inert leg could not be judged.\n');
pE2 = L2.ok && abs(L2.yg) >= T7_WALL;
frep('  P-E2  L2 (slack x25) STILL FAILS T7 (|mean| >= %.2f): %+.5f : %s\n', T7_WALL, L2.yg, string(pE2));
pE3 = L5.ok && L2.ok && abs(L5.yg) < abs(L2.yg);
frep('  P-E3  L5 (rate x25) closes MORE than L2 (slack x25): |%+.5f| < |%+.5f| : %s\n', ...
     L5.yg, L2.yg, string(pE3));
pE4 = L6.ok && L0.ok && abs(abs(L6.yg) - abs(L0.yg)) < 0.01;
frep('  P-E4  L6 (signal x3) moves |mean| by < 1 lp: |d| = %.5f : %s\n', ...
     abs(abs(L6.yg) - abs(L0.yg)), string(pE4));
passed = arrayfun(@(r) r.ok && abs(r.yg) < T7_WALL && ~strcmp(r.id,'L0'), R);
pE5 = ~any(passed);
frep('  P-E5  NO leg reaches |mean| < %.2f: %s%s\n', T7_WALL, string(pE5), ...
     char(string(ifelse_list(any(passed), sprintf('   (reached by: %s)', strjoin({R(passed).id}, ' ')), ''))));

% ------------------------------------------------------------------ the reading
frep('\n§4 WHAT MOVES THE LEVEL, per unit of brake — the closure per 1x of multiplier\n');
frep('  (a LINEAR read of a NONLINEAR fixed point; it ranks the families, it does not extrapolate)\n');
if L2.ok && L0.ok
    frep('  B-b   slack   x5  %+.5f   x25 %+.5f   0x %+.5f   |  closure at x25 = %+.5f lp\n', ...
         L1.yg, L2.yg, L3.yg, 100*(L0.yg - L2.yg));
end
if L5.ok && L0.ok
    frep('  B-c   rate    x5  %+.5f   x25 %+.5f              |  closure at x25 = %+.5f lp\n', ...
         L4.yg, L5.yg, 100*(L0.yg - L5.yg));
end
if L6.ok && L0.ok
    frep('  signal u_r    x3  %+.5f                          |  closure at x3  = %+.5f lp\n', ...
         L6.yg, 100*(L0.yg - L6.yg));
end
frep('\n  ⚠ THE REAL POLICY GAP ALREADY IN THE SHIPPED PROJECTION: I_GAP %+.3f - PI_GAP %+.4f =\n', L0.ig, L0.pg);
frep('  %+.3f %%/q (~%+.2f %%/yr) with Y_GAP still %+.5f. Any leg that raises the SIGNAL without\n', ...
     L0.ig - L0.pg, 4*(L0.ig - L0.pg), L0.yg);
frep('  raising TRANSMISSION is adding to a number that is already this large.\n');

% ------------------------------------------------------------------ restoration
restored = true; rmax = 0;
for k = 1:numel(ALLP)
    d = abs(pval(ALLP{k}) - keep.(ALLP{k})); rmax = max(rmax, d);
    restored = restored && (d == 0);
end
frep('\nPARAMETER RESTORATION asserted (no override is left applied): %s (max |d| = %.3e)\n', ...
     string(restored), rmax);

% ------------------------------------------------------------------ the verdict
frep('\n§5 THE PRE-REGISTERED RULE (DECISION_RULE_E.md), applied\n');
allok = all([R.ok]);
if ~pE0 || ~allok
    verdict = 'VOID';
    frep('  outcome 5: the control did not reproduce T7, or a leg diverged. Nothing is concluded.\n');
elseif ~pE1
    verdict = 'VOID';
    frep('  the NULL CONTROL is inert (L3 = L0): the slack leg cannot be judged by this probe.\n');
elseif ~pE2
    verdict = 'B-b CONFIRMED';
    frep('  outcome 1: L2 passes T7. FINDINGS_D''s recommendation STANDS — step 3b builds B-b,\n');
    frep('  with the significance of the au_w_kappa estimate established FIRST.\n');
elseif abs(L5.yg) < T7_WALL
    verdict = 'B-c — RECOMMENDATION REVISED';
    frep('  outcome 2: L2 fails and L5 passes. The FINDINGS_D recommendation is REVISED ON\n');
    frep('  MEASUREMENT to B-c first. Recorded as a revision, not quietly superseded.\n');
elseif pE3
    verdict = 'TARGET-CONSTANT — B-b AND B-c BOTH REFUTED AS FIRST MOVES';
    frep('  outcome 3: neither brake closes the level at 25x, and the rate leg closes more than\n');
    frep('  the slack leg. The level is a TARGET-CONSTANT problem, not a brake-strength problem.\n');
    frep('  Step 3b becomes the B-a scoping — and B-a overrides estimates and freezes the mining\n');
    frep('  transition the principal ruled to let park, so it is scoped, not built, this pass.\n');
else
    verdict = 'TARGET-CONSTANT — ORDERING EVIDENCE AGAINST THE PROBE''S READING';
    frep('  outcome 4: neither brake closes the level, but the SLACK leg closes more than the\n');
    frep('  rate leg — the conclusion holds and my ordering reasoning does not. Recorded, and\n');
    frep('  the B-a/B-b choice is left to the principal.\n');
end

frep('\n§6 STATED LIMITS\n');
frep('  - A multiplier is not a specification. Nothing here proposes a coefficient value, and a\n');
frep('    25x override is not a candidate — it is the test of whether the family can move the\n');
frep('    level AT ALL.\n');
frep('  - The fixed point is nonlinear; the x5/x25 pair is reported so the reader can see the\n');
frep('    curvature rather than trusting a single point.\n');
frep('  - This probe reads ONE statistic (WALL T7''s). A leg could close the level mean while\n');
frep('    wrecking a parity sign or T_valid; those walls are not run here and a leg that wins\n');
frep('    this probe still faces the full battery in its own pass.\n');
frep('  - Trend-OFF is not run: T7 reads the trend-ON default and §1.-104 measured the trend-OFF\n');
frep('    level at the same +6.4 lp, so the shape is not trend-conditional.\n');

frep('\n');
frep('BRAKE STRENGTH PROBE: %s\n', verdict);
fclose(fid); type(report);

function s = ifelse_list(c, a, b)
if c, s = a; else, s = b; end
end
