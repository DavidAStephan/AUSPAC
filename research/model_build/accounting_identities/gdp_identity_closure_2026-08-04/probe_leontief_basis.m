% probe_leontief_basis.m -- PHASE 1 step 2, decisive.
%
% Hypothesis from step 1 (the workbook's own `table` contents sheet):
%   Table 2 = "Input by industry and final use category and Australian production and imports
%              by PRODUCT GROUP"          -> product-axis USE table, imports INCLUDED
%   Table 5 = "Industry by industry flow table (DIRECT allocation of imports)"
%   Table 6 = "Direct requirement coefficients (direct allocation of imports)"
%   Table 7 = "Total requirement coefficients (direct allocation of imports)"   <- what the bridge uses
%   Table 8/9/10 = the same three on INDIRECT allocation
% So Table 7 is the Leontief inverse of TABLE 5's industry-by-industry system, and
% build_io_bridge.m applies it to TABLE 2's product-axis, imports-inclusive final demand,
% and divides by TABLE 2's product total-use vector.
%
% TEST: build A_own = Z5*diag(1/x5), L_own = inv(I-A5) from Table 5's own flows and compare
% cell by cell against Table7/100.  Decisive either way.

XLSX = '/Users/davidstephan/Documents/AUSPAC/data/io_tables_australia.xlsx';
N = 115;
COL_INTERMED = 117; COL_C = 118; COL_G = 119; COL_I = [120 121 122];
COL_INV = 123; COL_X = 124; COL_TFD = 125; COL_TOTUSE = 126;

t2 = readcell(XLSX, 'Sheet', 'Table 2');
t5 = readcell(XLSX, 'Sheet', 'Table 5');
t7 = readcell(XLSX, 'Sheet', 'Table 7');
t8 = readcell(XLSX, 'Sheet', 'Table 8');
t17 = readcell(XLSX, 'Sheet', 'Table 17');
wsc = readcell(XLSX, 'Sheet', 'code');

codes = zeros(1, N);
for i = 1:N, codes(i) = round(num_(wsc{i,1})); end

fprintf('==================================================================\n');
fprintf(' PHASE 1 step 2 -- is Table 7 the inverse of Table 5?\n');
fprintf('==================================================================\n');

% ---------- Table 5: industry x industry, direct allocation ----------
Z5 = zeros(N,N);
for r = 1:N, for c = 1:N, Z5(r,c) = num_(t5{r+1, c+1}); end, end
x5 = zeros(N,1);   % column totals = industry gross output (Table 5 row 127)
for c = 1:N, x5(c) = num_(t5{127, c+1}); end
v5 = zeros(N,1);   % V1 GVA basic prices by industry (Table 5 row 129)
for c = 1:N, v5(c) = num_(t5{129, c+1}); end
p6_5 = zeros(N,1); % imports as a primary input (Table 5 row 125, P6)
for c = 1:N, p6_5(c) = num_(t5{125, c+1}); end
t1_5 = zeros(N,1); % total intermediate (Table 5 row 118, T1)
for c = 1:N, t1_5(c) = num_(t5{118, c+1}); end

fprintf('\n-- Table 5 internal accounting --\n');
fprintf('   max|colsum(Z5) - T1row|/x       = %.3e\n', max(abs(sum(Z5,1)' - t1_5)./max(x5,1)));
% final-use columns on the Table 5 (industry) axis
f5 = @(col) arrayfun(@(i) num_(t5{i+1, col}), (1:N)');
f5m = @(cols) sum(cell2mat(arrayfun(@(c) f5(c), cols(:)', 'UniformOutput', false)), 2);
fd5_tot = f5(COL_C) + f5m(COL_I) + f5(COL_G) + f5(COL_INV) + f5(COL_X);
rowsum5 = sum(Z5,2) + fd5_tot;
fprintf('   max|rowsum(Z5)+FD - x|/x        = %.3e   (row balance: output = int use + final use)\n', ...
        max(abs(rowsum5 - x5)./max(x5,1)));
fprintf('   sum(FD5) = %.1f ; sum(x5) = %.1f ; sum(v5) = %.1f\n', sum(fd5_tot), sum(x5), sum(v5));

% ---------- the two Leontief inverses ----------
A5 = Z5 * diag(1./x5);
L_own = inv(eye(N) - A5);

L7 = zeros(N,N);
for r = 1:N, for c = 1:N, L7(r,c) = num_(t7{r+1, c+1}); end, end
L7 = L7 / 100;

d = L_own - L7;
fprintf('\n-- Table7/100 vs inv(I - Z5*diag(1/x5)) --\n');
fprintf('   max |L_own - L7|                = %.6e\n', max(abs(d(:))));
fprintf('   mean|L_own - L7|                = %.6e\n', mean(abs(d(:))));
fprintf('   max relative diff (|L7|>1e-4)   = %.6e\n', max(abs(d(abs(L7)>1e-4))./abs(L7(abs(L7)>1e-4))));
fprintf('   corr(L_own(:), L7(:))           = %.10f\n', corr(L_own(:), L7(:)));
fprintf('   sum(L_own(:)) = %.4f  sum(L7(:)) = %.4f\n', sum(L_own(:)), sum(L7(:)));

% closure of each inverse against Table 5's own final demand
fprintf('\n-- CLOSURE on Table 5''s own axis (L*f must return x) --\n');
for k = 1:2
    if k==1, LL = L_own; nm = 'L_own  '; else, LL = L7; nm = 'Table7 '; end
    xh = LL * fd5_tot;
    fprintf('   %s : sum(L*f)/sum(x) = %.6f   sum|L*f-x|/sum(x) = %.6f\n', ...
            nm, sum(xh)/sum(x5), sum(abs(xh - x5))/sum(x5));
end

% ---------- reproduce the CURRENT (Table 2) construction for contrast ----------
x2 = zeros(N,1);  for i=1:N, x2(i) = num_(t2{i+1, COL_TOTUSE}); end
va_row = 0; for i=1:size(t2,1)
    vv = t2{i,1}; if (ischar(vv)||isstring(vv)) && strcmp(strtrim(char(vv)),'V1'), va_row = i; break; end
end
v2 = zeros(N,1);  for c=1:N, v2(c) = num_(t2{va_row, c+1}); end
f2 = @(col) arrayfun(@(i) num_(t2{i+1, col}), (1:N)');
f2m = @(cols) sum(cell2mat(arrayfun(@(c) f2(c), cols(:)', 'UniformOutput', false)), 2);
fd2_tot = f2(COL_C) + f2m(COL_I) + f2(COL_G) + f2(COL_INV) + f2(COL_X);

fprintf('\n-- the CURRENT build_io_bridge basis (Table 2 f, Table 2 total-use x, Table 7 L) --\n');
fprintf('   sum(fd2)=%.1f  sum(x2)=%.1f  sum(v2)=%.1f\n', sum(fd2_tot), sum(x2), sum(v2));
fprintf('   sum(L7*fd2)/sum(x2)             = %.6f\n', sum(L7*fd2_tot)/sum(x2));
Vh_cur = diag(v2 ./ max(x2, eps));
fprintf('   sum(Vhat_cur*L7*fd2)/sum(v2)    = %.6f   <-- the 1.020185 in the report\n', ...
        sum(Vh_cur*L7*fd2_tot)/sum(v2));

% ---------- the CORRECTED bridge on Table 5's axis ----------
Vh_own = diag(v5 ./ x5);
B_own  = Vh_own * L_own;
B_t7   = Vh_own * L7;
fprintf('\n-- the CORRECTED bridge (Table 5 f, Table 5 industry gross output x, V1/x by industry) --\n');
fprintf('   sum(B_own*fd5)/sum(v5)          = %.9f   [1 required]\n', sum(B_own*fd5_tot)/sum(v5));
fprintf('   sum(B_t7 *fd5)/sum(v5)          = %.9f   [1 required, using Table 7 as published]\n', sum(B_t7*fd5_tot)/sum(v5));
fprintf('   sum|B_own*fd5 - v5|/sum(v5)     = %.9f   [0 required, PRODUCT-BY-PRODUCT]\n', ...
        sum(abs(B_own*fd5_tot - v5))/sum(v5));
fprintf('   sum|L_own*fd5 - x5|/sum(x5)     = %.9f   [0 required, PRODUCT-BY-PRODUCT]\n', ...
        sum(abs(L_own*fd5_tot - x5))/sum(x5));

% ---------- independent falsifier: Table 17 primary-input content ----------
% Table 17 = "Primary input content (total requirements) per $100 of final use by industry".
% Row i, col P6 = IMPORT content per $100 of final use of industry i's output; P1..P4 sum with
% P6 to 100. So the domestic-VA content of a dollar of final demand for industry i is
% (P1+P2+P4)/100 at basic prices (P3 = taxes on products is outside basic-price GVA).
T17 = zeros(N,5);
for r = 1:N, for c = 1:5, T17(r,c) = num_(t17{r+1, c+1}); end, end   % P1 P2 P3 P4 P6
va17 = (T17(:,1) + T17(:,2) + T17(:,4)) / 100;    % basic-price GVA content per $1 final use
imp17 = T17(:,5) / 100;
% same object out of the corrected bridge: column sums of B_own = VA content per $ of final
% demand for industry j's output
va_own = sum(B_own, 1)';
va_t7  = sum(B_t7, 1)';
va_cur = sum(Vh_cur * L7, 1)';
fprintf('\n-- FALSIFIER: Table 17''s own primary-input content vs the bridge''s column sums --\n');
fprintf('   (Table 17 is a published total-requirements object; it needs no reconstruction)\n');
fprintf('   max|colsum(B_own) - (P1+P2+P4)/100| = %.6e   mean %.6e\n', ...
        max(abs(va_own - va17)), mean(abs(va_own - va17)));
fprintf('   max|colsum(B_t7 ) - (P1+P2+P4)/100| = %.6e   mean %.6e\n', ...
        max(abs(va_t7 - va17)), mean(abs(va_t7 - va17)));
fprintf('   max|colsum(B_cur) - (P1+P2+P4)/100| = %.6e   mean %.6e   <-- current basis\n', ...
        max(abs(va_cur - va17)), mean(abs(va_cur - va17)));
fprintf('   economy-wide: sum(v5)/sum(fd5) = %.6f ; Table 17 row117 (P1+P2+P4)/100 = %.6f\n', ...
        sum(v5)/sum(fd5_tot), (num_(t17{117,2})+num_(t17{117,3})+num_(t17{117,5}))/100);

% ---------- what moves: the headline model coefficients, old basis vs new ----------
MINING = [601 701 801 802 901 1001];
AGRI   = [101 102 103 201 301 401 501];
NONMKT = [7501 7601 7701 8010 8110 8210 8401 8601 6700 6701];
PUBSRV = [7501 7601 7701 8010 8110 8210 8401 8601];
pos = @(cs) arrayfun(@(c) find(codes==c,1), cs);
mining_p = pos(MINING); agri_p = pos(AGRI); pub_p = pos(PUBSRV);
dwell_p  = pos(setdiff(NONMKT, PUBSRV, 'stable'));
market_p = setdiff(1:N, [mining_p agri_p pub_p dwell_p]);
grp = {mining_p, agri_p, pub_p, dwell_p, market_p};
gnm = {'mn','ag','n','dw','m'};

function r = content(B, f, g)
    iv = B*f; r = sum(iv(g))/sum(f);
end

fprintf('\n-- CONTENT COEFFICIENTS: current basis vs corrected basis --\n');
fprintf('%-8s %-6s %10s %10s %10s\n','column','sector','CURRENT','CORRECTED','diff');
cols2 = {COL_C, COL_I, COL_G, COL_X};
cnm   = {'c','ib','g','x'};
Bcur = Vh_cur * L7;
for ci = 1:numel(cols2)
    fcur = f2m(cols2{ci}); fnew = f5m(cols2{ci});
    tot_c = 0; tot_n = 0;
    for si = 1:5
        a = content(Bcur, fcur, grp{si});
        b = content(B_own, fnew, grp{si});
        tot_c = tot_c + a; tot_n = tot_n + b;
        fprintf('%-8s %-6s %10.6f %10.6f %+10.6f\n', cnm{ci}, gnm{si}, a, b, b-a);
    end
    fprintf('%-8s %-6s %10.6f %10.6f %+10.6f\n', cnm{ci}, 'LEAK', 1-tot_c, 1-tot_n, (1-tot_n)-(1-tot_c));
end

% closure sums the .mod cares about, at model weights
w = struct('c',0.55,'ib',0.13,'ih',0.06,'gc',0.20,'gi',0.04,'x',0.25);
fprintf('\n-- s_m / s_n closure sums (model chain-volume weights, RAW contents) --\n');
for basis = 1:2
    if basis==1, BB = Bcur; ff = f2m; nm='CURRENT  '; else, BB = B_own; ff = f5m; nm='CORRECTED'; end
    mm = 0; nn = 0;
    legs = {COL_C, COL_I, COL_I, COL_G, COL_I, COL_X};
    ws   = [w.c w.ib w.ih w.gc w.gi w.x];
    for k = 1:numel(legs)
        fk = ff(legs{k});
        mm = mm + ws(k)*content(BB, fk, market_p);
        nn = nn + ws(k)*content(BB, fk, pub_p);
    end
    fprintf('   %s  Sum_j w_j*m_j = %.6f  (target 0.583000)   Sum_j w_j*n_j = %.6f\n', nm, mm, nn);
end

function y = num_(v)
    if isnumeric(v) && isscalar(v) && ~ismissing(v), y = double(v);
    elseif islogical(v) && isscalar(v), y = double(v);
    else, y = 0.0; end
end
