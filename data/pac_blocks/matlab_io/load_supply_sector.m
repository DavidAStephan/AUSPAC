function S = load_supply_sector()
%LOAD_SUPPLY_SECTOR  Load the sectoral supply-side data the mining/dwelling
%   estimators read from archive/supply_data_sector.mat (the only .mat input).
%   Returns the struct of saved variables. NOTE: callers use the already-LOG
%   '*_lvl' fields (do NOT re-log) — never the '*_level' fields. A reconstructed
%   quarter grid starting 1990Q1 is added as S.yq so callers need not re-hardcode
%   it (length inferred from the first vector field).
S = load(fullfile(auspac_root(), 'archive', 'supply_data_sector.mat'));
fn = fieldnames(S);
nQ = 0;
for i = 1:numel(fn)
    x = S.(fn{i});
    if isnumeric(x) && isvector(x), nQ = max(nQ, numel(x)); end
end
if nQ > 0
    S.yq = (1990*4 + 1) + (0:nQ-1)';   % 1990Q1, 1990Q2, ... in year*4+quarter keys
end
end
