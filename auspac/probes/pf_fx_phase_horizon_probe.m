% pf_fx_phase_horizon_probe -- IS THE PF EXHIBIT'S FX HUMP A TERMINAL ARTEFACT OR A PHASE
% PROPERTY? (ledger row 8.1's P4, 2026-09-12; driver §4 Phase 8.)
%
% ⭐⭐⭐ WHY IT EXISTS, AND IT IS A GAP THE INSTRUMENTS THEMSELVES DECLARE.
% `fx_phase` is  max(hump,0) / max(|trough|,eps)  over the WHOLE path AT ONE T. Its own pin file
% spends thirty lines explaining, FOR THE HY ROW, that this statistic conflates two different
% objects -- a LAST-COLUMN EXCURSION whose amplitude is non-monotone in T, and a STATIONARY
% INTERIOR FEATURE -- and says in terms: "THE TWO ARE DIFFERENT OBJECTS AND THIS ROW PINS NEITHER
% OF THEM SEPARATELY". Row 4c-H4 (§1.-337) measured that, and §1.-338 adopted R19 option (b'): a
% four-run horizon sweep and a rule that tells the two apart.
% ⛔ THAT RULE IS APPLIED TO THE HY EXHIBIT ONLY. THE PF ROW HAS NEVER BEEN CLASSIFIED -- and
%    `pf_monetary_irf.m:367` carries the exposure in its own words:
%       "PF's Q61-200 is terminal-condition tail, so a hump there would be pinned as if
%        structural. THE GATE IS ON THE FULL PATH (fidelity to production's own definition)"
%    So the PF row can be breached by a terminal artefact and nothing would say so. Row 3.7 was
%    reverted on exactly that breach (§1.-396: ratio 0.147809, hump +0.018943 @Q175 of T=200).
%
% ⚠⚠ THIS PROBE DECIDES NOTHING BY ITSELF AND MUST NOT BE READ AS EXONERATING A BREACH.
%    It reports a CLASSIFICATION. A PHASE-PROPERTY verdict means the breach is economic and
%    clause 1 binds -- the row reverts. A TERMINAL-ARTEFACT verdict is FILED for the principal
%    with its numbers; it is NOT a licence to re-pin, widen a tolerance, or ignore the wall, and
%    this probe writes NO pin, NO token and NO ratchet.
%
% ⚖ THE RULE IS RESTATED VERBATIM FROM hyb_monetary_irf.m's `classify_terminal_rule` (a LOCAL
%    function in a script, so it cannot be called across files -- the same reason
%    class_table_probe.m restates `band_verdict`). Restated, not re-derived: C4 below asserts this
%    copy reproduces the three synthetic triples hyb_monetary_irf.m's own C-H7 controls use, so a
%    drift between the two copies is caught rather than assumed absent.
%
% THE FOUR RUNS are runspec's, identical to the HY sweep: A = T 200 flat, B = T 300 flat,
% C = T 400 flat, D = T 200 with the 'ar' lead terminal at the Taylor persistence. The ONLY
% difference from the HY sweep is the model and solver path: this one uses the PF exhibit's own
% `pf_exhibit_setup` map and `pf_solve_auspac`, so it measures the object the PF row pins.
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with parity/ and probes/ on the path.
%   run via auspac/probes/run_pf_fx_phase_horizon_probe.m

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_fx_phase_horizon_probe: CWD must be auspac/model');
root = fileparts(pwd);
repo = fileparts(root);
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));

