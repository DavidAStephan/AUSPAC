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
            % E1 of the dd forecast evaluation (register §1.-715): AUSPAC_DATA_END=<YYYYQn> drops every observation dated after
            % the cut-off; an ANNUAL observation survives only if its whole year is observed. Unset = untouched (production).
            ce = strtrim(getenv('AUSPAC_DATA_END'));
            if ~isempty(ce)
                tk = regexp(ce, '^(\d{4})Q([1-4])$', 'tokens', 'once');
                assert(~isempty(tk), 'get_series: AUSPAC_DATA_END must be YYYYQn, got ''%s''', ce);
                k0 = str2double(tk{1})*4 + str2double(tk{2}) - 1;
                if contains(files{k}, 'annual'), kk = year(dates)*4 + 3; else, kk = year(dates)*4 + floor((month(dates)-1)/3); end
                keep = ~(kk > k0); dates = dates(keep); vals = vals(keep);
            end
            return;
        end
    end
    error('get_series:notfound', 'series "%s" not in model_data_{quarterly,annual}.csv (run build_model_data.m or add it)', name);
end
