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
OUT  = fullfile(HERE, 'au_domestic_deflators_q.csv');
if isempty(which('get_series')), addpath(HERE); end

% Three ABS 5206 IPDs from the model-data CSV (single source of truth), selected by Series ID
% (dfd_ipd<-A2303726A, gne_ipd<-A2303727C, gdp_ipd<-A2303730T). get_series returns the full quarterly
% grid dated at the quarter's FIRST month; the source workbook (and hence this output CSV) dates at
% the quarter-END month, so shift +2 months. The all-three-present mask reproduces the former
% date.notna() + out.dropna() row filter. Byte-identical to the raw readcell port.
[d,  v1] = get_series('A2303726A');
[~,  v2] = get_series('A2303727C');
[~,  v3] = get_series('A2303730T');
vals = [v1, v2, v3];
keep = all(~isnan(vals), 2);
d = d(keep) + calmonths(2); vals = vals(keep, :);
dstr = strings(numel(d), 1);
for r = 1:numel(d)
    dstr(r) = string(datestr(d(r), 'yyyy-mm-01'));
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
