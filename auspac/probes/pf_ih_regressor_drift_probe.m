error('pf_ih_regressor_drift_probe: RETIRED by R367 (register §1.-1059) -- AU_UC_H_GAP and the loadings it decomposes were deleted; the live IH target is AU_IH_O + au_ih_hat_w*AU_IH_HAT');
% pf_ih_regressor_drift_probe — LADDER ROW 4b-M8 (S3): does the AU_IH_TARGET regressor
% -au_ih_pnew*(AU_P_IH_L(-1)-AU_P_C_L(-1))/100 need its own PF anchor?
% STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_4BM8_M9.md §1.1 (2026-09-04).
% <model-sha1: 81152876c356c591092d579de017fe671ace2b20 | AUSPAC after L29A: endo 372 (aux 66) |
%  exo 122 | param 738 | mod_sha1 6d584195df63>
%
% WHY. pf_termpe: AU_IH (AU_IH_TARGET) gObs +5.0738e-03 own +5.5602e-03 [AU_IH_O] -> OWN
% (gap-drift 0.173 of the wall) — §0.2 of the spec. AU_IH_TARGET's compiled line
% (consumption_joint_mce.mod:2099) is
%   AU_IH_TARGET = AU_IH_O + au_ih_uc*AU_UC_H_GAP(-1) + AU_HD_GAP(-1)*a_ih_hd_w
%                  + au_ih_ph*AU_PH_GAP(-1) - au_ih_pnew*(AU_P_IH_L(-1)-AU_P_C_L(-1))/100
% and differencing the two compiled price laws (consumption_joint_mce.mod: AU_P_IH_L /
% AU_P_C_L) cancels au_piss_au and AU_PIBAR EXACTLY, leaving
%   d(AU_P_IH_L - AU_P_C_L) = AU_PI_IH - AU_PI_C   (PERCENT/q)
% so the pnew leg's contribution to the target's drift is -au_ih_pnew*(AU_PI_IH-AU_PI_C)/100
% per quarter — NOT zero unless pi_ih = pi_c. This probe MEASURES the five-leg decomposition
% of the target's gap-drift and answers whether the pnew leg is (a) essentially all of it, and
% (b) whether the sustained AU_PI_IH-AU_PI_C differential is R9's class object (§8 R9, the
% nominal side under PF) or something else that would need its own anchor.
%
% NO MODEL FILE IS EDITED. Row 2.3b is LANDED; a_ih_pnew stays at its raw compiled value.
% This probe measures and writes one sentence (§4 of the spec).
%
% PREDICTIONS (stated before the run, §2 of the spec; drifts in log points/q unless noted):
%   M8-P1  reproduces gObs +5.0738e-3, gOwn +5.5602e-3, dist 0.173      (1e-5/1e-5/0.005)
%   M8-P2  pnew leg carries 85-105 % of gapdrift (central 98 %)
%   M8-P3  the three gap legs (uc/hd/ph) together <= 6 % of |gapdrift| (<= 3e-5/q)
%   M8-P4  AU_PI_IH - AU_PI_C sustained, +0.20 to +0.36 %/q (central +0.280)
%   M8-P5  identity d(P_IH_L-P_C_L) = PI_IH-PI_C holds to < 1e-12 (== M8-C4)
%   M8-P6  AU_PI_IH sits within 0.10 %/q of AU_P_IH_STAR_L's own drift, >= 0.5 %/q above au_pi_ss
%   M8-P7  the pnew leg's drift is sustained: spread/|mean| < 0.30 across windows 1-3
%   M8-P8  the wall is 5.5-6.0x today's gap-drift away; reached at a differential ~= 1.62 %/q
%
% CONTROLS M8-C1..C7, each computed at the line noted in-line below and each printed with the
% counter-example that would make it FAIL (§3 of the spec).
%
% ⚠ R1 (a MATLAB-level design resolution, not in the spec verbatim): the "R9-class" test in the
% decide rule (§4: "its sustained rate differential is R9's class, the nominal side under PF")
% is operationalised by reusing the ALREADY-PINNED sustained-drift wall pf_own_rate.m carries
% (SPRW_PIN = 0.30, register §1.-292) on the AU_PI_IH-AU_PI_C differential's own four-window
% profile: a POSITIVE, SUSTAINED (spread/|mean| < 0.30) differential is read as the same
% joint-model nominal-side phenomenon row 4b-M5 attributed to R9 (§0.2's "NOT zero unless
% pi_ih = pi_c" is a joint-model property, not a typed rate); a differential that decays or
% flips sign inside the window is NOT that class. No new number is introduced — 0.30 is
% pf_own_rate's own pinned wall, reused on a different pair of series.
% ⚠ R2: M8-C2's "WHOLE 400-quarter path" sum control runs over columns 3:Tn (398 of 400): the
% pnew/uc/hd/ph legs are each a term-DIFFERENCE of a once-lagged regressor, so evaluating the
% control at column t needs columns t-1 and t-2, which only exist from t=3. Disclosed, not
% silently truncated.
%
% CWD CONTRACT: CWD = auspac/model/, run by name. MATLAB segfaults at teardown after PF runs
% (§1.-66) — judge by the report token, never the exit code.
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_ih_regressor_drift_probe.m')"

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_ih_regressor_drift_probe: CWD must be auspac/model');
global M_ options_ oo_ %#ok<NUSED>
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_ih_regressor_drift_probe_report.txt');
fid    = fopen(report, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF IH REGRESSOR DRIFT PROBE — ladder row 4b-M8 (S3)\n');
frep('STAGE SPEC research/ecb_ladder_2026-09-02/STAGE_SPEC_4BM8_M9.md §1.1\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

% M8-C7 (start): consumption_joint.mod must be untouched by this probe -- hash taken BEFORE
% any archive/build call.
[gs0, sha1_before] = system(sprintf('git hash-object %s', fullfile(pwd, 'consumption_joint.mod')));
sha1_before = strtrim(sha1_before);
assert(gs0 == 0 && ~isempty(sha1_before), 'pf_ih_regressor_drift_probe: could not hash consumption_joint.mod');

T  = 200; Tn = 2*T;
wcls  = round(0.25*Tn):round(0.50*Tn);                 % pf_own_rate's own window (unchanged)
wfr   = {[0.13 0.25],[0.38 0.50],[0.63 0.75],[0.87 0.99]};
wins  = cellfun(@(f) round(f(1)*Tn):round(f(2)*Tn), wfr, 'UniformOutput', false);

% ================================================================ setup (:56 idiom, no bwfn)
S = pf_exhibit_setup(T, []);
Y   = S.oo2T0.endo_simul(:, S.mlP+(1:Tn));     % the converged 2T no-shock PF path, Q1..Q400
nmM = M_.endo_names;
pss = M_.params(find(strcmp(M_.param_names, 'au_pi_ss'), 1));
pv  = @(nm) M_.params(find(strcmp(M_.param_names, nm), 1));
getP = @(nm) Y(find(strcmp(nmM, nm), 1), :);
hasP = @(nm) any(strcmp(nmM, nm));
GAPW = 0.45*pss/100;

% ================================================================ B1 the classified row, verbatim
frep('B1 THE CLASSIFIED ROW, AS SHIPPED (S.d2T0.termpe_tbl):\n');
tb = S.d2T0.termpe_tbl;
for k = 1:numel(tb)
    frep('    %-10s (%-16s) gObs %+.4e -> %-7s dist %.3f p %+.5f  g %.4e PE* %+.4e\n', ...
         tb(k).host, S.binfo.target{k}, tb(k).gObs, tb(k).cls, tb(k).dist, tb(k).p, tb(k).g, tb(k).pestar);
end
kIH = find(strcmp(S.binfo.hosts, 'AU_IH'), 1);
assert(~isempty(kIH), 'pf_ih_regressor_drift_probe: AU_IH is not a PAC host');
frep('  kIH = %d ; host %s ; target %s ; trend half %s\n\n', kIH, S.binfo.hosts{kIH}, S.binfo.target{kIH}, S.binfo.trend{kIH});

% M8-C1: the baseline is the shipped one
bd = S.bdesc;
okC1 = isstruct(bd) && strcmp(bd.res_carry,'hosts') && bd.res_window==12 && bd.trend==true;
frep('M8-C1 baseline resolved: res_carry=%s res_window=%d trend=%s (must be hosts/12/true; passing struct(''res_carry'',''none'') to pf_exhibit_setup would FAIL this) : %s\n\n', ...
     bd.res_carry, bd.res_window, string(bd.trend), string(okC1));

% M8-C5: every parameter READ, never typed
au_ih_pnew   = pv('au_ih_pnew');   au_ih_uc    = pv('au_ih_uc');
a_ih_hd_w    = pv('a_ih_hd_w');    au_ih_ph    = pv('au_ih_ph');
au_dwl_scale = pv('au_dwl_scale');
okC5 = au_ih_pnew > 0;
frep('M8-C5 parameters (READ via pv, never typed): au_ih_pnew=%.7f au_ih_uc=%.7f a_ih_hd_w=%.7f au_ih_ph=%.7f au_dwl_scale=%.7f au_pi_ss=%.4f ; au_ih_pnew>0 : %s\n\n', ...
     au_ih_pnew, au_ih_uc, a_ih_hd_w, au_ih_ph, au_dwl_scale, pss, string(okC5));

% ================================================================ B2 the five-leg decomposition
frep('B2 THE FIVE-LEG DECOMPOSITION of AU_IH_TARGET (consumption_joint_mce.mod:2099, transcribed):\n');
frep('  AU_IH_TARGET = AU_IH_O + au_ih_uc*AU_UC_H_GAP(-1) + a_ih_hd_w*AU_HD_GAP(-1) + au_ih_ph*AU_PH_GAP(-1) - au_ih_pnew*(AU_P_IH_L(-1)-AU_P_C_L(-1))/100\n');
needvar = {'AU_IH_TARGET', S.binfo.trend{kIH}, 'AU_UC_H_GAP', 'AU_HD_GAP', 'AU_PH_GAP', 'AU_P_IH_L', 'AU_P_C_L', ...
           'AU_PI_IH', 'AU_PI_C', 'AU_PIBAR', 'AU_PI_M', 'AU_PQ_NM', 'AU_P_IH_STAR_L'};
for j = 1:numel(needvar)
    assert(hasP(needvar{j}), 'pf_ih_regressor_drift_probe: %s is not in the MCE model', needvar{j});
end
IHT   = getP('AU_IH_TARGET');
IHO_s = getP(S.binfo.trend{kIH});      % AU_IH_O, the trend half
UC    = getP('AU_UC_H_GAP');
HD    = getP('AU_HD_GAP');
PH    = getP('AU_PH_GAP');
PIHL  = getP('AU_P_IH_L');
PCL   = getP('AU_P_C_L');

% per-quarter leg-DIFFERENCE functions, evaluated at a column-index vector tt (the :197 idiom
% shifts the window by +1 so tt-1/tt-2 stay >= 1)
fnO    = @(tt) IHO_s(tt) - IHO_s(tt-1);
fnUC   = @(tt) au_ih_uc  * (UC(tt-1) - UC(tt-2));
fnHD   = @(tt) a_ih_hd_w * (HD(tt-1) - HD(tt-2));
fnPH   = @(tt) au_ih_ph  * (PH(tt-1) - PH(tt-2));
fnPNEW = @(tt) -au_ih_pnew * ((PIHL(tt-1)-PCL(tt-1)) - (PIHL(tt-2)-PCL(tt-2))) / 100;
legmean = @(fn, w) mean(fn((w(1)+1):(w(end)+1)));

dLj.O    = legmean(fnO,    wcls);
dLj.uc   = legmean(fnUC,   wcls);
dLj.hd   = legmean(fnHD,   wcls);
dLj.ph   = legmean(fnPH,   wcls);
dLj.pnew = legmean(fnPNEW, wcls);

four.O    = cellfun(@(w) legmean(fnO,    w), wins);
four.uc   = cellfun(@(w) legmean(fnUC,   w), wins);
four.hd   = cellfun(@(w) legmean(fnHD,   w), wins);
four.ph   = cellfun(@(w) legmean(fnPH,   w), wins);
four.pnew = cellfun(@(w) legmean(fnPNEW, w), wins);

% LEVEL of each leg at the four window midpoints
levO    = @(t) IHO_s(t);
levUC   = @(t) au_ih_uc  * UC(t-1);
levHD   = @(t) a_ih_hd_w * HD(t-1);
levPH   = @(t) au_ih_ph  * PH(t-1);
levPNEW = @(t) -au_ih_pnew * (PIHL(t-1)-PCL(t-1)) / 100;
mid = cellfun(@(w) round(mean([w(1) w(end)])), wins);

% M8-C2: the sum control -- the FULL path (R2: columns 3:Tn, disclosed above)
idxAll = 3:Tn;
totAll = fnO(idxAll) + fnUC(idxAll) + fnHD(idxAll) + fnPH(idxAll) + fnPNEW(idxAll);
IHTdA  = IHT(idxAll) - IHT(idxAll-1);
c2err  = max(abs(totAll - IHTdA));
okC2   = c2err < 1e-10;
frep('  M8-C2 sum control over columns %d:%d (398 of %d quarters, R2): max|Sum(legs) - diff(AU_IH_TARGET)| = %.3e < 1e-10 : %s\n', ...
     idxAll(1), idxAll(end), Tn, c2err, string(okC2));

frep('  %-6s %+12s %9s   %s\n', 'leg', 'dLj (lp/q)', 'share %', 'four-window profile (13-25/38-50/63-75/87-99%)');
legnames = {'O','uc','hd','ph','pnew'};
oIH = pf_own_rate(diff(IHT), diff(IHO_s), Tn, pss);       % recomputed independently (M8-C3)
gapdrift = oIH.gapdrift;
for j = 1:numel(legnames)
    nm = legnames{j};
    if strcmp(nm, 'O'), sharestr = '(the trend half; excluded from gapdrift by construction)';
    else, sharestr = sprintf('%8.2f', 100*dLj.(nm)/gapdrift); end
    frep('  %-6s %+12.4e %9s   [%s]\n', nm, dLj.(nm), sharestr, sprintf('%+.3e ', four.(nm)));
end
frep('  LEVELS at the four window midpoints Q%d Q%d Q%d Q%d:\n', mid);
frep('    %-6s %10.5f %10.5f %10.5f %10.5f\n', 'O',    levO(mid));
frep('    %-6s %10.5f %10.5f %10.5f %10.5f\n', 'uc',   levUC(mid));
frep('    %-6s %10.5f %10.5f %10.5f %10.5f\n', 'hd',   levHD(mid));
frep('    %-6s %10.5f %10.5f %10.5f %10.5f\n', 'ph',   levPH(mid));
frep('    %-6s %10.5f %10.5f %10.5f %10.5f\n\n', 'pnew', levPNEW(mid));

sharePnew = 100*dLj.pnew/gapdrift;
sum3      = dLj.uc + dLj.hd + dLj.ph;
shareSum3 = 100*sum3/gapdrift;

% M8-C3: the legs' window drifts sum to gapdrift; gObs/gOwn/dist reproduce the shipped row
c3a = abs((dLj.uc+dLj.hd+dLj.ph+dLj.pnew) - gapdrift) < 1e-12;
c3b = abs(oIH.gObs - tb(kIH).gObs) < 1e-12 && abs(oIH.gOwn - tb(kIH).gOwn) < 1e-12 && ...
      abs(oIH.gapdrift - tb(kIH).gapdrift) < 1e-12 && abs(oIH.dist - tb(kIH).dist) < 1e-12;
okC3 = c3a && c3b;
frep('M8-C3 the four non-O legs sum to gapdrift: |Sum - gapdrift| = %.3e < 1e-12 : %s ; pf_own_rate reproduces the shipped row to 1e-12 : %s\n\n', ...
     abs((dLj.uc+dLj.hd+dLj.ph+dLj.pnew) - gapdrift), string(c3a), string(c3b));

% ================================================================ B3 the sustained rates
frep('B3 THE SUSTAINED RATES over Q%d-Q%d (all %%/q):\n', wcls(1), wcls(end));
piIH = getP('AU_PI_IH'); piC = getP('AU_PI_C'); pibar = getP('AU_PIBAR'); piM = getP('AU_PI_M');
piIHwin = mean(piIH(wcls)); piCwin = mean(piC(wcls)); diffMean = piIHwin - piCwin;
diffFour = cellfun(@(w) mean(piIH(w) - piC(w)), wins);
diffSpread3 = (max(diffFour(1:3)) - min(diffFour(1:3))) / max(abs(mean(diffFour(1:3))), eps);
piqnm = getP('AU_PQ_NM'); dpiqnm = 100*diff(log(piqnm)); piqnmwin = mean(dpiqnm(wcls(wcls<=numel(dpiqnm))));
pihstar = getP('AU_P_IH_STAR_L'); dstar = diff(pihstar); starDrift = mean(dstar(wcls(wcls<=numel(dstar))));
frep('  mean AU_PI_IH   = %+.4f\n', piIHwin);
frep('  mean AU_PI_C    = %+.4f\n', piCwin);
frep('  AU_PI_IH - AU_PI_C = %+.4f  (four-window [%s], spread(1:3) %.3f)\n', diffMean, sprintf('%+.4f ', diffFour), diffSpread3);
frep('  mean AU_PIBAR   = %+.4f    au_piss_au = %.4f (READ via pv)\n', mean(pibar(wcls)), pv('au_piss_au'));
frep('  100*dlog(AU_PQ_NM) = %+.4f\n', piqnmwin);
frep('  mean AU_PI_M    = %+.4f\n', mean(piM(wcls)));
frep('  AU_P_IH_STAR_L own drift = %+.4f\n\n', starDrift);

% M8-C4: the exact identity, whole series
D  = PIHL - PCL; dD = diff(D);
rhsPI = piIH(2:end) - piC(2:end);
c4err = max(abs(dD - rhsPI));
okC4 = c4err < 1e-12;
frep('M8-C4 identity d(P_IH_L-P_C_L) = PI_IH-PI_C, whole series: max|err| = %.3e < 1e-12 : %s\n\n', c4err, string(okC4));

% M8-C6: au_dwl_scale*gR = gOwn
gR_ih = tb(kIH).gR; gOwn_ih = tb(kIH).gOwn;
c6err = abs(au_dwl_scale*gR_ih - gOwn_ih);
okC6  = c6err < 1e-12;
frep('M8-C6 au_dwl_scale*gR = gOwn: %.7f*%.6e = %.6e vs gOwn %.6e, |err| %.3e < 1e-12 : %s\n\n', ...
     au_dwl_scale, gR_ih, au_dwl_scale*gR_ih, gOwn_ih, c6err, string(okC6));

% ================================================================ B4 the wall arithmetic
frep('B4 THE WALL ARITHMETIC:\n');
wallFactor  = GAPW/abs(gapdrift);
diffAtWall  = 100*GAPW/au_ih_pnew;
frep('  GAPW (0.45*au_pi_ss/100) = %.4e\n', GAPW);
frep('  |gapdrift|/GAPW = %.3f\n', abs(gapdrift)/GAPW);
frep('  GAPW/|gapdrift| (the wall factor) = %.3f\n', wallFactor);
frep('  differential at which the pnew leg ALONE reaches the wall: 100*GAPW/au_ih_pnew = %.4f %%/q\n\n', diffAtWall);

% ================================================================ predictions
okP1 = abs(tb(kIH).gObs - 5.0738e-3) < 1e-5 && abs(tb(kIH).gOwn - 5.5602e-3) < 1e-5 && abs(tb(kIH).dist - 0.173) < 0.005;
okP2 = sharePnew >= 85 && sharePnew <= 105;
okP3 = abs(shareSum3) <= 6 || abs(sum3) <= 3e-5;
okP4 = diffMean >= 0.20 && diffMean <= 0.36;
okP5 = okC4;
okP6 = abs(piIHwin - starDrift) <= 0.10 && (piIHwin - pss) >= 0.5;
spPnew3 = (max(four.pnew(1:3)) - min(four.pnew(1:3))) / max(abs(mean(four.pnew(1:3))), eps);
okP7 = spPnew3 < 0.30;
okP8 = wallFactor >= 5.5 && wallFactor <= 6.0;
frep('PREDICTIONS  M8-P1 %s | M8-P2 %s | M8-P3 %s | M8-P4 %s | M8-P5 %s | M8-P6 %s | M8-P7 %s | M8-P8 %s\n', ...
     string(okP1), string(okP2), string(okP3), string(okP4), string(okP5), string(okP6), string(okP7), string(okP8));

allctrl = okC1 && okC2 && okC3 && okC4 && okC5 && okC6;   % M8-C7 asserted at the very end
cids   = {'M8-C1','M8-C2','M8-C3','M8-C4','M8-C5','M8-C6'};
cvals  = [okC1 okC2 okC3 okC4 okC5 okC6];
cnums  = [NaN c2err NaN c4err NaN c6err];
frep('CONTROLS M8-C1..C6 all pass : %s (M8-C7 asserted after teardown, below)\n\n', string(allctrl));

% ================================================================ R1: the decide rule (§4)
isR9class = mean(diffFour(1:3)) > 0 && diffSpread3 < 0.30;   % R1: reuses pf_own_rate's 0.30 wall
needsAnchor = ~(sharePnew >= 50 && isR9class);
if needsAnchor
    if sharePnew < 50
        legvals = [abs(dLj.uc) abs(dLj.hd) abs(dLj.ph) abs(dLj.pnew)];
        [~, im] = max(legvals);
        domnames = {'uc','hd','ph','pnew'};
        namedLeg = domnames{im};
    else
        namedLeg = 'pnew (fails the R9-class sustained-drift test, R1)';
    end
    verdictWord = 'NEEDS';
else
    namedLeg = 'pnew';
    verdictWord = 'DOES NOT NEED';
end
frep('DECIDE (R1, reusing pf_own_rate''s 0.30 sustained-drift wall on the PI_IH-PI_C differential as the R9-class test):\n');
frep('  pnew share %.2f %% (>= 50 : %s) ; differential sustained positive (spread(1:3) %.3f < 0.30) : %s => R9-class : %s\n', ...
     sharePnew, string(sharePnew>=50), diffSpread3, string(diffSpread3<0.30 && mean(diffFour(1:3))>0), string(isR9class));
frep('  the term %s its own anchor before the margin is reached (wall at %.3fx today''s gap-drift, i.e. a differential of %.4f %%/q), because %s.\n\n', ...
     verdictWord, wallFactor, diffAtWall, ...
     tern(needsAnchor, sprintf('the dominant leg is %s, not the R9 nominal-side class', namedLeg), ...
          'the pnew leg carries essentially all of the gap-drift and its sustained AU_PI_IH-AU_PI_C differential is the same joint-model nominal-side object row 4b-M5 referred to R9'));

% ---- M8-C7: nothing written outside auspac/probes/ -----------------------------------------
[gs1, sha1_after] = system(sprintf('git hash-object %s', fullfile(pwd, 'consumption_joint.mod')));
sha1_after = strtrim(sha1_after);
okC7 = gs1 == 0 && strcmp(sha1_before, sha1_after);
frep('M8-C7 consumption_joint.mod sha1 unchanged: %s -> %s : %s\n\n', sha1_before, sha1_after, string(okC7));
allctrl = allctrl && okC7;

if allctrl
    frep(['PF IH REGRESSOR DRIFT PROBE: MEASURED — AU_IH gap-drift %+.4e/q (%.3f of the wall); pnew leg %.2f%% ' ...
          '(pi_ih %+.4f - pi_c %+.4f = %+.4f %%/q), uc %.2f%% hd %.2f%% ph %.2f%%; wall at %.3fx today''s, ' ...
          'i.e. a differential of %.4f %%/q; VERDICT: %s its own anchor\n'], ...
         gapdrift, abs(gapdrift)/GAPW, sharePnew, piIHwin, piCwin, diffMean, ...
         100*dLj.uc/gapdrift, 100*dLj.hd/gapdrift, 100*dLj.ph/gapdrift, wallFactor, diffAtWall, verdictWord);
else
    fk = find(~cvals, 1);
    if isempty(fk)
        frep('PF IH REGRESSOR DRIFT PROBE: FAIL — M8-C7: consumption_joint.mod sha1 changed %s -> %s   [no share is quoted]\n', sha1_before, sha1_after);
    else
        frep('PF IH REGRESSOR DRIFT PROBE: FAIL — %s: control failed, value %.3e   [no share is quoted]\n', cids{fk}, cnums(fk));
    end
end
fclose(fid);
type(report);

function s = tern(c, a, b)
    if c, s = a; else, s = b; end
end
