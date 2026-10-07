% bgp_sector_seam_probe — THE SECTOR-VA WEDGE DECOMPOSED AT ITS SOURCE (M8A, §1.-226's
% ruling executed; PREREG_M8A_SECTOR_SEAMS.md, 2026-08-31).
%
% Measures, on the SHIPPED trend-ON projection:
%   1. drift(AU_Q_NM_DEM_L) leg by leg from consumption_joint.mod:2402 — an IDENTITY
%      (the equation carries no residual), so the sum must reproduce the drift to
%      machine precision (PB-1, a KILL);
%   2. each component's projected growth against the identity's ONE rate (the varexo
%      AU_G_QNM since S10 — history at production's 0.75, au_pac.mod:1195-1201,1610;
%      projection g_y*) — the common-g structural piece and the dispersion D;
%   3. the sector potential's CES arithmetic: g(QN_NM_L) = (1-pi_K)*g(ELS) + pi_K*g(KB)
%      + kappa_xq*g(WDR term), with pi_K the LOCAL CES capital weight computed from the
%      path (PB-4, a KILL — the transition attribution rests on this closing);
%   4. g(KB_NM) across four windows (PB-5: RISING = a launch transition converging);
%   5. the unit-coherent triple (AU_Q_NM_DEM_L is share-SCALED — dividing by w_qn_nm is
%      what makes its growth comparable to g(POT)/g(YER); PB-6);
%   6. drift(AU_YHAT_NM_DEM) and AU_EPS_Q flatness (PB-7 — the §1.-103 boom account).
%
% ⛔ MEASUREMENT ONLY. No branch of this probe licenses a model edit (the prereg's
% stopping rule); its consumers are the coherence probe's units repair and the sector
% wall's arming value.
% ⚠ trap 20: script-local functions cannot see the script workspace — everything the
% fetch helper needs is passed through the closure below.
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with parity/ on the path.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'bgp_sector_seam_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'bgp_sector_seam_probe_report.txt');
fid    = fopen(report, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC BGP SECTOR SEAM PROBE — drift(AU_Q_NM_DEM_L) decomposed, the CES transition\n');
frep('arithmetic, and the unit-coherent triple. PREREG_M8A_SECTOR_SEAMS.md.\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 400;
[init0, iv0, exon0, last0, desc0] = auspac_baseline(T, struct('res_carry','none', 'trend', true));
sim0 = simul_backward_model(init0, T, iv0);
frep('baseline: shipped defaults, trend=true, res_carry ''none''; solves to Q%d\n', T);
frep('resolved: eff_regime=%s nsup=%s qm=%s wdr_dedrift=%s iad_dedrift=%s qnm_dedrift=%s\n\n', desc0.eff_regime, ...
     desc0.nsup_mode, desc0.qm_trend_mode, desc0.wdr_dedrift_mode, desc0.iad_dedrift_mode, desc0.qnm_dedrift_mode);

nms   = sim0.name;
pv    = @(nm) M_.params(strcmp(M_.param_names, nm));
fetch = @(v) seam_fetch(v, nms, sim0, iv0, last0, T);   % T+1 values (one lag quarter)
dlg   = @(v) diff(log(fetch(v)));                       % T growth of a RAW level
dlv   = @(v) diff(fetch(v));                            % T drift of a LOG level
cur   = @(x) x(2:end);                                  % align a level series to the T quarters
LATE  = (T-39):T;
lw    = @(x) 100*mean(x(LATE));                         % late-window mean, %/q

% ---------------- 1. THE LEG DECOMPOSITION (consumption_joint.mod:2402, verbatim) -----
% S10 (PREREG_S10_ONE_RATE.md): every de-drift and the READD read the ONE varexo AU_G_QNM
% (%/q; history 0.75, projection g_y* under qnm_dedrift_mode='bgp'), so the legs below
% carry its PATH, not a parameter — pv('au_g_qnm') no longer exists.
dC   = cur(fetch('AU_DLN_C'));                          % AU_DLN_C is already a per-quarter dln
yh   = fetch('AU_YHAT_NM_DEM');
gq   = cur(fetch('AU_G_QNM'))/100;                      % the ONE rate, fraction/q after /100
legs = { ...
 'CONS  w_c*(m_cnr*(dlnC-g) + K_DW_USE*s_crent*(m_crent-m_cnr))', ...
    pv('au_w_c')*((dC - gq)*pv('au_m_cnr') + cur(fetch('AU_K_DW_USE'))*pv('au_s_crent')*(pv('au_m_crent')-pv('au_m_cnr'))); ...
 'BUSI  w_ib*m_ib*(dlnIB-g-w_ibm*dlnIBM)', ...
    (dlg('AU_IB') - gq - pv('au_w_ib_m')*dlg('AU_IB_M'))*pv('au_w_ib')*pv('au_m_ib'); ...
 'MINI  w_ibm*w_ib*phi_mcapex*dlnIBM', ...
    dlg('AU_IB_M')*pv('au_w_ib_m')*pv('au_w_ib')*pv('au_phi_mcapex_dom'); ...
 'DWEL  w_ih*m_ih*(dlnIH-g)', ...
    (dlg('AU_IH') - gq)*pv('au_w_ih')*pv('au_m_ih'); ...
 'GOVC  w_gc*m_g*(dlnG-g)', ...
    (dlg('AU_G') - gq)*pv('au_w_gc')*pv('au_m_g'); ...
 'GOVI  w_gi*m_gi*(dlnIG-g)', ...
    (dlg('AU_IG') - gq)*pv('au_w_gi')*pv('au_m_gi'); ...
 'EXPT  w_x*(m_xoth*(dlnX-g) + X_RES_USE*w_xres*(m_xres-m_xoth) + X_AG_USE*w_xag*(m_xag-m_xoth))', ...
    pv('au_w_x')*((dlg('AU_X') - gq)*pv('au_m_xoth') ...
      + cur(fetch('AU_X_RES_USE'))*pv('au_w_x_res')*(pv('au_m_xres')-pv('au_m_xoth')) ...
      + cur(fetch('AU_X_AG_USE'))*pv('au_w_x_ag_val')*(pv('au_m_xag')-pv('au_m_xoth'))); ...
 'IMPT  -w_m*phi_msub*(dlnM-g-(IAD*w_mne+IADE*w_me))', ...
    -pv('au_w_m')*pv('au_phi_msub')*(dlg('AU_M') - gq ...
      - (cur(fetch('AU_IAD'))*pv('au_w_m_ne') + cur(fetch('AU_IAD_E'))*pv('au_w_m_e'))); ...
 'THETA -theta_dem*YHAT(-1)  [LOCKED 0]', ...
    -pv('au_theta_dem')*yh(1:T); ...
 'READD w_qn_nm*AU_G_QNM/100', ...
    pv('au_w_qn_nm')*gq};

dQ  = dlv('AU_Q_NM_DEM_L');
tot = zeros(T,1);
frep('LEG DECOMPOSITION of drift(AU_Q_NM_DEM_L), late window (last 40q), %%/q SCALED units:\n');
frep('  %-72s %10s\n', 'leg (consumption_joint.mod:2402 verbatim)', 'late mean');
for k = 1:size(legs,1)
    v = legs{k,2}; v = v(:); tot = tot + v;
    frep('  %-72s %+10.4f\n', legs{k,1}, lw(v));
end
idres = max(abs(dQ - tot));
frep('  %-72s %+10.4f\n', '= drift(AU_Q_NM_DEM_L)', lw(dQ));
pb1 = idres < 1e-9;
frep('PB-1 IDENTITY (per-quarter, whole path): max |drift - sum of legs| = %.3e (< 1e-9) : %s\n', idres, string(pb1));
ncres = max(abs(dQ - (tot - legs{8,2})));
frep('NC  IMPORTS leg dropped: residual %.3e — MUST be >> the identity error : %s\n\n', ncres, string(ncres > 1e5*max(idres, eps)));

% ---------------- 2. STRUCTURE vs DISPERSION --------------------------------------
gELS = lw(dlv('AU_ELS_L'));
S    = pv('au_w_c')*pv('au_m_cnr') + pv('au_w_ib')*pv('au_m_ib')*(1-pv('au_w_ib_m')) ...
     + pv('au_w_ib')*pv('au_w_ib_m')*pv('au_phi_mcapex_dom') + pv('au_w_ih')*pv('au_m_ih') ...
     + pv('au_w_gc')*pv('au_m_g') + pv('au_w_gi')*pv('au_m_gi') + pv('au_w_x')*pv('au_m_xoth') ...
     - pv('au_w_m')*pv('au_phi_msub');
gqpct = 100*mean(gq(LATE));                             % the ONE rate's late value, %/q
structural = S*(gELS - gqpct) + pv('au_w_qn_nm')*gqpct;
D = lw(dQ) - structural;
frep('STRUCTURE vs DISPERSION (PB-2): Sigma(w_j*m_j) = %.4f vs w_qn_nm = %.4f — the\n', S, pv('au_w_qn_nm'));
frep('weight sets differ, so a rate MISMATCHED to the legs'' growth injects spurious drift;\n');
frep('since S10 the identity carries ONE rate AU_G_QNM (late %+.4f %%/q = g* on the ''bgp''\n', gqpct);
frep('projection) so it is homogeneous there — production''s own property, restored.\n');
frep('common-g structural piece at g* = %+.4f: %+.4f %%/q; dispersion\n', gELS, structural);
frep('D = measured − structural = %+.4f %%/q\n', D);
frep('  component growths vs the ONE rate AU_G_QNM (late window, %%/q):\n');
comp = {'AU_DLN_C(dln)', 100*mean(dC(LATE)); 'AU_IB', lw(dlg('AU_IB')); 'AU_IB_M', lw(dlg('AU_IB_M')); ...
        'AU_IH', lw(dlg('AU_IH')); 'AU_G', lw(dlg('AU_G')); 'AU_IG', lw(dlg('AU_IG')); ...
        'AU_X', lw(dlg('AU_X')); 'AU_M', lw(dlg('AU_M'))};
for k = 1:size(comp,1), frep('    %-14s %+8.4f\n', comp{k,1}, comp{k,2}); end
frep('  use-share drifts (enter via (m-m) deviation legs): K_DW_USE %+.4f  X_RES_USE %+.4f  X_AG_USE %+.4f %%/q\n\n', ...
     lw(dlv('AU_K_DW_USE')), lw(dlv('AU_X_RES_USE')), lw(dlv('AU_X_AG_USE')));

% ---------------- 3. THE CES TRANSITION ARITHMETIC (PB-4/PB-5) ---------------------
sig = pv('au_ces_sigma'); alp = pv('au_ces_alpha');
kL  = fetch('AU_KB_NM'); eL = fetch('AU_ELS_L');
u   = (sig-1)/sig*(log(kL) - eL);
piK = alp*exp(u)./(1-alp+alp*exp(u));
wdr = pv('au_kappa_xq')*(fetch('AU_WDR_DD')*(1-pv('au_chi_wdrcap')) + fetch('AU_WDR_CAP')*pv('au_chi_wdrcap'));
gQNpred = (1-piK(2:end)).*dlv('AU_ELS_L') + piK(2:end).*dlg('AU_KB_NM') + diff(wdr);
gQN  = lw(dlv('AU_QN_NM_L'));
cesgap = abs(gQN - lw(gQNpred));
pb4 = cesgap < 0.01;
frep('CES ARITHMETIC (PB-4, exact local weights — not the alpha=0.35 approximation):\n');
frep('  local pi_K late = %.4f (alpha %.2f, sigma %.4f);  g(KB_NM) late = %+.4f %%/q\n', ...
     mean(piK(LATE)), alp, sig, lw(dlg('AU_KB_NM')));
frep('  (1-pi_K)*g(ELS) + pi_K*g(KB) + kappa*g(WDR) = %+.4f  vs  g(QN_NM_L) = %+.4f : gap %.4f (< 0.01) : %s\n', ...
     lw(gQNpred), gQN, cesgap, string(pb4));
dkb  = dlg('AU_KB_NM');
wins = {41:120, 121:220, 221:320, (T-79):T};
gkb4 = zeros(1,4);
for k = 1:4, gkb4(k) = 100*mean(dkb(wins{k})); end
frep('PB-5 g(KB_NM) across windows Q41-120/121-220/221-320/last-80: %+.4f %+.4f %+.4f %+.4f %%/q\n', gkb4);
frep('  RISING toward g* = a launch transition converging (the launch K/I ratio is below\n');
frep('  its BGP value; investment grows at %+.4f while the stock compounds slowly) : %s\n\n', ...
     lw(dlg('AU_IB')), string(all(diff(gkb4) > 0)));

% ---------------- 4. THE UNIT-COHERENT TRIPLE (PB-6) -------------------------------
w    = pv('au_w_qn_nm');
gVA  = lw(dQ)/w;
gPOT = lw(dlv('AU_YSTAR_L'));
gYER = lw(dlg('AU_YER'));
frep('THE UNIT-COHERENT TRIPLE (PB-6 — AU_Q_NM_DEM_L is share-SCALED; its drift/%.3f is\n', w);
frep('the growth rate comparable to the others; the coherence probe''s 0.2717/0.1032 rows\n');
frep('mixed unit classes and are [superseded] by these):\n');
frep('  g(POTENTIAL AU_YSTAR_L)        = %+.4f %%/q\n', gPOT);
frep('  g(sector VA, HONEST)           = %+.4f %%/q   (scaled drift %+.4f / w)\n', gVA, lw(dQ));
frep('  g(sector POTL AU_QN_NM_L)      = %+.4f %%/q\n', gQN);
frep('  g(EXPENDITURE AU_YER)          = %+.4f %%/q\n', gYER);
frep('  |g(POT) - g(VA)|   = %.4f %%/q   <- the WALL candidate (was printed 0.2717)\n', abs(gPOT-gVA));
frep('  |g(VA)  - g(QN)|   = %.4f %%/q   <- the TRANSITION pair, reported (was 0.1032)\n', abs(gVA-gQN));
frep('  |g(POT) - g(YER)|  = %.4f %%/q   <- the walled economy pair, unchanged\n\n', abs(gPOT-gYER));

% ---------------- 5. THE GAP'S OWN DRIFT (PB-7) ------------------------------------
frep('PB-7 drift(AU_YHAT_NM_DEM) late = %+.4f %%/q (scaled); AU_EPS_Q drift = %+.4f\n', ...
     lw(dlv('AU_YHAT_NM_DEM')), lw(dlv('AU_EPS_Q')));
frep('  (the §1.-103 baseline-boom account seen from the sector side; consistency, not a wall)\n\n');

% ---------------- 6. S1: THE WDR DE-DRIFT SEAM (PREREG_S1_WDR_SEAM.md) -------------
% The blend is a FRACTION log-quantity (kappa already divided out); its drift x100 is %/q.
% Under wdr_dedrift_mode='bgp' (the shipped default) the projection's AU_G_WORLD equals the
% rate AU_WDR_L grows at, so the blend drift must be ~0 (P1, |.| < 0.01). The 'sample'
% control (NC-S1) holds the history constant 1.2994 and MUST reproduce the pre-S1 ramp
% (-0.743 ± 0.02) — the control shown to FAIL; a control that cannot fire proves nothing.
blend0 = wdr/pv('au_kappa_xq');
s1drift = lw(diff(blend0));
frep('S1  WDR blend drift late (shipped ''bgp'') = %+.4f %%/q  (P1 band |.| < 0.01) : %s\n', ...
     s1drift, string(abs(s1drift) < 0.01));
[initN, ivN, ~, lastN, descN] = auspac_baseline(T, struct('res_carry','none', 'trend', true, ...
                                                        'wdr_dedrift_mode', 'sample'));
simN   = simul_backward_model(initN, T, ivN);
fetchN = @(v) seam_fetch(v, simN.name, simN, ivN, lastN, T);
blendN = fetchN('AU_WDR_DD')*(1-pv('au_chi_wdrcap')) + fetchN('AU_WDR_CAP')*pv('au_chi_wdrcap');
ncdrift = lw(diff(blendN));
frep('NC-S1 ''sample'' control blend drift = %+.4f %%/q  (must land in -0.743 ± 0.02, the\n', ncdrift);
frep('  pre-S1 read — the control FIRES) : %s   [resolved wdr_dedrift=%s]\n\n', ...
     string(abs(ncdrift - (-0.743)) < 0.02), descN.wdr_dedrift_mode);

% ---------------- 7. S2: THE IAD DE-DRIFT SEAM (PREREG_S2_IAD_SEAM.md) -------------
% AU_IAD / AU_IAD_E are FRACTION flows; ×100 => %/q (lw does the ×100). Under
% iad_dedrift_mode='bgp' (shipped) AU_G_IAD carries g_y* and AU_IAD_E_L extends at the
% same rate: AU_IAD_E must be 0 EXACTLY (paired construction) and AU_IAD is component
% dispersion only. The 'sample' control (NC-S2) holds the pre-S2 constants/flat level and
% MUST reproduce the pre-S2 reads (IAD ≈ −0.194, IAD_E ≈ −0.750 %/q).
iad0  = lw(cur(fetch('AU_IAD')));
iade0 = lw(cur(fetch('AU_IAD_E')));
frep('S2  AU_IAD late (shipped ''bgp'')   = %+.4f %%/q  (P1 band |.| < 0.02)  : %s\n', ...
     iad0, string(abs(iad0) < 0.02));
frep('S2  AU_IAD_E late (shipped ''bgp'') = %+.4f %%/q  (P1: 0 EXACTLY, <1e-4) : %s\n', ...
     iade0, string(abs(iade0) < 1e-4));
[initI, ivI, ~, lastI, descI] = auspac_baseline(T, struct('res_carry','none', 'trend', true, ...
                                                        'iad_dedrift_mode', 'sample'));
simI   = simul_backward_model(initI, T, ivI);
fetchI = @(v) seam_fetch(v, simI.name, simI, ivI, lastI, T);
iadN  = lw(cur(fetchI('AU_IAD')));
iadeN = lw(cur(fetchI('AU_IAD_E')));
frep('NC-S2 ''sample'' control: AU_IAD = %+.4f (pre-S2 -0.194 ± 0.02) : %s ; AU_IAD_E = %+.4f\n', ...
     iadN, string(abs(iadN - (-0.194)) < 0.02), iadeN);
frep('  (pre-S2 -0.750 ± 0.02) : %s — the control FIRES  [resolved iad_dedrift=%s]\n\n', ...
     string(abs(iadeN - (-0.750)) < 0.02), descI.iad_dedrift_mode);

% ---------------- 8. S10: THE ONE-RATE DEMAND IDENTITY (PREREG_S10_ONE_RATE.md) -------
% Under qnm_dedrift_mode='bgp' (the shipped default) AU_G_QNM carries g_y* everywhere in
% AU_Q_NM_DEM_L, so honest g(VA) = drift/w_qn_nm must sit at g* up to component dispersion
% (P1 band: |g(VA) − g*| < 0.013, the economy wall's class). The 'sample' control (NC-S10)
% holds the terminal history constant 0.75 and MUST reproduce the pre-S10 reads
% (g(VA) ≈ 0.5967, wedge to POT ≈ 0.0386) — the control shown to FAIL.
frep('S10 honest g(VA) (shipped ''bgp'') = %+.4f %%/q vs g(POT) %+.4f: wedge %.4f (P1 < 0.013) : %s\n', ...
     gVA, gPOT, abs(gPOT-gVA), string(abs(gPOT-gVA) < 0.013));
[initQ, ivQ, ~, lastQ, descQ] = auspac_baseline(T, struct('res_carry','none', 'trend', true, ...
                                                        'qnm_dedrift_mode', 'sample'));
simQ   = simul_backward_model(initQ, T, ivQ);
fetchQ = @(v) seam_fetch(v, simQ.name, simQ, ivQ, lastQ, T);
dQn    = diff(fetchQ('AU_Q_NM_DEM_L'));
gVAn   = lw(dQn)/pv('au_w_qn_nm');
gPOTn  = lw(diff(fetchQ('AU_YSTAR_L')));
frep('NC-S10 ''sample'' control: g(VA) = %+.4f (pre-S10 0.5967 ± 0.02) : %s ; wedge = %.4f\n', ...
     gVAn, string(abs(gVAn - 0.5967) < 0.02), abs(gPOTn-gVAn));
frep('  (pre-S10 0.0386 ± 0.015) : %s — the control FIRES  [resolved qnm_dedrift=%s]\n\n', ...
     string(abs(abs(gPOTn-gVAn) - 0.0386) < 0.015), descQ.qnm_dedrift_mode);

if pb1 && pb4
    frep('BGP SECTOR SEAM PROBE: MEASURED (PB-1 and PB-4 kills both held)\n');
else
    frep('BGP SECTOR SEAM PROBE: KILL FIRED (PB-1 %s, PB-4 %s) — no downstream edit is licensed\n', string(pb1), string(pb4));
end
fclose(fid); type(report);

function x = seam_fetch(v, nms, sim0, iv0, last0, T)
    if ismember(v, nms), s = sim0.(v); else, s = iv0.(v); end
    x = s(last0:(last0+T)).data;
    assert(all(isfinite(x)), 'bgp_sector_seam_probe: %s non-finite', v);
end
