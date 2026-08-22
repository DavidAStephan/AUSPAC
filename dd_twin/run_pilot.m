% run_pilot — dd-twin consumption-pilot orchestrator (register §1.-69 §4 block 0,
% extended at §1.-70 Step 1 part 2 with the Design II composite target).
% Sequence: data bridge -> Design II mint on the production companion -> block
% estimation -> aggregate joint model -> pilot gate.
% Run from anywhere: matlab -batch "run('dd_twin/run_pilot.m')" or -sd dd_twin.
% Judge by the report FILES' final tokens, never the exit code (§1.-66):
%   blocks/consumption_design2_mint.txt   DESIGN II MINT: ALL PASS
%   blocks/consumption_block_report.txt   CONSUMPTION BLOCK: ESTIMATED
%   blocks/policy_block_report.txt        POLICY BLOCK: ESTIMATED
%                                         (⚠ THE TAYLOR RULE since §1.-79 — it was a
%                                          reduced-form AR(2) placeholder until then, and the
%                                          twin's AU_I_GAP was a REAL rate gap where
%                                          production's i_gap is NOMINAL. Both fixed together
%                                          because the second blocked the first.)
%   blocks/financial_block_report.txt     FINANCIAL BLOCK: ESTIMATED
%   blocks/mining_block_report.txt        MINING BLOCK: ESTIMATED
%   blocks/business_inv_block_report.txt  BUSINESS INV BLOCK: ESTIMATED
%   gates/pilot_gate_report.txt           PILOT GATE: ALL PASS
%   parity/monetary_irf_report.txt        PARITY 1 ... (a MISS here is expected and
%                                         attributed — read the report, not the token)
%   blocks/dwelling_block_report.txt      DWELLING BLOCK: ESTIMATED
%   blocks/employment_block_report.txt    EMPLOYMENT BLOCK: ESTIMATED
%   blocks/prices_block_report.txt        PRICES BLOCK: ESTIMATED
%   blocks/wages_block_report.txt         WAGES BLOCK: ESTIMATED
%   blocks/exports_block_report.txt       EXPORTS BLOCK: ESTIMATED
%   blocks/imports_block_report.txt       IMPORTS BLOCK: ESTIMATED
%   blocks/supply_block_report.txt        SUPPLY BLOCK: ESTIMATED
%   blocks/fiscal_block_report.txt        FISCAL BLOCK: ESTIMATED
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

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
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
        make_design2(S5(i5), fullfile(root, '..', 'dynare', 'aux'), fullfile(root, 'blocks'));
        cd(fullfile(root, 'blocks'));
        D5{i5} = design2_mint(S5(i5));
    end
    step5_report(root, D5);

    fprintf('=== PILOT step 3: consumption block estimation (composite target) ===\n');
    cd(fullfile(root, 'blocks'));
    consumption;

    fprintf('=== PILOT step 4: policy block estimation (Step 2 minimal addition) ===\n');
    cd(fullfile(root, 'blocks'));
    policy;

    fprintf('=== PILOT step 4b: financial / FX block (Phase A, term structure + FX) ===\n');
    cd(fullfile(root, 'blocks'));
    financial;   % AFTER policy: the EH weights are derived from its estimated AR(2)

    fprintf('=== PILOT step 4c: supply / slack block (§1.-75, the Okun relation) ===\n');
    cd(fullfile(root, 'blocks'));
    supply;   % BEFORE every block that reads AU_Y_GAP or AU_U_GAP

    fprintf('=== PILOT step 5: mining block estimation (Step 3, kind=dl) ===\n');
    cd(fullfile(root, 'blocks'));
    mining;

    fprintf('=== PILOT step 6: business investment block (Step 4, Design II) ===\n');
    cd(fullfile(root, 'blocks'));
    business_inv;

    fprintf('=== PILOT step 7a: dwelling investment block (Step 4, Design II) ===\n');
    cd(fullfile(root, 'blocks'));
    dwelling;

    fprintf('=== PILOT step 7b: employment block (Step 4, SIMPLE kind=dd) ===\n');
    cd(fullfile(root, 'blocks'));
    employment;

    fprintf('=== PILOT step 7c: price block (Step 4, Design II, three components) ===\n');
    cd(fullfile(root, 'blocks'));
    prices;

    fprintf('=== PILOT step 7d: wage block (Phase B, closes the wage -> ULC -> price loop) ===\n');
    cd(fullfile(root, 'blocks'));
    wages;

    fprintf('=== PILOT step 7e: trade blocks (Phase C, exports then imports) ===\n');
    cd(fullfile(root, 'blocks'));
    exports;
    cd(fullfile(root, 'blocks'));
    imports;

    fprintf('=== PILOT step 7f: fiscal block (§1.-75, the last §4 block) ===\n');
    cd(fullfile(root, 'blocks'));
    fiscal;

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
