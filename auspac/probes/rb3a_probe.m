% rb3a_probe — R-B3(a): the FINANCIAL/FX extension of the MCE transform, as a
% phase-0-style feasibility probe with pre-registered kill criteria
% (research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/DECISION_RULE.md, written before this file).
%
% THE OBJECT. AUSPAC's 10y is a 40-quarter expectations-hypothesis average computed
% off the PERCEIVED policy law (blocks/financial.m). Under PF the model-consistent path
% exists, so the extension replaces the expectation operator:
%     AU_I10Y_GAP = (1/H) sum_{h=0}^{H-1} AU_I_GAP(+h) + res      (Form A, explicit leads)
% and nothing else in the block moves. Measured consequence being tested: the E3
% dated-shock impact row for the 10y and s_gap reads EXACTLY 0 for k > 1 today
% (parity/pf_e2_e3_report.txt) because the financial channels ran the perceived AR under
% PF while the ten PAC hosts ran the m=1 recursion.
%
% LADDER K0..K6 here (K7 = the PF battery, K8 = the backward battery, run after this
% script by their own runners and diffed against research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/before/).
% The FIRST failure kills; the probe keeps going only to report, never to adjudicate.
%
% CWD = auspac/model/, called BY NAME. Judge by the token; MATLAB segfaults at teardown
% after PF runs (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'rb3a_probe: CWD must be auspac/model');
root   = fileparts(pwd);
repo   = fileparts(root);
rdir   = fullfile(repo, 'research', 'model_build/dd_twin_port/dd_twin_rb3a_2026-08-22');
report = fullfile(root, 'probes', 'rb3a_probe_report.txt');
fid    = fopen(report, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC R-B3(a) PROBE — the financial/FX extension of the MCE transform (§1.-89 ruling,\n');
frep('the last stage-3 item). Rule: research/dd_twin_rb3a_2026-08-22/DECISION_RULE.md.\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
% ladder row 0.5 (2026-09-02): the 'before' archive is DATED IN THE REPORT, never assumed. The
% 2026-08-22 archive made K0 unpassable at every later vintage (it compared today's OFF build to an
% endo-137 model file); the archive is now refreshed per vintage and its manifest line printed here.
try
    mf = strsplit(fileread(fullfile(rdir, 'before', 'MANIFEST.txt')), newline);
    frep('BEFORE/ ARCHIVE VINTAGE (READ from before/MANIFEST.txt): %s\n\n', strtrim(regexprep(mf{2}, '^#\s*', '')));
catch
    frep('BEFORE/ ARCHIVE VINTAGE: MANIFEST.txt MISSING -- the K0..K6 "before" numbers are of unknown vintage\n\n');
end
frep('R6: PF certifies EXISTENCE only. Units: AU_I_GAP and AU_I10Y_GAP are both percent/quarter;\n');
frep('the EH sum carries NO bridge; x4 to annualised pp is a REPORTING bridge (printed as such).\n\n');

T = 200; RELWALL = 1e-10; FP_TOL = 1e-4; FP_MAX = 40;
kill = '';                         % name of the first rung that killed, empty = none
global M_

% ------------------------------------------------------------------ K0: inert OFF
bOff = build_joint_mce(struct('fin', false));
txtOff = fileread(bOff.file);
txtRef = fileread(fullfile(rdir, 'before', 'model', 'consumption_joint_mce.mod'));
k0a = strcmp(txtOff, txtRef);
bOn  = build_joint_mce(struct('fin', true));
txtOn = fileread(bOn.file);
lOff = strsplit(txtOff, newline); lOn = strsplit(txtOn, newline);
ndiff = NaN;
if numel(lOff) == numel(lOn), ndiff = sum(~strcmp(lOff, lOn)); end
k0b = (ndiff == 1);
frep('K0 the generator is INERT when OFF: consumption_joint_mce.mod byte-identical to the\n');
frep('   pre-extension tracked file (before/model/) : %s\n', string(k0a));
frep('   ON differs from OFF in exactly ONE line : %s (%g lines differ; H = %d READ from the\n', ...
     string(k0b), ndiff, bOn.fin.H);
frep('   block report)\n   the rewritten equation: %s\n', strtrim(bOn.fin.eq));
frep('   perceived weights absent from it : %s\n\n', string(~contains(bOn.fin.eq, 'au_i10y_')));
if ~(k0a && k0b) && isempty(kill), kill = 'K0'; end

% ------------------------------------------------------- the backward side + baseline
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
% ⚠ `RB3A_BASE` (§1.-108, rule research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/DECISION_RULE_REOPEN.md) — the
% baseline this probe runs on, DEFAULT struct() so a bare re-run is BIT-IDENTICAL to §1.-101's.
% It exists because §1.-101 killed this extension at K6 and attributed the kill to "a drifting
% policy gap meeting any constant terminal continuation" — and §1.-105 then measured that the
% drifting policy gap IS the projection's residual convention (I_GAP +3.834 %/q under the shipped
% zeroing, -0.068 %/q with the PAC host residuals carried). §1.-103 pre-registered the test and
% fixed the criterion BEFORE either number was known: T7 passes AND LEG C < 1e-3.
if ~exist('RB3A_BASE', 'var'), RB3A_BASE = struct(); end
[init, innov0, exon, last] = auspac_baseline(2*T, RB3A_BASE);
if isempty(fieldnames(RB3A_BASE))
    frep('BASELINE: the shipped default (res_carry = ''none'') — the §1.-101 configuration.\n\n');
else
    fn = fieldnames(RB3A_BASE); bs = '';
    for ii = 1:numel(fn)
        v = RB3A_BASE.(fn{ii});
        if ischar(v), bs = [bs sprintf('%s=%s ', fn{ii}, v)]; else, bs = [bs sprintf('%s=%g ', fn{ii}, v)]; end %#ok<AGROW>
    end
    frep('⚠ BASELINE OVERRIDE (§1.-108, report-only): %s\n', strtrim(bs));
    frep('   The §1.-101 kill blamed a drifting policy gap; §1.-105 measured that gap IS the\n');
    frep('   residual convention. This run tests the OTHER HALF of §1.-103''s pre-registered\n');
    frep('   criterion (T7 passes AND LEG C < 1e-3), on numbers fixed before either was known.\n\n');
end
enames = M_.endo_names; xnames = M_.exo_names;
ishk   = find(ismember(exon, [{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')]));   % ROW B1b: + the belief partner
pintxt = fileread(fullfile(repo, 'auspac', 'ported', 'CURRENT_IRF_PINS.txt'));
tk     = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
shock  = str2double(tk{1});
mlB    = M_.maximum_lag;
Binit  = zeros(numel(enames), mlB);
for i = 1:numel(enames), Binit(i,:) = init{enames{i}}(last-mlB+1:last).data; end
Xall   = zeros(2*T, numel(xnames));
for j = 1:numel(xnames), Xall(:,j) = innov0{xnames{j}}.data; end
nB = numel(enames);

% ------------------------------------------------------------------ K1: compile
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
nLeadAux = 0; if isfield(M_, 'aux_vars') && ~isempty(M_.aux_vars), nLeadAux = sum([M_.aux_vars.type] == 0); end
eqtxt = '';
if isfield(M_, 'equations_tags')
    tg = M_.equations_tags;
    r = find(strcmp(tg(:,2), 'name') & strcmp(tg(:,3), 'AU_I10Y_GAP'), 1);
    if ~isempty(r), eqtxt = sprintf('eq#%d', tg{r,1}); end
end
k1 = (M_.maximum_lead == 1) && (M_.orig_maximum_endo_lead == bOn.fin.H - 1) ...
     && (nLeadAux == bOn.fin.H - 2) && (M_.maximum_lag == mlB);
frep('K1 compile: M_.maximum_lead = %d (preprocessed; must be 1) | orig_maximum_endo_lead = %d\n', ...
     M_.maximum_lead, M_.orig_maximum_endo_lead);
frep('   (predicted H-1 = %d) | AUX_ENDO_LEAD auxiliaries = %d (predicted H-2 = %d) | maximum_lag\n', ...
     bOn.fin.H-1, nLeadAux, bOn.fin.H-2);
frep('   %d unchanged : %s | endogenous %d (the OFF-state count is the archive''s, see MANIFEST) | AU_I10Y_GAP is %s\n', ...
     M_.maximum_lag, string(M_.maximum_lag == mlB), M_.endo_nbr, eqtxt);
frep('   K1 : %s\n\n', string(k1));
if ~k1 && isempty(kill), kill = 'K1'; end

% ------------------------------------------------------------------ K2: the map
a = pf_map_auspac(enames, xnames, init, last, Binit, Xall, ishk, shock);
p2b = fileread(fullfile(rdir, 'before', 'probes', 'pf_phase2_report.txt'));
tkm = regexp(p2b, 'MCE-only\s+:\s+(\d+), of which PE states (\d+)', 'tokens', 'once');
tkd = regexp(p2b, 'dropped by the transform : (\d+)', 'tokens', 'once');
mceBefore = str2double(tkm{1}); peBefore = str2double(tkm{2}); dropBefore = str2double(tkd{1});
leadNames = M_.endo_names([M_.aux_vars([M_.aux_vars.type] == 0).endo_index]);
k2 = (numel(a.mceOnly) == mceBefore + nLeadAux) && (numel(a.ipe) == peBefore) ...
     && (numel(a.dropped) == dropBefore) && all(ismember(leadNames, a.mceOnly));
frep('K2 the map, BOTH directions (pf_map_auspac): dropped %d (before %d) | MCE-only %d (before %d,\n', ...
     numel(a.dropped), dropBefore, numel(a.mceOnly), mceBefore);
frep('   predicted before + %d lead auxiliaries = %d) | PE states %d (before %d) | auxiliaries\n', ...
     nLeadAux, mceBefore + nLeadAux, numel(a.ipe), peBefore);
frep('   reconstructed %d (lead auxiliaries are NOT reconstructable from history — non-finite\n', numel(a.auxIdx));
frep('   beyond `last` — and are skipped, correctly: a lead auxiliary''s INITIAL column is never read)\n');
frep('   K2 : %s\n\n', string(k2));
if ~k2 && isempty(kill), kill = 'K2'; end

% ------------------------------------------------------------------ K3: seed
LIVEB = struct('tolmode','relative','auxinit',true);
[ooP, dP] = pf_solve_ramp(2*T, a, LIVEB);
k3 = dP.ok && dP.relres < RELWALL;
frep('K3 the seed solve, ramped to 2T = %d: converged %s (%g iter, final rung), stopping rule\n', ...
     2*T, string(dP.ok), dP.iter);
frep('   dynatol.f %.3e, absolute %.3e, CORRECTNESS relres %.3e on %s @Q%d (wall %.0e) : %s\n', ...
     dP.tolf, dP.absres, dP.relres, dP.releq, dP.relper, RELWALL, string(k3));
if isfield(dP, 'rampfail'), frep('   ⚠ the ramp DIED at rung T = %d\n', dP.rampfail); end
frep('\n');
if ~k3 && isempty(kill), kill = 'K3'; end

% --------------------------------------------- K4: the PESTAR fixed point, EARLY
tkf = regexp(p2b, 'terminal-condition fixed point: absolute ([0-9.e+-]+) \(ok = \w+\), CORRECTNESS relres = ([0-9.e+-]+)', 'tokens', 'once');
fpBeforeRel = str2double(tkf{2}); fpBeforeAbs = str2double(tkf{1});
tki = regexp(p2b, '(\d+) iterations, moves', 'tokens', 'once');
tkl = regexp(p2b, '\.\.\. ([0-9.e+-]+)\s+converged', 'tokens', 'once'); if isempty(tkl), tkl = {'?'}; end
itBefore = str2double(tki{1});
k4 = false; fpPS = []; PESTAR = []; dPS = struct('relres', NaN, 'absres', NaN, 'ok', false);
if k3
    pstarOpt = struct('tolmode','relative','auxinit',true, 'guess', ooP.endo_simul);
    [ooPS, dPS, fpPS] = pf_solve_fp(2*T, a, pstarOpt, bOn, FP_TOL, FP_MAX);
    k4 = dPS.ok && dPS.relres < RELWALL && ~isempty(fpPS) && fpPS(end) < FP_TOL;
    PESTAR = dPS.termPE;
end
modulus = NaN; if numel(fpPS) >= 4, modulus = mean(fpPS(3:end)./fpPS(2:end-1)); end
frep('K4 ⚠⚠⚠ THE PESTAR TERMINAL-CONDITION FIXED POINT, checked EARLY (§1.-99 died here at K7):\n');
frep('   converged %s in %d iterations (before: %s), last move %.1e (before %s), contraction\n', ...
     string(~isempty(fpPS) && fpPS(end) < FP_TOL), numel(fpPS), tki{1}, ...
     ifelse_num(fpPS), tkl{1});
frep('   modulus ~%.2f (before ~0.58) | fixed-point solve: absolute %.3e (before %.3e),\n', ...
     modulus, dPS.absres, fpBeforeAbs);
frep('   CORRECTNESS relres %.3e (before %.3e; wall %.0e) : %s\n', dPS.relres, fpBeforeRel, RELWALL, string(dPS.relres < RELWALL));
frep('   moves:'); for j = 1:min(numel(fpPS), 12), frep(' %.1e', fpPS(j)); end
if numel(fpPS) > 12, frep(' ... %.1e', fpPS(end)); end
frep('\n   K4 : %s   (P-H2: iterations within +-2 of %d AND modulus within 0.05 of 0.58 : %s)\n\n', ...
     string(k4), itBefore, string(abs(numel(fpPS) - itBefore) <= 2 && abs(modulus - 0.58) <= 0.05));
if ~k4 && isempty(kill), kill = 'K4'; end

% ------------------------------------------------------------ K5: LEG B + control
fullb = struct('tolmode','relative','auxinit',true,'termPE',PESTAR);
fbs   = fullb; fbs.shock = true;
k5 = false; dT0 = struct('ok',false,'relres',NaN,'iter',NaN); dT1 = dT0; dNC = struct('relres',NaN);
if k4
    [ooT0, dT0] = pf_solve_ramp(T, a, fullb);
    [ooT1, dT1] = pf_solve_ramp(T, a, fbs);
    nc = fullb; nc.maxit = 3;
    [~, dNC] = pf_solve_auspac(T, a, nc);
    k5 = dT0.ok && dT1.ok && dT0.relres < RELWALL && dT1.relres < RELWALL && dNC.relres >= RELWALL;
end
frep('K5 LEG B at T = %d: no-shock converged %s (%g iter) relres %.3e | shocked %s (%g iter) relres\n', ...
     T, string(dT0.ok), dT0.iter, dT0.relres, string(dT1.ok), dT1.iter);
frep('   %.3e (wall %.0e; before 4.31e-16 / 8.78e-11, 7 / 4 iter) | NEGATIVE CONTROL cold maxit-3:\n', dT1.relres, RELWALL);
frep('   relres %.3e FIRES : %s\n   K5 : %s\n\n', dNC.relres, string(dNC.relres >= RELWALL), string(k5));
if ~k5 && isempty(kill), kill = 'K5'; end

% ---------------------------------------------------------------- K6: LEG C
tkc = regexp(p2b, 'worst relative difference in the consumption IRF = ([0-9.e+-]+)', 'tokens', 'once');
legcBefore = str2double(tkc{1});
k6 = false; hz = NaN; hzI = NaN; hzS = NaN; qmx = 0; dprof = [];
iC = find(strcmp(M_.endo_names, 'AU_HH_COR'), 1);
iI = find(strcmp(M_.endo_names, 'AU_I10Y_GAP'), 1);
iS = find(strcmp(M_.endo_names, 'AU_S_GAP'), 1);
mlP = a.mlP; w = 1:round(T/2);
if k5
    [oo20, d20] = pf_solve_ramp(2*T, a, fullb);
    [oo21, d21] = pf_solve_ramp(2*T, a, fbs);
    if d20.ok && d21.ok && d20.relres < RELWALL && d21.relres < RELWALL
        irfM = 100*(log(ooT1.endo_simul(iC, mlP+1:mlP+T)) - log(ooT0.endo_simul(iC, mlP+1:mlP+T)))';
        irf2 = 100*(log(oo21.endo_simul(iC, mlP+1:mlP+T)) - log(oo20.endo_simul(iC, mlP+1:mlP+T)))';
        [mx, qmx] = max(abs(irf2(w) - irfM(w)));
        hz = mx / max(abs(irfM(w)));
        dprof = abs(irf2 - irfM);
        dI  = (ooT1.endo_simul(iI, mlP+1:mlP+T) - ooT0.endo_simul(iI, mlP+1:mlP+T))';
        dI2 = (oo21.endo_simul(iI, mlP+1:mlP+T) - oo20.endo_simul(iI, mlP+1:mlP+T))';
        hzI = max(abs(dI2(w) - dI(w))) / max(abs(dI(w)));
        dS  = (ooT1.endo_simul(iS, mlP+1:mlP+T) - ooT0.endo_simul(iS, mlP+1:mlP+T))';
        dS2 = (oo21.endo_simul(iS, mlP+1:mlP+T) - oo20.endo_simul(iS, mlP+1:mlP+T))';
        hzS = max(abs(dS2(w) - dS(w))) / max(abs(dS(w)));
        k6 = isfinite(hz) && hz < 1e-3;
    end
end
frep('K6 LEG C (production''s G3 form): T = %d vs %d over the first %d quarters, consumption IRF\n', T, 2*T, round(T/2));
frep('   worst relative difference %.3e (wall 1e-3 UNWIDENED; before %.3e) : %s, worst at Q%d\n', hz, legcBefore, string(k6), qmx);
if ~isempty(dprof)
    frep('   profile every 10th quarter:'); for q = 10:10:round(T/2), frep(' Q%d %.2e', q, dprof(q)); end; frep('\n');
end
frep('   REPORTED, NOT WALLED (no negative control exists for these yet): the same read on the\n');
frep('   10y IRF = %.3e and on s_gap = %.3e\n   K6 : %s\n', hzI, hzS, string(k6));
% ⚠⚠⚠ §1.-101's ATTRIBUTION OF THIS KILL IS REFUTED (§1.-108). It read: "a DRIFTING POLICY GAP
% (+2.0 %/q at T+1, D1/D3) meeting ANY constant terminal continuation". §1.-105 measured that the
% drifting policy gap IS the projection's residual convention (I_GAP +3.834 %/q under the shipped
% zeroing, -0.068 %/q with the PAC host residuals carried), so §1.-103 pre-registered the test and
% fixed the criterion before either number was known: T7 passes AND LEG C < 1e-3. T7 passes
% (-0.00507). LEG C does NOT: run on the carried-residual baseline it reads 1.240e-02 — EIGHT TIMES
% WORSE than the 1.510e-03 that killed the extension, with the whole profile scaled up in step
% (Q10 1.19e-04 vs 1.40e-05 ... Q100 2.81e-03 vs 3.41e-04). Removing the drift made LEG C WORSE.
% WHAT IS ACTUALLY GOING ON, measured on the same run and consistent with §1.-107: the carried
% residuals cost the PF solve 4-5 ORDERS OF ACCURACY, and they do it at the TERMINAL-CONDITION
% FIXED POINT, which every downstream leg inherits through PESTAR — K4 relres 9.692e-16 ->
% 8.913e-12, K5 LEG B no-shock 7.114e-16 -> 6.033e-11, K6 LEG C 1.510e-03 -> 1.240e-02. ⚠ AND THE
% ECONOMICS IS INVARIANT: the E3 anticipation ladder is unchanged to three decimals (10y impact
% 0.4020 -> 0.4032 at k=1, 0.2915 -> 0.2913 at k=16), which is what says the degradation is
% NUMERICAL and not structural. Option (b) therefore stays permanent — but for a MEASURED reason
% rather than the one recorded at §1.-101. Corrected at the generator, dated, not deleted.
frep('\n   ⚠⚠ §1.-101''s ATTRIBUTION OF THIS KILL IS REFUTED (§1.-108, rule DECISION_RULE_REOPEN.md).\n');
frep('   It read "a DRIFTING POLICY GAP meeting ANY constant terminal continuation" (D1/D3). §1.-105\n');
frep('   measured that gap IS the residual convention, and §1.-103 fixed the criterion in advance:\n');
frep('   T7 passes AND LEG C < 1e-3. T7 passes (-0.00507). LEG C does NOT — on the carried-residual\n');
frep('   baseline it reads 1.240e-02, EIGHT TIMES WORSE than the 1.510e-03 that killed this rung.\n');
frep('   Removing the drift made LEG C WORSE, so the D1/D3 attribution is wrong.\n');
frep('   WHAT IT IS INSTEAD (§1.-107 + §1.-108, two independent probes): the carried residuals cost\n');
frep('   the PF solve 4-5 ORDERS OF ACCURACY at the TERMINAL-CONDITION FIXED POINT, which every\n');
frep('   downstream leg inherits through PESTAR — K4 9.692e-16 -> 8.913e-12, K5 7.114e-16 ->\n');
frep('   6.033e-11, K6 1.510e-03 -> 1.240e-02. ⚠ The ECONOMICS is INVARIANT (the E3 ladder moves in\n');
frep('   the third decimal), which is what says the degradation is NUMERICAL, not structural.\n');
frep('   Option (b) stays permanent — for a MEASURED reason, not the recorded one.\n\n');
if ~k6 && isempty(kill), kill = 'K6'; end

% ----------------------------- THE OBJECT OF THE PROBE: does the 10y anticipate now?
KS = [1 4 8 12 16];
imp = NaN(numel(KS), 2); pk = NaN(numel(KS), 2); impC = NaN(numel(KS), 1);
e3ok = k5;
if k5
    for ki = 1:numel(KS)
        k = KS(ki);
        if k == 1
            o3 = ooT1;
        else
            a3 = a; a3.Xall = a.Xall; a3.Xall(k, ishk) = a.Xall(k, ishk) + shock;
            b3 = fullb; b3.guess = ooT1.endo_simul;
            [o3, d3] = pf_solve_auspac(T, a3, b3);
            e3ok = e3ok && d3.ok && d3.relres < RELWALL;
            if ~d3.ok, break; end
        end
        dI = 4*(o3.endo_simul(iI, mlP+1:mlP+T) - ooT0.endo_simul(iI, mlP+1:mlP+T))';
        dS = (o3.endo_simul(iS, mlP+1:mlP+T) - ooT0.endo_simul(iS, mlP+1:mlP+T))';
        dC = 100*(log(o3.endo_simul(iC, mlP+1:mlP+T)) - log(ooT0.endo_simul(iC, mlP+1:mlP+T)))';
        imp(ki, :) = [dI(1), dS(1)]; impC(ki) = dC(1);
        [~, q1] = max(abs(dI(1:60))); [~, q2] = max(abs(dS(1:60)));
        pk(ki, :) = [dI(q1), dS(q2)];
    end
end
% ⭑ 2026-08-25 (§1.-163/-164): REPORT THE NON-SOLVE AS A FIRST-CLASS OUTCOME. Under P67C's
% corrected user-cost bridge this ladder stopped solving, and the probe DIED here on
% fprintf(string(NaN)) instead of saying so — "a probe that cannot report its own failure" is
% the same class as "a gate report is not proof the gate ran". The numbers below are NaN when
% the ladder does not solve, and a NaN table read without this banner looks like a measurement.
if ~e3ok
    frep('⛔⛔ THE E3 LADDER DID NOT SOLVE (k5 = %s). EVERY NUMBER IN THIS SECTION IS NaN AND NONE\n', string(k5));
    frep('   OF IT IS EVIDENCE — do not read the table below as a measurement, and do not read the\n');
    frep('   P-E1/P-E2/§11.1 lines below as refutations: a false from a NaN is not a finding.\n');
    frep('   This is EXPECTED since P67C (register §1.-163 §4): R-B3(a) is a PERMANENTLY REJECTED\n');
    frep('   variant (option (b), §1.-101/-108) and its verdict was ALREADY "KILL at K0", so this is\n');
    frep('   NOT a K1 for any step — every LIVE PF wall still passes. It is recorded, not chased.\n\n');
end
frep('THE OBJECT — +100bp dated at quarter k, announced Q1 (E3 construction), T = %d:\n', T);
frep('   %-22s', 'IMPACT (Q1)'); for ki = 1:numel(KS), frep(' %10s', sprintf('k=%d', KS(ki))); end; frep('\n');
frep('   %-22s', 'i_10y pp ann (x4)'); frep(' %+10.4f', imp(:,1)); frep('\n');
frep('   %-22s', 's_gap %');          frep(' %+10.4f', imp(:,2)); frep('\n');
frep('   %-22s', 'ln_C %');           frep(' %+10.4f', impC);     frep('\n');
frep('   before (perceived-AR 10y): i_10y +0.5149 then EXACTLY 0 for k>1; s_gap -0.0438 then 0.\n');
frep('   production R1 10y impact declines 0.2755 -> 0.1478 over the same ladder (comparator).\n');
frep('   %-22s', 'PEAK Q1-60'); for ki = 1:numel(KS), frep(' %10s', sprintf('k=%d', KS(ki))); end; frep('\n');
frep('   %-22s', 'i_10y pp ann (x4)'); frep(' %+10.4f', pk(:,1)); frep('\n');
frep('   %-22s', 's_gap %');          frep(' %+10.4f', pk(:,2)); frep('\n');
pe2 = e3ok && all(imp(2:end,1) ~= 0) && all(imp(2:end,2) ~= 0) && all(diff(imp(:,1)) < 0);
frep('   P-E2 (10y/s_gap impacts NONZERO for k>1 and the 10y impact DECLINES in k) : %s\n', string(pe2));
frep('   P-E1 (k=1 10y impact FALLS from +0.5149 toward the certified +0.2753) : %s (%+.4f)\n', ...
     string(imp(1,1) < 0.5149), imp(1,1));
s11 = imp(1,1) > 0 && pk(1,1) > 0;
% R10-P §1.-319 (extended to W5, STAGE_SPEC_3_1_3_2_JOINT_v2.md §1 SCRIPT 1): fx12
% RE-IMPLEMENTED the strict `all(<=0)` predicate as a KILL condition (:318 below); replaced
% with the SAME production-window form (check_bk_var.m:180) the two parity scripts now carry,
% including a peak<0 term (no separate peak leg existed at this site to fold in unchanged).
% No pin/ratchet here -- this is a preview kill, not the parity record the ratchet guards.
% [superseded 2026-09-05] old form:
%   dS1 = (ooT1.endo_simul(iS, mlP+1:mlP+12) - ooT0.endo_simul(iS, mlP+1:mlP+12));
%   fx12 = all(dS1 <= 0);
fx12 = NaN; fx12_strict = NaN;
if k5
    dS1_full = (ooT1.endo_simul(iS, mlP+1:mlP+T) - ooT0.endo_simul(iS, mlP+1:mlP+T));
    dS1 = dS1_full(1:12);
    [~, fx1_tq] = min(dS1_full);              % trough over the WHOLE path (production's fx_tq idiom)
    fx1_pos = find(dS1 > 0);
    fx1_peak = dS1_full(find(abs(dS1_full) == max(abs(dS1_full)), 1));
    fx12_strict = all(dS1 <= 0);              % the OLD predicate -- PRINTED, never gating again
    fx12 = (min(dS1) < 0) && (mean(dS1) < 0) && (fx1_tq <= 12) && (fx1_peak < 0) && ...
           (isempty(fx1_pos) || isequal(fx1_pos, 1));
end
frep('   §11.1 ruled property — the 10y RISES on a tightening (impact AND peak > 0) : %s\n', string(s11));
frep('   fx_ok preview (R10-P §1.-319: production''s window form + peak<0 + positives\n');
frep('   confined to Q1) — s_gap over Q1-12 on the k=1 shock : %s (walled in §6.2)\n', tf_or_na(fx12));
frep('   strict all(dS1(1:12)<=0) [diagnostic, not gating] : %s\n\n', tf_or_na(fx12_strict));
if isempty(kill) && ~(e3ok && s11 && (isnan(fx12) || fx12)), kill = 'K7-preview'; end

% ---------------------------------------------------------- B7: restore the PF-of-record form
bOff2 = build_joint_mce();           % B7: one producer on disk -- ROW 10.4: the DECLARED form of record (FIN_DEFAULT)
if bOff2.fin.on, txtRec = txtOn; recLabel = 'Form-A'; else, txtRec = txtOff; recLabel = 'fin-OFF'; end
assert(strcmp(fileread(bOff2.file), txtRec), 'rb3a_probe: the restored record build is not the matching K-build');
frep('B7 RESTORE: consumption_joint_mce.mod left in the PF-of-record %s form (row 4a-B7; form READ from FIN_DEFAULT at row 10.4)\n\n', recLabel);

% ---------------------------------------------------------------------- verdict
frep('NEXT RUNGS (run by their own runners, diffed against before/): K7 = run_pf_battery,\n');
frep('K8 = run_gate_only + run_parity content-identical.\n\n');
if isempty(kill)
    frep('RB3A PROBE: PASS through K6 — the financial/FX extension survives the harness; K7/K8 next\n');
elseif ~e3ok
    frep('RB3A PROBE: NON-SOLVE at %s — the E3 ladder did not solve, so the probe reports NO evidence\n', kill);
    frep('  either way. Option (b) remains the recorded permanent stance on its EARLIER measured\n');
    frep('  grounds (§1.-101/-108), NOT on this run. Expected since P67C; not a K1 (register §1.-163).\n');
else
    frep('RB3A PROBE: KILL at %s — option (b) becomes the recorded permanent stance (DECISION_RULE §4)\n', kill);
end
fclose(fid);
fprintf('rb3a_probe: report written to %s\n', report);
type(report);

function s = tf_or_na(x)
% Render a possibly-NaN logical for a report. string(NaN) is <missing>, which fprintf
% REFUSES — that is what killed this probe on the P67C tree (rb3a_probe.m:295).
if isempty(x) || (isnumeric(x) && any(isnan(x)))
    s = 'n/a (did not solve)';
else
    s = char(string(logical(x)));
end
end

function v = ifelse_num(fpPS)
if isempty(fpPS), v = NaN; else, v = fpPS(end); end
end
