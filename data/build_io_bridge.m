% build_io_bridge.m -- MATLAB port of build_io_bridge.py (byte-identical CSV output)
% AUSPAC industry-split Phase 0. See build_io_bridge.py for full provenance/notes.
%   B = V_hat (I - A)^{-1}
% Reads io_tables_australia.xlsx (sheets: code, Table 2, Table 7, Table 17).
% Emits io_bridge_coefficients.csv and closure_shares.csv (LF line endings).

HERE = fileparts(mfilename('fullpath'));
if isempty(HERE); HERE = pwd; end
XLSX = fullfile(HERE, 'io_tables_australia.xlsx');
OUT_BRIDGE = fullfile(HERE, 'io_bridge_coefficients.csv');
OUT_CLOSURE = fullfile(HERE, 'closure_shares.csv');

MINING_CODES = [601, 701, 801, 802, 901, 1001];
AGRICULTURE_CODES = [101, 102, 103, 201, 301, 401, 501];

% Table 2 final-demand columns -- MATLAB 1-based = python 0-based + 1
COL_INTERMED = 117;   % py 116 total intermediate use
COL_C = 118;          % py 117 household consumption
COL_G = 119;          % py 118 government consumption
COL_I = [120, 121, 122];  % py 119,120,121 GFCF
COL_INV = 123;        % py 122 changes in inventories
COL_X = 124;          % py 123 exports
COL_TFD = 125;        % py 124 total final demand
COL_TOTUSE = 126;     % py 125 total use

ROW_IMPORTS_LABEL = 'P6';
ROW_GVA_LABEL = 'V1';

% ---- load sheets as cell arrays (readcell keeps python iter_rows layout) ----
ws_code = readcell(XLSX, 'Sheet', 'code');
t2 = readcell(XLSX, 'Sheet', 'Table 2');
t7 = readcell(XLSX, 'Sheet', 'Table 7');
t17 = readcell(XLSX, 'Sheet', 'Table 17');

% code sheet -> 115 IOIG codes (col 1, non-empty)
codes = [];
for i = 1:min(200, size(ws_code,1))
    val = ws_code{i,1};
    if ismissing_cell(val)
        continue;
    end
    s = strtrim(cell2str(val));
    if isempty(s); continue; end
    codes(end+1,1) = round(str2double_any(val)); %#ok<AGROW>
end
codes = codes(:).';   % row vector to match python list ordering usage

% ---- mining indices by code equality (python 0-based -> MATLAB 1-based here) ----
% We keep a 0-based "pos" (matching python) and convert to product row = pos+1 in MATLAB
% via t2 row = pos + 2 (python t2[pos+1] -> MATLAB t2(pos+2,:)).
mining_pos = arrayfun(@(c) find(codes==c,1)-1, MINING_CODES);   % 0-based positions
agri_pos   = arrayfun(@(c) find(codes==c,1)-1, AGRICULTURE_CODES);

non_mining_pos = setdiff(0:114, mining_pos, 'stable');

% ---- core matrices ----
% num(): numeric -> double, else 0
x = zeros(1,115);
for i = 0:114
    x(i+1) = numcell(t2{i+2, COL_TOTUSE});
end

% V1 row: find row where col1 trimmed == 'V1'
va_row = find_label_row(t2, ROW_GVA_LABEL);
v = zeros(1,115);
for c = 1:115
    v(c) = numcell(t2{va_row, c+1});
end
gva = numcell(t2{va_row, COL_INTERMED});

% VA ratios per product = v/x guard x>0
v_ratio = zeros(1,115);
for i = 1:115
    if x(i) > 0
        v_ratio(i) = v(i)/x(i);
    else
        v_ratio(i) = 0.0;
    end
end
V_hat = diag(v_ratio);

% Leontief inverse L = Table7/100 (rows py1..115 -> MATLAB 2..116, cols py1..115 -> 2..116)
L100 = zeros(115,115);
for i = 0:114
    for c = 1:115
        L100(i+1, c) = numcell(t7{i+2, c+1});
    end
end
L = L100 / 100.0;

B = V_hat * L;

% ---- mining aggregates ----
mining_va_direct = sum(v(mining_pos+1));
total_va = sum(v);
mining_va_share_direct = mining_va_direct / total_va;

mining_go = sum(x(mining_pos+1));
mining_va_to_output = mining_va_direct / mining_go;

mining_exports = 0.0;
for k = 1:numel(mining_pos)
    mining_exports = mining_exports + numcell(t2{mining_pos(k)+2, COL_X});
end
total_exports = 0.0;
for i = 0:114
    total_exports = total_exports + numcell(t2{i+2, COL_X});
end
mining_export_share_gross = mining_exports / total_exports;
eta_xm = mining_exports / mining_va_direct;

% ---- per-FD component decomposition ----
imp_row = find_label_row(t2, ROW_IMPORTS_LABEL);
imports_total = numcell(t2{imp_row, COL_TOTUSE});

% helper: fd_vector(col) as column vector over 115 products
% (defined inline via anonymous below using t2)

% component spends we need
C_tot = sum(fd_vector(t2, COL_C));
G_tot = sum(fd_vector(t2, COL_G));
I_tot = sum(fd_vector_multi(t2, COL_I));
INV_tot = sum(fd_vector(t2, COL_INV));
X_tot = sum(fd_vector(t2, COL_X));

% leak share for consumption (w_nm_m)
fC = fd_vector(t2, COL_C);
induced_C = B * fC;
va_share_C = sum(induced_C) / sum(fC);
leak_C = 1.0 - va_share_C;

