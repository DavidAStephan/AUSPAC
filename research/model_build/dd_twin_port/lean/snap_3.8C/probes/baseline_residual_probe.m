% baseline_residual_probe — step 3a FOURTH PASS (rule DECISION_RULE_H.md, PRE-REGISTERED).
% OPTION B-f: IS THE +6 % BOOM THE MODEL, OR THE PROJECTION'S RESIDUAL CONVENTION?
%
% WHERE THIS CAME FROM. Rule G's ledger read each block's error-correction gap AT THE LAUNCH
% QUARTER and they are large — mining +0.7108 (its target sits at 2.04x actual mining investment),
% imports -0.2439, ib_nm -0.2293, government -0.1949, dwelling +0.1336, exports +0.1242,
% consumption +0.0370 — and shifting all seven target constants by minus those gaps took mean
% Y_GAP from +0.06330 to +0.01235. Four fifths of the boom is LAUNCH DISEQUILIBRIUM.
%
% auspac_baseline zeroes every residual from Q1. That does not hold the economy where the data left
% it: it TELEPORTS each target to its fitted value, and the projection is the model walking to its
% own internal fixed point. The walk IS the boom. ⚠ AND THAT IS A BASELINE-CONSTRUCTION CHOICE
% THAT OVERRIDES NO ESTIMATE — the first candidate in this whole chain that does not require
% moving a number the auspac ported, imposed or estimated.
%
% THE DISTINCTION THIS PROBE MUST SETTLE, and it is not cosmetic. Each O-target series on the
% database is the FITTED value of its own target regression, so calibrateresiduals should return
% res_*_O ~ 0 and carrying it should buy nothing; the disequilibrium is absorbed in HISTORY by the
% PAC HOST residual. So 'targets' should be inert and 'hosts' should be the mode that works. That
% is MEASURED — the terminal residual magnitudes are printed so a reader can see why.
%
% NOTHING SHIPPED CHANGES. auspac_baseline's opts.res_carry defaults to 'none' and only this probe
% passes anything else. CWD = auspac/model/, called BY NAME. Judge by the report token (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'baseline_residual_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'baseline_residual_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-auspac BASELINE-RESIDUAL PROBE (§1.-103 step 3a, 4th pass; rule DECISION_RULE_H.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 200; W7 = 41:200; T7_WALL = 0.01; T7_SHIPPED = 0.06330;

LEGS = { ...
  struct('id','H0','carry','none',   'dec',1.00), ...
  struct('id','H1','carry','targets','dec',1.00), ...
  struct('id','H2','carry','hosts',  'dec',1.00), ...
  struct('id','H3','carry','all',    'dec',1.00), ...
  struct('id','H4','carry','hosts',  'dec',0.99), ...
  struct('id','H5','carry','hosts',  'dec',0.95), ...
  struct('id','H6','carry','all',    'dec',0.99) };

R = repmat(struct('id','','carry','','dec',1,'ok',false,'yg',NaN,'ug',NaN,'ig',NaN,'pg',NaN,'err',''), numel(LEGS), 1);
resrow = []; resnames = {};
for k = 1:numel(LEGS)
    L = LEGS{k};
    R(k).id = L.id; R(k).carry = L.carry; R(k).dec = L.dec;
    try
        [init, innov0, exon, last] = auspac_baseline(T, struct('res_carry', L.carry, 'res_decay', L.dec));
        if strcmp(L.carry, 'all') && isempty(resrow)
            resrow = innov0.data(1, :); resnames = exon;   % terminal residual values, read once
        end
        sim = simul_backward_model(init, T, innov0);
        rs  = (last+1):(last+T);
        yg  = sim.AU_Y_GAP(rs).data;
        R(k).yg = mean(yg(W7));
        R(k).ug = mean(sim.AU_U_GAP(rs).data(W7));
        R(k).ig = mean(sim.AU_I_GAP(rs).data(W7));
        R(k).pg = mean(sim.AU_PI_GAP(rs).data(W7));
        R(k).ok = true;
    catch ME
        R(k).err = ME.message;
    end
end

frep('§1 THE LEGS — mean over Q%d-%d of the trend-ON no-shock projection (T = %d)\n', W7(1), W7(end), T);
frep('  %-3s %-9s %6s %10s %10s %10s %10s %6s %10s\n', ...
     'leg','res_carry','decay','Y_GAP','U_GAP pp','I_GAP %/q','PI_GAP','T7','closure lp');
L0 = R(strcmp({R.id},'H0'));
for k = 1:numel(R)
    if R(k).ok
        frep('  %-3s %-9s %6.2f %+10.5f %+10.3f %+10.3f %+10.4f %6s %+10.3f\n', ...
             R(k).id, R(k).carry, R(k).dec, R(k).yg, R(k).ug, R(k).ig, R(k).pg, ...
             string(abs(R(k).yg) < T7_WALL), 100*(L0.yg - R(k).yg));
    else
        frep('  %-3s %-9s %6.2f   NON-SOLVING (a measurement, not a probe failure)\n', R(k).id, R(k).carry, R(k).dec);
    end
end

frep('\n§2 THE TERMINAL RESIDUALS BEING CARRIED — read off the ''all'' leg''s own innovation row 1,\n');
frep('  which is WHY ''targets'' and ''hosts'' are different objects rather than two spellings:\n');
if ~isempty(resrow)
    HOSTS = {'res_AU_HH_COR','res_AU_IB_M','res_AU_IB_NM','res_AU_IH','res_AU_X','res_AU_M','res_AU_G','res_AU_N','res_AU_PQ_NM','res_AU_W'};
    TARGS = {'res_AU_HH_OCOR','res_AU_IB_M_O','res_AU_IB_NM_O','res_AU_IH_O','res_AU_X_O','res_AU_M_O','res_AU_G_O','res_AU_N_O','res_AU_PQ_O','res_AU_W_O'};
    frep('  %-18s %14s   %-18s %14s\n', 'HOST residual', 'terminal', 'TARGET residual', 'terminal');
    for i = 1:numel(HOSTS)
        a = resrow(strcmp(resnames, HOSTS{i})); b = resrow(strcmp(resnames, TARGS{i}));
        if isempty(a), a = NaN; end, if isempty(b), b = NaN; end
        frep('  %-18s %+14.6e   %-18s %+14.6e\n', HOSTS{i}, a, TARGS{i}, b);
    end
    mh = max(abs(resrow(ismember(resnames, HOSTS))));
    mt = max(abs(resrow(ismember(resnames, TARGS))));
    frep('  max |host| = %.3e   max |target| = %.3e\n', mh, mt);
else
    frep('  (unavailable — the ''all'' leg did not solve)\n');
end

% ------------------------------------------------------------------ predictions
frep('\n§3 THE PRE-REGISTERED PREDICTIONS (DECISION_RULE_H.md, stated before this ran)\n');
gy = @(id) getfield(R(strcmp({R.id},id)), 'yg');
gk = @(id) getfield(R(strcmp({R.id},id)), 'ok');
pH0 = gk('H0') && abs(gy('H0') - T7_SHIPPED) < 1e-5;
frep('  P-H0  control: H0 = %+.5f vs WALL T7 +%.5f (|d| %.2e) : %s\n', gy('H0'), T7_SHIPPED, abs(gy('H0')-T7_SHIPPED), string(pH0));
pH1 = gk('H1') && abs(100*(gy('H0') - gy('H1'))) < 0.5;
frep('  P-H1  ''targets'' moves the level by < 0.5 lp (the O residuals are ~0): %+.3f lp : %s\n', ...
     100*(gy('H0') - gy('H1')), string(pH1));
pH2 = gk('H2') && 100*(gy('H0') - gy('H2')) > 4;
frep('  P-H2  ''hosts'' closes > 4 lp: %+.3f lp : %s\n', 100*(gy('H0') - gy('H2')), string(pH2));
passed = arrayfun(@(r) r.ok && abs(r.yg) < T7_WALL && ~strcmp(r.id,'H0'), R);
pH3 = any(passed);
frep('  P-H3  at least one leg PASSES T7: %s%s\n', string(pH3), ...
     char(string(local_if(pH3, sprintf('   (%s)', strjoin({R(passed).id}, ' ')), ''))));
pH4 = gk('H2') && gk('H4') && gk('H5') && abs(gy('H5')) > abs(gy('H4')) && abs(gy('H4')) > abs(gy('H2'));
frep('  P-H4  decay is MONOTONE |H5(0.95)| > |H4(0.99)| > |H2(1.00)|: %+.5f %+.5f %+.5f : %s\n', ...
     gy('H5'), gy('H4'), gy('H2'), string(pH4));

% ------------------------------------------------------------------ the rule
frep('\n§4 THE PRE-REGISTERED RULE (DECISION_RULE_H.md), applied\n');
if ~pH0
    verdict = 'VOID — the H0 control did not reproduce WALL T7';
    frep('  clause 4. Nothing is concluded.\n');
elseif pH3
    verdict = 'OPTION B-f IS LIVE — the level is the RESIDUAL CONVENTION, not the model';
    frep('  clause 1: at least one residual convention closes the level. B-f is the recommendation\n');
    frep('  for step 3b — change the projection''s residual convention, then run the FULL BATTERY,\n');
    frep('  because a baseline convention touches far more than the level. WHICH mode and decay\n');
    frep('  ship is a DESIGN RULING and goes to the principal with this table, not chosen here.\n');
elseif pH2
    verdict = 'OPTION B-f DOMINANT BUT INCOMPLETE — recommended, residue disclosed';
    frep('  clause 2: ''hosts'' carries most of the level but no convention closes it outright.\n');
    frep('  B-f is still the recommendation; the residue is measured and disclosed, not closed.\n');
else
    verdict = 'B-f REFUTED — option C, with rules E/F/G/H behind it';
    frep('  clause 3: the launch-disequilibrium reading is refuted by its own mechanism.\n');
end

frep('\n§5 THE COST, DISCLOSED — stated in the rule BEFORE the measurement\n');
frep('  A carried residual HARD-CODES A FITTED MIS-SPECIFICATION into every forward exercise. It\n');
frep('  is INERT for anything that differences two simulations (parity 1, the shock IRFs — the\n');
frep('  residual cancels) and decisive only for the LEVEL, which is the one thing WALL T7 reads.\n');
frep('  ⚠ A CHANGE IN T7 UNDER THIS OPTION IS NOT A CHANGE IN THE MODEL, and that must be said\n');
frep('  wherever the number is quoted. It is also why a decay leg is in the table: res_decay < 1\n');
frep('  reads the launch disequilibrium as something the economy closes rather than something it\n');
frep('  keeps forever, and choosing between them is an economic judgement, not a fit statistic.\n');

frep('\n§6 STATED LIMITS\n');
frep('  - ONE statistic (WALL T7''s). Parity signs, T_valid, the ladder and PF LEG C are NOT read\n');
frep('    here, and a residual convention can move all of them. That is why clause 1 sends the\n');
frep('    winner to a full-battery pass rather than to a default flip.\n');
frep('  - A TERMINAL residual is ONE DRAW. None of these legs uses a trailing mean, and a reader\n');
frep('    should not treat the terminal quarter as the block''s standing disequilibrium.\n');
frep('  - NON-SOLVING is reported per leg and read as neither a pass nor a failure.\n');

frep('\n');
frep('BASELINE RESIDUAL PROBE: %s\n', verdict);
fclose(fid); type(report);

function s = local_if(c, a, b)
if c, s = a; else, s = b; end
end
