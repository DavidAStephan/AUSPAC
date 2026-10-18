function S = emp_division_shares(first, n)
% emp_division_shares -- ROW IG5-D (register 1.-553): the SHARES of total employment by AUSPAC sector, from ABS DATA.
%   S = emp_division_shares(first, n)   first = the dates object of row 1, n = the number of rows
% Source: ABS Labour Account Australia, quarterly, seasonally adjusted (LABOUR_ACCT_Q, MEASURE M19 employed persons), fetched from the ABS data
% API into data/abs_labour_account_emp_by_division_q.csv: ANZSIC A (agriculture, forestry and fishing), B (mining), O+P+Q (public
% administration, education and training, health care and social assistance = AUSPAC's NON-MARKET sector) and TOTAL. MARKET is the
% remainder. Labour Account persons differ in LEVEL from the LFS (data/abs_rba/PHASE0_sector_labour_deflator_README.md), so only SHARES are
% taken and they are applied to AUSPAC's LFS AU_N: levels are never mixed.
% Quarters before the first ABS quarter (1994Q3) take its shares and quarters after the last take the last shares (disclosed).
% ONE function, two consumers (data/build_dbase.m builds the histories; blocks/supply.m reads the launch-window shares from those histories).
f = fullfile(fileparts(mfilename('fullpath')), '..', 'data', 'abs_labour_account_emp_by_division_q.csv');
T = auspac_cut(readtable(f, 'TextType', 'string'), 'abs_labour_account_emp_by_division_q.csv');   % E1 (register 1.-715)
assert(all(T.MEASURE == "M19") && all(T.TSEST == 20), 'emp_division_shares: the file must hold M19 (employed persons), seasonally adjusted only');
key = @(s) str2double(extractBefore(s, '-Q'))*4 + str2double(extractAfter(s, '-Q')) - 1;
T.k = key(T.TIME_PERIOD);
ks = unique(T.k);
val = @(ind) arrayfun(@(k) sum(T.OBS_VALUE(T.k == k & T.LABOURACCT_IND == ind)), ks);
tot = val("TOTAL"); a = val("A"); b = val("B"); o = val("O") + val("P") + val("Q");
full = arrayfun(@(k) all(ismember(["A" "B" "O" "P" "Q" "TOTAL"], T.LABOURACCT_IND(T.k == k))), ks);
ks = ks(full); tot = tot(full); a = a(full); b = b(full); o = o(full);
assert(numel(ks) > auspac_min_obs(100) && all(diff(ks) == 1), 'emp_division_shares: the ABS series is short or has a gap');
tk = sscanf(char(first), '%dQ%d'); k1 = tk(1)*4 + tk(2) - 1; kr = k1 + (0:n-1)';
idx = min(max(kr - ks(1) + 1, 1), numel(ks));   % nearest ABS quarter: held flat outside the ABS range
S = struct('ag', a(idx)./tot(idx), 'm', b(idx)./tot(idx), 'nmk', o(idx)./tot(idx), ...
           'first_abs', ks(1), 'last_abs', ks(end), 'inside', kr >= ks(1) & kr <= ks(end));
S.mkt = 1 - S.ag - S.m - S.nmk;
% ⭐ ROW SP.H7 (R277, register §1.-915): the NATIONAL-ACCOUNTS EMPLOYEE SHARE of each sector's employed persons ((employees + owner managers of
% incorporated enterprises) / employed: the people COE pays), LFS 6291.0.55.001 EQ05, SA by quarter-of-year means, built by
% data/build_lfs_employee_shares_q.py. esh = the all-industry share at the Labour Account heads mix. Nearest LFS quarter outside its range (disclosed).
fe = fullfile(fileparts(mfilename('fullpath')), '..', 'data', 'lfs_employee_shares_by_sector_q.csv');
Es = auspac_cut(readtable(fe, 'TextType', 'string'), 'lfs_employee_shares_by_sector_q.csv');
ke = str2double(extractBefore(Es.date, 'Q'))*4 + str2double(extractAfter(Es.date, 'Q')) - 1;
assert(numel(ke) > auspac_min_obs(100) && all(diff(ke) == 1), 'emp_division_shares ROW SP.H7: the LFS employee-share series is short or has a gap');
ie = min(max(kr - ke(1) + 1, 1), numel(ke));
S.esh_ag = Es.share_ag_sa(ie); S.esh_m = Es.share_m_sa(ie); S.esh_nmk = Es.share_nmk_sa(ie); S.esh_mkt = Es.share_mkt_sa(ie);
assert(all([S.esh_ag; S.esh_m; S.esh_nmk; S.esh_mkt] > 0 & [S.esh_ag; S.esh_m; S.esh_nmk; S.esh_mkt] <= 1), 'emp_division_shares ROW SP.H7: an employee share outside (0, 1]');
S.esh = S.ag.*S.esh_ag + S.m.*S.esh_m + S.nmk.*S.esh_nmk + S.mkt.*S.esh_mkt;
S.first_lfs = ke(1); S.last_lfs = ke(end);
% ⭐ ROW SP.H4 (R277, register §1.-914): the market's RELATIVE HOURS PER WORKER from the Labour Account's HOURS ACTUALLY WORKED in all jobs
% (6150.0.55.003, SA; data/abs_labour_account_hours_by_division_q.csv, built from the release's industry cubes by data/build_labour_account_hours_q.py):
% hrel = log(market hours share / market heads share) = log(market hours per worker / all-industry hours per worker), market = TOTAL - A - B - O - P - Q
% as for heads. Same quarters, same nearest-quarter hold outside the ABS range (disclosed).
fh = fullfile(fileparts(mfilename('fullpath')), '..', 'data', 'abs_labour_account_hours_by_division_q.csv');
H = auspac_cut(readtable(fh, 'TextType', 'string'), 'abs_labour_account_hours_by_division_q.csv');
H = H(H.MEASURE == "HAW", :);
assert(all(H.TSEST == 20), 'emp_division_shares ROW SP.H4: the hours file must be seasonally adjusted only');
H.k = key(H.TIME_PERIOD);
hv = @(ind) arrayfun(@(k) sum(H.OBS_VALUE(H.k == k & H.LABOURACCT_IND == ind)), ks);
hcov = arrayfun(@(k) all(ismember(["A" "B" "O" "P" "Q" "TOTAL"], H.LABOURACCT_IND(H.k == k))), ks);
assert(all(hcov), 'emp_division_shares ROW SP.H4: the hours file misses %d of the %d employment quarters', nnz(~hcov), numel(ks));
htot = hv("TOTAL"); hmk = htot - hv("A") - hv("B") - hv("O") - hv("P") - hv("Q");
assert(all(hmk > 0 & hmk < htot), 'emp_division_shares ROW SP.H4: market hours are not a strict positive part of the total');
hrel = log(hmk./htot) - log((tot - a - b - o)./tot);
S.hrel_mkt = hrel(idx);
end
