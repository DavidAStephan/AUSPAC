% build_io_division_rows.m -- I-O linkages scoping follow-up (research/blocks/industry/IO_LINKAGES_SCOPING_2026-07-23.md).
% ADDITIVE builder: does NOT touch io_bridge_coefficients.csv / closure_shares.csv (build_io_bridge.m owns those).
%
% Two jobs, one pass over ABS 5209 2021-22 (io_tables_australia.xlsx, same sheets as build_io_bridge.m):
%
%  (1) DIVISION ROWS for the Option 0a report-only satellite: partition the market-ex-ag industry set into
%        cst = construction (IOIG 3001, 3002, 3101, 3201)
%        gds = goods-producing ex construction (manufacturing 1101-2502 + utilities 2601-2901)
%        svc = market services (the remaining market-ex-ag industries, incl 6702 real-estate services)
%      and compute o_d_k = division VA content per $ of final-demand category k (B = V_hat(I-A)^{-1} rows,
%      same B as build_io_bridge.m), plus nominal within-market VA shares s_d.
%      ADDING-UP TRAP (asserted): sum_d o_d_k == m_k (the pinned au_pac.mod bridge scalars) for every k,
%      and sum_d s_d == 1, because {cst,gds,svc} partitions market_pos exactly.
%
%  (2) BETA-SHARES for the A1 intermediate-cost pass-through pre-test (decides whether A1 is built at all):
%      for the market-ex-ag sector as USER (columns of Table 2), intermediate-input cost as a share of the
%      sector's gross output and of its VA, split by source: imports (P6 row), mining products (601-1001),
%      energy utilities (2601, 2605, 2701), petroleum products (1701), water+waste (2801, 2901),
%      agriculture (101-501), own-market (nets out of a sector cost index), non-market products.
%
% Emits io_division_rows.csv (LF) and prints a materiality report. Provenance: ABS 5209.0.55.001 2021-22
% Table 2 (industry-by-industry flow table, basic prices, direct allocation of imports), Table 7 (Leontief
% inverse x100). See build_io_bridge.m for the layout conventions this file mirrors.

HERE = fileparts(mfilename('fullpath'));
if isempty(HERE); HERE = pwd; end
XLSX = fullfile(HERE, 'io_tables_australia.xlsx');
OUT = fullfile(HERE, 'io_division_rows.csv');

MINING_CODES = [601, 701, 801, 802, 901, 1001];
AGRICULTURE_CODES = [101, 102, 103, 201, 301, 401, 501];
NONMARKET_CODES = [7501, 7601, 7701, 8010, 8110, 8210, 8401, 8601];
DWELLINGS_CODES = [6700, 6701];
CST_CODES = [3001, 3002, 3101, 3201];
ELECGAS_CODES = [2601, 2605, 2701];
PETROL_CODES = 1701;
WATERWASTE_CODES = [2801, 2901];

COL_INTERMED = 117; COL_C = 118; COL_G = 119; COL_I = [120, 121, 122];
COL_INV = 123; COL_X = 124; COL_TOTUSE = 126;
ROW_IMPORTS_LABEL = 'P6'; ROW_GVA_LABEL = 'V1';

ws_code = readcell(XLSX, 'Sheet', 'code');
t2 = readcell(XLSX, 'Sheet', 'Table 2');
t7 = readcell(XLSX, 'Sheet', 'Table 7');

codes = [];
for i = 1:min(200, size(ws_code,1))
    val = ws_code{i,1};
    if ismissing_cell(val); continue; end
    s = strtrim(cell2str(val));
    if isempty(s); continue; end
    codes(end+1,1) = round(str2double_any(val)); %#ok<AGROW>
end
codes = codes(:).';
assert(numel(codes) == 115, 'expected 115 IOIG codes');

