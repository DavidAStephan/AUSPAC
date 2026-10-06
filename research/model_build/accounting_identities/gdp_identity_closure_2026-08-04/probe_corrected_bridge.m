% probe_corrected_bridge.m -- PHASE 1 step 2b: the corrected construction, every coefficient.
%
% ESTABLISHED (probe_leontief_basis):
%   Table 7 IS inv(I - Z5*diag(1/x5)) to 1.19e-06 absolute. The published table is sound.
%   The defect is entirely in how build_io_bridge.m COMBINES it:
%     - f taken from Table 2 (PRODUCT axis, imports INCLUDED) instead of Table 5 (INDUSTRY axis)
%     - x taken from Table 2 col126 (PRODUCT total use) instead of Table 5 industry gross output
%
% THE CORRECT CONSTRUCTION for what au_pac.mod needs (domestic VA per dollar of TOTAL spend,
% which is what closure S = Sum_j w_j*m_j = w_qn_nm requires, since Sum_j w_j = 1.23 > 1 and the
% import leak lives inside m_j):
%
%     content_{s,k} = sum_{i in s} [ V_hat_dom * L_dom * f_dom_k ]_i  /  total_spend_k
%
%   numerator : Table 5 (direct allocation) -- domestic-only A, domestic-sourced final demand
%   denominator: total spend = domestic-sourced (Table 5) + directly-imported (Table 3)
%   leak = 1 - sum_s content = direct imports + indirect imports + net taxes on products

XLSX = '/Users/davidstephan/Documents/AUSPAC/data/io_tables_australia.xlsx';
N = 115;
COL_C = 118; COL_G = 119; COL_I = [120 121 122]; COL_INV = 123; COL_X = 124; COL_TOTUSE = 126;

t2  = readcell(XLSX, 'Sheet', 'Table 2');
t3  = readcell(XLSX, 'Sheet', 'Table 3');
t5  = readcell(XLSX, 'Sheet', 'Table 5');
t7  = readcell(XLSX, 'Sheet', 'Table 7');
wsc = readcell(XLSX, 'Sheet', 'code');
codes = zeros(1,N); for i=1:N, codes(i)=round(num_(wsc{i,1})); end

Z5 = zeros(N,N); for r=1:N, for c=1:N, Z5(r,c)=num_(t5{r+1,c+1}); end, end
x5 = zeros(N,1); for c=1:N, x5(c)=num_(t5{127,c+1}); end
v5 = zeros(N,1); for c=1:N, v5(c)=num_(t5{129,c+1}); end
L7 = zeros(N,N); for r=1:N, for c=1:N, L7(r,c)=num_(t7{r+1,c+1}); end, end
L7 = L7/100;
L  = inv(eye(N) - Z5*diag(1./x5));       % use the reconstructed inverse (exact, not 4-s.f.)
B  = diag(v5./x5) * L;

