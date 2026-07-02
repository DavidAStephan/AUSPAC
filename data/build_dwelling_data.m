%% build_dwelling_data.m -- MATLAB port of build_dwelling_data.py (byte-identical output)
% Milestone-A / Phase D1 dwelling-quasi-industry data.
% Assembles Q_dw (ownership-of-dwellings GVA, CVM SA), I_dw (private dwellings GFCF,
% CVM SA), K_dw (all-industries dwellings net capital stock, annual June) and a rent
% deflator (HFCE rent CP/CVM), writing data/dwelling_data_quarterly.csv with CRLF line
% endings and Python str(float) formatting.
%
% Run: matlab -batch "cd .../data; build_dwelling_data"

ROOT = fileparts(pwd);        % pwd is .../data ; parent is repo root
ABS  = fullfile(ROOT, 'data', 'abs_rba');

% ---- Q_dw : ownership-of-dwellings GVA, CVM SA, quarterly ----
[qd_dates, qd] = read_series(fullfile(ABS,'abs_5206_industry_gva.xlsx'), 'Data1', ...
    {'Ownership of dwellings','Seasonally Adjusted'}, ...
    {'Percentage changes','Contributions','Trend'}, {'$ Millions'});
% ---- I_dw : private dwelling GFCF total, CVM SA, quarterly ----
[id_dates, idw] = read_series(fullfile(ABS,'abs_5206_vol.xlsx'), 'Data1', ...
    {'Dwellings - Total','Seasonally Adjusted'}, ...
    {'Percentage changes','Contributions','Trend'}, {'$ Millions'});
% ---- K_dw : all-industries dwellings net capital stock, CVM, annual (June) ----
[kd_dates, kdw] = read_series(fullfile(ABS,'abs_5204_net_capital_stock.xlsx'), 'Data1', ...
    {'ALL INDUSTRIES','Dwellings','Net capital stock: Chain volume measures'}, ...
    {'Percentage changes','Contributions'}, {'$ Millions'});
% ---- rent deflator : HFCE "Rent and other dwelling services" CP / CVM ----
[rc_dates, rent_cp] = read_series(fullfile(ABS,'abs_5206_hfce.xlsx'), 'Data1', ...
    {'Rent and other dwelling services','Current prices','Seasonally Adjusted'}, ...
    {'Percentage','Trend','Original'}, {'$ Millions'});
[rv_dates, rent_cvm] = read_series(fullfile(ABS,'abs_5206_hfce.xlsx'), 'Data1', ...
    {'Rent and other dwelling services','Chain volume measures','Seasonally Adjusted'}, ...
    {'Percentage','Trend','Original'}, {'$ Millions'});
assert(isequal(rc_dates, rv_dates), 'HFCE rent CP/CVM grids differ');

% rent_defl_raw = [(d, cp/cv) ... if cv]
rd_dates = {};
rd_vals  = [];
for i = 1:size(rc_dates,1)
    cv = rent_cvm(i);
    if cv   % truthy: nonzero
        rd_dates(end+1,:) = {rc_dates(i,1), rc_dates(i,2)}; %#ok<AGROW>
        rd_vals(end+1,1)  = rent_cp(i) / cv;               %#ok<AGROW>
    end
end

% ---- build quarter-keyed containers ----
% Q, I : quarterly (qkey)
Qmap = containers.Map('KeyType','char','ValueType','double');
for i = 1:size(qd_dates,1)
    k = qkeystr(qd_dates(i,1), qd_dates(i,2));
    Qmap(k) = qd(i);
end
Imap = containers.Map('KeyType','char','ValueType','double');
for i = 1:size(id_dates,1)
    k = qkeystr(id_dates(i,1), id_dates(i,2));
    Imap(k) = idw(i);
end
% K annual June-dated -> attach to June quarter (Q2), only m==6
Kmap = containers.Map('KeyType','char','ValueType','double');
for i = 1:size(kd_dates,1)
    if kd_dates(i,2) == 6
        Kmap(sprintf('%d,%d', kd_dates(i,1), 2)) = kdw(i);
    end
