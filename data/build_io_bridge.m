% build_io_bridge.m -- the I-O value-added bridge behind every m_*/n_* content in au_pac.mod.
%   B = V_hat (I - A)^{-1}
% Reads io_tables_australia.xlsx. Emits io_bridge_coefficients.csv and closure_shares.csv (LF).
%
% =========================================================================================
% ⚠ BASIS REWRITE 2026-08-04 -- read this before changing any sheet or column reference.
% =========================================================================================
% Through 2026-08-04 this file combined THREE MUTUALLY INCONSISTENT OBJECTS and the resulting
% bridge did not close: sum(B*f_totalFD)/GVA = 1.020185 against a required 1.000000, and the
% PRODUCT-LEVEL miss was 9.29% of gross output. The ABS data were never the problem. From the
% workbook's own `table` contents sheet:
%
%   Table 2  Input by industry and final use category and Australian production and IMPORTS
%            by PRODUCT GROUP                       -> PRODUCT axis, imports INCLUDED
%   Table 3  IMPORTS -- supply by product group and inputs by industry and final use category
%   Table 5  INDUSTRY BY INDUSTRY flow table (DIRECT allocation of imports)
%   Table 7  Total requirement coefficients (DIRECT allocation)  == inv(I-A) OF TABLE 5
%   Table 17 Primary input content (total requirements) per $100 of final use BY INDUSTRY
%
% Table 7 is the Leontief inverse of TABLE 5's industry-by-industry, DOMESTIC-ONLY system.
% The old code applied it to TABLE 2's PRODUCT-axis, imports-INCLUSIVE final demand, and built
% V_hat as industry VA (Table 2's V1 ROW, correct) over PRODUCT total use (Table 2 col 126,
% wrong object). Three mismatches in one construction. The 115 IOIG codes are shared between
% the product and industry classifications, which is exactly why it was invisible: the matrices
% conform, they just do not mean the same thing.
%
% VERIFIED (research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/leontief_basis_probe.txt):
%   max|Table7/100 - inv(I - Z5*diag(1/x5))| = 1.19e-06   -- the published table is SOUND
%   Table 5 row balance rowsum(Z5)+FD = x5               to 3.9e-06
%   Table 5 (domestic) + Table 3 (imports) = Table 2      to <=3e-07, EVERY final-use column
%
% THE CORRECT CONSTRUCTION, and why the denominator is forced. au_pac.mod's closure is
% Sum_j w_j*m_j = w_qn_nm with Sum_j w_j = 1.23 > 1: the import leak lives INSIDE m_j. So m_j
% must be domestic VA per dollar of TOTAL spend --
%
%     content_{s,k} = sum_{i in s} [ V_hat_dom * L_dom * f_dom,k ]_i  /  total_spend_k
%
%   numerator   : Table 5 -- domestic-only A, domestically-sourced final demand
%   denominator : Table 5 (domestic) + Table 3 (directly imported) = total spend
%   leak        = 1 - sum_s content = direct imports + indirect imports + net product taxes
%
% This closes to 6e-09 aggregate AND product-by-product, and reproduces Table 17's
% INDEPENDENTLY PUBLISHED primary-input content to 3.6e-06 max (the old basis: 0.622 max).
% Both are now ASSERTS below, not prints -- see the CLOSURE ASSERTS block.
%
% ⚠ A SECOND, SEPARATE DEFECT, fixed here at the same time. The basis error was only ~0.55pp of
% the ~10pp s_m closure gap. The larger half was a LEG CARVE error in the model: m_ib is the
% content of ALL GFCF -- residential building and general-government GFCF included -- and
% au_pac.mod applies it to w_ib AND to w_gi while separately routing w_ih at m_ih_io. The same
% dollars were valued at the wrong content twice over. This file therefore now also emits
% m_ibx/n_ibx etc: BUSINESS GFCF = total GFCF minus residential building (IOIG 3001) minus the
% general-government column. Those, m_ih_io and m_gi_io PARTITION gross fixed capital formation
% exactly, which is what makes the closure an identity rather than a target.
% Full derivation: research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/SPEC.md sec 4x.
% =========================================================================================

HERE = fileparts(mfilename('fullpath'));
if isempty(HERE); HERE = pwd; end
XLSX = fullfile(HERE, 'io_tables_australia.xlsx');
OUT_BRIDGE = fullfile(HERE, 'io_bridge_coefficients.csv');
OUT_CLOSURE = fullfile(HERE, 'closure_shares.csv');

MINING_CODES = [601, 701, 801, 802, 901, 1001];
AGRICULTURE_CODES = [101, 102, 103, 201, 301, 401, 501];

% Final-demand columns. Tables 2, 3, 5 and 8 all share this column layout (verified: for every
% one of them, col117 + sum(col118..col124) == col126 to rounding).
COL_INTERMED = 117;   % total intermediate use
COL_C = 118;          % household consumption
COL_G = 119;          % government consumption
COL_I = [120, 121, 122];  % GFCF: private / public corporations / general government
COL_INV = 123;        % changes in inventories
COL_X = 124;          % exports
COL_TFD = 125;        % total final demand
COL_TOTUSE = 126;     % total (row: total use; column: gross output)

ROW_IMPORTS_LABEL = 'P6';
ROW_GVA_LABEL = 'V1';

% Table 5 fixed row indices (industry-by-industry, direct allocation). Asserted below rather
% than trusted -- a shifted sheet would otherwise silently produce a plausible wrong bridge.
T5_ROW_T1  = 118;   % total intermediate input
T5_ROW_P6  = 125;   % imports, as a PRIMARY INPUT under direct allocation
T5_ROW_TOT = 127;   % column total = industry gross output at basic prices
T5_ROW_V1  = 129;   % gross value added at basic prices

% ---- load sheets as cell arrays ----
ws_code = readcell(XLSX, 'Sheet', 'code');
t2 = readcell(XLSX, 'Sheet', 'Table 2');
t3 = readcell(XLSX, 'Sheet', 'Table 3');    % imports only -- supplies the DENOMINATOR
t5 = readcell(XLSX, 'Sheet', 'Table 5');    % industry x industry, direct allocation
t7 = readcell(XLSX, 'Sheet', 'Table 7');    % its published Leontief inverse (a falsifier here)
t17 = readcell(XLSX, 'Sheet', 'Table 17');  % published primary-input content (a falsifier here)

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

