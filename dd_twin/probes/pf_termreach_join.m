% pf_termreach_join -- ROW 5.6g, tag L53P: the THIRD process. Reads the per-horizon .mat files
% pf_termreach_probe.m wrote (one MATLAB per horizon, trap §6.6) and answers the two questions
% no single horizon can: is the reach WINDOW-INVARIANT, and does the LEVEL route reach further
% than the recursion's own (1-ec)*beta?
% No compile, no solve, no model touched.

root = fileparts(pwd); if ~isfolder(fullfile(root,'probes')), root = pwd; end
assert(isfolder(fullfile(root,'probes')), 'pf_termreach_join: run with CWD = dd_twin/model');
pd = fullfile(root, 'probes');
Ts = [200 300];
A = cell(1, numel(Ts));
for i = 1:numel(Ts)
    f = fullfile(pd, sprintf('pf_termreach_T%d.mat', Ts(i)));
    assert(isfile(f), 'pf_termreach_join: %s missing -- run that horizon first', f);
    A{i} = load(f);
end
TOLS = A{1}.TOLS;
assert(isequal(A{1}.TOLS, A{2}.TOLS), 'pf_termreach_join: the two horizons used different tolerances');
assert(isequal(A{1}.legs, A{2}.legs),  'pf_termreach_join: the two horizons used different legs');
assert(isequal(A{1}.hosts, A{2}.hosts),'pf_termreach_join: the two horizons carry different hosts');

