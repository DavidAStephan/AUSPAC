function build_sector_va_panel()
% build_sector_va_panel -- STAGE M0 of research/blocks/industry/multi_industry_layer_2026-09-21/WORKFLOW_MULTI_INDUSTRY_LAYER.md.
% ADDITIVE builder. Writes data/sector_va_panel.csv: the FIVE-SECTOR quarterly chain-volume value-added panel the dd-form
% multi-industry layer is built on, from ABS 5206 Table 6 (data/abs_rba/abs_5206_industry_gva.xlsx, sheet Data1;
% seasonally adjusted, chain volume, $ millions). ABS only (data-sourcing rule); reads the RAW workbook.
%
%   q_mining     Mining (B)
%   q_ag         Agriculture, forestry and fishing (A)
%   q_nonmarket  Public administration and safety (O) + Education and training (P) + Health care and social assistance (Q)
%   q_dwellings  Ownership of dwellings
%   q_market     the REST of gross value added: q_gva - the four above  (the non-mining, non-farm MARKET sector)
%   q_gva        Gross value added at basic prices
%   q_tls        Taxes less subsidies on products
%   q_sd         Statistical discrepancy (P)
%   q_gdp        GROSS DOMESTIC PRODUCT
%
% THE PARTITION IS THE MODEL'S (au_pac.mod:1524-1607: w_qn_m, w_qn_nmk, w_qn_dw, w_qn_ag, w_qn_nm the remainder), so the five
% sectors sum to q_gva BY CONSTRUCTION -- q_market is a residual and is labelled one. ⚠ Chain-volume additivity is approximate
% away from the reference year; the residual absorbs that non-additivity, exactly as build_market_sector_capital.m's does.
% GDP = q_gva + q_tls + q_sd is ASSERTED on the published columns (it holds to rounding in SA chain-volume terms only near the
% reference year; the tolerance below is a fraction of GDP and the worst quarter is PRINTED, not hidden).
%
% COLUMNS ARE FOUND BY DESCRIPTOR, NEVER BY INDEX: exact match on the ABS descriptor + 'Seasonally Adjusted' + '$ Millions',
% and exactly ONE hit is required. (build_market_sector_capital.m hardcodes indices and asserts the label afterwards; a lookup
% survives the ABS inserting a column, which it does.)
    here = fileparts(mfilename('fullpath'));
    [~, ~, raw] = xlsread(fullfile(here, 'abs_rba', 'abs_5206_industry_gva.xlsx'), 'Data1');
    want = {'q_ag',        'Agriculture, forestry and fishing (A) ;'; ...
            'q_mining',    'Mining (B) ;'; ...
            'q_pubadm',    'Public administration and safety (O) ;'; ...
            'q_edu',       'Education and training (P) ;'; ...
            'q_health',    'Health care and social assistance (Q) ;'; ...
            'q_dwellings', 'Ownership of dwellings ;'; ...
            'q_gva',       'Gross value added at basic prices ;'; ...
            'q_tls',       'Taxes less subsidies on products ;'; ...
            'q_sd',        'Statistical discrepancy (P) ;'; ...
            'q_gdp',       'GROSS DOMESTIC PRODUCT ;'};
    S = struct(); dates = [];
    for k = 1:size(want, 1)
        hit = [];
        for c = 2:size(raw, 2)
            d = raw{1, c}; u = raw{2, c}; st = raw{3, c};
            if ischar(d) && ischar(u) && ischar(st) && strcmp(strtrim(d), want{k, 2}) && ...
                    strcmp(strtrim(st), 'Seasonally Adjusted') && strcmp(strtrim(u), '$ Millions')
                hit(end+1) = c; %#ok<AGROW>
            end
        end
        % the workbook carries each descriptor twice under SA + $ Millions: chain volume first, then (further right) current
        % price for a FEW aggregates. The chain-volume block is the FIRST hit; a second hit is tolerated only for the aggregates.
        assert(~isempty(hit), 'build_sector_va_panel: no SA $m column for "%s"', want{k, 2});
        assert(numel(hit) == 1 || any(strcmp(want{k, 1}, {'q_gva', 'q_tls', 'q_sd', 'q_gdp'})), ...
               'build_sector_va_panel: %d SA $m columns match "%s" -- the lookup is ambiguous', numel(hit), want{k, 2});
        [dts, v] = read_col(raw, hit(1));
        if isempty(dates), dates = dts; else, assert(isequal(dates, dts), 'build_sector_va_panel: date columns disagree'); end
        S.(want{k, 1}) = v;
        fprintf('  %-12s column %3d  %s\n', want{k, 1}, hit(1), want{k, 2});
    end
    S.q_nonmarket = S.q_pubadm + S.q_edu + S.q_health;
    S.q_market    = S.q_gva - S.q_mining - S.q_ag - S.q_nonmarket - S.q_dwellings;   % RESIDUAL, by construction
    fin = isfinite(S.q_gdp) & isfinite(S.q_gva) & isfinite(S.q_market);
    assert(all(S.q_market(fin) > 0), 'build_sector_va_panel: the residual market sector is not positive somewhere');
    gap = abs(S.q_gdp - S.q_gva - S.q_tls - S.q_sd) ./ S.q_gdp; gap(~fin | ~isfinite(gap)) = 0;
    [gall, iall] = max(gap);
    fprintf('  GDP = GVA + taxes-less-subsidies + SD(P): worst quarter of the WHOLE file %s, %.4f %% of GDP\n', char(dates(iall), 'yyyy-MM'), 100*gall);
    % ⚠ MEASURED on the first run: 2.28 % in 1975-06. That is chain-volume NON-ADDITIVITY two generations from the reference year, not a
    % wrong column -- so the identity is ASSERTED on the MODEL's sample (1993Q2 onward, data/build_from_manual.m) and only PRINTED before it.
    insamp = dates >= datetime(1993, 4, 1); gs = gap; gs(~insamp) = 0; [gmax, imax] = max(gs);
    fprintf('  ... on the model sample (1993Q2 on): worst quarter %s, %.4f %% of GDP\n', char(dates(imax), 'yyyy-MM'), 100*gmax);
    assert(gmax < 0.01, 'build_sector_va_panel: on the model sample GDP - (GVA + TLS + SD) reaches %.2f %% of GDP -- wrong columns?', 100*gmax);
    k0 = find(fin, 1, 'last');
    sh = [S.q_mining(k0) S.q_market(k0) S.q_nonmarket(k0) S.q_dwellings(k0) S.q_ag(k0)] / S.q_gva(k0);
    fprintf('  %s chain-volume shares of GVA: mining %.4f | market %.4f | non-market %.4f | dwellings %.4f | agriculture %.4f (sum %.6f)\n', ...
            char(dates(k0), 'yyyy-MM'), sh, sum(sh));
    out = fullfile(here, 'sector_va_panel.csv'); fid = fopen(out, 'w'); assert(fid > 0);
    cols = {'q_mining', 'q_market', 'q_nonmarket', 'q_dwellings', 'q_ag', 'q_gva', 'q_tls', 'q_sd', 'q_gdp'};
    fprintf(fid, 'date,%s\r\n', strjoin(cols, ','));
    for i = 1:numel(dates)
        fprintf(fid, '%s', char(dates(i), 'yyyy-MM-dd'));
        for c = 1:numel(cols), v = S.(cols{c})(i); if isfinite(v), fprintf(fid, ',%.1f', v); else, fprintf(fid, ','); end, end
        fprintf(fid, '\r\n');
    end
    fclose(fid);
    fprintf('build_sector_va_panel: %d quarters (%s .. %s) -> %s\n', numel(dates), char(dates(1), 'yyyy-MM'), char(dates(end), 'yyyy-MM'), out);
end

function [dates, vals] = read_col(raw, mc)
% ABS time-series workbook: data from row 11, Excel serial dates in column 1; stop at the first empty date cell.
    dates = datetime.empty(0, 1); vals = [];
    for r = 11:size(raw, 1)
        d = raw{r, 1};
        if isempty(d) || (isnumeric(d) && isnan(d)), break, end
        v = raw{r, mc}; if ~isnumeric(v) || isempty(v), v = NaN; end
        vals(end+1, 1) = v; %#ok<AGROW>
        if isnumeric(d), dates(end+1, 1) = datetime(d, 'ConvertFrom', 'excel'); else, dates(end+1, 1) = datetime(d); end %#ok<AGROW>
    end
end