end
% rent deflator (qkey)
Prmap = containers.Map('KeyType','char','ValueType','double');
for i = 1:numel(rd_vals)
    k = qkeystr(rd_dates{i,1}, rd_dates{i,2});
    Prmap(k) = rd_vals(i);   % later dates overwrite, matching dict semantics
end

% normalise Pr to mean of last 40 (by sorted key ascending)
prkeys = keys(Prmap);
[yqsorted, order] = sort_qkeys(prkeys);
last40 = order(max(1,end-39):end);
s = 0;
for j = 1:numel(last40)
    s = s + Prmap(prkeys{last40(j)});
end
pm = s / numel(last40);
for j = 1:numel(prkeys)
    Prmap(prkeys{j}) = Prmap(prkeys{j}) / pm;
end

% sanity
assert_pos(Qmap, 'Q_dw');
assert_pos(Imap, 'I_dw');
assert_pos(Kmap, 'K_dw');

% common quarterly grid (sorted): union of Q and I keys
unionkeys = unique([keys(Qmap), keys(Imap)]);
[uyq, ~] = sort_qkeys(unionkeys);
y0 = uyq(1,1); q0 = uyq(1,2);
y1 = uyq(end,1); q1 = uyq(end,2);

% ---- write CSV (CRLF) ----
out = fullfile(ROOT, 'data', 'dwelling_data_quarterly.csv');
fid = fopen(out, 'w');   % binary-ish; we emit \r\n explicitly
fprintf(fid, 'year,quarter,Q_dw_cvm_sa,I_dw_cvm_sa,K_dw_cvm_annual_june,rent_defl\r\n');
yy = y0; qq = q0;
while (yy < y1) || (yy == y1 && qq <= q1)
    k = sprintf('%d,%d', yy, qq);
    qf = cellget(Qmap, k);
    iff = cellget(Imap, k);
    kf = cellget(Kmap, k);
    pf = cellget(Prmap, k);
    fprintf(fid, '%d,%d,%s,%s,%s,%s\r\n', yy, qq, qf, iff, kf, pf);
    qq = qq + 1;
    if qq > 4
        qq = 1; yy = yy + 1;
    end
end
fclose(fid);
fprintf('wrote %s\n', out);


%% ================= helper functions =================
function [dates, vals] = read_series(path, sheet, must_have, must_not, need)
    if nargin < 4 || isempty(must_not)
        must_not = {'Percentage changes','Contributions','Trend'};
    end
    if nargin < 5 || isempty(need)
        need = {'$ Millions'};
    end
    raw = readcell(path, 'Sheet', sheet);
    [nrow, ncol_full] = size(raw);
    hdrrows = min(11, nrow);
    % ncol = max column index (over header rows) with a non-missing cell -> Python
    % uses max(len(r)) of rows 1..11; readcell already trims trailing all-missing
    % columns of the whole sheet. Restrict to columns present in header rows.
    ncol = 0;
    for c = 1:ncol_full
        for ri = 1:hdrrows
            if ~ismissing_cell(raw{ri,c})
                ncol = max(ncol, c);
                break;
            end
        end
    end
    % build header text per column (concat rows 1..11, space-joined, skip None)
    hdr = strings(ncol,1);
    for c = 1:ncol
        parts = {};
        for ri = 1:hdrrows
            v = raw{ri,c};
            if ~ismissing_cell(v)
                parts{end+1} = pystr(v); %#ok<AGROW>
            end
        end
        hdr(c) = strjoin(parts, ' ');
    end
    % candidate match
    cand = [];
    for c = 1:ncol
        h = char(hdr(c));
        if all(cellfun(@(t) contains_str(h,t), must_have)) ...
                && all(cellfun(@(t) contains_str(h,t), need)) ...
                && ~any(cellfun(@(t) contains_str(h,t), must_not))
            cand(end+1) = c; %#ok<AGROW>
        end
    end
    if numel(cand) ~= 1
        msg = sprintf('%s[%s] matched %d cols', path, sheet, numel(cand));
        error('read_series:match', '%s', msg);
    end
    col = cand(1);
    % data loop from row 11
    dates = zeros(0,2);
    vals  = zeros(0,1);
    for r = 11:nrow
        d = raw{r,1};
        if ismissing_cell(d) || ~isdatetime(d)
            continue;
        end
        if col <= ncol_full
            v = raw{r,col};
        else
            v = missing;
        end
        if isnumeric(v) && isscalar(v) && ~ismissing_cell(v)
            dates(end+1,:) = [year(d), month(d)]; %#ok<AGROW>
            vals(end+1,1)  = double(v);           %#ok<AGROW>
        end
    end
