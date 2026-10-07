% pf_horizon_probe — PASS 8 (rule DECISION_RULE_P8.md, PRE-REGISTERED). IS THE FIXED POINT'S
% `relres` A TRUNCATION STATISTIC? SPLIT THE RESIDUAL FIELD BY HORIZON.
%
% ⚠ THIS IS A SUCCESSOR, NOT AN EXTENSION. pf_fixedpoint_probe.m is deliberately NOT touched: its
% report is §1.-109's tracked record of PASSES 6+7, and re-running it in place would overwrite the
% evidence for a closed pass. Same class as §1.-107's "pinning is not a one-time act", applied to a
% REPORT rather than to an option.
%
% WHAT PASSES 6+7 LEFT OPEN. Two of my own hypotheses died with their thresholds — the
% NORMALISATION ARTEFACT (scale falls 1.91x while |R| rises 5.5e+04x) and D3, THE NOMINAL UNIT ROOT
% ('hosts_real' reads 2.204e-10, WORSE, 39 equation-periods over the wall against 0). What survives
% is that the degradation is LOCALISED IN THE WAGE-PRICE BLOCK AT THE TERMINAL BOUNDARY: a monotone
% ramp into Q400 of 400 under both carries, against a control scattered at 1e-16.
%
% ⚠⚠ A SUMMARY relres CANNOT ANSWER THE DECISION-RELEVANT QUESTION. If the INTERIOR is clean the
% number is a TRUNCATION statistic — the solve is accurate over everything anyone reports and the
% object becomes the terminal condition's consistency with a PERMANENT forcing. If the interior is
% contaminated, the object is the PROPAGATION CHANNEL instead. Those are different debts.
% ⚠ AND A CLEAN INTERIOR WOULD NOT DISMISS IT: LEG C reads the FIRST 100 QUARTERS and still
% degraded 8x (§1.-108), so how far the terminal error reaches is exactly what this measures.
%
% THE INSTRUMENT. At the fixed point (pf_solve_fp, WITH termPE IN THE LOOP — rule O's device
% omitted it and its verdict was not accepted), re-derive the residual field the way pf_resid_auspac
% does and reduce it to a WORST-PER-QUARTER PROFILE q(t) = max_e |R(e,t)|/S(e,t). Then split:
%   WHOLE Q1..Q400   (must reproduce PASS 6/7's relres — the §1.-107 reproduction clause)
%   INT   Q1..Q380   (interior, Q1..T-20)
%   TERM  Q381..Q400 (terminal band, T-19..T)
%   LEGC  Q1..Q100   (the window LEG C actually reports)
% and the CROSSOVER, defined as a CONTIGUOUS TERMINAL RUN rather than a first exceedance:
%   XC = min{ t : q(s) > CLEAN for every s in t..400 },  undefined if q(400) <= CLEAN
% with NOVER = #{t : q(t) > CLEAN}. NOVER == 400-XC+1 is the CONTIGUITY TEST, and it is what
% separates "one source at the boundary reaching back" from "degraded everywhere, worst at the end".
%
% DIAGNOSE ONLY. pf_resid_auspac is not touched, no default is flipped, no battery is re-run, WALL T7
% is not re-scoped. CWD = auspac/model/, called BY NAME (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_horizon_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_horizon_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF HORIZON PROBE (§1.-109 clause 5 -> PASS 8; rule DECISION_RULE_P8.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 200; Tn = 2*T; RELWALL = 1e-10; FP_TOL = 1e-4; FP_MAX = 40;
BAND = 20;                       % terminal band width, T-19..T
IW = 1:(Tn-BAND); TW = (Tn-BAND+1):Tn; LW = 1:100;

% PASS 6/7's published numbers, for the reproduction clause. Pinned here as LITERALS because the
% point is to detect a discrepancy with the tracked record, not to inherit one.
REF = [6.621e-16, 6.945e-11, 2.204e-10];

binfo = build_joint_mce();
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
enames = M_.endo_names; xnames = M_.exo_names; mlB = M_.maximum_lag;
pintxt = fileread(fullfile(fileparts(root), 'auspac', 'ported', 'CURRENT_IRF_PINS.txt'));
tk     = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
shock  = str2double(tk{1});

CFG = {'none',       struct('res_carry','none', 'trend', true); ...
       'hosts/12',   struct('trend', true, 'res_carry','hosts',      'res_window',12); ...
       'hosts_real', struct('trend', true, 'res_carry','hosts_real', 'res_window',12)};
NC = size(CFG,1);
A = cell(NC,1);
for k = 1:NC
    [ik, ivk, exk, lk] = auspac_baseline(Tn, CFG{k,2});
    Bk = zeros(numel(enames), mlB);
    for i = 1:numel(enames), Bk(i,:) = ik{enames{i}}(lk-mlB+1:lk).data; end
    Xk = zeros(Tn, numel(xnames));
    for j = 1:numel(xnames), Xk(:,j) = ivk{xnames{j}}.data; end
    A{k} = struct('init',ik,'last',lk,'B',Bk,'X',Xk,'ishk',find(strcmp(exk,'res_AU_I_GAP')));
end
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');

R = repmat(struct('base','','relres',NaN,'whole',NaN,'int',NaN,'term',NaN,'legc',NaN, ...
                  'ieq','','iper',0,'teq','','tper',0,'q',[],'qeq',[],'eqname',{{}}, ...
                  'xc1',NaN,'nover1',0,'run1',0,'xc10',NaN,'nover10',0,'run10',0, ...
                  'r40',NaN,'r4',NaN,'err',''), NC, 1);
for k = 1:NC
    R(k).base = CFG{k,1};
    try
        a = pf_map_auspac(enames, xnames, A{k}.init, A{k}.last, A{k}.B, A{k}.X, A{k}.ishk, shock);
        [ooP, dP] = pf_solve_ramp(Tn, a, struct('tolmode','relative','auxinit',true));
        assert(dP.relres < RELWALL, 'seed solve missed the wall: %.3e', dP.relres);
        pstarOpt = struct('tolmode','relative','auxinit',true,'guess',ooP.endo_simul);
        [ooFP, d] = pf_solve_fp(Tn, a, pstarOpt, binfo, FP_TOL, FP_MAX);
        R(k).relres = d.relres;
        [Rf, Sf] = local_field(ooFP, Tn, a);
        RR = abs(Rf) ./ Sf;
        [qv, qi] = max(RR, [], 1);
        R(k).q = qv; R(k).qeq = qi; R(k).eqname = a.eqname;
        R(k).whole = max(qv);
        [R(k).int,  ii] = max(qv(IW)); R(k).iper = IW(ii); R(k).ieq = a.eqname{qi(R(k).iper)};
        [R(k).term, it] = max(qv(TW)); R(k).tper = TW(it); R(k).teq = a.eqname{qi(R(k).tper)};
        R(k).legc = max(qv(LW));
    catch ME
        R(k).err = ME.message;
    end
end

% ---- CLEAN thresholds are DERIVED FROM THE CONTROL, not chosen ------------------------------
CLEAN1 = R(1).whole; CLEAN10 = 10*CLEAN1;
for k = 1:NC
    if isempty(R(k).err)
        [R(k).xc1,  R(k).nover1,  R(k).run1]  = xover(R(k).q, CLEAN1);
        [R(k).xc10, R(k).nover10, R(k).run10] = xover(R(k).q, CLEAN10);
        R(k).r40 = decay(R(k).q, max(1,Tn-39):Tn);
        R(k).r4  = decay(R(k).q, (Tn-3):Tn);
    end
end

frep('§1 THE SPLIT — worst RELATIVE residual by window, at the fixed point (pf_solve_fp, 2T = %d)\n\n', Tn);
frep('  %-11s %12s %12s %12s %12s %12s\n', 'baseline','fp relres','WHOLE','INT Q1-380','TERM Q381-400','LEGC Q1-100');
for k = 1:NC
    if isempty(R(k).err)
        frep('  %-11s %12.3e %12.3e %12.3e %12.3e %12.3e\n', R(k).base, R(k).relres, R(k).whole, ...
             R(k).int, R(k).term, R(k).legc);
    else
        frep('  %-11s   ERRORED — %s\n', R(k).base, R(k).err);
    end
end
frep('\n  Where each window''s worst sits:\n');
frep('  %-11s %-24s %6s   %-24s %6s\n', 'baseline','INTERIOR worst equation','@Q','TERMINAL worst equation','@Q');
for k = 1:NC
    if isempty(R(k).err)
        frep('  %-11s %-24s %6d   %-24s %6d\n', R(k).base, R(k).ieq, R(k).iper, R(k).teq, R(k).tper);
    end
end

frep('\n§2 THE CROSSOVER — how far back the terminal error reaches\n');
frep('  CLEAN is DERIVED FROM THE CONTROL, not chosen: CLEAN1 = the control''s whole-field worst\n');
frep('  = %.3e; CLEAN10 = 10x that = %.3e.\n', CLEAN1, CLEAN10);
frep('  XC = min{t : q(s) > CLEAN for EVERY s in t..%d} — a CONTIGUOUS TERMINAL RUN, not a first\n', Tn);
frep('  exceedance. NOVER = #{t : q(t) > CLEAN}. NOVER == RUN is the CONTIGUITY TEST.\n\n');
frep('  %-11s %8s %8s %8s %9s   %8s %8s %8s %9s\n', 'baseline', ...
     'XC1','RUN1','NOVER1','contig?','XC10','RUN10','NOVER10','contig?');
for k = 1:NC
    if isempty(R(k).err)
        frep('  %-11s %8s %8d %8d %9s   %8s %8d %8d %9s\n', R(k).base, ...
             qstr(R(k).xc1), R(k).run1, R(k).nover1, string(R(k).nover1 == R(k).run1), ...
             qstr(R(k).xc10), R(k).run10, R(k).nover10, string(R(k).nover10 == R(k).run10));
    end
end
frep('\n  Fitted BACKWARD decay rate of the profile (q(t) ~ q(%d)*r^(%d-t)):\n', Tn, Tn);
frep('  %-11s %14s %14s\n', 'baseline','r over last 40','r over last 4');
for k = 1:NC
    if isempty(R(k).err)
        frep('  %-11s %14.4f %14.4f\n', R(k).base, R(k).r40, R(k).r4);
    end
end

frep('\n§3 THE PROFILE — worst-per-quarter ratio, so WHERE it turns up is visible\n');
for k = 1:NC
    if ~isempty(R(k).err), continue; end
    frep('\n§3.%d %s — coarse grid (every 20 quarters)\n', k, R(k).base);
    for t = 20:20:Tn
        frep('    Q%-4d %10.3e  %s\n', t, R(k).q(t), R(k).eqname{R(k).qeq(t)});
    end
    frep('  last 25 quarters, every quarter\n');
    for t = (Tn-24):Tn
        frep('    Q%-4d %10.3e  %s\n', t, R(k).q(t), R(k).eqname{R(k).qeq(t)});
    end
end

frep('\n§4 THE PRE-REGISTERED PREDICTIONS (DECISION_RULE_P8.md, stated before this ran)\n');
rep = true; frep('  P-T0  REPRODUCTION — WHOLE within a factor of 2 of PASS 6/7''s published relres:\n');
for k = 1:NC
    ok = isempty(R(k).err) && isfinite(R(k).whole) && abs(log10(R(k).whole/REF(k))) < log10(2);
    rep = rep && ok;
    frep('        %-11s %12.3e vs %12.3e : %s\n', R(k).base, R(k).whole, REF(k), string(ok));
end
frep('        ⚠ the §1.-107 clause — a diagnostic must REPRODUCE the failure before it may\n');
frep('        explain it. Without P-T0 nothing below is read.\n');
V = R(2); C = R(1);
pT1 = isempty(V.err) && V.r40 >= 0.950 && V.r40 <= 0.968;
frep('  P-T1  the backward decay rate over the terminal run is in [0.950, 0.968] (PASS 6''s own\n');
frep('        four rows gave 0.9587/0.9587/0.9588): %.4f : %s\n', V.r40, string(pT1));
pT2 = isempty(V.err) && ~isnan(V.xc1) && V.xc1 >= 100 && V.xc1 <= 155;
pT2b = isempty(V.err) && ~isnan(V.xc10) && V.xc10 >= 155 && V.xc10 <= 210;
pT2c = isempty(V.err) && ~isnan(V.xc1) && V.xc1 < (Tn-BAND+1);
frep('  P-T2  the crossover is DEEP, not shallow (r = 0.9587 needs 274 quarters to fall from\n');
frep('        6.945e-11 to the control''s 6.621e-16):\n');
frep('        XC1  in Q100..Q155 (point prediction Q126): %s : %s\n', qstr(V.xc1),  string(pT2));
frep('        XC10 in Q155..Q210 (point prediction Q180): %s : %s\n', qstr(V.xc10), string(pT2b));
frep('        XC1 < Q%d — NOT confined to the terminal band: %s\n', Tn-BAND+1, string(pT2c));
pT3 = isempty(V.err) && V.int >= 1e-11 && V.int <= 6e-11;
frep('  P-T3  and therefore the INTERIOR is NOT clean — INT in [1e-11, 6e-11] (point prediction\n');
frep('        6.945e-11 * 0.9587^20 = 2.99e-11): %.3e : %s\n', V.int, string(pT3));
frep('        ⚠ THIS CONTRADICTS THE DRIVER''S OWN LEADING READING. It is written down anyway\n');
frep('        because it is what PASS 6''s four measured points extrapolate to.\n');
pT4 = isempty(V.err) && V.legc < 1e-14;
frep('  P-T4  but LEG C''s OWN WINDOW is clean — LEGC < 1e-14 (the ramp is at 2.2e-16 by Q100):\n');
frep('        %.3e : %s\n', V.legc, string(pT4));
frep('        If it holds, §1.-108''s LEG C degradation (1.510e-03 -> 1.240e-02) is NOT residual-\n');
frep('        field contamination inside LEG C''s window — it propagates through the terminal\n');
frep('        condition''s VALUE (PESTAR), a distinct object and a distinct debt.\n');
pT5 = isempty(C.err) && isnan(C.xc10) && C.run10 == 0;
frep('  P-T5  NEGATIVE CONTROL — under ''none'' there is NO terminal run: XC10 undefined and\n');
frep('        RUN10 = 0: XC10 %s, RUN10 %d : %s\n', qstr(C.xc10), C.run10, string(pT5));

frep('\n§5 THE PRE-REGISTERED RULE (DECISION_RULE_P8.md), applied — clauses on INT under ''hosts''\n');
contig1 = isempty(V.err) && ~isnan(V.xc1) && (V.nover1 == V.run1);
if ~rep
    verdict = 'VOID — the fixed-point relres did not reproduce PASS 6/7';
    frep('  clause 5. Nothing is concluded, and the discrepancy with §1.-109 is itself the finding.\n');
elseif V.int < 1e-14
    verdict = 'TRUNCATION — the interior is clean; relres is a truncation statistic';
    frep('  clause 1: INT %.3e < 1e-14. The solve is accurate over everything anyone reports and\n', V.int);
    frep('  the fixed point''s relres is a TRUNCATION statistic. P-T3 is REFUTED. The object becomes\n');
    frep('  the terminal condition''s consistency with a PERMANENT forcing, and the named remedy — a\n');
    frep('  longer horizon with the same report window — is the live one. ⚠ IT IS NOT BUILT HERE.\n');
elseif V.int < 1e-12
    verdict = 'ATTENUATING — the terminal error reaches the interior but dies before it matters';
    frep('  clause 2: 1e-14 <= INT %.3e < 1e-12. The crossover is the finding; the horizon remedy\n', V.int);
    frep('  is live and the fitted rate says how much longer the horizon must be. No ship verdict.\n');
elseif contig1
    verdict = 'BACKWARD PROPAGATION FROM THE BOUNDARY — one source at T, reaching XC1';
    frep('  clause 3: INT %.3e >= 1e-12 and the degraded set is CONTIGUOUS from T (NOVER1 %d ==\n', V.int, V.nover1);
    frep('  RUN1 %d). §1.-109''s localisation STANDS; "truncation statistic" does NOT. The horizon\n', V.run1);
    frep('  remedy stays live but it must clear XC1, not the report window.\n');
else
    verdict = 'GLOBAL — the ramp is real but it is not the whole field';
    frep('  clause 4: INT %.3e >= 1e-12 and the degraded set is NOT contiguous from T (NOVER1 %d\n', V.int, V.nover1);
    frep('  vs RUN1 %d). §1.-109''s "localised at the terminal boundary" reading is INCOMPLETE and\n', V.run1);
    frep('  the object is not the terminal condition. The horizon remedy is DEAD.\n');
end

frep('\n§6 ARITHMETIC ON THE MEASURED RATE — NOT a tested remedy\n');
if isempty(V.err) && isfinite(V.r40) && V.r40 > 0 && V.r40 < 1
    kq = log(CLEAN1/V.q(Tn)) / log(V.r40);
    frep('  At the fitted r = %.4f the ramp needs %.0f quarters to fall from q(Q%d) = %.3e to\n', V.r40, kq, Tn, V.q(Tn));
    frep('  CLEAN1 = %.3e. For a report window of W quarters to sit below CLEAN1 the horizon would\n', CLEAN1);
    frep('  have to exceed W + %.0f: W = 100 (LEG C) -> 2T >= %.0f; W = 200 -> 2T >= %.0f.\n', kq, 100+kq, 200+kq);
    frep('  ⚠ THIS IS ARITHMETIC ON A MEASURED DECAY RATE, NOT A TESTED REMEDY. It assumes the rate\n');
    frep('  is horizon-invariant, which nothing here measures — a longer horizon changes the very\n');
    frep('  fixed point whose tail this is. It is reported so the next pass has a number to falsify.\n');
else
    frep('  Not computable — the convention leg errored or the fitted rate is degenerate.\n');
end

frep('\n§7 STATED LIMITS\n');
frep('  - ONE fixed point per convention, at 2T = %d ONLY. Nothing here runs a second horizon, so\n', Tn);
frep('    "a longer horizon fixes it" is NOT tested — it is the next pass''s object.\n');
frep('  - The residual field is RE-DERIVED here by the same rule pf_resid_auspac uses. The guard that\n');
frep('    the re-derivation is faithful is the WHOLE-vs-relres column in §1: they must agree.\n');
frep('  - The profile reduces the field over EQUATIONS by a max. A quarter that is clean in the\n');
frep('    profile is clean in every equation; a quarter that is dirty names only its WORST one.\n');
frep('  - CLEAN is the control''s own worst, so the crossover is measured against THIS harness''s\n');
frep('    double-precision floor and is not portable to another model or another horizon.\n');
frep('  - LEG B and LEG C are downstream and are NOT re-run. P-T4 measures the residual field in\n');
frep('    LEG C''s WINDOW; it does not re-measure LEG C.\n');
frep('  - Nothing here re-scopes WALL T7 or ships a convention. The coupled ruling reserved by\n');
frep('    DECISION_RULE_H.md clause 1 stays with the principal.\n');

frep('\n§8 CROSS-CHECK — the re-derived field against pf_solve_fp''s own correctness test\n');
for k = 1:NC
    if isempty(R(k).err)
        rd = abs(R(k).whole - R(k).relres) / max(R(k).relres, realmin);
        frep('  %-11s WHOLE %.6e vs relres %.6e, relative difference %.2e : %s\n', ...
             R(k).base, R(k).whole, R(k).relres, rd, string(rd < 1e-9));
    end
end

frep('\nPF HORIZON PROBE (PASS 8): %s\n', verdict);
fclose(fid); type(report);

% ------------------------------------------------------------------------------------------
function [xc, nover, runlen] = xover(q, clean)
% the CONTIGUOUS TERMINAL RUN above `clean`, and the total count above it. Their equality is the
% contiguity test — a first-exceedance definition cannot distinguish a ramp from a scatter.
Tn = numel(q);
over = q > clean;
nover = sum(over);
if ~over(Tn), xc = NaN; runlen = 0; return; end
t = Tn;
while t > 1 && over(t-1), t = t - 1; end
xc = t; runlen = Tn - t + 1;
end

function r = decay(q, win)
% backward decay rate: q(t) ~ q(end)*r^(end-t), so slope of log q on t is -log r.
v = q(win); v = max(v, realmin);
if numel(win) < 2 || any(~isfinite(log(v))), r = NaN; return; end
p = polyfit(win(:), log(v(:)), 1);
r = exp(-p(1));
end

function s = qstr(x)
if isnan(x), s = 'undef'; else, s = sprintf('Q%d', x); end
end

function [Rf, Sf] = local_field(oo, Tn, a)
% the residual field and the scale field, computed exactly as pf_resid_auspac does
global M_ options_
ny = M_.endo_nbr;
y0 = oo.endo_simul(:, a.mlP);
if M_.maximum_lead > 0, yT = oo.endo_simul(:, a.mlP+Tn+1); else, yT = NaN(ny,1); end
yy = oo.endo_simul(:, a.mlP+(1:Tn));
res = perfect_foresight_problem(yy(:), y0, yT, oo.exo_simul, M_.params, oo.steady_state, Tn, M_, options_);
Rf = reshape(res, ny, Tn); Rf(~isfinite(Rf)) = Inf;
Sf = ones(ny, Tn); Y = abs(oo.endo_simul);
for ee = 1:ny
    vs = a.eqvars{ee};
    if isempty(vs), continue; end
    m = max(Y(vs, :), [], 1);
    Sf(ee, :) = max([m(1:end-2); m(2:end-1); m(3:end)], [], 1);
end
Sf(Sf == 0 | ~isfinite(Sf)) = 1;
end
