function w = auspac_fuel_weight()
% auspac_fuel_weight -- ROW FW (register §1.-1117): fuels and lubricants as a share of goods and services imports, the sample mean from 1993Q2 of
% data/fuel_import_share_q.csv (data/build_fuel_import_share.py, ABS 5302). It replaces the reference's w_m_e = 0.05, which had no source.
f = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'data', 'fuel_import_share_q.csv');
T = readtable(f, 'TextType', 'string');
s = T.share(T.quarter >= "1993-Q2");
assert(numel(s) > 120 && all(isfinite(s) & s > 0 & s < 0.25), 'auspac_fuel_weight: data/fuel_import_share_q.csv is short or out of range');
w = mean(s);
end
