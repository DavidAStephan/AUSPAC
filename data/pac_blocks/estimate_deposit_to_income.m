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
addpath(fullfile(here, 'matlab_io'));   % get_series_yq (single-source-of-truth model-data layer)

% Single source of truth: read from data/model_data_*.csv via get_series (byte-identical to
% the former raw ABS reads on every common quarter). get_series_yq returns the full CSV grid
% with NaN where absent; mask to valid rows to reproduce the old reader's non-NaN contract.
[dep_yq, dep] = abs_col('A83722680X', 20);
dep = dep * 1000;   % UNIT FIX: balance sheet is $Billions, income file is $Millions -> $b*1000 = $m
[gdi_yq, gdi] = abs_col('A2302912L', 36);
[rec_yq, rec] = abs_col('A85125533J', 5);   % interest receivable
[pay_yq, pay] = abs_col('A2302899F', 21);  % interest payable - dwellings

% align deposit stock (5232) with GDI (5206) on common quarters
[cd, ia, ib] = intersect(dep_yq, gdi_yq);
D = dep(ia); G = gdi(ib); dts = yq2dt(cd);
ratio = D ./ (4*G);                 % deposits / annual disposable income
dep2y_ss = 4 * mean(ratio);         % mirror d2y_ss construction (4 x annual ratio)
dep2y_ss_l10 = 4 * mean(ratio(end-min(39,numel(ratio)-1):end));  % last ~10yr

% net interest position (on the income file's own grid)
[ci, ja, jb] = intersect(rec_yq, pay_yq);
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

    function [yq, x] = abs_col(name, col) %#ok<INUSD>
        % get_series (single source of truth) with a year*4+quarter integer key, masked to
        % valid (non-NaN) rows to reproduce the former raw ABS reader's contract. The 2nd arg
        % (former xlsx column) is retained for documentation only; get_series keys on the ABS ID.
        [yq, x] = get_series_yq(name);
        m = ~isnan(x); yq = yq(m); x = x(m);
    end
    function dt = yq2dt(yq)
        % invert yq = year*4 + quarter back to a quarter-start datetime (for datestr 'yyyyQQ')
        y = floor((yq - 1) / 4); q = yq - y*4;
        dt = datetime(y, 3*(q-1)+1, 1);
    end
    function r = ternary(c,a,b), if c, r=a; else, r=b; end, end
end