% mining within-VA share of exports (for closure csv)
fX = fd_vector(t2, COL_X);
induced_X = B * fX;
mining_va_share_X = sum(induced_X(mining_pos+1)) / sum(induced_X);

% ---- three-way partition ----
NONMARKET_CODES = [7501, 7601, 7701, 8010, 8110, 8210, 8401, 8601, 6700, 6701];
nonmarket_pos = arrayfun(@(c) find(codes==c,1)-1, NONMARKET_CODES);
nonmarket_va = sum(v(nonmarket_pos+1));
nonmarket_share = nonmarket_va / total_va;

PUBSERV_CODES = [7501, 7601, 7701, 8010, 8110, 8210, 8401, 8601];
pubserv_pos = arrayfun(@(c) find(codes==c,1)-1, PUBSERV_CODES);

agri_va = sum(v(agri_pos+1));
w_qn_ag = agri_va / total_va;

w_qn_m = mining_va_share_direct;
w_qn_nmk = nonmarket_share;
w_qn_nm = 1.0 - w_qn_m - w_qn_nmk;
w_qn_nm_exag = w_qn_nm - w_qn_ag;

% ---- GDP closure ----
total_fd = C_tot + G_tot + I_tot + INV_tot + X_tot;
gdp_e = total_fd - imports_total;
tax_wedge = gdp_e - total_va;

% ---- bridge coefficients ----
w_nm_c  = nonmin_va_per_dollar(t2, B, COL_C, non_mining_pos);
w_nm_ib = nonmin_va_per_dollar(t2, B, COL_I, non_mining_pos);
w_nm_ih = w_nm_ib;
w_nm_g  = grp_va_per_dollar(t2, B, COL_G, pubserv_pos);
% non-resource export
fX_nonres = fX;
fX_nonres(mining_pos+1) = 0.0;
spendXnr = sum(fX_nonres);
ivXnr = B * fX_nonres;
w_nm_xnr = sum(ivXnr(non_mining_pos+1)) / spendXnr;
w_nm_m = leak_C;

% F2 market-ex-ag
market_pos = setdiff(non_mining_pos, [nonmarket_pos, agri_pos], 'stable');
m_c  = grp_va_per_dollar(t2, B, COL_C, market_pos);
m_ib = grp_va_per_dollar(t2, B, COL_I, market_pos);
m_ih = m_ib;
m_g  = grp_va_per_dollar(t2, B, COL_G, market_pos);
m_xnr = sum(ivXnr(market_pos+1)) / spendXnr;
fX_all = fd_vector(t2, COL_X);
spendX = sum(fX_all);
ivX_all = B * fX_all;
m_x = sum(ivX_all(market_pos+1)) / spendX;

% NMK pubserv content
n_c  = grp_va_per_dollar(t2, B, COL_C, pubserv_pos);
n_ib = grp_va_per_dollar(t2, B, COL_I, pubserv_pos);
n_ih = n_ib;
n_g  = w_nm_g;
n_x  = sum(ivX_all(pubserv_pos+1)) / spendX;
n_xnr = sum(ivXnr(pubserv_pos+1)) / spendXnr;
pubserv_va = sum(v(pubserv_pos+1));
pubserv_share = pubserv_va / total_va;

