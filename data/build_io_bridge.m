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
w(sprintf('w_x_res,%.6f,gross_value,resource (mining) share of total exports - composite-export weight', w_x_res));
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