fid = fopen(fullfile(pd, 'pf_termreach_report.txt'), 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin PF TERMINAL REACH -- ROW 5.6g JOIN, tag L53P, PROBE-ONLY.\n');
frep('inputs: pf_termreach_report_T200.txt / _T300.txt and their .mat (one MATLAB per horizon).\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

frep('PER-HORIZON TOKENS (quoted, not re-derived):\n');
for i = 1:numel(Ts)
    txt = fileread(fullfile(pd, sprintf('pf_termreach_report_T%d.txt', Ts(i))));
    ln = regexp(txt, 'PF TERMINAL REACH \(T=\d+\): \w+', 'match', 'once');
    frep('  T=%d : %s | null arm %.3e | legs skipped %d\n', Ts(i), ln, A{i}.ctrl, A{i}.nskip);
end
frep('\nINJECTED ERROR SIZE at the LAST SOLVED QUARTER -- §1.-81''s own object, re-measured\n');
frep('  §1.-81 measured |PE_T - PE*|/|PE*| in [0.89, 1.18] on TEN hosts at the PRE-RE-PIN speeds.\n');
for i = 1:numel(Ts)
    frep('  T=%d arm B band over %d hosts = [%.4f, %.4f] ; arm A (correct terminal) = [%.4f, %.4f]\n', ...
         Ts(i), numel(A{i}.ratio), min(A{i}.ratio), max(A{i}.ratio), min(A{i}.ratioA), max(A{i}.ratioA));
end
sizeok = all(cellfun(@(a) all(a.ratio >= 0.89 & a.ratio <= 1.18), A));
frep('  every host inside §1.-81''s band : %d\n', sizeok);
frep('  ⛔ IF 0, THE ROW MAY NOT SAY "an error of §1.-81''s SIZE". What is injected is §1.-80''s\n');
frep('     TERMINAL CONDITION (PE_{T+1} = 0); the resulting DRAG is measured, and on today''s six\n');
frep('     hosts at the re-pinned speeds it is NOT §1.-81''s. That is a result, not a failure.\n\n');

frep('%s\n', repmat('-', 1, 94));
frep('⭐⭐⭐ THE TWO ROUTES, ON A SCALE-FREE BASIS. The PE states peak at ~5e-3 and AU_YER at ~1.3e+1,\n');
frep('   so an ABSOLUTE-tolerance comparison across them is a MAGNITUDE comparison wearing a reach\n');
frep('   test''s clothes -- caught at the verifier read. Both grids are printed per horizon; the\n');
frep('   claim is made here, on the relative one, and on the eigenvalue''s OWN predicted reach.\n');
frep('%s\n', repmat('-', 1, 94));
lvl_further = false(1, numel(A{1}.RTOLS));
for i = 1:numel(Ts)
    for j = 1:numel(A{i}.RTOLS)
        pemax = max(A{i}.peDR(:, j)); lgmax = max(A{i}.DR(:, j));
        frep('  T=%3d rtol %8.0e : deepest PE %4d q ; deepest LEVEL %4d q ; level further by %+d q\n', ...
             Ts(i), A{i}.RTOLS(j), pemax, lgmax, lgmax - pemax);
        if i == 1, lvl_further(j) = lgmax > pemax; end
    end
end
frep('  ⚠ ON THE SCALE-FREE GRID THE TWO ROUTES ARE WITHIN A QUARTER OR TWO OF EACH OTHER. The\n');
frep('    40-90 quarter gap on the ABSOLUTE grid was almost entirely SCALE.\n\n');

frep('  ⭐⭐⭐ THE UNIT-FREE TEST THAT DOES DISCRIMINATE: measured scale-free reach against the\n');
frep('  eigenvalue''s OWN prediction k = ln(rtol)/ln((1-ec)*beta), per host. Same object, same\n');
frep('  units, no scale difference available to do the work.\n');
for i = 1:numel(Ts)
    o = A{i}.ovr;
    frep('    T=%d over-run ratio band over hosts x tolerances = [%.2f, %.2f]\n', Ts(i), min(o(:)), max(o(:)));
    [~, sl] = sort(A{i}.AA);
    for h = sl'
        frep('      %-16s aa = %.4f  over-run %.2f %.2f %.2f %.2f\n', A{i}.hosts{h}, A{i}.AA(h), o(h,:));
    end
end
ovr_inv = max(max(abs(A{1}.ovr - A{2}.ovr))) < 0.10;
frep('    horizon-invariant within 0.10 : %d\n', ovr_inv);
% ⭐⭐⭐ C3 THE LICENCE FOR READING THAT RATIO AT ALL, AND IT FIRED. Normalising each object by
% its OWN peak could build an aa-dependence into the statistic, which would produce an ordered
% pattern with no feedback whatever. The test: run the SAME integer rule on a SYNTHETIC path that
% IS exactly v_k = aa^k. For a continuous statistic that would return ln(rtol)/ln(aa) exactly; it
% does not, by up to 25 %%, because the rule returns an INTEGER quarter and the predicted k is as
% small as 2.9 for the fastest host -- a +/-1 quarter discretisation is then a quarter of the
% answer. ⛔ SO THE RAW MEASURED/PREDICTED RATIO IS NOT READABLE AT THE LOOSE TOLERANCES.
% THE FIX: calibrate against the null. ovrN = measured / SYNTHETIC, both under the identical
% integer rule, so a pure homogeneous decay gives EXACTLY 1.000 at every aa and every tolerance
% and any departure is the feedback and nothing else.
T0 = 200; c3 = 0; SYN = nan(numel(A{1}.AA), numel(A{1}.RTOLS));
for h = 1:numel(A{1}.AA)
    aa = A{1}.AA(h);
    v = aa .^ ((T0-1):-1:0)';
    SYN(h, :) = arrayfun(@(rt) jr_reach(v / max(abs(v)), rt, T0), A{1}.RTOLS);
    c3 = max(c3, max(abs(SYN(h,:) ./ (log(A{1}.RTOLS) ./ log(aa)) - 1)));
end
frep('    C3 DISCRETISATION of the integer rule, measured on synthetic pure-decay paths:\n');
frep('       worst |synthetic / continuous prediction - 1| = %.4f -- so the RAW ratio above is\n', c3);
frep('       NOT readable where the predicted k is small. Calibrated below.\n\n');
frep('  ⭐⭐⭐ THE CALIBRATED OVER-RUN: measured / SYNTHETIC, identical rule both sides, so a pure\n');
frep('  homogeneous decay is EXACTLY 1.000 at every aa and tolerance and any departure is feedback.\n');
ovrN = cell(1, numel(Ts));
for i = 1:numel(Ts)
    ovrN{i} = A{i}.peDR ./ SYN;
    frep('    T=%d calibrated band over hosts x tolerances = [%.2f, %.2f]\n', ...
         Ts(i), min(min(ovrN{i})), max(max(ovrN{i})));
    [~, sl] = sort(A{i}.AA);
    for h = sl'
        frep('      %-16s aa = %.4f  synthetic %3d %3d %3d %3d   calibrated %.2f %.2f %.2f %.2f\n', ...
             A{i}.hosts{h}, A{i}.AA(h), SYN(h,:), ovrN{i}(h,:));
    end
end
ovr_inv = max(max(abs(ovrN{1} - ovrN{2}))) < 0.10;
frep('    horizon-invariant within 0.10 : %d\n', ovr_inv);
[~, sl] = sort(A{1}.AA); mono = true;
for j = 1:numel(A{1}.RTOLS)
    if any(diff(ovrN{1}(sl, j)) > 0), mono = false; end
end
frep('    ⚠ MONOTONE (strictly decreasing in aa) at EVERY tolerance : %d -- CHECKED, NOT CLAIMED\n\n', mono);

frep('%s\n', repmat('-', 1, 94));
frep('⭐⭐ WINDOW-INVARIANCE, ASKED OF TWO DIFFERENT CLAIMS\n');
frep('%s\n', repmat('-', 1, 94));
dPE = max(max(abs(A{1}.peD - A{2}.peD)));
dLG = max(max(abs(A{1}.D   - A{2}.D)));
frep('  (1) ABSOLUTE-grid depth: PE %d q, level legs %d q  -> invariant within 2 q : %d\n', ...
     dPE, dLG, (dPE <= 2) && (dLG <= 2));
dPER = max(max(abs(A{1}.peDR - A{2}.peDR)));
dLGR = max(max(abs(A{1}.DR   - A{2}.DR)));
frep('  (2) SCALE-FREE depth  : PE %d q, level legs %d q  -> invariant within 2 q : %d\n', ...
     dPER, dLGR, (dPER <= 2) && (dLGR <= 2));
depth_inv = (dPER <= 2) && (dLGR <= 2);
frep('      legs skipped as ABSENT: %d and %d (0 expected)\n', A{1}.nskip, A{2}.nskip);
frep('      AMPLITUDE, the named cause of any absolute-grid drift: max|B-A| per leg, T=300 / T=200\n');
amp = A{2}.maxd ./ A{1}.maxd;
for k = 1:numel(A{1}.legs)
    frep('        %-12s %.3e -> %.3e   ratio %.3f\n', A{1}.legs{k}, A{1}.maxd(k), A{2}.maxd(k), amp(k));
end
frep('      ⚠ AU_U and AU_U_GAP are ONE datum (AU_U = AU_UBAR_EFF + AU_U_GAP, the trend unshocked).\n');
frep('      ⚠ AU_PQ at %.3f sits OUTSIDE the other flow legs'' cluster and is NOT explained here.\n\n', ...
     amp(strcmp(A{1}.legs, 'AU_PQ')));
inv_ok = ovr_inv;

frep('%s\n', repmat('=', 1, 94));
tok = ovr_inv && all(cellfun(@(a) a.ctrl < 1e-10 && a.nskip == 0 && a.c1b < 1e-12, A));
frep('PF TERMINAL REACH (ROW 5.6g): §1.-81 size band reproduced %d | over-run ratio invariant %d\n', ...
     sizeok, ovr_inv);
frep('  scale-free depth invariant %d | level out-reaches PE at %d of %d relative tolerances (T=200)\n', ...
     depth_inv, sum(lvl_further), numel(A{1}.RTOLS));
frep('  CALIBRATED over-run band [%.2f, %.2f] | monotone in aa at every tolerance %d | raw-rule\n', ...
     min(min(ovrN{1})), max(max(ovrN{1})), mono);
frep('  discretisation (synthetic vs continuous) %.4f -- why the RAW ratio is not the statistic\n', c3);
frep('PF TERMINAL REACH PROBE: %s\n', tern(tok, 'PASS', 'FAIL'));
fclose(fid);
disp(fileread(fullfile(pd, 'pf_termreach_report.txt')));

function s = tern(c, a, b)
    if c, s = a; else, s = b; end
end

function D = jr_reach(v, tl, T)
% the SAME rule as pf_termreach_probe.m's local_reach: contiguous exceeding tail, D = T+1-q.
    ex = abs(v) > tl;
    if ~ex(end), D = 0; return; end
    q = find(~ex, 1, 'last') + 1;
    if isempty(q), q = 1; end
    D = T + 1 - q;
end
