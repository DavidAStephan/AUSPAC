% res_window_probe — PASS 2 STEP A (rule DECISION_RULE_K.md, PRE-REGISTERED). WHICH CARRY WINDOW
% SHIPS?
%
% Rule H disclosed a weakness and did not pay it: "a TERMINAL residual is ONE DRAW". Shipping a
% DEFAULT off one quarter's draw is the fragility this repo calls its dominant failure mode, so
% auspac_baseline gains opts.res_window (default 1 = terminal value, bit-identical when unused) and
% the carried value becomes the TRAILING W-QUARTER MEAN — the block's STANDING disequilibrium
% rather than its last realisation.
%
% ⚠ THE SELECTION RULE IS PRE-REGISTERED AND IT IS NOT "SMALLEST |mean|": ship the LARGEST window
% that PASSES WALL T7. A longer window is less of a single draw; picking the window that minimises
% the statistic would be tuning the convention to the wall. If no window >= 4 passes, ship
% res_window = 1 and RECORD THAT THE ONE-DRAW WEAKNESS IS UNPAID rather than pretend otherwise.
%
% Report-only; the default is still res_carry='none' when this runs.
% CWD = auspac/model/, called BY NAME. Judge by the report token (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'res_window_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'res_window_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC RES-WINDOW PROBE (§1.-106 PASS 2 step A; rule DECISION_RULE_K.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 200; W7 = 41:200; T7_WALL = 0.01; T7D = -0.00749;
WINS = [1 4 8 12];
R = repmat(struct('w',0,'ok',false,'yg',NaN,'ug',NaN,'ig',NaN,'pg',NaN,'mx',NaN,'err',''), numel(WINS), 1);
HOSTS = {'res_AU_HH_COR','res_AU_IB_M','res_AU_IB_NM','res_AU_IH','res_AU_X', ...
         'res_AU_M','res_AU_G','res_AU_N_MKT','res_AU_PQ_NM','res_AU_W'};   % ROW IG5
for k = 1:numel(WINS)
    R(k).w = WINS(k);
    try
        [init, innov0, exon, last] = auspac_baseline(T, ...
            struct('res_carry','hosts','res_decay',1.0,'res_window',WINS(k)));
        sim = simul_backward_model(init, T, innov0);
        rs  = (last+1):(last+T);
        yg  = sim.AU_Y_GAP(rs).data;
        R(k).yg = mean(yg(W7));
        R(k).ug = mean(sim.AU_U_GAP(rs).data(W7));
        R(k).ig = mean(sim.AU_I_GAP(rs).data(W7));
        R(k).pg = mean(sim.AU_PI_GAP(rs).data(W7));
        R(k).mx = max(abs(innov0.data(1, ismember(exon, HOSTS))));
        R(k).ok = true;
    catch ME
        R(k).err = ME.message;
    end
end

frep('§1 THE LEGS — res_carry = ''hosts'', res_decay = 1.0, mean AU_Y_GAP over Q%d-%d\n', W7(1), W7(end));
frep('  %-10s %10s %10s %10s %10s %12s %6s\n', 'res_window','Y_GAP','U_GAP pp','I_GAP %/q','PI_GAP','max|carried|','T7');
for k = 1:numel(R)
    if R(k).ok
        frep('  %-10d %+10.5f %+10.3f %+10.3f %+10.4f %12.3e %6s\n', ...
             R(k).w, R(k).yg, R(k).ug, R(k).ig, R(k).pg, R(k).mx, string(abs(R(k).yg) < T7_WALL));
    else
        frep('  %-10d   NON-SOLVING — %s\n', R(k).w, R(k).err);
    end
end
frep('\n  ⚠ max|carried| SHRINKING with the window is EXPECTED and is not a defect: a trailing mean\n');
frep('  of a mean-reverting residual is smaller than its last draw. It is printed so the reader can\n');
frep('  see the trade the window makes — less of a single draw, less of the disequilibrium carried.\n');

frep('\n§2 THE PRE-REGISTERED PREDICTIONS (DECISION_RULE_K.md, stated before this ran)\n');
pK1 = R(1).ok && abs(R(1).yg - T7D) < 5e-4;
frep('  P-K1  res_window = 1 reproduces T7-D (%+.5f): %+.5f (|d| %.2e) : %s\n', T7D, R(1).yg, abs(R(1).yg-T7D), string(pK1));
pass = arrayfun(@(r) r.ok && abs(r.yg) < T7_WALL, R);
pK2 = any(pass & ([R.w]' >= 4));
frep('  P-K2  at least one window >= 4 passes T7 : %s\n', string(pK2));

frep('\n§3 THE SELECTION RULE (largest passing window; NOT smallest |mean|)\n');
if any(pass)
    chosen = max([R(pass).w]);
else
    chosen = 0;
end
if chosen >= 4
    frep('  CHOSEN res_window = %d — the LARGEST window that passes T7. The one-draw weakness rule H\n', chosen);
    frep('  disclosed is PAID: the shipped convention carries a %d-quarter standing disequilibrium,\n', chosen);
    frep('  not one quarter''s realisation.\n');
elseif chosen == 1
    frep('  CHOSEN res_window = 1 — NO window >= 4 passes T7. Per the pre-registered rule the\n');
    frep('  terminal value ships and ⚠ THE ONE-DRAW WEAKNESS IS RECORDED AS UNPAID, not disguised.\n');
else
    frep('  NO window passes T7. Step B does not proceed on this criterion; report and stop.\n');
end

frep('\n§4 STATED LIMITS\n');
frep('  - ONE statistic (WALL T7''s). The chosen window still faces the FULL battery in step B, and\n');
frep('    rule K''s kill clauses are what decide whether it ships.\n');
frep('  - The window is capped by the inverted range and auspac_baseline ASSERTS rather than\n');
frep('    truncates — a silently shortened window would not be the object this probe names.\n');

frep('\n');
if chosen >= 4
    frep('RES WINDOW PROBE: CHOSEN %d — one-draw weakness PAID\n', chosen);
elseif chosen == 1
    frep('RES WINDOW PROBE: CHOSEN 1 — one-draw weakness UNPAID and recorded\n');
else
    frep('RES WINDOW PROBE: NO WINDOW PASSES — step B does not proceed\n');
end
fclose(fid); type(report);
