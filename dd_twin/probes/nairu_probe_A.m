% nairu_probe_A — D1 step 2 (register §1.-93; rule DECISION_RULE_A.md in
% research/dd_twin_d1_nairu_2026-08-22/). Exact death quarter, divergence vs
% marginality, fixed-size NAIRU sweep — on the RE-APPLIED state port. CWD = model.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nairu_probe_A: CWD must be dd_twin/model');
assert(any(strcmp(M_.endo_names, 'AU_YH_RATIO')), 'nairu_probe_A: port not applied');
root = fileparts(pwd);
report = fullfile(root, 'probes', 'nairu_probe_A_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin NAIRU PROBE A — death quarter / divergence-vs-marginality / NAIRU sweep (§1.-93)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
ec_m = pval('au_ecm_pac_mining'); T = ceil(20 + log(1e-5)/log(1 - ec_m));
shock = log(1.10);
[init, innov0, exon, last] = twin_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
rs = (last+1):(last+T);
ishk = find(strcmp(exon,'res_AU_PCOM')); iub = find(strcmp(exon,'AU_UBAR'));
ugap0 = sim0.AU_U_GAP(rs).data;
maxit0 = options_.simul.maxit; tolf0 = options_.dynatol.f;
P = struct('init',init,'innov0',innov0,'exon',{exon},'last',last,'T',T,'ishk',ishk,'iub',iub,'shock',shock);
dfile = fullfile(root, 'probes', 'nairu_probe_A_diary.txt');

% LEG A1 — exact death quarter
[D, s1] = npa_death(P, 0, dfile);
frep('LEG A1 exact death quarter (no override, maxit %d, dynatol.f %.0e): D = %d of %d\n', maxit0, tolf0, D, T);
ctrl1 = D > 300 && D <= 312;
frep('  CONTROL parsed D inside the §1.-92 rung bracket (300, 312] : %s\n', string(ctrl1));

% LEG A2 (i) numerical legs
frep('\nLEG A2(i) numerical sensitivity of the death quarter:\n');
cfg = {200, 1e-9, 'baseline'; 1000, 1e-9, 'maxit 1000'; 200, 1e-8, 'dynatol.f 1e-8'; 1000, 1e-8, 'both'};
Dn = zeros(size(cfg,1),1);
for c = 1:size(cfg,1)
    options_.simul.maxit = cfg{c,1}; options_.dynatol.f = cfg{c,2};
    Dn(c) = npa_death(P, 0, dfile);
    frep('  %-16s : D = %d\n', cfg{c,3}, Dn(c));
end
options_.simul.maxit = maxit0; options_.dynatol.f = tolf0;
num_moves = max(Dn) - Dn(1);

% LEG A2 (ii) trajectory read on the longest solvable path (rerun at D-1)
Dl = D - 1; sl = npa_solve_at(P, 0, Dl);
rl = (last+1):(last+Dl);
frep('\nLEG A2(ii) trajectory on the longest solvable path (Q1..Q%d): last value | 20q growth ratio |x(end)|/|x(end-20)|\n', Dl);
vars = {'AU_I_GAP','AU_PI_GAP','AU_Y_GAP','AU_U_GAP','AU_S_GAP','AU_I10Y_GAP','AU_YH_RATIO','AU_PIBAR'};
geo = {};
for v = vars
    x = sl.(v{1})(rl).data; r20 = abs(x(end))/max(abs(x(end-20)), 1e-12);
    frep('  %-12s : %+.5f | %.3f\n', v{1}, x(end), r20);
    if r20 > 2 && any(strcmp(v{1}, {'AU_I_GAP','AU_PI_GAP','AU_Y_GAP','AU_U_GAP','AU_S_GAP','AU_I10Y_GAP','AU_YH_RATIO'})), geo{end+1} = v{1}; end
end
cs = log(sl.AU_HH_COR(rl).data ./ sl.AU_YER(rl).data);
frep('  %-12s : %+.5f | %.3f\n', 'log(C/Y)', cs(end), abs(cs(end))/max(abs(cs(end-20)),1e-12));
frep('  geometric-growth flags: %s\n', strjoin([geo, {''}], ' '));

% LEG A3 — fixed-size NAIRU sweep
frep('\nLEG A3 fixed NAIRU shift (AU_UBAR lowered flat by delta pp from Q1): delta | D | max|dU_GAP| (pp) | terminal Y_GAP\n');
deltas = [0 0.05 0.10 0.25 0.50]; D3 = zeros(size(deltas));
for k = 1:numel(deltas)
    [D3(k), sk] = npa_death(P, -deltas(k), dfile);
    Tk = min(D3(k)-1, T); if D3(k) > T, Tk = T; end
    if ~isempty(sk)
        rk = (last+1):(last+Tk); dug = sk.AU_U_GAP(rk).data - ugap0(1:Tk);
        frep('  %.2f | %d | %.4f | %+.5f\n', deltas(k), D3(k), max(abs(dug)), sk.AU_Y_GAP(rk(end)).data);
    else
        frep('  %.2f | %d | n/a | n/a\n', deltas(k), D3(k));
    end
end
ctrl3 = D3(1) == D;
frep('  CONTROL delta = 0 reproduces D exactly : %s\n', string(ctrl3));

% verdict
frep('\n');
if ~(ctrl1 && ctrl3)
    frep('PROBE A: RUN DOES NOT STAND (control)\n');
elseif num_moves >= 20 || max(Dn) > T
    frep('PROBE A: MARGINAL (numerical legs move D by %d quarters; max D = %d)\n', num_moves, max(Dn));
elseif num_moves <= 2 && ~isempty(geo)
    frep('PROBE A: DIVERGENT (numerical legs move D by %d; geometric growth in %s)\n', num_moves, strjoin(geo, ','));
else
    frep('PROBE A: MIXED (numerical legs move D by %d; geometric flags: %s)\n', num_moves, strjoin([geo,{'none'}], ','));
end
fclose(fid); type(report);

function [D, s] = npa_death(P, dub, dfile)
% solve the full-horizon shocked path with a flat UBAR shift; return the Newton's
% failing quarter (T+1 if it solves) and the solved path (empty on death).
X1 = P.innov0.data; X1(1,P.ishk) = X1(1,P.ishk) + P.shock; X1(:,P.iub) = X1(:,P.iub) + dub;
if isfile(dfile), delete(dfile); end
diary(dfile); s = []; D = P.T + 1;
try
    s = simul_backward_model(P.init, P.T, dseries(X1, P.last+1, P.exon));
catch
end
diary off;
txt = fileread(dfile);
tok = regexp(txt, 'Newton failed on iteration i = (\d+)', 'tokens');
if ~isempty(tok), D = str2double(tok{end}{1}); s = []; end
end

function s = npa_solve_at(P, dub, Th)
X1 = P.innov0.data; X1(1,P.ishk) = X1(1,P.ishk) + P.shock; X1(:,P.iub) = X1(:,P.iub) + dub;
s = simul_backward_model(P.init, Th, dseries(X1(1:Th,:), P.last+1, P.exon));
end
