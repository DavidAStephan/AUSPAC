function build_market_sector_capital()
%BUILD_MARKET_SECTOR_CAPITAL  MATLAB port of build_market_sector_capital.py.
%
% Constructs market-sector capital stock K_market from ABS 5204 Table 63
% by-industry net capital stock, matched to the market-sector GVA Q_market
% from ABS 5206 Table 6.  Also constructs mining vs non-mining splits.
%
% Byte-identical port: writes CRLF, floats as Python str(float) "NNNNNN.0",
% missing = "" in the capital CSV and literal "nan" in the GVA splits CSV.
%
% Definitions (matching prepare_supply_data.m's Q_market):
%   Q_market = Total GVA - Public admin - Education - Health - Ownership of dwellings
%   K_market = ALL INDUSTRIES total - Dwellings - Public admin - Education - Health
%   K_mining / Q_mining from Mining (B); *_nonmining_market = market - mining.

    ROOT    = fileparts(fileparts(mfilename('fullpath')));
    ABS_DIR = fullfile(ROOT, 'data', 'abs_rba');
    OUT_CSV = fullfile(ROOT, 'data', 'market_sector_capital.csv');
    OUT_GVA = fullfile(ROOT, 'data', 'market_sector_gva_splits.csv');

    % --- ABS 5204 Table 63: Net capital stock by industry (annual) -----------
    [~, ~, raw_k] = xlsread(fullfile(ABS_DIR, 'abs_5204_net_capital_stock.xlsx'), 'Data1');

    % Column indices (0-based, from the Python builder) -> +1 for MATLAB.
    COL_K_ALL    = 113;   % ALL INDUSTRIES total
    COL_K_DWELL  = 103;   % ALL INDUSTRIES ; Dwellings
    COL_K_PUBADM = 79;    % Public administration and safety
    COL_K_EDU    = 84;    % Education and training
    COL_K_HEALTH = 89;    % Health care and social assistance
    COL_K_MINING = 12;    % Mining (B)

    [years_k, k_all]  = read_annual_col(raw_k, COL_K_ALL);
    [~,       k_dwell] = read_annual_col(raw_k, COL_K_DWELL);
    [~,       k_pubadm]= read_annual_col(raw_k, COL_K_PUBADM);
    [~,       k_edu]   = read_annual_col(raw_k, COL_K_EDU);
    [~,       k_health]= read_annual_col(raw_k, COL_K_HEALTH);
    [~,       k_mining]= read_annual_col(raw_k, COL_K_MINING);

    k_market           = k_all - k_dwell - k_pubadm - k_edu - k_health;
    k_nonmining_market = k_market - k_mining;

    % --- ABS 5206 Table 6: GVA by industry (quarterly, SA $M levels) ---------
    [~, ~, raw_q] = xlsread(fullfile(ABS_DIR, 'abs_5206_industry_gva.xlsx'), 'Data1');

    SA_MINING = 119;   % 'Mining (B) ;'
    SA_PUBADM = 155;   % 'Public administration and safety (O) ;'
    SA_EDU    = 156;   % 'Education and training (P) ;'
    SA_HEALTH = 157;   % 'Health care and social assistance (Q) ;'
    SA_DWELL  = 160;   % 'Ownership of dwellings ;'
    SA_TOTAL  = 161;   % 'Gross value added at basic prices ;'

    desc_row  = raw_q(1, :);
    unit_row  = raw_q(2, :);
    stype_row = raw_q(3, :);

    assert_sa_level_col(desc_row, unit_row, stype_row, SA_MINING, 'Mining (B) ;');
    assert_sa_level_col(desc_row, unit_row, stype_row, SA_PUBADM, 'Public administration and safety');
    assert_sa_level_col(desc_row, unit_row, stype_row, SA_EDU,    'Education and training');
    assert_sa_level_col(desc_row, unit_row, stype_row, SA_HEALTH, 'Health care and social assistance');
    assert_sa_level_col(desc_row, unit_row, stype_row, SA_DWELL,  'Ownership of dwellings');
    assert_sa_level_col(desc_row, unit_row, stype_row, SA_TOTAL,  'Gross value added at basic prices');

    [dates_q, q_total]  = read_quarterly_col(raw_q, SA_TOTAL);
    [~,       q_mining] = read_quarterly_col(raw_q, SA_MINING);
    [~,       q_pubadm] = read_quarterly_col(raw_q, SA_PUBADM);
    [~,       q_edu]    = read_quarterly_col(raw_q, SA_EDU);
    [~,       q_health] = read_quarterly_col(raw_q, SA_HEALTH);
    [~,       q_dwell]  = read_quarterly_col(raw_q, SA_DWELL);

    q_market           = q_total - q_pubadm - q_edu - q_health - q_dwell;
    q_nonmining_market = q_market - q_mining;

    % --- Write annual capital CSV (missing = "") ----------------------------
    fid = fopen(OUT_CSV, 'w');
    fprintf(fid, 'year,k_all,k_market,k_mining,k_nonmining_market,k_dwellings,k_pubadm,k_edu,k_health\r\n');
    for i = 1:numel(years_k)
        fprintf(fid, '%d,%s,%s,%s,%s,%s,%s,%s,%s\r\n', ...
            years_k(i), ...
            pyfloat_empty(k_all(i)), pyfloat_empty(k_market(i)), ...
            pyfloat_empty(k_mining(i)), pyfloat_empty(k_nonmining_market(i)), ...
            pyfloat_empty(k_dwell(i)), pyfloat_empty(k_pubadm(i)), ...
            pyfloat_empty(k_edu(i)), pyfloat_empty(k_health(i)));
    end
    fclose(fid);

    % --- Write quarterly GVA splits CSV (missing = "nan") -------------------
    fid = fopen(OUT_GVA, 'w');
    fprintf(fid, 'date,q_total,q_market,q_mining,q_nonmining_market,q_pubadm,q_edu,q_health,q_dwellings\r\n');
    for i = 1:numel(dates_q)
        fprintf(fid, '%s,%s,%s,%s,%s,%s,%s,%s,%s\r\n', ...
            datestr(dates_q(i), 'yyyy-mm-dd'), ...
            pyfloat_nan(q_total(i)), pyfloat_nan(q_market(i)), ...
            pyfloat_nan(q_mining(i)), pyfloat_nan(q_nonmining_market(i)), ...
            pyfloat_nan(q_pubadm(i)), pyfloat_nan(q_edu(i)), ...
            pyfloat_nan(q_health(i)), pyfloat_nan(q_dwell(i)));
    end
    fclose(fid);
end


function [years, vals] = read_annual_col(raw, col_idx0)
% Read annual data from an ABS 5204 worksheet column, data from row 11.
% Break at the first empty date cell.
    mc = col_idx0 + 1;
    n  = size(raw, 1);
    years = [];
    vals  = [];
    for r = 11:n
        d = raw{r, 1};
        if is_empty_cell(d)
            break;
        end
        dt = datetime(d, 'ConvertFrom', 'excel');
        years(end+1, 1) = year(dt); %#ok<AGROW>
        v = raw{r, mc};
        vals(end+1, 1) = to_num(v); %#ok<AGROW>
    end
end


function [dates, vals] = read_quarterly_col(raw, col_idx0)
% Read quarterly data from an ABS 5206 worksheet column, data from row 11.
    mc = col_idx0 + 1;
    n  = size(raw, 1);
    dates = datetime.empty(0, 1);
    vals  = [];
    for r = 11:n
        d = raw{r, 1};
        if is_empty_cell(d)
            break;
        end
        v = raw{r, mc};
        vals(end+1, 1) = to_num(v); %#ok<AGROW>
        dates(end+1, 1) = datetime(d, 'ConvertFrom', 'excel'); %#ok<AGROW>
    end
end


function assert_sa_level_col(desc_row, unit_row, stype_row, col_idx0, expect_label)
    mc    = col_idx0 + 1;
    desc  = cell_str(desc_row{mc});
    unit  = cell_str(unit_row{mc});
    stype = cell_str(stype_row{mc});
    assert(contains(stype, 'Seasonally Adjusted'), ...
        'col %d (%s): Series Type is %s, expected Seasonally Adjusted', col_idx0, expect_label, stype);
    assert(contains(unit, '$ Millions'), ...
        'col %d (%s): Unit is %s, expected $ Millions', col_idx0, expect_label, unit);
    assert(~contains(desc, 'Percentage changes'), ...
        'col %d (%s): desc %s is a growth column', col_idx0, expect_label, desc);
    assert(contains(desc, expect_label), ...
        'col %d: desc %s does not contain %s', col_idx0, desc, expect_label);
end


function tf = is_empty_cell(d)
    tf = isempty(d) || (isnumeric(d) && all(isnan(d(:))));
end


function s = cell_str(x)
    if is_empty_cell(x)
        s = '';
    elseif ischar(x)
        s = x;
    elseif isstring(x)
        s = char(x);
    else
        s = num2str(x);
    end
end


function v = to_num(x)
% Mirror Python: float(v) if numeric, else NaN.
    if isnumeric(x) && isscalar(x)
        v = double(x);
    else
        v = NaN;
    end
end


function s = pyfloat_empty(x)
% str(float) with NaN -> "" (capital CSV convention; no NaNs occur in practice).
    if isnan(x)
        s = '';
    else
        s = pyfloat(x);
    end
end


function s = pyfloat_nan(x)
% str(float) with NaN -> "nan" (GVA splits convention).
    if isnan(x)
        s = 'nan';
    else
        s = pyfloat(x);
    end
end


function s = pyfloat(x)
% Replicate Python str() of a float for integer-valued floats: "NNNN.0".
    s = sprintf('%.1f', x);
end
