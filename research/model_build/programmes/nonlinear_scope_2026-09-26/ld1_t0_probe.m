% ld1_t0_probe -- SPEC_LD1.md (research/model_build/programmes/nonlinear_scope_2026-09-26/specs/SPEC_LD1.md) §3 Tier 0.
% NO MODEL CHANGE. Diagnosis only, kept OUT of auspac/probes (research folder; run on a CLEAN tree).
% Mirrors nl6_t0.m / lr_probe.m's own idiom: dynare(...) from CWD auspac/model, auspac_baseline +
% simul_backward_model for R0, w3e_horizon_probe.m's H-a/H-b construction (pf_exhibit_setup +
% pf_solve_ramp + a locally-reimplemented w3e_solve_permanent, since a script's local functions are
% file-private and cannot be called from here) for MCE-200/MCE-260, lr_probe.m's own embedded HY
% block for HY-200 (report only).
%
% SHOCK: res_AU_PCOM_BAR = log(1.10) at Q1 (a one-quarter innovation to AU_PCOM_BAR's driftless
% random walk, consumption_joint.mod:2250 "AU_PCOM_BAR = AU_PCOM_BAR(-1) + res_AU_PCOM_BAR" --
% MEASURED, not assumed: a single Q1 residual is therefore a PERMANENT step level shift). This is
% the EXACT size the spec names for every T0 arm and for the C1 report row. It is DELIBERATELY
% DIFFERENT from the certified class-table arm's own impulse=0.1 literal (class_table_report.txt:29,
% shock_defs.m:70-72 "commodity prices +10% PERMANENT") -- 0.1 is that instrument's own rounding of
% log(1.10)=0.0953102, and K0 below reproduces THAT certified arm's own pin numbers using ITS OWN
% impulse (0.1, parsed, never typed) precisely so a mismatch between the two sizes is never silently
% laundered into a "T0 vs certificate" discrepancy.
%
% ⚠ CWD CONTRACT: CWD = auspac/model, called BY NAME:
%   matlab -batch "addpath('<dynare matlab>'); addpath('<this dir>'); ld1_t0_probe"
% NEVER run(). dseries names are checked with ismember(nm, s.name) -- NEVER isfield on a dseries.
%
% ⚠ MATLAB SCRIPT-FUNCTION RULE: every local function used below is defined in ONE block at the very
% END of this file (a script cannot interleave function defs with executable statements). Only CALLS
% to them appear in the body.
%
% ⚠ ARM SELECTION (LD1_ARMS, comma list; default = all five): 'R0-520,R0-400,MCE-200,MCE-260,HY-200'.
% Restricting the set is a DIAGNOSTIC CONVENIENCE (e.g. the smoke run's R0-400-only pass) and is
% PRINTED PLAINLY at the top of the report; it changes nothing about how each arm that DOES run is
% built. K4 (R0-520 == R0-400) needs both R0 arms; K1/P3 need MCE-200; a control needing an
% unselected arm prints SKIPPED, not a silent pass.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ld1_t0_probe: CWD must be auspac/model');
root = fileparts(pwd);
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'blocks'));
global M_ options_
outdir = fileparts(mfilename('fullpath'));
out = fullfile(outdir, 'ld1_t0_probe_report.txt');
fid = fopen(out, 'w'); c1f = onCleanup(@() fclose(fid));
frep = @(varargin) fprintf(fid, varargin{:});
frep('ld1_t0_probe | %s | SPEC_LD1.md sec3 Tier 0 | CWD=%s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), pwd);
[~, sha] = system('git hash-object consumption_joint.mod'); frep('consumption_joint.mod %s\n', strtrim(sha));

ARMSEL = strsplit(getenv('LD1_ARMS'), ',');
if isempty(ARMSEL{1}), ARMSEL = {'R0-520', 'R0-400', 'MCE-200', 'MCE-260', 'HY-200'}; end
ALLARMS = {'R0-520', 'R0-400', 'MCE-200', 'MCE-260', 'HY-200'};
frep('ARMS SELECTED (LD1_ARMS): %s%s\n', strjoin(ARMSEL, ','), ...
     ld1_ternary(numel(ARMSEL) < numel(ALLARMS), '  <== A REDUCED SET. Controls needing an unselected arm print SKIPPED.', ''));
runsel = @(id) any(strcmp(ARMSEL, id));

pshk = log(1.10);
frep('SHOCK: res_AU_PCOM_BAR = log(1.10) = %.7f, one quarter (Q1) [res kind]\n\n', pshk);

Qgrid = [13 50 100 190 200 260 400 520];
OBJ = {'AU_U','pp','none'; 'AU_Y_GAP','pp','frac100'; 'AU_RW_L','%','frac100'; 'AU_N_HAT','pp','frac100'; ...
       'AU_I_GAP','pp_ann','x4'; 'AU_PI_GAP','pp_ann','x4'; 'AU_I_AU','pp_ann','x4'};

t0 = tic;

% ============================================================================ COMPILE (R0/stochastic)
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
M0 = M_.params;   % the ORIGINAL compiled parameter vector -- every switch restores from this, never
                   % accumulates onto a previous switch's edit (S1..S7 are each independent, in-session only)
Pidx = @(n) find(strcmp(M_.param_names, n), 1);
Pget = @(n) M_.params(Pidx(n));

ctab = fileread(fullfile(root, 'probes', 'class_table_report.txt'));
impk0tok = regexp(ctab, '^ARM eps_tot_perm\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)', 'tokens', 'once', 'lineanchors');
assert(~isempty(impk0tok), 'ld1_t0_probe: could not parse eps_tot_perm impulse from class_table_report.txt');
IMPK0 = str2double(impk0tok{1});
frep('K0 impulse (class_table_report.txt eps_tot_perm, certified, NOT log(1.10)): %.6f\n\n', IMPK0);

% ============================================================================ R0 CORE ARMS: R0-520, R0-400
R0res = struct();
if runsel('R0-520') || runsel('R0-400')
    for Tk = [520 400]
        id = sprintf('R0-%d', Tk);
        if ~runsel(id), continue, end
        [s0, s1] = ld1_run_R0(Tk, pshk, 'res_AU_PCOM_BAR');
        [~, ~, ~, lastB] = auspac_baseline(Tk); rs = (lastB+1):(lastB+Tk);
        R0res.(strrep(id,'-','_')) = struct('s0', s0, 's1', s1, 'rs', rs, 'T', Tk);
        frep('================================================================================\n');
        frep('ARM %s: R0 backward, T=%d\n', id, Tk);
        frep('  %-10s', 'object');
        for q = Qgrid(Qgrid <= Tk), frep(' %10s', sprintf('Q%d', q)); end
        frep('\n');
        for o = 1:size(OBJ,1)
            nm = OBJ{o,1};
            if ~(any(strcmp(s0.name, nm)) && any(strcmp(s1.name, nm)))
                frep('  %-10s  ABSENT from the R0 backward model\n', nm); continue
            end
            d = ld1_dev_of(s1, s0, nm, OBJ{o,3}, rs);
            frep('  %-10s', [nm ' (' OBJ{o,2} ')']);
            for q = Qgrid(Qgrid <= Tk), frep(' %+10.6f', d(q)); end
            frep('\n');
        end
        % fitted root: OLS AR(1) on the U_GAP deviation's TAIL (last min(150,T-1) quarters), disclosed as a
        % SIMPLE window estimator, not a formal unit-root test -- used only to classify NONSTAT vs CONV-L/RETURN.
        dU = ld1_dev_of(s1, s0, 'AU_U_GAP', 'none', rs);
        w = max(1, Tk - 150):Tk-1;
        num = sum(dU(w+1).*dU(w)); den = sum(dU(w).^2);
        rhohat = num/den;
        frep('  fitted root (OLS AR(1) on AU_U_GAP dev, window Q%d..Q%d): rho_hat = %.6f\n', w(1)+1, w(end)+1, rhohat);
    end
    frep('R0 arms solved (%.0f s)\n\n', toc(t0));
end

% ============================================================================ K0: reproduce three_regime_pin.txt's eps_tot_perm (impulse=IMPK0, the CERTIFIED size, not log(1.10))
frep('================================================================================\nK0: R0 reproduces three_regime_pin.txt''s eps_tot_perm policy_rate/gdp @Q200 at impulse %.6f (tol 5e-4)\n', IMPK0);
if runsel('R0-520') || runsel('R0-400')
    Tk0 = 200;
    [s0k0, s1k0] = ld1_run_R0(Tk0, IMPK0, 'res_AU_PCOM_BAR');
    [~, ~, ~, lastB0] = auspac_baseline(Tk0); rsk0 = (lastB0+1):(lastB0+Tk0);
    gdp_pct = 100*(log(s1k0.AU_YER(rsk0).data) - log(s0k0.AU_YER(rsk0).data));
    pol_ann = 4*(s1k0.AU_I_GAP(rsk0).data - s0k0.AU_I_GAP(rsk0).data);
    pin_gdp = 0.5511; pin_pol = 0.1708;
    okK0 = abs(gdp_pct(200) - pin_gdp) < 5e-4 && abs(pol_ann(200) - pin_pol) < 5e-4;
    frep('  gdp_pct@Q200 = %+.6f (pin %+.4f, |diff|=%.3e) | policy_rate_ann_pp@Q200 = %+.6f (pin %+.4f, |diff|=%.3e) : %s\n', ...
         gdp_pct(200), pin_gdp, abs(gdp_pct(200)-pin_gdp), pol_ann(200), pin_pol, abs(pol_ann(200)-pin_pol), string(okK0));
    if ~okK0, frep('  K0 CONTROL FAILED -- STOP per spec sec3 (''STOP on any control failing'')\n'); end
else
    frep('  SKIPPED: no R0 arm selected (LD1_ARMS)\n');
end

% ============================================================================ K2: reproduce lr_neutrality_report.txt eps_wdr_perm R0 rows :1684,:1693,:1696
frep('\n================================================================================\nK2: R0 (THIS harness''s ''level''-kind path) reproduces lr_neutrality_report.txt''s eps_wdr_perm R0 dev@T (lines :1684,:1693,:1696) to 1e-6\n');
if runsel('R0-520') || runsel('R0-400')
    Tk2 = 200;
    [initB2, innov0B2, exonB2, lastB2] = auspac_baseline(Tk2);
    s0k2 = simul_backward_model(initB2, Tk2, innov0B2);
    ii2 = find(strcmp(exonB2, 'AU_WDR_L'), 1);
    assert(~isempty(ii2), 'ld1_t0_probe: AU_WDR_L not in the backward exogenous set (K2)');
    X2 = innov0B2.data; X2(:, ii2) = X2(:, ii2) + 0.01;   % 'level' kind: ones(T,1)*size, lr_probe.m:487-494's shape_of
    s1k2 = simul_backward_model(initB2, Tk2, dseries(X2, lastB2+1, exonB2));
    rsk2 = (lastB2+1):(lastB2+Tk2);
    dU = s1k2.AU_U_GAP(rsk2).data - s0k2.AU_U_GAP(rsk2).data;
    dI = 4*(s1k2.AU_I_AU(rsk2).data - s0k2.AU_I_AU(rsk2).data);
    dRW = 100*(s1k2.AU_RW_L(rsk2).data - s0k2.AU_RW_L(rsk2).data);
    pinU = -0.007193; pinI = 0.016676; pinRW = 0.007573;
    okK2 = abs(dU(200) - pinU) < 1e-6 && abs(dI(200) - pinI) < 1e-6 && abs(dRW(200) - pinRW) < 1e-6;
    frep('  AU_U_GAP@Q200 = %+.6f (pin %+.6f) | AU_I_AU@Q200(pp_ann) = %+.6f (pin %+.6f) | real_wage@Q200(%%) = %+.6f (pin %+.6f) : %s\n', ...
         dU(200), pinU, dI(200), pinI, dRW(200), pinRW, string(okK2));
    if ~okK2, frep('  K2 CONTROL FAILED -- STOP per spec sec3\n'); end
else
    frep('  SKIPPED: no R0 arm selected (LD1_ARMS)\n');
end

% ============================================================================ K4: R0-520 == R0-400 over Q1..400 to 1e-12
frep('\n================================================================================\nK4: R0-520 == R0-400 over Q1..400 to 1e-12 (a backward model''s solution at quarter t cannot depend on how far past t the simulation is run)\n');
if runsel('R0-520') && runsel('R0-400')
    a520 = R0res.R0_520; a400 = R0res.R0_400;
    worst = 0; worstname = '';
    for o = 1:size(OBJ,1)
        nm = OBJ{o,1};
        if ~(any(strcmp(a520.s0.name, nm)) && any(strcmp(a400.s0.name, nm))), continue, end
        d520 = ld1_dev_of(a520.s1, a520.s0, nm, OBJ{o,3}, a520.rs);
        d400 = ld1_dev_of(a400.s1, a400.s0, nm, OBJ{o,3}, a400.rs);
        diffmax = max(abs(d520(1:400) - d400(1:400)));
        if diffmax > worst, worst = diffmax; worstname = nm; end
    end
    okK4 = worst < 1e-12;
    frep('  worst max|dev520(1:400)-dev400(1:400)| = %.3e (on %s) : %s\n', worst, worstname, string(okK4));
    if ~okK4, frep('  K4 CONTROL FAILED -- STOP per spec sec3\n'); end
else
    frep('  SKIPPED: needs both R0-520 and R0-400 (LD1_ARMS)\n');
end

% ============================================================================ DECOMPOSITIONS (a)-(f), computed on R0-520 (or R0-400 if 520 not selected)
frep('\n================================================================================\nDECOMPOSITIONS (a)-(f). K3: each closes to 1e-10 with a negative control breaking by >1e-6.\n');
dsrc = '';
if runsel('R0-520'), dsrc = 'R0_520'; elseif runsel('R0-400'), dsrc = 'R0_400'; end
if isempty(dsrc)
    frep('  SKIPPED: no R0 arm selected (LD1_ARMS)\n');
else
    D = R0res.(dsrc); s0 = D.s0; s1 = D.s1; rs = D.rs; Tk = D.T;
    frep('  (source arm: %s)\n', strrep(dsrc,'_','-'));
    g0 = @(v) s0{v}(rs).data; g1 = @(v) s1{v}(rs).data;

    % ---- (a) U from N_LEVEL and LFP ----
    frep('\n-- (a) AU_U_GAP from AU_N_LEVEL and AU_LFP_GAP (consumption_joint.mod:2985 identity) --\n');
    phi = Pget('au_phi_lfp');
    NL0 = g0('AU_N_LEVEL'); NL1 = g1('AU_N_LEVEL'); LFP0 = g0('AU_LFP_GAP'); LFP1 = g1('AU_LFP_GAP');
    UB0 = g0('AU_UBAR_EFF'); UB1 = g1('AU_UBAR_EFF'); resU0 = g0('res_AU_U_GAP'); resU1 = g1('res_AU_U_GAP');
    Uactual0 = g0('AU_U_GAP'); Uactual1 = g1('AU_U_GAP');
    recon0 = 100*(1-UB0/100).*(1-exp(NL0-phi*LFP0)) + resU0;
    recon1 = 100*(1-UB1/100).*(1-exp(NL1-phi*LFP1)) + resU1;
    resid0 = max(abs(recon0 - Uactual0)); resid1 = max(abs(recon1 - Uactual1));
    frep('   closure residual (control %.3e, shocked %.3e) : %s\n', resid0, resid1, string(max(resid0,resid1) < 1e-10));
    reconbad = 100*(1-UB1/100).*(1-exp((NL1+1e-3)-phi*LFP1)) + resU1;
    NEGresid = max(abs(reconbad - Uactual1));
    frep('   negative control (NL perturbed +1e-3): residual %.3e (must exceed 1e-6): %s\n', NEGresid, string(NEGresid > 1e-6));
    dNL = NL1 - NL0; dLFP = LFP1 - LFP0; dz = dNL - phi*dLFP; dU = Uactual1 - Uactual0;
    wN = dNL./dz; wL = -phi*dLFP./dz; wN(dz==0)=NaN; wL(dz==0)=NaN;
    contribN = dU.*wN; contribL = dU.*wL;
    frep('   ⚠ z = N_LEVEL - phi*LFP_GAP is LINEAR in the two inputs; U_GAP = f(z) is NOT, so the N_LEVEL/LFP_GAP\n');
    frep('   SPLIT below allocates dU by each input''s LINEAR share of dz (exact when dz~=0; the residual of the two\n');
    frep('   contributions summing to dU is machine-zero by construction, not a further approximation).\n');
    for q = Qgrid(Qgrid<=Tk)
        frep('   Q%-4d dU_GAP=%+9.6f  contrib(N_LEVEL)=%+9.6f  contrib(LFP_GAP)=%+9.6f  sum-check resid=%.2e\n', ...
             q, dU(q), contribN(q), contribL(q), abs(contribN(q)+contribL(q)-dU(q)));
    end

    % ---- (b) N_LEVEL into market leg and sector leaves ----
    frep('\n-- (b) log(AU_N) Sato-Vartia exact split into AU_N_MKT / AU_N_M / AU_N_NMK / AU_N_AG (AU_N is an EXACT sum, consumption_joint.mod:3294) --\n');
    comps = {'AU_N_MKT','AU_N_M','AU_N_NMK','AU_N_AG'};
    missb = comps(~(ismember(comps, s0.name) & ismember(comps, s1.name)));
    if ~isempty(missb)
        frep('   (b) SKIPPED -- not in the R0 backward dseries: %s\n', strjoin(missb, ','));
    else
        % ⚠ built by HORZCAT, never by pre-sizing a zeros(numel(rs),...) matrix and filling columns: a
        % pre-sized matrix silently mismatches if the ambient rs and g0/g1's OWN captured rs ever diverge
        % (measured live in the R0-400 smoke: this exact construction crashed with "1-by-1 vs 400-by-1" at
        % this line when written as zeros(numel(rs),k) -- horzcat instead raises an IMMEDIATE, clear
        % dimension error if any leg's length ever disagrees, rather than a confusing pre-sized mismatch).
        C0 = []; C1 = [];
        for i=1:numel(comps), C0 = [C0, g0(comps{i})]; C1 = [C1, g1(comps{i})]; end %#ok<AGROW>
        N0 = sum(C0,2); N1 = sum(C1,2);
        Nactual0 = g0('AU_N'); Nactual1 = g1('AU_N');
        resid0 = max(abs(N0-Nactual0)); resid1 = max(abs(N1-Nactual1));
        frep('   closure (AU_N == sum of legs): control %.3e, shocked %.3e : %s\n', resid0, resid1, string(max(resid0,resid1) < 1e-10));
        W = ld1_sv_weights(C0, C1, N0, N1);
        dlogNi = log(C1) - log(C0); dlogN = log(N1) - log(N0);
        contribs = W .* dlogNi;
        sumcheck = max(abs(sum(contribs,2) - dlogN));
        frep('   Sato-Vartia closure (sum of leg contributions == dlog(N)): %.3e : %s\n', sumcheck, string(sumcheck < 1e-10));
        Wbad = repmat(0.25, size(W)); contribsBad = Wbad .* dlogNi; sumcheckBad = max(abs(sum(contribsBad,2)-dlogN));
        frep('   negative control (equal 25%% weights instead of Sato-Vartia): closure error %.3e (must exceed 1e-6): %s\n', sumcheckBad, string(sumcheckBad > 1e-6));
        for q = Qgrid(Qgrid<=Tk)
            frep('   Q%-4d dlog(N)=%+9.6f  MKT=%+9.6f  M=%+9.6f  NMK=%+9.6f  AG=%+9.6f\n', q, dlogN(q), contribs(q,1), contribs(q,2), contribs(q,3), contribs(q,4));
        end
    end

    % ---- (c) the host tracking error, inverted into per-term contributions ----
    frep('\n-- (c) AU_N_MKT''s own growth equation (consumption_joint.mod:2502), inverted into its 10 additive terms --\n');
    ecmn = Pget('au_ecm_pac_n'); L1=Pget('au_n_pac_L1'); L2=Pget('au_n_pac_L2'); L3=Pget('au_n_pac_L3');
    gnc = Pget('pac_n_component1_pac_growth_neutrality_correction'); nhw=Pget('au_n_hat_w'); nygs=Pget('au_n_ygap_sr'); ndy=Pget('au_n_dy');
    T10_0 = ld1_nmkt_terms(s0, rs, ecmn, L1, L2, L3, gnc, nhw, nygs, ndy);
    T10_1 = ld1_nmkt_terms(s1, rs, ecmn, L1, L2, L3, gnc, nhw, nygs, ndy);
    lnNMKT0 = log(g0('AU_N_MKT')); lnNMKT1 = log(g1('AU_N_MKT'));
    dlnNMKTactual0 = [NaN; diff(lnNMKT0)]; dlnNMKTactual1 = [NaN; diff(lnNMKT1)];
    okrows = 4:Tk;   % the two-step lag construction needs t>=4 to have both lags populated
    resid0 = max(abs(sum(T10_0(okrows,:),2) - dlnNMKTactual0(okrows)));
    resid1 = max(abs(sum(T10_1(okrows,:),2) - dlnNMKTactual1(okrows)));
    frep('   closure (sum of 10 terms == diff(log(AU_N_MKT))), rows Q4..Q%d: control %.3e, shocked %.3e : %s\n', Tk, resid0, resid1, string(max(resid0,resid1) < 1e-10));
    T10bad = T10_1; T10bad(:,6) = 0; residbad = max(abs(sum(T10bad(okrows,:),2) - dlnNMKTactual1(okrows)));
    frep('   negative control (growth-neutrality term zeroed): residual %.3e (must exceed 1e-6): %s\n', residbad, string(residbad > 1e-6));
    contribC = T10_1(okrows,:) - T10_0(okrows,:);
    tnames = {'ECM','AR-L1','AR-L2','AR-L3','pe_n_o','GN-corr','n_hat_w*pe_n_hat','n_ygap_sr*YHAT_NM_DEM','n_dy*dlogYER','res'};
    for q = Qgrid(Qgrid<=Tk & Qgrid>=4)
        row = q - okrows(1) + 1;
        frep('   Q%-4d ', q); frep('%+9.2e ', contribC(row,:)); frep('sum=%.6f actual=%.6f\n', sum(contribC(row,:)), dlnNMKTactual1(q)-dlnNMKTactual0(q));
    end
    frep('   term order: %s\n', strjoin(tnames, ' | '));

    % ---- (d) N_HAT's legs ----
    frep('\n-- (d) AU_N_HAT''s 5 additive legs (consumption_joint.mod:2520) --\n');
    rho_nh = Pget('au_n_hat_rho'); nlive = Pget('au_nlive'); nmktw = Pget('au_n_mkt_w'); nhy = Pget('au_n_hat_y'); nrw = Pget('au_n_rw'); nhp = Pget('au_n_hat_pop');
    T5_0 = ld1_nhat_terms(s0, rs, rho_nh, nlive, nmktw, nhy, nrw, nhp);
    T5_1 = ld1_nhat_terms(s1, rs, rho_nh, nlive, nmktw, nhy, nrw, nhp);
    NHATactual0 = g0('AU_N_HAT'); NHATactual1 = g1('AU_N_HAT');
    resid0 = max(abs(sum(T5_0(2:end,:),2) - NHATactual0(2:end))); resid1 = max(abs(sum(T5_1(2:end,:),2) - NHATactual1(2:end)));
    frep('   closure (sum of 5 legs == AU_N_HAT), rows Q2..Q%d: control %.3e, shocked %.3e : %s\n', Tk, resid0, resid1, string(max(resid0,resid1) < 1e-10));
    T5bad = T5_1; T5bad(:,3) = 0; residbad = max(abs(sum(T5bad(2:end,:),2) - NHATactual1(2:end)));
    frep('   negative control (real-wage leg zeroed): residual %.3e (must exceed 1e-6): %s\n', residbad, string(residbad > 1e-6));
    contribD = T5_1(2:end,:) - T5_0(2:end,:);
    for q = Qgrid(Qgrid<=Tk & Qgrid>=2)
        row = q-1;
        frep('   Q%-4d rho*lag=%+9.6f  Y_GAP-leg=%+9.6f  RW_L-leg=%+9.6f  pop-leg=%+9.6f  res=%+9.6f  sum=%+9.6f actual=%+9.6f\n', ...
             q, contribD(row,1), contribD(row,2), contribD(row,3), contribD(row,4), contribD(row,5), sum(contribD(row,:)), NHATactual1(q)-NHATactual0(q));
    end

    % ---- (e1) dev(log YER) into its components ----
    frep('\n-- (e1) 100*dlog(AU_YER) Sato-Vartia exact split into its expenditure components (consumption_joint.mod:3159; -AU_M is a SIGNED term) --\n');
    ecomp = {'AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_X','AU_M','AU_G','AU_IG','AU_IV_L','AU_REST_DEM','res_AU_YER','AU_C_RDEV'};
    sgn    = [1 1 1 1 1 -1 1 1 1 1 1 1];
    misse = ecomp(~(ismember(ecomp, s0.name) & ismember(ecomp, s1.name)));
    assert(isempty(misse), 'ld1_t0_probe: (e1) component(s) not in the R0 backward dseries: %s', strjoin(misse, ','));
    % ⚠ built by HORZCAT, not a pre-sized zeros(numel(rs),...) matrix -- see (b)'s note on why.
    E0 = []; E1 = [];
    for i=1:numel(ecomp), E0 = [E0, sgn(i)*g0(ecomp{i})]; E1 = [E1, sgn(i)*g1(ecomp{i})]; end %#ok<AGROW>
    Y0 = sum(E0,2); Y1 = sum(E1,2); YERactual0 = g0('AU_YER'); YERactual1 = g1('AU_YER');
    resid0 = max(abs(Y0-YERactual0)); resid1 = max(abs(Y1-YERactual1));
    frep('   closure (AU_YER == signed sum of components): control %.3e, shocked %.3e : %s\n', resid0, resid1, string(max(resid0,resid1) < 1e-10));
    We = ld1_sv_weights_signed(E0, E1, Y0, Y1);
    dlogEi = sign(E0).*(log(abs(E1)) - log(abs(E0))); dlogY = log(Y1)-log(Y0);
    contribsE = We .* dlogEi;
    sumcheck = max(abs(sum(contribsE,2) - dlogY));
    frep('   Sato-Vartia closure (signed): %.3e : %s\n', sumcheck, string(sumcheck < 1e-10));
    Wbad2 = ones(size(We))/size(We,2); residbad2 = max(abs(sum(Wbad2.*dlogEi,2) - dlogY));
    frep('   negative control (equal weights): closure error %.3e (must exceed 1e-6): %s\n', residbad2, string(residbad2 > 1e-6));
    for q = Qgrid(Qgrid<=Tk)
        frep('   Q%-4d 100*dlogYER=%+9.4f  ', q, 100*dlogY(q)); frep('%+8.4f ', 100*contribsE(q,:)); frep('\n');
    end
    frep('   component order: %s\n', strjoin(ecomp, ' | '));

    % ---- (e2) dev(YSTAR_L) into ELS and K legs, K leg into KB_NM/mining-KB/KH ----
    frep('\n-- (e2) dev(AU_YSTAR_L) Shapley (symmetric two-order average) split into AU_ELS_L leg and AU_K leg (consumption_joint.mod:2971 CES), then AU_K leg Sato-Vartia split into AU_KB_NM / mining-KB (AU_KB-AU_KB_NM) / AU_KH --\n');
    sigma = Pget('au_ces_sigma'); alpha = Pget('au_ces_alpha'); gamma_l = Pget('au_ces_gamma_l');
    ELS0 = g0('AU_ELS_L'); ELS1 = g1('AU_ELS_L'); K0v = g0('AU_K'); K1v = g1('AU_K'); logK0 = log(K0v); logK1 = log(K1v);
    Yctr = ld1_cesfn(ELS0, logK0, sigma, alpha, gamma_l); Yshk = ld1_cesfn(ELS1, logK1, sigma, alpha, gamma_l);
    YSTARactual0 = g0('AU_YSTAR_L'); YSTARactual1 = g1('AU_YSTAR_L');
    resid0 = max(abs(Yctr - YSTARactual0)); resid1 = max(abs(Yshk - YSTARactual1));
    frep('   CES closure (control %.3e, shocked %.3e): %s\n', resid0, resid1, string(max(resid0,resid1) < 1e-10));
    ELS1K0 = ld1_cesfn(ELS1,logK0,sigma,alpha,gamma_l); ELS0K0 = ld1_cesfn(ELS0,logK0,sigma,alpha,gamma_l);
    ELS1K1 = ld1_cesfn(ELS1,logK1,sigma,alpha,gamma_l); ELS0K1 = ld1_cesfn(ELS0,logK1,sigma,alpha,gamma_l);
    contribELS = 0.5*(ELS1K0-ELS0K0) + 0.5*(ELS1K1-ELS0K1);
    contribK   = 0.5*(ELS0K1-ELS0K0) + 0.5*(ELS1K1-ELS1K0);
    dYSTAR = Yshk - Yctr;
    sumcheck = max(abs(contribELS + contribK - dYSTAR));
    frep('   Shapley closure (contrib(ELS)+contrib(K) == dev(YSTAR_L)): %.3e : %s\n', sumcheck, string(sumcheck < 1e-10));
    orderdiff = max(abs((ELS1K0-ELS0K0) - (ELS1K1-ELS0K1)));
    frep('   negative control (order-dependence: ELS leg valued at K0 vs at K1, single non-symmetric orderings) max|diff| = %.3e (must exceed 1e-6, i.e. the two orderings genuinely differ, which is WHY the symmetric average is used): %s\n', orderdiff, string(orderdiff > 1e-6));
    KBNM0 = g0('AU_KB_NM'); KBNM1 = g1('AU_KB_NM'); KB0 = g0('AU_KB'); KB1 = g1('AU_KB'); KH0 = g0('AU_KH'); KH1 = g1('AU_KH');
    KBM0 = KB0 - KBNM0; KBM1 = KB1 - KBNM1;   % mining KB, DERIVED (no separate compiled state; AU_KB accumulates IB_M+IB_NM, AU_KB_NM accumulates IB_NM alone)
    Kc0 = [KBNM0 KBM0 KH0]; Kc1 = [KBNM1 KBM1 KH1];
    Ksum0 = sum(Kc0,2); Ksum1 = sum(Kc1,2);
    residK0 = max(abs(Ksum0-K0v)); residK1 = max(abs(Ksum1-K1v));
    frep('   K = KB_NM + (KB-KB_NM) + KH closure: control %.3e, shocked %.3e : %s\n', residK0, residK1, string(max(residK0,residK1) < 1e-10));
    Wk = ld1_sv_weights(Kc0, Kc1, Ksum0, Ksum1);
    subcontribK = contribK .* Wk;   % attributes the SCALAR K-leg total by each sub-leg's exact Sato-Vartia share of dlog(K)
    sumcheckK = max(abs(sum(subcontribK,2) - contribK));
    frep('   K-leg sub-split closure (sum of KB_NM/mining-KB/KH sub-contributions == contrib(K)): %.3e : %s\n', sumcheckK, string(sumcheckK < 1e-10));
    Wkbad = ones(size(Wk))/3; subcontribKbad = contribK.*Wkbad; sumcheckKbad = max(abs(sum(subcontribKbad,2)-contribK));
    frep('   negative control (equal 1/3 weights instead of Sato-Vartia): closure error %.3e (must exceed 1e-6): %s\n', sumcheckKbad, string(sumcheckKbad > 1e-6));
    for q = Qgrid(Qgrid<=Tk)
        frep('   Q%-4d dev(YSTAR_L)=%+9.6f  ELS-leg=%+9.6f  K-leg=%+9.6f  [KB_NM=%+9.6f mining-KB=%+9.6f KH=%+9.6f]\n', ...
             q, dYSTAR(q), contribELS(q), contribK(q), subcontribK(q,1), subcontribK(q,2), subcontribK(q,3));
    end
    kshare200 = abs(contribK(200))/max(abs(dYSTAR(200)), eps);
    frep('   K-leg share of dev(YSTAR_L) @Q200 = %.4f (S7 fires only if >= 0.50)\n', kshare200);

    % ---- (f) the Taylor legs ----
    frep('\n-- (f) AU_I_GAP''s 4 additive Taylor legs (consumption_joint.mod:2214) --\n');
    rhoT = Pget('au_taylor_rho'); pirT = Pget('au_taylor_pi_r'); urT = Pget('au_taylor_u_r');
    IGAP0 = g0('AU_I_GAP'); IGAP1 = g1('AU_I_GAP'); PIGAP0=g0('AU_PI_GAP'); PIGAP1=g1('AU_PI_GAP'); UGAP0=g0('AU_U_GAP'); UGAP1=g1('AU_U_GAP');
    resI0 = g0('res_AU_I_GAP'); resI1 = g1('res_AU_I_GAP');
    IGAPlag0 = [NaN; IGAP0(1:end-1)]; PIGAPlag0 = [NaN; PIGAP0(1:end-1)]; UGAPlag0 = [NaN; UGAP0(1:end-1)];
    IGAPlag1 = [NaN; IGAP1(1:end-1)]; PIGAPlag1 = [NaN; PIGAP1(1:end-1)]; UGAPlag1 = [NaN; UGAP1(1:end-1)];
    recon0f = rhoT*IGAPlag0 + pirT*PIGAPlag0 + urT*UGAPlag0 + resI0;
    recon1f = rhoT*IGAPlag1 + pirT*PIGAPlag1 + urT*UGAPlag1 + resI1;
    resid0 = max(abs(recon0f(2:end)-IGAP0(2:end))); resid1 = max(abs(recon1f(2:end)-IGAP1(2:end)));
    frep('   closure (control %.3e, shocked %.3e): %s\n', resid0, resid1, string(max(resid0,resid1) < 1e-10));
    reconbadf = rhoT*IGAPlag1 + pirT*PIGAPlag1 + urT*zeros(size(UGAPlag1)) + resI1;
    residbadf = max(abs(reconbadf(2:end)-IGAP1(2:end)));
    frep('   negative control (U_GAP leg zeroed): residual %.3e (must exceed 1e-6): %s\n', residbadf, string(residbadf > 1e-6));
    legrho = rhoT*(IGAPlag1-IGAPlag0); legpi = pirT*(PIGAPlag1-PIGAPlag0); legu = urT*(UGAPlag1-UGAPlag0); legres = resI1-resI0;
    for q = Qgrid(Qgrid<=Tk & Qgrid>=2)
        frep('   Q%-4d dI_GAP=%+9.6f  rho-leg=%+9.6f  pi-leg=%+9.6f  u-leg=%+9.6f  res-leg=%+9.6f\n', ...
             q, IGAP1(q)-IGAP0(q), legrho(q), legpi(q), legu(q), legres(q));
    end
end

% ============================================================================ READINGS: CONV-L / RETURN / NONSTAT (on the primary R0 arm)
frep('\n================================================================================\nREADINGS (spec sec3): CONV-L, RETURN, NONSTAT on the AU_U_GAP deviation path\n');
if ~isempty(dsrc)
    D = R0res.(dsrc); dU = ld1_dev_of(D.s1, D.s0, 'AU_U_GAP', 'none', D.rs); Tk = D.T;
    if Tk >= 520
        u520 = dU(520); u400 = dU(400);
        convL = abs(u520-u400) < 0.05 && abs(u520) >= 0.02;
        retn = abs(u520) < 0.25*max(abs(dU));
        frep('  u520=%+.6f u400=%+.6f |u520-u400|=%.3e : CONV-L=%s RETURN=%s\n', u520, u400, abs(u520-u400), string(convL), string(retn));
    else
        frep('  T=%d < 520: CONV-L/RETURN need the R0-520 arm -- SKIPPED (LD1_ARMS)\n', Tk);
    end
else
    frep('  SKIPPED: no R0 arm selected\n');
end

% ============================================================================ SWITCH TABLE S1-S6 (R0, in-session M_.params only)
frep('\n================================================================================\nSWITCH TABLE S1-S6 (R0, in-session M_.params only; restored to the ORIGINAL compiled vector before every switch)\n');
SWT = ~isempty(dsrc); Tsw = 0;
if SWT, Tsw = R0res.(dsrc).T; end
SWITCHES = {'S1','au_nlive',0; 'S2a','au_chi_cit_gdp',0; 'S2b','au_chi_roy_gdp',0; 'S3','au_theta_rer_com',0; ...
            'S4','au_n_ygap_sr',0; 'S5','au_taylor_u_r',0; 'S6','au_ibm_cf_load',0};
if ~SWT
    frep('  SKIPPED: no R0 arm selected (LD1_ARMS)\n');
else
    baseU = ld1_dev_of(R0res.(dsrc).s1, R0res.(dsrc).s0, 'AU_U_GAP', 'none', R0res.(dsrc).rs);
    frep('  BASELINE |dU| @Q200 = %.6f, @Q%d = %.6f\n', abs(baseU(200)), Tsw, abs(baseU(min(Tsw,numel(baseU)))));
    for k = 1:size(SWITCHES,1)
        lab = SWITCHES{k,1}; pname = SWITCHES{k,2}; pval = SWITCHES{k,3};
        M_.params = M0; ix = Pidx(pname); assert(~isempty(ix), 'ld1_t0_probe: %s not a compiled parameter (%s)', pname, lab);
        oldv = M_.params(ix); M_.params(ix) = pval;
        [s0sw, s1sw] = ld1_run_R0(Tsw, pshk, 'res_AU_PCOM_BAR');
        [~,~,~,lastBsw] = auspac_baseline(Tsw); rssw = (lastBsw+1):(lastBsw+Tsw);
        dUsw = ld1_dev_of(s1sw, s0sw, 'AU_U_GAP', 'none', rssw);
        cut200 = 1 - abs(dUsw(200))/max(abs(baseU(200)),eps); cutT = 1 - abs(dUsw(Tsw))/max(abs(baseU(Tsw)),eps);
        frep('  %-4s %-20s %.6f -> %.6f : |dU|@Q200 %.6f (cut %+.1f%%) | |dU|@Q%d %.6f (cut %+.1f%%) : CARRIER=%s\n', ...
             lab, pname, oldv, pval, abs(dUsw(200)), 100*cut200, Tsw, abs(dUsw(Tsw)), 100*cutT, string(cut200>=0.70 && cutT>=0.70));
    end
    M_.params = M0;   % restore before S7/K5
    % S7: conditional, only if decomposition (e2)'s K-leg share >= 50% at Q200 -- NOT EXECUTED in this build/smoke
    % (it requires a SCRATCH CLONE of auspac/model with AU_KB's accumulation law edited to exclude AU_IB_M, a
    % MODEL EDIT the hard constraints forbid on the real tree; see the report's closing note).
    frep('  S7 (scratch clone, IB_M out of AU_KB): CONDITIONAL on (e2)''s K-leg share >= 50%% -- see decomposition (e2) above; NOT EXECUTED here (would require a scratch-cloned auspac/model, a model edit, out of this Tier-0 script''s scope).\n');
    % K5: a null switch (S1 re-set to its OWN value) leaves dU unchanged
    M_.params = M0; ix = Pidx('au_nlive'); M_.params(ix) = M0(ix);
    [s0n, s1n] = ld1_run_R0(Tsw, pshk, 'res_AU_PCOM_BAR');
    [~,~,~,lastBn] = auspac_baseline(Tsw); rsn = (lastBn+1):(lastBn+Tsw);
    dUn = ld1_dev_of(s1n, s0n, 'AU_U_GAP', 'none', rsn);
    diffK5 = max(abs(dUn - baseU));
    frep('  K5 (null switch: au_nlive reset to itself): max|dU_null - dU_baseline| = %.3e (must be ~0): %s\n', diffK5, string(diffK5 < 1e-10));
    M_.params = M0;
end

% ============================================================================ K1: MCE reproduces the §0 measurement
frep('\n================================================================================\nK1: MCE reproduces the §0 measurement (dU -1.0208e-2 @Q50, -6.2966e-2 @Q190; IB_NM dev @Q190 4.9477e-2) to 1e-6\n');
frep('  ⚠ IB_NM''s quarter is NOT stated in SPEC_LD1.md sec3''s K1 line; Q190 is CHOSEN here (same quarter as the second dU\n');
frep('  reading immediately preceding it in that line) and disclosed rather than guessed silently -- if the intended quarter\n');
frep('  differs, this control''s pass/fail on IB_NM should be re-read against the CORRECT quarter, not this script''s choice.\n');
MCEres = struct();
if runsel('MCE-200')
    try
        S200 = pf_exhibit_setup(200);
        [ooC, dC] = pf_solve_ramp(200, S200.a, S200.fullb);
        [ooP, dP] = ld1_solve_permanent(200, S200.a, S200.fullb, S200.xnames, ooC, pshk);
        okrel = dC.relres < 1e-10 && dP.relres < 1e-10;
        frep('  relres: control=%.3e permanent=%.3e (both<1e-10) : %s\n', dC.relres, dP.relres, string(okrel));
        if okrel
            iU = find(strcmp(M_.endo_names,'AU_U_GAP'),1); iIBNM = find(strcmp(M_.endo_names,'AU_IB_NM'),1);
            dUmce = ooP.endo_simul(iU, S200.mlP+(1:200)) - ooC.endo_simul(iU, S200.mlP+(1:200));
            dIBNMmce = ooP.endo_simul(iIBNM, S200.mlP+(1:200)) - ooC.endo_simul(iIBNM, S200.mlP+(1:200));
            pinU50 = -1.0208e-2; pinU190 = -6.2966e-2; pinIBNM190 = 4.9477e-2;
            okK1 = abs(dUmce(50)-pinU50) < 1e-6 && abs(dUmce(190)-pinU190) < 1e-6 && abs(dIBNMmce(190)-pinIBNM190) < 1e-6;
            frep('  dU@Q50=%+.7f (pin %+.7f) dU@Q190=%+.7f (pin %+.7f) dIB_NM@Q190=%+.7f (pin %+.7f) : %s\n', ...
                 dUmce(50), pinU50, dUmce(190), pinU190, dIBNMmce(190), pinIBNM190, string(okK1));
            if ~okK1, frep('  K1 CONTROL FAILED -- STOP per spec sec3\n'); end
            MCEres.M200 = struct('ooC', ooC, 'ooP', ooP, 'S', S200);
        else
            frep('  K1: VOID -- relres wall not met\n');
        end
    catch ME
        frep('  MCE-200: ABORTED -- %s\n', getReport(ME, 'basic', 'hyperlinks', 'off'));
    end
else
    frep('  SKIPPED: MCE-200 not selected (LD1_ARMS)\n');
end

% ============================================================================ ARM: MCE-200 / MCE-260 full output table
for lab = {'MCE-200','MCE-260'}
    id = lab{1}; Tm = str2double(id(5:end));
    frep('\n================================================================================\nARM %s: MCE (pf_exhibit_setup/pf_solve_ramp + a Tier-0 reimplementation of w3e_horizon_probe.m''s w3e_solve_permanent), T=%d\n', id, Tm);
    if ~runsel(id), frep('  SKIPPED (LD1_ARMS)\n'); continue, end
    try
        if Tm == 200 && isfield(MCEres,'M200')
            ooC = MCEres.M200.ooC; ooP = MCEres.M200.ooP; S = MCEres.M200.S;
        elseif Tm == 200
            S = pf_exhibit_setup(200); [ooC,~] = pf_solve_ramp(200, S.a, S.fullb); [ooP,~] = ld1_solve_permanent(200, S.a, S.fullb, S.xnames, ooC, pshk);
        else % 260, SAME PESTAR as the T=200 setup (H-b construction)
            if ~isfield(MCEres,'M200')
                S200x = pf_exhibit_setup(200); [ooC200,~] = pf_solve_ramp(200, S200x.a, S200x.fullb); MCEres.M200 = struct('S', S200x, 'ooC', ooC200);
            end
            S = MCEres.M200.S;
            [ooC,~] = pf_solve_ramp(260, S.a, S.fullb);
            [ooP,~] = ld1_solve_permanent(260, S.a, S.fullb, S.xnames, ooC, pshk);
        end
        frep('  %-10s', 'object'); for q = Qgrid(Qgrid<=Tm), frep(' %10s', sprintf('Q%d', q)); end, frep('\n');
        for o = 1:size(OBJ,1)
            nm = OBJ{o,1}; ix = find(strcmp(M_.endo_names, nm), 1);
            if isempty(ix), frep('  %-10s  ABSENT from the compiled model\n', nm); continue, end
            v1 = ooP.endo_simul(ix, S.mlP+(1:Tm)); v0 = ooC.endo_simul(ix, S.mlP+(1:Tm));
            d = ld1_bridge(v1-v0, OBJ{o,3}, v1, v0);
            frep('  %-10s', [nm ' (' OBJ{o,2} ')']); for q = Qgrid(Qgrid<=Tm), frep(' %+10.6f', d(q)); end, frep('\n');
        end
    catch ME
        frep('  %s: ABORTED (VOID) -- %s\n', id, getReport(ME, 'basic', 'hyperlinks', 'off'));
    end
end

% ============================================================================ ARM: HY-200 (report only)
frep('\n================================================================================\nARM HY-200: hybrid regime, REPORT ONLY (lr_probe.m''s own embedded HY block, auspac/probes/lr_probe.m:290-360)\n');
if ~runsel('HY-200')
    frep('  SKIPPED (LD1_ARMS)\n');
else
    try
        dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
        M_.params = M0;
        options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
        Th = 200;
        [initH, innov0H, exonH, lastH] = auspac_baseline(Th);
        enames = M_.endo_names; xnamesB = M_.exo_names;
        ishkH = find(strcmp(exonH, 'res_AU_I_GAP'));
        BinitH = zeros(numel(enames), M_.maximum_lag);
        for i = 1:numel(enames), BinitH(i,:) = initH{enames{i}}(lastH-M_.maximum_lag+1:lastH).data; end
        XallH = zeros(Th, numel(xnamesB));
        for j = 1:numel(xnamesB), XallH(:,j) = innov0H{xnamesB{j}}.data; end
        bHyb = build_joint_mce(struct('mode', 'hybrid', 'fin', true));
        frep('  HY MODEL BUILT HERE: mode=%s fin.on=%d\n', bHyb.mode, bHyb.fin.on);
        dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
        options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
        a0h = pf_map_auspac(enames, xnamesB, initH, lastH, BinitH, XallH, ishkH, 0.25);
        opt = struct('tolmode', 'relative', 'auxinit', true);
        [oo0h, d0h] = pf_solve_ramp(Th, a0h, opt);
        okH = ~isfield(d0h, 'rampfail') && d0h.ok && d0h.relres < 1e-10;
        frep('  HY NO-SHOCK REFERENCE: ok %d relres %.3e : %s\n', d0h.ok, d0h.relres, string(okH));
        if okH
            a_arm = a0h; a_arm.ishk = find(strcmp(xnamesB, 'res_AU_PCOM_BAR'));
            assert(~isempty(a_arm.ishk) && a0h.x2p(a_arm.ishk) > 0, 'ld1_t0_probe: res_AU_PCOM_BAR not mapped into the HY model');
            a_arm.shock = pshk; a_arm.shape = [1; zeros(Th-1,1)];
            b1 = opt; b1.shock = true; b1.guess = oo0h.endo_simul; b1.pereq = 0;
            [oo1, d1] = pf_solve_pereq(Th, a_arm, b1); route = 'pf_solve_pereq(seeded)';
            if ~(any(strcmp(d1.pereq_mode, {'CONVERGED','STALLED'})) && isfinite(d1.relres) && d1.relres < 1e-10)
                b2 = opt; b2.shock = true;
                [oo1b, d1b] = pf_solve_ramp(Th, a_arm, b2);
                if ~isfield(d1b,'rampfail') && d1b.ok && isfinite(d1b.relres) && d1b.relres < 1e-10
                    oo1 = oo1b; d1 = d1b; route = 'FALLBACK-RAMP';
                else
                    error('ld1_t0_probe: HY-200 REFUSED (seeded pereq %s relres %.2e; ramp relres %.2e)', d1.pereq_mode, d1.relres, d1b.relres);
                end
            end
            frep('  HY SHOCKED SOLVE: route=%s relres=%.3e\n', route, d1.relres);
            frep('  %-10s', 'object'); for q = Qgrid(Qgrid<=Th), frep(' %10s', sprintf('Q%d', q)); end, frep('\n');
            for o = 1:size(OBJ,1)
                nm = OBJ{o,1}; ix = find(strcmp(M_.endo_names, nm), 1);
                if isempty(ix), frep('  %-10s  ABSENT from the compiled HY model\n', nm); continue, end
                v1 = oo1.endo_simul(ix, a0h.mlP+(1:Th)); v0 = oo0h.endo_simul(ix, a0h.mlP+(1:Th));
                d = ld1_bridge(v1-v0, OBJ{o,3}, v1, v0);
                frep('  %-10s', [nm ' (' OBJ{o,2} ')']); for q = Qgrid(Qgrid<=Th), frep(' %+10.6f', d(q)); end, frep('\n');
            end
        else
            frep('  HY-200: VOID -- no-shock reference did not converge\n');
        end
    catch ME
        frep('  HY-200: ABORTED (VOID, report only -- not a STOP) -- %s\n', getReport(ME, 'basic', 'hyperlinks', 'off'));
    end
end

% ============================================================================ P3: MCE vs R0 at Q190
frep('\n================================================================================\nP3: MCE and R0 agree in sign at Q190 within x2, else MCE terminal excess\n');
if runsel('MCE-200') && ~isempty(dsrc) && isfield(MCEres,'M200')
    iU = find(strcmp(M_.endo_names,'AU_U_GAP'),1);
    S = MCEres.M200.S; ooC = MCEres.M200.ooC; ooP = MCEres.M200.ooP;
    dUmce190 = ooP.endo_simul(iU, S.mlP+190) - ooC.endo_simul(iU, S.mlP+190);
    D = R0res.(dsrc); dUr0path = ld1_dev_of(D.s1, D.s0, 'AU_U_GAP', 'none', D.rs); dUr0190 = dUr0path(190);
    samesign = sign(dUmce190) == sign(dUr0190);
    ratio = abs(dUmce190)/max(abs(dUr0190),eps);
    frep('  R0 dU@Q190=%+.6f  MCE dU@Q190=%+.6f  same sign=%s  |MCE|/|R0|=%.3f (P3 needs <=2, else >2 => MCE terminal excess)\n', ...
         dUr0190, dUmce190, string(samesign), ratio);
else
    frep('  SKIPPED: needs both an R0 arm and MCE-200 (LD1_ARMS)\n');
end

% ============================================================================ P5 / PRODUCTION COMPARATOR
frep('\n================================================================================\nP5 / PRODUCTION COMPARATOR: eps_tot_perm u_gap / i_gap (auspac/parity/biphasic_legs.csv, grepped, NEVER typed)\n');
bfile = fullfile(root, 'parity', 'biphasic_legs.csv');
if isfile(bfile)
    btxt = fileread(bfile);
    lines = strsplit(btxt, '\n');
    hdr = strsplit(lines{1}, ',');
    icert = find(strcmp(hdr,'cert'),1); icertq = find(strcmp(hdr,'cert_q'),1); ihump = find(strcmp(hdr,'auspac_hump'),1); ihumpq = find(strcmp(hdr,'auspac_hump_q'),1);
    for tgt = {'unemployment_gap_pp','policy_rate_ann_pp'}
        row = find(startsWith(lines, ['eps_tot_perm,' tgt{1} ',']), 1);
        if isempty(row), frep('  %s: row not found in biphasic_legs.csv\n', tgt{1}); continue, end
        f = strsplit(lines{row}, ',');
        atq = strcmp(f{icertq},'200') || strcmp(f{icertq},'399');
        frep('  %-22s cert(production)=%s @Q%s | auspac_hump=%s @Q%s [%s]\n', tgt{1}, f{icert}, f{icertq}, f{ihump}, f{ihumpq}, ...
             ld1_ternary(atq, 'AT Q200/Q399', 'NOTE: not exactly Q200/Q399, printed as found -- see CLAUDE.md evidence discipline'));
    end
    if ~isempty(dsrc)
        D = R0res.(dsrc); dU200path = ld1_dev_of(D.s1, D.s0, 'AU_U_GAP', 'none', D.rs); dU200 = dU200path(200);
        dI200path = ld1_dev_of(D.s1, D.s0, 'AU_I_GAP', 'x4', D.rs); dI200 = dI200path(200);
        frep('  THIS PROBE (log(1.10) shock, R0 %s): u_gap dev@Q200=%+.6f  policy_rate_ann_pp dev@Q200=%+.6f\n', strrep(dsrc,'_','-'), dU200, dI200);
        frep('  ⚠ SIZE MISMATCH DISCLOSED: this probe''s shock is log(1.10)=%.6f, the certificate''s is %.6f (impulse=%.1f literal) --\n', pshk, IMPK0, IMPK0);
        frep('  the two numbers above are NOT rescaled to compare directly; K0 (above) is the size-matched comparison.\n');
    end
else
    frep('  production comparator: NOT AVAILABLE without a REGIME=0 run (biphasic_legs.csv not found at %s)\n', bfile);
end

frep('\nld1_t0_probe: DONE (%.0f s)\n', toc(t0));
fprintf('ld1_t0_probe -> %s\n', out);

% ============================================================================================================
% LOCAL FUNCTIONS (script-local, ALL at the end per MATLAB's script-function rule; explicit args, no closure
% over script variables, no isfield-on-dseries, no chained f(x)(idx) indexing).
% ============================================================================================================

function [s0, sArm] = ld1_run_R0(T, pshk, ipc_name)
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
s0 = simul_backward_model(initB, T, innov0B);
ii = find(strcmp(exonB, ipc_name), 1);
assert(~isempty(ii), 'ld1_t0_probe: %s not in the backward exogenous set', ipc_name);
X1 = innov0B.data; X1(1, ii) = X1(1, ii) + pshk;
sArm = simul_backward_model(initB, T, dseries(X1, lastB + 1, exonB));
end

function d = ld1_dev_of(s1, s0, name, bridge, rs)
v1 = s1{name}(rs).data; v0 = s0{name}(rs).data;
d = ld1_bridge(v1 - v0, bridge, v1, v0);
end

function d = ld1_bridge(raw, bridge, v1, v0) %#ok<INUSD>
switch bridge
  case 'none',    d = raw;
  case 'frac100', d = 100*raw;
  case 'x4',      d = 4*raw;
  otherwise, error('ld1_t0_probe: unknown bridge %s', bridge);
end
end

function [ooP, dP] = ld1_solve_permanent(T, a, bfull, xnames, ooC, pshk)
% BYTE-IDENTICAL in structure to w3e_horizon_probe.m's w3e_solve_permanent (that file's own local
% function, file-private and therefore not callable from here) EXCEPT the shock size is the caller's
% pshk rather than a hardcoded log(1.10) -- here it always IS log(1.10) (ld1_t0_probe's pshk), so the
% two are numerically identical; kept as an explicit argument so the size is never re-typed twice.
ipc = find(strcmp(xnames, 'res_AU_PCOM_BAR'));
if isempty(ipc)
    error('ld1_solve_permanent: res_AU_PCOM_BAR not found in xnames');
end
aP = a; aP.Xall(1, ipc) = aP.Xall(1, ipc) + pshk;
bP = bfull; bP.guess = ooC.endo_simul;
[ooP, dP] = pf_solve_auspac(T, aP, bP);
end

function T10 = ld1_nmkt_terms(s, rs, ecmn, L1, L2, L3, gnc, nhw, nygs, ndy)
% AU_N_MKT's own growth equation (consumption_joint.mod:2502), decomposed into its 10 additive terms,
% evaluated on the PATH s (rs = the forward-quarter index into s). Two-step lags (diff(AU_N_O(-1)))
% are built with EXPLICIT intermediate variables, never chained indexing on a function call.
g = @(v) s{v}(rs).data;
NtargetFull = g('AU_N_TARGET'); Ntarget_lag = [NaN; NtargetFull(1:end-1)];
logNMKTfull = log(g('AU_N_MKT')); logNMKT_lag = [NaN; logNMKTfull(1:end-1)];
dlnNMKT_lag = g('AU_DLN_N1');   % AU_DLN_N1 == diff(log(AU_N_MKT(-1))) by its OWN identity (:2517)
DLN_N2 = g('AU_DLN_N2'); DLN_N2_lag = [NaN; DLN_N2(1:end-1)];
pe_n_o = g('pe_n_o'); pe_n_hat = g('pe_n_hat');
NO = g('AU_N_O');
dNO = [NaN; diff(NO)];                 % diff(AU_N_O)(t) = AU_N_O(t)-AU_N_O(t-1)
dNO_lag = [NaN; dNO(1:end-1)];          % diff(AU_N_O(-1))(t) = AU_N_O(t-1)-AU_N_O(t-2)
YHAT_NM_DEM = g('AU_YHAT_NM_DEM');
logYER = log(g('AU_YER')); dlogYER = [NaN; diff(logYER)];
resNMKT = g('res_AU_N_MKT');
t1 = ecmn*(Ntarget_lag - logNMKT_lag);
t2 = dlnNMKT_lag*L1;
t3 = DLN_N2*L2;
t4 = DLN_N2_lag*L3;
t5 = pe_n_o;
t6 = gnc*dNO_lag;
t7 = nhw*pe_n_hat;
t8 = nygs*YHAT_NM_DEM;
t9 = ndy*dlogYER;
t10 = resNMKT;
T10 = [t1 t2 t3 t4 t5 t6 t7 t8 t9 t10];
end

function T5 = ld1_nhat_terms(s, rs, rho_nh, nlive, nmktw, nhy, nrw, nhp)
% AU_N_HAT's own law (consumption_joint.mod:2520), decomposed into its 5 additive legs. Every lag is
% built via an EXPLICIT intermediate variable -- g('X')(1:end-1) (chained indexing on a function call)
% is NOT valid MATLAB syntax.
g = @(v) s{v}(rs).data;
NHATfull = g('AU_N_HAT'); NHAT_lag = [NaN; NHATfull(1:end-1)];
YGAPfull = g('AU_Y_GAP'); YGAP_lag = [NaN; YGAPfull(1:end-1)];
RWfull = g('AU_RW_L'); RW_lag = [NaN; RWfull(1:end-1)];
DPBfull = g('AU_DPOP_BAR'); DPB_lag = [NaN; DPBfull(1:end-1)];
resb = g('res_b_nhat');
t1 = rho_nh*NHAT_lag;
t2 = nlive*nmktw*nhy*YGAP_lag;
t3 = nlive*nmktw*nrw*RW_lag;
t4 = nhp*DPB_lag;
t5 = resb;
T5 = [t1 t2 t3 t4 t5];
end

function y = ld1_cesfn(ELS, logK, sigma, alpha, gamma_l)
y = ELS + gamma_l + sigma/(sigma-1)*log(alpha*exp((sigma-1)/sigma*(logK-ELS)) + 1-alpha);
end

function W = ld1_sv_weights(C0, C1, S0, S1)
% Sato-Vartia exact log-decomposition weights for an ADDITIVE identity S = sum_i C_i, ALL C_i, S > 0.
% w_i(t) = L(C_i1(t),C_i0(t)) / L(S1(t),S0(t)), L(a,b) = (a-b)/log(a/b) (a~=b), else a. sum_i w_i = 1
% EXACTLY at every t (a standard index-number identity), so sum_i w_i*dlog(C_i) = dlog(S) EXACTLY.
n = size(C0,1); k = size(C0,2); W = zeros(n,k);
Lden = ld1_logmean(S1, S0);
for i = 1:k
    W(:,i) = ld1_logmean(C1(:,i), C0(:,i)) ./ Lden;
end
end

function W = ld1_sv_weights_signed(C0, C1, S0, S1)
% Generalisation of ld1_sv_weights for SIGNED components (de Boer 2008's extension of the log-mean
% Divisia index to negative/positive terms): each C_i keeps a CONSTANT sign across (t), so L is taken
% on |C_i| and the weight carries that sign, still summing to 1 exactly.
n = size(C0,1); k = size(C0,2); W = zeros(n,k);
Lden = ld1_logmean(S1, S0);
for i = 1:k
    s = sign(C0(:,i)); s(s==0) = 1;
    W(:,i) = s .* ld1_logmean(abs(C1(:,i)), abs(C0(:,i))) ./ Lden;
end
end

function L = ld1_logmean(a, b)
L = zeros(size(a));
same = abs(a-b) < 1e-14*max(abs(a),abs(b))+1e-300;
L(same) = a(same);
L(~same) = (a(~same)-b(~same)) ./ (log(a(~same)) - log(b(~same)));
end

function s = ld1_ternary(c, a, b)
if c, s = a; else, s = b; end
end
