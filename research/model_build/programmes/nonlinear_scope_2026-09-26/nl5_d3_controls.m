% nl5_d3_controls -- ROW NL5-D3 controls (SPEC_NL5-D.md, the R104 section at the end + REVISION 1).
% R0, T = 200, CWD auspac/model. Same shock mechanics as nl5_d2_controls.m/nl3_b1_controls.m (class
% normalisation via shock_base_of for the class arms; a hand-built `sh` struct for eps_wdr_perm, which
% is lr_probe.m's own LR5 arm and is not in shock_defs('class')).
%
% C12 (D3 liveness): eps_s peak |AU_REV_RES_GAP| deviation from the R0 no-shock baseline > 1e-4 pp.
%
% C5 (exact netting, D1/D3), REFRAMED (SPEC_NL5-D.md's own switch, NL5_RES_OFF, acts inside fiscal.m
% at PILOT/BUILD time -- it changes what fiscal.m WRITES into parameter-values.inc before the block
% ever compiles, so it cannot be toggled at simulation time on an already-compiled model without
% re-running the pilot). The feasible SIMULATION-TIME proxy: au_chi_cit_gos/au_chi_roy_vn are DERIVED
% coefficients that multiply the whole AU_REV_RES_GAP law, so zeroing them via set_param_value on the
% ALREADY-COMPILED model reproduces NL5_RES_OFF's effect exactly (AU_REV_RES_GAP identically 0 for
% every t, regardless of au_gosm_y0/au_vnm_y0) for every quarter the FORWARD simulation covers. It does
% NOT reproduce NL5_RES_OFF's effect on fiscal.m's own HISTORY REBUILD (the launch state at e7t1 is
% built once, at compile time, with the real chi -- unaffected by a post-hoc set_param_value), which is
% why this is a proxy: it tests the FORWARD netting from the SAME (real-history) launch state, not a
% from-1993 res-off history. auspac_baseline(T) is called ONCE (its `init` is read from dbase history,
% independent of chi), then RES-ON and RES-OFF each call shock_run_arm from that SAME init with only
% au_chi_cit_gos/au_chi_roy_vn toggled via set_param_value immediately beforehand.
%
% Algebraic note (why this SHOULD hold exactly, not approximately): AU_B_G's X and AU_B_G_RES's Xr both
% carry rev(t)/100 ADDITIVELY and otherwise solve the SAME closed-form {b,tau,w} recursion (same r1, r2,
% kap, dil, Jt) -- so rev(t) CANCELS in X - Xr at every t, which means bG-bGr, tauG-tauGr and wG-wGr
% (equivalently AU_TAU_G_GAP-AU_TAU_G_RES etc.) obey a rev(t)-INDEPENDENT recursion from a common p0=0
% start. Nothing else in the joint model reads raw REV_RES_GAP, AU_B_G, AU_W_G_GAP, AU_TAU_G_GAP,
% AU_B_G_RES, AU_W_G_RES, AU_TAU_G_RES or AU_GOV_DEBT_RES except AU_CP_GAP (reads wG(-1)/bG(-1), NOT
% netted -- moves), AU_B_ROW (reads bG, NOT netted -- moves) and AU_YF_H (reads tG, NOT netted --
% moves); beta_ct = 0 so TR_H_FISC's netted read never reaches consumption. This is EXACTLY the P4
% prediction's "only ... move" list (SPEC_NL5-D.md Sec2), so C5 asserts every OTHER endogenous is
% BIT-INVARIANT and (AU_TAU_G_GAP - AU_TAU_G_RES) is invariant even though the two terms separately move.
%
% NEGATIVE CONTROL NOT BUILT: "a resource auspac with constant ero and no interest must differ by > 1e-7"
% needs a STRUCTURALLY different AU_W_G_RES/AU_TAU_G_RES law (the pre-D1 form), not a parameter change --
% set_param_value cannot rewrite an equation on an already-compiled model, and building a second .mod
% variant is out of scope for a controls script (no model edit, no pilot/battery permitted here). NOT
% feasible within this instrument; would need its own compiled variant (out of scope here).
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nl5_d3_controls: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; out = fullfile(fileparts(root), 'research', 'model_build/programmes/nonlinear_scope_2026-09-26', 'nl5_d3_controls.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12;
if ~isempty(getenv('NL5_TOL')), tl = str2double(getenv('NL5_TOL')); options_.dynatol.f = tl; options_.dynatol.x = tl/100; options_.solve_tolf = tl; options_.solve_tolx = tl/100; end   % the backward solver reads solve_tolf/solve_tolx
options_.simul.maxit = 200;
fprintf(fid, 'nl5_d3_controls | %s | R0 | T=%d | model %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, strtrim(evalc('system(''git hash-object consumption_joint.mod'');')));

au_chi_cit_gos0 = M_.params(strcmp(M_.param_names, 'au_chi_cit_gos'));
au_chi_roy_vn0  = M_.params(strcmp(M_.param_names, 'au_chi_roy_vn'));
fprintf(fid, 'solver: solve_tolf %g, solve_tolx %g, dynatol.f %g (NL5_TOL=%s)\n', options_.solve_tolf, options_.solve_tolx, options_.dynatol.f, getenv('NL5_TOL'));
fprintf(fid, 'compiled au_chi_cit_gos = %.10g, au_chi_roy_vn = %.10g (both must be > 0 for C12/C5 to test anything live)\n', ...
    au_chi_cit_gos0, au_chi_roy_vn0);
assert(au_chi_cit_gos0 > 0 && au_chi_roy_vn0 > 0, 'nl5_d3_controls: au_chi_cit_gos/au_chi_roy_vn are not live in the compiled model');

[initB, innov0B, exonB, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
ARMS = shock_defs('class');

% ================================================================================================
% CONTROL C12 (D3 liveness): eps_s peak |AU_REV_RES_GAP| deviation from the R0 no-shock baseline.
% ================================================================================================
sh_s = ARMS(strcmp({ARMS.cert}, 'eps_s') & strcmp({ARMS.arm}, ''));
p1 = 1.0;
while true
    try, s1 = shock_run_arm(sh_s(1), p1, innov0B, exonB, initB, T, lastB); if all(isfinite(s1.AU_YER(rs).data)), break, end, catch, end
    p1 = p1/10; assert(p1 > 1e-8);
end
sc = p1/shock_base_of(sh_s(1).base_kind, s1, s0, rs, lastB);
for pass = 1:4
    s1 = shock_run_arm(sh_s(1), sc, innov0B, exonB, initB, T, lastB); bb = shock_base_of(sh_s(1).base_kind, s1, s0, rs, lastB);
    if abs(bb - 1) < 0.01, break, end, sc = sc/bb;
end
dREV = s1.AU_REV_RES_GAP(rs).data - s0.AU_REV_RES_GAP(rs).data;
peakREV = max(abs(dREV));
fprintf(fid, '\nCONTROL C12 (D3 liveness): eps_s impulse %.6g, peak |d(AU_REV_RES_GAP)| over T=%d = %.6e pp\n', sc, T, peakREV);
okC12 = peakREV > 1e-4;
fprintf(fid, 'C12 (peak |REV_RES| > 1e-4 pp): %s\n', string(okC12));

% ================================================================================================
% CONTROL C5 (exact netting): eps_tot_perm, eps_s, eps_wdr_perm, RES-ON vs RES-OFF (au_chi_cit_gos/
% au_chi_roy_vn zeroed via set_param_value on the SAME compiled model, SAME auspac_baseline init).
% ================================================================================================
FISCAL_MOVERS = {'AU_REV_RES_GAP', 'AU_B_G', 'AU_W_G_GAP', 'AU_TAU_G_GAP', 'AU_B_G_RES', 'AU_W_G_RES', ...
                  'AU_TAU_G_RES', 'AU_GOV_DEBT_RES', 'AU_CP_GAP', 'AU_B_ROW', 'AU_YF_H'};
sh_tot = ARMS(strcmp({ARMS.cert}, 'eps_tot_perm') & strcmp({ARMS.arm}, ''));
sh_wdr = struct('exo', {{'AU_WDR_L'}}, 'kind', 'level', 'decay', NaN);   % lr_probe.m's own LR5 arm, nl5_t0.m's construction
arms = struct('name', {'eps_tot_perm', 'eps_s', 'eps_wdr_perm'}, ...
              'sh', {sh_tot(1), sh_s(1), sh_wdr}, ...
              'scale', {[], sc, 0.01});   % eps_tot_perm gets its own class-normalised scale below; eps_s reuses C12's sc

fprintf(fid, '\nCONTROL C5 (exact netting, D1/D3): RES-ON (compiled chi) vs RES-OFF (chi zeroed), same auspac_baseline init\n');
c5_allok = true;
for a = 1:numel(arms)
    arm = arms(a);
    if isempty(arm.scale)
        p1 = 1.0;
        while true
            try, s1p = shock_run_arm(arm.sh, p1, innov0B, exonB, initB, T, lastB); if all(isfinite(s1p.AU_YER(rs).data)), break, end, catch, end
            p1 = p1/10; assert(p1 > 1e-8);
        end
        scv = p1/shock_base_of(arm.sh.base_kind, s1p, s0, rs, lastB);
        for pass = 1:4
            s1p = shock_run_arm(arm.sh, scv, innov0B, exonB, initB, T, lastB); bb = shock_base_of(arm.sh.base_kind, s1p, s0, rs, lastB);
            if abs(bb - 1) < 0.01, break, end, scv = scv/bb;
        end
    else
        scv = arm.scale;
    end

    set_param_value('au_chi_cit_gos', au_chi_cit_gos0); set_param_value('au_chi_roy_vn', au_chi_roy_vn0);
    s_on  = shock_run_arm(arm.sh, scv, innov0B, exonB, initB, T, lastB);
    set_param_value('au_chi_cit_gos', 0); set_param_value('au_chi_roy_vn', 0);
    s_off = shock_run_arm(arm.sh, scv, innov0B, exonB, initB, T, lastB);
    set_param_value('au_chi_cit_gos', au_chi_cit_gos0); set_param_value('au_chi_roy_vn', au_chi_roy_vn0);   % restore

    worst = 0; worstname = '';
    for k = 1:numel(M_.endo_names)
        nm = M_.endo_names{k};
        if ismember(nm, FISCAL_MOVERS), continue, end
        if ~ismember(nm, s_on.name) || ~ismember(nm, s_off.name), continue, end   % dseries: isfield is ALWAYS false on a classdef object (the first draft measured nothing)
            dv = max(abs(s_on.(nm)(rs).data - s_off.(nm)(rs).data) ./ max(1, abs(s_on.(nm)(rs).data)));   % RELATIVE for levels (>1), absolute for gaps
        if dv > worst, worst = dv; worstname = nm; end
    end
    dN_on  = s_on.AU_TAU_G_GAP(rs).data  - s_on.AU_TAU_G_RES(rs).data;
    dN_off = s_off.AU_TAU_G_GAP(rs).data - s_off.AU_TAU_G_RES(rs).data;
    worstN = max(abs(dN_on - dN_off));
    if strcmp(arm.name, 'eps_tot_perm')   % C5 DIAGNOSTIC: the FIRST quarter each variable diverges (> 1e-13), earliest first
        fq = inf(numel(M_.endo_names),1);
        for k = 1:numel(M_.endo_names), nm = M_.endo_names{k}; if ~ismember(nm, s_on.name), continue, end
            d = abs(s_on.(nm)(rs).data - s_off.(nm)(rs).data); f = find(d > 1e-13, 1); if ~isempty(f), fq(k) = f; end, end
        [fs, ix] = sort(fq); fprintf(fid, '  C5 DIAG first divergence (quarter: name, max|d|):');
        for m = 1:min(25, sum(isfinite(fs))), nm = M_.endo_names{ix(m)}; fprintf(fid, ' Q%d:%s(%.1e)', fs(m), nm, max(abs(s_on.(nm)(rs).data - s_off.(nm)(rs).data))); end
        fprintf(fid, '\n');
        dNq = abs(dN_on - dN_off); fN = find(dNq > 1e-13, 1);
        fprintf(fid, '  C5 DIAG N: first quarter |dN| > 1e-13 = Q%d; |dN| at Q1/Q10/Q30/Q32/Q33/Q34/Q50/Q100/Q200 = %s\n', fN, sprintf('%.1e ', dNq([1 10 30 32 33 34 50 100 200])));
        dtr = abs(s_on.AU_TR_H_REAL_GAP(rs).data - s_off.AU_TR_H_REAL_GAP(rs).data); fprintf(fid, '  C5 DIAG TR_H_REAL_GAP |d| at the same quarters = %s\n', sprintf('%.1e ', dtr([1 10 30 32 33 34 50 100 200])));
    end
    nchk = sum(~ismember(M_.endo_names, FISCAL_MOVERS) & ismember(M_.endo_names, s_on.name));
    live = max(abs(s_on.AU_REV_RES_GAP(rs).data - s_off.AU_REV_RES_GAP(rs).data));   % the toggle must DO something
    fprintf(fid, '  %-14s toggle liveness max|REV_RES on-off| = %.3e (must exceed 1e-6: %s); %d non-fiscal names compared\n', arm.name, live, string(live > 1e-6), nchk);
    c5_allok = c5_allok && live > 1e-6 && nchk > 100;
    okA = worst <= 1e-9; okN = worstN <= 1e-9;
    fprintf(fid, '  %-14s scale %.6g | non-fiscal worst |on-off| = %.3e on %-20s (<=1e-9: %s) | N=(TAU_G_GAP-TAU_G_RES) worst |on-off| = %.3e (<=1e-9: %s)\n', ...
        arm.name, scv, worst, worstname, string(okA), worstN, string(okN));
    c5_allok = c5_allok && okA && okN;
end
fprintf(fid, 'C5 (exact netting, all 3 arms, both legs): %s\n', string(c5_allok));
fprintf(fid, '\nNEGATIVE CONTROL ("constant ero, no interest" resource auspac) NOT BUILT: needs a structurally\n');
fprintf(fid, 'different AU_W_G_RES/AU_TAU_G_RES law (the pre-D1 form), not a parameter change -- out of scope\n');
fprintf(fid, 'for a set_param_value-only controls script; would need its own compiled .mod variant.\n');

fprintf('nl5_d3_controls -> %s\n', out);
