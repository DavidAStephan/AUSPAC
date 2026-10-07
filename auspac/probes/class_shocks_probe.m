% class_shocks_probe -- ROW 5.1 (research/model_build/dd_twin_port/lean/ROW_5.1.md), tag L43P, PROBE-ONLY: no
% `.mod` edit, no battery owed (the 4c-H1/L36P precedent). Measures the new
% shock_defs('class') mode's cost-push comparator against production's
% CURRENT_IRF_PINS.txt pin block, and separately falsifies (or confirms) the row's
% term-premium REFUSAL (P1: res_AU_TP moves AU_TP_GAP and nothing else -- AU_TP_GAP is
% structurally inert, no equation reads it).
%
% CWD CONTRACT: runs with CWD = auspac/model/ (needs the compiled consumption_joint),
% called BY NAME with parity/ and probes/ on the path -- never via run(). Judge by
% class_shocks_report.txt's final token.
%
% Every certified number is PARSED from auspac/ported/CURRENT_IRF_PINS.txt (read-only;
% archive/ is never written here) -- P7's control fails hard (assert) if a parse misses,
% rather than falling back to a typed literal.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'class_shocks_probe: CWD must be auspac/model');
root = fileparts(pwd);                                    % auspac/
repo = fileparts(root);                                    % repo root
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
pinfile = fullfile(repo, 'auspac', 'ported', 'CURRENT_IRF_PINS.txt');
report  = fullfile(root, 'probes', 'class_shocks_report.txt');