pos_of = @(cs) arrayfun(@(c) find(codes==c,1)-1, cs);   % 0-based positions, build_io_bridge convention
mining_pos = pos_of(MINING_CODES);
agri_pos = pos_of(AGRICULTURE_CODES);
nonmarket_pos = pos_of(NONMARKET_CODES);
dwellings_pos = pos_of(DWELLINGS_CODES);
non_mining_pos = setdiff(0:114, mining_pos, 'stable');
% market-ex-ag = build_io_bridge.m's market_pos EXACTLY (dwellings codes are inside NONMARKET there? no --
% build_io_bridge market_pos = non_mining minus [nonmarket(incl 6700/6701), agri]). Mirror it exactly:
NONMARKET_CODES_BRIDGE = [7501, 7601, 7701, 8010, 8110, 8210, 8401, 8601, 6700, 6701];
nonmarket_bridge_pos = pos_of(NONMARKET_CODES_BRIDGE);
market_pos = setdiff(non_mining_pos, [nonmarket_bridge_pos, agri_pos], 'stable');

cst_pos = pos_of(CST_CODES);
mfg_codes = codes(codes >= 1101 & codes <= 2502);
util_codes = codes(codes >= 2601 & codes <= 2901);
gds_pos = pos_of([mfg_codes, util_codes]);
svc_pos = setdiff(market_pos, [cst_pos, gds_pos], 'stable');
assert(isempty(setdiff([cst_pos, gds_pos, svc_pos], market_pos)) && ...
       isempty(setdiff(market_pos, [cst_pos, gds_pos, svc_pos])), 'divisions must partition market_pos');

% core matrices (identical construction to build_io_bridge.m)
x = zeros(1,115);
for i = 0:114; x(i+1) = numcell(t2{i+2, COL_TOTUSE}); end
va_row = find_label_row(t2, ROW_GVA_LABEL);
v = zeros(1,115);
for c = 1:115; v(c) = numcell(t2{va_row, c+1}); end
v_ratio = zeros(1,115);
for i = 1:115; if x(i) > 0; v_ratio(i) = v(i)/x(i); end; end
L100 = zeros(115,115);
for i = 0:114
    for c = 1:115; L100(i+1, c) = numcell(t7{i+2, c+1}); end
end
B = diag(v_ratio) * (L100/100.0);

% -------- (1) division rows o_d_k + shares --------
divnames = {'cst','gds','svc'};
divpos = {cst_pos, gds_pos, svc_pos};
catnames = {'c','ib','g','x','xnr'};
catcols = {COL_C, COL_I, COL_G, COL_X, COL_X};   % xnr handled via zeroed mining rows below

fX = fd_vector(t2, COL_X);
fX_nonres = fX; fX_nonres(mining_pos+1) = 0.0;

o = zeros(3,5); m_chk = zeros(1,5);
for d = 1:3
    for k = 1:5
        if strcmp(catnames{k},'xnr')
            f = fX_nonres;
        else
            f = fd_vector_multi(t2, catcols{k});
        end
        iv = B * f;
        o(d,k) = sum(iv(divpos{d}+1)) / sum(f);
    end
end
for k = 1:5
    if strcmp(catnames{k},'xnr'); f = fX_nonres; else; f = fd_vector_multi(t2, catcols{k}); end
    iv = B * f;
    m_chk(k) = sum(iv(market_pos+1)) / sum(f);
end

% adding-up trap 1: divisions sum to the market row to machine precision
assert(max(abs(sum(o,1) - m_chk)) < 1e-12, 'division rows must sum to market rows');
% adding-up trap 2: recomputed m_k match the au_pac.mod pinned bridge scalars (6dp pins)
PINNED = struct('c',0.535742,'ib',0.670678,'g',0.299821,'x',0.343808,'xnr',0.533312);
for k = 1:5
    pin = PINNED.(catnames{k});
    assert(abs(m_chk(k) - pin) < 5e-7, 'm_%s recomputed %.6f != pinned %.6f', catnames{k}, m_chk(k), pin);
end

% nominal division VA shares within market-ex-ag
market_va = sum(v(market_pos+1));
s_d = zeros(1,3);
for d = 1:3; s_d(d) = sum(v(divpos{d}+1)) / market_va; end
assert(abs(sum(s_d) - 1) < 1e-12, 's_d must sum to 1');

% -------- (2) A1 beta-shares: intermediate-input cost of the market-ex-ag sector as USER --------
imp_row = find_label_row(t2, ROW_IMPORTS_LABEL);
mcols = market_pos + 1;   % 1-based using-industry columns within cols 2..116
flow = zeros(115,115);
for i = 0:114
    for c = 1:115; flow(i+1, c) = numcell(t2{i+2, c+1}); end