end

function tf = ismissing_cell(v)
    tf = false;
    try
        if isnumeric(v) && isscalar(v) && isnan(v)
            tf = true; return;
        end
    catch
    end
    if (isa(v,'missing')) || (numel(v)==1 && ismissing(v))
        tf = true;
    end
end

function tf = contains_str(h, t)
    tf = ~isempty(strfind(h, t)); %#ok<STREMP>
end

function s = pystr(v)
    % Python str() of a cell value, as used in the header concat.
    if ischar(v) || isstring(v)
        s = char(v);
    elseif isdatetime(v)
        s = char(datetime(v,'Format','yyyy-MM-dd HH:mm:ss'));
    elseif isnumeric(v)
        if v == floor(v) && abs(v) < 1e15
            s = sprintf('%d', v);   % int-valued -> Python int str
        else
            s = pyfloat(v);
        end
    else
        s = char(string(v));
    end
end

function s = qkeystr(y, m)
    q = floor((m-1)/3) + 1;
    s = sprintf('%d,%d', y, q);
end

function s = cellget(m, k)
    if isKey(m, k)
        s = pyfloat(m(k));
    else
        s = '';
    end
end

function assert_pos(m, name)
    v = values(m);
    for i = 1:numel(v)
        assert(v{i} > 0, '%s must be strictly positive', name);
    end
end

function [yq, order] = sort_qkeys(keycell)
    % keycell: cell array of 'Y,Q' strings. Return sorted (ascending by (y,q))
    % yq: Nx2 sorted, order: index into keycell giving that order.
    n = numel(keycell);
    ys = zeros(n,1); qs = zeros(n,1);
    for i = 1:n
        p = sscanf(keycell{i}, '%d,%d');
        ys(i) = p(1); qs(i) = p(2);
    end
    [~, order] = sortrows([ys, qs], [1 2]);
    yq = [ys(order), qs(order)];
end

function s = pyfloat(x)
    % Replicate Python str(float)/repr(float): shortest decimal string that
    % round-trips to the same IEEE-754 double.
    if x == floor(x) && isfinite(x) && abs(x) < 1e16
        % integer-valued float -> "N.0"
        s = sprintf('%.1f', x);
        return;
    end
    for prec = 1:17
        s = sprintf('%.*g', prec, x);
        if sscanf(s, '%f') == x
            break;
        end
    end
    % normalise exponent form to Python style if present
    s = pyexp(s);
end

function s = pyexp(s)
    % Convert C printf exponent (e+05) to Python (e+05 -> e+05 stays; Python uses
    % at least 2 exponent digits, sign always present). C %g already gives e+NN.
    % Python: 1e-05 style. Ensure lowercase 'e' and sign present with >=2 digits.
    idx = find(s=='e' | s=='E', 1);
    if isempty(idx)
        return;
    end
    mant = s(1:idx-1);
    ex   = s(idx+1:end);
    sgn = '+';
    if ~isempty(ex) && (ex(1)=='+' || ex(1)=='-')
        sgn = ex(1);
        ex = ex(2:end);
    end
    ex = ex(ex~='0' | true);  % keep as-is
    % strip leading zeros but keep >=2 digits
    exn = str2double(ex);
    ex = sprintf('%02d', exn);
    s = [mant 'e' sgn ex];
end
