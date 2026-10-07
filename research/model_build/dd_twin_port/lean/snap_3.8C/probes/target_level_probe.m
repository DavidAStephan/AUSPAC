% target_level_probe — step 3a THIRD PASS (rule DECISION_RULE_G.md, PRE-REGISTERED).
% B-a: THE OPTION RULES E AND F NEVER TESTED.
%
% ⚠ WHY THIS PASS EXISTS, and it is a correction to my own pre-registration. Rule F returned
% "OPTION C — nothing in the auspac's coefficient space closes the level defensibly". That token is
% BROADER THAN THE EVIDENCE BEHIND IT: rule F tested BRAKES (B-b, B-c) and FEEDBACK GAINS (family
% F) and never tested B-a, the target CONSTANTS. Clause 5's wording was over-stated when I wrote
% it, exactly as rule E's clause 5 was, and it is recorded rather than edited. Option C is not
% drafted until B-a has been measured.
%
% WHAT MAKES THIS THE RIGHT REMAINING CANDIDATE. Rule F refuted the §1.-104 feedback loop as the
% gain (P-F5 false: killing a_n_y_w closes 0.69 lp, the permanent-income gap legs 0.19, consumption's
% PV gap legs 0.18). If the level is not a brake and not a loop gain, what is left is that the
% targets sit where their CONSTANTS and their DRIVERS' ELASTICITIES put them.
%
% §A separates two stories the +6 % is compatible with and that nothing has yet distinguished:
%   (i)  the block is CHASING a target that was already above it at launch  -> B-a is the object
%   (ii) the block SITS ON its target and the TARGET walks away from potential -> a growth wedge,
%        which no constant can fix and which would need its own name.
%
% NOTHING IS CHANGED. Every override restored; restoration ASSERTED.
% CWD CONTRACT: CWD = auspac/model/, called BY NAME. Judge by the report token (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'target_level_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'target_level_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-auspac TARGET-LEVEL PROBE (§1.-103 step 3a, 3rd pass; rule DECISION_RULE_G.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 200; W7 = 41:200; T7_WALL = 0.01; T7_SHIPPED = 0.06330;

% block, TARGET variable (the object the host error-corrects to), ACTUAL level variable,
% O-target, constant parameter, driver elasticity parameter. Read from consumption_joint.mod.
B = { ...
 'consumption','AU_HH_TARGET',   'AU_HH_COR','AU_HH_OCOR_L','au_consumption_tar_const','au_hh_ypot'  ; ...
 'mining',     'AU_IB_M_O',      'AU_IB_M',  'AU_IB_M_O',   'au_mining_tar_const',     'au_ibm_leff' ; ...
 'ib_nm',      'AU_IB_NM_TARGET','AU_IB_NM', 'AU_IB_NM_O',  'au_binv_tar_const',       'au_binv_scale'; ...
 'dwelling',   'AU_IH_TARGET',   'AU_IH',    'AU_IH_O',     'au_dwl_tar_const',        'au_dwl_scale' ; ...
 'exports',    'AU_X_O',         'AU_X',     'AU_X_O',      'au_exp_tar_const',        'au_x_wdr_eff' ; ...   % P64: production's ECM — the O-object IS the target
 'imports',    'AU_M_O',         'AU_M',     'AU_M_O',      'au_imp_tar_const',        'au_m_abs'     ; ...
 'government', 'AU_G_O',         'AU_G',     'AU_G_O',      'au_fisc_tar_const',       'au_g_share'   ; ...
 'employment', 'AU_N_TARGET',    'AU_N',     'AU_N_O',      'au_emp_tar_const',        'au_emp_scale' };
NB = size(B, 1);

CONSTS = B(:,5)';  ELAST = B(:,6)';
keep = struct(); for k = 1:numel(CONSTS), keep.(CONSTS{k}) = pval(CONSTS{k}); end

% =============================================================== §A the ledger (no override)
[init, innov0, ~, last] = auspac_baseline(T);
sim = simul_backward_model(init, T, innov0);
rs  = (last+1):(last+T);
gv  = @(nm) local_get(nm, sim, init, rs, last);      % [launch; Q1..T]

yg    = sim.AU_Y_GAP(rs).data;
t7_A  = mean(yg(W7));
pG0   = abs(t7_A - T7_SHIPPED) < 1e-5;
YS    = gv('AU_YSTAR_L');
dYSm  = mean(diff(YS(2:end)));

frep('§A THE TARGET LEDGER — shipped model, one solve, NO override\n');
frep('  control: mean AU_Y_GAP Q%d-%d = %+.5f vs WALL T7 +%.5f (|d| %.2e) : %s\n\n', ...
     W7(1), W7(end), t7_A, T7_SHIPPED, abs(t7_A - T7_SHIPPED), string(pG0));
frep('  potential AU_YSTAR_L mean growth over the window = %.4f %%/q\n\n', 100*dYSm);
frep('  %-11s %10s %10s %11s %11s %11s\n', 'block', 'EC gap@0', 'EC gap Q41+', 'O growth', 'less Y*', 'own lvl-Y*');
frep('  %-11s %10s %10s %11s %11s %11s\n', '', '(logs)', '(logs)', '(%%/q)', '(pp/q)', '@Q200 (%%)');
ecg0 = nan(NB,1); ecgw = nan(NB,1); ogr = nan(NB,1); ownl = nan(NB,1);
for i = 1:NB
    tg  = gv(B{i,2});
    ac  = log(gv(B{i,3}));
    og  = gv(B{i,4});
    ecg = tg - ac;
    ecg0(i) = ecg(1);
    ecgw(i) = mean(ecg(1+W7));
    ogr(i)  = mean(diff(og(1+W7(1)-1 : 1+W7(end))));
    ownl(i) = (ac(end) - ac(1)) - (YS(end) - YS(1));
    frep('  %-11s %+10.4f %+10.4f %+11.4f %+11.4f %+11.2f\n', ...
         B{i,1}, ecg0(i), ecgw(i), 100*ogr(i), 100*(ogr(i)-dYSm), 100*ownl(i));
end
frep('\n  EC gap@0 = target - log(actual) at the LAUNCH quarter: how far the block is ALREADY\n');
frep('  chasing its target before the projection starts. EC gap Q41+ = the same over the window.\n');
frep('  "less Y*" is the GROWTH WEDGE: a nonzero column here is an object no constant can fix.\n');

% =============================================================== §D the driver elasticities
frep('\n§D THE DRIVER ELASTICITIES (no override) — a non-unit elasticity on a TRENDING driver is\n');
frep('  a growth wedge, a different object from a constant:\n');
for i = 1:NB
    v = pval(ELAST{i});
    frep('  %-11s %-16s = %+.10f%s\n', B{i,1}, ELAST{i}, v, ...
         char(string(local_flag(abs(v-1) > 1e-9))));
end

% =============================================================== §B/§C the B-a overrides
CARR = {'au_consumption_tar_const','au_mining_tar_const','au_exp_tar_const'};
icar = [1 2 5];                              % consumption, mining, exports — the §1.-104 carriers
legs = {struct('id','B','lab','B-a on the 3 carriers','idx',icar), ...
        struct('id','C','lab','B-a on all 7 demand blocks','idx',[1 2 3 4 5 6 7])};
LR = repmat(struct('id','','lab','','ok',false,'yg',NaN,'ug',NaN,'err',''), numel(legs), 1);
for k = 1:numel(legs)
    L = legs{k}; LR(k).id = L.id; LR(k).lab = L.lab;
    for j = L.idx, set_param_value(CONSTS{j}, keep.(CONSTS{j}) - ecg0(j)); end
    try
        [i2, n2, ~, l2] = auspac_baseline(T);
        s2 = simul_backward_model(i2, T, n2);
        y2 = s2.AU_Y_GAP((l2+1):(l2+T)).data;
        LR(k).yg = mean(y2(W7));
        LR(k).ug = mean(s2.AU_U_GAP((l2+1):(l2+T)).data(W7));
        LR(k).ok = true;
    catch ME
        LR(k).err = ME.message;
    end
    for j = L.idx, set_param_value(CONSTS{j}, keep.(CONSTS{j})); end
end

frep('\n§B/§C B-a — each target constant SHIFTED by minus its own launch EC gap, so the target\n');
frep('  LANDS on its block''s actual level at launch (FINDINGS_D §3''s own formulation):\n');
frep('  %-4s %-32s %10s %10s %6s\n', 'leg', 'override', 'Y_GAP', 'U_GAP pp', 'T7');
for k = 1:numel(LR)
    if LR(k).ok
        frep('  %-4s %-32s %+10.5f %+10.3f %6s\n', LR(k).id, LR(k).lab, LR(k).yg, LR(k).ug, ...
             string(abs(LR(k).yg) < T7_WALL));
    else
        frep('  %-4s %-32s   NON-SOLVING (a measurement, not a probe failure)\n', LR(k).id, LR(k).lab);
    end
end
frep('  shifts applied (logs): ');
for j = icar, frep('%s %+0.4f  ', B{j,1}, -ecg0(j)); end
frep('\n');

% =============================================================== the predictions
frep('\n§2 THE PRE-REGISTERED PREDICTIONS (DECISION_RULE_G.md, stated before this ran)\n');
frep('  P-G0  control reproduces WALL T7 (+%.5f): %+.5f : %s\n', T7_SHIPPED, t7_A, string(pG0));
pG1 = all(abs(ecg0(icar)) < 0.05);
frep('  P-G1  the three carriers'' launch EC gaps are all |.| < 0.05: %+.4f %+.4f %+.4f : %s\n', ...
     ecg0(icar(1)), ecg0(icar(2)), ecg0(icar(3)), string(pG1));
pG2 = LR(1).ok && abs(LR(1).yg) >= T7_WALL;
frep('  P-G2  §B does NOT pass T7: %+.5f : %s\n', LR(1).yg, string(pG2));
pG3 = LR(2).ok && abs(LR(2).yg) >= T7_WALL;
frep('  P-G3  §C does NOT pass T7: %+.5f : %s\n', LR(2).yg, string(pG3));
wedge = 100*(ogr - dYSm);
[wmax, iw] = max(abs(wedge));
pG4 = wmax > 0.02;
frep('  P-G4  some O-target''s growth differs from potential''s by > 0.02 %%/q: worst %s %+.4f pp/q : %s\n', ...
     B{iw,1}, wedge(iw), string(pG4));

% =============================================================== restoration
restored = true; rmax = 0;
for k = 1:numel(CONSTS)
    d = abs(pval(CONSTS{k}) - keep.(CONSTS{k})); rmax = max(rmax, d); restored = restored && (d == 0);
end
frep('\nPARAMETER RESTORATION asserted (no override is left applied): %s (max |d| = %.3e)\n', ...
     string(restored), rmax);

% =============================================================== the rule
frep('\n§3 THE PRE-REGISTERED RULE (DECISION_RULE_G.md), applied\n');
if ~pG0 || ~all([LR.ok])
    verdict = 'VOID — the control did not reproduce WALL T7, or a leg would not solve';
    frep('  clause 4. Nothing is concluded.\n');
elseif ~pG2 || ~pG3
    verdict = 'B-a LIVE — a target re-basing closes the level';
    frep('  clause 1: B-a is LIVE. Step 3b builds it as its own pre-registered pass, and\n');
    frep('  FINDINGS_D''s objection to it (it overrides estimates and freezes the ruled mining\n');
    frep('  transition) goes to the principal WITH this measurement rather than instead of it.\n');
elseif pG4
    verdict = sprintf('OPTION B-e NAMED — a GROWTH WEDGE in a target driver (worst: %s %+.4f pp/q)', B{iw,1}, wedge(iw));
    frep('  clause 2: B-a is refuted and the object is a GROWTH WEDGE in a target''s driver\n');
    frep('  elasticity — not a constant, not a brake, not a loop gain. Named OPTION B-e and\n');
    frep('  SCOPED here: it touches imposed elasticities, so it is a design ruling of its own.\n');
else
    verdict = 'OPTION C — the full menu is tested and empty';
    frep('  clause 3: B-a, B-b and B-c are all refuted and there is no growth wedge. Option C\n');
    frep('  (disclose) is drafted for the principal with all three refutations behind it.\n');
end

frep('\n§4 STATED LIMITS\n');
frep('  - The §B/§C shifts are DIAGNOSTIC, restored, and not proposals. Shifting a constant that\n');
frep('    was ESTIMATED is exactly the objection FINDINGS_D recorded against B-a; this pass asks\n');
frep('    whether it would even work, not whether it is allowed.\n');
frep('  - ONE statistic (WALL T7''s). Parity signs and T_valid are not read here.\n');
frep('  - The growth-wedge column is a WINDOW mean over Q41-200. The mining block is inside a\n');
frep('    346-quarter share transition (T_ec, tot_parking_report.txt:7), so its wedge is\n');
frep('    TRANSITIONAL by construction and must not be read as a permanent one.\n');

frep('\n');
frep('TARGET LEVEL PROBE: %s\n', verdict);
fclose(fid); type(report);

function v = local_get(nm, sim, init, rs, last)
if any(strcmp(sim.name, nm))
    v = [init{nm}(last).data; sim{nm}(rs).data];
else
    v = [init{nm}(last).data; init{nm}(last).data * ones(numel(rs), 1)];
end
end

function s = local_flag(c)
if c, s = '   <- NOT UNITY'; else, s = ''; end
end