global M_ options_ %#ok<GVMIS>
report = fullfile(root, 'probes', 'pf_fx_phase_horizon_report.txt');
fid = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF FX-PHASE HORIZON PROBE -- row 8.1 P4. PROBE-ONLY: no .mod, no pin, no token.\n');
frep('rule: research/lean/ROW_8.1.md. The question is which of TWO objects the PF hump is.\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

% ---- the floor, READ from the pin, never typed (R19 (b')'s own discipline) -------------
pinTxt = fileread(fullfile(root, 'aux', 'fx_phase_pin.txt'));
tkTol  = regexp(pinTxt, 'FX_PHASE_TOL\s*=\s*([0-9.]+)', 'tokens', 'once');
assert(~isempty(tkTol), 'pf_fx_phase_horizon_probe: FX_PHASE_TOL not found in fx_phase_pin.txt');
RULE_TOL = str2double(tkTol{1});
tkPF = regexp(pinTxt, '\nPF \| ([0-9.eE+-]+) \| ([0-9.eE+-]+) \|', 'tokens', 'once');
assert(~isempty(tkPF), 'pf_fx_phase_horizon_probe: no live PF row in fx_phase_pin.txt');
PF_PINNED = str2double(tkPF{1}); PF_TOL = str2double(tkPF{2});
frep('PIN, READ (never typed): PF row = %.12e, tol = %.3e ; FX_PHASE_TOL = %.6g\n', ...
     PF_PINNED, PF_TOL, RULE_TOL);
frep('⚠ THE PIN IS EXACTLY %.6g. HEAD''s own PF path carries a positive hump, so HEAD holds only\n', PF_PINNED);
frep('  BY THE TOLERANCE -- that is measured below as run A, not asserted here.\n\n');

% ---- the PF exhibit's own setup, once -------------------------------------------------
T0 = 200;
S = pf_exhibit_setup(T0);
mlP = S.mlP;
% ⛔ READ FROM THE SAME PLACE THE HY SWEEP READS IT, not from a parameter name I guessed.
% My first build called `pval('au_lambda_i')` and aborted -- there is no compiled parameter of that
% name. hyb_monetary_irf.m:138-142 reads run D's leadrho out of financial_block_report.txt's
% `au_taylor_rho` line ("read once, used twice"), and this probe must use the SAME source or run D
% is not the HY sweep's run D and the two classifications are not comparable.
finRepTxt = fileread(fullfile(root, 'blocks', 'financial_block_report.txt'));
tkRho = regexp(finRepTxt, 'au_taylor_rho\s*=\s*([0-9.]+)', 'tokens', 'once');
assert(~isempty(tkRho), 'pf_fx_phase_horizon_probe: au_taylor_rho not found in financial_block_report.txt');
LEADRHO_D = str2double(tkRho{1});
RELWALL = 1e-10;

runspec = {'A', 200, 'flat', NaN; 'B', 300, 'flat', NaN; 'C', 400, 'flat', NaN; 'D', 200, 'ar', LEADRHO_D};
nruns = size(runspec, 1);
runres = struct('label',{},'T',{},'hump',{},'hump_q',{},'trough',{},'trough_q',{},'ratio',{},'ok',{});
frep('--- THE FOUR-RUN TERMINAL SWEEP (same model, same shock, same baseline) ---\n');
frep('  leadrho for run D = au_taylor_rho = %.6f (READ from financial_block_report.txt, the HY sweep''s own source)\n', LEADRHO_D);
allok = true;
for r = 1:nruns
    Tn = runspec{r,2};
    opt = S.fullb;                          % the exhibit's OWN options (derived wall, auxinit, termPE)
    if strcmp(runspec{r,3}, 'ar')
        opt.leadterm = 'ar'; opt.leadrho = runspec{r,4};
    end
    % ⚠ RAMPED SEED, then the exhibit's own solver. A cold flat guess at T >= 200 DIVERGES under
    % the trend-ON default (pf_solve_ramp's header); the ramp reaches the same solution at floor
    % residuals. This is the seed only -- the statistic is computed off pf_solve_auspac's solve, the
    % same call the PF exhibit makes, so the object is the PF row's own.
    [ooSeed, dSeed] = pf_solve_ramp(Tn, S.a, struct('tolmode','relative','auxinit',true));
    assert(dSeed.ok, 'pf_fx_phase_horizon_probe: run %s seed ramp did not converge', runspec{r,1});
    o0 = opt; o0.guess = ooSeed.endo_simul;
    [oo0, d0] = pf_solve_auspac(Tn, S.a, o0);
    b1 = o0; b1.shock = true; if d0.ok, b1.guess = oo0.endo_simul; end
    [oo1, d1] = pf_solve_auspac(Tn, S.a, b1);
    gv = @(nm, oo) oo.endo_simul(find(strcmp(M_.endo_names, nm), 1), mlP+(1:Tn))';
    irfS = gv('AU_S_GAP', oo1) - gv('AU_S_GAP', oo0);
    [trough, trough_q] = min(irfS); [hump, hump_q] = max(irfS);
    ratio = max(hump, 0) / max(abs(trough), eps);
    okR = d0.ok && d1.ok && d0.relres < RELWALL && d1.relres < RELWALL;
    allok = allok && okR;
    runres(r) = struct('label', runspec{r,1}, 'T', Tn, 'hump', hump, 'hump_q', hump_q, ...
                       'trough', trough, 'trough_q', trough_q, 'ratio', ratio, 'ok', okR);
    frep('  RUN %s: T=%-3d terminal=%-4s | no-shock relres %.3e shocked relres %.3e (wall %.0e) : %s\n', ...
         runspec{r,1}, Tn, runspec{r,3}, d0.relres, d1.relres, RELWALL, string(okR));
    frep('    hump %+.6f%% @Q%-3d | trough %+.6f%% @Q%-3d | ratio %.6f\n', ...
         hump, hump_q, trough, trough_q, ratio);
end
frep('\n');

% ---- THE RULE, restated VERBATIM and evaluated ----------------------------------------
hqA = runres(1).hump_q; hqB = runres(2).hump_q; hqC = runres(3).hump_q;
TA  = runres(1).T;      TB  = runres(2).T;      TC  = runres(3).T;
rA  = runres(1).ratio;  rB  = runres(2).ratio;  rC  = runres(3).ratio;  rD = runres(4).ratio;
trA = runres(1).trough; trD = runres(4).trough;
[classification, rcond] = pf_classify_terminal(hqA, hqB, hqC, TA, TB, TC, rA, rB, rC, rD, trA, trD, RULE_TOL);
frep('THE RULE (hyb_monetary_irf.m''s §0 as amended under R19 option (b''), §1.-338), RESTATED\n');
frep('verbatim here because it is a LOCAL function in a script and cannot be called across files.\n');
frep('  cond TERMINAL-1'' (hq >= T-2 OR ratio < tol, for A/B/C)  : %s %s\n', string(rcond.T1), rcond.T1txt);
frep('  cond TERMINAL-2  (r(D) < 0.5*r(200) & |trD-trA| < 5%%|trA|) : %s %s\n', string(rcond.T2), rcond.T2txt);
frep('  cond PHASE-1     (hq stable +/-2, interior hq < T-10)     : %s %s\n', string(rcond.P1), rcond.P1txt);
frep('  cond PHASE-2''    (|rC-rB| < 0.01 AND min(rB,rC) >= tol)   : %s %s\n', string(rcond.P2), rcond.P2txt);
frep('  CLASSIFICATION : %s\n\n', classification);

% ---- C4: THE RESTATED RULE REPRODUCES hyb_monetary_irf.m's OWN THREE SYNTHETIC TRIPLES ---
% ⛔ A RESTATED RULE IS A SECOND COPY OF A FACT, WHICH IS THIS REPO'S DOMINANT FAILURE MODE.
% The only thing that makes a restatement safe is a test that both copies answer the same way, so
% the three synthetic triples hyb_monetary_irf.m's C-H7 uses are re-run against THIS copy.
v1 = pf_classify_terminal(135, 135, 135, 200, 300, 400, 0.30, 0.30, 0.30, 0.30, -1, -1, RULE_TOL);
v2 = pf_classify_terminal(200, 300, 400, 200, 300, 400, 0.30, 0.30, 0.30, 0.10, -1, -1.01, RULE_TOL);
v3 = pf_classify_terminal(135, 300, 400, 200, 300, 400, 0.30, 0.02, 0.30, 0.30, -1, -2, RULE_TOL);
c4 = strcmp(v1,'PHASE-PROPERTY') && strcmp(v2,'TERMINAL-ARTEFACT') && strcmp(v3,'UNDECIDED');
frep('C4 -- the restated rule vs hyb_monetary_irf.m''s own C-H7 synthetic triples:\n');
frep('   synthetic 1 (hq fixed at 135, ratios stable)      -> %-18s (want PHASE-PROPERTY)\n', v1);
frep('   synthetic 2 (hq = T, rD < 0.5*rA, trough unmoved)  -> %-18s (want TERMINAL-ARTEFACT)\n', v2);
frep('   synthetic 3 (mixed)                                -> %-18s (want UNDECIDED)\n', v3);
frep('   C4 : %s   ⇒ a drift between the two copies of the rule FAILS HERE.\n\n', string(c4));

% ---- C5: the solve wall, and the statistic's own definition ----------------------------
frep('C5 -- every run converged inside the %0.e relative wall : %s\n', RELWALL, string(allok));
frep('C6 -- the statistic is max(hump,0)/max(|trough|,eps) over the FULL path at each run''s own T,\n');
frep('      which is fx_phase_pin.txt''s own definition, restated: a WINDOWED variant would answer\n');
frep('      a different question and is deliberately NOT computed here.\n\n');

frep('WHAT THIS PROBE DOES NOT DO: it writes no pin, no token and no ratchet, and a\n');
frep('TERMINAL-ARTEFACT verdict is NOT a licence to re-pin or to widen a tolerance. It is FILED.\n\n');
tokok = allok && c4;
frep('PF FX-PHASE HORIZON PROBE: %s -- classification %s (run A ratio %.6f vs pin %.6f + tol %.3f)\n', ...
     ternary(tokok, 'MEASURED', 'VOID (a control failed -- read no classification from it)'), ...
     classification, rA, PF_PINNED, PF_TOL);
fclose(fid);
fprintf('pf_fx_phase_horizon_probe: report written to %s\n', report);
type(report);

% ---- local functions -------------------------------------------------------------------
function [verdict, cond] = pf_classify_terminal(hqA, hqB, hqC, TA, TB, TC, rA, rB, rC, rD, trA, trD, tol)
% RESTATED VERBATIM from hyb_monetary_irf.m's classify_terminal_rule (R19 option (b'), §1.-338).
% See that file for the derivation and for why each arm carries the floor it does.
cond = struct();
lastcolA = (hqA >= TA-2); lastcolB = (hqB >= TB-2); lastcolC = (hqC >= TC-2);
cond.T1 = (lastcolA || rA < tol) && (lastcolB || rB < tol) && (lastcolC || rC < tol);
cond.T1txt = sprintf('[hq %d vs %d | %d vs %d | %d vs %d ; r %.6f %.6f %.6f vs tol %.3g]', ...
    hqA, TA-2, hqB, TB-2, hqC, TC-2, rA, rB, rC, tol);
cond.T2 = (rD < 0.5*rA) && (abs(trD - trA) < 0.05*abs(trA));
cond.T2txt = sprintf('[rD=%.6f 0.5*rA=%.6f | dtr=%.3e vs %.3e]', rD, 0.5*rA, abs(trD-trA), 0.05*abs(trA));
cond.P1 = (abs(hqA-hqB) <= 2) && (abs(hqB-hqC) <= 2) && (abs(hqA-hqC) <= 2) && ...
          (hqA < TA-10) && (hqB < TB-10) && (hqC < TC-10);
cond.P1txt = sprintf('[hq %d %d %d]', hqA, hqB, hqC);
cond.P2 = (abs(rC - rB) < 0.01) && (min(rB, rC) >= tol);
cond.P2txt = sprintf('[|rC-rB| = %.6f ; min(rB,rC) = %.6f vs tol %.3g]', abs(rC-rB), min(rB,rC), tol);
term = cond.T1 || cond.T2;
phase = cond.P1 && cond.P2;
if term && ~phase
    verdict = 'TERMINAL-ARTEFACT';
elseif phase && ~term
    verdict = 'PHASE-PROPERTY';
else
    verdict = 'UNDECIDED';
end
end

function s = ternary(c, a, b)
if c, s = a; else, s = b; end
end
