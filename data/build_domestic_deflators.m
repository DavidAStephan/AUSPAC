function build_domestic_deflators()
% build_domestic_deflators.m — regenerate data/au_domestic_deflators_q.csv
% MATLAB port of build_domestic_deflators.py, byte-identical output.
%
% Three ABS 5206 (Table 5) implicit price deflators, quarterly, Seasonally
% Adjusted, no transform, selected by Series ID:
%     dfd_ipd  <- A2303726A
%     gne_ipd  <- A2303727C
%     gdp_ipd  <- A2303730T
% Source: data/abs_rba/abs_5206_ipd.xlsx, sheet Data1 (row10 Series ID,
% row3 Series Type, data from row11). Direct copy, index base ~2022-23=100.

HERE = fileparts(mfilename('fullpath'));
SRC  = fullfile(HERE, 'abs_rba', 'abs_5206_ipd.xlsx');
OUT  = fullfile(HERE, 'au_domestic_deflators_q.csv');

names   = {'dfd_ipd', 'gne_ipd', 'gdp_ipd'};
sids    = {'A2303726A', 'A2303727C', 'A2303730T'};

raw = readcell(SRC, 'Sheet', 'Data1');

ids   = raw(10, :);   % row 10 (1-indexed) = Series ID
stype = raw(3, :);    % row 3 (1-indexed)  = Series Type

col_of = zeros(1, numel(sids));
for t = 1:numel(sids)
    hit = 0;
    for j = 1:size(raw, 2)
        v = ids{j};
        if (ischar(v) || isstring(v)) && strcmp(strtrim(char(v)), sids{t})
            hit = j; break;
        end
    end
    assert(hit > 0, 'series %s (%s) not found in %s', sids{t}, names{t}, SRC);
    st = strtrim(char(stype{hit}));
    assert(contains(st, 'Seasonally Adjusted'), ...
        '%s Series Type = %s, expected Seasonally Adjusted', sids{t}, st);
    col_of(t) = hit;
end

% Data rows: from row 11 (1-indexed) to end. Column 1 = date.
nrow = size(raw, 1);
dstr = strings(0, 1);
vals = [];
for r = 11:nrow
    dv = raw{r, 1};
    if ~isdatetime(dv) || isnat(dv)
        continue;   % dates.notna() filter
    end
    rowvals = zeros(1, numel(col_of));
    ok = true;
    for t = 1:numel(col_of)
        x = raw{r, col_of(t)};
        if ~isa(x, 'double') || isempty(x) || (isnumeric(x) && isnan(x))
            ok = false; break;
        end
        rowvals(t) = x;
    end
    if ~ok
        continue;   % out.dropna()
    end
    dstr(end+1, 1) = string(datestr(dv, 'yyyy-mm-01')); %#ok<AGROW>
    vals(end+1, :) = rowvals; %#ok<AGROW>
end

% Write CSV with CRLF, Python-repr float formatting.
fid = fopen(OUT, 'w');
assert(fid > 0, 'cannot open %s', OUT);
fprintf(fid, 'date,dfd_ipd,gne_ipd,gdp_ipd\r\n');
for r = 1:numel(dstr)
    fprintf(fid, '%s,%s,%s,%s\r\n', dstr(r), ...
        pyrepr(vals(r,1)), pyrepr(vals(r,2)), pyrepr(vals(r,3)));
end
fclose(fid);
fprintf('wrote %s (%d rows, %s..%s)\n', OUT, numel(dstr), dstr(1), dstr(end));
end

function s = pyrepr(x)
% Emulate Python repr(float) for the CSV: shortest decimal string that
% round-trips to the exact IEEE-754 double. pandas to_csv uses this.
if x == floor(x) && abs(x) < 1e16
    % Integer-valued: try plain integer first (Python prints 5.0 -> "5"
    % via to_csv? No: to_csv writes repr which is "5.0" ... but observed
    % CSV has "6","5" — pandas to_csv strips ".0"). Return integer form.
    s = sprintf('%d', int64(x));
    if str2double(s) == x
        return;
    end
end
for p = 1:17
    s = sprintf('%.*g', p, x);
    if str2double(s) == x
        return;
    end
end
s = sprintf('%.17g', x);
end
