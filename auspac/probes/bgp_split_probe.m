% bgp_split_probe — §3B of NEW_SESSION_PROMPT (2026-08-31): do the two OPEN BGP-audit items
% (research/model_build/numerics_bgp/bgp_audit_2026-08-31/FINDINGS_BGP_TRENDS.md §2-cond-2 and its `AU_QNM_CYC` oddity)
% propagate into the SHIPPED PROJECTION (eff_regime='rba', trend=true), or are they
% HISTORY-ONLY? The audit measured HISTORY; §1.-221(9) and trap 27 forbid conflating a
% history constant with a projection rate, so the projection is measured here on its own.
%
% PRE-REGISTered PREDICTIONS (written 2026-08-31 BEFORE the first run; not edited after):
%   P1  late-window g(AU_PROD_TR) = g_EFF + g_LSUP - g_NSUP, each rate read back off the
%       projected exogenous paths (never typed). With g_EFF imposed at 0.175 and the
%       audit's g_LSUP~0.3747 / g_NSUP~0.4384, that is ~ +0.111 %/q — BELOW the RBA's
%       0.175 by the hours-per-head decline carried forward. Tol ±0.02 %/q on the identity.
%       KILL: if g(AU_PROD_TR) = 0.175 ± 0.02 instead, the split does NOT propagate and
%       the B1 projection concern is CLOSED as no-defect.
%   P2  late-window g(AU_QNM_CYC) = au_kappa_qk_m * (g_ibm_late - au_g_y/100)  (sum of
%       w_ttb = 1, AU_DLN_KM long-run gain = 1), and NEGATIVE: mining capex projects at
%       ~g_ELS = 0.0055 while the de-drift subtracts au_g_y/100 = 0.0075, so
%       ~ 0.51*(-0.0020) = -0.102 %/q. Tol: sign must match and magnitude within 50 %.
%       KILL: if |g(AU_QNM_CYC)| < 0.01 %/q the drift is HISTORY-ONLY and the prompt's
%       "plain defect" framing is WRONG for the projection.
%   P3  IDENTITY CONTROL: max |AU_PROD_TR - (AU_YSTAR_L - AU_NSTAR_L)| on the projection
%       must be machine zero (< 1e-10) — else the probe is reading the wrong objects.
%   NC1 INSTRUMENT CONTROL (must FIRE): the same drift detector on AU_QM_TREND must
%       return its deterministic ramp rate g_qm/100 (nonzero) — a detector that cannot
%       see a known trend proves nothing when it reports one.
%   NC2 INSTRUMENT CONTROL (must be EXACTLY 0): the detector on a non-TRENDS exogenous
%       (held at its terminal level by auspac_baseline's own construction) must return
%       exactly 0.000e+00.
%
% What this probe does NOT do: no model edit, no re-pin, no verdict on the FIX — the fix
% (if any) is a data-layer / specification judgment recorded for the principal (§3B).
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with parity/ on the path.
% Judge by bgp_split_probe_report.txt's final token, never the exit code (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'bgp_split_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'bgp_split_probe_report.txt');
fid    = fopen(report, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC BGP SPLIT PROBE — do the audit''s two OPEN items reach the SHIPPED projection?\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('predictions pre-registered in this file''s header before the first run.\n');
frep('baseline: eff_regime ''rba'' per §1.-221''s ruling; trend=true, res_carry ''none''\n\n');

assert(exist('M_','var') == 1, 'bgp_split_probe: run via run_bgp_split_probe (M_ missing)');
pval = @(nm) M_.params(strcmp(M_.param_names, nm));
au_g_y       = pval('au_g_y');        % percent/q (0.75)
au_kappa_qkm = pval('au_kappa_qk_m');
assert(isscalar(au_g_y) && isscalar(au_kappa_qkm), 'bgp_split_probe: auspac params missing');

% ---- the shipped baseline, step-down horizon (tot_parking's device, never assumed) ----
T = 0;
for cand = [400 300 240 160]
    try
        [init0, iv0, exon0, last0] = auspac_baseline(cand, ...
            struct('res_carry','none', 'trend', true, 'eff_regime', 'rba'));
        sim0 = simul_backward_model(init0, cand, iv0);
        T = cand; break
    catch
    end
end
if T == 0
    frep('the shipped trend-ON baseline does not solve at any probe horizon — itself a result.\n');
    frep('\nBGP SPLIT PROBE: VOID (baseline does not solve)\n');
    fclose(fid); type(report); return
end
prc = (last0+1):(last0+T);
frep('solves to Q%d; late window = last 40 quarters of the projection\n\n', T);

% sourcing pattern (bgp_probe §1.-80): a series comes from whichever of
% {simulation output, exogenous path} carries it
nms = sim0.name;
src = @(v) local_src(v, nms, sim0, iv0, prc);
lw  = @(x) mean(diff(x(end-40:end)));          % late-window drift, per quarter (log/level units)

PROD_TR = src('AU_PROD_TR'); YSTAR = src('AU_YSTAR_L'); NSTAR = src('AU_NSTAR_L');
QNMCYC  = src('AU_QNM_CYC'); QMTR  = src('AU_QM_TREND');
EFF     = src('AU_EFF_L');   LSUP  = src('AU_LSUP_L');  NSUP  = src('AU_NSUP_L');
IBM     = src('AU_IB_M');    ELS   = src('AU_ELS_L');

% ---- P3 identity control FIRST (if this fails nothing below means anything) ----
idres = max(abs(PROD_TR - (YSTAR - NSTAR)));
p3 = idres < 1e-10;
frep('P3 IDENTITY CONTROL: max |AU_PROD_TR - (AU_YSTAR_L - AU_NSTAR_L)| = %.3e (< 1e-10) : %s\n\n', ...
     idres, string(p3));

% ---- the rates, all read back, never typed ----
g_eff = lw(EFF); g_lsup = lw(LSUP); g_nsup = lw(NSUP); g_els = lw(ELS);
g_prodtr = lw(PROD_TR); g_ystar = lw(YSTAR); g_nstar = lw(NSTAR);
frep('THE PROJECTED RATES (late window, %%/q, read back off the paths):\n');
frep('  g(AU_EFF_L)    = %+.4f   (imposed RBA 0.175 — must read back exactly)\n', 100*g_eff);
frep('  g(AU_LSUP_L)   = %+.4f   (full-sample mean, hours)\n', 100*g_lsup);
frep('  g(AU_NSUP_L)   = %+.4f   (full-sample mean, heads)\n', 100*g_nsup);
frep('  g(AU_ELS_L)    = %+.4f   (effective labour = g_EFF + g_LSUP)\n', 100*g_els);
frep('  g(AU_YSTAR_L)  = %+.4f\n', 100*g_ystar);
frep('  g(AU_NSTAR_L)  = %+.4f\n', 100*g_nstar);
frep('  g(AU_PROD_TR)  = %+.4f   <-- trend productivity PER HEAD the price/wage system sees\n\n', 100*g_prodtr);

p1_pred = g_eff + g_lsup - g_nsup;
p1 = abs(g_prodtr - p1_pred) < 2e-4;
kill1 = abs(100*g_prodtr - 0.175) < 0.02;
frep('P1 g(AU_PROD_TR) vs g_EFF + g_LSUP - g_NSUP = %+.4f: within 0.02 %%/q : %s\n', 100*p1_pred, string(p1));
frep('   wedge to the RBA''s 0.175 = %+.4f %%/q (the hours-per-head decline, projected forever)\n', ...
     100*g_prodtr - 0.175);
frep('   KILL CLAUSE (g = 0.175 +- 0.02, split does not propagate): %s\n\n', string(kill1));

% ---- B2: the mining capacity cycle on the projection ----
dln_ibm = diff(log(IBM)); g_ibm = mean(dln_ibm(end-40:end));
g_qnmcyc = lw(QNMCYC);
p2_pred  = au_kappa_qkm * (g_ibm - au_g_y/100);
p2 = (sign(g_qnmcyc) == sign(p2_pred)) && abs(g_qnmcyc - p2_pred) < 0.5*abs(p2_pred);
kill2 = abs(100*g_qnmcyc) < 0.01;
frep('B2 THE MINING CAPACITY CYCLE (SS = 0 by declaration, mining.mod:327):\n');
frep('  g(dln AU_IB_M) late     = %+.4f %%/q   vs the de-drift constant au_g_y = %.4f\n', 100*g_ibm, au_g_y);
frep('  g(AU_QNM_CYC)  late     = %+.4f %%/q   (a CYCLE should drift at 0)\n', 100*g_qnmcyc);
frep('P2 predicted kappa*(g_ibm - g_y) = %+.4f %%/q: sign matches and within 50 %% : %s\n', ...
     100*p2_pred, string(p2));
frep('   KILL CLAUSE (|g| < 0.01 %%/q, drift is HISTORY-ONLY): %s\n\n', string(kill2));

% ---- instrument controls ----
g_qmtr = lw(QMTR);
nc1 = abs(g_qmtr) > 1e-6;
frep('NC1 detector on AU_QM_TREND (deterministic ramp, MUST FIRE): %+.4f %%/q, nonzero : %s\n', ...
     100*g_qmtr, string(nc1));
TRENDS = {'AU_NSUP_L','AU_LSUP_L','AU_EFF_L','AU_WDR_L','AU_QM_TREND','AU_REST_DEM'};
iflat = find(~ismember(exon0, TRENDS) & ~startsWith(exon0, 'res_'), 1);
flatname = exon0{iflat};
g_flat = lw(iv0.(flatname)(prc).data);
nc2 = (g_flat == 0);
frep('NC2 detector on held-flat exogenous ''%s'' (MUST be exactly 0): %.3e : %s\n\n', ...
     flatname, g_flat, string(nc2));

% C1b (BGP1, PREREG_BGP_COHERENCE.md): the 'sample' sensitivity mode must still derive the
% PRE-BGP1 full-sample g_NSUP -- the new nsup_mode='bgp' shipped path must not have touched
% the old derivation. 0.4485 %/q is the value this probe itself measured pre-BGP1.
[~, iv_s, ~, last_s] = auspac_baseline(40, struct('res_carry','none', 'trend', true, ...
    'eff_regime', 'rba', 'nsup_mode', 'sample'));
g_ns = mean(diff(iv_s.AU_NSUP_L((last_s+1):(last_s+40)).data));
c1b = abs(100*g_ns - 0.4485) < 5e-3;
frep('C1b nsup_mode=''sample'' derives the pre-BGP1 g_NSUP: %+.4f %%/q (0.4485 +- 0.005) : %s\n', ...
     100*g_ns, string(c1b));
frep('NOTE from BGP1 on, the header''s P1/P2 kill clauses describe the PRE-BGP1 diagnosis;\n');
frep('this probe now measures the SHIPPED (post-BGP1) projection. nsup_mode resolved by\n');
frep('auspac_baseline (BGP1 ruling).\n\n');

ok = p3 && nc1 && nc2 && c1b;
if ~ok
    frep('BGP SPLIT PROBE: CONTROLS FAILED — measurements above are NOT evidence\n');
else
    frep('BGP SPLIT PROBE: MEASURED (P1 %s, kill1 %s; P2 %s, kill2 %s; controls all held)\n', ...
         string(p1), string(kill1), string(p2), string(kill2));
end
fclose(fid); type(report);

function x = local_src(v, nms, sim0, iv0, prc)
    if ismember(v, nms)
        x = sim0.(v)(prc).data;
    else
        x = iv0.(v)(prc).data;
    end
    assert(all(isfinite(x)), 'bgp_split_probe: %s has non-finite projection values', v);
end
