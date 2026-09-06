% brake_loop_probe — step 3a SECOND PASS (rule DECISION_RULE_F.md, PRE-REGISTERED).
% Successor to brake_strength_probe, which VOIDED by its own clause 5 when two legs failed to
% solve. Rule F does NOT inherit that clause's defect: a leg that will not solve is reported as
% NON-SOLVING AT THAT MULTIPLIER, which is a measurement, and only the L0 control can void a pass.
%
% THREE QUESTIONS, and the third is the one rule E never asked:
%   S   B-b's SIGN. Rule E's null control moved the WRONG WAY — au_w_slack = 0 (RETIRED, LADDER
%       ROW 4a-B3; the multiplier family below now targets au_w_kappa, the FULL PV literal's
%       loading, restated not re-argued) gave mean Y_GAP
%       +0.04852 against the shipped +0.06330, so REMOVING the wage slack leg makes the boom
%       SMALLER. Traced here at multipliers that can solve.
%   R   B-c's REQUIRED STRENGTH. Rate loadings x25 pass T7; x5 do not. But all three loadings are
%       production's own numbers (sigma_nm_w and a_ih_uc_w are PORTS, au_c_tw_i is IMPOSED), so the
%       multiplier a closure needs IS the finding: a leg needing x25 has not found a defect, it
%       has found that the lever is elsewhere.
%   F   THE LOOP ITSELF. §1.-104 named the mechanism — income -> consumption -> output -> slack ->
%       employment -> income — and rule E only ever tested BRAKES ON that loop, never its GAIN.
%       A brake and a feedback gain are different objects and only one of them is what the level
%       is made of.
%
% Statistic throughout is WALL T7's (parity/tot_parking.m:555), copied not re-derived, with real
% labour income read beside it because that is the object the B-b sign story turns on.
%
% NOTHING IS CHANGED. Every override restored; restoration ASSERTED.
% CWD CONTRACT: CWD = dd_twin/model/, called BY NAME. Judge by the report token (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'brake_loop_probe: CWD must be dd_twin/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'brake_loop_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin BRAKE-vs-LOOP PROBE (§1.-103 step 3a, 2nd pass; rule DECISION_RULE_F.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 200; W7 = 41:200; T7_WALL = 0.01; T7_SHIPPED = 0.06330;

SLACK = {'au_w_kappa'};
RATE  = {'au_c_tw_i', 'sigma_nm_w', 'a_ih_uc_w'};
LOOP  = {'a_n_y_w', 'a_yh_y', 'a_yh_u', 'au_c_tw_y', 'au_c_tw_u'};
ALLP  = [SLACK, RATE, LOOP];
keep  = struct(); for k = 1:numel(ALLP), keep.(ALLP{k}) = pval(ALLP{k}); end

frep('§1 THE PARAMETERS, read from the live compiled model (pval, never typed):\n');
frep('  B-b  au_w_kappa    = %+.10f   AU_PV_U/100 -> AU_WAGE_PC   [LADDER ROW 4a-B3, FULL PV]\n', keep.au_w_kappa);
frep('  B-c  au_c_tw_i         = %+.10f   AU_I_GAP   -> AU_HH_TARGET         [IMPOSED, disclosed]\n', keep.au_c_tw_i);
frep('       sigma_nm_w    = %+.10f   AU_RKB_GAP -> AU_IB_NM_TARGET  [PORT of -sigma_nm/uc_k_ss, P67C]\n', keep.sigma_nm_w);
frep('       a_ih_uc_w     = %+.10f   AU_I_GAP   -> AU_IH_TARGET         [PORT of a_ih_uc/100]\n', keep.a_ih_uc_w);
frep('  LOOP a_n_y_w       = %+.10f   AU_Y_GAP   -> AU_N_TARGET          (output -> employment)\n', keep.a_n_y_w);
frep('       a_yh_y        = %+.10f   AU_Y_GAP   -> AU_YH_RATIO          (perm. income gap leg)\n', keep.a_yh_y);
frep('       a_yh_u        = %+.10f   AU_U_GAP   -> AU_YH_RATIO\n', keep.a_yh_u);
frep('       au_c_tw_y   = %+.10f   AU_Y_GAP   -> AU_HH_TARGET + host PV leg\n', keep.au_c_tw_y);
frep('       au_c_tw_u   = %+.10f   AU_U_GAP   -> AU_HH_TARGET + host PV leg\n', keep.au_c_tw_u);
frep('  ⚠ ALL THREE B-c LOADINGS ARE PRODUCTION''S OWN NUMBERS. A multiplier materially above 1\n');
frep('  on any of them is a FABRICATION, not a port — which is why the REQUIRED multiplier, not\n');
frep('  the closure it buys, is this pass''s headline.\n\n');

LEGS = { ...
  struct('id','L0', 'lab','SHIPPED (control)',            'fam','ctrl','nms',{{}},   'mode','mult','v',1), ...
  struct('id','S0', 'lab','au_w_kappa x 0',               'fam','S',   'nms',{SLACK},'mode','mult','v',0), ...
  struct('id','S05','lab','au_w_kappa x 0.5',             'fam','S',   'nms',{SLACK},'mode','mult','v',0.5), ...
  struct('id','S2', 'lab','au_w_kappa x 2',               'fam','S',   'nms',{SLACK},'mode','mult','v',2), ...
  struct('id','S3', 'lab','au_w_kappa x 3',               'fam','S',   'nms',{SLACK},'mode','mult','v',3), ...
  struct('id','R2', 'lab','rate loadings x 2',            'fam','R',   'nms',{RATE}, 'mode','mult','v',2), ...
  struct('id','R10','lab','rate loadings x 10',           'fam','R',   'nms',{RATE}, 'mode','mult','v',10), ...
  struct('id','R15','lab','rate loadings x 15',           'fam','R',   'nms',{RATE}, 'mode','mult','v',15), ...
  struct('id','D1', 'lab','au_c_tw_i x 25 alone',             'fam','Rd',  'nms',{{'au_c_tw_i'}},      'mode','mult','v',25), ...
  struct('id','D2', 'lab','sigma_nm_w x 25 alone',        'fam','Rd',  'nms',{{'sigma_nm_w'}}, 'mode','mult','v',25), ...
  struct('id','D3', 'lab','a_ih_uc_w x 25 alone',         'fam','Rd',  'nms',{{'a_ih_uc_w'}},  'mode','mult','v',25), ...
  struct('id','F1', 'lab','a_n_y_w = 0 (Y->N killed)',    'fam','F',   'nms',{{'a_n_y_w'}},    'mode','mult','v',0), ...
  struct('id','F2', 'lab','a_yh_y = a_yh_u = 0',          'fam','F',   'nms',{{'a_yh_y','a_yh_u'}}, 'mode','mult','v',0), ...
  struct('id','F3', 'lab','au_c_tw_y = au_c_tw_u = 0','fam','F',   'nms',{{'au_c_tw_y','au_c_tw_u'}}, 'mode','mult','v',0) };

R = repmat(struct('id','','lab','','fam','','ok',false,'yg',NaN,'ug',NaN,'ig',NaN, ...
                  'pg',NaN,'inc',NaN,'yg200',NaN,'err',''), numel(LEGS), 1);
for k = 1:numel(LEGS)
    L = LEGS{k};
    R(k).id = L.id; R(k).lab = L.lab; R(k).fam = L.fam;
    for j = 1:numel(L.nms), set_param_value(L.nms{j}, keep.(L.nms{j}) * L.v); end
    try
        [init, innov0, ~, last] = twin_baseline(T);
        sim = simul_backward_model(init, T, innov0);
        rs  = (last+1):(last+T);
        yg  = sim.AU_Y_GAP(rs).data;
        R(k).yg    = mean(yg(W7));
        R(k).ug    = mean(sim.AU_U_GAP(rs).data(W7));
        R(k).ig    = mean(sim.AU_I_GAP(rs).data(W7));
        R(k).pg    = mean(sim.AU_PI_GAP(rs).data(W7));
        % real labour income against potential — the object the B-b sign story turns on
        R(k).inc   = mean(log(sim.AU_HH_DIR(rs).data(W7)) - sim.AU_YSTAR_L(rs).data(W7));
        R(k).yg200 = yg(end);
        R(k).ok    = true;
    catch ME
        R(k).err = ME.message;
    end
    for j = 1:numel(L.nms), set_param_value(L.nms{j}, keep.(L.nms{j})); end
end

frep('§2 THE LEGS — mean over Q%d-%d of the trend-ON no-shock projection (T = %d)\n', W7(1), W7(end), T);
frep('  %-4s %-32s %-5s %10s %10s %10s %10s %12s %6s\n', ...
     'leg','override','fam','Y_GAP','U_GAP pp','I_GAP %/q','PI_GAP','logHHDIR-Y*','T7');
for k = 1:numel(R)
    if R(k).ok
        frep('  %-4s %-32s %-5s %+10.5f %+10.3f %+10.3f %+10.4f %+12.5f %6s\n', ...
             R(k).id, R(k).lab, R(k).fam, R(k).yg, R(k).ug, R(k).ig, R(k).pg, R(k).inc, ...
             string(abs(R(k).yg) < T7_WALL));
    else
        frep('  %-4s %-32s %-5s   NON-SOLVING at this multiplier (a measurement, not a probe failure)\n', ...
             R(k).id, R(k).lab, R(k).fam);
    end
end
frep('  carried in from rule E (same device, L0 control reproduced): au_w_kappa x5 and x25\n');
frep('  NON-SOLVING; rate loadings x5 -> +0.02361; x25 -> +0.00787 (PASSES); au_taylor_u_r x3 -> +0.02150\n');

g  = @(id) R(strcmp({R.id}, id));
L0 = g('L0');
gv = @(id) getfield(g(id), 'yg');
ok_ = @(id) getfield(g(id), 'ok');

% ------------------------------------------------------------------ predictions
frep('\n§3 THE PRE-REGISTERED PREDICTIONS (DECISION_RULE_F.md, stated before this ran)\n');
pF0 = L0.ok && abs(L0.yg - T7_SHIPPED) < 1e-5;
frep('  P-F0  control: L0 = %+.5f vs WALL T7 +%.5f, |d| %.2e : %s\n', L0.yg, T7_SHIPPED, abs(L0.yg - T7_SHIPPED), string(pF0));

sids = {'S0','S05','L0','S2','S3'}; smul = [0 0.5 1 2 3];
sok = cellfun(ok_, sids); sy = cellfun(gv, sids);
pF1 = all(diff(sy(sok)) > 0);
frep('  P-F1  mean Y_GAP MONOTONICALLY INCREASING in the au_w_kappa multiplier (solving legs only):\n');
frep('        ');
for k = 1:numel(sids)
    if sok(k), frep('x%-4g %+0.5f   ', smul(k), sy(k)); else, frep('x%-4g NON-SOLV   ', smul(k)); end
end
frep('\n        : %s   [x5, x25 NON-SOLVING — rule E]\n', string(pF1));
pF2 = ok_('S0') && L0.ok && (L0.inc > g('S0').inc);
frep('  P-F2  real labour income vs potential HIGHER with the slack leg on: x1 %+.5f > x0 %+.5f : %s\n', ...
     L0.inc, g('S0').inc, string(pF2));

rids = {'R2','R10','R15'}; rmul = [2 10 15];
rpass = false(1, numel(rids)); rmin = Inf;
for k = 1:numel(rids)
    if ok_(rids{k}) && abs(gv(rids{k})) < T7_WALL, rpass(k) = true; rmin = min(rmin, rmul(k)); end
end
if isinf(rmin), rmin = 25; end   % rule E: x25 passes
pF3 = rmin > 10;
frep('  P-F3  smallest rate multiplier passing T7 is > 10: measured smallest = x%g : %s\n', rmin, string(pF3));
dvals = [abs(gv('D1')) abs(gv('D2')) abs(gv('D3'))];
pF4 = ok_('D1') && dvals(1) < min(dvals(2:3));
frep('  P-F4  au_c_tw_i ALONE closes more than either investment loading alone: |%+.5f| vs |%+.5f| |%+.5f| : %s\n', ...
     gv('D1'), gv('D2'), gv('D3'), string(pF4));
R25 = 0.00787;   % rule E, rate loadings x25
fids = {'F1','F2','F3'};
fbest = Inf; fwin = '';
for k = 1:numel(fids)
    if ok_(fids{k}) && abs(gv(fids{k})) < fbest, fbest = abs(gv(fids{k})); fwin = fids{k}; end
end
pF5 = fbest < abs(R25);
frep('  P-F5  a LOOP leg closes more than the whole rate family at x25: best %s |%+.5f| vs |%+.5f| : %s\n', ...
     fwin, fbest, R25, string(pF5));

% ------------------------------------------------------------------ reading
frep('\n§4 THE READING\n');
frep('  BRAKE vs LOOP, closure in log points off the shipped %+.5f:\n', L0.yg);
for k = 1:numel(R)
    if R(k).ok && ~strcmp(R(k).id,'L0')
        frep('    %-4s %-32s %+8.3f lp\n', R(k).id, R(k).lab, 100*(L0.yg - R(k).yg));
    end
end
frep('  ⚠ THE REAL POLICY GAP ALREADY IN THE SHIPPED PROJECTION: I_GAP %+.3f - PI_GAP %+.4f =\n', L0.ig, L0.pg);
frep('  %+.3f %%/q (~%+.2f %%/yr) with Y_GAP still %+.5f.\n', L0.ig - L0.pg, 4*(L0.ig - L0.pg), L0.yg);

restored = true; rmax = 0;
for k = 1:numel(ALLP)
    d = abs(pval(ALLP{k}) - keep.(ALLP{k})); rmax = max(rmax, d); restored = restored && (d == 0);
end
frep('\nPARAMETER RESTORATION asserted (no override is left applied): %s (max |d| = %.3e)\n', string(restored), rmax);

% ------------------------------------------------------------------ the rule
frep('\n§5 THE PRE-REGISTERED RULE (DECISION_RULE_F.md), applied\n');
if ~pF0
    verdict = 'VOID — the L0 control did not reproduce WALL T7';
    frep('  clause 6. Nothing is concluded.\n');
else
    if pF1 && pF2
        frep('  clause 1: B-b is REFUTED ON SIGN. The wage Phillips slack leg AMPLIFIES the level\n');
        frep('  through real labour income; strengthening it makes the boom worse and, past x5, makes\n');
        frep('  the model non-solving. FINDINGS_D §3''s recommendation was MINE and it was wrong about\n');
        frep('  the DIRECTION of the mechanism — it is withdrawn, with the reason recorded.\n');
    else
        frep('  clause 1 NOT met (P-F1 %s, P-F2 %s): B-b''s sign is not established by this pass.\n', ...
             string(pF1), string(pF2));
    end
    if pF3
        frep('  clause 2: B-c is REFUTED AS A COEFFICIENT CHANGE — closing the level needs x%g of three\n', rmin);
        frep('  numbers the twin PORTS or IMPOSES from production. The CHANNEL is live (rkb_channel_probe);\n');
        frep('  it is the LEVER that is refuted.\n');
    else
        frep('  clause 4: a rate multiplier of x%g closes the level. B-c is live at a defensible\n', rmin);
        frep('  strength and step 3b builds it.\n');
    end
    if pF5
        frep('  clause 3: a LOOP leg closes more than the whole rate family at x25. The pay is the\n');
        frep('  loop''s own GAIN, not a brake on it — named here as OPTION B-d and SCOPED, not built:\n');
        frep('  it touches estimated and ported target loadings, so it is a pre-registered pass of\n');
        frep('  its own and a design ruling.\n');
    end
    if pF3 && ~pF5
        verdict = 'OPTION C — nothing in the twin''s coefficient space closes the level defensibly';
        frep('  clause 5: no defensible lever found. Option C (disclose) is drafted for the principal.\n');
    elseif pF3 && pF5
        verdict = 'B-b REFUTED ON SIGN | B-c REFUTED AS A LEVER | NEW OPTION B-d (the loop gain) SCOPED';
    elseif ~pF3
        verdict = sprintf('B-c LIVE at x%g — step 3b builds it', rmin);
    else
        verdict = 'MEASURED — read the clauses above';
    end
end

frep('\n§6 STATED LIMITS\n');
frep('  - A multiplier is not a specification, and family F''s zeroings are DIAGNOSTIC AMPUTATIONS,\n');
frep('    not proposals: killing a_n_y_w removes production''s own output-elasticity content from\n');
frep('    the employment target. What they measure is where the level''s GAIN lives, nothing else.\n');
frep('  - ONE statistic (WALL T7''s). A leg that closes the level mean can still wreck a parity\n');
frep('    sign or T_valid; those walls are not run here.\n');
frep('  - NON-SOLVING is reported per multiplier and is NOT read as a T7 failure or pass.\n');
frep('  - Rule E''s x5/x25/au_taylor_u_r rows are carried in from a run whose L0 control matched\n');
frep('    this one''s to 2e-06; they are quoted, not re-measured.\n');

frep('\n');
frep('BRAKE LOOP PROBE: %s\n', verdict);
fclose(fid); type(report);
