function [ry, how] = auspac_ref_year(pd, gp)
% auspac_ref_year -- ROW IS1 (programme IS, register §1.-1139): the ABS chain-volume REFERENCE YEAR (July-June, returned as its June year), FOUND
% from the data. Called by data/build_sector_layer.m and blocks/fiscal.m, which re-base their price levels to 1 over it.
% THE RULE: the financial year in which the ABS household-consumption implicit price deflator (A2303940R, 5206) averages 100 -- an IPD is 100
% in the reference year by construction -- cross-checked on the business-investment and import IPDs (data/abs_expenditure_deflators_q.csv).
% [superseded 2026-11-06, ROW IS1] the year minimising |GDP - GVA - TLS - SD|: chain volumes add up exactly in the years AFTER the reference
% year as well, so that rule chose 2025-26 over 2024-25 on rounding (gaps 3.59e-07 vs 3.68e-07) while the reference year is 2023-24 (gap
% 6.6e-05); every sector's nominal VA was off by its own price change since 2023-24 (mining x1.12, farm x0.80).
% pd: datetime vector of the sector panel's quarters; gp: its additivity gap (used only by the A2 branch, unchanged).
% A2 (register §1.-715, the principal's ruling) is KEPT: under AUSPAC_DATA_END the latest complete July-June year of the panel.
if isfinite(auspac_data_end())
    ry = NaN;
    for y = min(2015, year(pd(end)) - 1):year(pd(end))
        w = (pd >= datetime(y-1, 7, 1)) & (pd <= datetime(y, 6, 30));
        if sum(w) == 4 && all(isfinite(gp(w))), ry = y; end
    end
    assert(isfinite(ry), 'auspac_ref_year A2: no complete July-June year in the panel'); how = 'A2 (AUSPAC_DATA_END: the latest complete year)';
    return
end
[hd, hv] = get_series('A2303940R');
fy = year(hd) + (month(hd) >= 7); best = Inf; ry = NaN;
for y = unique(fy(:))'
    w = fy == y & isfinite(hv);
    if sum(w) == 4 && abs(mean(hv(w)) - 100) < best, best = abs(mean(hv(w)) - 100); ry = y; end
end
assert(isfinite(ry) && best < 0.25, 'auspac_ref_year IS1: no financial year in which the HFCE IPD averages 100 (closest %.3f off)', best);
T = readtable(fullfile(fileparts(fileparts(mfilename('fullpath'))), 'data', 'abs_expenditure_deflators_q.csv'), 'TextType', 'string');
ty = str2double(extractBefore(T.date, 'Q')); tq = str2double(extractAfter(T.date, 'Q'));   % '2023Q3' -> the 2023-24 year
w = (ty + (tq >= 3)) == ry;
assert(sum(w) == 4, 'auspac_ref_year IS1: the expenditure deflators do not cover %d-%02d', ry-1, mod(ry, 100));
for c = {'ipd_ib', 'ipd_m'}
    m = mean(T.(c{1})(w));
    assert(abs(m - 100) < 0.25, 'auspac_ref_year IS1 cross-check: %s averages %.3f over %d-%02d, not 100 -- the deflators disagree on the reference year', c{1}, m, ry-1, mod(ry, 100));
end
how = sprintf('the ABS IPDs average 100 (HFCE %.3f off; ipd_ib, ipd_m within 0.25)', best);
end
