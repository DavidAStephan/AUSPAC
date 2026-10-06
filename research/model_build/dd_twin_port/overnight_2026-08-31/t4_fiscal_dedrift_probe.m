% t4_fiscal_dedrift_probe — THE FISCAL DE-DRIFT BIAS, MEASURED (overnight T4 step i;
% PREREG_T4_FISCAL_DEDRIFT.md §2). Trend-ON no-shock baseline, T = 400, late window =
% last 40 quarters. Measures the projection levels/drifts of the fiscal flow-gaps and
% the LIVE consumption-side legs they feed, plus C1 (each B_* equation reproduced leg
% by leg to < 1e-9 — the PB-1 class).
% UNITS: the B_*/W_*/TAU_*/TR_* gaps are FRACTION-class deviation objects (log/share
% units); printed raw AND ×1e4 for legibility. CWD CONTRACT: CWD = dd_twin/model/,
% compiled joint loaded, parity/ on path.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 't4_probe: CWD must be dd_twin/model');
report = fullfile(fileparts(fileparts(pwd)), 'research', 'model_build/dd_twin_port/overnight_2026-08-31', ...
                  't4_fiscal_dedrift_probe_report.txt');
fid  = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('T4 FISCAL DE-DRIFT PROBE — the projection bias of the B_*/tax/transfer chain,\n');
frep('measured on the shipped trend-ON baseline. PREREG_T4_FISCAL_DEDRIFT.md.\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 400;
[init0, iv0, ~, last0, desc0] = twin_baseline(T, struct('res_carry','none', 'trend', true));
sim0 = simul_backward_model(init0, T, iv0);
frep('baseline: shipped defaults, trend=true, res_carry ''none''; solves to Q%d\n', T);
frep('resolved: eff_regime=%s qnm_dedrift=%s\n\n', desc0.eff_regime, desc0.qnm_dedrift_mode);

global M_
pv   = @(nm) M_.params(strcmp(M_.param_names, nm));
fet  = @(v) t4_fetch(v, sim0.name, sim0, iv0, last0, T);   % T+1 values (one lag quarter)
cur  = @(x) x(2:end);
lagd = @(x) x(1:end-1);
LATE = (T-39):T;
lw   = @(x) mean(x(LATE));

% ---------------- 1. the measured projection state (late-window means) ---------------
frep('LATE-WINDOW MEANS (last 40q), raw and x1e4:\n');
NMS = {'AU_B_F','AU_B_G','AU_B_H','AU_TAU_G_GAP','AU_TR_H_REAL_GAP','AU_TR_H_FISC', ...
       'AU_W_G_GAP','AU_YF_H','AU_TAU_F_GAP'};
V = struct();
for k = 1:numel(NMS)
    x = lw(cur(fet(NMS{k})));
    V.(NMS{k}) = x;
    frep('  %-18s %+12.4e   (%+9.3f x1e4)\n', NMS{k}, x, 1e4*x);
end

% the consumption-side legs the chain feeds (prereg §1.2):
tr1  = lw(lagd(fet('AU_TR_H_REAL_GAP')));
ct   = pv('beta_ct')*tr1;                              % the TARGET's beta_ct leg (beta_ct may be 0 — G24)
trwb = pv('au_c_trwb')*lw(cur(fet('AU_TR_H_REAL_GAP')) - lagd(fet('AU_TR_H_REAL_GAP')));
frep('\nCONSUMPTION-SIDE CONTRIBUTIONS:\n');
frep('  target beta_ct*TR(-1)        = %+12.4e   (beta_ct = %.4f — G24: 0 means the TARGET leg is inert TODAY)\n', ct, pv('beta_ct'));
frep('  host au_c_trwb*diff(TR)      = %+12.4e   (au_c_trwb = %.4f; a DRIFT in TR feeds the host)\n', trwb, pv('au_c_trwb'));
frep('  drift(TR_H_REAL_GAP) late    = %+12.4e /q\n', lw(diff(fet('AU_TR_H_REAL_GAP'))));
frep('  drift(AU_W_G_GAP) late       = %+12.4e /q  (the debt-gap still accumulating?)\n\n', lw(diff(fet('AU_W_G_GAP'))));

% ---------------- 2. C1 — each B_* equation reproduced leg by leg --------------------
dlg = @(nm) diff(log(fet(nm)));
gC  = cur(fet('AU_DLN_C'));
BH = pv('au_w_c')*(cur(fet('AU_Y_GAP')) - (gC - pv('au_g_c')/100)) ...
   - pv('au_w_ih')*(dlg('AU_IH') - pv('au_g_ih')/100) ...
   + cur(fet('AU_I_H_GAP'))/100*(-(pv('au_w_G_ss')+pv('au_w_F_ss')+pv('au_w_N_ss')));
BF = -pv('au_w_ib')*(dlg('AU_IB') - pv('au_g_ib')/100) - cur(fet('AU_TAU_F_GAP')) ...
   + pv('au_w_F_ss')*cur(fet('AU_I_F_GAP'))/100;
BG = -(dlg('AU_G')  - pv('au_g_g')/100)*pv('au_w_gc') ...
   - (dlg('AU_IG') - pv('au_g_g')/100)*pv('au_w_gi') ...
   + cur(fet('AU_Y_GAP'))*pv('au_alpha_bG_y') - cur(fet('AU_TAU_G_GAP')) ...
   + cur(fet('AU_I_G_GAP'))/100.*(lagd(fet('AU_W_G_GAP')) + pv('au_w_G_ss')) ...
   + pv('au_w_c')*cur(fet('AU_TAU_GST_GAP')) + pv('au_w_bG_payg')*cur(fet('AU_TAU_PAYG_GAP')) ...
   + pv('au_w_bG_cit')*cur(fet('AU_TAU_CIT_GAP')) + cur(fet('AU_REV_RES_GAP'))/100;
c1 = max([max(abs(BH - cur(fet('AU_B_H')))), max(abs(BF - cur(fet('AU_B_F')))), ...
          max(abs(BG - cur(fet('AU_B_G'))))]);
% ⚠ POST-T4 this constant-form reconstruction is the FIRING CONTROL, not the identity
% check: the live equations read AU_G_QNM (= g* on the 'bgp' projection), so the
% constant form MUST miss by ≈ (0.75−g*)/100 × the flow weights (≈1.1e-3 on B_H's
% w_c+w_ih). A PASS here post-T4 would mean the repair never compiled.
frep('C1 constant-form reconstruction: max |resid| = %.3e (pre-T4: < 1e-9 = identity;\n', c1);
frep('   post-T4: MUST FAIL by ~1e-3 — the control that proves the repair compiled) : %s\n', ...
     string(c1 < 1e-9));
gq  = cur(fet('AU_G_QNM'))/100;
BH2 = pv('au_w_c')*(cur(fet('AU_Y_GAP')) - (gC - gq)) - pv('au_w_ih')*(dlg('AU_IH') - gq) ...
    + cur(fet('AU_I_H_GAP'))/100*(-(pv('au_w_G_ss')+pv('au_w_F_ss')+pv('au_w_N_ss')));
BF2 = -pv('au_w_ib')*(dlg('AU_IB') - gq) - cur(fet('AU_TAU_F_GAP')) ...
    + pv('au_w_F_ss')*cur(fet('AU_I_F_GAP'))/100;
BG2 = -(dlg('AU_G') - gq)*pv('au_w_gc') - (dlg('AU_IG') - gq)*pv('au_w_gi') ...
    + cur(fet('AU_Y_GAP'))*pv('au_alpha_bG_y') - cur(fet('AU_TAU_G_GAP')) ...
    + cur(fet('AU_I_G_GAP'))/100.*(lagd(fet('AU_W_G_GAP')) + pv('au_w_G_ss')) ...
    + pv('au_w_c')*cur(fet('AU_TAU_GST_GAP')) + pv('au_w_bG_payg')*cur(fet('AU_TAU_PAYG_GAP')) ...
    + pv('au_w_bG_cit')*cur(fet('AU_TAU_CIT_GAP')) + cur(fet('AU_REV_RES_GAP'))/100;
c1b = max([max(abs(BH2 - cur(fet('AU_B_H')))), max(abs(BF2 - cur(fet('AU_B_F')))), ...
           max(abs(BG2 - cur(fet('AU_B_G'))))]);
frep('C1b LIVE-form (AU_G_QNM) reconstruction: max |resid| = %.3e (< 1e-9) : %s\n\n', ...
     c1b, string(c1b < 1e-9));

% ---------------- 2b. TERM-BY-TERM: what actually carries each parked B_*? -----------
frep('TERM-BY-TERM late-window means (the P2-kill attribution — who carries the levels):\n');
frep('  B_H: w_c*Y_GAP %+11.4e | -w_c*(dlnC-gq) %+11.4e | -w_ih*(dlnIH-gq) %+11.4e | I_H leg %+11.4e\n', ...
     lw(pv('au_w_c')*cur(fet('AU_Y_GAP'))), lw(-pv('au_w_c')*(gC - gq)), ...
     lw(-pv('au_w_ih')*(dlg('AU_IH') - gq)), ...
     lw(cur(fet('AU_I_H_GAP'))/100*(-(pv('au_w_G_ss')+pv('au_w_F_ss')+pv('au_w_N_ss')))));
frep('  B_F: -w_ib*(dlnIB-gq) %+11.4e | -TAU_F %+11.4e | w_F_ss*I_F/100 %+11.4e\n', ...
     lw(-pv('au_w_ib')*(dlg('AU_IB') - gq)), lw(-cur(fet('AU_TAU_F_GAP'))), ...
     lw(pv('au_w_F_ss')*cur(fet('AU_I_F_GAP'))/100));
frep('  B_G: G-legs %+11.4e | alpha*Y_GAP %+11.4e | -TAU_G %+11.4e | I_G*(W_G+w_ss)/100 %+11.4e | GST %+11.4e | PAYG %+11.4e | CIT %+11.4e | REV/100 %+11.4e\n', ...
     lw(-(dlg('AU_G') - gq)*pv('au_w_gc') - (dlg('AU_IG') - gq)*pv('au_w_gi')), ...
     lw(cur(fet('AU_Y_GAP'))*pv('au_alpha_bG_y')), lw(-cur(fet('AU_TAU_G_GAP'))), ...
     lw(cur(fet('AU_I_G_GAP'))/100.*(lagd(fet('AU_W_G_GAP')) + pv('au_w_G_ss'))), ...
     lw(pv('au_w_c')*cur(fet('AU_TAU_GST_GAP'))), lw(pv('au_w_bG_payg')*cur(fet('AU_TAU_PAYG_GAP'))), ...
     lw(pv('au_w_bG_cit')*cur(fet('AU_TAU_CIT_GAP'))), lw(cur(fet('AU_REV_RES_GAP'))/100));
frep('  drivers: AU_Y_GAP %+11.4e | AU_I_H_GAP %+11.4e | AU_I_G_GAP %+11.4e | AU_I_F_GAP %+11.4e | AU_REV_RES_GAP %+11.4e\n\n', ...
     lw(cur(fet('AU_Y_GAP'))), lw(cur(fet('AU_I_H_GAP'))), lw(cur(fet('AU_I_G_GAP'))), ...
     lw(cur(fet('AU_I_F_GAP'))), lw(cur(fet('AU_REV_RES_GAP'))));

% ---------------- 3. the de-drift legs ISOLATED (the P1 desk check) ------------------
bh_dd = pv('au_w_c')*(pv('au_g_c')/100 - gC) + pv('au_w_ih')*(pv('au_g_ih')/100 - dlg('AU_IH'));
bf_dd = pv('au_w_ib')*(pv('au_g_ib')/100 - dlg('AU_IB'));
bg_dd = pv('au_w_gc')*(pv('au_g_g')/100 - dlg('AU_G')) + pv('au_w_gi')*(pv('au_g_g')/100 - dlg('AU_IG'));
frep('THE DE-DRIFT LEGS ALONE (late means; the P1 desk prediction was +1.1e-3/+2.3e-4/+4.5e-4):\n');
frep('  B_H de-drift legs  %+12.4e\n', lw(bh_dd));
frep('  B_F de-drift leg   %+12.4e\n', lw(bf_dd));
frep('  B_G de-drift legs  %+12.4e  (raw, BEFORE the stabilizer''s claw-back)\n\n', lw(bg_dd));

% ---------------- 4. the MATERIALITY verdict (pre-registered thresholds) -------------
mat = abs(ct) >= 1e-4 || abs(trwb) >= 1e-4 || any(abs([V.AU_B_F V.AU_B_G V.AU_B_H ...
      V.AU_TAU_G_GAP V.AU_TR_H_REAL_GAP]) >= 1e-3);
frep('MATERIALITY (prereg: beta_ct-leg >= 1e-4 OR host-trwb leg >= 1e-4 OR any gap >= 1e-3):\n');
frep('  VERDICT: %s\n', string(mat));
if mat, frep('\nT4 FISCAL DE-DRIFT PROBE: MATERIAL — branch (iii), the repair proceeds under its prereg\n');
else,   frep('\nT4 FISCAL DE-DRIFT PROBE: IMMATERIAL — branch (ii), recorded, no edit\n'); end
fclose(fid); type(report);

function x = t4_fetch(v, nms, sim0, iv0, last0, T)
    if ismember(v, nms), s = sim0.(v); else, s = iv0.(v); end
    x = s(last0:(last0+T)).data;
    assert(all(isfinite(x)), 't4_probe: %s non-finite', v);
end
