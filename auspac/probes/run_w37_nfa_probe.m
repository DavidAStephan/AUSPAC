% run_w37_nfa_probe — runner for probes/w37_nfa_probe.m (ladder row 3.7), run_w32b_uip_probe.m's shape, plus part (D):
% the PF battery (pf_phase0/2, pf_monetary_irf, pf_e2_e3, pf_gates_auspac, hyb_monetary_irf -- run_pf_battery.m, UNARMED)
% on the stage-applied model, so clause 1's FX walls (fx_ok, FX_Q1_POS_PIN, the fx_phase ratchets, all three regimes)
% are MEASURED before any battery is spent (R35's ground for PF/HY). The pilot already ran monetary_irf.m (R0).
% Meant to run INSIDE `clause3_dryrun.sh --probe`, which supplies C3DRY_OUT and restores every file under auspac/.
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0, 'DefaultFigureVisible', 'off');
w37root = fileparts(fileparts(mfilename('fullpath')));
addpath(w37root); addpath(fullfile(w37root, 'parity')); addpath(fullfile(w37root, 'probes'));
w37od = getenv('C3DRY_OUT');
try
    cd(fullfile(w37root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
    w37_nfa_probe;
    run(fullfile(w37root, 'probes', 'run_pf_battery.m'));   % prints 'PF BATTERY: ABORTED' on failure -> the dry run's PROBE-FAILED
    w37fx = fopen(fullfile(w37od, 'w37_fx_walls.txt'), 'w');
    for w37f = {'parity/monetary_irf_report.txt', 'parity/pf_monetary_irf_report.txt', 'parity/hyb_monetary_irf_report.txt', ...
                'probes/pf_phase2_report.txt'}
        w37src = fullfile(w37root, w37f{1});
        copyfile(w37src, fullfile(w37od, strrep(w37f{1}, '/', '_')));
        w37L = strsplit(fileread(w37src), newline);
        w37hit = w37L(~cellfun('isempty', regexp(w37L, 'FX_Q1_POS_PIN:|FX_PHASE_PIN:|fx_ok|fx_phase_ok|fx_phase hump|VOID|PF PHASE 2|PHASE 2:', 'once')));
        fprintf(w37fx, '==== %s\n%s\n', w37f{1}, strjoin(w37hit, newline));
    end
    fclose(w37fx); type(fullfile(w37od, 'w37_fx_walls.txt'));
catch ME
    fprintf('W37 PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
