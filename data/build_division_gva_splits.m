% build_division_gva_splits.m -- Option 0a division satellite actuals (I-O linkages scoping 2026-07-23).
% ADDITIVE builder: extracts quarterly SA chain-volume GVA division totals from ABS 5206 Table 6
% (data/abs_rba/abs_5206_industry_gva.xlsx, Data1 sheet) and aggregates them to the satellite's
% three market-ex-ag divisions:
%   q_construction = Construction (E)
%   q_goods        = Manufacturing (C) + Electricity, gas, water and waste services (D)
%   q_mktsvc       = market services: Wholesale (F) + Retail (G) + Accomm&food (H) + Transport (I)
%                    + Info media (J) + Financial (K) + Rental/real-estate (L) + Professional (M)
%                    + Admin (N) + Arts&rec (R) + Other services (S)
%   q_market_exag  = sum of the three (cross-check column; CVM additivity is approximate -- same
%                    direct-sum convention as build_market_sector_capital.m's market aggregate)
% EXCLUDED (matching the model partition): A agriculture, B mining, O pubadmin, P education,
% Q health, Ownership of dwellings.
% Selection is by SERIES ID with a hard assert on descriptor + 'Seasonally Adjusted' + '$ Millions'
% (same 3-way type-safety as build_market_sector_capital; guards the Trend-vs-SA bug class,
% research/MODEL_HISTORY trade-b1 lesson). Emits data/division_gva_splits.csv (LF).

HERE = fileparts(mfilename('fullpath'));
if isempty(HERE); HERE = pwd; end
XLSX = fullfile(HERE, 'abs_rba', 'abs_5206_industry_gva.xlsx');
OUT = fullfile(HERE, 'division_gva_splits.csv');

% seriesID, descriptor prefix, bucket (1=cst, 2=gds, 3=svc)
SPEC = {
 'A2716179J', 'Construction (E) ;', 1;
 'A2716166W', 'Manufacturing (C) ;', 2;
 'A2716175X', 'Electricity, gas, water and waste services (D) ;', 2;
 'A2716180T', 'Wholesale trade (F) ;', 3;
 'A2716181V', 'Retail trade (G) ;', 3;
 'A2716182W', 'Accommodation and food services (H) ;', 3;
 'A2716183X', 'Transport, postal and warehousing (I) ;', 3;
 'A2716188K', 'Information media and telecommunications (J) ;', 3;
 'A2716189L', 'Financial and insurance services (K) ;', 3;
 'A2716190W', 'Rental, hiring and real estate services (L) ;', 3;
 'A2716191X', 'Professional, scientific and technical services (M) ;', 3;
 'A2716585R', 'Administrative and support services (N) ;', 3;
 'A2716195J', 'Arts and recreation services (R) ;', 3;
 'A2716196K', 'Other services (S) ;', 3;
};

t = readcell(XLSX, 'Sheet', 'Data1');
g = @(v) char(string(v));
nhdr = 10;   % row 1 desc, 2 unit, 3 series type, 10 series ID; data from row 11

% locate each series column by ID (row 10), assert desc/type/unit
cols = zeros(size(SPEC,1),1);
for k = 1:size(SPEC,1)
    id = SPEC{k,1}; found = 0;
    for j = 2:size(t,2)
        if ~ismissing_l(t{nhdr,j}) && strcmp(g(t{nhdr,j}), id); found = j; break; end
    end
    assert(found > 0, 'series %s not found', id);
    desc = strtrim(g(t{1,found})); ty = g(t{3,found}); un = g(t{2,found});
    assert(strncmp(desc, SPEC{k,2}, length(SPEC{k,2})), '%s: descriptor mismatch: %s', id, desc);
    assert(~contains(desc, 'Percentage'), '%s: percentage-change column selected', id);
    assert(strcmp(ty, 'Seasonally Adjusted'), '%s: series type %s != Seasonally Adjusted', id, ty);
    assert(strcmp(un, '$ Millions'), '%s: unit %s != $ Millions', id, un);
    cols(k) = found;
end

% dates (col 1, from row 11) + values; keep rows where ALL series present
nrow = size(t,1);
dates = NaT(0,1); V = zeros(0, size(SPEC,1));
for i = nhdr+1:nrow
    dv = t{i,1};
    if ismissing_l(dv); continue; end
    if isa(dv,'datetime'); d = dv; else; d = datetime(g(dv)); end
    row = nan(1,size(SPEC,1)); ok = true;
    for k = 1:size(SPEC,1)
        v = t{i,cols(k)};
        if isnumeric(v) && isscalar(v) && ~ismissing_l(v); row(k) = double(v); else; ok = false; break; end
    end
    if ok; dates(end+1,1) = d; V(end+1,:) = row; end %#ok<AGROW>
end
assert(numel(dates) > 100, 'too few complete quarters (%d)', numel(dates));

buckets = cell2mat(SPEC(:,3));
q_cst = sum(V(:, buckets==1), 2);
q_gds = sum(V(:, buckets==2), 2);
q_svc = sum(V(:, buckets==3), 2);
q_mkt = q_cst + q_gds + q_svc;

fid = fopen(OUT, 'w');
fprintf(fid, 'date,q_construction,q_goods,q_mktsvc,q_market_exag\n');
for i = 1:numel(dates)
    fprintf(fid, '%s,%.1f,%.1f,%.1f,%.1f\n', datestr(dates(i),'yyyy-mm-dd'), q_cst(i), q_gds(i), q_svc(i), q_mkt(i));
end
fclose(fid);
fprintf('wrote %s: %d quarters %s .. %s\n', OUT, numel(dates), datestr(dates(1),'yyyy-mm-dd'), datestr(dates(end),'yyyy-mm-dd'));
% 2021-22 nominal 5209 satellite shares vs CVM shares here (rough coherence check only; bases differ)
sh = @(x) mean(x(dates>=datetime(2021,7,1) & dates<=datetime(2022,6,30))) / mean(q_mkt(dates>=datetime(2021,7,1) & dates<=datetime(2022,6,30)));
fprintf('FY2021-22 CVM within-market shares: cst %.4f (5209 nominal 0.1298), gds %.4f (0.1388), svc %.4f (0.7314)\n', sh(q_cst), sh(q_gds), sh(q_svc));

function tf = ismissing_l(v)
    tf = false;
    try; tf = all(ismissing(v)); catch; end
end
