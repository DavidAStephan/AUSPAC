% probe_ag_absorption.m -- TASK 5: quantify the ceilings on every domestic route by which a farm
% supply shock could reach GDP-E, the way SPEC.md §4s quantified the EXPORT route's 23.8%.
%
% No Dynare, no compile -- reads data/io_tables_australia.xlsx only, so it is safe to run any time.
%
% THE PROBLEM. eps_ag / eps_y_ag sit at ~89%: farm VA rises (GDP-P) and almost nothing on the
% expenditure side moves. Exports can carry 23.8% (measured; farm exports would have to rise 4.19x
% faster than farm output to carry the rest, which is not credible). The remaining >75% of farm
% output serves DOMESTIC demand through the food chain, and the question is which model channel
% could carry it and how much of it that channel could physically absorb.
%
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -batch \
%   "run('research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/probe_ag_absorption.m')"   [from repo root]

HERE = fileparts(mfilename('fullpath'));
REPO = fileparts(fileparts(fileparts(fileparts(HERE))));
XLSX = fullfile(REPO,'data','io_tables_australia.xlsx');
fid = fopen(fullfile(HERE,'ag_absorption_probe.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

AGRICULTURE_CODES = [101, 102, 103, 201, 301, 401, 501];
% Food/beverage MANUFACTURING -- the "food chain" the farm output actually flows through. IOIG
% 1101-1206 in the 115-product classification (meat/dairy/fruit&veg/oils/grain mill/bakery/other
% food/beverage). Listed explicitly rather than as a range so a classification change is visible.
FOODMFG_CODES = [1101 1102 1103 1104 1105 1106 1107 1201 1202 1203 1204 1205 1206];

COL_C = 118; COL_G = 119; COL_I = [120 121 122]; COL_INV = 123; COL_X = 124;
COL_TFD = 125; COL_TOTUSE = 126; COL_INTERMED = 117;
ROW_IMPORTS_LABEL = 'P6';

ws_code = readcell(XLSX,'Sheet','code');
t2 = readcell(XLSX,'Sheet','Table 2');
codes = [];
for i = 1:min(200,size(ws_code,1))
    v = ws_code{i,1};
    if isnumeric(v) && ~isnan(v), codes(end+1,1) = round(v); end %#ok<AGROW>
end
codes = codes(:).';
assert(numel(codes)==115, 'probe_ag_absorption: expected 115 IOIG codes, got %d', numel(codes));
agp   = arrayfun(@(c) find(codes==c,1), AGRICULTURE_CODES);
fmp   = [];
for c = FOODMFG_CODES
    k = find(codes==c,1);
    if ~isempty(k), fmp(end+1) = k; end %#ok<AGROW>
end

num = @(v) (isnumeric(v) && ~isnan(v))*double((isnumeric(v) && ~isnan(v))*0 + 0) ; %#ok<NASGU>
getv = @(r,c) localnum(t2{r,c});

% imports row (P6): find it by label in column 1
irow = [];
for r = 1:size(t2,1)
    v = t2{r,1};
    if (ischar(v)||isstring(v)) && strcmpi(strtrim(char(v)), ROW_IMPORTS_LABEL), irow = r; break; end
end
assert(~isempty(irow), 'probe_ag_absorption: P6 imports row not found');

imp = zeros(1,115); ex = zeros(1,115); cons = zeros(1,115); inv = zeros(1,115); tot = zeros(1,115);
for i = 1:115
    imp(i)  = localnum(t2{irow, i+1});      % P6 row is BY PRODUCT COLUMN (industry axis)
    ex(i)   = localnum(t2{i+1, COL_X});
    cons(i) = localnum(t2{i+1, COL_C});
    inv(i)  = localnum(t2{i+1, COL_INV});
    tot(i)  = localnum(t2{i+1, COL_TOTUSE});
end

pp('probe_ag_absorption | TASK 5: ceilings on the domestic absorption of a farm supply shock');
pp('source: data/io_tables_australia.xlsx Table 2 (2021-22, AUD million, basic prices)');
pp(' ');
pp('== 1. THE IMPORT-SUBSTITUTION ROUTE ==');
pp('If a good harvest displaces imported food one-for-one, GDP-E rises through -w_m*dln_m with no');
pp('domestic demand change at all -- the cleanest possible absorber. Its ceiling is the size of the');
pp('import flow it can displace.');
tot_imp = sum(imp);
pp('  total imports (P6, all products)                 = %12.1f', tot_imp);
pp('  agriculture-product imports                      = %12.1f  (%.3f%% of imports)', sum(imp(agp)), 100*sum(imp(agp))/tot_imp);
pp('  food/beverage-manufacturing imports              = %12.1f  (%.3f%% of imports)', sum(imp(fmp)), 100*sum(imp(fmp))/tot_imp);
pp('  agriculture + food manufacturing                 = %12.1f  (%.3f%% of imports)', sum(imp([agp fmp])), 100*sum(imp([agp fmp]))/tot_imp);
pp(' ');
pp('== 2. THE EXPORT ROUTE (re-stated; measured last session at 23.8%% closure) ==');
pp('  agriculture-product exports                      = %12.1f  (%.3f%% of exports)', sum(ex(agp)), 100*sum(ex(agp))/sum(ex));
pp('  food/beverage-manufacturing exports              = %12.1f  (%.3f%% of exports)', sum(ex(fmp)), 100*sum(ex(fmp))/sum(ex));
pp(' ');
pp('== 3. WHERE FARM OUTPUT ACTUALLY GOES (the food chain, per the use table) ==');
ag_tot = sum(tot(agp));
pp('  total use of agriculture products                = %12.1f', ag_tot);
pp('    intermediate use (mostly food manufacturing)   = %12.1f  (%.1f%%)', sum(arrayfun(@(i) localnum(t2{i+1,COL_INTERMED}), agp)), 100*sum(arrayfun(@(i) localnum(t2{i+1,COL_INTERMED}), agp))/ag_tot);
pp('    household consumption (direct)                 = %12.1f  (%.1f%%)', sum(cons(agp)), 100*sum(cons(agp))/ag_tot);
pp('    exports (direct)                               = %12.1f  (%.1f%%)', sum(ex(agp)),   100*sum(ex(agp))/ag_tot);
pp('    changes in inventories                         = %12.1f  (%.1f%%)', sum(inv(agp)),  100*sum(inv(agp))/ag_tot);
pp(' ');
pp('READ THIS AS: the dominant destination of farm output is INTERMEDIATE USE by food manufacturing,');
pp('which is MARKET VA and is DEMAND-determined in au_pac.mod. So a farm supply shock has no route');
pp('to its own downstream demand: nothing makes food manufacturers buy more grain when there is more');
pp('grain. The price channel that would do it is absent -- pi_au_food (au_pac.mod, the pi_au_food');
pp('block) loads piQ_dom, pibar_au and world dln_pcom ONLY, with NO farm-output term, so a good');
pp('harvest does not lower Australian food prices and therefore cannot raise real income or food');
pp('consumption. That is the missing channel, and it is a structural absence, not a small elasticity.');
fclose(fid);
fprintf('\nwrote ag_absorption_probe.txt\n');

function x = localnum(v)
    if isnumeric(v) && ~isnan(v), x = double(v); else, x = 0; end
end