end
imports_by_user = zeros(1,115);
for c = 1:115; imports_by_user(c) = numcell(t2{imp_row, c+1}); end

market_go = sum(x(mcols));          % gross output (IxI: row totals = industry output)
market_va_go = market_va / market_go;

src = struct();
src.imports     = sum(imports_by_user(mcols));
src.mining      = sum(sum(flow(pos_of(MINING_CODES)+1, mcols)));
src.elecgas     = sum(sum(flow(pos_of(ELECGAS_CODES)+1, mcols)));
src.petrol      = sum(sum(flow(pos_of(PETROL_CODES)+1, mcols)));
src.waterwaste  = sum(sum(flow(pos_of(WATERWASTE_CODES)+1, mcols)));
src.agriculture = sum(sum(flow(agri_pos+1, mcols)));
src.ownmarket   = sum(sum(flow(market_pos+1, mcols)));
src.nonmarket   = sum(sum(flow([nonmarket_bridge_pos]+1, mcols)));
src.dom_total   = sum(sum(flow(:, mcols)));

fn = fieldnames(src);
fprintf('\n=== A1 BETA-SHARE MATERIALITY (market-ex-ag as user; ABS 5209 2021-22 IxI) ===\n');
fprintf('market gross output %.0f $M, market VA %.0f $M (VA/GO = %.4f)\n', market_go, market_va, market_va_go);
for i = 1:numel(fn)
    val = src.(fn{i});
    fprintf('%-12s intermed input %10.0f $M  = %6.4f of GO  = %6.4f of VA\n', ...
        fn{i}, val, val/market_go, val/market_va);
end
ext = src.imports + src.mining + src.elecgas + src.petrol;   % the A1 candidate index sources (non-own, price-traced)
fprintf('%-12s (imports+mining+elecgas+petrol) = %6.4f of GO = %6.4f of VA  <-- A1 index weight base\n', 'A1_EXTERNAL', ext/market_go, ext/market_va);

fprintf('\n=== DIVISION ROWS (Option 0a satellite) ===\n');
fprintf('%-4s  s_d      o_c       o_ib      o_g       o_x       o_xnr\n', 'div');
for d = 1:3
    fprintf('%-4s  %.6f %.6f  %.6f  %.6f  %.6f  %.6f\n', divnames{d}, s_d(d), o(d,:));
end
fprintf('sum   %.6f %.6f  %.6f  %.6f  %.6f  %.6f  (= m_k pinned)\n', sum(s_d), sum(o,1));

% -------- (3) mining commodity-sales shares (programme CO row CO5, register 1.-1174; spec CO4_CO5_CO6_SPEC.md CO5.2) --------
% The mining value-added price moves with the A$ commodity price in proportion to the commodity-priced mining output sold OUTSIDE the mining division relative to the
% division's value added: S_X = exports / VA_B, S_IO = (exports + sales to industries outside division B + domestic final use) / VA_B. Commodity-priced industries are
% MINING_CODES(1:5) (601 701 801 802 901); 1001 (exploration and support) is a service. Table 5 (industry by industry, direct allocation), the layout of build_io_bridge.m:
% industry at 0-based position p sits at row p+2 and column p+2, exports in column 124, domestic final use in columns 118..123, gross value added in row 129.
% prices.m reads these two rows (it does not read the workbook).
t5 = readcell(XLSX, 'Sheet', 'Table 5');
assert(size(t5,1) >= 129 && size(t5,2) >= 126, 'Table 5 is %d x %d, expected at least 129 x 126 (layout moved)', size(t5,1), size(t5,2));
assert(strcmp(strtrim(cell2str(t5{125,1})), 'P6'), 'Table 5 row 125 is not P6 (layout moved)');
assert(isequal(MINING_CODES(1:5), [601 701 801 802 901]), 'MINING_CODES(1:5) are no longer the commodity-priced industries');
for p = mining_pos
    assert(round(numcell(t5{p+2,1})) == codes(p+1) && round(str2double_any(t5{1,p+2})) == codes(p+1), 'Table 5 row/column label of position %d is not IOIG %d', p, codes(p+1));
