function forecast_eval_origin()
% forecast_eval_origin -- E5 of the dd forecast evaluation (register §1.-715; PREREG.md §1, §8). ONE origin -> the R0 forecast of
% record's recipe launched there, its walls, and a paths CSV for the MATLAB-free scorer (score.py).
% CWD = <clone>/auspac/model (the joint model's CWD contract). Reads the environment:
%   FE_ORIGIN  YYYYQn, the origin t (= the launch the walls require)       FE_TIER  T0 | T1 | T2
%   FE_OUT     output folder                                                FE_H     horizon (default 40)
%   FE_LEGS    optional: a conditional-run leg file (PREREG §10); absent = the ex-ante forecast
% Writes FE_OUT/paths.csv and FE_OUT/walls.txt; walls.txt's LAST line "FE_DONE <origin> <tier> <stamp> <verdict>" is written only
% after everything else, so an absent or stale token means the run did not finish (feedback: a crashed run must not read as a pass).
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'forecast_eval_origin: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'blocks')); addpath(fullfile(root, 'scenario'));
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0, 'DefaultFigureVisible', 'off');
global M_ options_ oo_ %#ok<GVMIS,NUSED>
setenv('AUSPAC_RES_CARRY', '');
orgs = strsplit(getenv('FE_ORIGIN'), ','); tier = getenv('FE_TIER'); outroot = getenv('FE_OUT'); H = 40;
if ~isempty(getenv('FE_H')), H = str2double(getenv('FE_H')); end
assert(all(~cellfun(@isempty, regexp(orgs, '^\d{4}Q[1-4]$', 'once'))) && any(strcmp(tier, {'T0','T1','T2'})) && ~isempty(outroot), 'forecast_eval_origin: FE_ORIGIN/FE_TIER/FE_OUT');
% several origins (T0: one session, AUSPAC_LAUNCH set per origin) write to FE_OUT/<origin>; one origin writes to FE_OUT itself
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
if ~isempty(getenv('AUSPAC_SOLVE_ALGO')), options_.solve_algo = str2double(getenv('AUSPAC_SOLVE_ALGO')); end   % T2-F (PREREG A1)
for io = 1:numel(orgs)
    org = orgs{io}; out = outroot; if numel(orgs) > 1, out = fullfile(outroot, org); end
    if any(strcmp(tier, {'T0','T1'})), setenv('AUSPAC_LAUNCH', org); end
    try, one_origin(root, org, tier, out, H);
    catch e, fprintf('forecast_eval_origin %s %s: ERROR %s\n', org, tier, e.message); fprintf('%s\n', getReport(e, 'extended', 'hyperlinks', 'off'));
        f = fopen(fullfile(out, 'walls.txt'), 'a'); fprintf(f, 'ERROR %s\nFE_DONE %s %s %s A WALL FAILED\n', e.message, org, tier, char(datetime('now'), 'yyyy-MM-dd HH:mm:ss')); fclose(f);
    end
end
end

