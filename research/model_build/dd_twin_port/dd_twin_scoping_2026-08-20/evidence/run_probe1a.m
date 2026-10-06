% run_probe1a.m — Probe 1a: Zimic toy as-is on Dynare 7.0-arm64 / MATLAB R2026a.
% Only path-separator fixes applied (Windows '\' -> '/'); everything else verbatim.
% Judge by the report tokens below, never the exit code (teardown segfault trap, §1.-66).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;   % adds the dseries/reporting submodules the bare addpath misses
try
    fprintf('=== PROBE1A: consumption.m (estimation leg) ===\n');
    consumption;
    fprintf('PROBE1A_ESTIMATION_LEG: PASS\n');
catch ME
    fprintf('PROBE1A_ESTIMATION_LEG: FAIL\n');
    fprintf('%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
    exit(1);
end
try
    set(0,'DefaultFigureVisible','off');
    fprintf('=== PROBE1A: driver_forecast.m (aggregate + inversion + simulation leg) ===\n');
    driver_forecast;
    fprintf('PROBE1A_FORECAST_LEG: PASS\n');
    fprintf('PROBE1A: ALL LEGS PASS\n');
catch ME
    fprintf('PROBE1A_FORECAST_LEG: FAIL\n');
    fprintf('%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