% ---- core matrices, ALL on Table 5's industry-by-industry domestic-only basis ----
% Z5 = the 115x115 domestic intermediate block; x5 = industry gross output (column totals);
% v5 = basic-price GVA by industry.  Under DIRECT allocation, imports are a primary input row
% (P6) and do not appear in Z5, which is exactly what a DOMESTIC value-added multiplier needs.
Z5 = zeros(115,115);
for r = 1:115
    for c = 1:115
        Z5(r,c) = numcell(t5{r+1, c+1});
    end
end
x5 = zeros(115,1); v5 = zeros(115,1); t1_5 = zeros(115,1);
for c = 1:115
    x5(c)   = numcell(t5{T5_ROW_TOT, c+1});
    v5(c)   = numcell(t5{T5_ROW_V1,  c+1});
    t1_5(c) = numcell(t5{T5_ROW_T1,  c+1});
end
assert(all(x5 > 0), 'build_io_bridge: Table 5 gross-output row is not all positive -- wrong row index');
assert(max(abs(sum(Z5,1)' - t1_5)./x5) < 1e-4, ...
    'build_io_bridge: colsum(Z5) does not match Table 5''s own T1 row -- the sheet layout moved');

x = x5(:).';          % kept for the legacy mining-aggregate code below
v = v5(:).';
gva = sum(v5);

V_hat = diag(v5 ./ x5);

% Leontief inverse. Built from Table 5's OWN flows so that L*f == x holds by construction and
% the closure asserts below can be exact rather than 4-significant-figure. Table 7 is then used
% as an INDEPENDENT FALSIFIER on the reconstruction rather than as the source.
L = inv(eye(115) - Z5*diag(1./x5));   %#ok<MINV>  explicit inverse is the object itself here
L7 = zeros(115,115);
for r = 1:115
    for c = 1:115
        L7(r,c) = numcell(t7{r+1, c+1});
    end
end
L7 = L7 / 100.0;
L7_MAXDEV = max(abs(L(:) - L7(:)));
assert(L7_MAXDEV < 1e-4, sprintf(['build_io_bridge: the reconstructed Leontief inverse ' ...
    'disagrees with the PUBLISHED Table 7 by %.3e (>1e-4). Either Table 5 or Table 7 is not ' ...
    'the sheet this file thinks it is -- do NOT proceed.'], L7_MAXDEV));

B = V_hat * L;

% ---- mining aggregates ----
mining_va_direct = sum(v(mining_pos+1));
total_va = sum(v);
mining_va_share_direct = mining_va_direct / total_va;

mining_go = sum(x(mining_pos+1));
mining_va_to_output = mining_va_direct / mining_go;

% ---- THE TWO FINAL-DEMAND BASES ------------------------------------------------------------
% D_* : DOMESTICALLY-SOURCED final demand, Table 5, INDUSTRY axis. Drives the numerator.
% M_* : DIRECTLY IMPORTED final demand, Table 3, PRODUCT axis. Only ever summed into the
%       denominator, so the axis difference does not enter a matrix product.
% Their sum reproduces Table 2's total-use final demand column for column, asserted below.
D_C = fd_vector(t5, COL_C);      M_C = fd_vector(t3, COL_C);
D_G = fd_vector(t5, COL_G);      M_G = fd_vector(t3, COL_G);
D_I = fd_vector_multi(t5, COL_I); M_I = fd_vector_multi(t3, COL_I);
D_INV = fd_vector(t5, COL_INV);  M_INV = fd_vector(t3, COL_INV);
D_X = fd_vector(t5, COL_X);      M_X = fd_vector(t3, COL_X);
D_GI = fd_vector(t5, COL_I(3));  M_GI = fd_vector(t3, COL_I(3));

% FALSIFIER: Table 5 (domestic) + Table 3 (imports) must reproduce Table 2 (total), column by
% column. This is what licenses using a Table-5 numerator against a total-spend denominator.
for pair = {{D_C,M_C,COL_C,'C'}, {D_G,M_G,COL_G,'G'}, {D_INV,M_INV,COL_INV,'INV'}, ...
            {D_X,M_X,COL_X,'X'}}
    p = pair{1};
    tot2 = sum(fd_vector(t2, p{3}));
    assert(abs(sum(p{1}) + sum(p{2}) - tot2) <= 1e-5*max(tot2,1), sprintf( ...
        'build_io_bridge: Table5+Table3 ~= Table2 for the %s column -- the basis assumption fails', p{4}));
end
tot2I = sum(fd_vector_multi(t2, COL_I));
assert(abs(sum(D_I) + sum(M_I) - tot2I) <= 1e-5*tot2I, ...
    'build_io_bridge: Table5+Table3 ~= Table2 for the GFCF columns');

mining_exports = sum(D_X(mining_pos+1)) + sum(M_X(mining_pos+1));
total_exports  = sum(D_X) + sum(M_X);
mining_export_share_gross = mining_exports / total_exports;
eta_xm = mining_exports / mining_va_direct;

% ---- per-FD component decomposition ----
imp_row = find_label_row(t2, ROW_IMPORTS_LABEL);
imports_total = numcell(t2{imp_row, COL_TOTUSE});

% component spends we need -- TOTAL (domestic + directly imported), which is the basis every
% content coefficient below is divided by
C_tot = sum(D_C) + sum(M_C);
G_tot = sum(D_G) + sum(M_G);
I_tot = sum(D_I) + sum(M_I);
INV_tot = sum(D_INV) + sum(M_INV);
X_tot = sum(D_X) + sum(M_X);

% leak share for consumption (w_nm_m)
va_share_C = sum(B * D_C) / C_tot;
leak_C = 1.0 - va_share_C;

% mining within-VA share of exports (for closure csv)
induced_X = B * D_X;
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
% con(D, M, grp) = domestic VA accruing to sector `grp` per dollar of TOTAL spend, where D is
% the domestically-sourced slice (Table 5, industry axis, enters the multiplier) and M is the
% directly-imported slice (Table 3, product axis, denominator only).
% B(grp+1,:)*D is the induced-VA vector restricted to the group's rows.
con = @(D, M, grp) sum(B(grp+1,:) * D) / (sum(D) + sum(M));
% carve helper: zero every row outside `keep`
cv  = @(f, keep) f .* accumarray(keep(:)+1, 1, [115 1]);

w_nm_c  = con(D_C, M_C, non_mining_pos);
w_nm_ib = con(D_I, M_I, non_mining_pos);
w_nm_ih = w_nm_ib;
w_nm_g  = con(D_G, M_G, pubserv_pos);
% non-resource export
D_Xnr = cv(D_X, non_mining_pos);   M_Xnr = cv(M_X, non_mining_pos);
w_nm_xnr = con(D_Xnr, M_Xnr, non_mining_pos);
w_nm_m = leak_C;

% F2 market-ex-ag
market_pos = setdiff(non_mining_pos, [nonmarket_pos, agri_pos], 'stable');
m_c  = con(D_C, M_C, market_pos);
m_ib = con(D_I, M_I, market_pos);   % ALL GFCF -- see m_ibx below for the partition leg
m_ih = m_ib;
m_g  = con(D_G, M_G, market_pos);
m_xnr = con(D_Xnr, M_Xnr, market_pos);
m_x = con(D_X, M_X, market_pos);

% NMK pubserv content
n_c  = con(D_C, M_C, pubserv_pos);
n_ib = con(D_I, M_I, pubserv_pos);
n_ih = n_ib;
n_g  = w_nm_g;
n_x  = con(D_X, M_X, pubserv_pos);
n_xnr = con(D_Xnr, M_Xnr, pubserv_pos);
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
fd_D        = {D_C, D_I, D_G, D_X};
fd_M        = {M_C, M_I, M_G, M_X};
content = struct();
for ci = 1:numel(fd_cols)
    tot = 0.0;
    for si = 1:numel(sector_pos)
        r = con(fd_D{ci}, fd_M{ci}, sector_pos{si});
        content.(sprintf('%s_%s', sector_name{si}, fd_name{ci})) = r;
        tot = tot + r;
    end
    content.(sprintf('leak_%s', fd_name{ci})) = 1.0 - tot;   % imports + net product taxes
end

% ---- SPLITTING THE LEAK: IMPORTS vs NET PRODUCT TAXES (2026-08-06) -------------------------
% Every leak_k above is "imports + net product taxes" bundled, and the emitter says of each one
% that "the import part is what the iad block must reproduce". Nothing separated the two, so
% the iad contents have never been comparable with the I-O on a like-for-like basis: the model's
% mu_iad_* are IMPORT contents, while leak_k is imports PLUS a tax wedge. Any statement of the
% form "the implied rate is 0.412 against the I-O's 0.164" was comparing an import content with
% an import-plus-tax residual. This block separates them, which is the register's owed s_c
% decomposition (1.-6) discharged for every final-demand column at once, not just consumption.
%
% Imports embodied per dollar of TOTAL spend on column k have two parts:
%   DIRECT   -- imported final demand, Table 3's own column:      sum(M_k)
%   INDIRECT -- imported intermediates pulled in by the domestic production chain that the
%               domestically-sourced part of the column sets in motion:  1' * A_m * L * D_k,
%               with A_m = Z3 * diag(1/x5) the imported-intermediate requirement per unit of
%               domestic gross output. A_m is Table 3's intermediate block on exactly the same
%               industry axis and the same gross-output denominator as Z5, which is what makes
%               the two tables add to Table 2 column by column (asserted at load).
% Net product taxes are then the residual of the residual, and the three-way split is asserted
% to reproduce total spend EXACTLY rather than being trusted.
Z3 = zeros(115,115);
for r = 1:115
    for c = 1:115
        Z3(r,c) = numcell(t3{r+1, c+1});
    end
end
A_m = Z3 * diag(1./x5);
imp = @(D, M) (sum(M) + sum(A_m * (L * D))) / (sum(D) + sum(M));

for ci = 1:numel(fd_cols)
    kk  = fd_name{ci};
    imk = imp(fd_D{ci}, fd_M{ci});
    content.(sprintf('imp_%s', kk)) = imk;
    content.(sprintf('tax_%s', kk)) = content.(sprintf('leak_%s', kk)) - imk;
    % FALSIFIER, not a print: five sector contents + imports + net taxes must be exactly one.
    % If A_m were on the wrong axis or the wrong denominator this would not close, and the
    % import share -- the number the iad ruling turns on -- would be silently wrong.
    chk = content.(sprintf('leak_%s', kk)) - imk - content.(sprintf('tax_%s', kk));
    assert(abs(chk) < 1e-12, sprintf(['build_io_bridge: the import/tax split of leak_%s does ' ...
        'not close (residual %.3e)'], kk, chk));
    % A negative tax residual would mean the import measure exceeds the whole leak, i.e. the
    % indirect term is double-counting something the domestic multiplier already removed.
    assert(content.(sprintf('tax_%s', kk)) > -1e-9, sprintf(['build_io_bridge: net product ' ...
        'taxes came out NEGATIVE for %s (%.6f) -- A_m is on the wrong basis'], kk, content.(sprintf('tax_%s', kk))));
end

% The carved legs get the same split, but only after their vectors exist -- see the
% CARVED-LEG IMPORT SPLIT block below the carves.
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
    content.(sprintf('%s_xnr', sector_name{si})) = con(D_Xnr, M_Xnr, sector_pos{si});
end
content.leak_xnr = 1.0 - sum(cellfun(@(s) content.(sprintf('%s_xnr', s)), sector_name));

% NON-RENT CONSUMPTION rows (2026-08-04, principal's point on the dwellings content of C).
% dw_c = 0.1766 of every consumption dollar is DWELLINGS VA, i.e. actual + imputed RENT. Rent is
% proportional to the dwelling capital STOCK, which is predetermined and moves only through housing
% investment -- so under a cyclical shock rent consumption is ~flat and the MARGINAL dwellings
% content of a consumption CHANGE is ~0, even though the AVERAGE content is 17.7%. Non-rent
% consumption must therefore fall roughly in line with total consumption, and the content of that
% change is the non-rent vector below (dwellings row zeroed out of the consumption column, exactly
% the non-resource-export construction used above).
% NB this does NOT contradict register §5.44 leg (1): that leg established dwellings IS demand-fed
% in the LONG run (beta_dw_c/rho_dw, LR 0.9636). That long-run channel IS the stock channel; the
% claim here is only about the impact/short-run split, and the two are consistent.
nonrent_pos = setdiff(0:114, dwell_pos, 'stable');
D_Cnr = cv(D_C, nonrent_pos);   M_Cnr = cv(M_C, nonrent_pos);
spendCnr = sum(D_Cnr) + sum(M_Cnr);
for si = 1:numel(sector_pos)
    content.(sprintf('%s_cnr', sector_name{si})) = con(D_Cnr, M_Cnr, sector_pos{si});
end
content.leak_cnr = 1.0 - sum(cellfun(@(s) content.(sprintf('%s_cnr', s)), sector_name));
% GROSS-VALUE share of rent in household consumption -- the weight the split identity uses
% (m_c == s*m_crent + (1-s)*m_cnr). NOT the same object as dw_c, which is the dwellings VA
% CONTENT per dollar of consumption; this is the rent line's share of the consumption column.
s_crent_val = 1.0 - spendCnr / C_tot;
assert(abs(spendCnr + (sum(cv(D_C,dwell_pos)) + sum(cv(M_C,dwell_pos))) - C_tot) < 1e-6, ...
    'build_io_bridge: consumption rent/non-rent split does not sum to total consumption');

% RESOURCE export rows: everything EXCEPT the mining rows zeroed, so res + non-res == total
% exactly and the value-weighted split below is an identity.
D_Xres = cv(D_X, mining_pos);   M_Xres = cv(M_X, mining_pos);
spendXres = sum(D_Xres) + sum(M_Xres);
spendXnr  = sum(D_Xnr)  + sum(M_Xnr);
spendX    = X_tot;
for si = 1:numel(sector_pos)
    content.(sprintf('%s_xres', sector_name{si})) = con(D_Xres, M_Xres, sector_pos{si});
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
% research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/SPEC.md §4n was "a three-way export content partition
% out of build_io_bridge.m", and it needs no new data at all -- agri_pos is already computed above
% and the carve is the identical zero-the-other-rows construction fX_res uses.
D_Xag = cv(D_X, agri_pos);   M_Xag = cv(M_X, agri_pos);
spendXag = sum(D_Xag) + sum(M_Xag);
for si = 1:numel(sector_pos)
    content.(sprintf('%s_xag', sector_name{si})) = con(D_Xag, M_Xag, sector_pos{si});
end
content.leak_xag = 1.0 - sum(cellfun(@(s) content.(sprintf('%s_xag', s)), sector_name));
s_xag_val = spendXag / spendX;

% OTHER = everything that is neither mining nor agriculture.
oth_pos = setdiff(0:114, [mining_pos, agri_pos], 'stable');
D_Xoth = cv(D_X, oth_pos);   M_Xoth = cv(M_X, oth_pos);
spendXoth = sum(D_Xoth) + sum(M_Xoth);
for si = 1:numel(sector_pos)
    content.(sprintf('%s_xoth', sector_name{si})) = con(D_Xoth, M_Xoth, sector_pos{si});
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
D_Iih = cv(D_I, resid_pos);   M_Iih = cv(M_I, resid_pos);
spendIih = sum(D_Iih) + sum(M_Iih);
assert(spendIih > 0, 'build_io_bridge: residential building GFCF is zero -- wrong column or code');
for si = 1:numel(sector_pos)
    content.(sprintf('%s_ih', sector_name{si})) = con(D_Iih, M_Iih, sector_pos{si});
end
content.leak_ih = 1.0 - sum(cellfun(@(s) content.(sprintf('%s_ih', s)), sector_name));
s_ih_val = spendIih / I_tot;   % residential building's gross share of total GFCF

% ===== GENERAL-GOVERNMENT GFCF CARVE (2026-08-04, identity closure Task 2) =====
% The model routes general-government GFCF (w_gi = 0.04 of GDP) at the BUSINESS-investment content
% m_ib/n_ib, and phi_iad_ig gives it the business-investment IMPORT content mu_iad_ib, both on the
% stated ground that "government GFCF is ordinary non-mining capital formation" (au_pac.mod, the
% phi_iad_ig note). That stand-in is not necessary: the INSTITUTIONAL axis that makes the dwelling
% split impossible is exactly the axis that makes this one trivial -- COL_I(3) IS the
% general-government GFCF column (measured total 108041.9 AUD m, vs 457042.0 private and 41224.2
% public corporations). So gi gets its own five-sector partition from the same machinery.
spendIgi = sum(D_GI) + sum(M_GI);
assert(spendIgi > 0, 'build_io_bridge: general-government GFCF column is empty');
for si = 1:numel(sector_pos)
    content.(sprintf('%s_gi', sector_name{si})) = con(D_GI, M_GI, sector_pos{si});
end
content.leak_gi = 1.0 - sum(cellfun(@(s) content.(sprintf('%s_gi', s)), sector_name));
s_gi_val = spendIgi / I_tot;   % general government's gross share of total GFCF

% ===== BUSINESS-GFCF CARVE (2026-08-04, Phase 1: the LEG-CARVE defect) =====
% ⚠ m_ib / n_ib above are the content of ALL GFCF. au_pac.mod applies them to w_ib AND to w_gi
% (derive_stage_jk_pins.m: `w_gi*RAW.m_ib`) while separately routing w_ih at m_ih_io -- so the
% residential-building and general-government dollars are valued TWICE, once inside m_ib's
% average and once at their own content. That is not a small effect: it is the LARGER half of the
% closure gap that s_m = 0.9715 was absorbing (the Leontief basis error was only ~0.55pp of ~10pp;
% see SPEC.md sec 4x).
%
% ibx = total GFCF MINUS residential building (IOIG 3001) MINUS the general-government column.
% {ibx, ih, gi} then PARTITION gross fixed capital formation exactly, which is what turns the
% closure from a target into an identity. Asserted immediately below.
D_Ibx = D_I - D_Iih - D_GI;   M_Ibx = M_I - M_Iih - M_GI;
% the general-government column has its own residential-building row; it belongs to gi, not to
% ih, and must not be subtracted twice
D_Ibx(resid_pos+1) = D_Ibx(resid_pos+1) + D_GI(resid_pos+1);
M_Ibx(resid_pos+1) = M_Ibx(resid_pos+1) + M_GI(resid_pos+1);
D_Iih_only = D_Iih; D_Iih_only(resid_pos+1) = D_Iih(resid_pos+1) - D_GI(resid_pos+1);
M_Iih_only = M_Iih; M_Iih_only(resid_pos+1) = M_Iih(resid_pos+1) - M_GI(resid_pos+1);
spendIbx = sum(D_Ibx) + sum(M_Ibx);
assert(abs(spendIbx + (sum(D_Iih_only)+sum(M_Iih_only)) + spendIgi - I_tot) < 1e-6, ...
    'build_io_bridge: {ibx, ih, gi} do not partition total GFCF');
% A negative row is not automatically a bug: GFCF is acquisitions LESS DISPOSALS, and IOIG 2301
% (motor vehicles and other transport equipment) is genuinely negative in the domestic column
% (-2122.3 AUD m in 2021-22 -- business disposals exceed acquisitions of domestically-produced
% vehicles, most of the fleet being imported). m_ib already carried that row. So the test is that
% the carve does not CREATE a negative, not that none exists.
assert(all(D_Ibx >= -1e-9 | D_I < 0) && all(M_Ibx >= -1e-9 | M_I < 0), ...
    'build_io_bridge: the business-GFCF carve created a negative row that total GFCF does not have');
for si = 1:numel(sector_pos)
    content.(sprintf('%s_ibx', sector_name{si})) = con(D_Ibx, M_Ibx, sector_pos{si});
end
content.leak_ibx = 1.0 - sum(cellfun(@(s) content.(sprintf('%s_ibx', s)), sector_name));

% ---- CARVED-LEG IMPORT SPLIT (2026-08-06) ---------------------------------------------------
% The leak of each CARVED leg, separated into imports and net product taxes by the same imp()
% built above. These are the legs the iad block actually calibrates against, so these are the
% numbers a q_iad_* constant would have to reproduce -- and they are IMPORT contents, which
% leak_* was not. leak_xag in particular has been quoted as "the I-O's 0.164" against the
% model's implied ~0.412; imp_xag is the like-for-like object for that comparison.
carve_name = {'xnr','cnr','xres','xag','xoth','ih','gi','ibx'};
carve_D    = {D_Xnr, D_Cnr, D_Xres, D_Xag, D_Xoth, D_Iih, D_GI, D_Ibx};
carve_M    = {M_Xnr, M_Cnr, M_Xres, M_Xag, M_Xoth, M_Iih, M_GI, M_Ibx};
for ci = 1:numel(carve_name)
    kk  = carve_name{ci};
    imk = imp(carve_D{ci}, carve_M{ci});
    content.(sprintf('imp_%s', kk)) = imk;
    content.(sprintf('tax_%s', kk)) = content.(sprintf('leak_%s', kk)) - imk;
    assert(content.(sprintf('tax_%s', kk)) > -1e-6, sprintf(['build_io_bridge: net product ' ...
        'taxes came out NEGATIVE for carved leg %s (%.6f) -- the import measure exceeds the ' ...
        'whole leak, so A_m is on the wrong basis'], kk, content.(sprintf('tax_%s', kk))));
end

% ---- PURCHASERS'-PRICE NET PRODUCT TAXES per final-demand leg (ROW IG0, register 1.-529) -----------
% ⚠ WHY: every tax_* row above is a BASIC-PRICE object -- the net product taxes on INTERMEDIATE inputs that the
% domestic chain behind $1 of basic-price final demand pays (their sum is Table 5's intermediate P3, 34128 AUD m
% in 2021-22). It EXCLUDES the net taxes levied on the final product itself (GST on household consumption, excise,
% stamp duty on new dwellings: Table 5's final-use P3, 134545 AUD m). The national-accounts GDP(E) AUSPAC carries
% is at PURCHASERS' prices, where GDP - GVA = ALL net product taxes (168673 = 6.29 % of GDP). The principal's
% invariant (register 1.-527: GDP(E) - sum GVA - TLS = 0, TLS IO-weighted on final demand) is therefore only
% satisfiable with tlsp_*: (direct final-use taxes on the leg + chain taxes) / the leg's purchasers'-price spend.
% DIRECT taxes by leg are Table 4's product x use 'Net Taxes on Products' columns, carved by the SAME product and
% institutional axes as the imp_/tax_ legs above (ih = IOIG 3001 bought by private + public corporations; gi = the
% general-government column; ibx = the rest of GFCF). CHAIN taxes are computed here in AUD m, not from the rounded
% csv rows: chain(D) = sum(D) - sum(B*D) - sum(A_m*L*D), the basic-price leak net of imports, domestic slice only.
t4 = readcell(XLSX, 'Sheet', 'Table 4');
T4C = struct('c', 7, 'g', 11, 'priv', 15, 'pubc', 19, 'ggov', 23, 'inv', 27, 'x', 31, 'fd', 35);
for f4 = fieldnames(T4C)'
    h4 = cell2str(t4{1, T4C.(f4{1})});
    assert(contains(lower(h4), 'net tax'), 'build_io_bridge IG0: Table 4 column %d is "%s", not a net-taxes column -- the sheet moved', T4C.(f4{1}), h4);
end
for r = 1:115
    assert(round(numcell(t4{r+1, 1})) == codes(r), 'build_io_bridge IG0: Table 4 row %d is product %g, not %d', r+1, numcell(t4{r+1, 1}), codes(r));
end
t4col = @(c) cellfun(@numcell, t4(2:116, c));
dir4 = struct('c', sum(t4col(T4C.c)), 'g', sum(t4col(T4C.g)), 'ggov', sum(t4col(T4C.ggov)), 'inv', sum(t4col(T4C.inv)), 'x', sum(t4col(T4C.x)));
pp4 = t4col(T4C.priv); pc4 = t4col(T4C.pubc);
dir4.ih  = pp4(resid_pos+1) + pc4(resid_pos+1);
dir4.ibx = sum(pp4) + sum(pc4) - dir4.ih;
dir4.gi  = dir4.ggov;
assert(abs(sum(t4col(T4C.fd)) - (dir4.c + dir4.g + dir4.ibx + dir4.ih + dir4.gi + dir4.inv + dir4.x)) < 1e-6*sum(abs(t4col(T4C.fd))), ...
    'build_io_bridge IG0: Table 4''s final-use net-tax column is not the sum of its seven legs');
chainamt = @(D) sum(D) - sum(B * D) - sum(A_m * (L * D));
tlsp_leg = {'c', D_C, M_C; 'g', D_G, M_G; 'ibx', D_Ibx, M_Ibx; 'ih', D_Iih_only, M_Iih_only; 'gi', D_GI, M_GI; 'inv', D_INV, M_INV; 'x', D_X, M_X};
tlsp = struct(); tl_dir = 0; tl_chain = 0;
for li = 1:size(tlsp_leg, 1)
    kk = tlsp_leg{li, 1}; Dk = tlsp_leg{li, 2}; Mk = tlsp_leg{li, 3};
    ch = chainamt(Dk); dr = dir4.(kk); basic = sum(Dk) + sum(Mk);
    tlsp.(kk) = (dr + ch) / (basic + dr);           % per $ of PURCHASERS'-price spend on the leg
    tlsp.(['spend_' kk]) = basic + dr;
    tl_dir = tl_dir + dr; tl_chain = tl_chain + ch;
end
% ROW IS7 (programme IS batch C, ruling R416, register §1.-1142; review M4): the consumption leg split at the rent line, the SAME carve as the
% cnr content rows above (nonrent_pos / dwell_pos): direct taxes are Table 4's household column over each product set, chain taxes the
% chainamt of each slice. NOT in the seven-leg closure sums (they partition tlsp_c), so they are asserted to rebuild it instead.
c4 = t4col(T4C.c); D_Crent = cv(D_C, dwell_pos); M_Crent = cv(M_C, dwell_pos);
tlsp_sub = {'cnr', D_Cnr, M_Cnr, sum(c4(nonrent_pos + 1)); 'crent', D_Crent, M_Crent, sum(c4(dwell_pos + 1))};
for li = 1:size(tlsp_sub, 1)
    kk = tlsp_sub{li, 1}; Dk = tlsp_sub{li, 2}; Mk = tlsp_sub{li, 3}; dr = tlsp_sub{li, 4};
    tlsp.(kk) = (dr + chainamt(Dk)) / (sum(Dk) + sum(Mk) + dr); tlsp.(['spend_' kk]) = sum(Dk) + sum(Mk) + dr;
end
assert(abs(tlsp.spend_cnr + tlsp.spend_crent - tlsp.spend_c) < 1e-9*tlsp.spend_c && ...
       abs(tlsp.cnr*tlsp.spend_cnr + tlsp.crent*tlsp.spend_crent - tlsp.c*tlsp.spend_c) < 1e-9*tlsp.spend_c, ...
       'build_io_bridge IS7: tlsp_cnr / tlsp_crent do not rebuild tlsp_c spend-weighted');
fprintf('build_io_bridge IS7: consumption net product-tax content non-rent %.6f rent %.6f (blend %.6f; rent purchasers'' share %.6f)\n', ...
        tlsp.cnr, tlsp.crent, tlsp.c, tlsp.spend_crent/tlsp.spend_c);
p3row = find_label_row(t5, 'P3');
p3_int = numcell(t5{p3row, COL_INTERMED}); p3_fd = numcell(t5{p3row, COL_TFD}); p3_tot = numcell(t5{p3row, COL_TOTUSE});
gdp_pub = numcell(t5{find_label_row(t5, 'GDP'), COL_TOTUSE});   % Table 5's own published GDP (purchasers' prices)
assert(abs(p3_int + p3_fd - p3_tot) < 1e-6*p3_tot, 'build_io_bridge IG0: Table 5''s P3 row does not add (intermediate + final ~= total)');
% FALSIFIERS, not prints: the chain taxes of the seven legs must add to Table 5's INTERMEDIATE P3, their direct taxes
% to its FINAL-USE P3, and the whole to GDP - GVA. A partition that double-counts or drops a leg cannot pass all three.
assert(abs(tl_chain - p3_int) < 1e-6*p3_tot, 'build_io_bridge IG0: chain taxes %.3f ~= Table 5 intermediate P3 %.3f', tl_chain, p3_int);
assert(abs(tl_dir - p3_fd) < 1e-6*p3_tot, 'build_io_bridge IG0: direct taxes %.3f ~= Table 5 final-use P3 %.3f', tl_dir, p3_fd);
% ⚠ gdp_e above is the BASIC-price closure (final demand at basic prices - imports), so gdp_e - GVA is the chain slice only (the
% 'tax_wedge ~0.8 %' row). MEASURED on the first run of this block: gdp_e + direct taxes = 2666175.0 against Table 5's GDP 2680025.0, a gap of
% EXACTLY 13850.0 = Table 2's P6 (imports) entry in the inventories/exports final-use columns, which imports_total counts and the final-use
% columns do not. That is a property of the pre-existing gdp_e/tax_wedge rows, not of tlsp_*; it is PRINTED, not asserted away, and the
% closure the tlsp_* rows need is asserted against Table 5's OWN GDP and GVA instead:
assert(abs(gdp_pub - total_va - p3_tot) < 1e-6*gdp_pub, 'build_io_bridge IG0: Table 5''s GDP - GVA %.1f ~= its own P3 total %.1f', gdp_pub - total_va, p3_tot);
fprintf('build_io_bridge IG0: DISCLOSED basis gap of the pre-existing gdp_e row: gdp_e + direct taxes - Table 5 GDP = %.1f AUD m\n', gdp_e + tl_dir - gdp_pub);
assert(abs(tl_dir + tl_chain - (gdp_pub - total_va)) < 1e-6*p3_tot, 'build_io_bridge IG0: total net product taxes %.3f ~= GDP - GVA %.3f', tl_dir + tl_chain, gdp_pub - total_va);
fprintf('build_io_bridge IG0: purchasers''-price net product taxes: direct %.1f + chain %.1f = %.1f AUD m = GDP - GVA (%.4f %% of GDP)\n', ...
        tl_dir, tl_chain, tl_dir + tl_chain, 100*(tl_dir + tl_chain)/gdp_pub);

% ---- THE THREE-FRAME RECONCILIATION for consumption (register 1.-6's owed s_c item) ---------
% The register asks for omega_pc (price frame) to be reconciled against 1-m_c-n_c (quantity
% frame) and w_nm_m (raw basis). All three are now computable side by side, and the point of
% putting them together is that they are THREE DIFFERENT OBJECTS that have been read as one:
%   omega_pc     0.2162   model parameter: IMPORT content of HFCE, direct+indirect (ABS 5209)
%   imp_c                 this file, same object, rebuilt on the Table 5 / Table 3 basis
%   leak_c = w_nm_m       imports PLUS net product taxes -- NOT an import content
%   1 - m_c - n_c         imports + taxes + the mining/agriculture/dwellings VA the model
%                         routes nowhere; larger again
% Any of these can be defended; substituting one for another cannot.
frame_omega_pc = 0.2162;          % au_pac.mod:1315, quoted for comparison only, never read back
frame_imp_c    = content.imp_c;
frame_leak_c   = content.leak_c;
frame_unrouted = 1.0 - m_c - n_c;
assert(abs(frame_leak_c - w_nm_m) < 1e-9, ...
    'build_io_bridge: leak_c and w_nm_m are meant to be the same object and are not');
assert(frame_imp_c <= frame_leak_c + 1e-9 && frame_leak_c <= frame_unrouted + 1e-9, ...
    ['build_io_bridge: the three consumption frames are not nested (imports <= imports+taxes ' ...
     '<= imports+taxes+unrouted VA). One of them is not the object this block thinks it is.']);
s_ibx_val = spendIbx / I_tot;
s_ihp_val = (sum(D_Iih_only) + sum(M_Iih_only)) / I_tot;   % the PARTITION leg's share
assert(abs(s_ibx_val + s_ihp_val + s_gi_val - 1) < 1e-9, ...
    'build_io_bridge: the three GFCF partition shares do not sum to 1');

% ===== CLOSURE ASSERTS (2026-08-04 Phase 1) -- these used to be a PRINT of a FAILING check. ====
% Every coefficient this file emits is B*f_dom / total_spend for some final-demand slice. That is
% only meaningful if the bridge CLOSES: applied to total final demand it must return total GVA,
% and L*f must return the gross-output vector -- PRODUCT BY PRODUCT, not just in aggregate.
%
% On the pre-2026-08-04 basis all three failed (1.020185 / 0.988662 / 0.0929, the last being a
% 9.29% product-level miss) and were deliberately left as a non-fatal print, because the
% coefficients were still the best available and an assert would have stopped the builder.
% The basis is now correct, so they are ASSERTS. The doctrine this follows is the project's own:
% a superseded construction is either deleted or made self-checking.
fFD_dom = D_C + D_I + D_G + D_INV + D_X;
iv_all  = B * fFD_dom;
x_hat   = L * fFD_dom;
leontief_va_ratio    = sum(iv_all) / total_va;
leontief_x_ratio     = sum(x_hat)  / sum(x);
leontief_resid_share = sum(abs(x_hat(:) - x(:))) / sum(x);
assert(abs(leontief_va_ratio - 1) < 1e-6, sprintf( ...
    'build_io_bridge: sum(B*f)/GVA = %.9f, must be 1 -- the bridge over/under-attributes VA', leontief_va_ratio));
assert(abs(leontief_x_ratio - 1) < 1e-6, sprintf( ...
    'build_io_bridge: sum(L*f)/sum(x) = %.9f, must be 1', leontief_x_ratio));
assert(leontief_resid_share < 1e-6, sprintf( ...
    'build_io_bridge: PRODUCT-LEVEL residual sum|L*f-x|/sum(x) = %.9f, must be 0', leontief_resid_share));

% ===== THE PARTITION ASSERT -- the one that would have caught the ib double-count =====
% With a closing bridge and legs that PARTITION final demand, the spend-share-weighted sum of
% the sector contents equals that sector's share of GVA EXACTLY. This is an identity, not a
% calibration: it fails if and only if the legs double-count or miss final demand. The old
% all-GFCF m_ib applied to both w_ib and w_gi fails it by construction, which is exactly the
% defect it exists to catch.
part_D = {D_C, D_Ibx, D_Iih_only, D_G, D_GI, D_X, D_INV};
part_M = {M_C, M_Ibx, M_Iih_only, M_G, M_GI, M_X, M_INV};
part_nm = {'c','ibx','ih','gc','gi','x','inv'};
sum_part_spend = 0;
for k = 1:numel(part_D), sum_part_spend = sum_part_spend + sum(part_D{k}) + sum(part_M{k}); end
total_fd_chk = C_tot + G_tot + I_tot + INV_tot + X_tot;
assert(abs(sum_part_spend - total_fd_chk) < 1e-5*total_fd_chk, ...
    'build_io_bridge: the seven partition legs do not sum to total final demand');
for si = 1:numel(sector_pos)
    acc = 0;
    for k = 1:numel(part_D)
        sk = sum(part_D{k}) + sum(part_M{k});
        acc = acc + (sk/total_fd_chk) * con(part_D{k}, part_M{k}, sector_pos{si});
    end
    tgt = sum(v(sector_pos{si}+1)) / total_fd_chk;
    % 1e-8, not 1e-9: the identity is exact in exact arithmetic, but L is formed by explicit
    % matrix inversion and the residual lands at ~1e-9. That is still ~400x tighter than Table
    % 5's own internal row-balance consistency (3.9e-6), so it bites on any real carve error --
    % the all-GFCF m_ib applied to both w_ib and w_gi misses by ~4e-3, six orders of magnitude up.
    assert(abs(acc - tgt) < 1e-8, sprintf(['build_io_bridge: the partition identity fails for ' ...
        'sector %s -- Sum_k share_k*content_k = %.12f but VA/totalFD = %.12f. The demand legs ' ...
        'double-count or miss final demand.'], sector_name{si}, acc, tgt));
end
fprintf(['\n*** LEONTIEF CLOSURE -- ALL ASSERTS PASSED ***\n' ...
         '    sum(B*f_totalFD)/GVA   = %.9f   [1.000000000 required]\n' ...
         '    sum(L*f_totalFD)/sum(x)= %.9f   [1.000000000 required]\n' ...
         '    sum|L*f - x|/sum(x)    = %.9f   [0 required, PRODUCT BY PRODUCT]\n' ...
         '    max|L_own - Table7/100| = %.3e   [published inverse, independent falsifier]\n' ...
         '    partition identity Sum_k share_k*content_k == VA share: PASS for all 5 sectors\n\n'], ...
        leontief_va_ratio, leontief_x_ratio, leontief_resid_share, L7_MAXDEV);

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
% BUSINESS-GFCF rows (2026-08-04 Phase 1): total GFCF MINUS residential building MINUS the
% general-government column. {ibx, ih, gi} partition GFCF exactly -- these are the legs the
% closure identity needs, and m_ib/n_ib above (ALL GFCF) are NOT, because au_pac.mod applies
% them to w_ib AND w_gi while routing w_ih separately. See the carve block.
w(sprintf('m_ibx,%.6f,nominal_basic_price,MARKET-ex-ag VA content per $ of BUSINESS GFCF (total GFCF ex-residential-building ex-general-government; THE PARTITION LEG for w_ib -- m_ib above is the all-GFCF average and double-counts the ih and gi dollars)', content.m_ibx));
w(sprintf('n_ibx,%.6f,nominal_basic_price,NMK public-services VA content per $ of BUSINESS GFCF (partition leg for w_ib)', content.n_ibx));
w(sprintf('mn_ibx,%.6f,nominal_basic_price,MINING VA content per $ of BUSINESS GFCF (currently UNROUTED)', content.mn_ibx));
w(sprintf('dw_ibx,%.6f,nominal_basic_price,DWELLINGS VA content per $ of BUSINESS GFCF (currently UNROUTED)', content.dw_ibx));
w(sprintf('ag_ibx,%.6f,nominal_basic_price,AGRICULTURE VA content per $ of BUSINESS GFCF (currently UNROUTED)', content.ag_ibx));
w(sprintf('leak_ibx,%.6f,nominal_basic_price,IMPORT+NET-PRODUCT-TAX content per $ of BUSINESS GFCF (this is what mu_iad_ib must reproduce)', content.leak_ibx));
w(sprintf('s_ibx_val,%.6f,nominal_gross_share,GROSS-VALUE share of BUSINESS GFCF in TOTAL GFCF. ⚠ s_ibx_val + s_ih_val + s_gi_val = 1.005736 NOT 1: the general-government column has its OWN residential-building row (3478.1 AUD m) which s_ih_val counts and the partition assigns to gi. Use s_ihp_val for the partition leg', s_ibx_val));
w(sprintf('s_ihp_val,%.6f,nominal_gross_share,GROSS-VALUE share of the ih PARTITION LEG in total GFCF = residential building bought by private + public corporations only (general-government residential building sits in the gi leg). s_ibx_val + s_ihp_val + s_gi_val == 1 exactly. The CONTENT is unaffected -- both slices are multiples of the same single product row so m_ih_io is identical either way; only the weight differs', s_ihp_val));
% IMPORT / NET-PRODUCT-TAX SPLIT of every leak row above (2026-08-06). Every leak_* is
% "imports + net product taxes" bundled; the iad block's mu_iad_* are IMPORT contents. These
% rows make the comparison like-for-like for the first time -- imp_* is the object a
% mu_iad_*/q_iad_* constant must reproduce, and tax_* is the part it must NOT be charged.
for ci = 1:numel(fd_name)
    kk = fd_name{ci};
    w(sprintf('imp_%s,%.6f,nominal_basic_price,IMPORT content per $ of %s (direct imported final demand + imported intermediates pulled in by the domestic chain). THIS is what mu_iad_%s must reproduce, not leak_%s', kk, content.(sprintf('imp_%s',kk)), kk, kk, kk));
    w(sprintf('tax_%s,%.6f,nominal_basic_price,NET-PRODUCT-TAX content per $ of %s = leak_%s - imp_%s. Charging this to the import block overstates import content by exactly this much', kk, content.(sprintf('tax_%s',kk)), kk, kk, kk));
end
for ci = 1:numel(carve_name)
    kk = carve_name{ci};
    w(sprintf('imp_%s,%.6f,nominal_basic_price,IMPORT content per $ of the %s carved leg (direct + indirect); the like-for-like object for the iad calibration of that leg', kk, content.(sprintf('imp_%s',kk)), kk));
    w(sprintf('tax_%s,%.6f,nominal_basic_price,NET-PRODUCT-TAX content per $ of the %s carved leg = leak_%s - imp_%s', kk, content.(sprintf('tax_%s',kk)), kk, kk, kk));
end
% PURCHASERS'-PRICE NET PRODUCT TAXES (ROW IG0, register 1.-529): the tax content AUSPAC's AU_TLS reads. NOT tax_*.
for li = 1:size(tlsp_leg, 1)
    kk = tlsp_leg{li, 1};
    w(sprintf('tlsp_%s,%.6f,nominal_purchasers_price,NET-PRODUCT-TAX content per $ of PURCHASERS''-price %s: direct taxes on the final product (Table 4) + taxes on intermediates in its domestic chain; the seven legs add to GDP - GVA exactly (asserted). tax_%s is the chain part only, per $ of BASIC-price spend', kk, tlsp.(kk), kk, kk));
end
for kk = {'cnr', 'crent'}   % ROW IS7 (programme IS batch C, ruling R416, register §1.-1142; review M4)
    w(sprintf('tlsp_%s,%.6f,nominal_purchasers_price,NET-PRODUCT-TAX content per $ of PURCHASERS''-price %s (the consumption leg split at the rent line, ROW IS7): direct taxes on its products (Table 4) + chain taxes; spend-weighted the two rebuild tlsp_c (asserted)', kk{1}, tlsp.(kk{1}), kk{1}));
end
% THE THREE-FRAME RECONCILIATION for consumption -- register 1.-6's owed s_c item, discharged.
% Emitted together and in nesting order so that no reader can substitute one for another
% without seeing the other two.
w(sprintf('frame_imp_c,%.6f,nominal_basic_price,FRAME 1 of 3 -- IMPORT content of consumption (direct+indirect). The like-for-like comparator for the model parameter omega_pc = 0.2162 (au_pac.mod:1315 ABS 5209 basis)', frame_imp_c));
w(sprintf('frame_leak_c,%.6f,nominal_basic_price,FRAME 2 of 3 -- IMPORTS PLUS NET PRODUCT TAXES per $ of consumption. Identical to w_nm_m (asserted). NOT an import content and must never be read as one', frame_leak_c));
w(sprintf('frame_unrouted_c,%.6f,nominal_basic_price,FRAME 3 of 3 -- 1 - m_c - n_c: imports + net product taxes + the mining/agriculture/dwellings VA that au_pac.mod routes nowhere. The three frames are ASSERTED nested', frame_unrouted));
% LEONTIEF CLOSURE rows -- these are now ASSERTED in the builder (they used to be a non-fatal
% print of a FAILING check). Kept in the CSV so every reader of the coefficients can see that
% the bridge closes, and so a future basis regression is visible in the tracked file, not only
% in a build log.
w(sprintf('leontief_va_ratio,%.6f,diagnostic,sum(B*f_totalFD)/GVA -- ASSERTED == 1.000000 at 1e-6. Was 1.020185 on the pre-2026-08-04 basis (Table7 industry-axis inverse applied to Table2 product-axis imports-inclusive final demand). See the BASIS REWRITE note at the head of build_io_bridge.m', leontief_va_ratio));
w(sprintf('leontief_x_ratio,%.6f,diagnostic,sum(L*f_totalFD)/sum(x) -- ASSERTED == 1.000000 at 1e-6. Was 0.988662', leontief_x_ratio));
w(sprintf('leontief_resid_share,%.6f,diagnostic,sum|L*f-x|/sum(x) the PRODUCT-LEVEL miss -- ASSERTED == 0 at 1e-6. Was 0.092855 (9.29 per cent of gross output)', leontief_resid_share));
w(sprintf('leontief_table7_maxdev,%.3e,diagnostic,max|inv(I-A) rebuilt from Table 5 flows - the PUBLISHED Table 7/100| -- an INDEPENDENT falsifier on the reconstruction; asserted < 1e-4', L7_MAXDEV));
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

% final-demand column as a 115-vector. Works on any of Tables 2/3/5 -- they share the layout.
function f = fd_vector(t, col)
    f = zeros(115,1);
    for i = 0:114
        f(i+1) = numcell(t{i+2, col});
    end
end

function f = fd_vector_multi(t, cols)
    f = zeros(115,1);
    for k = 1:numel(cols)
        f = f + fd_vector(t, cols(k));
    end
end

% NOTE (2026-08-04): nonmin_va_per_dollar() and grp_va_per_dollar() were DELETED, not left
% unused. Both hard-coded the superseded basis -- a Table-2 (product-axis, imports-inclusive)
% final-demand vector divided by its own sum -- so any future call site would have silently
% reintroduced the defect the BASIS REWRITE note at the head of this file describes. The
% replacement is the `con(D, M, grp)` closure defined next to B, which cannot be called without
% supplying both the domestic and the imported slice.