f5  = @(col) arrayfun(@(i) num_(t5{i+1,col}), (1:N)');
f5m = @(cols) sum(cell2mat(arrayfun(@(c) f5(c), cols(:)','UniformOutput',false)),2);
f3  = @(col) arrayfun(@(i) num_(t3{i+1,col}), (1:N)');
f3m = @(cols) sum(cell2mat(arrayfun(@(c) f3(c), cols(:)','UniformOutput',false)),2);
f2  = @(col) arrayfun(@(i) num_(t2{i+1,col}), (1:N)');
f2m = @(cols) sum(cell2mat(arrayfun(@(c) f2(c), cols(:)','UniformOutput',false)),2);

fprintf('=== A. does Table5(domestic) + Table3(imports) reproduce Table2(total)? ===\n');
fprintf('%-6s %14s %14s %14s %14s %10s\n','col','T5 domestic','T3 imports','sum','T2 total','rel diff');
cl = {COL_C, COL_G, COL_I, COL_INV, COL_X};
cn = {'C','G','I','INV','X'};
for k=1:numel(cl)
    a = sum(f5m(cl{k})); b = sum(f3m(cl{k})); c = sum(f2m(cl{k}));
    fprintf('%-6s %14.1f %14.1f %14.1f %14.1f %10.2e\n', cn{k}, a, b, a+b, c, abs(a+b-c)/max(abs(c),1));
end

% ---------- sector partition ----------
MINING=[601 701 801 802 901 1001]; AGRI=[101 102 103 201 301 401 501];
NONMKT=[7501 7601 7701 8010 8110 8210 8401 8601 6700 6701];
PUBSRV=[7501 7601 7701 8010 8110 8210 8401 8601];
pos=@(cs) arrayfun(@(c) find(codes==c,1), cs);
mining_p=pos(MINING); agri_p=pos(AGRI); pub_p=pos(PUBSRV);
dwell_p=pos(setdiff(NONMKT,PUBSRV,'stable'));
market_p=setdiff(1:N,[mining_p agri_p pub_p dwell_p]);
grp={mining_p,agri_p,pub_p,dwell_p,market_p}; gnm={'mn','ag','n','dw','m'};

% ---------- OLD basis, reproduced exactly as build_io_bridge.m does it ----------
x2=zeros(N,1); for i=1:N, x2(i)=num_(t2{i+1,COL_TOTUSE}); end
va_row=0; for i=1:size(t2,1), vv=t2{i,1};
    if (ischar(vv)||isstring(vv))&&strcmp(strtrim(char(vv)),'V1'), va_row=i; break; end, end
v2=zeros(N,1); for c=1:N, v2(c)=num_(t2{va_row,c+1}); end
Bold = diag(v2./max(x2,eps)) * L7;

% ---------- coefficient table: (numerator carve, denominator carve) ----------
% each entry: {name, industry-rows kept in numerator, T5 cols, T3 cols, product-rows kept in denom}
all_p = 1:N;
legs = {
  'c',    all_p,    {COL_C},  {COL_C},  all_p
  'ib',   all_p,    {COL_I},  {COL_I},  all_p
  'g',    all_p,    {COL_G},  {COL_G},  all_p
  'x',    all_p,    {COL_X},  {COL_X},  all_p
  'xnr',  setdiff(all_p,mining_p), {COL_X}, {COL_X}, setdiff(all_p,mining_p)
  'xres', mining_p, {COL_X},  {COL_X},  mining_p
  'xag',  agri_p,   {COL_X},  {COL_X},  agri_p
  'xoth', setdiff(all_p,[mining_p agri_p]), {COL_X}, {COL_X}, setdiff(all_p,[mining_p agri_p])
  'cnr',  setdiff(all_p,dwell_p),  {COL_C}, {COL_C}, setdiff(all_p,dwell_p)
  'ih_io',  find(codes==3001), {COL_I}, {COL_I}, find(codes==3001)
  'gi_io',  all_p,   {COL_I(3)}, {COL_I(3)}, all_p
};

fprintf('\n=== B. CONTENT COEFFICIENTS: current (broken) basis vs corrected ===\n');
fprintf('%-8s %-5s %10s %10s %+10s\n','leg','sec','CURRENT','CORRECTED','diff');
newc = struct(); oldc = struct();
for li = 1:size(legs,1)
    nmk = legs{li,1}; keepN = legs{li,2}; c5 = legs{li,3}{1}; c3 = legs{li,4}{1}; keepD = legs{li,5};
    % numerator final demand: Table 5 column, industry rows outside keepN zeroed
    fnum = f5m(c5); fnum(setdiff(all_p, keepN)) = 0;
    % denominator: domestic part of the same carve + directly-imported part of the same carve
    fden_dom = fnum;
    fimp = f3m(c3); fimp(setdiff(all_p, keepD)) = 0;
    den = sum(fden_dom) + sum(fimp);
    iv = B * fnum;
    % OLD basis equivalent
    fo = f2m(c5); fo(setdiff(all_p, keepD)) = 0;
    ivo = Bold * fo; deno = sum(fo);
    tn=0; to=0;
    for si=1:5
        a = sum(ivo(grp{si}))/deno; b = sum(iv(grp{si}))/den;
        oldc.(sprintf('%s_%s',gnm{si},nmk)) = a; newc.(sprintf('%s_%s',gnm{si},nmk)) = b;
        to=to+a; tn=tn+b;
        fprintf('%-8s %-5s %10.6f %10.6f %+10.6f\n', nmk, gnm{si}, a, b, b-a);
    end
    oldc.(sprintf('leak_%s',nmk)) = 1-to; newc.(sprintf('leak_%s',nmk)) = 1-tn;
    fprintf('%-8s %-5s %10.6f %10.6f %+10.6f\n', nmk, 'LEAK', 1-to, 1-tn, (1-tn)-(1-to));
end

% ---------- closure sums ----------
w = [0.55 0.13 0.06 0.20 0.04 0.25];
lgs = {'c','ib','ih_io','g','gi_io','xnr'};
fprintf('\n=== C. CLOSURE SUMS at model chain-volume weights ===\n');
fprintf('   (legs: c ib ih g gi xnr at w = %s)\n', mat2str(w));
for b=1:2
    if b==1, S=oldc; nm='CURRENT  '; else, S=newc; nm='CORRECTED'; end
    mm=0; nn=0;
    for k=1:numel(lgs)
        mm = mm + w(k)*S.(sprintf('m_%s',lgs{k}));
        nn = nn + w(k)*S.(sprintf('n_%s',lgs{k}));
    end
    fprintf('   %s  Sum w_j*m_j = %.6f  (target w_qn_nm_exag 0.583000, s_m = %.6f)\n', nm, mm, 0.583/mm);
    fprintf('   %s  Sum w_j*n_j = %.6f  (target w_qn_nmk     0.184900, s_n = %.6f)\n', nm, nn, 0.1849/nn);
end

% ---------- gross-value shares ----------
fprintf('\n=== D. GROSS-VALUE SHARES (weights the split identities use) ===\n');
gsh = @(c5,c3,keep) (sum(sel(f5m(c5),keep)) + sum(sel(f3m(c3),keep))) / (sum(f5m(c5)) + sum(f3m(c3)));
fprintf('   s_xres_val : old %.6f  new %.6f\n', sum(sel(f2m(COL_X),mining_p))/sum(f2m(COL_X)), gsh(COL_X,COL_X,mining_p));
fprintf('   s_xag_val  : old %.6f  new %.6f\n', sum(sel(f2m(COL_X),agri_p))/sum(f2m(COL_X)),  gsh(COL_X,COL_X,agri_p));
fprintf('   s_crent_val: old %.6f  new %.6f\n', sum(sel(f2m(COL_C),dwell_p))/sum(f2m(COL_C)), gsh(COL_C,COL_C,dwell_p));
fprintf('   s_ih_val   : old %.6f  new %.6f\n', sum(sel(f2m(COL_I),find(codes==3001)))/sum(f2m(COL_I)), gsh(COL_I,COL_I,find(codes==3001)));
fprintf('   s_gi_val   : old %.6f  new %.6f\n', sum(f2m(COL_I(3)))/sum(f2m(COL_I)), (sum(f5m(COL_I(3)))+sum(f3m(COL_I(3))))/(sum(f5m(COL_I))+sum(f3m(COL_I))));

% ---------- VA shares and eta_xm ----------
fprintf('\n=== E. VA SHARES (unchanged -- these come from the V1 row, not the bridge) ===\n');
tot=sum(v5);
fprintf('   w_qn_m   %.6f   w_qn_ag %.6f   w_qn_nmk %.6f\n', sum(v5(mining_p))/tot, sum(v5(agri_p))/tot, ...
        (sum(v5(pub_p))+sum(v5(dwell_p)))/tot);
fprintf('   pubserv_share %.6f\n', sum(v5(pub_p))/tot);
xexp_old = sum(sel(f2m(COL_X),mining_p)); xexp_new = sum(sel(f5m(COL_X),mining_p))+sum(sel(f3m(COL_X),mining_p));
fprintf('   eta_xm   old %.6f  new %.6f (mining exports / mining VA)\n', xexp_old/sum(v5(mining_p)), xexp_new/sum(v5(mining_p)));
fprintf('   w_x_res  old %.6f  new %.6f\n', xexp_old/sum(f2m(COL_X)), xexp_new/(sum(f5m(COL_X))+sum(f3m(COL_X))));

% ---------- closure diagnostic on the corrected basis ----------
fdom = f5m(COL_C)+f5m(COL_I)+f5m(COL_G)+f5m(COL_INV)+f5m(COL_X);
fprintf('\n=== F. LEONTIEF CLOSURE DIAGNOSTIC, corrected basis ===\n');
fprintf('   sum(B*f)/GVA        = %.9f  [1 required]\n', sum(B*fdom)/sum(v5));
fprintf('   sum(L*f)/sum(x)     = %.9f  [1 required]\n', sum(L*fdom)/sum(x5));
fprintf('   sum|L*f - x|/sum(x) = %.9f  [0 required]\n', sum(abs(L*fdom-x5))/sum(x5));

function y = sel(v, idx), y = v(idx); end
function y = num_(v)
    if isnumeric(v)&&isscalar(v)&&~ismissing(v), y=double(v);
    elseif islogical(v)&&isscalar(v), y=double(v);
    else, y=0.0; end
end
