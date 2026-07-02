function [yq, vals] = get_series_yq(name)
%GET_SERIES_YQ  get_series() with a year*4+quarter integer key -- the contract the pac_blocks
%   estimators expect from their local xlsx_series/read_abs_series readers. Sources from the
%   consolidated model-data CSVs (data/model_data_{quarterly,annual}.csv) via get_series, so the
%   estimators read the SINGLE SOURCE OF TRUTH instead of raw ABS/RBA files.
%
%   [yq, vals] = get_series_yq('A2302915V')   % yq = year*4+quarter, vals over the full CSV grid
%
%   Returns the full CSV date grid with NaN where the series is absent (the caller masks, exactly
%   as it did with the raw reader). Byte-identical to the former raw read on every common quarter.
    if isempty(which('get_series'))
        addpath(fullfile(fileparts(mfilename('fullpath')), '..', '..'));
    end
    [d, vals] = get_series(name);
    yq = year(d) * 4 + quarter(d);
end
