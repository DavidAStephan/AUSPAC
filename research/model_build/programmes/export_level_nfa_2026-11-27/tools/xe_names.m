% xe_names.m -- STEP 2 (2026-11-28): what does the estimation dbase carry for an RBA-style real exchange rate regression? A READ: lists names, spans.
% Run from the repo root: matlab -batch "addpath('<this folder>'); xe_names"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
db = dseries('auspac/data/dbase_updated.mat'); nm = db.name;
pat = {'S_REAL', 'S_GAP$', 'S_BAR$', 'PCOM', 'TOT', '^AU_I$', '^AU_I_', 'I_US', 'IBAR', '^AU_PI_AU$', '^AU_PI$', 'PI_US', 'PIBAR', '^AU_PX', '^AU_PM', 'PCM', 'PXG', '_E_L$', 'NFA_GDP', 'I10', 'PV_I_UIP'};
for k = 1:numel(pat)
    hit = nm(~cellfun(@isempty, regexp(nm, pat{k}, 'once')));
    for j = 1:numel(hit)
        v = db.(hit{j}).data; f = find(isfinite(v));
        if isempty(f), fprintf('%-22s all NaN\n', hit{j}); continue; end
        d = db.dates;
        fprintf('%-22s %s..%s  n %3d  mean %+10.4f  sd %9.4f  last %+10.4f\n', hit{j}, char(d(f(1))), char(d(f(end))), numel(f), mean(v(f)), std(v(f)), v(f(end)));
    end
end
fprintf('XE NAMES: DONE (%d names)\n', numel(nm));
