function m = auspac_min_obs(n)
% auspac_min_obs -- E1 of the forecast evaluation (register §1.-715): a sample-count wall written for the full panel ("> 100 finite
% quarters"), shifted by the quarters AUSPAC_DATA_END removed. m = n when the variable is unset (production: every wall unchanged).
% Under a cut-off the wall keeps its record-vintage MARGIN: m = n - (last quarter of the untruncated manual panel - the cut-off).
% Its integrity job (catching a broken read or a failed date join, which loses most of a series) survives; its sample-sufficiency
% job is exactly what the recursive tier T2 measures, so it must not abort an early origin by construction (E2 §5).
[k0, ~] = auspac_data_end();
if ~isfinite(k0), m = n; return, end
persistent kend
if isempty(kend)
    P = readtable(fullfile(fileparts(mfilename('fullpath')), '..', 'data', 'manual_data_quarterly.csv'));
    d = P.date(end); kend = year(d)*4 + floor((month(d)-1)/3);
end
m = n - max(0, kend - k0);
end
