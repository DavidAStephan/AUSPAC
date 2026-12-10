% tot_parking — PARITY EXERCISE 2: the mining block's permanent terms-of-trade
% property (register §1.-70 Step 3; parity doctrine §6).
%
% A PERMANENT commodity-price level shock must leave mining investment PARKED at a
% permanently higher level, and the long-run elasticity must equal the elasticity
% the target imposes. This is a LONG-RUN IDENTITY, not an empirical comparison, so
% these are WALLS: a failure here is a correctness stop, not a disclosure.
%
% Why this block and not a magnitude comparison against production: the pin file
% records `10% eps_pcom: dln_ib peak +0.473% @Q2` for TOTAL business investment
% growth, which is a different object from mining investment's level. That number
% is printed below as a COMPARATOR (a warning), never as a wall — the 2026-08-18
% ruling's test applies: no gate flag is computed from it.
%
% ⚠ Never route an I(1) into a gap (the commodity-trend re-architecture lesson).
% AU_PCOM_L is I(1) and enters the mining target in LEVELS; nothing here converts it
% to a gap, and the shock is a level shift that must NOT revert.
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with parity/ on the path.
% Judge by tot_parking_report.txt's final token, never the exit code.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'tot_parking: CWD must be auspac/model');
root    = fileparts(pwd);
repo    = fileparts(root);
pinfile = fullfile(repo, 'auspac', 'ported', 'CURRENT_IRF_PINS.txt');
report  = fullfile(root, 'parity', 'tot_parking_report.txt');

fid = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PARITY EXERCISE 2 — permanent terms-of-trade parking (mining block, kind=dl)\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

allpass = true;

% Shock size READ from the pin file's convention line, never hardcoded.
pintxt = fileread(pinfile);
tok = regexp(pintxt, 'eps_pcom\s*=\s*([0-9.]+)%', 'tokens', 'once');
assert(~isempty(tok), 'tot_parking: eps_pcom convention not found in the pin file');
shock_pct = str2double(tok{1});                 % 10 (%)
shock     = log(1 + shock_pct/100);             % as a permanent LOG-level shift

