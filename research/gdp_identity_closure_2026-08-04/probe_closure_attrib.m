% probe_closure_attrib.m -- where does the s_m closure gap ACTUALLY come from?
%
% On the CORRECTED bridge (which closes to 6e-9), the closure sum is an EXACT identity when the
% legs partition final demand and the weights are the I-O's own spend shares:
%       Sum_k (spend_k / GVA) * content_k  ==  market VA / GVA   exactly.
% So every unit of the model's Sum_j w_j*m_j - w_qn_nm gap is attributable, term by term, to
%   (1) the model's expenditure WEIGHTS w_j differing from the I-O spend shares,
%   (2) the model's LEG CARVE differing from a partition (e.g. m_ib applied to w_ib while m_ib is
%       the content of ALL GFCF, residential and general-government included),
%   (3) inventories being omitted from the leg list entirely,
%   (4) chain-volume vs nominal basis for the VA share target.

XLSX = '/Users/davidstephan/Documents/AUSPAC/data/io_tables_australia.xlsx';
N = 115;
COL_C=118; COL_G=119; COL_I=[120 121 122]; COL_INV=123; COL_X=124;

t2=readcell(XLSX,'Sheet','Table 2'); t3=readcell(XLSX,'Sheet','Table 3');
t5=readcell(XLSX,'Sheet','Table 5'); wsc=readcell(XLSX,'Sheet','code');
codes=zeros(1,N); for i=1:N, codes(i)=round(num_(wsc{i,1})); end
Z5=zeros(N,N); for r=1:N, for c=1:N, Z5(r,c)=num_(t5{r+1,c+1}); end, end
x5=zeros(N,1); for c=1:N, x5(c)=num_(t5{127,c+1}); end
v5=zeros(N,1); for c=1:N, v5(c)=num_(t5{129,c+1}); end
L=inv(eye(N)-Z5*diag(1./x5)); B=diag(v5./x5)*L;

