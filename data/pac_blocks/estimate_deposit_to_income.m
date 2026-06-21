function res = estimate_deposit_to_income(outfile)
%ESTIMATE_DEPOSIT_TO_INCOME  Compute the household DEPOSIT-to-income steady-state ratio
%   dep2y_ss = 4 x (household currency+deposits stock / annual gross disposable income),
%   mirroring d2y_ss = 4 x annual debt/income (au_pac.mod:3761). Feeds the new deposit
%   interest-income cash-flow channel (dep_inc_gap) that wires i_dep into consumption.
%
%   Also reports the household net-interest position (interest receivable vs payable on
%   dwellings) as a sanity check on the net-saver-offset sign/size.
%
%   Sources: ABS 5232 household balance sheet col 20 (Currency and deposits, STOCK, $m);
%            ABS 5206 household income col 36 (GROSS DISPOSABLE INCOME, quarterly FLOW $m),
%            col 5 (interest receivable), col 21 (interest payable - dwellings).
here = fileparts(mfilename('fullpath'));
if nargin < 1 || isempty(outfile), outfile = fullfile(here, 'results_deposit_to_income.txt'); end
root = fullfile(here, '..', '..');

[dep_d, dep] = abs_col(fullfile(root,'data','abs_rba','abs_5232_household_balance_sheet.xlsx'), 20);
dep = dep * 1000;   % UNIT FIX: balance sheet is $Billions, income file is $Millions -> $b*1000 = $m
[gdi_d, gdi] = abs_col(fullfile(root,'data','abs_rba','abs_5206_household_income.xlsx'), 36);
[rec_d, rec] = abs_col(fullfile(root,'data','abs_rba','abs_5206_household_income.xlsx'), 5);   % interest receivable
[pay_d, pay] = abs_col(fullfile(root,'data','abs_rba','abs_5206_household_income.xlsx'), 21);  % interest payable - dwellings

% align deposit stock (5232) with GDI (5206) on common quarters
[cd, ia, ib] = intersect(datenum(dep_d), datenum(gdi_d));
D = dep(ia); G = gdi(ib); dts = datetime(cd,'ConvertFrom','datenum');
ratio = D ./ (4*G);                 % deposits / annual disposable income
dep2y_ss = 4 * mean(ratio);         % mirror d2y_ss construction (4 x annual ratio)
dep2y_ss_l10 = 4 * mean(ratio(end-min(39,numel(ratio)-1):end));  % last ~10yr

% net interest position (on the income file's own grid)
[ci, ja, jb] = intersect(datenum(rec_d), datenum(pay_d));
nrec = rec(ja); npay = pay(jb);
net_int = nrec - npay;              % >0 = net interest receiver (saver), <0 = net payer (borrower)

res = struct('n_ratio', numel(ratio), 'ratio_mean', mean(ratio), 'ratio_l10', mean(ratio(end-min(39,numel(ratio)-1):end)), ...
             'dep2y_ss', dep2y_ss, 'dep2y_ss_l10', dep2y_ss_l10, ...
             'dep_latest', D(end), 'gdi_q_latest', G(end), 'net_int_latest', net_int(end), ...
             'net_int_mean', mean(net_int));

L = {};
L{end+1} = 'Household DEPOSIT-to-income ratio (for dep2y_ss, the deposit-income cash-flow slope)';
L{end+1} = 'dep2y_ss = 4 x (currency+deposits STOCK / annual GROSS DISPOSABLE INCOME) — mirrors d2y_ss=5.91 (debt)';
L{end+1} = sprintf('ABS 5232 col 20 (deposits) + ABS 5206 col 36 (GDI). common quarters n=%d (%s..%s)', numel(ratio), datestr(dts(1),'yyyyQQ'), datestr(dts(end),'yyyyQQ'));
L{end+1} = '';
L{end+1} = sprintf('deposits/annual-income  full-sample mean = %.4f  -> dep2y_ss = %.4f', mean(ratio), dep2y_ss);
L{end+1} = sprintf('deposits/annual-income  last ~10yr  mean = %.4f  -> dep2y_ss = %.4f', mean(ratio(end-min(39,numel(ratio)-1):end)), dep2y_ss_l10);
L{end+1} = sprintf('latest: deposits=$%.0fm  quarterly GDI=$%.0fm  (deposits/annual = %.3f)', D(end), G(end), D(end)/(4*G(end)));
L{end+1} = sprintf('cf. debt side: d2y_ss = 5.9098 (= 4 x 1.48 debt/income). deposit offset ~ dep2y/d2y = %.0f%%', 100*dep2y_ss/5.9098);
L{end+1} = '';
L{end+1} = 'Net interest position (interest receivable - payable-on-dwellings), ABS 5206 cols 5/21:';
L{end+1} = sprintf('  latest = $%.0fm/q   sample mean = $%.0fm/q   (>0 net receiver / <0 net payer)', net_int(end), mean(net_int));
L{end+1} = sprintf('  -> households are net interest %s; the deposit (asset) leg is a genuine offset to the DSR (liability) leg.', ternary(mean(net_int)>=0,'RECEIVERS on average','PAYERS on average'));

fid = fopen(outfile,'w'); fprintf(fid,'%s\n',L{:}); fclose(fid);
fprintf('\ndep2y_ss = %.4f (full) / %.4f (last10yr)  [d2y_ss=5.91]  net-int mean = $%.0fm/q\n', dep2y_ss, dep2y_ss_l10, mean(net_int));

    function [dts, x] = abs_col(fn, col)
        C = readcell(fn, 'Sheet', 'Data1');
        n = size(C,1); dts = NaT(n,1); x = nan(n,1);
        for r = 1:n
            a = C{r,1};
            if isdatetime(a), dts(r) = a;
            elseif (ischar(a)||isstring(a)) && ~isempty(regexp(string(a),'\d{4}','once'))
                try, dts(r) = datetime(string(a)); catch, end
            end
            v = C{r,col}; if isnumeric(v) && isscalar(v), x(r) = v; end
        end
        m = ~isnat(dts) & ~isnan(x); dts = dts(m); x = x(m);
    end
    function r = ternary(c,a,b), if c, r=a; else, r=b; end, end
end
