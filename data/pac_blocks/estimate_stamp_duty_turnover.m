%% estimate_stamp_duty_turnover.m
%
% Housing-turnover block estimation on TRUE transaction counts (2026-07-24).
%
% Data (all in-repo, downloaded 2026-07-24 unless noted):
%   1. abs_6432_643202_transfers.xlsx — ABS 6432.0 Table 2 "Median Price and Number
%      of Transfers (Capital City and Rest of State)". 30 count series (15 regions x
%      {established houses, attached dwellings}), quarterly Original, national sum
%      valid 2003Q3-2026Q1. THIS IS A GENUINE TRANSACTION COUNT — unlike the OTC
%      value proxy (A2304099V) used in estimate_leverage_d2y.m, it does not
%      conflate volumes with price levels.
%   2. abs_5506_taxation.xlsx — ABS 5506.0 (2024-25 release, 21-Apr-2026):
%      "Stamp duties on conveyances" by state, annual FY 2015-16..2024-25 (row 35
%      of Tables 2-9). National total = sum of 8 states.
%   3. abs_6416_rppi.csv — RPPI 8-city weighted average (in-repo, 2003Q3-2021Q4).
%
% What this script estimates:
%   (a) rho_to   — AR(1) of Hamilton(8,4) gap of log national transfer count.
%                  Model: 0.75. Count-based OLS: ~0.77 (t~10.6). VALIDATES model.
%   (b) a_to_ph  — count gap on lagged RPPI q/q log change. Model: +0.50.
%                  Count-based OLS: insignificant (t ~ -0.5). NOT SUPPORTED on
%                  true counts (B11's support used the price-contaminated OTC proxy).
%   (c) annual collections-based effective-rate elasticity:
%      eff_rate = SDC_national / (residential transaction value from 6432 T2).
%      dlog(count) on dlog(eff_rate) [+ dlog(avg price)].
%      *** DIVISION-BIAS WARNING: count enters the eff_rate denominator, so the
%      OLS coefficient is mechanically biased negative. Treat |elasticity| as an
%      UPPER BOUND. N=9 annual first differences. NOT promotable. ***
%
% a_to_stamp itself remains NOT ESTIMABLE without exogenous rate variation
% (state rate schedules / reform-episode IV — see
% research/blocks/households/STAMP_DUTY_ELASTICITY_2026-07-24.md section 8).
%
% Verified against an independent numpy implementation 2026-07-24 (same numbers).

clear;
here    = fileparts(mfilename('fullpath'));
datadir = fullfile(here, '..', 'abs_rba');

%% ---- 1. ABS 6432 Table 2: national quarterly transfer counts + values ----
[~, ~, raw] = xlsread(fullfile(datadir, 'abs_6432_643202_transfers.xlsx'), 'Data1');
hdr = raw(1, :);            % Data Item Descriptions
nc  = size(raw, 2);

is_cnt = false(1, nc); is_med = false(1, nc);
for j = 2:nc
    d = hdr{j};
    if ischar(d) || isstring(d)
        d = char(d);
        if contains(d, 'Number of') && contains(d, 'Transfer'), is_cnt(j) = true; end
        if contains(d, 'Median Price'),                          is_med(j) = true; end
    end
end
fprintf('6432 T2: %d count cols, %d median cols\n', sum(is_cnt), sum(is_med));

% region+type key for pairing counts with medians
key = @(d) [regexprep(char(d), '.*(House|Attached).*;([^;]*);.*', '$1|$2')];
cnt_cols = find(is_cnt); med_cols = find(is_med);
med_for  = containers.Map();
for j = med_cols, med_for(key(hdr{j})) = j; end

% data rows start after the 10 metadata rows (Series ID row = 10)
first_data = 11;
nT   = size(raw, 1) - first_data + 1;
dts  = NaT(nT, 1); cntN = nan(nT, 1); valN = nan(nT, 1);
for i = 1:nT
    r  = raw(first_data + i - 1, :);
    d0 = r{1};
    if isnumeric(d0) && ~isnan(d0)
        dts(i) = datetime(d0, 'ConvertFrom', 'excel');
    elseif ischar(d0)
        dts(i) = datetime(d0);
    else
        continue;
    end
    ctot = 0; vtot = 0; okc = true; okv = true;
    for j = cnt_cols
        c = r{j};
        if ~isnumeric(c) || isnan(c), okc = false; okv = false; break; end
        ctot = ctot + c;
        k = key(hdr{j});
        if isKey(med_for, k)
            m = r{med_for(k)};
            if ~isnumeric(m) || isnan(m), okv = false; else, vtot = vtot + c * m * 1000; end
        end
    end
    if okc, cntN(i) = ctot; end
    if okv, valN(i) = vtot; end
end
keep = ~isnat(dts); dts = dts(keep); cntN = cntN(keep); valN = valN(keep);
fprintf('national count: %d valid quarters, %s .. %s\n', sum(~isnan(cntN)), ...
    datestr(dts(find(~isnan(cntN),1,'first'))), datestr(dts(find(~isnan(cntN),1,'last'))));

%% ---- 2. rho_to: AR(1) of Hamilton(8,4) gap of log count ----
ok  = ~isnan(cntN);
lc  = log(cntN(ok)); dok = dts(ok);
gap = hamilton_gap(lc, 8, 4);
g   = gap(~isnan(gap));
[b, se] = ols([ones(numel(g)-1,1), g(1:end-1)], g(2:end));
fprintf('\n(a) rho_to AR(1) Hamilton gap of TRUE log count: %.3f (t %.1f, N %d)  [model 0.75]\n', ...
    b(2), b(2)/se(2), numel(g)-1);

%% ---- 3. a_to_ph: count gap on lagged dln RPPI ----
% ABS csv dates are DAY-first (d/MM/yyyy) — readtable mis-parses them as MM/dd,
% so read raw with readcell and parse explicitly (same doctrine as the
% load_abs_csv_col local helpers in data/build_dataset.m).
rc  = readcell(fullfile(datadir, 'abs_6416_rppi.csv'));
hn  = rc(1, :);
jr  = 0;
for j = 2:numel(hn)
    h = hn{j};
    if (ischar(h) || isstring(h)) && contains(char(h), 'Weighted average of eight capital cities') ...
            && ~contains(char(h), 'percentage')
        jr = j; break;
    end
end
assert(jr > 0, 'RPPI 8-city column not found');
rpd = NaT(0, 1); rpv = zeros(0, 1);
for i = 2:size(rc, 1)
    s = rc{i, 1};
    if ischar(s) && contains(s, '/')
        v = rc{i, jr};
        if isnumeric(v) && ~isnan(v)
            rpd(end+1, 1) = datetime(s, 'InputFormat', 'd/MM/yyyy'); %#ok<AGROW>
            rpv(end+1, 1) = v; %#ok<AGROW>
        end
    elseif isdatetime(s) && ~isnat(s)
        % readcell may auto-convert; ABS d/MM dates with day==1 are safe only if
        % month>12 is impossible — re-derive from the raw text is not available,
        % so guard: ABS quarterly dates always have day 1, months {3,6,9,12}.
        v = rc{i, jr};
        if isnumeric(v) && ~isnan(v) && ismember(month(s), [3 6 9 12]) && day(s) == 1
            rpd(end+1, 1) = s; rpv(end+1, 1) = v; %#ok<AGROW>
        elseif isnumeric(v) && ~isnan(v)
            % day/month transposed by the reader: swap back
            rpd(end+1, 1) = datetime(year(s), day(s), month(s)); rpv(end+1, 1) = v; %#ok<AGROW>
        end
    end
end
% align RPPI to count quarters
lph = nan(size(lc));
for i = 1:numel(dok)
    j = find(year(rpd) == year(dok(i)) & quarter(rpd) == quarter(dok(i)), 1);
    if ~isempty(j), lph(i) = log(rpv(j)); end
end
dlph = [NaN; diff(lph)];
Y = []; X = [];
for t = 2:numel(gap)
    if ~any(isnan([gap(t), gap(t-1), dlph(t-1)]))
        Y(end+1,1) = gap(t); X(end+1,:) = [1, gap(t-1), dlph(t-1)]; %#ok<SAGROW>
    end
end
[b, se] = ols(X, Y);
fprintf('(b) a_to_ph on TRUE counts (RPPI): %.3f (t %.2f, N %d)  [model +0.50 — NOT supported]\n', ...
    b(3), b(3)/se(3), numel(Y));

%% ---- 4. Annual effective-rate elasticity (division-biased upper bound) ----
% national SDC from ABS 5506 (hard-coded from Tables 2-9 row 35, FY 2015-16..2024-25;
% see research/blocks/households/STAMP_DUTY_ELASTICITY_2026-07-24.md Table in section 2)
sdc = [20607 21586 21700 18785 19065 23971 35674 28535 30811 34448]';   % $m
fy0 = 2015;   % FY 2015-16 first
fyc = nan(10,1); fyv = nan(10,1);
for k = 1:10
    y = fy0 + k - 1;
    ix = (year(dok) == y     & ismember(quarter(dok), [3 4])) | ...
         (year(dok) == y + 1 & ismember(quarter(dok), [1 2]));
    idx = find(ix);
    assert(numel(idx) == 4, 'FY %d-%d: expected 4 quarters, got %d', y, y+1, numel(idx));
    fyc(k) = sum(exp(lc(idx)));                    % counts
    vq = valN(ok); fyv(k) = sum(vq(idx));          % transaction values (same grid)
end
eff = sdc * 1e6 ./ fyv;      % duty / residential txn value (level biased UP: duty
                             % includes commercial+land; denominator residential only)
dlc = diff(log(fyc)); dlr = diff(log(eff)); dlp = diff(log(fyv ./ fyc));
[b, se] = ols([ones(9,1), dlr, dlp], dlc);
fprintf(['(c) annual dlog(count) on dlog(eff_rate)+dlog(avg price): b=%.3f (t %.2f, N 9)\n' ...
         '    DIVISION-BIASED (count in eff_rate denominator) — upper bound only.\n'], ...
    b(2), b(2)/se(2));
[b2, se2] = ols([ones(9,1), dlr], dlc);
fprintf('    bivariate: b=%.3f (t %.2f)\n', b2(2), b2(2)/se2(2));

fprintf('\nNO PROMOTION: a_to_stamp requires exogenous rate variation (see report s.8).\n');

%% ---- local functions ----
function gap = hamilton_gap(x, h, p)
    N = numel(x); gap = nan(N, 1);
    Y = []; X = [];
    for t = h + p:N
        Y(end+1,1) = x(t); %#ok<AGROW>
        X(end+1,:) = [1, x(t-h:-1:t-h-p+1)']; %#ok<AGROW>
    end
    b = X \ Y;
    gap(h+p:N) = Y - X * b;
end

function [b, se] = ols(X, Y)
    b  = X \ Y;
    e  = Y - X * b;
    s2 = (e' * e) / (numel(Y) - size(X, 2));
    se = sqrt(diag(s2 * inv(X' * X))); %#ok<MINV>
end
