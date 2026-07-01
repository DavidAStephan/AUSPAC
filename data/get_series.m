function [dates, vals] = get_series(name, freq)
%GET_SERIES  Read ONE named series from the consolidated model-data CSVs -- the SINGLE SOURCE OF TRUTH
%   for building the model (estimation + calibration). No ABS/RBA/FRED reads.
%
%   [dates, vals] = get_series('A2304402X')          % search quarterly then annual
%   [dates, vals] = get_series('k_total_chain','A')  % force annual ('Q' quarterly)
%
%   The consolidated files (data/model_data_quarterly.csv, data/model_data_annual.csv) are produced by
%   build_model_data.m from the raw sources and thereafter maintainable BY HAND. Column 1 is 'date'
%   (yyyy-mm-dd); every other column is a raw series keyed by its canonical name (ABS/FRED series ID where one
%   exists, else a descriptive name -- see the manifest in build_model_data.m).
    here = fileparts(mfilename('fullpath'));
    files = {'model_data_quarterly.csv','model_data_annual.csv'};
    if nargin>=2
        if upper(freq)=="A", files = files(2); elseif upper(freq)=="Q", files = files(1); end
    end
    for k = 1:numel(files)
        p = fullfile(here, files{k});
        if exist(p,'file')~=2, continue; end
        T = readtable(p, 'VariableNamingRule','preserve');
        vn = T.Properties.VariableNames;
        j = find(strcmp(vn, name), 1);
        if isempty(j), j = find(strcmp(vn, matlab.lang.makeValidName(name)), 1); end  % digit-leading names stored x-prefixed
        if ~isempty(j)
            dcol = vn{1};                                   % first column is the date
            dates = datetime(string(T.(dcol)), 'InputFormat','yyyy-MM-dd');
            vals  = T{:, j};
            return;
        end
    end
    error('get_series:notfound', 'series "%s" not in model_data_{quarterly,annual}.csv (run build_model_data.m or add it)', name);
end