% ---- FULL SECTOR CONTENT PARTITION (2026-08-04, GDP(E)=GDP(P) identity closure) ----
% Generalises the register's owed "s_c decomposition" to EVERY demand component. The five
% industry groups partition all 115 industries exactly:
%     mining_pos | agri_pos | pubserv_pos | dwell_pos | market_pos
% so for each final-demand column the five VA contents plus the import+tax leak sum to 1 by
% construction. These are the numbers the identity closure needs: currently the model routes
% only m_k (market) and n_k (public services), leaving the mining/dwellings/agriculture content
% of every demand dollar unrouted -- measured 0.2260 per unit of demand growth against an
% unrouted GVA weight of 0.2321 (diagnostics/sd_gap_irf_decomp_report.txt, 2026-08-04).
% Dwellings = NONMARKET_CODES \ PUBSERV_CODES = ownership of dwellings + real estate services;
% it is inside nonmarket_pos (hence inside w_qn_nmk's VA share) but OUTSIDE pubserv_pos, which
% is what n_k is built on -- so dwellings content is genuinely missing from the routing, not
% double-counted.
DWELL_CODES = setdiff(NONMARKET_CODES, PUBSERV_CODES, 'stable');
dwell_pos   = arrayfun(@(c) find(codes==c,1)-1, DWELL_CODES);

% self-assert the partition rather than trusting the code lists (a wrong set would silently
% produce contents that do not sum to the domestic VA share)
all_pos = sort([mining_pos(:); agri_pos(:); pubserv_pos(:); dwell_pos(:); market_pos(:)]);
assert(isequal(all_pos(:)', 0:114), ...
    'build_io_bridge: the five sector groups do not partition 0:114 -- content rows would not close');

sector_pos  = {mining_pos, agri_pos, pubserv_pos, dwell_pos, market_pos};
sector_name = {'mn', 'ag', 'n', 'dw', 'm'};
fd_cols     = {COL_C, COL_I, COL_G, COL_X};
fd_name     = {'c', 'ib', 'g', 'x'};
content = struct();
for ci = 1:numel(fd_cols)
    tot = 0.0;
    for si = 1:numel(sector_pos)
        r = grp_va_per_dollar(t2, B, fd_cols{ci}, sector_pos{si});
        content.(sprintf('%s_%s', sector_name{si}, fd_name{ci})) = r;
        tot = tot + r;
    end
    content.(sprintf('leak_%s', fd_name{ci})) = 1.0 - tot;   % imports + net product taxes
end
% cross-check against the independently-derived m_k/n_k already computed above
assert(abs(content.m_c  - m_c ) < 1e-12, 'build_io_bridge: m_c  partition disagrees with the F2 value');
assert(abs(content.m_ib - m_ib) < 1e-12, 'build_io_bridge: m_ib partition disagrees with the F2 value');
assert(abs(content.m_g  - m_g ) < 1e-12, 'build_io_bridge: m_g  partition disagrees with the F2 value');
assert(abs(content.m_x  - m_x ) < 1e-12, 'build_io_bridge: m_x  partition disagrees with the F2 value');
assert(abs(content.n_c  - n_c ) < 1e-12, 'build_io_bridge: n_c  partition disagrees with the F2 value');
assert(abs(content.n_x  - n_x ) < 1e-12, 'build_io_bridge: n_x  partition disagrees with the F2 value');

% NON-RESOURCE export rows for the same five-sector partition. The model's demand-driven export
% leg (RER/world-activity) is economically NON-RESOURCE -- resource volumes are price-rationed
% (register §5.44) and already enter via dln_x_res = eta_xm*(dln_Q_m-g_qm). Applying the
% TOTAL-export average m_x=0.3438 to the whole export leg, as dln_Q_nm_dem currently does,
% therefore understates the market content of a demand-driven export change: m_xnr=0.5333.
for si = 1:numel(sector_pos)
    content.(sprintf('%s_xnr', sector_name{si})) = sum(ivXnr(sector_pos{si}+1)) / spendXnr;
end
content.leak_xnr = 1.0 - sum(cellfun(@(s) content.(sprintf('%s_xnr', s)), sector_name));

% NON-RENT CONSUMPTION rows (2026-08-04, principal's point on the dwellings content of C).
% dw_c = 0.1766 of every consumption dollar is DWELLINGS VA, i.e. actual + imputed RENT. Rent is
% proportional to the dwelling capital STOCK, which is predetermined and moves only through housing
% investment -- so under a cyclical shock rent consumption is ~flat and the MARGINAL dwellings
% content of a consumption CHANGE is ~0, even though the AVERAGE content is 17.7%. Non-rent
% consumption must therefore fall roughly in line with total consumption, and the content of that
% change is the non-rent vector below (dwellings row zeroed out of the consumption column, exactly
% the fX_nonres construction used for exports).
% NB this does NOT contradict register §5.44 leg (1): that leg established dwellings IS demand-fed
% in the LONG run (beta_dw_c/rho_dw, LR 0.9636). That long-run channel IS the stock channel; the
% claim here is only about the impact/short-run split, and the two are consistent.
fC_all = fd_vector(t2, COL_C);
fC_nonrent = fC_all;
fC_nonrent(dwell_pos+1) = 0.0;
spendCnr = sum(fC_nonrent);
ivCnr = B * fC_nonrent;
for si = 1:numel(sector_pos)
    content.(sprintf('%s_cnr', sector_name{si})) = sum(ivCnr(sector_pos{si}+1)) / spendCnr;
end
content.leak_cnr = 1.0 - sum(cellfun(@(s) content.(sprintf('%s_cnr', s)), sector_name));
% GROSS-VALUE share of rent in household consumption -- the weight the split identity uses
% (m_c == s*m_crent + (1-s)*m_cnr). NOT the same object as dw_c, which is the dwellings VA
% CONTENT per dollar of consumption; this is the rent line's share of the consumption column.
s_crent_val = sum(fC_all(dwell_pos+1)) / sum(fC_all);
assert(abs((spendCnr + sum(fC_all(dwell_pos+1))) - sum(fC_all)) < 1e-6, ...
    'build_io_bridge: consumption rent/non-rent split does not sum to total consumption');

% RESOURCE export rows: fX_res is fX with everything EXCEPT the mining rows zeroed, so
% fX_res + fX_nonres == fX exactly and the value-weighted split below is an identity.
fX_res = zeros(size(fX));
fX_res(mining_pos+1) = fX(mining_pos+1);
spendXres = sum(fX_res);
ivXres = B * fX_res;
for si = 1:numel(sector_pos)
    content.(sprintf('%s_xres', sector_name{si})) = sum(ivXres(sector_pos{si}+1)) / spendXres;
end
content.leak_xres = 1.0 - sum(cellfun(@(s) content.(sprintf('%s_xres', s)), sector_name));
% gross value shares of the two export legs (these, not w_x_res, are what the split identity uses)
s_xres_val = spendXres / spendX;
assert(abs((spendXres + spendXnr) - spendX) < 1e-6, 'build_io_bridge: export res/non-res split does not sum to total exports');
% value-weighted identity: m_x == s*m_xres + (1-s)*m_xnr, for every sector row
for si = 1:numel(sector_name)
    lhs = content.(sprintf('%s_x', sector_name{si}));
    rhs = s_xres_val*content.(sprintf('%s_xres', sector_name{si})) + (1-s_xres_val)*content.(sprintf('%s_xnr', sector_name{si}));
    assert(abs(lhs-rhs) < 1e-10, sprintf('build_io_bridge: export split identity fails for sector %s', sector_name{si}));
end
assert(abs(content.m_xnr - m_xnr) < 1e-12, 'build_io_bridge: m_xnr partition disagrees with the F2 value');
assert(abs(content.n_xnr - n_xnr) < 1e-12, 'build_io_bridge: n_xnr partition disagrees with the F2 value');

% ===== THREE-WAY EXPORT PARTITION: resource / AGRICULTURE / other (2026-08-04) =====
% The two-way res/non-res split leaves FARM exports inside the non-resource row, where they are
% valued at m_xnr = 0.5333 market VA -- while a farm export is mostly AGRICULTURE VA. That is why
% the identity census could not close eps_ag / eps_y_ag: an agriculture supply shock has no
% expenditure counterpart it can be routed at the right content. The prerequisite recorded in
% research/gdp_identity_closure_2026-08-04/SPEC.md §4n was "a three-way export content partition
% out of build_io_bridge.m", and it needs no new data at all -- agri_pos is already computed above
% and the carve is the identical zero-the-other-rows construction fX_res uses.
fX_ag = zeros(size(fX));
fX_ag(agri_pos+1) = fX(agri_pos+1);
spendXag = sum(fX_ag);
ivXag = B * fX_ag;
for si = 1:numel(sector_pos)
    content.(sprintf('%s_xag', sector_name{si})) = sum(ivXag(sector_pos{si}+1)) / spendXag;
end
content.leak_xag = 1.0 - sum(cellfun(@(s) content.(sprintf('%s_xag', s)), sector_name));
s_xag_val = spendXag / spendX;

% OTHER = everything that is neither mining nor agriculture.
fX_oth = fX; fX_oth(mining_pos+1) = 0.0; fX_oth(agri_pos+1) = 0.0;
spendXoth = sum(fX_oth);
ivXoth = B * fX_oth;
for si = 1:numel(sector_pos)
    content.(sprintf('%s_xoth', sector_name{si})) = sum(ivXoth(sector_pos{si}+1)) / spendXoth;
end
content.leak_xoth = 1.0 - sum(cellfun(@(s) content.(sprintf('%s_xoth', s)), sector_name));
s_xoth_val = spendXoth / spendX;

assert(abs((spendXres + spendXag + spendXoth) - spendX) < 1e-6, ...
    'build_io_bridge: three-way export split does not sum to total exports');
assert(abs((s_xres_val + s_xag_val + s_xoth_val) - 1.0) < 1e-12, ...
    'build_io_bridge: three-way export gross shares do not sum to 1');
% value-weighted identity, sector by sector: m_x == s_res*m_xres + s_ag*m_xag + s_oth*m_xoth.
% Asserted, not asserted-of -- exactly as the two-way split is, so a mis-carve is caught here
% rather than surfacing later as a closure failure in the .mod.
for si = 1:numel(sector_name)
    lhs = content.(sprintf('%s_x', sector_name{si}));
    rhs = s_xres_val*content.(sprintf('%s_xres', sector_name{si})) ...
        + s_xag_val *content.(sprintf('%s_xag',  sector_name{si})) ...
        + s_xoth_val*content.(sprintf('%s_xoth', sector_name{si}));
    assert(abs(lhs-rhs) < 1e-10, sprintf('build_io_bridge: 3-way export split identity fails for sector %s', sector_name{si}));
end

% ===== DWELLING-INVESTMENT CARVE (2026-08-04, GDP(E)=GDP(P) identity closure Task 3) =====
% The model sets m_ih := m_ib and n_ih := n_ib with the stated reason "ABS 5209 GFCF not
% asset-split", and mu_iad_ih is a wp1044 literal. The w_iad audit's third objection -- that an AU
% ih content is "genuinely unobtainable in-repo" -- rests on the INSTITUTIONAL axis: Table 2's three
% GFCF columns are private / public corporations / general government (measured totals 457042.0 /
% 41224.2 / 108041.9 AUD m), so dwellings cannot be separated from other private GFCF THAT WAY.
% That is true and is not what is done here.
%
% The PRODUCT axis is a different matter and it is already in the table. IOIG 3001 is
% "Residential building construction" -- a single product row -- so the dwelling-investment bundle
% is carved by the identical zero-the-other-rows construction fX_res / fX_ag already use, with no
% new data. Same discharge as the Stage I export blocker (SPEC.md §4s).
%
% SCOPE, stated because it is a real limitation and not a rounding one: this is NEW RESIDENTIAL
% BUILDING as a product. The national-accounts dwelling-investment aggregate ln_IH also contains
% alterations & additions (which are the same product and so are covered) and OWNERSHIP TRANSFER
% COSTS (legal/agent/stamp-duty services, which are not, and which au_pac.mod carves out separately
% anyway -- research/OTC_STAMP_DUTY). So these rows describe the construction bundle, which is what
% the demand accumulators and the iad index actually route.
RESID_BUILD_CODE = 3001;
resid_pos = find(codes == RESID_BUILD_CODE, 1) - 1;
assert(~isempty(resid_pos), 'build_io_bridge: IOIG 3001 (residential building construction) not found');
fI_all = fd_vector_multi(t2, COL_I);
fI_ih  = zeros(size(fI_all));
fI_ih(resid_pos+1) = fI_all(resid_pos+1);
spendIih = sum(fI_ih);
assert(spendIih > 0, 'build_io_bridge: residential building GFCF is zero -- wrong column or code');
ivIih = B * fI_ih;
for si = 1:numel(sector_pos)
    content.(sprintf('%s_ih', sector_name{si})) = sum(ivIih(sector_pos{si}+1)) / spendIih;
end
content.leak_ih = 1.0 - sum(cellfun(@(s) content.(sprintf('%s_ih', s)), sector_name));
s_ih_val = spendIih / sum(fI_all);   % residential building's gross share of total GFCF

% ===== GENERAL-GOVERNMENT GFCF CARVE (2026-08-04, identity closure Task 2) =====
% The model routes general-government GFCF (w_gi = 0.04 of GDP) at the BUSINESS-investment content
% m_ib/n_ib, and phi_iad_ig gives it the business-investment IMPORT content mu_iad_ib, both on the
% stated ground that "government GFCF is ordinary non-mining capital formation" (au_pac.mod, the
% phi_iad_ig note). That stand-in is not necessary: the INSTITUTIONAL axis that makes the dwelling
% split impossible is exactly the axis that makes this one trivial -- COL_I(3) IS the
% general-government GFCF column (measured total 108041.9 AUD m, vs 457042.0 private and 41224.2
% public corporations). So gi gets its own five-sector partition from the same machinery.
fI_gi = fd_vector(t2, COL_I(3));
spendIgi = sum(fI_gi);
assert(spendIgi > 0, 'build_io_bridge: general-government GFCF column is empty');
ivIgi = B * fI_gi;
for si = 1:numel(sector_pos)
    content.(sprintf('%s_gi', sector_name{si})) = sum(ivIgi(sector_pos{si}+1)) / spendIgi;
end
content.leak_gi = 1.0 - sum(cellfun(@(s) content.(sprintf('%s_gi', s)), sector_name));
s_gi_val = spendIgi / sum(fI_all);   % general government's gross share of total GFCF

% ===== LEONTIEF CLOSURE DIAGNOSTIC (2026-08-04) -- ⚠ THIS CURRENTLY FAILS. =====
% Every coefficient this file emits is B*f/sum(f) for some final-demand slice f, with
% B = V_hat*(Table7/100). That construction is only meaningful if the bridge CLOSES: applied to
% TOTAL final demand it must return total GVA, and (I-A)^{-1}*f must return the gross-output vector.
% Nothing checked either, and both fail:
%     sum(B*f_totalFD) / GVA(V1)          = 1.020185   (+2.02% VA over-attribution)
%     sum(L*f_totalFD) / sum(x)           = 0.988662
%     sum|L*f - x| / sum(x)               = 0.0929     (9.29% of gross output, PRODUCT BY PRODUCT)
% The aggregate miss is 2%; the PRODUCT-LEVEL miss is not. Worst rows measured 2026-08-04:
% IOIG 1701 -57.9%, IOIG 5701 -37.6%, IOIG 9402 -37.5%, IOIG 6601 -33.4%, IOIG 2401 -31.7%,
% IOIG 3001 +28.9%, IOIG 3002 +23.9%, IOIG 3901 +24.6%.
% READ: Table 7's Leontief inverse and Table 2's flows are NOT on a mutually consistent basis as
% they are combined here (candidate causes, none yet verified: industry-vs-product axis, direct-vs-
% indirect allocation of imports, or a valuation difference). This is the origin of the closure gap
% that au_pac.mod's s_m/s_n scalars absorb -- s_m = 0.9715 is charging a BRIDGE defect to the
% CONTENTS. It also means every m_*/n_* coefficient carries a product-level uncertainty far larger
% than any of the content corrections made on top of them.
% ⚠ SPECIFICALLY: the dwelling carve above sits on IOIG 3001, one of the worst-affected rows.
% NOT an assert: making it fatal would stop the builder and the coefficients are still the best
% available. It is COMPUTED, PRINTED and WRITTEN INTO THE CSV so the defect cannot go quiet again.
fFD_all = fd_vector(t2, COL_C) + fd_vector_multi(t2, COL_I) + fd_vector(t2, COL_G) ...
        + fd_vector(t2, COL_INV) + fd_vector(t2, COL_X);
iv_all  = B * fFD_all;
x_hat   = L * fFD_all;
leontief_va_ratio    = sum(iv_all) / total_va;
leontief_x_ratio     = sum(x_hat)  / sum(x);
leontief_resid_share = sum(abs(x_hat(:) - x(:))) / sum(x);
fprintf(['\n*** LEONTIEF CLOSURE DIAGNOSTIC ***\n' ...
         '    sum(B*f_totalFD)/GVA   = %.6f   [1.000000 required]\n' ...
         '    sum(L*f_totalFD)/sum(x)= %.6f   [1.000000 required]\n' ...
         '    sum|L*f - x|/sum(x)    = %.6f   [0 required]\n' ...
         '    See the note at this block in build_io_bridge.m before trusting any coefficient.\n\n'], ...
        leontief_va_ratio, leontief_x_ratio, leontief_resid_share);

w_x_res = mining_export_share_gross;

% ---- write io_bridge_coefficients.csv (LF) ----
fid = fopen(OUT_BRIDGE, 'w');
w = @(s) fprintf(fid, '%s\n', s);
w('coefficient,value,basis,description');
w(sprintf('w_nm_c,%.6f,nominal_basic_price,non-mining-market VA content per $ of consumption', w_nm_c));
w(sprintf('w_nm_ib,%.6f,nominal_basic_price,non-mining-market VA content per $ of business investment (GFCF)', w_nm_ib));
w(sprintf('w_nm_ih,%.6f,nominal_basic_price,non-mining-market VA content per $ of housing investment (=GFCF content)', w_nm_ih));
w(sprintf('w_nm_g,%.6f,nominal_basic_price,NON-MARKET (public-services excl dwellings) VA content per $ of govt spend - routes G to non-market POTENTIAL (theta_g_nmk); re-derived 2026-06-14 Fix A (was 0.886118=non-MINING content = over-attribution bug)', w_nm_g));
w(sprintf('w_nm_xnr,%.6f,nominal_basic_price,non-mining-market VA content per $ of NON-RESOURCE exports', w_nm_xnr));
w(sprintf('w_nm_m,%.6f,nominal_basic_price,import+tax leakage per $ of consumption (m_nm subtraction weight)', w_nm_m));
w(sprintf('m_c,%.6f,nominal_basic_price,F2: MARKET-EX-AG VA content per $ of consumption (non-market + agriculture carved out; Phase 2 2026-06-15)', m_c));
w(sprintf('m_ib,%.6f,nominal_basic_price,F2: market-ex-ag VA content per $ of business investment', m_ib));
w(sprintf('m_ih,%.6f,nominal_basic_price,F2: market-ex-ag VA content per $ of housing investment', m_ih));
w(sprintf('m_g,%.6f,nominal_basic_price,F2: market-ex-ag VA content per $ of government spend (I-O B-matrix; != routing (1-w_nm_g))', m_g));
w(sprintf('m_x,%.6f,nominal_basic_price,F2: market-ex-ag VA content per $ of TOTAL exports', m_x));
w(sprintf('m_xnr,%.6f,nominal_basic_price,F2: market-ex-ag VA content per $ of NON-RESOURCE exports', m_xnr));
w(sprintf('n_c,%.6f,nominal_basic_price,NMK: non-market (public-services excl dwellings) VA content per $ of consumption (private health/edu chuc; demand-determined non-market 2026-06-24)', n_c));
w(sprintf('n_ib,%.6f,nominal_basic_price,NMK: non-market VA content per $ of business investment', n_ib));
w(sprintf('n_ih,%.6f,nominal_basic_price,NMK: non-market VA content per $ of housing investment (=GFCF content)', n_ih));
w(sprintf('n_g,%.6f,nominal_basic_price,NMK: non-market VA content per $ of govt spend (= w_nm_g; govt-consumption own-production demand leg n_gc)', n_g));
w(sprintf('n_x,%.6f,nominal_basic_price,NMK: non-market VA content per $ of TOTAL exports (intl-education export leg)', n_x));
w(sprintf('n_xnr,%.6f,nominal_basic_price,NMK: non-market VA content per $ of NON-RESOURCE exports', n_xnr));
w(sprintf('pubserv_share,%.6f,nominal_va_share,public-services (excl dwellings) VA share of GVA = the n_i closure target (model w_qn_nmk chain-volume 0.1849)', pubserv_share));
% ---- GDP(E)=GDP(P) identity-closure content rows (2026-08-04) ----
% Per demand component: mining / dwellings / agriculture VA content, plus the import+tax leak.
% m_k and n_k above are the same partition's market and public-services rows (asserted equal).
% Sum over the five sectors + leak_k == 1 exactly, by construction and by the partition assert.
w(sprintf('s_xres_val,%.6f,nominal_gross_share,GROSS-VALUE share of resource exports in total exports (the weight the m_x = s*m_xres + (1-s)*m_xnr split identity uses; NOT w_x_res)', s_xres_val));
w(sprintf('s_crent_val,%.6f,nominal_gross_share,GROSS-VALUE share of RENT (actual+imputed, ownership of dwellings) in household consumption -- the weight the m_c = s*m_crent + (1-s)*m_cnr split identity uses. NOT dw_c, which is dwellings VA CONTENT per $ of consumption', s_crent_val));
fd_all = [fd_name, {'xnr'}, {'xres'}, {'xag'}, {'xoth'}, {'cnr'}];
for ci = 1:numel(fd_all)
    kk = fd_all{ci};
    w(sprintf('mn_%s,%.6f,nominal_basic_price,MINING VA content per $ of %s (identity-closure row 2026-08-04; currently UNROUTED in au_pac.mod)', kk, content.(sprintf('mn_%s',kk)), kk));
    w(sprintf('dw_%s,%.6f,nominal_basic_price,DWELLINGS (ownership of dwellings + real estate) VA content per $ of %s (identity-closure row 2026-08-04; currently UNROUTED)', kk, content.(sprintf('dw_%s',kk)), kk));
    w(sprintf('ag_%s,%.6f,nominal_basic_price,AGRICULTURE VA content per $ of %s (identity-closure row 2026-08-04; currently UNROUTED)', kk, content.(sprintf('ag_%s',kk)), kk));
    if any(strcmp(kk,{'xnr','xres','xag','xoth','cnr'}))
        w(sprintf('m_%s,%.6f,nominal_basic_price,MARKET-ex-ag VA content per $ of %s exports (identity-closure row 2026-08-04)', kk, content.(sprintf('m_%s',kk)), kk));
        w(sprintf('n_%s,%.6f,nominal_basic_price,NMK public-services VA content per $ of %s exports (identity-closure row 2026-08-04)', kk, content.(sprintf('n_%s',kk)), kk));
    end
    w(sprintf('leak_%s,%.6f,nominal_basic_price,IMPORT+NET-PRODUCT-TAX content per $ of %s (residual of the five-sector partition; the import part is what the iad block must reproduce)', kk, content.(sprintf('leak_%s',kk)), kk));
end
% DWELLING-INVESTMENT rows (2026-08-04, Task 3): IOIG 3001 "Residential building construction" as
% bought for GFCF. Written explicitly rather than through the loop above because that loop's
% descriptions say "per $ of ... exports". See the carve block for the scope caveat (OTC excluded).
w(sprintf('m_ih_io,%.6f,nominal_basic_price,MARKET-ex-ag VA content per $ of DWELLING investment (IOIG 3001 residential building as GFCF; the model instead sets m_ih := m_ib)', content.m_ih));
w(sprintf('n_ih_io,%.6f,nominal_basic_price,NMK public-services VA content per $ of DWELLING investment (IOIG 3001)', content.n_ih));
w(sprintf('mn_ih_io,%.6f,nominal_basic_price,MINING VA content per $ of DWELLING investment (IOIG 3001; currently UNROUTED in au_pac.mod)', content.mn_ih));
w(sprintf('dw_ih_io,%.6f,nominal_basic_price,DWELLINGS VA content per $ of DWELLING investment (IOIG 3001; currently UNROUTED)', content.dw_ih));
w(sprintf('ag_ih_io,%.6f,nominal_basic_price,AGRICULTURE VA content per $ of DWELLING investment (IOIG 3001; currently UNROUTED)', content.ag_ih));
w(sprintf('leak_ih_io,%.6f,nominal_basic_price,IMPORT+NET-PRODUCT-TAX content per $ of DWELLING investment (IOIG 3001; this is what mu_iad_ih must reproduce)', content.leak_ih));
w(sprintf('s_ih_val,%.6f,nominal_gross_share,GROSS-VALUE share of residential building construction in TOTAL GFCF (all three institutional columns)', s_ih_val));
% GENERAL-GOVERNMENT GFCF rows (2026-08-04, Task 2): COL_I(3) alone.
w(sprintf('m_gi_io,%.6f,nominal_basic_price,MARKET-ex-ag VA content per $ of GENERAL-GOVERNMENT GFCF (the model instead routes gi at m_ib)', content.m_gi));
w(sprintf('n_gi_io,%.6f,nominal_basic_price,NMK public-services VA content per $ of GENERAL-GOVERNMENT GFCF', content.n_gi));
w(sprintf('mn_gi_io,%.6f,nominal_basic_price,MINING VA content per $ of GENERAL-GOVERNMENT GFCF (currently UNROUTED)', content.mn_gi));
w(sprintf('dw_gi_io,%.6f,nominal_basic_price,DWELLINGS VA content per $ of GENERAL-GOVERNMENT GFCF (currently UNROUTED)', content.dw_gi));
w(sprintf('ag_gi_io,%.6f,nominal_basic_price,AGRICULTURE VA content per $ of GENERAL-GOVERNMENT GFCF (currently UNROUTED)', content.ag_gi));
w(sprintf('leak_gi_io,%.6f,nominal_basic_price,IMPORT+NET-PRODUCT-TAX content per $ of GENERAL-GOVERNMENT GFCF (this is what the phi_iad_ig leg must reproduce)', content.leak_gi));
w(sprintf('s_gi_val,%.6f,nominal_gross_share,GROSS-VALUE share of general-government GFCF in TOTAL GFCF', s_gi_val));
% LEONTIEF CLOSURE DIAGNOSTIC rows -- tracked so the defect is visible to every reader of the CSV
% and to check_prose_staleness / any future audit. See the note at the diagnostic block above.
w(sprintf('leontief_va_ratio,%.6f,diagnostic,sum(B*f_totalFD)/GVA -- MUST be 1.000000; anything else means the bridge over- or under-attributes VA and the au_pac.mod s_m/s_n closure scalars are absorbing a BRIDGE defect', leontief_va_ratio));
w(sprintf('leontief_x_ratio,%.6f,diagnostic,sum(L*f_totalFD)/sum(x) -- MUST be 1.000000', leontief_x_ratio));
w(sprintf('leontief_resid_share,%.6f,diagnostic,sum|L*f-x|/sum(x) -- MUST be 0; the PRODUCT-LEVEL miss, far larger than the aggregate one', leontief_resid_share));
w(sprintf('w_x_res,%.6f,gross_value,resource (mining) share of total exports - composite-export weight', w_x_res));
w(sprintf('s_xag_val,%.6f,nominal_gross_share,GROSS-VALUE share of AGRICULTURE exports in total exports (the weight the 3-way m_x = s_res*m_xres + s_ag*m_xag + s_oth*m_xoth identity uses)', s_xag_val));
w(sprintf('s_xoth_val,%.6f,nominal_gross_share,GROSS-VALUE share of NEITHER-mining-nor-agriculture exports in total exports (3-way split residual leg)', s_xoth_val));
w(sprintf('w_qn_m,%.6f,nominal_va_share,mining VA share of GVA (NOMINAL - use chain-volume share for ln_QN/yhat_au)', w_qn_m));
w(sprintf('w_qn_nm,%.6f,nominal_va_share,non-mining-market VA share of GVA (residual)', w_qn_nm));
w(sprintf('w_qn_nmk,%.6f,nominal_va_share,non-market VA share of GVA', w_qn_nmk));
w(sprintf('w_qn_ag,%.6f,nominal_va_share,agriculture VA share of GVA (NOMINAL cross-check; .mod pins chain-volume 0.0213 from estimate_farm_gap.m) - Phase 2 carve', w_qn_ag));
w(sprintf('w_qn_nm_exag,%.6f,nominal_va_share,non-mining-market EX-AGRICULTURE VA share (= w_qn_nm - w_qn_ag; the m_i closure target after the Phase 2 carve)', w_qn_nm_exag));
w(sprintf('w_pq_m,%.6f,nominal_va_share,mining weight in composite VA deflator piQ', w_qn_m));
w(sprintf('w_pq_nm,%.6f,nominal_va_share,non-mining-market weight in composite VA deflator piQ', w_qn_nm));
w(sprintf('w_pq_nmk,%.6f,nominal_va_share,non-market weight in composite VA deflator piQ', w_qn_nmk));
w(sprintf('eta_xm,%.6f,va_to_export,resource-export VA-to-export elasticity (mining exports / mining VA)', eta_xm));
fclose(fid);

% ---- write closure_shares.csv (LF) ----
fid = fopen(OUT_CLOSURE, 'w');
w = @(s) fprintf(fid, '%s\n', s);
w('quantity,value,unit,note');
w(sprintf('gva,%.1f,AUD_million,GVA (V1) basic prices ABS 5209 2021-22', total_va));
w(sprintf('gdp_e,%.1f,AUD_million,GDP expenditure = total FD - imports (basic prices)', gdp_e));
w(sprintf('tax_wedge,%.1f,AUD_million,GDP-E minus GVA = taxes-on-products wedge (basic-price basis)', tax_wedge));
w(sprintf('tax_wedge_pct,%.6f,fraction,tax wedge as fraction of GDP-E (~0.8%%, NOT 6.29%%)', tax_wedge/gdp_e));
w(sprintf('mining_va,%.1f,AUD_million,mining gross value added', mining_va_direct));
w(sprintf('mining_va_share,%.6f,fraction,mining VA / GVA (nominal)', mining_va_share_direct));
w(sprintf('mining_gross_output,%.1f,AUD_million,mining product gross output (total use col125)', mining_go));
w(sprintf('mining_va_to_output,%.6f,fraction,mining VA / gross output', mining_va_to_output));
w(sprintf('resource_exports,%.1f,AUD_million,mining product exports (col123)', mining_exports));
w(sprintf('total_exports,%.1f,AUD_million,total exports (col123 all products)', total_exports));
w(sprintf('mining_export_share_gross,%.6f,fraction,mining share of total exports by gross value', mining_export_share_gross));
w(sprintf('mining_va_share_of_export_va,%.6f,fraction,mining within-VA share of export-induced VA', mining_va_share_X));
w(sprintf('eta_xm,%.6f,ratio,resource-export / mining-VA elasticity (~1.13)', eta_xm));
w(sprintf('nonmarket_va,%.1f,AUD_million,non-market (govt/edu/health/dwellings) VA', nonmarket_va));
w(sprintf('w_qn_m,%.6f,fraction,three-way partition mining weight', w_qn_m));
w(sprintf('w_qn_nm,%.6f,fraction,three-way partition non-mining-market weight', w_qn_nm));
w(sprintf('w_qn_nmk,%.6f,fraction,three-way partition non-market weight', w_qn_nmk));
w(sprintf('imports_total,%.1f,AUD_million,total imports P6', imports_total));
w(sprintf('total_final_demand,%.1f,AUD_million,C+G+I+INV+X at basic prices', total_fd));
fclose(fid);

fprintf('wrote %s\n', OUT_BRIDGE);
fprintf('wrote %s\n', OUT_CLOSURE);

% ============================ helper functions ============================
function tf = ismissing_cell(val)
    tf = false;
    if isa(val,'missing'); tf = true; return; end
    try
        if (isnumeric(val) || islogical(val)) && isscalar(val) && ismissing(val); tf = true; end
    catch
    end
    if (ischar(val) || isstring(val)) && isempty(char(val)); tf = true; end
end

function s = cell2str(val)
    if ischar(val); s = val;
    elseif isstring(val); s = char(val);
    else; s = num2str(val); end
end

function d = str2double_any(val)
    if isnumeric(val); d = double(val);
    else; d = str2double(cell2str(val)); end
end

function y = numcell(val)
    % python num(): float if numeric else 0.0
    if isnumeric(val) && isscalar(val) && ~ismissing(val)
        y = double(val);
    elseif islogical(val) && isscalar(val)
        y = double(val);
    else
        y = 0.0;
    end
end

function r = find_label_row(t, label)
    r = -1;
    for i = 1:size(t,1)
        val = t{i,1};
        if ischar(val) || isstring(val)
            if strcmp(strtrim(char(val)), label); r = i; return; end
        end
    end
end

function f = fd_vector(t2, col)
    f = zeros(115,1);
    for i = 0:114
        f(i+1) = numcell(t2{i+2, col});
    end
end

function f = fd_vector_multi(t2, cols)
    f = zeros(115,1);
    for k = 1:numel(cols)
        f = f + fd_vector(t2, cols(k));
    end
end

function r = nonmin_va_per_dollar(t2, B, cols, non_mining_pos)
    f = fd_vector_multi(t2, cols);
    spend = sum(f);
    iv = B * f;
    if spend ~= 0
        r = sum(iv(non_mining_pos+1)) / spend;
    else
        r = 0.0;
    end
end

function r = grp_va_per_dollar(t2, B, cols, grp_pos)
    f = fd_vector_multi(t2, cols);
    spend = sum(f);
    iv = B * f;
    if spend ~= 0
        r = sum(iv(grp_pos+1)) / spend;
    else
        r = 0.0;
    end
end