fid  = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC CLASS SHOCKS PROBE -- ROW 5.1 (ledger, register), tag L43P, PROBE-ONLY.\n');
frep('rule: research/lean/ROW_5.1.md. certified side READ from auspac/ported/CURRENT_IRF_PINS.txt\n');
frep('(read-only, mtime %s). run stamp: %s\n\n', ...
     char(datetime(dir(pinfile).datenum,'ConvertFrom','datenum','Format','yyyy-MM-dd HH:mm:ss')), ...
     char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

global M_ options_
allpass = true;

% ---- P5 entry snapshot: mod_sha1 + archive/ cleanliness, re-checked at exit -------------
[~, sha1raw] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
shaEntry = strtrim(sha1raw);

% ================================================================ THE PIN-FILE PARSE
% P7 (CONTROL): the target is PARSED, never typed, and this errors HARD (no literal
% fallback) if the parse misses -- trap 3, eps_pQ_nm has no shock_index.csv row.
pintxt = fileread(pinfile);
lines  = regexp(pintxt, '\r?\n', 'split');
i_r0     = find(contains(lines, '== REGIME=0 (production VAR) =='), 1);
i_supply = find(contains(lines, '== supply-side multipliers'), 1);
assert(~isempty(i_r0) && ~isempty(i_supply) && i_supply > i_r0, ...
       'class_shocks_probe: P7 FAILED -- could not locate the REGIME=0 section bounds');
r0lines = lines(i_r0:i_supply-1);
i_cp = find(contains(r0lines, '1pp cost-push eps_pQ_nm (scale'), 1);
assert(~isempty(i_cp), 'class_shocks_probe: P7 FAILED -- could not locate the REGIME=0 cost-push header');
rest = r0lines(i_cp+1:end);
i_next = find(cellfun(@(l) ~isempty(regexp(l, '^\s*--', 'once')), rest), 1);
if isempty(i_next), i_end = numel(r0lines); else, i_end = i_cp + i_next - 1; end
cpsec = strjoin(r0lines(i_cp:i_end), newline);

% ⛔ CORRECTED 2026-09-07 ON THE VERIFIER READ. The first build normalised AUSPAC's
% NON-MINING VA deflator on production's `piQ` Q1 (+0.6649). That is an OBJECT MISMATCH:
% `piQ = pQ_level - pQ_level(-1)` (au_pac.mod:2341) is the AGGREGATE GDP-deflator inflation,
% a composite carrying `w_pq_nm = 0.6057` on `pQ_level_nm` plus three other weighted terms
% (:2115). AUSPAC's AU_PQ_NM is the counterpart of `pQ_level_nm` (:2211), NOT of pQ_level.
% ⇒ NORMALISE ON THE SHOCK SIZE, NOT ON A RESPONSE. `repin_irf.m:151` states production's
% class in terms: "eps_pQ_nm is PERCENT-class (%/q), so 1pp = 1.0". AUSPAC's residual sits
% in `diff(log(AU_PQ_NM))`, which is FRACTION class, so the SAME shock is 1pp/100 = 0.01.
% The bridge is VISIBLE and asserted below (the repo's two-unit-class doctrine).
[pp_target, ppsrc] = parse_pin_shocksize(pintxt);      % the "1pp" itself, PARSED not typed
UNIT_BRIDGE = 100;                                      % percent -> fraction, VISIBLE (CLAUDE.md)
target_res  = pp_target / UNIT_BRIDGE;                  % 1pp percent-class  ->  0.01 fraction
assert(abs(UNIT_BRIDGE*target_res - pp_target) < 1e-15, ...
       'class_shocks_probe: the percent->fraction bridge does not invert');
[~, ~, target,  hasTgt] = parse_pin_leg(cpsec, 'piQ');  % kept ONLY as a printed diagnostic
[~, ~, piau_q1, hasPia] = parse_pin_leg(cpsec, 'pi_au');
assert(isfinite(pp_target) && pp_target > 0, ...
       'class_shocks_probe: P7 FAILED -- production shock size not parsed from the pin file');
assert(hasTgt && isfinite(target), 'class_shocks_probe: piQ diagnostic not parsed');
assert(hasPia && isfinite(piau_q1), 'class_shocks_probe: P7 FAILED -- pi_au Q1 alternative not parsed');
frep('P7 PASS -- production SHOCK SIZE = %g pp PARSED from %s (no literal fallback);\n', pp_target, ppsrc);
frep('   percent->fraction bridge /%d (VISIBLE) => auspac res_AU_PQ_NM impulse = %.6g\n', UNIT_BRIDGE, target_res);
frep('   ⛔ production piQ Q1 %+.4f %%/q is printed as a DIAGNOSTIC ONLY: piQ is the AGGREGATE\n', target);
frep('   GDP-deflator inflation (au_pac.mod:2341, composite w_pq_nm=0.6057 at :2115), NOT the\n');
frep('   non-mining VA deflator, so it is NOT this auspac object''s counterpart.\n');
frep('          alternative anchor pi_au Q1 = %+.4f %%/q, also parsed.\n\n', piau_q1);

LEGS = {'yhat_au','s_gap','pi_au','pi_c','piQ','i_10y','i_au','ln_C','ln_IB','ln_X','ln_M'};
PRODPIN = struct();
for k = 1:numel(LEGS)
    [pk, pq, q1, hq1] = parse_pin_leg(cpsec, LEGS{k});
    PRODPIN.(LEGS{k}) = struct('peak', pk, 'peak_q', pq, 'q1', q1, 'has_q1', hq1);
end

% ================================================================== THE AUSPAC BASELINE
T = 200;
[init, innov0, exon, last, bdesc] = auspac_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
rs   = (last+1):(last+T);
frep('baseline: T = %d from %s ; res_carry ''%s'' / window %d / decay %.3g ; trend %s\n\n', ...
     T, char(last+1), bdesc.res_carry, bdesc.res_window, bdesc.res_decay, string(bdesc.trend));

% THE FLOOR, DERIVED FROM THE SOLVER (phase_attribution.m:334's idiom), NEVER TYPED: two
% Newton solves each satisfy every equation only to the ABSOLUTE tolerance dynatol.f, so
% max|Delta| below 2*dynatol.f cannot be distinguished from solver noise. K=1 (no
% per-variable unit-class amplification) is the TIGHTEST derived floor, i.e. the most
% conservative choice for a falsifier -- it makes P1 EASIER to break, not harder.
floor_mv = 2 * options_.dynatol.f;
frep('SOLVER FLOOR (derived, dynatol.f = %.1e, K=1, two solves) = %.4e\n\n', options_.dynatol.f, floor_mv);

% ============================================================ P1: res_AU_TP, SCALE 1.0
sh_tp = struct('exo', {{'res_AU_TP'}}, 'kind', 'res');
[s1_tp, ~] = shock_run_arm(sh_tp, 1.0, innov0, exon, init, T, last);
[cnt_tp, nm_tp, vl_tp] = scan_movers(s1_tp, sim0, M_.endo_names, rs, floor_mv);
p1_pass = (cnt_tp == 1) && strcmp(nm_tp{1}, 'AU_TP_GAP');
frep('P1 -- res_AU_TP alone, Q1 innovation scale 1.0: %d endogenous exceed the floor.\n', cnt_tp);
for k = 1:min(5, cnt_tp)
    frep('     #%d %-16s max|Delta| = %.4e\n', k, nm_tp{k}, vl_tp(k));
end
frep('P1 %s -- expected exactly {AU_TP_GAP}; any other mover falsifies the §Object item 1\n', pf(p1_pass));
frep('   refusal (AU_TP_GAP read by no equation).\n\n');
if ~p1_pass, allpass = false; end

% ================================================== P2/P3/P4: THE COST-PUSH TWO-PASS
S  = shock_defs('class');
ix = find(strcmp({S.cert}, 'eps_pQ_nm'), 1);
assert(~isempty(ix), 'class_shocks_probe: eps_pQ_nm missing from shock_defs(''class'')');
sh = S(ix);

[s1a, dbgA] = shock_run_arm(sh, 1.0, innov0, exon, init, T, last);
b1 = shock_base_of(sh.base_kind, s1a, sim0, rs, last);
scale2 = target_res;                                    % the SHOCK SIZE, bridged. No response fit.
[s1, dbgB] = shock_run_arm(sh, scale2, innov0, exon, init, T, last);
q1_final = shock_base_of(sh.base_kind, s1, sim0, rs, last);
% P3 is now a LINEARITY check on the bridge: a 'res' innovation enters diff(log(AU_PQ_NM))
% with unit coefficient, so scaling the impulse by target_res must scale the Q1 response by
% exactly target_res. Any departure means the residual is not linear at Q1 (trap 5).
p3_pred = target_res * b1;
p3_pass = abs(q1_final - p3_pred) < 1e-8;
frep('P3 -- ONE PASS at the bridged SHOCK SIZE (no response-normalisation).\n');
frep('      unit-impulse base = %+.6f (%s) ; impulse applied = %.6g\n', b1, dbgA, scale2);
frep('      predicted Q1 = impulse*base = %+.10f ; achieved Q1 = %+.10f\n', p3_pred, q1_final);
frep('P3 %s -- linearity |achieved - predicted| = %.3e (< 1e-8). Auspac Q1 100*diff(log(AU_PQ_NM))\n', ...
     pf(p3_pass), abs(q1_final - p3_pred));
frep('      = %+.6f %%/q for production''s own %g pp shock.\n\n', q1_final, pp_target);
if ~p3_pass, allpass = false; end

[cnt_cp, nm_cp, vl_cp] = scan_movers(s1, sim0, M_.endo_names, rs, floor_mv);
p2_pass = cnt_cp >= 5;
frep('P2 -- res_AU_PQ_NM (scaled), Q1 innovation: %d endogenous exceed the floor.\n', cnt_cp);
for k = 1:min(5, cnt_cp)
    frep('     #%d %-16s max|Delta| = %.4e\n', k, nm_cp{k}, vl_cp(k));
end
frep('P2 %s -- expected >= 5 distinct movers (21 references, per ROW_5.1.md §Object).\n\n', pf(p2_pass));
if ~p2_pass, allpass = false; end

irf_PQlog = 100*(log(s1.AU_PQ(rs).data) - log(sim0.AU_PQ(rs).data));
infl_piau = [irf_PQlog(1); diff(irf_PQlog)];
w12 = infl_piau(1:min(12, numel(infl_piau)));
[~, iw] = max(abs(w12));
p4_val = w12(iw); p4_q = iw;
p4_pass = p4_val > 0;
frep('P4 -- auspac CPI (AU_PQ headline, object-matched to pi_au) Q1-Q12 peak = %+.6f %%/q @Q%d\n', p4_val, p4_q);
frep('P4 %s -- positive expected; negative would reproduce §1.-268''s price-block phase defect.\n\n', pf(p4_pass));
if ~p4_pass, allpass = false; end

% ============================================================================== P9
frep('P9 -- DISCLOSURE, NOT A PASS. CORRECTED: the first build of this probe normalised on\n');
frep('      production''s piQ Q1 (%+.4f) and was WRONG -- piQ is the AGGREGATE GDP-deflator\n', target);
frep('      inflation (au_pac.mod:2341; pQ_level at :2115 is a composite carrying w_pq_nm =\n');
frep('      0.6057 on pQ_level_nm plus three other weighted terms), while AUSPAC''s AU_PQ_NM\n');
frep('      is the counterpart of pQ_level_nm (:2211). Matching one to the other is an OBJECT\n');
frep('      MISMATCH; it under-scaled every auspac number by %.4f. This run normalises on the\n', target);
frep('      SHOCK SIZE (%g pp, percent-class per repin_irf.m:151, bridged /%d to AUSPAC''s\n', pp_target, UNIT_BRIDGE);
frep('      fraction-class residual), which needs no response identification at all.\n');
frep('      (auspac pi_au Q1 = %+.4f %%/q, printed for scale.)\n', piau_q1);
frep('\n');

% ============================================================ THE COMPARISON TABLE
frep('--------------------------------------------------------------------------------\n');
frep('AUSPAC vs PRODUCTION (REGIME=0), cost-push eps_pQ_nm at PRODUCTION''S OWN shock size (1pp):\n');
frep('--------------------------------------------------------------------------------\n');

irf_Y   = 100*(s1.AU_Y_GAP(rs).data - sim0.AU_Y_GAP(rs).data);                 % yhat_au (x100 bridge, fraction class)
irf_S   = s1.AU_S_GAP(rs).data - sim0.AU_S_GAP(rs).data;                       % s_gap (already percent, monetary_irf.m precedent)
irf_PICc = s1.AU_PI_C(rs).data - sim0.AU_PI_C(rs).data;                        % pi_c (already percent)
irf_PQNMlog = 100*(log(s1.AU_PQ_NM(rs).data) - log(sim0.AU_PQ_NM(rs).data));
infl_piQ = [irf_PQNMlog(1); diff(irf_PQNMlog)];                                % piQ
irf_I10Y = s1.AU_I10Y_GAP(rs).data - sim0.AU_I10Y_GAP(rs).data;                % i_10y (percent)
irf_IAU  = s1.AU_I_GAP(rs).data - sim0.AU_I_GAP(rs).data;                      % i_au (percent)
irf_lnC  = 100*(log(s1.AU_HH_COR(rs).data) - log(sim0.AU_HH_COR(rs).data));    % ln_C
ib1 = s1.AU_IB_M(rs).data + s1.AU_IB_NM(rs).data;
ib0 = sim0.AU_IB_M(rs).data + sim0.AU_IB_NM(rs).data;
irf_lnIB = 100*(log(ib1) - log(ib0));                                          % ln_IB (monetary_irf.m idiom)
irf_lnX  = 100*(log(s1.AU_X(rs).data) - log(sim0.AU_X(rs).data));              % ln_X
irf_lnM  = 100*(log(s1.AU_M(rs).data) - log(sim0.AU_M(rs).data));              % ln_M

AUSPAC = struct('yhat_au', irf_Y, 's_gap', irf_S, 'pi_au', infl_piau, 'pi_c', irf_PICc, ...
              'piQ', infl_piQ, 'i_10y', irf_I10Y, 'i_au', irf_IAU, 'ln_C', irf_lnC, ...
              'ln_IB', irf_lnIB, 'ln_X', irf_lnX, 'ln_M', irf_lnM);
NOTE = struct('yhat_au', 'AU_Y_GAP*100 (fraction bridge)', 's_gap', 'AU_S_GAP (no bridge)', ...
              'pi_au', '100*diff(log(AU_PQ)), monetary_irf.m idiom', 'pi_c', 'AU_PI_C (no bridge)', ...
              'piQ', ['OBJECT MISMATCH -- prod piQ is the AGGREGATE deflator (composite, ' ...
                      'w_pq_nm=0.6057); auspac 100*diff(log(AU_PQ_NM)) is the NON-MINING one ' ...
                      '(= prod pQ_level_nm). NOT COMPARABLE; printed for scale only'], ...
              'i_10y', 'AU_I10Y_GAP (no bridge)', 'i_au', 'AU_I_GAP (no bridge)', ...
              'ln_C', '100*log(AU_HH_COR) diff', 'ln_IB', '100*log(AU_IB_M+AU_IB_NM) diff', ...
              'ln_X', '100*log(AU_X) diff', 'ln_M', '100*log(AU_M) diff');

for k = 1:numel(LEGS)
    nm = LEGS{k}; p = PRODPIN.(nm);
    tv = AUSPAC.(nm);
    [~, tq] = max(abs(tv)); tpk = tv(tq); tq1 = tv(1);
    if p.has_q1
        frep('%-8s prod peak %+9.4f @Q%-3d Q1 %+9.4f | twin peak %+9.6f @Q%-3d Q1 %+9.6f | %s\n', ...
             nm, p.peak, p.peak_q, p.q1, tpk, tq, tq1, NOTE.(nm));
    else
        frep('%-8s prod peak %+9.4f @Q%-3d Q1   n/a (not published) | twin peak %+9.6f @Q%-3d Q1 %+9.6f | %s\n', ...
             nm, p.peak, p.peak_q, tpk, tq, tq1, NOTE.(nm));
    end
end
frep('\n');

% ==================================================================== P6, P5, P8
% P6 -- shock_defs() / shock_defs('equivalence') BYTE-IDENTICAL TO HEAD, element by
% element. Compared against a git-show'd copy of HEAD's shock_defs.m (renamed function,
% loaded from a scratch dir), never against a hand-typed expectation.
tmpdir = tempname; mkdir(tmpdir);
% ⚠ --no-pager IS LOAD-BEARING: without it `git show` detects the batch process's inherited
% pty, invokes $PAGER (less), and hangs forever waiting for terminal input that never comes
% -- measured directly (diag_p6.m, a `git show` child sitting in state S on tty s000).
[st6, headtxt] = system(sprintf('cd %s && git --no-pager show HEAD:auspac/parity/shock_defs.m', repo));
assert(st6 == 0 && ~isempty(headtxt), 'class_shocks_probe: P6 FAILED -- git show HEAD:shock_defs.m');
headtxt2 = strrep(headtxt, 'function S = shock_defs(mode)', 'function S = shock_defs_HEAD_L43P(mode)');
fidh = fopen(fullfile(tmpdir, 'shock_defs_HEAD_L43P.m'), 'w');
fwrite(fidh, headtxt2); fclose(fidh);
addpath(tmpdir);
S_head_default = shock_defs_HEAD_L43P();
S_head_equiv   = shock_defs_HEAD_L43P('equivalence');
rmpath(tmpdir);
rmdir(tmpdir, 's');
S_now_default = shock_defs();
S_now_equiv   = shock_defs('equivalence');
% isequaln, NOT isequal: most arms carry decay=NaN as a placeholder (kind ~= 'decay'), and
% plain isequal treats NaN ~= NaN, so it would report FAIL on every byte-identical struct
% that merely contains one -- measured directly (run 1: isequal said FAIL on the untouched
% default arms with n unchanged, isequaln says PASS).
p6a = isequaln(S_head_default, S_now_default);
p6b = isequaln(S_head_equiv, S_now_equiv);
p6_pass = p6a && p6b;
frep('P6 %s -- shock_defs() identical to HEAD: %d (n=%d) ; shock_defs(''equivalence'') identical: %d (n=%d)\n\n', ...
     pf(p6_pass), p6a, numel(S_now_default), p6b, numel(S_now_equiv));
if ~p6_pass, allpass = false; end

% P5 -- mod_sha1 unchanged, archive/ untouched
[~, sha1rawX] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
shaExit = strtrim(sha1rawX);
[~, dynstat] = system(sprintf('cd %s && git --no-pager status --porcelain -- archive', repo));
p5_pass = strcmp(shaEntry, shaExit) && startsWith(shaExit, '737d70bf9331') && isempty(strtrim(dynstat));
frep('P5 %s -- mod_sha1 entry=%s exit=%s (expect 737d70bf9331...) ; archive/ status clean: %d\n\n', ...
     pf(p5_pass), shaEntry(1:12), shaExit(1:12), isempty(strtrim(dynstat)));
if ~p5_pass, allpass = false; end

% P8 -- equivalence_legs.csv untouched (this probe never runs the equivalence battery)
[~, eqdiff] = system(sprintf('cd %s && git --no-pager status --porcelain -- auspac/parity/equivalence_legs.csv', repo));
p8_pass = isempty(strtrim(eqdiff));
frep('P8 %s -- equivalence_legs.csv byte-identical (git status clean) : %d\n\n', pf(p8_pass), p8_pass);
if ~p8_pass, allpass = false; end

frep('================================================================================\n');
frep('CLASS SHOCKS PROBE (ROW 5.1, L43P): %s -- P1=%s P2=%s P3=%s P4=%s P5=%s P6=%s P7=PASS P8=%s (P9 disclosure)\n', ...
     pf(allpass), pf(p1_pass), pf(p2_pass), pf(p3_pass), pf(p4_pass), pf(p5_pass), pf(p6_pass), pf(p8_pass));
fclose(fid);

if ~allpass
    error('class_shocks_probe: one or more controls FAILED -- see auspac/probes/class_shocks_report.txt');
end

% ======================================================================== LOCAL FNS
function s = pf(b)
if b, s = 'PASS'; else, s = 'FAIL'; end
end

function [pp, src] = parse_pin_shocksize(pintxt)
% The cost-push shock's own SIZE, parsed from the pin block header
%   "  -- 1pp cost-push eps_pQ_nm (scale 1.434 = target/sigma) --"
% NEVER typed: eps_pQ_nm has no shock_index.csv row, so the pin file is its only source.
% The `scale 1.434 = target/sigma` is production's unit-sigma multiplier, NOT the size.
t = regexp(pintxt, '--\s*([0-9.]+)pp cost-push eps_pQ_nm', 'tokens', 'once');
assert(~isempty(t), ['class_shocks_probe: P7 FAILED -- the cost-push shock size did not ' ...
                     'parse from CURRENT_IRF_PINS.txt. NO literal fallback (trap 3).']);
pp  = str2double(t{1});
src = 'CURRENT_IRF_PINS.txt cost-push block header';
end

function [pk, pq, q1, has_q1] = parse_pin_leg(sec, name)
% parse_pin_leg -- generic "NAME peak +/-N.N %[/q] @QN [; Q1 +/-N.N%]" scraper, scoped to
% an ALREADY-ISOLATED shock subsection (never the whole pin file, so "i_au" cannot
% cross-match inside "pi_au" -- the lookaround word-boundary is the second guard).
pat = ['(?<![\w])' name '(?![\w])\s+peak\s*([-+][0-9.]+)\s*%(?:/q)?\s*@Q(\d+)'];
tok = regexp(sec, pat, 'tokens', 'once');
assert(~isempty(tok), sprintf('parse_pin_leg: could not parse leg %s (peak)', name));
pk = str2double(tok{1}); pq = str2double(tok{2});
% [^\n]*?, NOT .*?: MATLAB's `.` matches newlines by default (unlike PCRE's default), so a
% greedy-looking non-greedy .*? here would cross into a LATER line's "Q1 ..." (measured
% directly: ln_X/ln_M, which have no Q1 field of their own, were picking up pi_au's Q1 two
% lines down). Excluding \n explicitly confines the match to the SAME reported line.
patq1 = ['(?<![\w])' name '(?![\w])\s+peak[^\n]*?;\s*Q1\s*([-+][0-9.]+)\s*%?'];
tok2 = regexp(sec, patq1, 'tokens', 'once');
if isempty(tok2)
    q1 = NaN; has_q1 = false;
else
    q1 = str2double(tok2{1}); has_q1 = true;
end
end

function [cnt, names_sorted, vals_sorted] = scan_movers(s1, s0, names, rs, flr)
% scan_movers -- sweeps EVERY M_.endo_names entry (not a hand-picked shortlist), returns
% the ones whose max|Delta| over the horizon exceeds the solver-derived floor, sorted
% descending by magnitude. M_.endo_names carries Dynare's internal AUX_DIFF_*/AUX_LEAD_*
% helper variables for higher-order lag/lead terms; those are never columns of the
% simulated dseries (auspac_baseline.m:102's own `intersect(dbase.name, [M_.endo_names; ...`
% filter is the same idea), so the sweep is restricted to names ACTUALLY present in both
% simulated objects -- never a hand-picked shortlist, but not a Dynare bookkeeping name
% either.
present = names(ismember(names, s1.name) & ismember(names, s0.name));
D  = abs(s1{present{:}}(rs).data - s0{present{:}}(rs).data);
mx = max(D, [], 1);
idx = find(mx > flr);
[vs, ord] = sort(mx(idx), 'descend');
names_sorted = present(idx(ord));
vals_sorted  = vs;
cnt = numel(idx);
end