% THE HORIZON IS DERIVED TWICE OVER AND THE BINDING ONE WINS (§1.-77).
%
%   T_ec     how many quarters the mining EC needs to park. It was hardcoded at 240 with
%            the comment "long enough for an EC of ~0.04 to settle"; when §1.-77 put
%            effective labour supply into the mining target the fitted EC fell
%            0.0444 -> 0.0347 and 240 stopped being enough (WALL T2 came out at 1.133e-06
%            against a 1e-06 wall). A hardcoded horizon is the same class of hazard as a
%            hardcoded baseline, which this repo has been bitten by three times.
%
%   T_valid  ⚠⚠ HOW FAR THE NO-SHOCK BASELINE IS STILL A USABLE OBJECT, MEASURED HERE
%            RATHER THAN ASSUMED. §1.-72 found the mining share of GDP at Q240 was 0.309
%            against 0.028 at launch and issued the rule "read long-horizon SHARES at the
%            launch point, never the terminal one" — but that rule was applied to the
%            REPORTING and not to the WALLS, which are all read at the terminal quarter.
%            Measured at §1.-77: AUSPAC's demand composition leaves a [0.5x, 2x] band
%            of its launch shares from Q128, and by Q520 imports are 13x GDP. Every
%            long-run wall below is therefore evaluated at the last quarter where the
%            baseline is still within that band, and if the EC needs longer than the
%            baseline lasts THE WALL IS UNAVAILABLE AND SAYS SO — it does not report a
%            number read off a degenerate path.
ec_m  = pval('au_ecm_pac_mining');
% P63 RESTATEMENT (R3; the T4/T6 class). Until P63 the commodity level was a random walk, so
% T1 was exact at any horizon and the mining EC was the only clock. From P63 the LEVEL
% converges to its TREND at lambda_pcom (production's :2376), so the long-run walls need the
% horizon at which the level itself has parked to T1's 1e-9 — 0.9^t*0.095 < 1e-9 needs
% t > 175 — as well as the EC's parking. Same walls, same tolerances; the object the model
% imposes. ec_m at the ported 0.1269 alone gives 105, which reads T1/T2 before convergence.
lam_pc = pval('au_lambda_pcom');
T_ec  = ceil(20 + max(log(1e-5)/log(1 - ec_m), log(1e-9)/log(1 - lam_pc)));
% ⚠ THE PROBE HORIZON IS ITSELF BOUNDED BY WHAT THE MODEL CAN SOLVE. Measured at
% §1.-77: the backward Newton fails around Q558 on the no-shock baseline, because the
% same composition drift that makes the path unusable eventually makes it unsolvable.
% So the probe steps DOWN until it solves rather than assuming a horizon exists.
T_max = 0; sim_probe = [];
for cand = [520 400 300 240]
    try
        [init, innov0, exon, last] = auspac_baseline(cand);
        sim_probe = auspac_simul_bw(init, cand, innov0);
        T_max = cand; break
    catch
    end
end
assert(T_max > 0, 'tot_parking: the no-shock baseline does not solve at any probe horizon');
pr   = (last+1):(last+T_max);
yv   = sim_probe.AU_YER(pr).data;
% ⚠⚠ THE VERDICT CRITERION IS EXIT-WITHOUT-SETTLING ON THE FINE PARTITION — RULED BY
% THE PRINCIPAL AT §1.-87 (memo research/model_build/dd_twin_port/dd_twin_tvalid_wall_2026-08-22/). The old
% launch-band criterion read mining's SETTLED 2.01x transition as baseline invalidity
% (§1.-84(5): the [0.5x,2x] band GRAZES a transition that PARKS) and, on the fine
% partition, re-opened T2/T3 unavailability for no measured gain. Restated: a share
% outside [0.5x,2x] of its launch value invalidates the horizon ONLY if it is NOT
% SETTLING — settling = mean |dlog share| over the last 20 solvable quarters below
% 1e-3 (0.1 %/q, the memo's stated floor). ⚠ STATED LIMIT (disclosed, per the memo):
% a share that exits and settles at an arbitrary multiple passes — the criterion
% guards against DIVERGENCE, not against a large settled recomposition.
% Legacy launch-band values (coarse and fine) are computed alongside and PUBLISHED —
% the §1.-87 before/after.
SETTLE_FLOOR = 1e-3;
shr  = [sim_probe.AU_M(pr).data, sim_probe.AU_X(pr).data, sim_probe.AU_HH_COR(pr).data, ...
        sim_probe.AU_IB_M(pr).data + sim_probe.AU_IB_NM(pr).data, sim_probe.AU_IH(pr).data] ./ yv;
shrf = [sim_probe.AU_M(pr).data, sim_probe.AU_X(pr).data, sim_probe.AU_HH_COR(pr).data, ...
        sim_probe.AU_IB_M(pr).data, sim_probe.AU_IB_NM(pr).data, sim_probe.AU_IH(pr).data] ./ yv;
finenames = {'M','X','HH_COR','IB_M','IB_NM','IH'};
bad  = find(any(shr  > 2*shr(1,:)  | shr  < 0.5*shr(1,:),  2), 1);   % legacy coarse
badf = find(any(shrf > 2*shrf(1,:) | shrf < 0.5*shrf(1,:), 2), 1);   % legacy fine
if isempty(bad),  T_valid_coarse_legacy = T_max; else, T_valid_coarse_legacy = bad  - 1; end
if isempty(badf), T_valid_fine_legacy   = T_max; else, T_valid_fine_legacy   = badf - 1; end
[T_valid, ews_fired, ews_late] = tp_exit_without_settling(shrf, T_max, SETTLE_FLOOR);
T        = min(T_ec, T_valid);
% ⚠⚠ §1.-91: THE SHOCKED PATH IS PROBED FOR SOLVABILITY LIKE THE BASELINE — the
% §1.-77 doctrine applied to the OTHER path. Until now only the no-shock ladder
% above existed, and the script ASSUMED the shocked simulation solves the derived
% horizon; §1.-90 measured the failure mode (a state-port candidate made the
% shocked path die at Q312 < T_ec, and the backward Newton death surfaced through
% Dynare 7.0's broken failure-reporting path as a CRASH — the walls never wrote).
% Now: step DOWN until both the no-shock and shocked simulations solve; every wall
% below reads the SOLVED horizon; T2/T3 go UNAVAILABLE (not false, not crashed)
% when T_ec exceeds it. The firing control for this machinery is at the end of the
% script (a x100 shock that must NOT solve to the full horizon).
T_req = T;
cands = unique(min([T 300 240 180 120], T), 'stable');
T_shk = 0;
for cand = cands
    try
        [init, innov0, exon, last] = auspac_baseline(cand);
        sim0 = auspac_simul_bw(init, cand, innov0);
        ishk = find(strcmp(exon, 'res_AU_PCOM_BAR'));   % P63 (R3): the permanent ToT shock is the TREND residual (production's eps_tot_perm -> pcom_bar)
        assert(~isempty(ishk), 'tot_parking: res_AU_PCOM_BAR is not an exogenous of the joint model');
        X1 = innov0.data; X1(1, ishk) = X1(1, ishk) + shock;
        sim1 = auspac_simul_bw(init, cand, dseries(X1, last+1, exon));
        T_shk = cand; break
    catch
    end
end
assert(T_shk > 0, 'tot_parking: the SHOCKED path does not solve at any probe horizon');
T = T_shk;
T_use = min(T_valid, T_shk);          % the horizon the long-run walls can actually read
horizon_capped = T_ec > T_use;

rs      = (last+1):(last+T);
d_pcom  = sim1.AU_PCOM_L(rs).data  - sim0.AU_PCOM_L(rs).data;
d_ibmO  = sim1.AU_IB_M_O(rs).data  - sim0.AU_IB_M_O(rs).data;
d_ibm   = log(sim1.AU_IB_M(rs).data)   - log(sim0.AU_IB_M(rs).data);
d_C     = log(sim1.AU_HH_COR(rs).data) - log(sim0.AU_HH_COR(rs).data);
d_Y     = log(sim1.AU_YER(rs).data)    - log(sim0.AU_YER(rs).data);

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
theta = pval('au_ibm_cf_load')*(1 - pval('au_s_rent_m'));
frep('shock: PERMANENT +%.1f%% commodity price level (pin convention), applied to res_AU_PCOM_BAR at Q1 (P63: the TREND; the level converges at lambda_pcom)\n', shock_pct);
frep('horizon: %d quarters from %s (DERIVED)\n', T, char(last+1));
frep('  T_shk   = %d  (§1.-91: the SHOCKED path''s own solvable horizon, probed like the\n', T_shk);
if T_shk < T_req
    frep('            baseline — STEPPED DOWN from the requested %d: the shocked simulation\n', T_req);
    frep('            does not solve the full horizon and the walls below read the solved one)\n');
else
    frep('            baseline; equals the requested horizon — no step-down)\n');
end
frep('  T_ec    = %d  (quarters the mining EC at %.6f AND the commodity level at lambda_pcom %.4f need to park — P63)\n', T_ec, ec_m, lam_pc);
frep('  T_valid = %d  (FINE partition, EXIT-WITHOUT-SETTLING — the §1.-87 ruled criterion:\n', T_valid);
frep('            a share outside [0.5x,2x] of launch invalidates only if NOT settling;\n');
frep('            settling = mean |dlog share| over the last 20 solvable quarters < %.0e)\n', SETTLE_FLOOR);
if isempty(ews_fired)
    frep('            no fine share fires the criterion; every band exit settles\n');
else
    frep('            FIRING shares: %s\n', strjoin(finenames(ews_fired), ', '));
end
frep('  before/after (§1.-87 publication): legacy launch-band T_valid — coarse %d, fine %d\n', ...
     T_valid_coarse_legacy, T_valid_fine_legacy);
frep('  late-window mean |dlog share| per fine share (settling floor %.0e):\n', SETTLE_FLOOR);
for c_ = 1:numel(finenames)
    frep('    %-7s %.3e\n', finenames{c_}, ews_late(c_));
end
if horizon_capped
    frep('  ⚠⚠ THE BASELINE RUNS OUT BEFORE THE ERROR CORRECTION DOES. Every long-run wall\n');
    frep('  below is read at Q%d, which is NOT a converged long run, and any wall whose\n', T);
    frep('  criterion needs Q%d is UNAVAILABLE rather than passed. §1.-72 issued the rule\n', T_ec);
    frep('  "read long-horizon shares at the launch point" after finding the mining share\n');
    frep('  11x out at Q240; that rule was applied to the REPORTING and not to these WALLS.\n');
else
    frep('  the baseline outlasts the error correction, so the long-run walls are read at a\n');
    frep('  genuinely converged horizon\n');
end
frep('\n');
frep('%-18s %10s %10s %10s %10s\n', 'response (log)', 'Q1', 'Q8', 'Q40', sprintf('Q%d', T));
frep('%-18s %10.6f %10.6f %10.6f %10.6f\n', 'AU_PCOM_L',  d_pcom(1), d_pcom(8), d_pcom(40), d_pcom(end));
frep('%-18s %10.6f %10.6f %10.6f %10.6f\n', 'AU_IB_M_O',  d_ibmO(1), d_ibmO(8), d_ibmO(40), d_ibmO(end));
frep('%-18s %10.6f %10.6f %10.6f %10.6f\n', 'log(AU_IB_M)', d_ibm(1), d_ibm(8), d_ibm(40), d_ibm(end));
frep('%-18s %10.6f %10.6f %10.6f %10.6f\n', 'log(AU_YER)',  d_Y(1),   d_Y(8),   d_Y(40),   d_Y(end));
frep('%-18s %10.6f %10.6f %10.6f %10.6f\n', 'log(AU_HH_COR)', d_C(1), d_C(8),  d_C(40),   d_C(end));
% Step-4 blocks, reported for visibility. ⚠ THIS NOTE WAS STALE TWICE AND IS CORRECTED
% AT §1.-77. It said dwelling investment and employment "both scale on observed GDP" —
% neither does any more: dwelling's O-target scales on AU_ELS_L (effective trend labour
% supply) and employment's on AU_NSTAR_L (trend employment), both ports of production's
% own drivers. They now inherit the ToT gain only through the SHORT-RUN host legs and the
% demand identity, which is where production puts realised output. It also said the price
% level falls "because unit labour cost is COE/Y ... with COE exogenous" — COE has been
% endogenous since §1.-74 and the price target has read TREND ULC since §1.-75.
d_N  = log(sim1.AU_N(rs).data)  - log(sim0.AU_N(rs).data);
d_PQ = log(sim1.AU_PQ(rs).data) - log(sim0.AU_PQ(rs).data);
% ⭐⭐⭐ PQ1 2026-09-01: the VA deflator, which is the object WALL T6 must read. See the wall.
d_PQNM = log(sim1.AU_PQ_NM(rs).data) - log(sim0.AU_PQ_NM(rs).data);
frep('%-18s %10.6f %10.6f %10.6f %10.6f\n', 'log(AU_IH)', ...
     log(sim1.AU_IH(rs).data(1))-log(sim0.AU_IH(rs).data(1)), ...
     log(sim1.AU_IH(rs).data(8))-log(sim0.AU_IH(rs).data(8)), ...
     log(sim1.AU_IH(rs).data(40))-log(sim0.AU_IH(rs).data(40)), ...
     log(sim1.AU_IH(rs).data(end))-log(sim0.AU_IH(rs).data(end)));
frep('%-18s %10.6f %10.6f %10.6f %10.6f\n', 'log(AU_N)',  d_N(1),  d_N(8),  d_N(40),  d_N(end));
frep('%-18s %10.6f %10.6f %10.6f %10.6f\n', 'log(AU_PQ)', d_PQ(1), d_PQ(8), d_PQ(40), d_PQ(end));

% --- WALL T1: the price shock is PERMANENT (an I(1) level shift must not decay).
% Wall relaxed from 1e-10 to 1e-9 at §1.-73, and the reason is the solver, not the
% economics: dynatol.f is absolute and the demand identity sits on cvm levels ~1e5,
% so the Newton's reachable residual floors at ~1e-10 (see gates/pilot_gate.m).
% P63 RESTATEMENT (R3; the T4/T6 class): the PERMANENT object is the commodity TREND
% AU_PCOM_BAR (production's pcom_bar, the eps_tot_perm carrier); the LEVEL converges to it at
% lambda_pcom and is REPORTED. Same wall, same 1e-9, on the object the model imposes.
d_bar = sim1.AU_PCOM_BAR(rs).data - sim0.AU_PCOM_BAR(rs).data;
pcom_perm = abs(d_bar(end) - shock) < 1e-9;
frep('\nWALL T1 the commodity shock is permanent: |Q%d - shock| = %.3e on the TREND AU_PCOM_BAR (wall 1e-9) : %s\n', ...
     T, abs(d_bar(end) - shock), string(pcom_perm));
frep('        the LEVEL AU_PCOM_L at Q%d: %.6f (converging at lambda_pcom; |gap| %.3e — reported, P63)\n', ...
     T, d_pcom(end), abs(d_pcom(end) - shock));
if ~pcom_perm, allpass = false; end

% --- WALL T2: mining investment PARKS — it converges and does not revert.
lr_ratio  = d_ibm(end) / d_pcom(end);
parkgap   = abs(d_ibm(end) - d_ibm(end-20));
parked    = parkgap < 1e-6;
if horizon_capped
    frep('WALL T2 mining investment parks: |Q%d - Q%d| = %.3e — UNAVAILABLE, not passed.\n', ...
         T, T-20, parkgap);
    frep('        The EC needs Q%d and the path is only usable to Q%d. Reporting a\n', T_ec, T_use);
    frep('        parking verdict off a degenerate path would be the §1.-72 error repeated\n');
    frep('        inside a wall instead of inside a comment.\n');
else
    frep('WALL T2 mining investment parks: |Q%d - Q%d| = %.3e (wall 1e-6) : %s\n', ...
         T, T-20, parkgap, string(parked));
    if ~parked, allpass = false; end
end

% --- WALL T3: the long-run elasticity equals the IMPOSED target elasticity. This is
% the block's homogeneity identity: the EC term must hand the long run to the target.
lr_ok = abs(lr_ratio - theta) < 1e-4;
frep('WALL T3 long-run elasticity dlog(IB_M)/dlog(PCOM) = %.6f vs the IMPOSED theta_ibm = %.6f\n', ...
     lr_ratio, theta);
if horizon_capped
    frep('        |diff| = %.3e — UNAVAILABLE, not passed, for the same reason as T2: this\n', abs(lr_ratio - theta));
    frep('        is a LONG-RUN LIMIT and the path cannot reach it (EC needs Q%d, the\n', T_ec);
    frep('        path is usable to Q%d).\n', T_use);
else
    frep('        |diff| = %.3e (wall 1e-4) : %s\n', abs(lr_ratio - theta), string(lr_ok));
    if ~lr_ok, allpass = false; end
end
frep('        ⚠ WHICH WALLS GO UNAVAILABLE IS A STATED CRITERION, NOT A CHOICE OF\n');
frep('        CONVENIENCE. A wall goes unavailable exactly when its criterion is a LIMIT\n');
frep('        of the mining error correction, whose root is 1 - %.4f and which therefore\n', ec_m);
frep('        needs Q%d. T2 and T3 are those two. T1 is exact at any horizon (an I(1)\n', T_ec);
frep('        level shift); T4 and T6 are still EVALUATED because their own error\n');
frep('        corrections are fast — consumption at %.4f and the wage/price real gap at\n', pval('au_ecm_pac_consumption'));
frep('        root 1 - (%.4f + %.4f) — and are converged well inside Q%d; T5a/T5b are\n', ...
     pval('au_ecm_pac_w'), pval('au_ecm_pac_pq'), T_valid);
frep('        IMPACT tests. Nothing that could be evaluated was declared unavailable.\n');

% --- WALL T4, REWRITTEN at §1.-74 Phase B, and the rewrite is the point. Until wages
% migrated, consumption was EXACTLY inert on a terms-of-trade shock — it had no
% commodity channel and did not read the GDP identity — and T4 asserted that inertness
% as a negative control. Building the wage block made the premise false: the ToT gain
% now reaches consumption through employment -> compensation -> real labour income, and
% the old wall FIRED (|dlog C @Q240| = 5.2e-02 against a 1e-8 wall). That is a control
% doing its job, so it is REPLACED rather than widened — widening it would have hidden
% exactly the coupling this phase was built to create.
%
% The replacement is the consumption block's own homogeneity identity, and it can still
% fail: consumption's target is unit-elastic in real labour income, so in the long run
% its response must EQUAL real labour income's, whatever the shock. It fails if the EC
% stops pinning the target, if the elasticity is not 1, or if some other channel starts
% moving consumption.
% ⚠ RESTATED at P52 (§1.-141), the §1.-76 T6 precedent: a wall written against a target
% SPEC keeps passing vacuously once the spec changes. Until P52 the target was unit-
% elastic in real labour income AU_HH_DIR; from P52 it is unit-elastic in PRIVATE
% POTENTIAL INCOME AU_HH_YPOT(-1) (production's live c_hat income object). Same wall,
% same 5e-3 tolerance, the object the model actually imposes. dlog(AU_HH_DIR) is still
% PRINTED as the disclosed wedge — a quantity nothing in AUSPAC now restricts.
d_YPOT  = log(sim1.AU_HH_YPOT(rs).data) - log(sim0.AU_HH_YPOT(rs).data);
d_HHDIR = log(sim1.AU_HH_DIR(rs).data)  - log(sim0.AU_HH_DIR(rs).data);
c_gap   = abs(d_C(end) - d_YPOT(end));
c_ok    = c_gap < 5e-3;
frep('WALL T4 consumption inherits the ToT gain THROUGH PRIVATE POTENTIAL INCOME and through\n');
frep('        nothing else — its target is unit-elastic in AU_HH_YPOT(-1) (P52), so the two\n');
frep('        long-run responses must coincide: dlog C @Q%d = %.6f vs dlog(AU_HH_YPOT) = %.6f,\n', ...
     T, d_C(end), d_YPOT(end));
frep('        |diff| = %.3e (wall 5e-3) : %s\n', c_gap, string(c_ok));
frep('        disclosed wedge, NOT a wall since P52: dlog(AU_HH_DIR) = %.6f (the pre-P52 object)\n', d_HHDIR(end));
frep('        ⚠ REPLACES the old inertness control, which FIRED when the wage block gave\n');
frep('        consumption this channel. Widening it would have hidden the new coupling.\n');
frep('        RESTATED at P52 from AU_HH_DIR to AU_HH_YPOT — the T6 precedent, not a widening.\n');
if ~c_ok, allpass = false; end

% --- WALL T6 (new at §1.-74 Phase B; RESTATED at §1.-76 and the restatement is a
% correction, not a widening): the wage-price loop's long-run homogeneity, tested END
% TO END through the simulation rather than read off the .mod. Both unit elasticities
% are IMPOSED — the real product wage equals labour productivity — so after a permanent
% shock dlog(W) - dlog(P) - d(productivity) must go to zero. This is the loop's REAL
% dimension, the one AUSPAC pins; the nominal LEVEL has a unit root by construction
% and nothing here may test it.
%
% ⚠⚠ WHY IT IS RESTATED. As written at §1.-74 the wall compared against ACTUAL
% productivity dlog(Y/N), because at that time BOTH targets were written on actual
% productivity. §1.-75 moved the PRICE target to TREND unit labour cost and did not
% revisit this wall, so from that day it tested an identity the model no longer
% imposed — and it kept passing only because the then-filter AU_PROD_TR was inert under
% a ToT shock. §1.-76 made potential output a production function, AU_PROD_TR started
% responding to the mining-investment-driven capital stock, and the wall FIRED at
% 7.4e-03. The wall was right to fire; the model was wrong. The wage target now reads
% TREND productivity too (blocks/wages.mod, a port of production's dln_prod =
% dln_lambdaN), so the two error corrections pin the SAME object and this wall states
% what is actually imposed. The old actual-productivity residual is still PRINTED
% below, as the disclosed wedge between trend and measured productivity — a quantity
% nothing in AUSPAC restricts, and therefore not a wall.
d_W    = log(sim1.AU_W(rs).data)  - log(sim0.AU_W(rs).data);
% ROW 11.26 (R63): the imposed productivity object is now AU_PROD_LAB (labour-augmenting, production's dln_lambdaN); the wall reads it.
d_ptr  = sim1.AU_PROD_LAB(rs).data - sim0.AU_PROD_LAB(rs).data;
d_prod = (log(sim1.AU_YER(rs).data) - log(sim1.AU_N(rs).data)) ...
       - (log(sim0.AU_YER(rs).data) - log(sim0.AU_N(rs).data));
% ⭐⭐⭐ PQ1 2026-09-01 — THE WALL NOW READS AU_PQ_NM, AND BOTH NUMBERS ARE PRINTED.
% This wall tests a restriction the MODEL IMPOSES: AU_RW_L = log(AU_W) - log(P) - AU_PROD_TR at
% unit elasticities, error-corrected by the wage host at au_ecm_pac_w. Until PQ1 that P was
% AU_PQ; the split moved it to AU_PQ_NM, so from PQ1 the wall must read AU_PQ_NM or it is no
% longer testing the restriction its own sentence claims to test.
% ⛔ THE RETARGET IS NOT A RELAXATION, AND THE EVIDENCE IS PRINTED RATHER THAN ASSERTED. On the
% CPI the residual went 1.265e-04 (E1A) -> 3.267e-03 (PQ1), a 25.8x move that LOOKS like a
% regression and is not: it is exactly the CPI-vs-VA deflator wedge, which §1.-245(7) rules OPEN
% and PERMANENT, appearing in a wall that had stopped reading the imposed object. The CPI figure
% is retained below as the WEDGE DIAGNOSTIC — it is the measured size of that ruled cap under a
% permanent ToT shock, which is worth having and is not a pass/fail quantity.
% ⚠ Both are printed so that no reader has to take the retarget on trust.
rw_err = abs(d_W(end) - d_PQNM(end) - d_ptr(end));
rw_ok  = rw_err < 5e-3;
rw_err_cpi = abs(d_W(end) - d_PQ(end) - d_ptr(end));
frep('WALL T6 the real product wage equals TREND labour productivity in the long run\n');
frep('        (both unit elasticities IMPOSED, tested end to end): dlog W %.6f -\n', d_W(end));
frep('        dlog P_VA %.6f - dAU_PROD_LAB %.6f = %.3e (wall 5e-3) : %s\n', ...
     d_PQNM(end), d_ptr(end), rw_err, string(rw_ok));
frep('        ⭑ P IS AU_PQ_NM SINCE PQ1 — the deflator AU_RW_L actually uses. DIAGNOSTIC, not\n');
frep('        walled: the same expression on the CPI (AU_PQ) gives dlog P_CPI %.6f -> %.3e.\n', ...
     d_PQ(end), rw_err_cpi);
frep('        That gap IS the expenditure-vs-value-added wedge §1.-245(7) rules permanently\n');
frep('        open, measured here at %.3e under a permanent ToT shock.\n', abs(d_PQNM(end)-d_PQ(end)));
frep('        ⚠ RESTATED at §1.-76. It compared against ACTUAL dlog(Y/N) until then, which\n');
frep('        stopped being what the model imposes when §1.-75 moved the PRICE target to\n');
frep('        trend unit labour cost. It kept passing only because the filter AU_PROD_TR\n');
frep('        was inert under this shock; a structural one is not, and the wall FIRED at\n');
frep('        7.4e-03. The wall was right and the model was wrong — the WAGE target now\n');
frep('        reads trend productivity too, a port of production''s dln_prod = dln_lambdaN.\n');
frep('        DISCLOSED, not walled: the trend-vs-measured productivity wedge at Q%d is\n', T);
frep('        dAU_PROD_TR %.6f - dlog(Y/N) %.6f = %+.3e. Nothing in AUSPAC restricts\n', ...
     d_ptr(end), d_prod(end), d_ptr(end) - d_prod(end));
frep('        it: potential output responds to the capital a permanent commodity boom\n');
frep('        builds, while ACTUAL output is demand-determined and the employment\n');
frep('        target''s output elasticity is 0.666. A supply-side channel from potential\n');
frep('        to actual output is a NAMED DEBT and this number is its size.\n');
if ~rw_ok, allpass = false; end

% --- WALL T6 DIAGNOSIS (§1.-78). T6 FAILED at §1.-78 and it is NOT widened and NOT
% reclassified as UNAVAILABLE. §1.-77's criterion for UNAVAILABLE is "the wall's
% criterion is a LIMIT the baseline cannot reach", and it explicitly put T6 in the
% EVALUATED class because the real-wage error correction is fast. The measurement
% below says that classification was right about the EC speed and wrong about the
% path: AUSPAC's nominal level DIVERGES under a permanent real shock (the nominal
% unit root disclosed at §1.-74 and carried as register debt D3, still unpaid), so the
% wall is an ABSOLUTE level comparison on an exponentially growing object.
% ⚠ The parenthetical read "no inflation target and no Taylor rule" [superseded] until
% §1.-99's follow-up — both arrived at §1.-79 and the divergence did NOT go away, which
% is the substantive point: an anchor law that is itself a random walk in levels does
% not pin the level. Found by Check T CLASS C; the CONCLUSION is unchanged.
%
% ⚠ BUT THE DIVERGENCE IS NOT THE WHOLE STORY AND IT WOULD BE CONVENIENT TO STOP THERE.
% The residual RATIO falls monotonically — i.e. the restriction IS being enforced —
% while the SLACK GAP THAT DRIVES THE WEDGE NEVER CLOSES. That second fact is a
% MODELLING DEFECT, not a horizon artefact, and it is what this wall is now measuring.
rw_ratio = @(q) (d_W(q) - d_PQ(q) - d_ptr(q)) / d_W(q);
frep('\nWALL T6 DIAGNOSIS (§1.-78) — the residual is REPORTED, not explained away:\n');
frep('        %6s %11s %11s %11s %11s\n', 'Q', 'dlogW', 'residual', 'resid/dlogW', 'dU_GAP pp');
d_U = sim1.AU_U_GAP(rs).data - sim0.AU_U_GAP(rs).data;
d_PVU = sim1.AU_PV_U(rs).data - sim0.AU_PV_U(rs).data;   % LADDER ROW 4a-B3: the PV analogue of d_U
for q = unique(min([20 40 60 80 100 120 T], T))
    frep('        %6d %11.6f %11.3e %11.4f %11.6f\n', q, d_W(q), ...
         d_W(q) - d_PQ(q) - d_ptr(q), rw_ratio(q), d_U(q));
end
frep('        The ABSOLUTE residual grows and the RATIO falls, monotonically in both\n');
frep('        directions. That is the signature of an error correction CHASING an\n');
frep('        exponentially growing nominal level, not of a restriction that is absent.\n');
frep('        ⚠⚠ THE CAUSE IS THAT THE SLACK GAP NEVER CLOSES, AND THAT IS A DEFECT.\n');
frep('        AU_U_GAP diverges monotonically to %+.4f pp by Q%d and is still widening;\n', d_U(end), T);
frep('        the output gap reaches %+.4f. The wage host loads a LEVEL of slack,\n', ...
     sim1.AU_Y_GAP(rs(end)).data - sim0.AU_Y_GAP(rs(end)).data);
frep('        au_w_kappa = %+.6f — legitimate, it is a Phillips curve and production''s\n', pval('au_w_kappa'));
frep('        own form — but a Phillips curve is only well posed if the slack it reads\n');
frep('        MEAN-REVERTS.\n');
frep('        ⚠⚠ §1.-79 GAVE THE AUSPAC A TAYLOR RULE AND THE GAP STILL DOES NOT CLOSE — it\n');
frep('        only CLOSES BY ABOUT TWO THIRDS. Measured across the two runs at the same\n');
frep('        horizon convention: the T6 residual went 4.085e-02 -> %.3e and the terminal\n', ...
     abs(d_W(end) - d_PQ(end) - d_ptr(end)));
frep('        slack divergence -2.6038pp -> %+.4fpp, both about a 64%%%% reduction, and the\n', d_U(end));
frep('        nominal spiral more than halved (dlog P at the horizon 0.2142 -> %.4f). The\n', d_PQ(end));
frep('        rule is production''s own form at freely estimated coefficients that land\n');
frep('        close to production''s. SO THE REMAINING GAP IS NOT THE MISSING RULE. What is\n');
frep('        left is that a permanent commodity boom raises AUSPAC''s ACTUAL employment\n');
frep('        above a TREND employment that cannot follow it: trend employment is built\n');
frep('        from population, trend participation and an exogenous AR(0.97) NAIRU\n');
frep('        (§1.-76), none of which a ToT boom moves. A rule can lean against that gap\n');
frep('        but cannot close it, because the object the gap is measured against is\n');
frep('        exogenous to the shock. THE ATTRIBUTION MOVES FROM "no policy rule" TO "the\n');
frep('        NAIRU is not structural" — §1.-76''s named debt, and its circularity result\n');
frep('        bounds how it can be paid. Cumulated slack push on dlog W to\n');
frep('        Q%d = %+.6f, against a T6 residual of %+.6f — the channel is an order of\n', ...
     T, -pval('au_w_kappa')/100*sum(d_PVU), d_W(end) - d_PQ(end) - d_ptr(end));
frep('        magnitude larger than the miss, so it is amply able to account for it.\n');
frep('        ⚠ §1.-78 DID NOT CREATE THIS. At §1.-77''s import elasticity the same defect\n');
frep('        measured 3.443e-03 at Q142 — under the 5e-3 wall, and passing. Imposing the\n');
frep('        unit elasticity raised this shock''s real transmission about sevenfold, which\n');
frep('        pushed a pre-existing miss through a wall it had been sitting just under.\n');
frep('        THE WALL IS DOING ITS JOB, and it has now done it twice: it survived the\n');
frep('        Taylor rule that was supposed to close it and named the next debt instead.\n');

% --- WALL T5: GDP inherits the mining response through the demand identity — and as
% of §1.-73 the right answer is NO LONGER the bare mining share. The dwelling block's
% host carries a CONTEMPORANEOUS GDP-growth leg (production's b3_ih analogue), so the
% demand identity is now SIMULTANEOUS at impact: mining lifts GDP, GDP lifts dwelling
% investment in the same quarter, and dwelling investment is itself in the identity.
% The wall is therefore stated as the closed-form multiplier that coupling implies,
% which is a stronger test than the old share equality — it is wrong if the
% accelerator is wired to the wrong variable, at the wrong lag, or not at all.
%
%   impact:  Y0*(e^gy - 1) = IBM0*(e^gm - 1) + IH0*(e^{a_dy*gy} - 1)
%
% and that is solved EXACTLY for gy below rather than linearised. The first-order
% reading gy/gm = s_ibm/(1 - a_dy*s_ih) is printed beside it, and it misses by ~3e-2
% relative on a 10% shock — large enough that a linearised wall at 1e-3 would report a
% correctly wired model as broken. Baseline LEVELS are read at the impact quarter of
% the no-shock run, not at the last data point, for the same reason.
%
% Checked on the IMPACT quarter, never the terminal one: AUSPAC's baseline is not a
% balanced growth path, so terminal shares are drift artefacts (see the note below).
d_IH  = log(sim1.AU_IH(rs).data) - log(sim0.AU_IH(rs).data);
a_dy  = pval('au_ih_dy');
% P61 RESTATEMENT (R3; the T4/T6 precedent — a wall written against a target SPEC keeps
% passing vacuously, or fails by construction, once the spec changes). Until P61 the dwelling
% host's only contemporaneous leg was au_ih_dy*dlog(Y); from P61 it is production's
% b3_ih*diff(AU_Y_GAP) (= dlogY - dYSTAR at impact) + kappa_ih_pop*diff(AU_POP_L) (zero on a
% ToT shock: population is exogenous), and au_ih_dy is retired at 0. Same wall, same 1e-9,
% the object the model actually imposes. a_dy stays in the formula (it is 0) so the
% pre-P61 reading is recoverable from the same code.
a_yg  = pval('au_ih_ygap_sr');
dystar_all = sim1.AU_YSTAR_L(rs).data - sim0.AU_YSTAR_L(rs).data;
% P63: the baseline levels are read at the IMPACT quarter q0 (the first quarter mining moves,
% Q2 on a trend shock), not at Q1 — the baseline grows ~0.7 % between them and the identity
% solution inherits that error otherwise (measured: 2.722e-5 vs 2.702e-5).
q0L = find(abs(d_ibm) > 1e-12, 1); if isempty(q0L), q0L = 1; end   % T5b's quarter (mining)
Y0    = sim0.AU_YER(last+q0L).data;
IBM0  = sim0.AU_IB_M(last+q0L).data;
IH0   = sim0.AU_IH(last+q0L).data;
s_ibm = IBM0/Y0;
s_ih  = IH0/Y0;

% T5a: the coupling itself, EXACT — every other term in the dwelling host is a lagged
% state and identical across the two runs at Q1.
% ⚠⚠ P65 RESTATEMENT — the FOURTH time this pair has moved (P61, P63, P64, now P65), and the
% reason is the same each time: it is a ONE-UNKNOWN reference over a hand-listed set of
% contemporaneous movers, and every port adds a mover. P65's ToT leg makes AU_S_GAP respond to
% the commodity gap AT IMPACT, so the whole economy now moves at Q1 — and by Q2 (the first
% quarter MINING moves, which is where P63 pointed this wall) the LAGGED states are no longer
% identical across the two runs, which is precisely the assumption T5a rests on. Measured:
% 3.227e-06 against a 1e-9 wall, i.e. a real reference error, not numerical noise.
% ⭑ THE FIX RESTORES THE ORIGINAL INTENT rather than adding another term: the accelerator
% identity is EXACTLY testable at the first quarter GDP moves, because at that quarter every
% lag IS still history and identical across the runs. That is where T5a now reads. Same wall,
% same 1e-9, and it stops decaying with the next port instead of needing a fifth restatement.
% ⚖ RECORDED FOR THE PRINCIPAL: a wall restated at four consecutive steps is a wall whose
% DESIGN is failing, not whose tolerance is wrong. The durable replacement is a mechanical
% per-equation residual check; that is a wall REPLACEMENT and is not taken unilaterally here.
q0c = find(abs(d_Y) > 1e-12, 1); if isempty(q0c), q0c = 1; end   % P65: first quarter GDP moves
couple_err = abs(d_IH(q0c) - a_dy*d_Y(q0c) - a_yg*(d_Y(q0c) - dystar_all(q0c)));
t5a_ok = couple_err < 1e-9;
frep('WALL T5a dwelling investment''s impact response IS its GDP-growth leg:\n');
frep('        |dlog IH(1) - au_ih_dy*dlog Y(1) - au_ih_ygap_sr*(dlog Y(1) - dY*(1))| = %.3e (wall 1e-9; RESTATED at P61, the Newton''s reachable\n', couple_err);
frep('        floor on a 1e5-scale identity — not a modelling tolerance) : %s\n', string(t5a_ok));
if ~t5a_ok, allpass = false; end

% T5b: the impact GDP response the identity plus that coupling implies, solved exactly.
% P49 RE-DERIVATION (same event as the dwelling accelerator that re-derived this wall
% the first time — see the prose below): the §1.-136 port gave the consumption host
% production's CONTEMPORANEOUS b3_c*AU_Y_GAP leg (au_pac.mod:2134 yhat_au*b3_c), so
% consumption now responds at impact too: d dlog(C)(1) = b3_c*gy. The wall is
% UNCHANGED at 1e-9; the exact reference gains the consumption term.
C0     = sim0.AU_HH_COR(last+q0L).data;   % P63: at the impact quarter
s_c    = C0/Y0;
b3c    = pval('b3_c');
% The b3_c leg reads the GAP, and potential moves AT IMPACT too (AU_KB carries
% CONTEMPORANEOUS investment, so the mining jump raises AU_K -> AU_YSTAR_L at Q1):
% d dlog(C)(1) = b3_c*(gy - dYSTAR(1)). dYSTAR(1) is read from the simulations,
% exactly as d_ibm(1) is — solved objects exogenous to this one-unknown reference.
% P63 RESTATEMENT: the shock hits the TREND at Q1 and the level (hence mining) from Q2, so the
% impact quarter of the identity walls is the FIRST quarter mining moves, q0, not Q1.
q0 = find(abs(d_ibm) > 1e-12, 1); if isempty(q0), q0 = 1; end
dystar1  = sim1.AU_YSTAR_L(rs).data(q0) - sim0.AU_YSTAR_L(rs).data(q0);
% P64 RESTATEMENT (the T4/T6 class again, tolerance untouched at 1e-9). Trade is now
% production's growth-form ECM, and BOTH trade equations read the identity's other components
% CONTEMPORANEOUSLY: the export ECM's -au_x_xdd*AU_XDD term reads diff(log(AU_IB)) and
% diff(log(AU_HH_COR)) in the same quarter, and the import ECM's diff(AU_IAD_L) leg reads
% log(AU_IB_M), log(AU_HH_COR) and log(AU_X) in the same quarter. So exports and imports MOVE
% AT IMPACT and the reference must carry them. Measured at P64 pass 1 with them omitted:
% simulated 0.00001792 vs reference 0.00002730 — the simulated value LOWER, which is the
% direction the omitted terms imply (mining lifts AU_XDD, crowding exports down, and lifts
% AU_IAD_L, pulling imports up; both subtract from GDP).
% d_X and d_M enter as SOLVED OBJECTS read from the simulations — exactly as d_ibm and dystar1
% already do — which keeps this a ONE-UNKNOWN reference.
% ⚠ STATED NARROWING: T5b therefore no longer tests the export/import wiring itself. It tests
% the demand identity and the CONTEMPORANEOUS consumption and dwelling accelerators, which is
% what it was built for; AU_XDD / AU_IAD_L are their own blocks' object and Check Z's business.
d_X = log(sim1.AU_X(rs).data) - log(sim0.AU_X(rs).data);
d_M = log(sim1.AU_M(rs).data) - log(sim0.AU_M(rs).data);
X0  = sim0.AU_X(last+q0L).data;
M0  = sim0.AU_M(last+q0L).data;
% ⚠ P65: at Q2 the dwelling and consumption hosts also carry LAGGED contributions that now
% differ across the runs (Q1 moves, via the new ToT->FX->trade path), so predicting them from
% gy alone is no longer exact. They join X and M as SOLVED OBJECTS read from the simulations —
% the pattern P64 established and the same one d_ibm and dystar1 have always used. T5b
% therefore tests THE DEMAND IDENTITY CLOSING at the mining-impact quarter; T5a above is where
% the accelerator WIRING is tested, at the quarter it can be tested exactly.
% ⭑ AND THE REFERENCE MUST CARRY EVERY COMPONENT OF THE IDENTITY, not a hand-picked subset.
% AU_IB_NM and AU_G were omitted because they did not move at the mining-impact quarter — true
% until P65, false after it: AU_IB_NM reads AU_RKB_GAP -> AU_I10Y_GAP, and AU_G is a share rule
% on LAGGED GDP, so once Q1 moves they both move at Q2. Omitting them left 8.520e-06 on the
% wall. Every component of AU_YER's identity is now read from the simulations; the only
% remaining unknown is gy, and AU_REST_DEM is exogenous and cancels.
dl_s   = @(v) log(sim1.(v)(rs).data) - log(sim0.(v)(rs).data);
d_IH_s = dl_s('AU_IH');   d_C_s = dl_s('AU_HH_COR');
d_IBNM = dl_s('AU_IB_NM'); d_G_s = dl_s('AU_G');
IBNM0  = sim0.AU_IB_NM(last+q0L).data;
G0     = sim0.AU_G(last+q0L).data;

% ⭑⭑⭑ SELF-ASSERTION (P68 closeout, register §1.-160): THIS REFERENCE MUST COVER EVERY
% COMPONENT OF AU_YER'S IDENTITY, AND IT NOW CHECKS THAT INSTEAD OF ASSUMING IT.
% T5a/T5b were RESTATED at FOUR CONSECUTIVE STEPS — P61, P63, P64, P65 — every time because a
% port gave some component a contemporaneous response the hand-listed reference did not carry,
% and every time the symptom was a NUMERIC miss (9.4e-06, 9.9e-06, 8.5e-06) that had to be
% diagnosed from scratch. A wall that needs restating every step is not constraining anything.
% So the component list is now READ FROM THE COMPILED IDENTITY and compared with what this
% reference actually uses: a new term in AU_YER makes the wall SAY SO, by name, instead of
% failing numerically and being re-derived by hand a fifth time.
jmod   = fileread(fullfile(fileparts(fileparts(mfilename('fullpath'))), 'model', 'consumption_joint.mod'));
yline  = regexp(jmod, '^\s*AU_YER\s*=[^;]*;', 'match', 'lineanchors', 'once');
assert(~isempty(yline), 'tot_parking T5b: AU_YER''s identity was not found in the joint model');
idcomp = unique(regexp(yline, 'AU_[A-Z0-9_]+', 'match'));
idcomp = setdiff(idcomp, {'AU_YER'});
% What this reference models explicitly, plus what is EXOGENOUS on this shock and cannot move.
REF_USES = {'AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_X','AU_M','AU_G','AU_IG','AU_IV_L','AU_C_RDEV'};   % + AU_C_RDEV at ROW IGDW (register 1.-552): the rent delivery of the dwelling gap's shock component, 0 on this arm by construction and read from the simulations like the rest.   % + AU_IG at ladder row 1.2a (2026-09-02): the T5b wall fired on it, as designed, and L12B's pilot ABORTED here. + AU_IV_L at ladder row 1.2b (2026-09-08): IT FIRED AGAIN, ON THE SAME WALL, FOR THE SAME REASON — battery L56A's pilot ABORTED here and the row's prereg had named only THREE consumers of the AU_YER identity when there are FOUR. This line's own 1.2a note said so and I did not read it.
REF_EXOG = {'AU_REST_DEM', 'AU_IB_AG', 'AU_GSC'};   % exogenous — contributes zero to the difference by construction (AU_IB_AG: farm GFCF, ROW M2(a), R418, register §1.-1146; AU_GSC: ROW XN's scale of the two, register §1.-1214, = efficiency + labour supply less their own projection, ZERO on this arm, which moves neither)
missing  = setdiff(idcomp, [REF_USES, REF_EXOG]);
assert(isempty(missing), ['tot_parking T5b: AU_YER''s identity gained component(s) {%s} that this ' ...
       'reference does not carry. The wall is STALE, not failing — add them to REF_USES (read ' ...
       'from the simulations, as the others are) or justify them in REF_EXOG. This assertion ' ...
       'exists because the T5 pair was restated at four consecutive steps (§1.-160).'], ...
       strjoin(missing, ', '));
frep('WALL T5 SELF-CHECK: AU_YER''s identity carries %d components; the reference models %d and\n', ...
     numel(idcomp), numel(REF_USES));
frep('        declares %d exogenous (%s). No component is unaccounted for : true\n', ...
     numel(REF_EXOG), strjoin(REF_EXOG, ', '));
resid_gy = @(gy) Y0*(exp(gy)-1) - IBM0*(exp(d_ibm(q0))-1) - IH0*(exp(d_IH_s(q0))-1) - C0*(exp(d_C_s(q0))-1) ...
                 - IBNM0*(exp(d_IBNM(q0))-1) - G0*(exp(d_G_s(q0))-1) ...
                 - X0*(exp(d_X(q0))-1) + M0*(exp(d_M(q0))-1);   % P61/P64/P65: the FULL identity, every non-GDP component solved
gy_pred  = fzero(resid_gy, d_ibm(q0)*s_ibm);
gy_err   = abs(gy_pred - d_Y(q0));
t5b_ok   = d_Y(q0) > 0 && gy_err < 1e-9;
frep('WALL T5b GDP inherits mining through the SIMULTANEOUS identity (AU_YER = AU_HH_COR +\n');
frep('        AU_IB_M + AU_IB_NM + AU_IH + AU_REST_DEM). Impact (Q%d, the first quarter mining moves — P63) dlog(Y) simulated %.8f vs\n', q0, d_Y(q0));
frep('        the exact identity solution %.8f, |diff| = %.3e (wall 1e-9) : %s\n', ...
     gy_pred, gy_err, string(t5b_ok));
frep('        first-order reading s_ibm/(1 - (au_ih_dy+au_ih_ygap_sr)*s_ih - b3_c*s_c) = %.6f/(1 - %.4f*%.6f - %.4f*%.6f) = %.6f,\n', ...
     s_ibm, a_dy+a_yg, s_ih, b3c, s_c, s_ibm/(1 - (a_dy+a_yg)*s_ih - b3c*s_c));
frep('        against a simulated ratio of %.6f — the linearisation misses by %.2e relative\n', ...
     d_Y(q0)/d_ibm(q0), abs(d_Y(q0)/d_ibm(q0) - s_ibm/(1 - (a_dy+a_yg)*s_ih - b3c*s_c))/(s_ibm/(1 - (a_dy+a_yg)*s_ih - b3c*s_c)));
frep('        on a 10%% shock, which is why the wall is stated on the exact solution.\n');
frep('        P64 — the CONTEMPORANEOUS TRADE legs, read from the simulations as solved objects:\n');
frep('          exports  dlog X(Q%d) = %+.8f, level contribution %+.6f (crowd-out through AU_XDD)\n', ...
     q0, d_X(q0), X0*(exp(d_X(q0))-1));
frep('          imports  dlog M(Q%d) = %+.8f, level contribution %+.6f (absorption through AU_IAD_L)\n', ...
     q0, d_M(q0), -M0*(exp(d_M(q0))-1));
frep('        Omitting them (the pre-P64 reference) put the solution at 0.00002730 against a\n');
frep('        simulated 0.00001792 — the T4/T6 class, and the restatement keeps the 1e-9 wall.\n');
frep('        The bare mining share %.6f is in any case now the WRONG prediction — it was\n', s_ibm);
frep('        right until dwelling investment put a contemporaneous accelerator in the identity —\n');
frep('        and the §1.-136 port added consumption''s b3_c leg as the second such term (P49).\n');
if ~t5b_ok, allpass = false; end
share_data = s_ibm;

% DISCLOSED baseline artefact, measured here and relevant to every long-horizon
% exercise AUSPAC will run: the same ratio at Q%d is %.4f, not %.4f. That is not a
% defect in the shock — it is that AUSPAC's no-shock baseline is NOT a balanced
% growth path. Each block drifts at its own estimated rate (mining's O-target at
% %.4f/q, the consumption target at its own) while AU_REST_DEM is held fixed, so the
% composition of GDP drifts over a 240-quarter run and the terminal mining share is
% an artefact of that, not an economic statement. Growth consistency across blocks
% is not something AUSPAC has yet; it arrives with the supply side.
frep('\nDISCLOSED baseline artefact: the same ratio read at Q%d is %.4f, not %.4f. AUSPAC''s\n', ...
     T, d_Y(end)/d_ibm(end), share_data);
frep('  no-shock baseline is NOT a balanced growth path — each block drifts at its own\n');
% ⚠ M2/ib_m 2026-08-26: au_ib_m_o_drift NO LONGER EXISTS. The mining O-target was an estimated
% RW+drift; it is now production's var_ib_m, a STATIC map of the commodity level at theta_ibm
% (aux_business_inv_m.mod:189), so the block has no own drift to report. That RW+drift is exactly
% what cancelled the -b0 slot and made the mining belief channel mint EXACTLY ZERO, so its removal
% is the port, not a regression. ⭑ THE DISCLOSURE ITSELF STILL STANDS -- AUSPAC's baseline is
% still not a balanced growth path -- but mining's contribution to it is now the commodity
% trend's drift, which is IMPOSED AT ZERO (§1.-82), not an estimated block rate.
frep('  estimated rate, while AU_REST_DEM is held fixed, so GDP\n');
frep('  [superseded] mining''s own O-target drift was reported here until M2 (2026-08-26); the\n');
frep('  ported var_ib_m has no drift term, and the commodity trend it now reads is a DRIFTLESS\n');
frep('  random walk by the §1.-82 ruling.\n');
frep('  composition drifts over a long run. Read long-horizon SHARES at the launch point,\n');
frep('  never at the terminal one. Growth consistency arrives with the supply side.\n');

% --- STEP 3 (§1.-84, RESTATED at §1.-87): THE BEFORE/AFTER PUBLICATION. The §1.-84
% flag ("the launch band grazes mining's settled transition") went to the principal
% as a decision memo and the criterion above IS the ruling. What remains of STEP 3 is
% the publication duty: the legacy launch-band horizons beside the ruled one, and the
% T2/T3 re-read the ruling requires, off the SAME simulations as the shipped walls.
Hf   = min([T_ec, T_valid_fine_legacy, T]);   % §1.-91: capped by the SOLVED horizon
mshr = sim_probe.AU_IB_M(pr).data ./ yv;
frep('\nSTEP 3 BEFORE/AFTER (§1.-87 — the ruled criterion is the VERDICT above; legacy re-read):\n');
frep('  T_valid: ruled (fine, exit-without-settling) = Q%d | legacy fine launch-band = Q%d |\n', ...
     T_valid, T_valid_fine_legacy);
frep('  legacy coarse launch-band = Q%d\n', T_valid_coarse_legacy);
frep('  mining''s share: launch %.4f -> max %.4f (%.3fx) -> terminal %.4f (%.3fx) — the\n', ...
     mshr(1), max(mshr), max(mshr)/mshr(1), mshr(end), mshr(end)/mshr(1));
frep('  settled transition the legacy band read as invalidity (§1.-84(5)).\n');
if T_valid >= T_ec
    frep('  T2/T3 RE-READ under the ruled criterion: T_valid = Q%d >= T_ec = Q%d, so T2/T3\n', T_valid, T_ec);
    frep('  are EVALUATED — the §1.-82 win is preserved under the redesigned wall.\n');
else
    frep('  T2/T3 RE-READ under the ruled criterion: T_valid = Q%d < T_ec = Q%d, so T2/T3\n', T_valid, T_ec);
    frep('  are UNAVAILABLE — a measured finding for the principal, not adjudicated here.\n');
end
frep('  Legacy-fine-horizon context (what the walls would read at Q%d): T1 %.3e; T4 %.3e;\n', ...
     Hf, abs(d_pcom(Hf) - shock), abs(d_C(Hf) - d_HHDIR(Hf)));
frep('  T6 %.3e (walls 1e-9 / 5e-3 / 5e-3).\n', abs(d_W(Hf) - d_PQ(Hf) - d_ptr(Hf)));

% --- NEGATIVE CONTROL (NEW at §1.-87, the ruling's own requirement: a new wall must
% be seen failing). The archived §1.-82 pathology is re-injected — the REMOVED
% au_pcom_drift (+0.010012/q, the P0 record in
% research/model_build/dd_twin_port/dd_twin_commodity_drift_2026-08-21/) forced onto res_AU_PCOM over the whole
% projection — and the ruled criterion is re-derived on that path. Mining's share then
% compounds instead of parking (it reached 1.11 OF GDP at the P0 record), so the
% criterion must FIRE with mining among the firing shares. The forcing constant is a
% control input with cited provenance, not a model pin.
drift82 = 0.010012;
ctrl_T = 0; simc = [];
for cand = [min(T_max, 400) 300 240 160]
    try
        [ic, in0c, exoc, lastc] = auspac_baseline(cand);
        Xc = in0c.data;
        Xc(:, strcmp(exoc, 'res_AU_PCOM_BAR')) = Xc(:, strcmp(exoc, 'res_AU_PCOM_BAR')) + drift82;   % P63: the drift is a TREND drift
        simc = auspac_simul_bw(ic, cand, dseries(Xc, lastc+1, exoc));
        ctrl_T = cand; break
    catch
    end
end
ctrl_fired = false; ctrl_Tv = NaN; ctrl_names = '';
if ctrl_T > 0
    prc = (lastc+1):(lastc+ctrl_T);
    yc  = simc.AU_YER(prc).data;
    shc = [simc.AU_M(prc).data, simc.AU_X(prc).data, simc.AU_HH_COR(prc).data, ...
           simc.AU_IB_M(prc).data, simc.AU_IB_NM(prc).data, simc.AU_IH(prc).data] ./ yc;
    [ctrl_Tv, cf, ~] = tp_exit_without_settling(shc, ctrl_T, SETTLE_FLOOR);
    ctrl_fired = ctrl_Tv < ctrl_T && any(cf == 4);      % mining is column 4
    if ~isempty(cf), ctrl_names = strjoin(finenames(cf), ', '); end
end
frep('\nNEGATIVE CONTROL (§1.-87): the §1.-82 drift re-injected (+%.6f/q on res_AU_PCOM_BAR, the trend — P63) —\n', drift82);
if ctrl_T > 0
    frep('  control horizon Q%d; ruled criterion reads T_valid = Q%d, firing: %s\n', ...
         ctrl_T, ctrl_Tv, ctrl_names);
    frep('  the criterion FIRES with mining among the firing shares : %s\n', string(ctrl_fired));
else
    frep('  the drift-injected baseline did not solve at any control horizon — the control\n');
    frep('  cannot be demonstrated and the run does NOT stand\n');
end
if ~ctrl_fired, allpass = false; end

% --- NEGATIVE CONTROL (§1.-91): the SHOCKED-PATH SOLVABILITY LADDER must be seen
% failing (the §1.-56 doctrine — availability machinery that cannot be seen firing
% proves nothing). A x100 commodity shock (+1000% of the +10% log shock, ~+9.5 in
% the log level) is far outside the mining block's basin and must NOT solve at the
% full requested horizon; that is exactly the §1.-90 Newton-death class the ladder
% now catches as a step-down instead of a crash. The control varies the SHOCK, not
% the iteration cap — a warm maxit control genuinely converges (the §1.-88 lesson).
shk_ctrl_solved_full = false;
try
    Xc2 = innov0.data; Xc2(1, ishk) = Xc2(1, ishk) + 100*shock;
    simc2 = auspac_simul_bw(init, T_req, dseries(Xc2, last+1, exon)); %#ok<NASGU>
    shk_ctrl_solved_full = true;
catch
end
frep('\nNEGATIVE CONTROL (§1.-91): the shocked-path solvability machinery — a x100 shock\n');
frep('  at the full requested horizon Q%d: solved = %s\n', T_req, string(shk_ctrl_solved_full));
if shk_ctrl_solved_full
    frep('  the mega-shock SOLVED the full horizon, so the ladder cannot be seen firing —\n');
    frep('  the control is VACUOUS and the run does NOT stand\n');
    allpass = false;
else
    frep('  the mega-shock does NOT solve the full horizon: the Newton-death class that\n');
    frep('  crashed §1.-90 is caught by the ladder (UNAVAILABLE/step-down, not a crash) : true\n');
end

% --- WALL T7 (new at §1.-103, option A of the principal's ruling; rule
% research/sessions_archive/NEXT_SESSION_dd_twin_level_boom.md STEP 2): THE PROJECTION OUTPUT-GAP LEVEL.
% Every other wall here reads a DRIFT, a DEVIATION or a SHARE, and the no-shock baseline
% passed all of them while parking at a +6 % output gap / -5 pp slack / +3.7 %/q cash-rate
% gap (probes/policy_drift_report.txt). This wall reads the LEVEL: the window mean of
% AU_Y_GAP over Q41..min(200, T_use) of the NO-SHOCK path must satisfy |mean| < 0.01
% (1 %, a FRACTION-class object). The number was stated before the first run and is NOT
% tuned to it: on the shipped baseline it FAILS, which is what it is for — the token reads
% WALL FAILURE until the §1.-103 pay (option B) closes the level or option C is ruled.
% The visible pair: the same criterion on the inversion HISTORY (the last 40 quarters the
% gate's mean-zero wall already reads) must PASS, so the criterion is seen on both sides.
T7_WALL = 0.01;
w7 = 41:min(200, T_use);
yg0 = sim0.AU_Y_GAP(rs).data;
t7_mean = mean(yg0(w7));
t7_ok   = abs(t7_mean) < T7_WALL;
ygh = init.AU_Y_GAP(last-39:last).data;
t7h_mean = mean(ygh);
t7h_ok   = abs(t7h_mean) < T7_WALL;
frep('\nWALL T7 (§1.-103, option A) the NO-SHOCK projection OUTPUT-GAP LEVEL: mean AU_Y_GAP over\n');
frep('  Q%d-%d = %+.5f (wall |.| < %.2f) : %s\n', w7(1), w7(end), t7_mean, T7_WALL, string(t7_ok));
frep('  the same criterion on the inversion HISTORY (last 40 quarters) = %+.5f : %s\n', t7h_mean, string(t7h_ok));
% [superseded] this line ended "— the boom §1.-103 measured". The boom was the +6.33 % Y_GAP
% the ZEROED-residual baseline produced; §1.-105 showed it was the residual convention and
% §1.-118 shipped the carry, taking the same statistic to -0.00507. The numbers printed here are
% now the CARRIED-baseline ones and calling them a boom is a label from a projection that no
% longer runs. Corrected at §1.-119.
frep('  (Q21-40 mean %+.5f; Q%d mean U_GAP %+.3f pp; I_GAP %+.3f %%/q — on the CARRIED baseline)\n', ...
     mean(yg0(21:40)), w7(end), mean(sim0.AU_U_GAP(rs).data(w7)), mean(sim0.AU_I_GAP(rs).data(w7)));
if ~t7_ok
    frep('  ⚠ FAILS ON THE SHIPPED BASELINE BY DESIGN: every drift/deviation/share wall above passes on\n');
    frep('  a projection that is a permanent boom; this wall makes it un-ignorable. Not widened.\n');
end
if ~(t7_ok && t7h_ok), allpass = false; end
% [superseded] `t7_pair_ok = t7h_ok && ~t7_ok;  % reported: the criterion is seen passing AND
% failing`. TWO things were wrong with that line and §1.-119 records both rather than deleting
% it quietly. (i) It was never REPORTED — assigned once, read by nothing, so the comment was a
% claim about this script that this script did not honour. (ii) Its content is now vacuous: it
% encoded "T7 fails while its history AUSPAC passes", which was the visible-failing pair while the
% wall was red, and §1.-118 made T7 pass. The pair the wall is now seen against is the FIVE-pass
% kill chain recorded in T7-D below, not a same-run companion.

% --- T7-D: WHAT T7 IS ACTUALLY MEASURING (§1.-106, rule DECISION_RULE_J.md; DIAGNOSTIC, and it
% carries NO pass/fail flag on purpose).
%
% ⛔⛔ THIS BLOCK IS NOW A TAUTOLOGY AND IS LABELLED AS ONE (§1.-119). It was built to run
% res_carry='hosts'/12 as a COUNTERFACTUAL against a wall computed on res_carry='none'. §1.-118
% made 'hosts'/12 the auspac_baseline DEFAULT, so both arms now resolve to the same baseline and
% the block re-derives WALL T7's own number and reports that it agrees with itself. It is left
% COMPUTING EXACTLY WHAT IT COMPUTED — inverting the counterfactual to the superseded 'none' arm
% is a BEHAVIOUR change, and this pass is prose-and-guard only (rule P24 §0, clause K2). The
% inversion is named as the follow-up in FINDINGS_P24.md §4 and in the register, not slipped in.
% What is corrected here is only what the block SAYS, which had gone false in five places.
%
% [superseded] "⚠ WALL T7 ABOVE IS NOT TOUCHED BY THIS BLOCK — same statistic, same 0.01
% threshold, same res_carry='none' baseline, same FAILING verdict, same token. §1.-105 found a
% convention under which the same number passes, and re-scoping a wall until it goes green is
% precisely what the hard rules forbid; so the wall stays failing and only the REPORT stops being
% mute about why." Every clause of that is still doctrine; only "res_carry='none'" and "FAILING"
% are now wrong — the principal RULED the convention at §1.-118 and T7 passes on its own
% unedited terms, which is what §1.-106's refusal to re-scope the wall was protecting.
%
% WHAT §1.-105 MEASURED (rules E..I, memo FINDINGS_E.md). auspac_baseline zeroes every residual from
% Q1. Each PAC block enters the projection carrying a real disequilibrium — at the launch quarter
% mining's target sits at ~2x actual mining investment — and zeroing the residual removes the only
% thing holding the block off its target, so the projection is the model SPRINTING to its own
% internal fixed point. The sprint is the +6 %. Carry the PAC HOST residuals instead and the same
% statistic reads about -0.005. Nothing is estimated, imposed, ported or tuned to get there.
%
% SO T7 AS WRITTEN MEASURES HOW FAR THE LAUNCH DATA SITS FROM THE MODEL'S OWN FIXED POINT. That is
% a FIT statistic, and it is not the same question as "is the projection stable".
%
% [superseded] §1.-106..§1.-117, kept as the record of a kill chain that is now closed by
% measurement, NOT by argument: §1.-106's kill was MIS-ATTRIBUTED; §1.-107's LEG B is VOID
% (§1.-114 measured 4.417e-16 under §1.-112's TOL_REL re-pin); §1.-115's K5 was the SHOCKED
% solves stalling against an infinity-norm STOPPING rule while their relres sat INSIDE the
% correctness wall — §1.-95's debt, PAID at §1.-117. The flip shipped at §1.-118. It read:
% "⚠⚠ THE FLIP WAS ATTEMPTED TWICE AND KILLED TWICE, AND THE SECOND KILL IS THE REAL ONE.
% §1.-106's kill was MIS-ATTRIBUTED to "a PF seed cannot take the convention"; rules L and M
% measured that the LIVE PF path takes it (pf_solve_ramp at 2T = 400, relres 1.268e-11), and what
% had actually broken was pf_phase2_probe's PINNED trend-OFF leg, pinned against `trend`'s default
% flip and never re-pinned against this one. PINNING IS NOT A ONE-TIME ACT. §1.-107 PASS 4 fixed
% that pin (the staged-attribution rows came back BIT-IDENTICAL) and the flip then delivered T7
% -0.00507 with parity 2, cutover, the pilot gate, PF phase-0 and PF E2/E3 all green and PF LEG C
% IMPROVED — and was killed on **LEG B**, PF solution accuracy: relres 5.153e-10 against a 1e-10
% wall, inherited from a TERMINAL-CONDITION FIXED POINT that degrades 6.621e-16 -> 6.945e-11 under
% the convention. That is the open object (§1.-107 PASS 6)." — CLOSED: see the [superseded] note
% opening this paragraph. LEG C under the shipped convention reads 7.539e-05, BETTER than the
% 1.177e-04 it replaced.
%
% ⚠ res_carry='targets' is EXACTLY inert (every O-target series is the FITTED value of its own
% regression, so res_*_O ~ 1e-15) and res_carry='all' EXPLODES (+68 %, it carries the identity and
% state-law residuals). 'hosts' is the only one of the three that isolates the disequilibrium.
t7d_mean = NaN; t7d_maxres = NaN; t7d_mining = NaN;
try
    [initD, innovD, exonD, lastD] = auspac_baseline(T, ...
        struct('res_carry', 'hosts', 'res_decay', 1.0, 'res_window', 12));
    simD  = auspac_simul_bw(initD, T, innovD);
    ygD   = simD.AU_Y_GAP((lastD+1):(lastD+T)).data;
    t7d_mean = mean(ygD(w7));
    % the ledger, READ from the same objects the option acts on — never typed
    hostn  = {'res_AU_HH_COR','res_AU_IB_M','res_AU_IB_NM','res_AU_IH','res_AU_X_NR','res_AU_X_RES', ...   % ROW IG3 (register 1.-545)
              'res_AU_M','res_AU_G','res_AU_L_MKT','res_AU_PQ_NM','res_AU_W'};   % ROW IG5
    t7d_maxres = max(abs(innovD.data(1, ismember(exonD, hostn))));
    t7d_mining = exp(init.AU_IB_M_O(last).data - log(init.AU_IB_M(last).data));
catch ME_t7d
    fprintf('NOTE T7-D diagnostic did not solve: %s\n', ME_t7d.message);
end
frep('\nT7-D (§1.-107, DIAGNOSTIC — no flag. ⛔ SUPERSEDED BY §1.-118 AND NOW A TAUTOLOGY: it\n');
frep('  re-runs res_carry = ''hosts'' / res_window = 12, which §1.-118 made the auspac_baseline\n');
frep('  DEFAULT, so it necessarily agrees with WALL T7 above. Left computing exactly what it\n');
frep('  computed; inverting it to the superseded ''none'' arm is a behaviour change and is a\n');
frep('  named follow-up, not a side effect. WALL T7 above PASSES, on its own unedited terms.)\n');
frep('  the same statistic under res_carry = ''hosts'', res_window = 12 = %+.5f, against\n', t7d_mean);
frep('  T7''s %+.5f — equal by construction since §1.-118, and that is the point of this note.\n', t7_mean);
frep('  launch-disequilibrium ledger: max |carried host residual| = %.3e; mining''s target sits at\n', t7d_maxres);
frep('  %.2fx actual mining investment at the launch quarter.\n', t7d_mining);
frep('  READING (§1.-105, rules E..I): zeroing the residuals does not hold the economy where the data\n');
frep('  left it — it teleports each target to its fitted value, and the projection is then the model\n');
frep('  SPRINTING to its own internal fixed point. T7-D is therefore a FIT statistic — how far the\n');
frep('  launch data sits from that fixed point — and NOT a stability property.\n');
frep('  ⭑ THE FLIP WAS ATTEMPTED FIVE TIMES AND SHIPPED AT §1.-118, on the principal''s ruling\n');
frep('  (DECISION_RULE_H.md clause 1, course (a)). The three kills that held it off are each\n');
frep('  closed BY MEASUREMENT: §1.-106''s was MIS-ATTRIBUTED (rules L/M — the live PF path does\n');
frep('  take the convention; what broke was an unpinned trend-OFF leg); §1.-107''s LEG B is VOID\n');
frep('  (§1.-114: 4.417e-16 under §1.-112''s TOL_REL re-pin); and §1.-115''s K5 was the SHOCKED\n');
frep('  solves stalling against an infinity-norm STOPPING rule while relres 1.346e-11 sat INSIDE\n');
frep('  the 1e-10 correctness wall — §1.-95''s debt, PAID at §1.-117. WALL T7 was NEVER TOUCHED.\n');
frep('  ⚠⚠ AND THE CAVEAT IS UNCHANGED BY ANY OF THAT: A CHANGE IN T7 UNDER THIS CONVENTION IS\n');
frep('  NOT A CHANGE IN THE MODEL. T7 now reads a level produced under a carried-residual\n');
frep('  projection; passing means the projection no longer teleports each block to its fitted\n');
frep('  target, not that the model became stable. Three further caveats ship with it: the\n');
frep('  passing point''s neighbourhood is THIN, though HALVED at §1.-121 — of pf_legb_probe''s two\n');
frep('  small perturbations, LEG C (PESTAR at 2T = 520) NOW CONVERGES under the §1.-117\n');
frep('  per-equation rule (201 iters/1.143e-11 -> 4 iters/4.635e-16, Newton at its own floor),\n');
frep('  while LEG D (its OWN fixed point at T = 200) is BIT-IDENTICAL to the §1.-114 record and\n');
frep('  still does not; the convention HARD-CODES A FITTED MIS-SPECIFICATION into every\n');
frep('  forward exercise; and res_decay = 1.0 is UNRULED, so the launch disequilibrium is\n');
frep('  carried forever rather than closed (rule H legs H4/H5, never put to the principal).\n');

% --- COMPARATOR (a WARNING, never a wall — no flag is computed from it).
tok = regexp(pintxt, '10% eps_pcom: dln_ib\s+peak ([-+][0-9.]+)% @Q(\d+)', 'tokens', 'once');
frep('\nCOMPARATOR (warning only, 2026-08-18 ruling — no gate flag is computed from this):\n');
if ~isempty(tok)
    frep('  certified ll R0, 10%% eps_pcom: dln_ib peak %s%% @Q%s — TOTAL business investment\n', tok{1}, tok{2});
    [mx, mq] = max(abs(diff([0; d_ibm])));
    frep('  auspac, same shock: mining investment GROWTH peak %+.4f%% @Q%d\n', 100*sign(d_ibm(2))*mx, mq);
    frep('  DIFFERENT OBJECTS: production''s dln_ib is total (mining + non-mining) business\n');
    frep('  investment; AUSPAC carries only the mining leg. Not a parity claim.\n');
else
    frep('  registry gap: no dln_ib eps_pcom line found in the pin file.\n');
end

frep('\n');
if allpass
    frep('PARITY 2 (permanent ToT parking): ALL WALLS PASS\n');
else
    % R511 (register §1.-1247, 2026-12-11): the principal accepted the parity-2 token as
    % disclosed. The walls failing when it was ruled were T3, T4 and T5b; the token names
    % each failing wall and marks any wall OUTSIDE that set UNRULED, so a new failure is
    % never hidden under the ruling.
    w_fail = {};
    if exist('parked','var') && ~parked && ~horizon_capped, w_fail{end+1} = 'T2'; end
    if exist('lr_ok','var') && ~lr_ok && ~horizon_capped, w_fail{end+1} = 'T3'; end
    if exist('c_ok','var') && ~c_ok, w_fail{end+1} = 'T4'; end
    if exist('t5b_ok','var') && ~t5b_ok, w_fail{end+1} = 'T5b'; end
    frep('PARITY 2 (permanent ToT parking): WALL FAILURE%s%s\n', ...
         char(string(ifelse_t7(exist('t7_ok','var') && ~t7_ok))), r511_suffix(w_fail));
end
fclose(fid);
fprintf('tot_parking: report written to %s\n', report);
type(report);

% ---- local: the §1.-87 ruled T_valid criterion (see the block at its first call) ---
function [Tv, fired, late] = tp_exit_without_settling(sh, Tm, floor_)
nsh   = size(sh, 2);
late  = zeros(1, nsh);
fired = [];
Tv    = Tm;
for c = 1:nsh
    late(c) = mean(abs(diff(log(sh(end-19:end, c)))));
    ex = find(sh(:,c) > 2*sh(1,c) | sh(:,c) < 0.5*sh(1,c), 1);
    if isempty(ex), continue; end
    if late(c) >= floor_
        fired(end+1) = c; %#ok<AGROW>
        Tv = min(Tv, ex - 1);
    end
end
end

function s = ifelse_t7(fired)
% the token names T7 when it is the (expected, §1.-103) failing wall, so a reader does not
% mistake the red token for a regression of the parking walls themselves
% [superseded] "fails by design until option B/C" — §1.-232 (2026-08-31, the principal's
% delegated ruling) took OPTION A: the W3/T7 park is ACCEPTED PERMANENTLY as the shared
% specification property §1.-222 measured in production's own committed path (theta_dem = 0
% compiled there too; the R2 closure was KILLED on its own clause, §1.-226). The wall KEEPS
% FIRING — it documents the park at every battery — and its verdict now cites the ruling.
if fired, s = ' — T7 LEVEL WALL (§1.-103; RULED PERMANENT, option A §1.-232: production parks too, §1.-222)'; else, s = ''; end
end

function s = r511_suffix(w_fail)
% R511 (§1.-1247): T3, T4, T5b accepted as disclosed; anything else failing is UNRULED
if isempty(w_fail), s = ''; return; end
acc = {'T3','T4','T5b'};
inR = w_fail(ismember(w_fail, acc));
outR = w_fail(~ismember(w_fail, acc));
s = '';
if ~isempty(inR), s = [s ' — ' strjoin(inR, ', ') ' ACCEPTED AS DISCLOSED (R511, §1.-1247)']; end
if ~isempty(outR), s = [s ' — UNRULED: ' strjoin(outR, ', ')]; end
end

% SP.FE1 (register §1.-997): every simulation here goes through auspac_simul_bw (R180, the production backward route).
