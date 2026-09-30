function build_house_price_spliced()
% build_house_price_spliced  MATLAB port of archive/tools/splice_housing_prices.py
% Byte-identical reproduction of data/house_price_spliced.csv
% (CRLF line endings, header "date,ph_spliced", date=ISO yyyy-mm-dd, value=%.4f).
%
% Logic:
%   - ABS 6416 RPPI levels (col index 9 zero-based = "Weighted average of eight
%     capital cities", A83728455L) used verbatim from 2003Q3 on.
%   - Pre-2003Q3, backward-chain via ph_long adjacent quarter ratios:
%       spliced[d] = spliced[d_next] * (long[d] / long[d_next]).
%   - Output sorted ascending, ISO dates, %.4f values.

here = fileparts(mfilename('fullpath'));
DATA = here;                                   % this .m lives in data/
LONG_CSV = fullfile(DATA, 'house_price_history_long.csv');
ABS_CSV  = fullfile(DATA, 'abs_rba', 'abs_6416_rppi.csv');
OUT_CSV  = fullfile(DATA, 'house_price_spliced.csv');

% ---- load long series (month-first dates m/d/yyyy, day always 1) ----
[long_d, long_v] = load_long(LONG_CSV);

% ---- load ABS series (day-first dates d/m/yyyy; col idx 9) ----
[abs_d, abs_v] = load_abs(ABS_CSV);

% ---- sort long by date (python sorts long; abs kept in file order) ----
[long_d, si] = sort(long_d);  long_v = long_v(si);

abs_start = abs_d(1);

% ---- build spliced map (parallel key/value arrays keyed by datenum) ----
splicedKeys = abs_d(:);
splicedVals = abs_v(:);

% anchor check
if ~any(long_d == abs_start)
    error('abs_start not in long series -- cannot anchor splice');
end

% pre dates = long dates strictly before abs_start (ascending)
pre_dates = long_d(long_d < abs_start);

% Walk backwards from newest pre-date to oldest
for i = numel(pre_dates):-1:1
    d = pre_dates(i);
    idx = find(long_d == d, 1);      % index in sorted_long
    d_next = long_d(idx + 1);
    ratio = long_v(idx) / long_v(idx + 1);
    ni = find(splicedKeys == d_next, 1);
    v = splicedVals(ni) * ratio;
    splicedKeys(end+1,1) = d; %#ok<AGROW>
    splicedVals(end+1,1) = v; %#ok<AGROW>
end

% ---- write CSV, sorted ascending, CRLF ----
[outKeys, oi] = sort(splicedKeys);
outVals = splicedVals(oi);

fid = fopen(OUT_CSV, 'w');   % text mode; \r\n emitted explicitly
if fid < 0
    error('cannot open %s for writing', OUT_CSV);
end
fprintf(fid, 'date,ph_spliced\r\n');
for k = 1:numel(outKeys)
    dv = datevec(outKeys(k));
    fprintf(fid, '%04d-%02d-%02d,%.4f\r\n', dv(1), dv(2), dv(3), outVals(k));
end
fclose(fid);

fprintf('Wrote %d rows to %s\n', numel(outKeys), OUT_CSV);
end

% =====================================================================
function [dates, vals] = load_long(path)
    dates = zeros(0,1);
    vals  = zeros(0,1);
    fid = fopen(path, 'r');
    if fid < 0, error('cannot open %s', path); end
    % Skip all comment lines (starting with #) and the header line
    while true
        line = fgetl(fid);
        if ~ischar(line), error('no data found in %s', path); end
        if ~startsWith(line, '#'), break; end  % Skip comment lines, stop at data
    end
    while true
        line = fgetl(fid);
        if ~ischar(line), break; end
        parts = split_keep(line, ',');
        if isempty(parts) || isempty(strtrim(parts{1}))
            continue;
        end
        p = split_keep(strtrim(parts{1}), '/');
        m = str2double(p{1});
        y = str2double(p{3});
        dates(end+1,1) = datenum(y, m, 1); %#ok<AGROW>
        vals(end+1,1)  = str2double(strtrim(parts{2})); %#ok<AGROW>
    end
    fclose(fid);
end

% =====================================================================
function [dates, vals] = load_abs(path)
    dates = zeros(0,1);
    vals  = zeros(0,1);
    fid = fopen(path, 'r');
    if fid < 0, error('cannot open %s', path); end
    allrows = {};
    while true
        line = fgetl(fid);
        if ~ischar(line), break; end
        allrows{end+1,1} = line; %#ok<AGROW>
    end
    fclose(fid);
    % First 10 rows metadata -> start at row 11 (1-based) = python rows[10:]
    for r = 11:numel(allrows)
        parts = split_keep(allrows{r}, ',');
        if isempty(parts) || isempty(parts{1})
            continue;
        end
        p = split_keep(strtrim(parts{1}), '/');
        if numel(p) < 3, continue; end
        d = str2double(p{1});
        m = str2double(p{2});
        y = str2double(p{3});
        if any(isnan([d m y])), continue; end
        if numel(parts) < 10, continue; end
        v = str2double(strtrim(parts{10}));
        if isnan(v), continue; end
        dates(end+1,1) = datenum(y, m, d); %#ok<AGROW>
        vals(end+1,1)  = v; %#ok<AGROW>
    end
end

% =====================================================================
function parts = split_keep(s, delim)
    % Split preserving empty fields (like python str.split), returns cellstr.
    parts = regexp(s, regexptranslate('escape', delim), 'split');
end
