function res = estimate_sfc_saving_lite()
%ESTIMATE_SFC_SAVING_LITE  Layer D-lite-1 (2026-06-19). Calibrate the household SAVING-identity
%   weights (w_sav_L/T/P, c_share_sav) for s_H_gap and verify the household saving-RATIO gap is
%   STATIONARY (the reversion-safety precondition for feeding the D-lite-2 wealth-stock accumulator).
%
%   s_H_gap (au_pac.mod) = w_sav_L*wt_H_real_gap + w_sav_T*tr_H_real_gap + w_sav_P*prop_H_real_gap
%                          - c_share_sav*ln_c_level  == disposable-income gap MINUS consumption gap
%   (ECB-MC GSN = DIN - CON, in deviation form). Weights = average shares of GROSS DISPOSABLE INCOME
%   (= the ABS "household saving ratio" denominator), all ABS 5206 Household Income Account:
%     comp A2302915V + gross mixed income A2302914T  (labour, SA)
%     total secondary income receivable A2302924W    (transfers, SA)
%     total property income receivable A2302916W     (property, SA)
%     gross disposable income A2302939L              (denominator, SA; A2302898C = TOTAL GROSS INCOME was the audit bug)
%   consumption = real HFCE (abs_5206_vol.csv col 87) x p_C (A2303940R)  ->  nominal.
%
%   Run:  matlab -batch "cd data/pac_blocks; estimate_sfc_saving_lite"
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
root = auspac_root(); dr = fullfile(root, 'data');
addpath(dr);                                % get_series (consolidated model-data, single source of truth)
hh = fullfile(dr,'abs_rba','abs_5206_household_income.xlsx');

% SA-consistency 2026-07-10: ALL income legs Seasonally Adjusted (previously the
% comp/GMI/GDI numerator+denominator legs were Trend while transfers/property
% were already SA -> a within-identity Trend/SA mismatch). gs_masked restored as
% the get_series wrapper the mid-migration file referenced but never defined.
[yq_L1,L1] = gs_masked('A2302915V');        % compensation of employees (SA; was Trend A2302888X)
[yq_L2,L2] = gs_masked('A2302914T');        % gross mixed income (SA; was Trend A2302887W)
[yq_T ,Tr] = gs_masked('A2302924W');        % total secondary income receivable (SA)
[yq_P ,Pr] = gs_masked('A2302916W');        % total property income receivable (SA)
[yq_D ,Di] = gs_masked('A2302939L');        % GROSS DISPOSABLE INCOME (SA; was Trend A2302912L). HGI-01: A2302898C "TOTAL GROSS INCOME" was the earlier wrong series (~25-30% larger, omits income-tax/secondary-income-payable); A2302939L is GDI proper.
[yq_pc,pC] = gs_masked('A2303940R');
[yqC ,Cv ] = load_abs_csv_col(fullfile(dr,'abs_rba','abs_5206_vol.csv'), 87); kC=~isnan(Cv);

[keys,L1c,L2c,Trc,Prc,Dic,pCc,Cc] = align_quarters(yq_L1,L1, yq_L2,L2, yq_T,Tr, yq_P,Pr, yq_D,Di, yq_pc,pC, yqC(kC),Cv(kC));
lab = L1c+L2c;  Cn = Cc .* (pCc/100);    % nominal labour income; nominal consumption

wL = mean(lab./Dic);  wT = mean(Trc./Dic);  wP = mean(Prc./Dic);  cs = mean(Cn./Dic);
sav_ratio = 1 - Cn./Dic;                  % household saving ratio (of disposable income)
[~, sg] = hp_filter(sav_ratio, 1600);     % saving-ratio gap
% stationarity / reversion of the saving-ratio gap: AR(1) root
g = sg(:); ar = (g(1:end-1)\g(2:end));    % OLS rho on the gap (no const, mean-zero gap)

res = struct('w_sav_L',wL,'w_sav_T',wT,'w_sav_P',wP,'c_share_sav',cs, ...
             'sav_ratio_mean',mean(sav_ratio),'sav_gap_ar1',ar,'N',numel(keys));

fprintf('\n=== Layer D-lite-1: household saving identity (ABS 5206, n=%d, %s..%s) ===\n', ...
        numel(keys), key2str(keys(1)), key2str(keys(end)));
fprintf('Shares of GROSS DISPOSABLE INCOME (avg):\n');
fprintf('   w_sav_L (labour comp+GMI)    = %.3f\n', wL);
fprintf('   w_sav_T (transfers)          = %.3f\n', wT);
fprintf('   w_sav_P (property)           = %.3f\n', wP);
fprintf('   c_share_sav (consumption)    = %.3f\n', cs);
fprintf('   mean saving ratio (1-C/GDI)  = %.3f   [ABS publishes ~5-12%% over the sample]\n', mean(sav_ratio));
fprintf('saving-ratio GAP AR(1) root     = %.3f   [<1 => STATIONARY/reverting => safe to feed the stock]\n', ar);
fprintf('>>> MODEL MAP: w_sav_L=%.2f w_sav_T=%.2f w_sav_P=%.2f c_share_sav=%.2f\n', wL,wT,wP,cs);
end

function [yq, v] = xlsx_series(file, sid)
    [~,~,raw] = xlsread(file, 'Data1');
    ids = string(raw(10, 2:end)); col = find(ids == sid, 1);
    assert(~isempty(col), 'series %s not found in %s', sid, file);
    dat = raw(11:end, 1); rc = raw(11:end, 1+col);
    m = numel(dat); yq = nan(m,1); v = nan(m,1);
    for i = 1:m, v(i)=tonum(rc{i}); yq(i)=date2yq(dat{i}); end
    keep = ~isnan(yq) & ~isnan(v); yq = yq(keep); v = v(keep);
end
function q = date2yq(d)
    if isnumeric(d) && isscalar(d) && ~isnan(d)
        dv = datevec(d + datenum('1900-01-01') - 2); yy=dv(1); mo=dv(2);
    else
        s = char(string(d)); tok = regexp(s,'^(\d{1,2})/(\d{1,2})/(\d{4})$','tokens','once');
        if ~isempty(tok), mo=str2double(tok{2}); yy=str2double(tok{3}); else, q=NaN; return; end
    end
    q = yy*4 + floor((mo-1)/3) + 1;
end
function x = tonum(v); if isnumeric(v)&&isscalar(v), x=v; elseif ischar(v)||isstring(v), x=str2double(v); else, x=NaN; end; end
function s = key2str(yq); s = sprintf('%dQ%d', floor((yq-1)/4), mod(yq-1,4)+1); end
function [yq, v] = gs_masked(sid)
    % get_series wrapper (single source of truth) -> (year*4+quarter, value)
    % masked to valid obs. Restores the helper the mid-migration file referenced
    % but never defined (replaces the household-income-only local xlsx_series so
    % ANY series ID -- e.g. the pC deflator -- resolves via the manifest).
    [d, v] = get_series(sid);
    v = v(:); yq = year(d(:))*4 + quarter(d(:));
    keep = ~isnan(yq) & ~isnan(v);
    yq = yq(keep); v = v(keep);
end
