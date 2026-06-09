function [yq, vals] = load_commodity_quarterly(file, colIndex)
%LOAD_COMMODITY_QUARTERLY  Quarterly-mean of the RBA i02 commodity-price index.
%   [yq, vals] = load_commodity_quarterly(file)            % col 2 = A$ (GRCPAIAD)
%   [yq, vals] = load_commodity_quarterly(file, colIndex)  % e.g. 4 = US$/world
%   Reads the 'Data' sheet, coerces (date, value), and averages the monthly index
%   to quarters (the ~8-line monthly->quarter block repeated across the mining /
%   tot-fiscal scripts). DEFAULT column 2 is the A$ index the model's pcom uses —
%   NEVER the SDR/US$/Rural columns unless explicitly requested.
if nargin < 2, colIndex = 2; end
T = readtable(file, 'Sheet', 'Data', 'VariableNamingRule', 'preserve');
[d, v] = coerce(T{:,1}, T{:, colIndex});
[yq, vals] = qavg(d, v);
end
