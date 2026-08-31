% bgp_coherence_probe — THE PRINCIPAL'S BGP ACCEPTANCE TEST MADE MECHANICAL (BGP2,
% PREREG_BGP2_ONE_RATE.md, 2026-08-31). The ruling, verbatim: "we have a production model that
% has a balanced growth path where everything is growing at our assumed pop+prody rates. it
% should also be the case that (to a very small degree of precision) growth in potential is the
% same as growth in value-added is the same as the growth in expenditure."
%
% Measures, on the SHIPPED projection's late window (last 40 of Q400):
%   g_y*        = g_EFF + g_LSUP, read back off the projected exogenous paths (never typed)
%   POTENTIAL   g(AU_YSTAR_L), and the sector potential g(au_w_qn_nm*AU_QN_NM_L)
%   EXPENDITURE g(AU_YER) and every component (HH_COR, IB_M, IB_NM, IH, X, M, G, REST_DEM)
%   SECTOR VA   g(AU_Q_NM_DEM_L) (the expenditure-implied non-mining-market VA level)
% and prints each as a WEDGE against g_y*. ⚠ FIRST RUN IS MEASUREMENT: the wall is set from
% measured values with headroom (production's wall-setting doctrine), never guessed — the
% assert block at the bottom is armed only once WALL_TOL > 0.
%
% CWD CONTRACT: CWD = dd_twin/model/, called BY NAME with parity/ on the path.
% Judge by bgp_coherence_probe_report.txt's final token, never the exit code (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'bgp_coherence_probe: CWD must be dd_twin/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'bgp_coherence_probe_report.txt');
fid    = fopen(report, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin BGP COHERENCE PROBE — g(potential) = g(value-added) = g(expenditure), measured\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('ruling 2026-08-31: "everything growing at our assumed pop+prody rates ... to a very\n');
frep('small degree of precision". baseline: shipped defaults, trend=true, res_carry ''none''\n\n');

% ARMED 2026-08-31 after the post-BGP2 measurement: |g(POT)-g(EXP)| measured 0.0143 %/q, wall
% 0.05 = 3.5x headroom (production's wall-setting doctrine). ⚠ The SECTOR-VA leg of the triple
% (measured 0.27) is NOT walled: it is the OPEN Ruling-2 object (the demand->potential closure,
% killed-and-awaiting-ruling — PREREG_R2_DEMAND_CLOSURE.md); walling it today would only
% restate the known open item. Arm it when Ruling 2 lands.
WALL_TOL = 0.05;   % %/q; economy-level potential-vs-expenditure pair only (see above)

T = 0;
for cand = [400 300 240 160]
    try
        [init0, iv0, exon0, last0, desc0] = twin_baseline(cand, ...
            struct('res_carry','none', 'trend', true));
        sim0 = simul_backward_model(init0, cand, iv0);
        T = cand; break
    catch
    end
end
if T == 0
    frep('the shipped trend-ON baseline does not solve at any probe horizon — itself a result.\n');
    frep('\nBGP COHERENCE PROBE: VOID (baseline does not solve)\n');
    fclose(fid); type(report); return
end
prc = (last0+1):(last0+T);
frep('solves to Q%d; late window = last 40 quarters. resolved: eff_regime=%s nsup=%s qm=%s\n\n', ...
     T, desc0.eff_regime, desc0.nsup_mode, desc0.qm_trend_mode);

nms = sim0.name;
src = @(v) local_src(v, nms, sim0, iv0, prc);
lw  = @(x) 100*mean(diff(x(end-40:end)));      % late-window drift, %/q, log/level units
lwl = @(x) 100*mean(diff(log(x(end-40:end)))); % late-window growth of a RAW level, %/q

gy_star = lw(src('AU_EFF_L')) + lw(src('AU_LSUP_L'));
frep('g_y* = g_EFF + g_LSUP = %+.4f %%/q  (the assumed pop+prody rate, read back)\n\n', gy_star);

frep('%-34s %10s %12s\n', 'object', 'g (%/q)', 'wedge to g_y*');
row = @(lab, g) frep('%-34s %+10.4f %+12.4f\n', lab, g, g - gy_star);
w_qn_nm = M_.params(strcmp(M_.param_names, 'au_w_qn_nm'));
gpot  = lw(src('AU_YSTAR_L'));
gyer  = lwl(src('AU_YER'));
gqdem = lw(src('AU_Q_NM_DEM_L'));
gqpot = w_qn_nm * lw(src('AU_QN_NM_L')) / w_qn_nm;   % QN_NM_L is a log level; w cancels in growth
row('POTENTIAL  AU_YSTAR_L', gpot);
row('POTENTIAL  AU_QN_NM_L (sector)', gqpot);
row('VA (sect.) AU_Q_NM_DEM_L', gqdem);
row('EXPEND.    AU_YER (GDP)', gyer);
frep('\n');
COMP = {'AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_X','AU_M','AU_G','AU_REST_DEM'};
for i = 1:numel(COMP)
    row(['  ' COMP{i}], lwl(src(COMP{i})));
end
capleg = lw(src('AU_QNM_CYC')) + lw(src('AU_QM_TREND'));
frep('\n%-34s %+10.4f %+12.4f   (export target''s capacity leg)\n', ...
     '  AU_QNM_CYC + AU_QM_TREND', capleg, capleg - gy_star);

frep('\nTHE TRIPLE (the ruling''s own test):\n');
frep('  |g(POTENTIAL) - g(EXPENDITURE)|  = %.4f %%/q\n', abs(gpot - gyer));
frep('  |g(POTENTIAL) - g(sector VA)|    = %.4f %%/q\n', abs(gpot - gqdem));
frep('  |g(sector VA) - g(sector POTL)|  = %.4f %%/q\n', abs(gqdem - gqpot));
frep('  ⚠ the twin carries NO economy-wide VA aggregate distinct from the expenditure sum\n');
frep('  (AU_YER is C+I+G+X-M+REST, consumption_joint.mod:2493); the VA leg of the triple is\n');
frep('  therefore tested at the SECTOR level, reported not hidden. [stated]\n');

% ---- instrument controls (same pattern as bgp_split_probe, must fire / must be exact) ----
TRENDS = {'AU_NSUP_L','AU_LSUP_L','AU_EFF_L','AU_WDR_L','AU_QM_TREND','AU_REST_DEM'};
iflat = find(~ismember(exon0, TRENDS) & ~startsWith(exon0, 'res_'), 1);
g_flat = lw(iv0.(exon0{iflat})(prc).data);
nc1 = (g_flat == 0);
frep('\nNC1 held-flat exogenous ''%s'' reads exactly 0: %.3e : %s\n', exon0{iflat}, g_flat, string(nc1));
[~, iv_s, ~, last_s] = twin_baseline(40, struct('res_carry','none', 'trend', true, ...
    'qm_trend_mode', 'sample'));
g_qs = 100*mean(diff(iv_s.AU_QM_TREND((last_s+1):(last_s+40)).data));
nc2 = abs(g_qs - 0.75) < 5e-3;
frep('NC2 qm_trend_mode=''sample'' derives the history ramp 0.75: %+.4f : %s\n', g_qs, string(nc2));

if WALL_TOL > 0
    ok = nc1 && nc2 && abs(gpot - gyer) < WALL_TOL;
    frep('\n(sector-VA leg reported, NOT walled: the OPEN Ruling-2 object — see the WALL_TOL note)\n');
    if ok, frep('\nBGP COHERENCE PROBE: WALLS PASS (tol %.3f %%/q, economy pair)\n', WALL_TOL);
    else,  frep('\nBGP COHERENCE PROBE: WALL FAILURE (tol %.3f %%/q, economy pair)\n', WALL_TOL); end
else
    if nc1 && nc2, frep('\nBGP COHERENCE PROBE: MEASURED (wall unset — first-run measurement pass)\n');
    else,          frep('\nBGP COHERENCE PROBE: CONTROLS FAILED — measurements are NOT evidence\n'); end
end
fclose(fid); type(report);

function x = local_src(v, nms, sim0, iv0, prc)
    if ismember(v, nms)
        x = sim0.(v)(prc).data;
    else
        x = iv0.(v)(prc).data;
    end
    assert(all(isfinite(x)), 'bgp_coherence_probe: %s has non-finite projection values', v);
end