f5=@(c) arrayfun(@(i) num_(t5{i+1,c}),(1:N)');
f5m=@(cs) sum(cell2mat(arrayfun(@(c) f5(c),cs(:)','UniformOutput',false)),2);
f3=@(c) arrayfun(@(i) num_(t3{i+1,c}),(1:N)');
f3m=@(cs) sum(cell2mat(arrayfun(@(c) f3(c),cs(:)','UniformOutput',false)),2);

MINING=[601 701 801 802 901 1001]; AGRI=[101 102 103 201 301 401 501];
NONMKT=[7501 7601 7701 8010 8110 8210 8401 8601 6700 6701];
PUBSRV=[7501 7601 7701 8010 8110 8210 8401 8601];
pos=@(cs) arrayfun(@(c) find(codes==c,1),cs);
mining_p=pos(MINING); agri_p=pos(AGRI); pub_p=pos(PUBSRV);
dwell_p=pos(setdiff(NONMKT,PUBSRV,'stable'));
market_p=setdiff(1:N,[mining_p agri_p pub_p dwell_p]);
resid_i = find(codes==3001);

GVA = sum(v5);
mktVA = sum(v5(market_p)); nmkVA = sum(v5(pub_p));
fprintf('GVA = %.1f ; market-ex-ag VA share = %.6f ; pubserv VA share = %.6f\n', ...
        GVA, mktVA/GVA, nmkVA/GVA);

% ---- a TRUE PARTITION of final demand into the model's six legs + inventories ----
% ih  = industry 3001 (residential building) sold into GFCF, all three institutional columns
% gi  = general-government GFCF column, EXCLUDING its 3001 row (which is already in ih)
% ib  = the GFCF remainder
zero_out = @(v, idx) setfield_(v, idx, 0);
fI_all_d = f5m(COL_I);  fI_all_i = f3m(COL_I);
fI_gi_d  = f5(COL_I(3)); fI_gi_i  = f3(COL_I(3));

d_ih = zeros(N,1); d_ih(resid_i) = fI_all_d(resid_i);
i_ih = zeros(N,1); i_ih(resid_i) = fI_all_i(resid_i);
d_gi = fI_gi_d;  d_gi(resid_i) = 0;
i_gi = fI_gi_i;  i_gi(resid_i) = 0;
d_ib = fI_all_d - d_ih - d_gi;
i_ib = fI_all_i - i_ih - i_gi;

legs = { 'c',  f5m(COL_C),  f3m(COL_C)
         'ib', d_ib,        i_ib
         'ih', d_ih,        i_ih
         'gc', f5m(COL_G),  f3m(COL_G)
         'gi', d_gi,        i_gi
         'x',  f5m(COL_X),  f3m(COL_X)
         'inv',f5m(COL_INV),f3m(COL_INV) };

nl = size(legs,1);
spend = zeros(nl,1); mcon = zeros(nl,1); ncon = zeros(nl,1);
for k=1:nl
    dd = legs{k,2}; ii = legs{k,3};
    spend(k) = sum(dd) + sum(ii);
    iv = B*dd;
    mcon(k) = sum(iv(market_p))/spend(k);
    ncon(k) = sum(iv(pub_p))/spend(k);
end
totFD = sum(spend);
sh = spend/GVA;

fprintf('\n=== EXACT PARTITION (corrected bridge) ===\n');
fprintf('%-5s %12s %10s %10s %10s %10s\n','leg','spend','sh_of_GVA','model w_j','m_k','n_k');
wmod = [0.55 0.13 0.06 0.20 0.04 0.25 0.00];
for k=1:nl
    fprintf('%-5s %12.1f %10.6f %10.4f %10.6f %10.6f\n', legs{k,1}, spend(k), sh(k), wmod(k), mcon(k), ncon(k));
end
fprintf('%-5s %12.1f %10.6f %10.4f\n','TOTAL',totFD, totFD/GVA, sum(wmod));

fprintf('\n-- the identity check: Sum_k sh_k*m_k must equal market VA / GVA EXACTLY --\n');
fprintf('   Sum_k sh_k*m_k = %.9f   market VA/GVA = %.9f   diff %.3e\n', sh'*mcon, mktVA/GVA, sh'*mcon - mktVA/GVA);
fprintf('   Sum_k sh_k*n_k = %.9f   pubserv VA/GVA= %.9f   diff %.3e\n', sh'*ncon, nmkVA/GVA, sh'*ncon - nmkVA/GVA);

fprintf('\n=== ATTRIBUTION: I-O weights -> model weights, leg by leg ===\n');
fprintf('%-5s %10s %10s %10s %12s %12s\n','leg','sh_IO','w_model','delta_w','delta*m_k','cum');
cum = mktVA/GVA;
fprintf('   start (I-O weights, exact partition)          Sum = %.6f\n', cum);
for k=1:nl
    dw = wmod(k)-sh(k);
    cum = cum + dw*mcon(k);
    fprintf('%-5s %10.6f %10.6f %+10.6f %+12.6f %12.6f\n', legs{k,1}, sh(k), wmod(k), dw, dw*mcon(k), cum);
end
fprintf('   => Sum_j w_j*m_j (exact-partition legs, model weights) = %.6f\n', cum);
fprintf('   target w_qn_nm_exag (chain volume) = 0.583000 ; nominal I-O = %.6f\n', mktVA/GVA);
fprintf('   RESIDUAL vs chain-volume target = %+.6f (%.2f%%)\n', cum-0.583, 100*(cum-0.583)/0.583);

fprintf('\n=== THE LEG-CARVE DEFECT: what the model actually multiplies ===\n');
% the model applies m_ib (content of ALL GFCF) to w_ib, m_ih_io to w_ih, m_gi_io to w_gi
m_ib_allGFCF = sum(B*fI_all_d); m_ib_allGFCF = sum(subsel(B*fI_all_d,market_p))/(sum(fI_all_d)+sum(fI_all_i));
m_ib_carved  = mcon(2);
fprintf('   m_ib as EMITTED (content of ALL GFCF incl. residential + govt) = %.6f\n', m_ib_allGFCF);
fprintf('   m_ib as the PARTITION requires (GFCF ex-residential ex-govt)   = %.6f\n', m_ib_carved);
fprintf('   difference %+0.6f  x w_ib 0.13 = %+.6f on the closure sum\n', ...
        m_ib_allGFCF-m_ib_carved, 0.13*(m_ib_allGFCF-m_ib_carved));

fprintf('\n=== VA-SHARE BASIS: nominal I-O vs the model chain-volume pins ===\n');
fprintf('   market-ex-ag: I-O nominal %.6f   model chain-volume 0.583000   gap %+.6f (%.2f%%)\n', ...
        mktVA/GVA, mktVA/GVA-0.583, 100*(mktVA/GVA-0.583)/0.583);
fprintf('   pubserv     : I-O nominal %.6f   model chain-volume 0.184900   gap %+.6f (%.2f%%)\n', ...
        nmkVA/GVA, nmkVA/GVA-0.1849, 100*(nmkVA/GVA-0.1849)/0.1849);

function v = setfield_(v, idx, val), v(idx)=val; end
function y = subsel(v,i), y=v(i); end
function y = num_(v)
    if isnumeric(v)&&isscalar(v)&&~ismissing(v), y=double(v);
    elseif islogical(v)&&isscalar(v), y=double(v); else, y=0.0; end
end
