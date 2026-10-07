% n22d_uref_baseline -- IS THE REFERENCE DOING ITS JOB? Read the MCE NO-SHOCK path, levels not deviations.
%
% ⛔ MEASURES AND FIXES NOTHING. ONE no-shock solve; no .mod edit, no recompile, no parameter change.
%
% WHY (register §1.-478 + the production cross-check). Production has NO reference machinery at all
% (`grep -c UREF` on archive/au_pac.mod = 0): its anchor reads u_gap DIRECTLY, because production is solved
% around its steady state so u_gap IS the deviation. AUSPAC's X_AU_UREF is a AUSPAC-ONLY workaround added by
% ROW 10.2r for AUSPAC's PARKED u-gap level (§1.-428 measured AU_U_GAP parking at -0.82 pp under the RULED
% default res_carry='hosts', res_decay=1.0).
%
% THE QUESTION, and it is a LEVELS question the LR report cannot answer (it prints deviations only):
%   on the MCE NO-SHOCK path, is the REFERENCED SLACK (AU_U_GAP - X_AU_UREF) actually ~0?
%     - if YES, the reference does its job, the parked level is already handled, and the real-wage failure
%       is NOT inherited from §1.-428 -- Phase N2 keeps it.
%     - if NO, the reference is NOT cancelling the parked level, the wage block is being driven by a baseline
%       artefact, and the owner is §1.-428 / N1.6, not N2.2.
% ⚠ PRE-REGISTERED so it cannot be read after the fact: I expect the slack to be SMALL but NOT zero, because
%   X_AU_UREF is the drive-OFF path while AU_U_GAP here is the drive-ON no-shock path -- they are different
%   objects. What matters is the MAGNITUDE against the 0.82 pp parked level and against what the wage block
%   can absorb (N2.2c: 4.959e-03 of d AU_RW_L per pp of referenced-slack shift).
%
% CWD CONTRACT: CWD = auspac/model. ⚠ CALL BY NAME, never via run().

assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'n22d: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
rep = fullfile(root,'probes','n22d_uref_baseline_report.txt');
global M_ options_ %#ok<NUSED>
T = 200;
% ⭐ TWO-HORIZON TEST (2026-09-19). N22D_T re-runs this probe at a DIFFERENT horizon so the SAME CALENDAR
% QUARTER can be read twice. pf_uref_auspac solves the reference at N = size(a.Xbase,1) -- i.e. the SAME horizon
% as the main solve -- with au_pvu_live = 0 and au_nlive = 0, so it is a DIFFERENT MODEL pinned at the SAME
% terminal quarter. If that is why the two paths diverge, then Q100 must be CLEAN at T=200 (terminal 100q away)
% and CONTAMINATED at T=100 (terminal AT Q100).
% ⚠ PRE-REGISTERED BEFORE THE RUN: at T=200, Q100's referenced slack measured +7.323e-05 pp. PREDICT that at
% T=100 the SAME quarter reads an ORDER OF MAGNITUDE OR MORE worse, comparable to the -0.2377 pp that T=200
% showed at ITS terminal. If instead Q100 reads ~the same at both horizons, the divergence is NOT terminal and
% §1.-479's explanation is WRONG.
% ⭐ Two horizons at the same calendar quarter is the ONLY test that separates a terminal artefact from
% economics (memory feedback_monotone_decay_does_not_rule_out_terminal).
if ~isempty(getenv('N22D_T')), T = str2double(getenv('N22D_T')); end
fid = fopen(rep,'w');
fprintf(fid, 'ROW N2.2d -- IS THE REFERENCE DOING ITS JOB? MCE NO-SHOCK PATH, LEVELS. MEASURES; FIXES NOTHING.\n');
fprintf(fid, 'stamp %s | T=%d\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), T);

dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
S0 = pf_exhibit_setup(T/2);

% the baseline this run ACTUALLY resolved -- §1.-428's -0.82 pp was measured under res_carry='hosts'
if isfield(S0,'bdesc') && isstruct(S0.bdesc)
    f = fieldnames(S0.bdesc);
    fprintf(fid, 'RESOLVED BASELINE OPTIONS (auspac_baseline''s own report):\n');
    for i = 1:numel(f)
        v = S0.bdesc.(f{i});
        if ischar(v)
            fprintf(fid, '  %-12s %s\n', f{i}, v);
        elseif islogical(v) && isscalar(v)
            fprintf(fid, '  %-12s %d\n', f{i}, v);
        elseif isnumeric(v) && isscalar(v)
            fprintf(fid, '  %-12s %g\n', f{i}, v);
        end
    end
else
    fprintf(fid, '⚠ S0.bdesc absent -- the resolved baseline is NOT reported here and must not be assumed.\n');
end

UREF0 = pf_uref_auspac(S0.a);
% ⭐⭐⭐ ROW N2.2f (2026-09-19): OPTION 2 -- "delete the reference and port production's form" -- needs NO BUILD to
% measure. X_AU_UREF is a VAREXO, so setting it to ZERO makes the slack read AU_U_GAP/100 directly, which IS
% production's form (au_pac.mod:2695-2697, pv_anchor_ugap reads u_gap with no reference at all).
% ⚠ PRE-REGISTERED PREDICTION, from already-measured numbers: production's anchor has SS = 0 because production's
% u_gap has SS = 0. The AUSPAC's anchor starts at ~0 (measured -2e-10) while its u_gap PARKS AT ~-1.0 pp, so the
% anchor must travel 0 -> -0.01 at a 138-q half-life and is only 63.3 % there by Q200, leaving
%   slack@Q200 ~ u - (1-0.995^200)*u = 0.367 * (-1.0) ~ -0.37 pp
% i.e. ~1.6x WORSE than the status quo (-0.2377) and ~10x worse than m=2 (-0.0387).
% ⇒ IF THAT IS MEASURED, A NAIVE PORT IS WORSE AND OPTION 2 REQUIRES SEEDING THE ANCHOR (or fixing the parked
%   u-gap itself, §1.-428 / N1.6) -- not merely deleting the device.
% ⇒ IF THE SLACK COMES BACK SMALL INSTEAD, MY REASONING IS WRONG and a naive port is viable.
if strcmp(getenv('N22D_UREF_MODE'), 'zero')
    UREF0 = zeros(size(UREF0));
    fprintf(fid, '⚠ N22D_UREF_MODE=zero: X_AU_UREF SET TO ZERO -- this is PRODUCTION''S FORM (no reference).\n\n');
end
b0 = S0.fullb; b0.guess = S0.oo2T0.endo_simul;
aRun = S0.a; aRun.uref = UREF0;   % ROW N2.2f: pass the (possibly zeroed) reference explicitly, else pf_solve_auspac recomputes its own
[oo0, d0] = pf_solve_auspac(T, aRun, b0);
fprintf(fid, '\nNO-SHOCK REFERENCE: ok %d relres %.3e\n\n', d0.ok, d0.relres);
if ~(d0.ok && d0.relres < 1e-10)
    fprintf(fid, '⛔ did not converge -- NOTHING is read from this run.\nEND n22d\n'); fclose(fid); disp('n22d refused'); return
end

V = {'AU_U_GAP','AU_PV_ANCHOR_U','AU_PV_U','AU_RW_L','AU_YHAT_NM_DEM'};
P = struct();
for i = 1:numel(V)
    ix = find(strcmp(M_.endo_names, V{i}), 1);
    if ~isempty(ix), P.(V{i}) = oo0.endo_simul(ix, S0.a.mlP+(1:T)).'; end
end

fprintf(fid, 'MCE NO-SHOCK PATH -- LEVELS (AU_U_GAP, X_AU_UREF in pp; slack = (U_GAP-UREF)/100 fraction)\n');
fprintf(fid, '%6s %12s %12s %14s %14s %14s %12s %14s\n', ...
        'q','AU_U_GAP','X_AU_UREF','slack','ANCHOR_U','AU_PV_U','AU_RW_L','YHAT_NM_DEM');
READS = unique(max(1, round([1 10 25 T/4 T/2 0.75*T T-40 T])));
for q = READS
    u = P.AU_U_GAP(q); r = UREF0(min(q,size(UREF0,1)),1); sl = (u-r)/100;
    fprintf(fid, '%6d %12.6f %12.6f %14.3e %14.3e %14.3e %12.6f %14.6f\n', ...
            q, u, r, sl, P.AU_PV_ANCHOR_U(q), P.AU_PV_U(q), P.AU_RW_L(q), P.AU_YHAT_NM_DEM(q));
end

% ⭐⭐⭐ ROW N2.2h (2026-09-19): THE REFERENCE IS A FAMILY OF THREE, NOT ONE, AND ALL THREE COME FROM THE SAME
% DRIVE-OFF SOLVE. pf_uref_auspac.m:68 returns three columns -- AU_U_GAP, AU_YHAT_NM_DEM, AU_RW_L -- fed to
% X_AU_UREF, X_AU_DEMREF and X_AU_RWREF (consumption_joint_mce.mod:1825-1827). The WAGE PV reads only the first;
% the EMPLOYMENT TARGET AU_N_HAT (:2225) reads the other TWO:
%   AU_N_HAT = ... + au_nlive*au_n_mkt_w*((AU_YHAT_NM_DEM(-1)-X_AU_DEMREF)/au_w_qn_nm*au_n_hat_y
%                                         + au_n_rw*(AU_RW_L(-1)-X_AU_RWREF)) + ...
% §1.-479/§1.-480 measured the TERMINAL MISMATCH on the FIRST reference only. If it is a property of the shared
% drive-off solve, ALL THREE must carry it.
% ⚠ PRE-REGISTERED: PREDICT all three diverge at the terminal, in the same shape (agreement early, divergence
% late). ⇒ ONE defect, not two, and the supply-arm employment failure shares the wage failure's root.
% ⇒ FALSIFIED IF only column 1 diverges -- then the employment undershoot is INDEPENDENT and the participation
%   margin (au_phi_lfp, AU_LFP_GAP) is the next suspect instead.
fprintf(fid, '\n================ THE THREE REFERENCES -- do they ALL carry the terminal mismatch?\n');
fprintf(fid, '%6s | %-32s | %-34s | %-30s\n', 'q', 'AU_U_GAP  vs X_AU_UREF', 'AU_YHAT_NM_DEM vs X_AU_DEMREF', 'AU_RW_L vs X_AU_RWREF');
fprintf(fid, '%6s | %10s %10s %9s | %11s %11s %9s | %9s %9s %9s\n', ...
        '', 'live', 'ref', 'gap', 'live', 'ref', 'gap', 'live', 'ref', 'gap');
TRIO = {'AU_U_GAP', 'AU_YHAT_NM_DEM', 'AU_RW_L'};
for q = READS
    fprintf(fid, '%6d |', q);
    for c = 1:3
        lv = P.(TRIO{c})(q); rf = UREF0(min(q,size(UREF0,1)), c);
        if c == 1
            fprintf(fid, ' %10.6f %10.6f %9.5f |', lv, rf, lv-rf);
        elseif c == 2
            fprintf(fid, ' %11.6f %11.6f %9.5f |', lv, rf, lv-rf);
        else
            fprintf(fid, ' %9.5f %9.5f %9.5f', lv, rf, lv-rf);
        end
    end
    fprintf(fid, '\n');
end
fprintf(fid, '\n   ⭐ TERMINAL GAPS at Q%d:', T);
for c = 1:3
    fprintf(fid, '  %s %+.5f', TRIO{c}, P.(TRIO{c})(T) - UREF0(min(T,size(UREF0,1)), c));
end
fprintf(fid, '\n   (early-vs-late shape is the test: a TERMINAL artefact agrees at Q1-Q10 and diverges at Q%d)\n', T);

uT = P.AU_U_GAP(T); rT = UREF0(min(T,size(UREF0,1)),1); slT = (uT-rT)/100;
SENS = 4.959e-03;   % measured in N2.2c: d AU_RW_L per pp of referenced-slack shift
fprintf(fid, '\n⭐ AT Q%d:  AU_U_GAP %+.4f pp | X_AU_UREF %+.4f pp | REFERENCED SLACK %+.4f pp (%.3e fraction)\n', ...
        T, uT, rT, uT-rT, slT);
fprintf(fid, '   §1.-428 measured the PARKED u-gap at -0.82 pp under res_carry=''hosts''.\n');
fprintf(fid, '   The reference removes %.1f %% of it if X_AU_UREF tracks AU_U_GAP.\n', 100*(1-abs(uT-rT)/max(abs(uT),eps)));
fprintf(fid, '   ⚠ SIZING (N2.2c sensitivity %.3e per pp, LINEAR, extrapolated -- an ORDER OF MAGNITUDE, not a value):\n', SENS);
fprintf(fid, '     a residual referenced slack of %+.4f pp maps to ~%.3e of d AU_RW_L;\n', uT-rT, abs(uT-rT)*SENS);
fprintf(fid, '     the measured eps_c real-wage failure is 7.865e-04. RATIO %.2f\n', abs(uT-rT)*SENS/7.865e-04);
fprintf(fid, '\nEND n22d\n');
fclose(fid);
disp('n22d done');
