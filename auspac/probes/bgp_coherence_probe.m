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
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with parity/ on the path.
% Judge by bgp_coherence_probe_report.txt's final token, never the exit code (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'bgp_coherence_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'bgp_coherence_probe_report.txt');
fid    = fopen(report, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC BGP COHERENCE PROBE — g(potential) = g(value-added) = g(expenditure), measured\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('ruling 2026-08-31: "everything growing at our assumed pop+prody rates ... to a very\n');
frep('small degree of precision". baseline: shipped defaults, trend=true, res_carry ''none''\n\n');

% ARMED 2026-08-31 after the post-BGP2 measurement: |g(POT)-g(EXP)| measured 0.0143 %/q, wall
% 0.05 = 3.5x headroom (production's wall-setting doctrine). ⚠ The SECTOR-VA leg of the triple
% (measured 0.27) is NOT walled: it is the OPEN Ruling-2 object (the demand->potential closure,
% killed-and-awaiting-ruling — PREREG_R2_DEMAND_CLOSURE.md); walling it today would only
% restate the known open item. Arm it when Ruling 2 lands.
% ⛔ 2026-08-31 LATER: Ruling 2's option (a) LANDED AND WAS KILLED BY MEASUREMENT (RESULTS-R2B2;
% §1.-226): the wedge is INVARIANT to the level-leg closure (0.2714 vs 0.2717 at full strength —
% investment and sector potential rise in LOCKSTEP; the no-shock demand gap is driftless, so the
% leg cannot see this wedge; closing it via that route needs c ≈ 45). The sector leg stays
% reported-not-walled; its instrument is the M8/BGP3 re-scope, not a demand-gap closure.
% ⭐ S2 RE-ARM (2026-08-31, the Stage-2 ladder's documented hand-off — tightening is
% session-executable with disclosure, widening is the principal's): after S1+S2 the pair
% measures 0.0043 (S2A seam/coherence probes); the wall moves 0.05 -> 0.013 = 3x measured
% (the same doctrine that set 0.05 at 3.5x the then-measured 0.0143 [superseded]).
WALL_TOL = 0.013;   % %/q; economy-level potential-vs-expenditure pair — re-armed at S2
% ⭐ M8A (2026-08-31, PREREG_M8A_SECTOR_SEAMS.md; the principal's "implement your
% recommendation" ruling on §1.-226): the sector rows below are now UNIT-COHERENT —
% AU_Q_NM_DEM_L is share-SCALED (the gap subtracts w_qn_nm*AU_QN_NM_L), so its raw drift
% divided by w_qn_nm is the growth rate comparable to g(POT)/g(YER). The old mixed-units
% sector reads 0.2717/0.1032 are [superseded]; honest measurements 0.0644/0.1041
% (bgp_sector_seam_probe_report.txt). THE SECTOR WALL IS ARMED on |g(POT)-g(VA honest)|
% at 0.20 = 3.1x the measured 0.0644 (production's wall-setting doctrine, the economy
% pair's 3.5x class). It can fire on numbers of this object's scale: the superseded
% mixed-units read (0.2717) would have failed it. The TRANSITION pair |g(VA)-g(QN)|
% stays REPORTED. [superseded] its pre-S1 carrier was the kappa_xq*WDR_CAP capacity
% term (-0.178 %/q) — REPAIRED at S1 (Stage 2, PREREG_S1_WDR_SEAM.md: the de-drift
% rate is the varexo AU_G_WORLD; the blend is flat on the projection, measured 0.0000).
% [superseded] the IAD-level seam (~-0.05 scaled) — REPAIRED at S2 (PREREG_S2_IAD_SEAM.md:
% AU_G_IAD; both IAD flows ~0 on the projection, dispersion D collapsed to +0.002).
% [superseded] the residual transition pair (~0.035) was PURELY the READD non-homogeneity
% with g_qnm hardcoded at production's 0.75 — REPAIRED at S10 (PREREG_S10_ONE_RATE.md,
% the principal's one-rate packet ruled 2026-08-31: AU_Q_NM_DEM_L's de-drifts and READD
% all carry the ONE varexo AU_G_QNM; history 0.75, projection g_y*).
% ⭐ S2 RE-ARM (2026-08-31, same hand-off): after S1 (the WDR seam) and S2 (the IAD seam,
% PREREG_S2_IAD_SEAM.md) the pair measures 0.0386 with dispersion D ≈ +0.002 — the residual
% wedge is PURELY the READD non-homogeneity (Sigma(w*m) = 0.4693 vs w_qn_nm = 0.5830 with
% g_qnm hardcoded 0.75), the principal's one-rate packet. The wall moves 0.20 -> 0.116 =
% 3x measured (0.20 = 3.1x the pre-S1 0.0644 [superseded]).
% ⭐ S10 RE-ARM (2026-08-31, PREREG_S10_ONE_RATE.md's pre-registered hand-off, executed on
% the principal's one-rate ruling): with AU_Q_NM_DEM_L on the ONE rate AU_G_QNM the pair
% measures 0.0072 (S10A). The wall moves 0.116 -> 0.022 = 3x measured (tightening,
% session-executable with disclosure). [superseded] 0.116 was 3x the S2A 0.0386.
WALL_TOL_SECT = 0.022;   % %/q; |g(POTENTIAL) - g(sector VA, honest)| — re-armed at S10
% ⭐ S10 ARMS THE TRANSITION PAIR (same pre-registered hand-off): |g(VA) - g(sector POTL)|
% measured 0.0066 at S10A (was 0.0351 REPORTED — P3/§1.-226 declined to wall an unmoved
% wedge; S10 moved it). Armed at 0.020 = 3x measured, the same doctrine. With this the
% whole triple is WALLED — objective 3's "very small degree of precision" is enforced,
% not just reported.
WALL_TOL_TRANS = 0.020;  % %/q; |g(sector VA) - g(sector POTL)| — ARMED at S10

T = 0;
for cand = [400 300 240 160]
    try
        [init0, iv0, exon0, last0, desc0] = auspac_baseline(cand, ...
            struct('res_carry','none', 'trend', true));
        sim0 = auspac_simul_bw(init0, cand, iv0, [2 9 0]);   % ROW SB (programme A3, R449): the production wrapper (R180), block-recursive fallback first; the default's result bit for bit where it converges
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
frep('solves to Q%d; late window = last 40 quarters. resolved: eff_regime=%s nsup=%s qm=%s wdr_dedrift=%s iad_dedrift=%s qnm_dedrift=%s\n\n', ...
     T, desc0.eff_regime, desc0.nsup_mode, desc0.qm_trend_mode, desc0.wdr_dedrift_mode, desc0.iad_dedrift_mode, desc0.qnm_dedrift_mode);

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
% M8A units repair: AU_Q_NM_DEM_L's raw drift is SHARE-SCALED; /w_qn_nm gives the growth
% rate. gqdem_sc kept and printed so the superseded 0.2899-class read stays visible.
gqdem_sc = lw(src('AU_Q_NM_DEM_L'));
gqdem = gqdem_sc / w_qn_nm;
gqpot = lw(src('AU_QN_NM_L'));   % QN_NM_L is an UNSCALED log level — already a growth rate
row('POTENTIAL  AU_YSTAR_L', gpot);
row('POTENTIAL  AU_QN_NM_L (sector)', gqpot);
row('VA (sect.) AU_Q_NM_DEM_L /w', gqdem);
frep('%-34s %+10.4f %12s   (share-scaled drift, NOT growth — the pre-M8A row [superseded])\n', ...
     '  (raw scaled drift)', gqdem_sc, '');
row('EXPEND.    AU_YER (GDP)', gyer);
frep('\n');
COMP = {'AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_X','AU_M','AU_G','AU_REST_DEM'};
for i = 1:numel(COMP)
    row(['  ' COMP{i}], lwl(src(COMP{i})));
end
capleg = lw(src('AU_QNM_CYC')) + lw(src('AU_QM_TREND'));
frep('\n%-34s %+10.4f %+12.4f   (export target''s capacity leg)\n', ...
     '  AU_QNM_CYC + AU_QM_TREND', capleg, capleg - gy_star);

frep('\nTHE TRIPLE (the ruling''s own test; sector legs UNIT-COHERENT since M8A —\n');
frep('the 0.2717/0.1032 vintage mixed unit classes and is [superseded]):\n');
frep('  |g(POTENTIAL) - g(EXPENDITURE)|  = %.4f %%/q   (WALLED, %.3f)\n', abs(gpot - gyer), WALL_TOL);
frep('  |g(POTENTIAL) - g(sector VA)|    = %.4f %%/q   (WALLED, %.3f — armed at M8A)\n', abs(gpot - gqdem), WALL_TOL_SECT);
frep('  |g(sector VA) - g(sector POTL)|  = %.4f %%/q   (WALLED, %.3f — armed at S10; the\n', abs(gqdem - gqpot), WALL_TOL_TRANS);
frep('     WDR/IAD/one-rate seams REPAIRED at S1/S2/S10: AU_Q_NM_DEM_L carries the ONE rate AU_G_QNM)\n');
frep('  ⚠ AUSPAC carries NO economy-wide VA aggregate distinct from the expenditure sum\n');
frep('  (AU_YER is C+I+G+X-M+REST, consumption_joint.mod:2493); the VA leg of the triple is\n');
frep('  therefore tested at the SECTOR level, reported not hidden. [stated]\n');

% ---- instrument controls (same pattern as bgp_split_probe, must fire / must be exact) ----
TRENDS = {'AU_NSUP_L','AU_LSUP_L','AU_EFF_L','AU_WDR_L','AU_QM_TREND','AU_REST_DEM'};
% ROW DB9.1 (register §1.-778): skip the X_AU_* REFERENCE exogenous (X_AU_RPREF since DB5.3, §1.-776: the no-shock relative-price path, not a
% held-flat shock); NC1's control needs a series the baseline holds flat, and the first such series in declaration order is again AU_G_GAP.
iflat = find(~ismember(exon0, TRENDS) & ~startsWith(exon0, 'res_') & ~startsWith(exon0, 'X_AU_'), 1);
g_flat = lw(iv0.(exon0{iflat})(prc).data);
nc1 = (g_flat == 0);
frep('\nNC1 held-flat exogenous ''%s'' reads exactly 0: %.3e : %s\n', exon0{iflat}, g_flat, string(nc1));
[~, iv_s, ~, last_s] = auspac_baseline(40, struct('res_carry','none', 'trend', true, ...
    'qm_trend_mode', 'sample'));
g_qs = 100*mean(diff(iv_s.AU_QM_TREND((last_s+1):(last_s+40)).data));
nc2 = abs(g_qs - 0.75) < 5e-3;
frep('NC2 qm_trend_mode=''sample'' derives the history ramp 0.75: %+.4f : %s\n', g_qs, string(nc2));

if WALL_TOL > 0
    ok = nc1 && nc2 && abs(gpot - gyer) < WALL_TOL && abs(gpot - gqdem) < WALL_TOL_SECT ...
         && abs(gqdem - gqpot) < WALL_TOL_TRANS;
    if ok, frep('\nBGP COHERENCE PROBE: WALLS PASS (economy %.3f, sector %.3f, transition %.3f %%/q — ALL THREE pairs)\n', WALL_TOL, WALL_TOL_SECT, WALL_TOL_TRANS);
    else,  frep('\nBGP COHERENCE PROBE: WALL FAILURE (economy %.3f, sector %.3f, transition %.3f %%/q)\n', WALL_TOL, WALL_TOL_SECT, WALL_TOL_TRANS); end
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
