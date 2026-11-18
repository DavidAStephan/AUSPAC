% vintage_smoke -- ROW DB7.3 (register §1.-761): THE VINTAGE SMOKE TEST. Run after the pilot of a new data vintage and BEFORE any battery:
% the no-shock R0 path to H = 160 must be sane, or the vintage must not reach a battery. Walls (each printed with its measurement):
%   V1 FINITE   AU_YER, AU_U, AU_PQ_NM, AU_I_GAP finite over the horizon;
%   V2 PRICES   every price level's quarterly growth on the projection stays inside +-4 x its HISTORICAL standard deviation (history = the
%               database to the launch; the log indices AU_P_*_L grow by their difference, the levels AU_PQ_NM, AU_PQ, AU_W, AU_PGDP by dlog);
%   V3 UGAP     |AU_U_GAP| <= 3 pp over the horizon;
%   V4 C-EQ     a partnered one-quarter +100 bp conditioned policy path (condition_path, the scenario tool's own loop) equals the directly fired
%               eps_i arm (0.25 on res_AU_I_GAP and its belief partner) to 1e-9 on GDP -- the vintage's scenario tool is tied to its IRFs.
% Token: 'VINTAGE SMOKE: PASS' / 'FAIL' in auspac/probes/vintage_smoke_report.txt (self-locating: a clone writes its own report).
% Calibration of the bars (the workflow's): they must PASS on the record vintage and FAIL on the 2022Q2 re-fit (DB4.1); both are printed.
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(auspac_paths('dynare')); dynare_config; set(0,'DefaultFigureVisible','off');
addpath(fullfile(root,'parity')); addpath(fullfile(root,'model')); addpath(fullfile(root,'scenario'));
cd(fullfile(root,'model')); global M_ options_ oo_ %#ok<GVMIS>
H = 160; SDK = 4; UBAR = 3; CEQ = 1e-9;
fid = fopen(fullfile(root,'probes','vintage_smoke_report.txt'),'w'); rep = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system(['git hash-object ' fullfile(root,'model','consumption_joint.mod')]); sha = strtrim(sha);
rep('VINTAGE SMOKE -- ROW DB7.3 | model %s | H = %d | run stamp %s\n', sha(1:min(12,end)), H, datestr(now,'yyyy-mm-dd HH:MM:SS'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[init, innov0, exon, last, desc] = auspac_baseline(H);
rep('baseline: launch %s | res_carry=%s trend=%d (READ from auspac_baseline''s desc)\n', char(last), desc.res_carry, desc.trend);
% ROW SB (R449, confirmed R452): the production wrapper, block-recursive fallback first (the default solver stops at quarter 2 of the A3F3 launch)
s0 = auspac_simul_bw(init, H, innov0, [2 9 0]); rs = (last+1):(last+H);
% ---- V1
V1 = true; for v = {'AU_YER','AU_U','AU_PQ_NM','AU_I_GAP'}, V1 = V1 && all(isfinite(s0.(v{1})(rs).data)); end
rep('V1 FINITE over %dq (AU_YER, AU_U, AU_PQ_NM, AU_I_GAP): %d\n', H, V1);
% ---- V2: historical growth s.d. from the database the pilot built (to the launch), projection growth from s0
db = dseries(fullfile(root,'data','dbase_updated.mat'));
P = {'AU_PQ_NM','AU_PQ','AU_W','AU_PGDP','AU_P_C_L','AU_P_M_L','AU_P_X_L','AU_P_IB_L','AU_P_IH_L'};
V2 = true; rep('V2 PRICES: projection growth inside +-%d x historical s.d. (per quarter)\n', SDK);
rep('   %-10s %10s %10s %8s  %s\n', 'price', 'hist sd', 'max|g|', 'ratio', 'verdict');
for k = 1:numel(P)
    v = P{k}; islog = endsWith(v, '_L');
    if ~any(strcmp(db.name, v)) || ~any(strcmp(s0.name, v)), rep('   %-10s absent in the database or the model: skipped\n', v); continue, end
    h = db{v}.data; h = h(isfinite(h)); if islog, gh = diff(h); else, gh = diff(log(h)); end
    x = s0.(v)(rs).data; if islog, gp = diff(x); else, gp = diff(log(x)); end
    sd = std(gh); r = max(abs(gp)) / sd; ok = isfinite(r) && r <= SDK; V2 = V2 && ok;
    rep('   %-10s %10.5f %10.5f %8.2f  %s\n', v, sd, max(abs(gp)), r, ternary_(ok, 'ok', 'OUTSIDE'));
end
rep('V2 PRICES: %d\n', V2);
% ---- V3
ug = s0.AU_U_GAP(rs).data; V3 = all(isfinite(ug)) && max(abs(ug)) <= UBAR;
rep('V3 UGAP |AU_U_GAP| <= %g pp over the horizon: max %.3f pp @Q%d : %d\n', UBAR, max(abs(ug)), find(abs(ug) == max(abs(ug)), 1), V3);
% ---- V4: the scenario loop's partnered +100 bp one-quarter path vs the fired arm
leg = struct('var', 'AU_I_GAP', 'instr', 'res_AU_I_GAP', 'mode', 'delta', 'path', 0.25, 'window', [1 1]);
[sc, ~, info] = condition_path(init, H, innov0, exon, last, s0, leg, struct('beliefs', 'partnered'));
X = innov0.data; ex = [{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')];
for e = 1:numel(ex), ie = find(strcmp(exon, ex{e}), 1); assert(~isempty(ie), 'vintage_smoke: %s not exogenous', ex{e}); X(1, ie) = X(1, ie) + 0.25; end
sf = auspac_simul_bw(init, H, dseries(X, last+1, exon), [2 9 0]);
dyc = 100*(log(sc.AU_YER(rs).data) - log(s0.AU_YER(rs).data)); dyf = 100*(log(sf.AU_YER(rs).data) - log(s0.AU_YER(rs).data));
ceq = max(abs(dyc - dyf)); V4 = isfinite(ceq) && ceq <= CEQ && info.leg(1).S2;
rep('V4 C-EQ conditioned +100 bp (partnered) vs fired eps_i arm: max |dGDP diff| %.2e (wall %.0e), leg hit %d : %d\n', ceq, CEQ, info.leg(1).S2, V4);
du = sf.AU_U(rs).data - s0.AU_U(rs).data;
rep('   GDP %% dev Q1/Q4/Q8/Q12: %s | u pp dev: %s\n', mat2str(dyf([1 4 8 12])', 4), mat2str(du([1 4 8 12])', 4));
ok = V1 && V2 && V3 && V4;
rep('\nVINTAGE SMOKE: %s\n', ternary_(ok, 'PASS', 'FAIL'));
fclose(fid); fprintf('VINTAGE SMOKE: %s\n', ternary_(ok, 'PASS', 'FAIL'));
function v = ternary_(c, a, b), if c, v = a; else, v = b; end, end
