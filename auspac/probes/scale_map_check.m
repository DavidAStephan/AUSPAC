% scale_map_check — S2's own correctness test: the units map of
% research/model_build/dd_twin_port/dd_twin_scale_hygiene_2026-08-22/DECISION_RULE.md §2, asserted series by
% series against the PRE-CHANGE bridge, BEFORE any block is re-estimated.
%
% This exists because a units map is a set of falsifiable predictions and the cheapest
% place to falsify it is the bridge. Three classes are checked and each is named in the
% rule: PREDICTED MOVERS must move by exactly the stated factor; the two COMPOSITION
% invariants (AU_ELS_L, and the price target's ULC object log(AU_W) - AU_PROD_TR) must
% not move at all — they are what tests that the $bn and the millions bridge COMPOSE;
% and every gap/ratio must be untouched.
%
% Run from the repo root:
%   matlab -batch "run('auspac/probes/run_scale_map_check.m')"

root = fileparts(fileparts(mfilename('fullpath')));
oldf = fullfile(root, '..', 'research', 'model_build/dd_twin_port/dd_twin_scale_hygiene_2026-08-22', 'before', 'data', 'dbase_OLD.mat');
assert(isfile(oldf), 'scale_map_check: the pre-change dbase archive is missing');
report = fullfile(root, 'probes', 'scale_map_check_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC SCALE MAP CHECK — S2 of the scale-hygiene pass (register §1.-94)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

O = dseries(oldf);
N = dseries(fullfile(root, 'data', 'dbase.mat'));
L3 = log(1000); L6 = log(1e6);
TOL = 1e-10;                                     % Tier A / Tier C, per the rule
allpass = true;

% factor: the predicted RATIO new/old for a LEVEL series (1 = invariant)
MOVERS = { ...
  'AU_YER',1/1000; 'AU_HH_COR',1/1000; 'AU_IB_M',1/1000; 'AU_IB_NM',1/1000; ...
  'AU_IH',1/1000; 'AU_X',1/1000; 'AU_M',1/1000; 'AU_G',1/1000; 'AU_ABS',1/1000; ...
  'AU_REST_DEM',1/1000; 'AU_COE',1/1000; 'AU_HH_DIR',1/1000; 'AU_K',1; 'AU_KB',1; ...
  'AU_KH',1; 'AU_PQ',1; 'AU_N',1/1e6; 'AU_W',1000};
frep('--- PREDICTED MOVERS, level ratio new/old (rule §2) --------------------------\n');
frep('%-14s %14s %14s %14s %10s  %s\n','series','predicted','measured','max|rel dev|','','ok');
for k = 1:size(MOVERS,1)
    v = MOVERS{k,1}; f = MOVERS{k,2};
    a = O{v}.data; b = N{v}.data; m = isfinite(a) & isfinite(b) & a ~= 0;
    r = b(m) ./ a(m); dev = max(abs(r/f - 1));
    ok = dev < TOL; allpass = allpass && ok;
    frep('%-14s %14.6e %14.6e %14.3e %10s  %s\n', v, f, median(r), dev, '', string(ok));
end

% LOG-LEVEL movers: predicted ADDITIVE shift
% ⚠ `AU_EFF_L` +L6 IS RECORDED, NOT QUIETLY ADDED. The pre-registered rule's §2 TABLE
% omitted it while §2's own composition argument named the shift explicitly ("the CES
% efficiency inversion lE = log(el^{1/xi}/L_act) moves by +L6 because L_act = AU_N*hrs
% moves by -L6"). AU_EFF_L IS that lEbar, so the prediction existed and the table was
% incomplete; the first run of this check scored it in the bit-identical list and it
% read 1.382e+01 = L6 exactly. The omission is written up in FINDINGS.md rather than
% erased — the rule is not edited after the fact. It is also the reason AU_ELS_L is
% invariant: supply.mod:148 writes AU_ELS_L = AU_EFF_L + AU_LSUP_L + log(1-UBAR/100),
% so the +L6 and the -L6 cancel INSIDE the compiled model as well as in the bridge.
SHIFTS = {'AU_NSUP_L',-L6; 'AU_NSTAR_L',-L6; 'AU_LSUP_L',-L6; 'AU_EFF_L',+L6; ...
          'AU_YSTAR_L',-L3; 'AU_IAD_L',-L3; 'AU_PROD_TR',+L3; 'AU_ELS_L',0};
frep('\n--- PREDICTED MOVERS, log-level additive shift (rule §2) ---------------------\n');
frep('%-14s %14s %14s %14s  %s\n','series','predicted','measured','max|dev|','ok');
for k = 1:size(SHIFTS,1)
    v = SHIFTS{k,1}; d = SHIFTS{k,2};
    a = O{v}.data; b = N{v}.data; m = isfinite(a) & isfinite(b);
    df = b(m) - a(m); dev = max(abs(df - d));
    ok = dev < TOL; allpass = allpass && ok;
    frep('%-14s %14.6f %14.6f %14.3e  %s\n', v, d, median(df), dev, string(ok));
end

% ⚠ THE TWO COMPOSITION CHECKS. These are why the map is written as two bridges rather
% than as a list of divisions: each is a quantity built from BOTH bridges, and each is
% predicted EXACTLY invariant. If the $bn and the millions bridge disagreed anywhere,
% these move and nothing else would say so.
frep('\n--- COMPOSITION INVARIANTS (both bridges at once — rule §2) -------------------\n');
els_a = O.AU_ELS_L.data; els_b = N.AU_ELS_L.data; m = isfinite(els_a) & isfinite(els_b);
d_els = max(abs(els_b(m) - els_a(m)));
frep('  AU_ELS_L (lE gains +L6 from L_act, lstar loses L6)      max|dev| = %.3e : %s\n', ...
     d_els, string(d_els < TOL));
ulc_a = log(O.AU_W.data) - O.AU_PROD_TR.data;
ulc_b = log(N.AU_W.data) - N.AU_PROD_TR.data;
m = isfinite(ulc_a) & isfinite(ulc_b);
d_ulc = max(abs(ulc_b(m) - ulc_a(m)));
frep('  log(AU_W) - AU_PROD_TR  (the price target''s ULC object)  max|dev| = %.3e : %s\n', ...
     d_ulc, string(d_ulc < TOL));
ulc2_a = log(O.AU_COE.data ./ O.AU_YER.data); ulc2_b = log(N.AU_COE.data ./ N.AU_YER.data);
m = isfinite(ulc2_a) & isfinite(ulc2_b);
d_ulc2 = max(abs(ulc2_b(m) - ulc2_a(m)));
frep('  log(AU_COE/AU_YER)      (the price host''s ULC leg)       max|dev| = %.3e : %s\n', ...
     d_ulc2, string(d_ulc2 < TOL));
% the COE identity in the NEW units — the arithmetic that says the two bridges compose
ci = max(abs(N.AU_COE.data - N.AU_W.data .* (N.AU_N_M.data.*N.AU_ESH_M.data + N.AU_N_NMK.data.*N.AU_ESH_NMK.data + N.AU_N_AG.data.*N.AU_ESH_AG.data + N.AU_N_MKT.data.*N.AU_ESH_MKT.data)));   % ROW SP.H7: W per employee
frep('  AU_COE = AU_W*AU_N in the new units                     max|dev| = %.3e : %s\n', ...
     ci, string(ci < 1e-12));
comp_ok = d_els < TOL && d_ulc < TOL && d_ulc2 < TOL && ci < 1e-12;
allpass = allpass && comp_ok;

% --- INVARIANTS: every gap / rate / ratio the bridge builds must be untouched.
% Two tiers, and the distinction is not cosmetic. A series the bridge does not touch
% at ANY point must be BIT-IDENTICAL — anything else means a bridge leaked. A series
% DERIVED from a moved object (a gap, a log-difference) is re-rounded by re-dividing
% before taking the log, so its criterion is Tier A's 1e-10, not bit-equality. Scoring
% the second group as bit-identical is what the first run of this check did, and it
% produced three false FAILs at 1e-16..1e-13 alongside the one real finding (AU_EFF_L).
INV_BIT = {'AU_U_GAP','AU_U','AU_UBAR','AU_I_GAP','AU_PI_GAP','AU_PIBAR', ...
           'AU_I10Y_GAP','AU_S_GAP','AU_RKB_GAP','AU_PCOM_L','AU_WDR_L','AU_YHAT_US'};
INV_TA  = {'AU_Y_GAP','AU_PIW_GAP','AU_H_Q_YER'};
frep('\n--- INVARIANTS, untouched by either bridge: must be BIT-IDENTICAL ------------\n');
inv_ok = true;
for k = 1:numel(INV_BIT)
    v = INV_BIT{k}; a = O{v}.data; b = N{v}.data;
    m = isfinite(a) | isfinite(b);
    d = max(abs(b(m) - a(m))); if ~isfinite(d), d = 0; end
    ok = d == 0; inv_ok = inv_ok && ok;
    frep('  %-14s max|new-old| = %.3e : %s\n', v, d, string(ok));
end
frep('\n--- INVARIANTS, DERIVED from moved objects: Tier A (<= %.0e, re-rounding only) -\n', TOL);
for k = 1:numel(INV_TA)
    v = INV_TA{k}; a = O{v}.data; b = N{v}.data;
    m = isfinite(a) | isfinite(b);
    d = max(abs(b(m) - a(m))); if ~isfinite(d), d = 0; end
    ok = d < TOL; inv_ok = inv_ok && ok;
    frep('  %-14s max|new-old| = %.3e : %s\n', v, d, string(ok));
end
allpass = allpass && inv_ok;

% --- and the identity the whole demand side rests on, in the new units.
id = N.AU_YER.data - (N.AU_HH_COR.data + N.AU_IB_M.data + N.AU_IB_NM.data + ...
      N.AU_IH.data + N.AU_X.data - N.AU_M.data + N.AU_G.data + N.AU_REST_DEM.data);
id = max(abs(id(isfinite(id))));
frep('\n  demand identity residual on the bridge, new units: %.3e : %s\n', id, string(id < 1e-12));
allpass = allpass && (id < 1e-12);

% --- NEGATIVE CONTROL. The predictions above must be capable of failing: score the
% SAME movers table against a deliberately wrong factor (AU_N at /1000 instead of /1e6)
% and require it to come out FALSE. Without this the table proves nothing (§1.-56).
a = O.AU_N.data; b = N.AU_N.data; m = isfinite(a) & isfinite(b) & a ~= 0;
ctrl_dev = max(abs((b(m)./a(m))/(1/1000) - 1));
frep('\nNEGATIVE CONTROL — AU_N scored against the WRONG factor 1/1000: max|rel dev| =\n');
frep('  %.3e, which must EXCEED the %.0e tolerance so the table can visibly fail : %s\n', ...
     ctrl_dev, TOL, string(ctrl_dev > TOL));
allpass = allpass && (ctrl_dev > TOL);

frep('\n');
if allpass
    frep('SCALE MAP CHECK: ALL PASS\n');
else
    frep('SCALE MAP CHECK: FAIL\n');
end
fclose(fid); type(report);
