function oe1_identity()
% oe1_identity -- programme OB, row OE1: the PLANTED IDENTITY control (specs/OE1_SPEC.md section 3 'Why (b) and (c) coincide', section 6, K8).
% READ-ONLY on the tree it runs in (it compiles the joint there, as every probe does). CWD = <tree>/auspac/model, CALLED BY NAME.
% Two calls, one per tree, the same environment (the shell sets it; oe1_w1.sh does):
%   AUSPAC_RES_CARRY=rebase, AUSPAC_REBASE_YUP / _NADD / _MUP = the RECORD's values READ from the live auspac/parity/rebase_calibration.txt (never
%   typed), AUSPAC_REBASE_WINDOW, AUSPAC_RES_DECAY and AUSPAC_REBASE_SET unset.
%   OE1_ID_MODE=record     on the record's tree: writes OE1_ID_STATE (a .mat) and prints 'OE1 IDENTITY RECORD: DONE'
%   OE1_ID_MODE=candidate  on the W1 workspace after the pilot, BEFORE run_unconditional.sh (so YUP is the record's): reads OE1_ID_STATE and prints
%     OE1 IDENTITY: <PASS|FAIL> daf=<..> expected=<..> others_max=<..> launch_gap=<record>,<candidate> fail=<none|i,ii,iii subset>
% PASS = (i) af(candidate) - af(record) on res_AU_M_O = -(change in au_imp_tar_const + change in au_imp_tar_shift) to 1e-10, both read from the two
% compiled joints; (ii) every other row of the re-base list (auspac_baseline.m:357-365, parsed from the file) identical to 1e-12; (iii) the data-only
% launch gap, gap(launch) less its 12-quarter mean, equal in both trees' dbases to 1e-10. af is the Q1 value of the row's column of innov0 (= af
% when res_decay = 1, :472; innov0 is built from X0 at :1074). The four-decimal 'AU_M D = ...' line is NOT used. In candidate mode with a step
% compiled (form (c)) it also asserts AU_M_SHIFT is an exogenous of the joint, 1 on every projection quarter, and a 0/1 step on history.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'oe1_identity: CWD must be <tree>/auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
mode = getenv('OE1_ID_MODE'); stf = getenv('OE1_ID_STATE');
assert(any(strcmp(mode, {'record', 'candidate'})) && ~isempty(stf), 'oe1_identity: OE1_ID_MODE (record|candidate) and OE1_ID_STATE are required');
assert(strcmp(getenv('AUSPAC_RES_CARRY'), 'rebase'), 'oe1_identity: AUSPAC_RES_CARRY must be rebase');
for v = {'AUSPAC_REBASE_YUP', 'AUSPAC_REBASE_NADD', 'AUSPAC_REBASE_MUP'}
    assert(isfinite(str2double(getenv(v{1}))), 'oe1_identity: %s must be set to the record''s value (read from the live rebase_calibration.txt)', v{1});
end
for v = {'AUSPAC_REBASE_WINDOW', 'AUSPAC_RES_DECAY', 'AUSPAC_REBASE_SET'}
    assert(isempty(getenv(v{1})), 'oe1_identity: %s must be unset', v{1});
end
fprintf('oe1_identity %s | tree %s | YUP %s NADD %s MUP %s\n', mode, fileparts(root), getenv('AUSPAC_REBASE_YUP'), getenv('AUSPAC_REBASE_NADD'), getenv('AUSPAC_REBASE_MUP'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[~, innov0, exon, last, desc] = auspac_baseline(200);
assert(strcmp(desc.res_carry, 'rebase') && desc.res_decay == 1 && desc.res_window == 12, ...
       'oe1_identity: the baseline resolved res_carry %s, res_decay %g, res_window %g (needs rebase, 1, 12)', desc.res_carry, desc.res_decay, desc.res_window);
% the re-base list, parsed from THIS tree's auspac_baseline.m (never typed)
btxt = fileread(fullfile(root, 'parity', 'auspac_baseline.m'));
tk = regexp(btxt, '''(res_AU_\w+)'',\s*''AU_\w+'',\s*''AU_\w+'',\s*''[TH]''', 'tokens');
RB = cellfun(@(c) c{1}, tk, 'UniformOutput', false);
assert(numel(RB) == 9 && numel(unique(RB)) == 9 && any(strcmp(RB, 'res_AU_M_O')), 'oe1_identity: the re-base list did not parse to its nine rows (%d found)', numel(RB));
af = zeros(numel(RB), 1);
for k = 1:numel(RB)
    j = find(strcmp(exon, RB{k}), 1); assert(~isempty(j), 'oe1_identity: %s is not an exogenous of the compiled joint', RB{k});
    x = innov0.(RB{k}).data; af(k) = x(1);
end
pv = @(nm) M_.params(strcmp(M_.param_names, nm));
cst = pv('au_imp_tar_const'); assert(isscalar(cst), 'oe1_identity: au_imp_tar_const not compiled');
dl = pv('au_imp_tar_shift'); if isempty(dl), dl = 0; end
% the data-only launch gap from this tree's dbase
db = dseries(fullfile(root, 'data', 'dbase_updated.mat')); il = find(db.dates == last); assert(numel(il) == 1, 'oe1_identity: launch %s not in the dbase', char(last));
gp = db.AU_M_O.data - log(db.AU_M.data); lg = gp(il) - mean(gp(il-11:il));
fprintf('  launch %s; au_imp_tar_const %.12f; au_imp_tar_shift %.12f; data-only launch gap %+.12f (raw %+.12f, 12-quarter mean %+.12f)\n', char(last), cst, dl, lg, gp(il), mean(gp(il-11:il)));
for k = 1:numel(RB), fprintf('  af %-16s %+.12f\n', RB{k}, af(k)); end
if strcmp(mode, 'record')
    R = struct('RB', {RB}, 'af', af, 'cst', cst, 'dl', dl, 'lg', lg, 'last', char(last)); save(stf, 'R');
    fprintf('OE1 IDENTITY RECORD: DONE (%s)\n', stf);
    return
end
% ---- candidate
if dl ~= 0
    js = find(strcmp(exon, 'AU_M_SHIFT'), 1); assert(~isempty(js), 'oe1_identity: au_imp_tar_shift is compiled but AU_M_SHIFT is not an exogenous of the joint');
    xs = innov0.AU_M_SHIFT.data; hs = db.AU_M_SHIFT.data; hs = hs(isfinite(hs)); sw = find(diff(hs) ~= 0);
    okS = all(xs == 1) && all(hs == 0 | hs == 1) && numel(sw) == 1 && hs(end) == 1;
    fprintf('  AU_M_SHIFT: projection all 1 %d (min %g max %g over %d quarters); history a single 0 -> 1 step %d\n', all(xs == 1), min(xs), max(xs), numel(xs), numel(sw) == 1 && hs(end) == 1);
    assert(okS, 'OE1 IDENTITY: FAIL -- AU_M_SHIFT is not 1 on the projection or not a 0/1 step on history');
end
L = load(stf); R = L.R;
assert(isequal(R.RB, RB), 'oe1_identity: the re-base lists of the two trees differ');
assert(strcmp(R.last, char(last)), 'oe1_identity: the launch quarters differ (%s, %s)', R.last, char(last));
im = find(strcmp(RB, 'res_AU_M_O')); oth = setdiff(1:numel(RB), im);
daf = af(im) - R.af(im); expd = -((cst - R.cst) + (dl - R.dl)); omax = max(abs(af(oth) - R.af(oth)));
p1 = abs(daf - expd) < 1e-10; p2 = omax < 1e-12; p3 = abs(lg - R.lg) < 1e-10;
for k = oth, fprintf('  other row %-16s record %+.12f candidate %+.12f diff %+.2e\n', RB{k}, R.af(k), af(k), af(k) - R.af(k)); end
fprintf('  (i) %d: daf %+.12f against -(d const %+.12f + d shift %+.12f) = %+.12f, diff %.2e | (ii) %d: others max %.2e | (iii) %d: launch gap %+.12f -> %+.12f\n', ...
        p1, daf, cst - R.cst, dl - R.dl, expd, daf - expd, p2, omax, p3, R.lg, lg);
lb = {'i', 'ii', 'iii'}; fl = lb(~[p1, p2, p3]); if isempty(fl), fl = {'none'}; end   % which legs failed (K8 (ii) alone may be pilot round-off: read the rows above)
fprintf('OE1 IDENTITY: %s daf=%+.12f expected=%+.12f others_max=%.3e launch_gap=%+.12f,%+.12f fail=%s\n', ternary(p1 && p2 && p3, 'PASS', 'FAIL'), daf, expd, omax, R.lg, lg, strjoin(fl, ','));
end
function s = ternary(c, a, b), if c, s = a; else, s = b; end, end
