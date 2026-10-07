% yen_seam_probe -- P-Y1 (SPEC_W3E_DIAG.md §2, research/model_build/programmes/nonlinear_scope_2026-09-26/specs/SPEC_W3E_DIAG.md).
% Diagnoses the AU_YEN launch-quarter step (blocks NL6-C1c). R0 (backward) ONLY, NO model change.
% Mirrors nl6_t0.m's own pattern: dynare(...) from CWD auspac/model, auspac_baseline, simul_backward_model.
%
% ⚠ CWD CONTRACT: CWD = auspac/model, called BY NAME (matlab -batch "addpath(...); addpath('<this dir>');
% yen_seam_probe"). NEVER run() -- run() changes CWD and the assert below would fire on the wrong directory
% for the wrong reason.
% ⚠ dseries existence checks use ismember(nm, s.name); isfield on a dseries is ALWAYS false (project trap,
% nl5_d3_controls.m:120).
% ⚠ Output is written NEXT TO THIS SCRIPT (research/model_build/programmes/nonlinear_scope_2026-09-26/), never into auspac/probes:
% this is a diagnosis instrument, not part of the model tree.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'yen_seam_probe: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root); %#ok<NASGU>
% nl6_t0.m's own idiom: this script is invoked BY NAME (no driver), so it addpaths itself.
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'blocks'));
outdir = fileparts(mfilename('fullpath'));
out = fullfile(outdir, 'yen_seam_probe_report.txt');
fid = fopen(out, 'w'); c1f = onCleanup(@() fclose(fid));
frep = @(varargin) fprintf(fid, varargin{:});
frep('yen_seam_probe (P-Y1) | %s | SPEC_W3E_DIAG.md sec2 | CWD=%s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), pwd);

global M_ options_
T = 200;
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[~, sha] = system('git hash-object consumption_joint.mod');
frep('consumption_joint.mod %s\n', strtrim(sha));
pv = @(n) M_.params(find(strcmp(M_.param_names, n), 1));

pi_ss = pv('au_pi_ss'); g_y = auspac_bgp_rate(); n_bgp = g_y + pi_ss;
frep('BGP (single source, D1-precedent): au_pi_ss=%.7f g_y=auspac_bgp_rate()=%.7f n=g_y+pi_ss=%.7f %%/q\n\n', ...
     pi_ss, g_y, n_bgp);

% ================================================================= THE SEVEN COMPONENTS OF AU_YEN's IDENTITY
% model.inc:98 AU_YEN = (EN_C+EN_IB+EN_IH+EN_G+EN_IG+EN_X-EN_M)*YER/(HH_COR+IB+IH+G+IG+X-M). Each EN_i =
% V_i*exp((P_i_L + P_STAR_L + PADJ_i)/100) EXACTLY (model.inc:77-95), so 100*Dlog(EN_i) = 100*Dlog(V_i) +
% D(P_i_L+P_STAR_L) + D(PADJ_i) EXACTLY at the component level (no approximation); the spec's own [S] reading
% is that price laws give D(P_i_L+P_STAR_L) = PI_i exactly (§1 (a)), so this is written as PI_i + D(PADJ_i).
% id / sign / EN name / real volume name / PI name / PADJ name / residual name(s) (for the Q1 drill-down)
cid  = {'C','IB','IH','G','IG','X','M'};
csgn = [+1, +1,  +1,  +1, +1, +1, -1];
cEN  = {'AU_EN_C','AU_EN_IB','AU_EN_IH','AU_EN_G','AU_EN_IG','AU_EN_X','AU_EN_M'};
cV   = {'AU_HH_COR','AU_IB','AU_IH','AU_G','AU_IG','AU_X','AU_M'};
cPI  = {'AU_PI_C','AU_PI_IB','AU_PI_IH','AU_PI_G','AU_PI_G','AU_PI_X','AU_PI_M'};
cPADJ= {'AU_PADJ_C','AU_PADJ_IB','AU_PADJ_IH','AU_PADJ_NMK','AU_PADJ_NMK','AU_PADJ_X','AU_PADJ_IMP'};
cRES = {{'res_AU_PI_C'}, {'res_AU_PI_IB'}, {'res_AU_PI_IH'}, {'res_AU_PI_G'}, {'res_AU_PI_G'}, ...
        {'res_AU_PI_X'}, {'res_AU_PI_M_NE','res_AU_PI_M_E'}};
% the law text, READ from prices.mod at the cited lines, embedded (not re-parsed at runtime -- the pf_gates_auspac.m
% w3d3/w3d4 idiom: a diagnostic prints the equation it is testing, so staleness is visible at read time, not hidden).
cLAW = { ...
  ['AU_PI_C = au_pc_rho*AU_PI_C(-1) + (1-au_pc_rho)*((1-au_pc_omega)*(au_pc_w_nm*100*diff(log(AU_PQ_NM)) + au_pc_w_nmk*AU_PI_G)' ...
   ' + au_pc_omega*AU_PI_M) + au_pc_gst*AU_TAU_GST_GAP + au_b_ecm_pc*(...) + res_AU_PI_C   [prices.mod ~1671-1680]'], ...
  ['AU_PI_IB = au_rho_pib*AU_PI_IB(-1) + au_beta_pib_m*AU_PI_M + (1-au_rho_pib-au_alpha_pib-au_beta_pib_m)*AU_PIBAR' ...
   ' + au_b_ecm_pib*(...) + res_AU_PI_IB   [prices.mod:1211-1215]'], ...
  ['AU_PI_IH = au_rho_pih*AU_PI_IH(-1) + au_alpha_pih*100*diff(log(AU_PQ_NM)) + au_beta_pih_m*AU_PI_M' ...
   ' + (1-au_rho_pih-au_alpha_pih-au_beta_pih_m)*AU_PIBAR + au_b_ecm_pih*(...) + res_AU_PI_IH   [prices.mod:1234-1240]'], ...
  ['AU_PI_G = au_rho_pg*AU_PI_G(-1) + au_alpha_pg*(AU_PI_W_NMK - au_prod_pub) + (1-au_rho_pg-au_alpha_pg)*AU_PIBAR' ...
   ' + res_AU_PI_G   [prices.mod:1834-1838] (SAME law feeds both G and IG legs -- model.inc:86/89 share PADJ_NMK too)'], ...
  ['AU_PI_G = au_rho_pg*AU_PI_G(-1) + au_alpha_pg*(AU_PI_W_NMK - au_prod_pub) + (1-au_rho_pg-au_alpha_pg)*AU_PIBAR' ...
   ' + res_AU_PI_G   [prices.mod:1834-1838] (SAME law feeds both G and IG legs -- model.inc:86/89 share PADJ_NMK too)'], ...
  ['AU_PI_X = au_rho_px*AU_PI_X(-1) + au_alpha_px*100*diff(log(AU_PQ_NM)) + (1-au_rho_px-au_alpha_px)*AU_PIBAR' ...
   ' + au_b_sr_px*(...) + au_b_ecm_px*(...) + res_AU_PI_X   [prices.mod:1269-1275]'], ...
  ['AU_PI_M = au_wm_ne*AU_PI_M_NE + au_wm_e*AU_PI_M_E   [imports.mod:258] -- a COMPOSITE, no residual of its own;' ...
   ' each of PI_M_NE/PI_M_E carries its own AR+ECM law and residual (res_AU_PI_M_NE / res_AU_PI_M_E)'] ...
};
nC = numel(cid);

% ================================================================= THE FIVE ARMS (env toggles VERIFIED to exist
% in auspac/parity/auspac_baseline.m before use -- AUSPAC_REBASE_WINDOW:360, AUSPAC_REBASE_TGTSHIFT:462,
% AUSPAC_REBASE_YGAP:367, AUSPAC_RES_CARRY:290-291 (feeds res_carry, 'none' is a valid value at :294)).
arms = struct('id', {'default', 'AUSPAC_REBASE_WINDOW=1', 'AUSPAC_REBASE_TGTSHIFT=0', 'AUSPAC_REBASE_YGAP=0', ...
                      'res_carry=none (reference only)'}, ...
              'var', {'', 'AUSPAC_REBASE_WINDOW', 'AUSPAC_REBASE_TGTSHIFT', 'AUSPAC_REBASE_YGAP', 'AUSPAC_RES_CARRY'}, ...
              'val', {'', '1', '0', '0', 'none'});

TARGET_Q1  = 2.141178;   % SPEC_W3E_DIAG.md sec2 "Measured": 100*Dlog(YEN)(Q1), reproduced in nl6_t0.txt T0(2)
TARGET_EPS = 0.026130;   % SPEC_W3E_DIAG.md sec2 "Measured": epsilon, reproduced in nl6_t0.txt T0(1)

for ia = 1:numel(arms)
    arm = arms(ia);
    frep('\n================================================================================\n');
    frep('ARM: %s\n', arm.id);
    oldval = ''; hadold = false;
    if ~isempty(arm.var)
        oldval = getenv(arm.var); hadold = true;
        setenv(arm.var, arm.val);
    end
    restore = onCleanup(@() restore_env(arm.var, oldval, hadold));

    [initB, innov0B, exonB, lastB, bdesc] = auspac_baseline(T); %#ok<ASGLU>
    s0 = simul_backward_model(initB, T, innov0B);
    frep('  auspac_baseline resolved: res_carry=%s res_window=%d\n', bdesc.res_carry, bdesc.res_window);

    % ---- pull every needed series once, over a CONTIGUOUS DATES RANGE (lastB is a Dynare `dates` OBJECT, not
    % a plain integer -- comparing it to a bare number throws "Input arguments have to be dates objects!";
    % nl6_t0.m's own idiom is `rs = (lastB+1):(lastB+T)`, dates+integer and dates:dates, NEVER a bare-number
    % compare. Never `find(dts == x)` for a SCALAR shift either -- a contiguous dates:dates range is exact.)
    tvec = -9:200;                          % printed table starts at Q-8 (needs t-1 = Q-9); CY0/E(t) need to Q200
    qfirst = lastB + tvec(1); qlast = lastB + tvec(end);
    gv = @(nm) s0.(nm)(qfirst:qlast).data';          % row vector aligned with tvec, one range-read per name

    EN = zeros(nC, numel(tvec)); V = EN; PI = EN; PADJ = EN;
    for k = 1:nC
        EN(k,:)  = gv(cEN{k});
        V(k,:)   = gv(cV{k});
        PI(k,:)  = gv(cPI{k});
        PADJ(k,:)= gv(cPADJ{k});
    end
    N   = sum(csgn' .* EN, 1);          % signed sum: import (sign -1) subtracts, model.inc:98
    R   = sum(csgn' .* V, 1);
    YER = gv('AU_YER'); YEN = gv('AU_YEN');

    Qtab = -8:12;
    n1 = numel(Qtab);
    dlogYEN = nan(1,n1); dlogYER = dlogYEN; dlogN = dlogYEN; dlogR = dlogYEN;
    price_tot = dlogYEN; padj_tot = dlogYEN; comp_tot = dlogYEN; resid2 = dlogYEN;
    price_i_at1 = zeros(nC,1); padj_i_at1 = zeros(nC,1); comp_i_at1 = zeros(nC,1);
    frep('\n  TABLE (100*Dlog units; "YER identity components" = the top identity''s own three terms;\n');
    frep('  price/PADJ/composition legs decompose 100DlogN - 100DlogR; residual2 is the accounting leftover):\n');
    frep('  %-4s %10s %10s %10s %10s %10s %10s %10s %10s\n', ...
         'Q', 'dlogYEN', 'dlogYER', 'dlogN', 'dlogR', 'price', 'PADJ', 'comp', 'resid2');
    for j = 1:n1
        t = Qtab(j);
        p1 = find(tvec == t, 1); p0 = find(tvec == t-1, 1);
        dlogYEN(j) = 100*(log(YEN(p1)) - log(YEN(p0)));
        dlogYER(j) = 100*(log(YER(p1)) - log(YER(p0)));
        dlogN(j)   = 100*(log(N(p1))   - log(N(p0)));
        dlogR(j)   = 100*(log(R(p1))   - log(R(p0)));
        % Tornqvist (average-share) weights, NOT pure t-1 weights: a first-order (t-1-only) weighted sum is
        % only accurate to O(growth^2), and MEASURED history growth rates here are large enough (multi-%/q)
        % that the pure-lag version left an 8.0e-2pp residual at Q-6 -- an order above CY1's 0.01pp wall. The
        % average-share form is the standard exact-to-second-order index (ABS/BEA chain-index convention) and
        % is still a DIRECT read of the model's own solved shares, not a fitted or assumed correction.
        wN0 = 0.5*(csgn' .* EN(:,p0) / N(p0) + csgn' .* EN(:,p1) / N(p1));
        wR0 = 0.5*(csgn' .* V(:,p0)  / R(p0) + csgn' .* V(:,p1)  / R(p1));
        price_i = wN0 .* PI(:,p1);
        padj_i  = wN0 .* (PADJ(:,p1) - PADJ(:,p0));
        comp_i  = (wN0 - wR0) .* (100*(log(V(:,p1)) - log(V(:,p0))));
        price_tot(j) = sum(price_i); padj_tot(j) = sum(padj_i); comp_tot(j) = sum(comp_i);
        recon = dlogYER(j) + price_tot(j) + padj_tot(j) + comp_tot(j);
        resid2(j) = dlogYEN(j) - recon;
        if t == 1, price_i_at1 = price_i; padj_i_at1 = padj_i; comp_i_at1 = comp_i; end
        frep('  %-4d %10.4f %10.4f %10.4f %10.4f %10.4f %10.4f %10.4f %10.4f\n', ...
             t, dlogYEN(j), dlogYER(j), dlogN(j), dlogR(j), price_tot(j), padj_tot(j), comp_tot(j), resid2(j));
    end
    % ---- Q161-200 mean, on the SAME s0 (already spans lastB..lastB+200)
    rs = (lastB+1):(lastB+T);
    YENf = [s0.AU_YEN(lastB:lastB).data; s0.AU_YEN(rs).data];
    dlogYEN_full = 100*diff(log(YENf));
    win = 161:200;
    eps_val = mean(dlogYEN_full(win) - n_bgp);
    frep('\n  Q161-200 mean of [100*Dlog(YEN) - n]: epsilon = %.6f %%/q (n = %.6f)\n', eps_val, n_bgp);
    frep('  100*Dlog(YEN) at Q1 = %.6f %%/q\n', dlogYEN_full(1));

    % ---- CY0: reproduce the spec's headline numbers to 1e-6 -- DEFAULT ARM ONLY (the targets were measured
    % on the default baseline; other arms are EXPECTED to move these, that movement is the whole diagnosis)
    if strcmp(arm.id, 'default')
        cy0a = abs(dlogYEN_full(1) - TARGET_Q1);
        cy0b = abs(eps_val - TARGET_EPS);
        frep('\n  CY0 (default arm only): |100*Dlog(YEN)(Q1) - %.6f| = %.3e | |epsilon - %.6f| = %.3e\n', ...
             TARGET_Q1, cy0a, TARGET_EPS, cy0b);
        assert(cy0a < 1e-6 && cy0b < 1e-6, ...
            'yen_seam_probe CY0 FAILED on the default arm (Q1 diff %.3e, eps diff %.3e) -- STOP', cy0a, cy0b);
        frep('  CY0 : true\n');
    end

    % ---- CY1: the legs sum to within 0.01pp, over the printed Q-8..Q12 table; NEGATIVE CONTROL: flip the
    % imports' sign (M enters with sign -1; force +1) and the SAME reconstruction must break badly.
    cy1ok = max(abs(resid2)) < 0.01;
    frep('\n  CY1: max|resid2| over Q-8..Q12 = %.3e (wall 0.01pp) : %s\n', max(abs(resid2)), string(cy1ok));
    csgn_bad = csgn; csgn_bad(strcmp(cid,'M')) = +1;   % NEGATIVE CONTROL: imports' sign forced positive
    Nbad = sum(csgn_bad' .* EN, 1); Rbad = sum(csgn_bad' .* V, 1);
    resid2_bad = nan(1,n1);
    for j = 1:n1
        t = Qtab(j); p1 = find(tvec==t,1); p0 = find(tvec==t-1,1);
        wN0b = 0.5*(csgn_bad' .* EN(:,p0) / Nbad(p0) + csgn_bad' .* EN(:,p1) / Nbad(p1));
        wR0b = 0.5*(csgn_bad' .* V(:,p0)  / Rbad(p0) + csgn_bad' .* V(:,p1)  / Rbad(p1));
        price_b = sum(wN0b .* PI(:,p1)); padj_b = sum(wN0b .* (PADJ(:,p1)-PADJ(:,p0)));
        comp_b  = sum((wN0b-wR0b) .* (100*(log(V(:,p1))-log(V(:,p0)))));
        dlogYERj = dlogYER(j);
        resid2_bad(j) = dlogYEN(j) - (dlogYERj + price_b + padj_b + comp_b);
    end
    negfires = max(abs(resid2_bad)) > max(0.1, 10*max(abs(resid2)));
    frep('  CY1 NEGATIVE CONTROL (imports'' sign flipped +1): max|resid2_bad| = %.3e -- MUST be >> the CY1\n', ...
         max(abs(resid2_bad)));
    frep('    line above, or the identity test has no power : FIRES = %s\n', string(negfires));
    assert(cy1ok && negfires, 'yen_seam_probe: CY1 or its negative control FAILED on arm %s -- STOP', arm.id);

    % ---- Q1 drill-down: any per-component leg whose |value| > 0.1pp AT Q1
    frep('\n  Q1 DRILL-DOWN (any leg above 0.1pp; its law and its residual''s Q0 [launch] value):\n');
    p1 = find(tvec==1,1); p0 = find(tvec==0,1);
    anyleg = false;
    for k = 1:nC
        legs = struct('nm', {'price','PADJ','comp'}, 'v', {price_i_at1(k), padj_i_at1(k), comp_i_at1(k)});
        for L = 1:3
            if abs(legs(L).v) > 0.1
                anyleg = true;
                frep('    %s leg[%s] = %+.4f pp\n', legs(L).nm, cid{k}, legs(L).v);
                if L == 1
                    frep('      law: %s\n', cLAW{k});
                    frep('      PI(Q0)=%.6f PI(Q1)=%.6f\n', PI(k,p0), PI(k,p1));
                elseif L == 2
                    frep('      PADJ(Q0)=%.6f PADJ(Q1)=%.6f  DPADJ=%.6f\n', PADJ(k,p0), PADJ(k,p1), PADJ(k,p1)-PADJ(k,p0));
                else
                    frep('      V(Q0)=%.6f V(Q1)=%.6f  100*Dlog(V)=%.6f\n', V(k,p0), V(k,p1), 100*(log(V(k,p1))-log(V(k,p0))));
                end
                for r = 1:numel(cRES{k})
                    rnm = cRES{k}{r};
                    if ismember(rnm, s0.name)
                        frep('      %s(Q0) [the launch/history value; forward it is a shock, normally 0] = %.6f\n', ...
                             rnm, s0.(rnm)(lastB:lastB).data);
                    else
                        frep('      %s not found in the compiled model''s dseries -- SKIPPED, said plainly rather than assumed\n', rnm);
                    end
                end
            end
        end
    end
    if ~anyleg, frep('    (none above 0.1pp on this arm)\n'); end

    % ---- Cumulative excess E(t) = sum_{s=1}^{t} (100*Dlog(YEN) - n), t = 1..40 and 200
    Eall = cumsum(dlogYEN_full - n_bgp);
    frep('\n  CUMULATIVE EXCESS E(t) = sum_{s=1}^{t}[100*Dlog(YEN)-n], t=1..40 (10 per line), then E(200):\n');
    for r0 = 1:10:40
        r1 = min(r0+9,40);
        frep('    t=%2d..%2d:%s\n', r0, r1, sprintf(' %+8.4f', Eall(r0:r1)));
    end
    frep('    E(200) = %+.4f\n', Eall(200));

    frep('\n  READINGS (described, not concluded -- P-Y1 measures, the principal rules):\n');
    frep('    Y-d [nonzero DPADJ, Dres or a base leg drives a Q1 leg above 0.1pp]: a Q1-only PADJ leg or a\n');
    frep('      nonzero historical residual dropping to 0 forward is a DATA/CONSTRUCTION seam, fixed at the\n');
    frep('      data stage (no ruling needed).\n');
    frep('    Y-a [a Q1 ECM term cancelled at Q0 by its own residual]: if a price leg''s law carries an ECM\n');
    frep('      term (au_b_ecm_p*) that was offset in HISTORY by a nonzero res_AU_PI_* and that residual is\n');
    frep('      0 forward, the ECM term fires un-offset at Q1 -- extending RW1b/RW1c''s launch-quarter rebase\n');
    frep('      to the named price hosts would be the fix (a ruling).\n');
    frep('    Y-b [the step vanishes under AUSPAC_REBASE_WINDOW=1]: compare THIS arm''s Q1 dlogYEN/E(t) to the\n');
    frep('      default arm''s above -- if the WINDOW=1 arm''s Q1 value collapses toward n while the others do\n');
    frep('      not, the real-demand targets'' 12-q window rebase (not the launch quarter) is implicated.\n');
    frep('    Y-c [a smooth Q1-Q8 excess concentrated on the PCOM/X legs]: look at the price[X] leg''s own\n');
    frep('      trajectory across Q1-Q8 in the table above -- a SMOOTH decline (not a one-quarter spike) is\n');
    frep('      commodity-price convergence dynamics, not a jump, and would restate C1c''s STOP line on E(t)\n');
    frep('      rather than the launch seam itself.\n');

    clear restore
end

frep('\nyen_seam_probe (P-Y1): DONE, all 5 arms\n');
fprintf('yen_seam_probe -> %s\n', out);

% ============================================================================ LOCAL FUNCTIONS (script-local,
% at the END, taking explicit args -- never a closure over script variables; MATLAB script-local functions
% have their own workspace and cannot see frep/etc, which is why every use above is inline, never a helper
% that needs frep).
function restore_env(varname, oldval, hadold)
if isempty(varname), return; end
if hadold && ~isempty(oldval)
    setenv(varname, oldval);
else
    unsetenv(varname);
end
end