end
comm_pos = mining_pos(1:5);
other_pos = setdiff(0:114, mining_pos, 'stable');
X_c = 0; D_oth = 0; D_fu = 0;
for p = comm_pos
    X_c = X_c + numcell(t5{p+2, COL_X});
    for c = other_pos; D_oth = D_oth + numcell(t5{p+2, c+2}); end
    for c = COL_C:COL_INV; D_fu = D_fu + numcell(t5{p+2, c}); end
end
VA_B = 0; for p = mining_pos; VA_B = VA_B + numcell(t5{129, p+2}); end
GO_B = 0; for p = mining_pos; GO_B = GO_B + numcell(t5{127, p+2}); end
assert(VA_B > 0 && VA_B < GO_B, 'mining division VA %g is not below its gross output %g (layout moved)', VA_B, GO_B);
S_X_mining = X_c / VA_B; S_IO_mining = (X_c + D_oth + D_fu) / VA_B;
assert(S_IO_mining > S_X_mining && S_X_mining > 0, 'mining commodity-sales shares are not sensible (S_X %g, S_IO %g)', S_X_mining, S_IO_mining);
fprintf('\n=== MINING COMMODITY-SALES SHARES (programme CO row CO5) ===\nexports %.0f, other industries %.0f, domestic final use %.0f, division VA %.0f $M: S_X %.6f, S_IO %.6f\n', X_c, D_oth, D_fu, VA_B, S_X_mining, S_IO_mining);

% -------- write CSV --------
fid = fopen(OUT, 'w');
w = @(s) fprintf(fid, '%s\n', s);
w('coefficient,value,basis,description');
for d = 1:3
    w(sprintf('s_%s,%.6f,nominal_va_share_within_market,%s nominal VA share of market-ex-ag VA (ABS 5209 2021-22)', divnames{d}, s_d(d), divnames{d}));
    for k = 1:5
        w(sprintf('o_%s_%s,%.6f,nominal_basic_price,%s VA content per $ of %s (division row of m_%s; sum_d = m_%s)', ...
            divnames{d}, catnames{k}, o(d,k), divnames{d}, catnames{k}, catnames{k}, catnames{k}));
    end
end
for i = 1:numel(fn)
    val = src.(fn{i});
    w(sprintf('beta_go_%s,%.6f,share_of_gross_output,market-ex-ag intermediate input from %s / market gross output', fn{i}, val/market_go, fn{i}));
    w(sprintf('beta_va_%s,%.6f,share_of_va,market-ex-ag intermediate input from %s / market VA', fn{i}, val/market_va, fn{i}));
end
w(sprintf('beta_go_A1_external,%.6f,share_of_gross_output,imports+mining+elecgas+petrol intermediate cost share of market GO (A1 index base)', ext/market_go));
w(sprintf('beta_va_A1_external,%.6f,share_of_va,imports+mining+elecgas+petrol intermediate cost share of market VA (A1 index base)', ext/market_va));
w(sprintf('s_x_mining,%.10f,ratio_to_mining_division_va,commodity-priced mining exports (IOIG 601 701 801 802 901) / mining division VA incl 1001 (ABS 5209 2021-22 Table 5; programme CO row CO5)', S_X_mining));
w(sprintf('s_io_mining,%.10f,ratio_to_mining_division_va,commodity-priced mining output sold outside the mining division (exports + other industries + domestic final use) / mining division VA (ABS 5209 2021-22 Table 5; programme CO row CO5)', S_IO_mining));
fclose(fid);
fprintf('\nwrote %s\n', OUT);

% ============================ helpers (mirrors build_io_bridge.m) ============================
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
    if isnumeric(val); d = double(val); else; d = str2double(cell2str(val)); end
end
function y = numcell(val)
    if isnumeric(val) && isscalar(val) && ~ismissing(val); y = double(val);
    elseif islogical(val) && isscalar(val); y = double(val);
    else; y = 0.0; end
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
    for i = 0:114; f(i+1) = numcell(t2{i+2, col}); end
end
function f = fd_vector_multi(t2, cols)
    f = zeros(115,1);
    for k = 1:numel(cols); f = f + fd_vector(t2, cols(k)); end
end
