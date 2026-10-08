% scale_ladder_r0.m -- ROW DB4.6 (register §1.-746): THE SHOCK-SCALE LADDER, R0 (the forward regimes are a separate run). For the policy
% rate at ±50/±100/±200/±300 bp, commodity prices at ±5/10/20/40 %, world demand at ±1/2/4 % and government consumption at 1/2/4 % of
% GDP: solved (route), the GDP peak within Q1..Q40, the reversion at T (|GDP dev| at T = 200 relative to the peak), and LINEARITY = the GDP
% peak divided by the shock size, printed as a ratio to the unit shock's (+100 bp, +10 %, +1 %, +1 % GDP). The report states the range
% of each shock inside which the ratio stays within 10 % of the unit value: the tool's stated validity range (DISCLOSURES line 34).
% CWD contract auspac/model; writes auspac/probes/scale_ladder_report.txt; judge by 'SCALE LADDER (R0): DONE'.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'scale_ladder_r0: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<GVMIS>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[~, sha] = system('git hash-object consumption_joint.mod'); sha = strtrim(sha); T = 200; W = 40;
evalc('[init, innov0, exon, last] = auspac_baseline(T);'); s0 = simul_backward_model(init, T, innov0); rs = last:(last+T);
y0 = s0.AU_YER(rs).data; gshare = 0.04373137;   % the class table's +1 % of GDP government impulse (eps_g impulse on res_AU_G)
FAM = {'policy rate (bp, 1 quarter)', [{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')], [-300 -200 -100 -50 50 100 200 300], 0.25/100, 100, 'res';
       'commodity prices (%, permanent)', {'res_AU_PCOM_BAR'}, [-40 -20 -10 -5 5 10 20 40], 1, 10, 'reslog';
       'world demand (%, permanent)', {'AU_WDR_L'}, [-4 -2 -1 1 2 4], 0.01, 1, 'level';
       'government consumption (% of GDP at peak)', {'res_AU_G'}, [1 2 4], gshare, 1, 'res'};
fid = fopen(fullfile(root, 'probes', 'scale_ladder_report.txt'), 'w'); p = @(varargin) fprintf(fid, varargin{:});
p('SCALE LADDER (ROW DB4.6) | R0 | model %s | T = %d, GDP peak within Q1..Q%d | run %s\n', sha(1:12), T, W, char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
p('LINEARITY = (GDP peak / shock size) relative to the unit shock; the VALIDITY RANGE is where it stays within 10 %% of the unit value.\n\n');
VALID = {};
for f = 1:size(FAM, 1)
    name = FAM{f, 1}; ex = FAM{f, 2}; sizes = FAM{f, 3}; per = FAM{f, 4}; unit = FAM{f, 5}; kind = FAM{f, 6};
    p('%s\n%8s %10s %8s %12s %12s %10s\n', name, 'size', 'GDP peak %', '@Q', 'GDP @T %', 'peak/size', 'ratio');
    pk = nan(size(sizes)); ratio = nan(size(sizes)); okall = true;
    for k = 1:numel(sizes)
        X = innov0.data; sz = sizes(k);
        for e = ex
            ie = find(strcmp(exon, e{1}), 1);
            switch kind
              case 'res',    X(1, ie) = X(1, ie) + sz*per;
              case 'reslog', X(1, ie) = X(1, ie) + log(1 + sz/100);
              case 'level',  X(:, ie) = X(:, ie) + sz*per;
            end
        end
        try
            s1 = simul_backward_model(init, T, dseries(X, last+1, exon)); g = 100*(log(s1.AU_YER(rs).data) - log(y0));
            [~, i] = max(abs(g(2:W+1))); pk(k) = g(i+1); gT = g(end); ratio(k) = pk(k)/sz;
            p('%+8g %+10.4f %8d %+12.4f %+12.5f', sz, pk(k), i, gT, ratio(k));
        catch err
            okall = false; p('%+8g %10s %8s %12s %12s   NOT SOLVED: %s', sz, 'n/a', '-', '-', '-', strtok(err.message, newline));
        end
        p('\n');
    end
    iu = find(sizes == unit, 1); ru = ratio(iu);
    rel = ratio/ru; inside = abs(rel - 1) <= 0.10;
    for k = 1:numel(sizes), if isfinite(rel(k)), p('%8s %+8g: ratio to unit %.3f %s\n', '', sizes(k), rel(k), ternary(inside(k), 'inside 10 %', 'OUTSIDE 10 %')); end, end
    lo = min(sizes(inside)); hi = max(sizes(inside)); VALID{end+1} = sprintf('%s: %+g .. %+g', name, lo, hi); %#ok<AGROW>
    p('  validity range (ratio within 10 %% of the unit shock, R0): %+g .. %+g%s\n\n', lo, hi, ternary(okall, '', '  (some sizes NOT SOLVED)'));
end
p('VALIDITY RANGES (R0): %s\n', strjoin(VALID, ' | '));
p('SCALE LADDER (R0): DONE\n'); fclose(fid);
function s = ternary(c, a, b), if c, s = a; else, s = b; end, end
