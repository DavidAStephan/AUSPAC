% verify_vintage_swap.m -- pre-swap verification for the 2026Q1 ABS 5206 refresh.
% For each NEW_ file vs its current counterpart: compare the Data1 Series-ID row
% column-by-column (fixed-index consumers: load_abs_csv_col, readtable{:,col}),
% and report the last sample date. ABS appends rows; columns must be IDENTICAL.
files = { 'abs_5206_vol.xlsx', 'abs_5206_ipd.xlsx', 'abs_5206_industry_gva.xlsx', ...
          'abs_5206_hfce.xlsx', 'abs_5206_household_income.xlsx', 'abs_5206_taxes.xlsx' };
here = fileparts(mfilename('fullpath'));
allok = true;
for f = 1:numel(files)
    oldf = fullfile(here, files{f}); newf = fullfile(here, ['NEW_' files{f}]);
    O = readcell(oldf, 'Sheet','Data1'); N = readcell(newf, 'Sheet','Data1');
    % Series-ID row: first column-1 cell that literally says 'Series ID'
    ro = find(cellfun(@(c) (ischar(c)||isstring(c)) && strcmpi(strtrim(char(c)),'Series ID'), O(1:15,1)), 1);
    rn = find(cellfun(@(c) (ischar(c)||isstring(c)) && strcmpi(strtrim(char(c)),'Series ID'), N(1:15,1)), 1);
    ido = string(O(ro,2:end)); idn = string(N(rn,2:end));
    ncommon = min(numel(ido), numel(idn));
    mism = find(ido(1:ncommon) ~= idn(1:ncommon));
    lastdt_o = O{end,1}; lastdt_n = N{end,1};
    fprintf('%-34s cols old=%d new=%d  mismatches(first %d)=%d  last: %s -> %s\n', ...
        files{f}, numel(ido), numel(idn), ncommon, numel(mism), string(lastdt_o), string(lastdt_n));
    if ~isempty(mism)
        allok = false;
        for m = mism(1:min(5,end))
            fprintf('   col %d: %s -> %s\n', m+1, ido(m), idn(m));
        end
    end
end
if allok, fprintf('VERIFY: all Series-ID columns stable -> SAFE TO SWAP\n');
else,     fprintf('VERIFY: COLUMN DRIFT DETECTED -> DO NOT blind-swap; remap or guard\n'); end
