% b37_openloop_probe -- ROW 3.7's pre-registration MEASUREMENT (no stage applied; HEAD = the landed B2a model). A copy of
% ROW_3_2b_evidence/b32b_openloop_probe.m (same arms, same battery normalisation) with the horizon raised to Q60 (every
% certified quarter) and the NFA block's inputs added: AU_X_GAP, the aggregate import gap's two halves (AU_M_O, log AU_M),
% AU_QM_GAP and AU_NFA_BAR. b37_openloop.py evaluates production's NFA leg on these paths, alone (3.7) and on top of
% 3.2b's belief literal (3.2c). Original header follows.
% For every PRIMARY arm of shock_defs('equivalence'), scaled exactly as the equivalence battery scales it
% (the two-pass normalisation, verbatim from equivalence_battery.m), dump the Q1..Q40 deviation paths of the
% two PV literals and of every regressor they read -- the eleven LIVE belief-slot states, their eleven AU_BS_*
% counterparts, and the realised terms -- to a long CSV. b2_openloop.py then evaluates each literal both ways.
% OPEN-LOOP: the belief-read literal is NOT fed back; this sizes the FIRST-ROUND change B2 makes, per shock,
% and cannot see the closed-loop response (the dry run measures that).
% Run by NAME with CWD = auspac/model after `dynare consumption_joint` (run_b37_openloop_probe.m does both).
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'b37_openloop_probe: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
out = fullfile(repo, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'ROW_3_7_evidence', 'b37_openloop_paths.csv');
V = {'AU_PV_YH','AU_PV_U','AU_YH_RATIO','AU_DPCOM','AU_PI_M', ...
     'AU_YHAT_NM','AU_U_GAP','AU_YHAT_DW_GAP','AU_QM_GAP','AU_YHAT_US','AU_YHAT_NMK_GAP','AU_G_GAP', ...
     'AU_I_GAP','AU_PI_GAP','AU_S_GAP_LAG','AU_S_GAP', ...
     'AU_BS_YHAT_NM','AU_BS_U_GAP','AU_BS_YHAT_DW_GAP','AU_BS_QM_GAP','AU_BS_YHAT_US','AU_BS_YHAT_NMK_GAP','AU_BS_G_GAP', ...
     'AU_BS_I_GAP','AU_BS_PI_GAP','AU_BS_S_GAP_LAG','AU_BS_S_GAP','AU_HH_COR', ...
     'AU_S_GAP','AU_S_BAR','AU_I10Y_GAP','AU_PI_US_GAP','AU_I_US','AU_IBAR_US','AU_PCOM_L','AU_PCOM_BAR', ...
     'AU_X_GAP','AU_M_O','AU_M','AU_NFA_BAR'};   % ROW 3.7: the NFA block's inputs (AU_QM_GAP is already listed)
T = 200; Q = 60;
IX = readtable(fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'shock_index.csv'), 'TextType', 'string');
[init, innov0, exon, last] = auspac_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
rs = (last+1):(last+T);
SE = shock_defs('equivalence'); SE = SE([SE.primary]);
fid = fopen(out, 'w'); fprintf(fid, 'shock,var,q,value\n');
for k = 1:numel(SE)
    sh = SE(k); target = IX.target_size(strcmp(IX.shock, sh.cert));
    p1 = 1.0; s1 = [];
    while true
        try
            s1try = shock_run_arm(sh, p1, innov0, exon, init, T, last);
            if all(isfinite(s1try.AU_YER(rs).data)), s1 = s1try; break; end
        catch
        end
        p1 = p1 / 100; assert(p1 >= 1e-8, 'b37_openloop_probe: pass-1 failed for %s', sh.cert);
    end
    b1 = shock_base_of(sh.base_kind, s1, sim0, rs, last) / p1;
    scale = target / b1; npass = 1;
    while true
        s1 = shock_run_arm(sh, scale, innov0, exon, init, T, last);
        b2 = shock_base_of(sh.base_kind, s1, sim0, rs, last); npass = npass + 1;
        if abs(b2 - target)/abs(target) < 0.01 || npass >= 4, break, end
        scale = scale * target / b2;
    end
    for j = 1:numel(V)
        x = s1.(V{j})(rs).data - sim0.(V{j})(rs).data;
        if strcmp(V{j}, 'AU_HH_COR'), x = 100*(log(s1.AU_HH_COR(rs).data) - log(sim0.AU_HH_COR(rs).data)); end
        if strcmp(V{j}, 'AU_M'), x = log(s1.AU_M(rs).data) - log(sim0.AU_M(rs).data); end   % ROW 3.7: a LOG deviation (fraction), as AU_M_O
        for q = 1:Q, fprintf(fid, '%s,%s,%d,%.17g\n', sh.cert, V{j}, q, x(q)); end
    end
    fprintf('b37_openloop_probe: %s scaled %+.6g (%d passes)\n', sh.cert, scale, npass);
end
fclose(fid);
fprintf('3.7 OPEN-LOOP PROBE: wrote %s\n', out);