function one_origin(root, org, tier, out, H)
global M_ options_ oo_ %#ok<GVMIS,NUSED>
if ~isfolder(out), mkdir(out); end
t0 = datetime('now'); stamp = char(t0, 'yyyy-MM-dd HH:mm:ss');
fid = fopen(fullfile(out, 'walls.txt'), 'w'); c1 = onCleanup(@() fclose(fid)); W = @(varargin) fprintf(fid, varargin{:});
W('forecast_eval_origin | origin %s | tier %s | start %s | H %d\n', org, tier, stamp, H);
[~, sha] = system('git hash-object consumption_joint.mod'); W('model sha1 %s\n', strtrim(sha));
W('cal: %s\n', strjoin(strtrim(splitlines(string(fileread(fullfile(root, 'parity', 'rebase_calibration.txt'))))'), ' | '));
W('env: AUSPAC_DATA_END=[%s] AUSPAC_LAUNCH=[%s] AUSPAC_RES_CARRY=[%s] AUSPAC_SOLVE_ALGO=[%s] solve_algo %d\n', getenv('AUSPAC_DATA_END'), getenv('AUSPAC_LAUNCH'), getenv('AUSPAC_RES_CARRY'), getenv('AUSPAC_SOLVE_ALGO'), options_.solve_algo);

setenv('AUSPAC_RES_CARRY', '');
ok = true;
% WALL 3 (cut-off guard) -- T2 only: T0/T1 launch inside today's database by design (PREREG §2)
if strcmp(tier, 'T2')
    try, auspac_cut_guard(fullfile(root, 'data', 'dbase_updated.mat')); g3 = true; catch e, g3 = false; W('WALL3 error: %s\n', e.message); end
else, g3 = true; end
txt = evalc('[init, innov0, exon, last, desc] = auspac_baseline(H, struct(''res_carry'', ''rebase'', ''trend'', true));');
W('%s', regexprep(txt, '(?m)^', '  | '));
calok = contains(txt, 'model hash MATCHES'); W('calibration source matches the model: %d\n', calok);
g3 = g3 && strcmp(char(last), org); W('WALL3 cut-off/launch: launch %s, origin %s : %d\n', char(last), org, g3);
% WALL 4 (inversion): re-simulate the inverted history over t-7..t and compare the four scored counterparts with the data
[ierr, iw] = inversion_wall(root, last, desc); g4 = ierr < 1e-6; W('WALL4 inversion: max err %.3e over %s (%s) : %d\n', ierr, iw, 'log for AU_YER/AU_PQ, abs for AU_U/AU_I_AU', g4);
% the forecast
legf = getenv('FE_LEGS'); cond = ~isempty(legf);
try
    s0 = auspac_simul_bw(init, H, innov0); sim = s0;   % ROW DB4.3: the production route
    if cond
        L = read_legs(legf);
        % the scenario loop (condition_path.m, the one copy) adds a LEVEL error to the residual; AU_G and AU_IG carry their residual in
        % diff(log(.)), so they are imposed after it by a log-unit step on the same residual (PREREG pre-result revision, 2026-10-01). The
        % foreign legs do not read either, so the two stages solve the joint path exactly; S2 is re-measured on the final simulation.
        islog = ismember({L.var}, {'AU_G', 'AU_IG'});
        [sim, X, cinfo] = condition_path(init, H, innov0, exon, last, s0, L(~islog), struct('beliefs', 'partnered'));
        [sim, X] = log_legs(init, H, X, exon, last, L(islog));
        gc = true;
        for k = 1:numel(L)
            w = L(k).window(1):L(k).window(2); x = sim.(L(k).var)((last+w(1)):(last+w(end))).data;
            hit = max(abs(x - L(k).path)); if islog(k), hit = max(abs(log(x) - log(L(k).path))); end
            gc = gc && hit < 1e-10; W('  leg %s via %s hit %.2e%s\n', L(k).var, L(k).instr, hit, repmat(' (log units)', 1, islog(k)));
        end
        dX = X - innov0.data; mv = exon(any(dX ~= 0, 1)); ok3 = all(ismember(mv, [{L.instr}, {'res_bs_i_gap','res_bs_s_gap'}]));
        W('CONDITIONAL: %d legs from %s | S2 all %d | moved residuals only the legs'' own: %d (%s)\n', numel(L), legf, gc, ok3, strjoin(mv, ' '));
        gc = gc && ok3;
    else, gc = true; end
    g5 = true;
catch e
    g5 = false; gc = false; W('WALL5 simulation error: %s\n', e.message);
end
V = {'AU_YER','AU_PQ','AU_U','AU_I_AU','AU_W','AU_U_GAP','AU_Y_GAP','AU_N_MKT','AU_N_TARGET','AU_UBAR','AU_N','AU_YEN','AU_PCOM_L','AU_WDR_L','AU_G','AU_IG','AU_YHAT_US','AU_I_US','AU_PI_US_GAP','AU_P_FUEL_USD_L','AU_YHAT_NM_DEM'};
if ~isempty(getenv('FE_EXTRA')), V = [V, strsplit(getenv('FE_EXTRA'), ',')]; end   % ROW DB4.3 (register §1.-76x): extra columns for the episode replications (mining investment, the FX gap and level, non-mining output); absent = unchanged
rq = (last-7):(last+H);
if g5
    P = nan(length(rq), numel(V));   % numel of a dates object is 1
    for k = 1:numel(V)
        if ismember(V{k}, sim.name), P(:, k) = sim.(V{k})(rq).data;
        elseif ismember(V{k}, exon), j = strcmp(exon, V{k}); P(1:8, k) = init.(V{k})((last-7):last).data; P(9:end, k) = innov0.data(:, j);
        end
    end
    sc = 1:4; g5 = all(isfinite(P(:, sc)), 'all');
    lab = strings(rq); lab = string(lab(:));
    T = array2table(P, 'VariableNames', V); T = addvars(T, lab, 'Before', 1, 'NewVariableNames', 'quarter');
    writetable(T, fullfile(out, 'paths.csv'));
    dn = P(8, strcmp(V, 'AU_N_TARGET')) - log(P(8, strcmp(V, 'AU_N_MKT')));
    W('launch: AU_U %.4f  AU_U_GAP %+.4f  D_n = AU_N_TARGET - log AU_N_MKT %+.6f  | forecast AU_U_GAP peak (h<=12) %+.4f\n', ...
      P(8, 3), P(8, 6), dn, max(P(9:20, 6)));
end
W('WALL5 finite: %d\n', g5);
ok = g3 && g4 && g5 && gc && calok;
v = 'WALLS PASS'; if ~ok, v = 'A WALL FAILED'; end
W('elapsed %.1f s\n', seconds(datetime('now') - t0));
W('FE_DONE %s %s %s %s\n', org, tier, stamp, v);
fprintf('forecast_eval_origin %s %s: %s -> %s\n', org, tier, v, out);
end

function [err, win] = inversion_wall(root, last, desc)
% The data the inversion reads (auspac_baseline's own steps, abbreviated): every residual auspac_baseline inverts is replaced by the
% inverted one, then the history t-7..t is re-simulated from data initial conditions and compared with the data.
global M_ %#ok<GVMIS>
R = desc.residuals;
db = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
drop = intersect(db.name, R.name); for k = 1:numel(drop), db{drop{k}} = []; end
db = equation.evaluate(db, pe_eval_names());
db = db(dates('1994Q1'):last);
firstinv = R.dates(1) - 2;                                   % auspac_baseline inverts on firstinv+2..last
[db, ~] = checkdatabaseforinversion(db(firstinv:last), M_);  % adds the auxiliary lag variables the simulator needs
full = merge(db, R);
innov = full{M_.exo_names{:}};
allv = [setdiff(M_.exo_names, R.name); M_.endo_names];
dm = full{allv{:}};
st = last - 7; win = sprintf('%s..%s', char(st), char(last));
sim = auspac_simul_bw(dm(firstobservedperiod(dm):st-1), 8, innov(st:last));   % ROW DB4.3 (§1.-765): the production route (R180 fallbacks + the Newton helper); the plain call masked a 2008Q2/2003Q4 Newton failure as 'Undefined function'
e = [max(abs(log(sim.AU_YER(st:last).data) - log(db.AU_YER(st:last).data))), ...
     max(abs(log(sim.AU_PQ(st:last).data)  - log(db.AU_PQ(st:last).data))), ...
     max(abs(sim.AU_U(st:last).data   - db.AU_U(st:last).data)), ...
     max(abs(sim.AU_I_AU(st:last).data - db.AU_I_AU(st:last).data))];
err = max(e); if ~isfinite(err), err = Inf; end
end

function L = read_legs(f)
% leg file: one line per leg, "var,instr,v1,v2,...,vN" (mode level, window [1 N])
ln = splitlines(strtrim(string(fileread(f)))); L = struct('var', {}, 'instr', {}, 'mode', {}, 'path', {}, 'window', {});
for i = 1:numel(ln)
    if strlength(strtrim(ln(i))) == 0 || startsWith(ln(i), '#'), continue, end
    p = split(ln(i), ','); v = str2double(p(3:end));
    L(end+1) = struct('var', char(p(1)), 'instr', char(p(2)), 'mode', 'level', 'path', v(:), 'window', [1 numel(v)]); %#ok<AGROW>
end
end

function [s, X] = log_legs(init, H, X, exon, last, L)
% impose level paths on variables whose residual enters diff(log(var)): quarter by quarter, residual += log(target) - log(simulated)
for k = 1:numel(L)
    j = find(strcmp(exon, L(k).instr)); assert(~isempty(j), 'log_legs: %s is not exogenous', L(k).instr);
end
w = min(arrayfun(@(l) l.window(1), L)):max(arrayfun(@(l) l.window(2), L));
s = simul_backward_model(init, H, dseries(X, last+1, exon));
for q = w
    for it = 1:60
        worst = 0;
        for k = 1:numel(L)
            if q < L(k).window(1) || q > L(k).window(2), continue, end
            j = strcmp(exon, L(k).instr); e = log(L(k).path(q - L(k).window(1) + 1)) - log(s.(L(k).var)(last+q).data);
            X(q, j) = X(q, j) + e; worst = max(worst, abs(e));
        end
        s = simul_backward_model(init, H, dseries(X, last+1, exon));
        if worst < 1e-13, break, end
    end
end
end

