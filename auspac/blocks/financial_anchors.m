% financial_anchors — LADDER ROW 2.4b (2026-09-03, PREREG_2_4B_UCK_TERMS_T14.md): TWO of the financial
% block's DATA-ONLY histories, HOISTED to PILOT step 4b so that mining (step 5, reads AU_PIBAR_US) and
% prices (7c, reads AU_S_BAR) can run BEFORE the financial block. From row 2.4b the financial block's
% user-cost law reads prices' AU_P_IB_L / AU_P_QNM_L (production's rp_k leg, au_pac.mod:2774/:2777) and
% fiscal's AU_TAU_CIT_GAP, so the block itself runs at 7c-ii. The EQUATIONS stay in financial.mod
% (ownership and cherrypick unchanged); only these two histories move. financial.m rebuilds BOTH with
% its own code and ASSERTS them identical to 1e-12 with agreeing NaN patterns (control 2.4b-C2a/C2b),
% the dwelling_deflator.m / row 2.3b idiom, so a value changed in one place and not the other is caught.
% ⭐ MEASURED BEFORE THIS WAS WRITTEN (prereg §0.1): financial.m writes 23 series and blocks that run
% between 4b and 7c read exactly these two (AU_S_GAP_LAG is also built by belief_core_dbase.m when
% absent); financial.m itself reads only step-1 data, so moving it later loses no input.
% Inputs: step-1 data (AU_PCOM_BAR from build_dbase.m) and two PORTED constants from model_object.json
% (pi_ss_us, au_pac.mod:2338 family; theta_rer_com, :2381). No compiled model here; prefixed names so
% nothing leaks into the pilot's shared script workspace. Runs with CWD = auspac/blocks/.
h24b_db = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
h24b_PJ = jsondecode(fileread(fullfile('..', '..', 'auspac', 'ported', 'model_object.json')));
h24b_pp = @(nm) h24b_PJ.param(find(strcmp({h24b_PJ.param.name}, nm), 1)).value;
h24b_pp = auspac_fuel_lookup(h24b_pp);   % ROW FW (register §1.-1117): w_m_e, w_m_ne read the ABS fuel share
h24b_nT = h24b_db.nobs;
% (a) AU_PIBAR_US: production's US inflation anchor sits AT its steady state on history (financial.m
%     "HISTORIES" paragraph): a constant series at pi_ss_us, the shock unfired.
h24b_piss_us = h24b_pp('pi_ss_us');
h24b_db.AU_PIBAR_US = dseries(repmat(h24b_piss_us, h24b_nT, 1), h24b_db.dates(1), 'AU_PIBAR_US');
% (b) AU_S_BAR = -theta_rer_com*100*(AU_PCOM_BAR - au_pcom_norm), the M6 s_bar identity on the DECLARED
%     normalisation (the mean of the finite commodity trend, financial.m SB-N1/SB-N2: mean-zero, a pure
%     constant shift). The SAME formula, the SAME series, the SAME norm rule -- asserted equal in financial.m.
h24b_theta = h24b_pp('theta_rer_com');
h24b_pcb   = h24b_db.AU_PCOM_BAR.data;
h24b_norm  = mean(h24b_pcb(isfinite(h24b_pcb)));
h24b_sbar  = -h24b_theta * 100 * (h24b_pcb - h24b_norm);   % the IMMEDIATE part: SB-N1 tests the norm on it
assert(abs(mean(h24b_sbar(isfinite(h24b_sbar)))) < 1e-10, ...
    'financial_anchors (SB-N1): AU_S_BAR mean is %.3e, not 0 -- the norm is off the wrong series', ...
    mean(h24b_sbar(isfinite(h24b_sbar))));
% ROW RV2 (RDP review 2026-12-02, D2; register 1.-1236): the history is the model's two-part law (sbar_two_part.m, the one copy, which build_dbase.m used
% for AU_S_GAP, so RX-C1 below still closes). [superseded: the immediate part alone]
h24b_imm = h24b_sbar; h24b_sbar = sbar_two_part(h24b_pcb, h24b_norm, h24b_theta);
assert(max(abs(h24b_sbar(isfinite(h24b_imm)) - h24b_imm(isfinite(h24b_imm)))) > 0.1, 'financial_anchors ROW RV2: the slower part does not move the history (it is the row''s whole point)');
clear h24b_imm
% ROW N4.2: the FEER leg -au_theta_feer*100*(AU_WDR_DD - AU_WDR_DD_BAR) is IDENTICALLY ZERO on history (the reference equals the fundamental
% there, build_dbase.m), so AU_S_BAR's history is the commodity leg alone, unchanged. theta is printed for the record (feer_theta.m).
h24b_thf = feer_theta(h24b_pp);
h24b_db.AU_S_BAR = dseries(h24b_sbar, h24b_db.dates(1), 'AU_S_BAR');
% ⭐ ROW RX1 CONTROL RX-C1 (R409, §1.-1131): the gap's history is the real TWI net of THIS equilibrium, to machine precision (build_dbase.m built it
% from the same formula and the same norm rule), so the total AU_S_GAP + AU_S_BAR the nominal law and R368 read IS the data.
h24b_rx1c1 = h24b_db.AU_S_GAP.data + h24b_sbar - h24b_db.AU_S_REAL_HIST.data; h24b_rx1k = isfinite(h24b_rx1c1);
assert(sum(h24b_rx1k) > auspac_min_obs(100) && max(abs(h24b_rx1c1(h24b_rx1k))) < 1e-10, 'financial_anchors ROW RX1 (RX-C1): AU_S_GAP + AU_S_BAR is not the real TWI (max %.3e over %d q)', ...
       max(abs(h24b_rx1c1(h24b_rx1k))), sum(h24b_rx1k));
fprintf('financial_anchors ROW RX1 (RX-C1): AU_S_GAP + AU_S_BAR = the real TWI on %d quarters (max %.1e): PASS\n', sum(h24b_rx1k), max(abs(h24b_rx1c1(h24b_rx1k))));
clear h24b_rx1c1 h24b_rx1k
h24b_db.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('financial_anchors (row 2.4b): AU_PIBAR_US (pi_ss_us %.6f) and AU_S_BAR (theta_rer_com %.6f, norm %.6f; ROW N4.2 theta_feer %.6f, leg zero on history) built ahead of mining/prices; financial runs at 7c-ii\n', ...
        h24b_piss_us, h24b_theta, h24b_norm, h24b_thf);
clear h24b_db h24b_PJ h24b_pp h24b_nT h24b_piss_us h24b_theta h24b_pcb h24b_norm h24b_sbar
