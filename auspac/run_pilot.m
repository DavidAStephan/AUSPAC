% run_pilot — AUSPAC consumption-pilot orchestrator (register §1.-69 §4 block 0,
% extended at §1.-70 Step 1 part 2 with the Design II composite target).
% Sequence: data bridge -> Design II mint on the production companion -> block
% estimation -> aggregate joint model -> pilot gate.
% Run from anywhere: matlab -batch "run('auspac/run_pilot.m')" or -sd auspac.
% Judge by the report FILES' final tokens, never the exit code (§1.-66):
%   blocks/consumption_design2_mint.txt   DESIGN II MINT: ALL PASS
%   blocks/consumption_block_report.txt   CONSUMPTION BLOCK: ESTIMATED
%   blocks/policy_block_report.txt        POLICY BLOCK: PORTED
%                                         (⚠ THE TAYLOR RULE since §1.-79 — it was a
%                                          reduced-form AR(2) placeholder until then, and the
%                                          AUSPAC's AU_I_GAP was a REAL rate gap where
%                                          production's i_gap is NOMINAL. Both fixed together
%                                          because the second blocked the first.
%                                          ⚠⚠ THE TOKEN MOVED AT P54, from ESTIMATED: the
%                                          three speeds are now PORTED (production's
%                                          lambda_i/alpha_i_live/beta_u, READ) under the
%                                          §1.-136 FULL FIDELITY FIRST ruling. The native OLS
%                                          still runs every cycle, as a COMPARATOR.)
%   blocks/financial_block_report.txt     FINANCIAL BLOCK: PORTED
%                                         (⚠ since rule P65 (R4): production's OWN s_gap equation
%                                          (au_pac.mod:2878) — rho_s/alpha_s_uip/alpha_s_pi/
%                                          beta_s_tot/alpha_s_rlong, with the fraction->percent
%                                          bridges written out. The 10y EH identity and the
%                                          user-cost speeds are unchanged.)
%   blocks/mining_block_report.txt        MINING BLOCK: PORTED
%                                         (⚠ since rule P63 (R3): b0/b1/b3_ibm, the commodity BAR/GAP split
%                                          (the permanent ToT shock is res_AU_PCOM_BAR), the time-to-build
%                                          capacity chain AU_QNM_CYC, P52's phi_fo income slice.)
%   blocks/business_inv_block_report.txt  BUSINESS INV BLOCK: PORTED
%                                         (⚠ since rule P62 (R3): b0_ib/b1_ib/b2_ib, b3_ib/w_qn_nm on the gap
%                                          change, lambda_kacc on the re-centred Tobin-q gap AU_Q_GAP.)
%   gates/pilot_gate_report.txt           PILOT GATE: ALL PASS
%   parity/monetary_irf_report.txt        PARITY 1 ... (a MISS here is expected and
%                                         attributed — read the report, not the token)
%   blocks/dwelling_block_report.txt      DWELLING BLOCK: PORTED
%                                         (⚠ since rule P61 (R3): b0_ih/b1_ih, b3_ih on diff(AU_Y_GAP),
%                                          kappa_ih_pop on diff(AU_POP_L); au_ih_dy retired at 0.)
%   blocks/employment_block_report.txt    EMPLOYMENT BLOCK: PORTED
%                                         (⚠ since rule P60 (R3): production's host speeds b0_n/b1_n,
%                                          lags b2_n/b3_n, gap leg b5_n/w_qn_nm; a_n_y_w corrected to
%                                          a_n_y/w_qn_nm; au_n_dy retired at 0.)
%   blocks/prices_block_report.txt        PRICES BLOCK: PORTED
%                                         (⚠ WAS "ESTIMATED" until rule P55 (killed) and rule P56 (landed), which port
%                                          production's HOST — b0_pQ / b1_pQ / b2_pQ and the
%                                          gamma_ulc_nm / gamma_uck_nm cost legs. The COMPANION
%                                          half was already paid at §1.-97/-98.)
%   blocks/wages_block_report.txt         WAGES BLOCK: PORTED
%                                         (⚠ SINCE RULE P58 (R3): production's Phillips curve term
%                                          for term, NOT a PAC host any more — P55 measured lambda_w
%                                          inside the dd-PAC host diverging the PF seed; P56 measured
%                                          the price block's pibar netting needing this block's
%                                          pibar indexation. wages.mod's header has the map.)
%   blocks/exports_block_report.txt       EXPORTS BLOCK: PORTED
%                                         (⚠ since rule P64 (R3): production's growth-form export
%                                          ECM — b0_x/b1_x/b2_x/b3_x, the capacity target leg
%                                          w_x_res*(AU_QNM_CYC+AU_QM_TREND), the crowd-out AU_XDD,
%                                          the mining gap AU_QM_GAP; NOT a PAC host any more.)
%   blocks/imports_block_report.txt       IMPORTS BLOCK: PORTED
%                                         (⚠ since rule P64 (R3): production's growth-form import
%                                          ECM — b0_m_ne/b1_m_ne on the AU_IAD_L target with the
%                                          contemporaneous absorption-growth leg; NOT a PAC host.)
%   blocks/supply_block_report.txt        SUPPLY BLOCK: ESTIMATED
%   blocks/fiscal_block_report.txt        FISCAL BLOCK: PORTED
%                                         (⚠ since rule P66 (R4): production's OWN govt-consumption
%                                          ECM (au_pac.mod:3098) — b0_g/rho_g/g_g with phi_g = 0
%                                          ASSERTED; and the target now reads POTENTIAL output
%                                          AU_YSTAR_L, not lagged ACTUAL GDP, which is what pays
%                                          the ledger's C-2 opposite-sign-by-construction row.)
%   parity/govt_shock_report.txt          PARITY 3 (1pp government spending)
%   parity/tot_parking_report.txt         PARITY 2 (permanent ToT parking): WALL FAILURE — T7 LEVEL WALL
%                                         (⚠ EXPECTED since §1.-104: the new LEVEL wall fails by design on
%                                          the +6 % no-shock boom until the §1.-103/-104 pay lands; T1-T6
%                                          must still read PASS. Previously, and again once paid:)
%   parity/tot_parking_report.txt         PARITY 2 (permanent ToT parking): ALL WALLS PASS
%                                         (these ARE walls — long-run identities, not comparisons)
%                                         ⚠ GREEN SINCE §1.-82 (the commodity drift removed): the
%                                         baseline stopped degenerating, T_valid 168 -> 520 now
%                                         OUTLASTS the mining EC's Q346, and T2/T3 — UNAVAILABLE
%                                         since §1.-77 — are evaluated for the first time and pass
%                                         (long-run elasticity = theta_ibm to 5e-8). ⚠⚠ T6's pass
%                                         does NOT pay the NAIRU debt: the slack gap still diverges
%                                         (-0.132pp @Q346, widening). T6 failed §1.-78..§1.-81 at
%                                         1.5e-02 mostly because it was read off a baseline where
%                                         mining compounded at +1%/q; the NON-STRUCTURAL NAIRU
%                                         (§1.-76) remains the named debt, now 2.2e-03-sized —
%                                         under the 5e-3 wall, not absent. Full diagnosis in the
%                                         report itself. NOT to be widened, in either direction.
%   blocks/step5_belief_layer_report.txt  STEP 5 BELIEF LAYER: ALL PASS
%   parity/cutover_package_report.txt     CUTOVER PACKAGE (§6 items 1, 4, part 5): ALL WALLS PASS
%   probes/pac_host_probe_report.txt      PAC HOST PROBE: REPRODUCED, CONTROL PASSES
%                                         (a preprocessor bug, deliberately reproduced — the
%                                          crash leg MUST fail to compile and the control MUST not)

addpath(fullfile(fileparts(fileparts(mfilename('fullpath'))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(mfilename('fullpath'));
addpath(root);                              % pval.m — the live-M_ parameter reader

try
    fprintf('=== PILOT step 1: data bridge ===\n');
    run(fullfile(root, 'data', 'build_dbase.m'));

    fprintf('=== PILOT step 2: DESIGN II mint on the production 23-state companion ===\n');
    cd(fullfile(root, 'blocks'));
    consumption_design2;

    fprintf('=== PILOT step 2b: STEP 5 — Design II across the other FIVE production companions ===\n');
    cd(fullfile(root, 'blocks'));
    addpath(fullfile(root, 'blocks'));
    S5 = design2_spec();
    D5 = cell(numel(S5),1);
    for i5 = 1:numel(S5)
        make_design2(S5(i5), fullfile(root, '..', 'archive', 'aux'), fullfile(root, 'blocks'));
        cd(fullfile(root, 'blocks'));
        D5{i5} = design2_mint(S5(i5));
    end
    step5_report(root, D5);

    fprintf('=== PILOT step 3: consumption block estimation (composite target) ===\n');
    cd(fullfile(root, 'blocks'));
    consumption;

    fprintf('=== PILOT step 4: policy block — Taylor rule, speeds PORTED (P54) ===\n');
    cd(fullfile(root, 'blocks'));
    policy;

    % ⭐ LADDER ROW 2.4b (2026-09-03, PREREG_2_4B_UCK_TERMS_T14.md): THE ORDER CHANGED HERE. The financial
    % block's user-cost law now reads prices' AU_P_IB_L / AU_P_QNM_L (production's rp_k) and fiscal's
    % AU_TAU_CIT_GAP, so the block runs at 7c-ii, AFTER prices. Measured (prereg §0.1): of the 23 series
    % financial.m writes, blocks between 4b and 7c read exactly two (AU_PIBAR_US: mining; AU_S_BAR: prices),
    % both data-only -- hoisted to financial_anchors.m here, asserted identical in financial.m (C2a/C2b).
    % [superseded] 4b financial (AFTER policy: the EH weights are derived from au_taylor_rho, which P54
    % moved from the native estimate to production's lambda_i -- still true at 7c-ii).
    fprintf('=== PILOT step 4b: financial anchors (row 2.4b hoist: AU_PIBAR_US, AU_S_BAR; the block itself runs at 7c-ii) ===\n');
    cd(fullfile(root, 'blocks'));
    financial_anchors;

    fprintf('=== PILOT step 4c: supply / slack block (§1.-75, the Okun relation) ===\n');
    cd(fullfile(root, 'blocks'));
    supply;   % BEFORE every block that reads AU_Y_GAP or AU_U_GAP

    fprintf('=== PILOT step 5: mining block estimation (Step 3, kind=dl) ===\n');
    cd(fullfile(root, 'blocks'));
    mining;

    fprintf('=== PILOT step 6: business investment block (Step 4, Design II) ===\n');
    cd(fullfile(root, 'blocks'));
    business_inv;

    % ⭐ LADDER ROW 2.3b (2026-09-03, PREREG_2_3B_A_IH_PNEW_ORDERING.md): THE ORDER CHANGED HERE.
    % The dwelling block's live target now reads prices' AU_P_IH_L / AU_P_C_L (the a_ih_pnew leg), and
    % prices reads dwelling's AU_PI_Q_DW (the rent term of AU_PI_AU) — a cycle if the two blocks are
    % swapped. Measured (§1.-295): AU_PI_Q_DW's history reads only step-1 data and two ported
    % parameters, and NOTHING else that runs before prices reads a dwelling-produced series. So the
    % deflator HISTORY is hoisted to 7a (dwelling_deflator.m, no model), prices keeps 7c, and the
    % dwelling block runs at 7d. [superseded] 7a dwelling, 7b employment, 7c prices, 7d wages.
    fprintf('=== PILOT step 7a: dwelling deflator history (row 2.3b hoist; the block itself runs at 7d) ===\n');
    cd(fullfile(root, 'blocks'));
    dwelling_deflator;

    fprintf('=== PILOT step 7b: employment block (Step 4, SIMPLE kind=dd) ===\n');
    cd(fullfile(root, 'blocks'));
    employment;

    fprintf('=== PILOT step 7c: price block (Step 4, Design II, three components) ===\n');
    cd(fullfile(root, 'blocks'));
    prices;

    fprintf('=== PILOT step 7c-i: CIT-gap history (row 2.4b hoist; fiscal.m rebuilds and asserts it at 7g) ===\n');
    cd(fullfile(root, 'blocks'));
    fiscal_cit_history;

    fprintf('=== PILOT step 7c-ii: financial / FX block (Phase A, term structure + FX; AFTER prices since row 2.4b) ===\n');
    cd(fullfile(root, 'blocks'));
    financial;   % AFTER policy (EH weights from au_taylor_rho) AND after prices / fiscal_cit_history (row 2.4b)

    fprintf('=== PILOT step 7d: dwelling investment block (Step 4, Design II; AFTER prices since row 2.3b) ===\n');
    cd(fullfile(root, 'blocks'));
    dwelling;

    fprintf('=== PILOT step 7e: wage block (Phase B, closes the wage -> ULC -> price loop) ===\n');
    cd(fullfile(root, 'blocks'));
    wages;

    fprintf('=== PILOT step 7f: trade blocks (Phase C, exports then imports) ===\n');
    cd(fullfile(root, 'blocks'));
    exports;
    cd(fullfile(root, 'blocks'));
    imports;

    fprintf('=== PILOT step 6y: pre-fiscal layer pass (ROW NL5-D1: AU_YEN/AU_SHE_G/AU_SHE_IG/AU_GOS_M/AU_VN_M\n             must exist before fiscal reads AU_YEN; run_isolated keeps its locals off this script''s workspace) ===\n');
    setenv('AUSPAC_LAYER_PASS', 'pre');
    run_isolated(fullfile(root, 'data', 'build_sector_layer.m'));

    fprintf('=== PILOT step 7f2: ROW SP.J (R238) -- the terms-of-trade gains in the consumption target''s history, BEFORE fiscal reads it ===\n');
    addpath(fullfile(root, 'model')); apply_tg_history(root); rmpath(fullfile(root, 'model'));   % model/ is otherwise put on the path only at step 7
    fprintf('=== PILOT step 7g: fiscal block (§1.-75, the last §4 block) ===\n');
    cd(fullfile(root, 'blocks'));
    fiscal;

    fprintf('=== PILOT step 6z: STAGE M1 -- the five-sector value-added history (AFTER the last block: it reads every block''s series) ===\n');
    setenv('AUSPAC_LAYER_PASS', 'final');
    run(fullfile(root, 'data', 'build_sector_layer.m'));

    auspac_cut_guard(fullfile(root, 'data', 'dbase.mat'));           % E1 (register 1.-715): no-op unless AUSPAC_DATA_END is set
    auspac_cut_guard(fullfile(root, 'data', 'dbase_updated.mat'));

    fprintf('=== PILOT step 7: aggregate + compile joint model ===\n');
    cd(fullfile(root, 'model'));
    build_joint;

    fprintf('=== PILOT step 8: gates ===\n');
    addpath(fullfile(root, 'gates'));
    pilot_gate;   % CWD stays model/ (the script's documented contract)

    fprintf('=== PILOT step 9: parity exercises ===\n');
    addpath(fullfile(root, 'parity'));
    monetary_irf; % CWD stays model/ (same contract as the gate)
    tot_parking;
    govt_shock;
    cutover_package;   % scoping §6 items 1 and 4 (§1.-76)

    fprintf('=== PILOT step 10: preprocessor-bug probe (§1.-73) ===\n');
    cd(fullfile(root, 'probes'));
    addpath(fullfile(root, 'probes'));
    run_pac_host_probe;   % one leg is EXPECTED to fail to compile; the probe catches it
catch ME
    fprintf('PILOT: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
