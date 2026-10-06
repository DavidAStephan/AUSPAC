% test_xoth_substitution.m — the W1 gate (wedge endgame, register §1.-20).
%
% THE FALSIFIABLE CLAIM: "an increase in processed/non-resource goods exports draws
% mining inputs away from the raw resource-export margin within the quarter"
% (the xoth mining content, mn_xoth = 0.0597/$, is supplied from the same fixed
% mining output pool as raw shipments — the chi_xdd displacement logic extended to
% the export-embedded absorption channel).
%
% HARD-BOUND ARITHMETIC: conditional on mining production, full I-O displacement
% predicts d ln x_res / d ln x_oth = −(mn_xoth·Xoth)/(mn_xres·Xres)
%   = −0.059702·(0.443703/0.515788)/0.735062 ≈ −0.070.
% The bound is SMALL — the test is expected to be UNIDENTIFIED (se >> 0.07), in
% which case the standing internal-consistency ruling (calibrate-where-unidentified,
% the chi_xdd precedent) applies. A significant WRONG-SIGN estimate would kill it.
%
% Data: BoP goods-export CVM (data/abs_bop_goods_exports_cvm.csv, Original -> dln4):
%   x_res  = items 1400+1450+1500 ; x_oth = 1000 − x_res − 1100 (includes metals,
%   gold, manufactures — the processed-mining margin is exactly what belongs here).
%   Mining GVA A2716163R SA. dln4 + NW(4).

function test_xoth_substitution()
here = fileparts(mfilename('fullpath'));
root = fullfile(here, '..', '..', '..', '..');
T = readtable(fullfile(root,'data','abs_bop_goods_exports_cvm.csv'));
get = @(it) containers.Map( ...
    cellfun(@(s) lower(['y' strrep(char(s),'-Q','q')]), T.TIME_PERIOD(T.DATA_ITEM==it), 'UniformOutput', false), ...
    num2cell(T.OBS_VALUE(T.DATA_ITEM==it)));
tot = get(1000); rur = get(1100); r1 = get(1400); r2 = get(1450); r3 = get(1500);

rg   = readcell(fullfile(root,'data','abs_rba','abs_5206_industry_gva.xlsx'), 'Sheet','Data1');
idsg = string(rg(10,:)); typesg = string(rg(3,:));
cg = find(idsg == "A2716163R", 1);
assert(~isempty(cg) && strcmpi(typesg(cg),'Seasonally Adjusted'), 'mining GVA missing/not SA');
qd = rg(11:end,1); QM = cell2mat(rg(11:end, cg));
kg = cell(numel(qd),1);
for i = 1:numel(qd)
    dt = qd{i}; if ~isa(dt,'datetime'), dt = datetime(dt); end
    kg{i} = sprintf('y%dq%d', year(dt), ceil(month(dt)/3));
end

common = sort(intersect(intersect(keys(tot), keys(rur)), kg));
n = numel(common);
XR = nan(n,1); XO = nan(n,1); Q = nan(n,1);
for t = 1:n
    k = common{t};
    XR(t) = r1(k) + r2(k) + r3(k);
    XO(t) = tot(k) - XR(t) - rur(k);
    Q(t)  = QM(strcmp(kg, k));
end
% chronological sort (keys sort lexically OK for y19xx..y20xx? 'y1988q1' < 'y2025q4' lexically yes, but q ordering within year OK)
[~,ix] = sort(cellfun(@(k) sscanf(k,'y%dq%d')'*[4;1], common)); XR=XR(ix); XO=XO(ix); Q=Q(ix);
fprintf('n=%d\n', n);

lx = log(XR); lo = log(XO); lq = log(Q);
d4 = @(z) z(5:end) - z(1:end-4);
dlx = d4(lx); dlo = d4(lo); dlq = d4(lq);
ec4 = lx(1:end-4) - lq(1:end-4);

L = {};
L{end+1} = 'W1 gate: xoth -> xres substitution (wedge endgame)';
L{end+1} = 'prediction: HARD I-O displacement be_oth = -0.070 | current model 0. dln4 + NW(4).';
[b,tb,R2,N] = nw_ols(dlx, [dlq, dlo, ec4]);
L{end+1} = sprintf('(1) dln4_xres = a + by*dln4_Qm + bo*dln4_xoth + g*EC(-4)');
L{end+1} = sprintf('    by=%+.4f (t=%+.2f)  bo=%+.4f (t=%+.2f)  g=%+.4f (t=%+.2f)  R2=%.3f N=%d', ...
    b(2), tb(2), b(3), tb(3), b(4), tb(4), R2, N);
[b2,tb2,R22,N2] = nw_ols(dlx, [dlq, dlo]);
L{end+1} = sprintf('(2) no EC:  by=%+.4f (t=%+.2f)  bo=%+.4f (t=%+.2f)  R2=%.3f N=%d', ...
    b2(2), tb2(2), b2(3), tb2(3), R22, N2);
L{end+1} = sprintf('VERDICT INPUTS: bo=%+.4f (se %.4f); hard bound -0.070; 0 and bound %s within 1 se', ...
    b(3), abs(b(3)/tb(3)), tern(abs(b(3))+abs(b(3)/tb(3)) > 0.07 && abs(b(3)) - abs(b(3)/tb(3)) < 0.07, 'BOTH','NOT both'));
txt = strjoin(L, newline);
fid = fopen(fullfile(here,'results_xoth_substitution.txt'),'w'); fprintf(fid,'%s\n',txt); fclose(fid);
disp(txt);
end

function [b, tstat, R2, N] = nw_ols(y, X)
Z = [ones(size(y)) X];
keep = all(isfinite([y Z]),2); y = y(keep); Z = Z(keep,:);
N = numel(y); b = Z\y; e = y - Z*b;
R2 = 1 - sum(e.^2)/sum((y-mean(y)).^2);
L = 4; S = (Z .* e)' * (Z .* e);
for l = 1:L
    G = (Z(1+l:end,:) .* e(1+l:end))' * (Z(1:end-l,:) .* e(1:end-l));
    S = S + (1 - l/(L+1)) * (G + G');
end
XX = inv(Z'*Z); Vb = XX * S * XX;
tstat = b ./ sqrt(diag(Vb));
end
function s = tern(c,a,b), if c, s = a; else, s = b; end, end
