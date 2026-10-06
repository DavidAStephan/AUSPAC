%% x2_saving_and_propH.m -- two data-side follow-ups (2026-08-09)
%
% X5 (item 2b) -- CONFRONT the s_H_gap identity weights with the measured ABS
%   household saving ratio. XM-C1/C2 made w_sav_L/T/P load-bearing in two new
%   places: yh_inc_agg (which FOUR c_hat legs now net against) and the C2
%   transfer scaling w_sav_T/w_sav_L. They have never been checked against the
%   thing the identity claims to reproduce.
%     model:  s_H_gap = w_sav_L*wt_H + w_sav_T*tr_H + w_sav_P*prop_H
%                       - c_share_sav*ln_c_level
%     data :  saving ratio = 1 - C_nominal / GDI, gap = HP(1600) deviation
%   Built entirely from the ABS 5206 Household Income Account series that
%   estimate_sfc_saving_lite.m already uses -- no new data path.
%
% X6 (item 4c) -- ECB-MC's household GOS leg for prop_H.
%   ecb-mc.pdf eq.54:  GOS_t / YN_t = a + b1*(KH_t * IHD_t)/YN_t + b2*(HPI_t/P^c_t)
%   i.e. household gross operating surplus (imputed rents) grows with the housing
%   STOCK as well as with relative house prices. AUSPAC's prop_H_real_gap reads
%   ph_gap (prices) and rates but NO stock. Test whether a dwelling-capital-stock
%   gap enters the AU property-income gap, and with what sign.
%
% Evidence only. Nothing written back to the model.

clear; clc;
here = fileparts(mfilename('fullpath'));
root = fileparts(fileparts(fileparts(fileparts(here))));
addpath(fullfile(root,'data'));
addpath(fullfile(root,'data','pac_blocks','matlab_io'));
out = fullfile(here,'results_x2_saving_and_propH.txt');
fid = fopen(out,'w');
say = @(varargin) both_write(fid, varargin{:});

say('x2_saving_and_propH -- %s', datestr(now));
say('=====================================================================');

%% ===================== X5: saving identity ================================
say('');
say('X5 -- w_sav_L/T/P and c_share_sav against the measured ABS saving ratio');
say('---------------------------------------------------------------------');

% ABS 5206 Household Income Account, all SA (the 2026-07-10 SA-consistency vintage)
[dL1,L1] = get_series('A2302915V');   % compensation of employees
[dL2,L2] = get_series('A2302914T');   % gross mixed income
[dT ,Tr] = get_series('A2302924W');   % total secondary income receivable  (transfers)
[dP ,Pr] = get_series('A2302916W');   % total property income receivable
[dD ,Di] = get_series('A2302939L');   % GROSS DISPOSABLE INCOME
[dpc,pC] = get_series('A2303940R');   % HH FCE implicit price deflator
[dCv,Cv] = get_series('abs_5206_87'); % HH FCE chain volume

K = @(d) year(d)*4 + quarter(d);
keys = intersect(intersect(intersect(K(dL1),K(dL2)), intersect(K(dT),K(dP))), ...
                 intersect(intersect(K(dD),K(dpc)), K(dCv)));
pick = @(d,v) v(arrayfun(@(k) find(K(d)==k,1), keys));
L1c=pick(dL1,L1); L2c=pick(dL2,L2); Trc=pick(dT,Tr); Prc=pick(dP,Pr);
Dic=pick(dD,Di); pCc=pick(dpc,pC); Cvc=pick(dCv,Cv);
ok = ~any(isnan([L1c L2c Trc Prc Dic pCc Cvc]),2);
L1c=L1c(ok);L2c=L2c(ok);Trc=Trc(ok);Prc=Prc(ok);Dic=Dic(ok);pCc=pCc(ok);Cvc=Cvc(ok);
kk = keys(ok);
lab = L1c + L2c;
Cn  = Cvc .* (pCc/100);

wL = mean(lab./Dic); wT = mean(Trc./Dic); wP = mean(Prc./Dic); cs = mean(Cn./Dic);
say('  n = %d quarters, %d Q%d .. %d Q%d', numel(kk), floor(kk(1)/4), mod(kk(1),4)+1, floor(kk(end)/4), mod(kk(end),4)+1);
say('');
say('  (a) WEIGHT RE-DERIVATION  (live .mod value in brackets)');
say('      w_sav_L  = %.4f   [0.896]   dev %+.4f', wL, wL-0.896);
say('      w_sav_T  = %.4f   [0.154]   dev %+.4f', wT, wT-0.154);
say('      w_sav_P  = %.4f   [0.132]   dev %+.4f', wP, wP-0.132);
say('      c_share_sav = %.4f [0.826]  dev %+.4f', cs, cs-0.826);
say('      C2 scaling ratio  w_sav_T/w_sav_L = %.4f   [live %.4f]', wT/wL, 0.154/0.896);

% the identity, in LOG-DEVIATION space, exactly as the model writes it
lgap = @(x) 100*(log(x) - hp_tr(log(x),1600));
wt_g = lgap(lab./pCc); tr_g = lgap(Trc./pCc); pr_g = lgap(Prc./pCc); c_g = lgap(Cvc);
sH_model = wL*wt_g + wT*tr_g + wP*pr_g - cs*c_g;      % model s_H_gap analogue, pp

sav_ratio = 1 - Cn./Dic;
sav_gap   = 100*(sav_ratio - hp_tr(sav_ratio,1600));  % measured saving-ratio gap, pp

v = ~isnan(sH_model) & ~isnan(sav_gap);
r  = corr(sH_model(v), sav_gap(v));
b  = [ones(sum(v),1) sH_model(v)] \ sav_gap(v);
sd_m = std(sH_model(v)); sd_d = std(sav_gap(v));
say('');
say('  (b) IDENTITY CONFRONTATION  (does the linearised identity track the data?)');
say('      corr(model s_H_gap, measured saving-ratio gap) = %+.4f', r);
say('      regression  data = a + b*model :  b = %+.4f  (a = %+.4f)', b(2), b(1));
say('      sd(model) = %.4f pp    sd(data) = %.4f pp    ratio = %.3f', sd_m, sd_d, sd_m/sd_d);
say('      NOTE this is a SIGN/COMOVEMENT check, not a second-moment yardstick');
say('      (std-matching is retired as an accept/reject criterion -- register ruling).');

% AR(1) of the measured gap -- the stationarity precondition for feeding fwstock
g = sav_gap(v); rho = g(1:end-1)\g(2:end);
say('      AR(1) of the measured saving-ratio gap = %.4f  (stationarity precondition)', rho);

%% ===================== X6: prop_H dwelling-stock leg ======================
say('');
say('X6 -- ECB-MC eq.54 household-GOS dwelling-STOCK leg for prop_H');
say('---------------------------------------------------------------------');
say('  AUSPAC prop_H_real_gap reads ph_gap + rates + pcom; NO housing stock.');
say('  ECB-MC models household GOS (imputed rents) on the nominal housing stock.');

stock_ok = true;
try
    [dK,Kd] = get_series('k_dwellings_chain');   % if a quarterly dwelling stock exists
catch
    stock_ok = false;
end
if ~stock_ok
    % fall back: cumulate real dwelling investment into a perpetual-inventory stock,
    % the same construction dln_k_dw uses in the model (delta_h + g_y/100 loading).
    try
        [dIH,IH] = get_series('A2716193C');      % dwellings GFCF, chain volume
        src = 'A2716193C (dwellings GFCF chain volume), PIM-cumulated';
    catch
        [dIH,IH] = get_series('A2303730T');
        src = 'A2303730T (fallback dwellings proxy), PIM-cumulated';
    end
    delta_h = 0.011;                              % au_pac.mod dwelling depreciation, /q
    kk2 = K(dIH); v2 = ~isnan(IH);
    IHv = IH(v2); kv = kk2(v2);
    Kst = nan(numel(IHv),1); Kst(1) = IHv(1)/(delta_h+0.008);
    for t = 2:numel(IHv), Kst(t) = (1-delta_h)*Kst(t-1) + IHv(t); end
    dK = kv; Kd = Kst;
    say('  dwelling stock source: %s, delta_h = %.3f/q', src, delta_h);
end

% align stock with the property-income gap
kkK = dK; if ~isnumeric(dK), kkK = K(dK); end
idx = arrayfun(@(k) (find(kkK==k,1)), kk, 'UniformOutput', false);
hit = ~cellfun(@isempty, idx);
Kq  = nan(numel(kk),1); Kq(hit) = Kd(cell2mat(idx(hit)));
k_g = lgap(Kq);                                   % dwelling-stock gap, pp

% house-price gap proxy for the incumbent leg
ph_ok = true;
try, [dph,ph] = get_series('house_price_index'); catch, ph_ok = false; end
if ~ph_ok
    try, [dph,ph] = get_series('A83728647F'); ph_ok = true; catch, ph_ok = false; end
end
if ph_ok
    kkp = K(dph);
    idp = arrayfun(@(k) find(kkp==k,1), kk, 'UniformOutput', false);
    hp2 = ~cellfun(@isempty, idp);
    phq = nan(numel(kk),1); phq(hp2) = ph(cell2mat(idp(hp2)));
    ph_g = lgap(phq./pCc);
else
    ph_g = nan(size(k_g));
end

Lg = @(x) [NaN; x(1:end-1)];
y  = pr_g;                                        % real property-income gap, pp
specs = {
  'A  incumbent-style: ph_gap(-1) only',          [Lg(ph_g)],                {'ph_gap(-1)'}
  'B  + ECB-MC dwelling-STOCK gap k_dw(-1)',      [Lg(ph_g) Lg(k_g)],        {'ph_gap(-1)','k_dw_gap(-1)'}
  'C  stock ALONE',                               [Lg(k_g)],                 {'k_dw_gap(-1)'}
};
for i = 1:size(specs,1)
    X = [ones(numel(y),1) specs{i,2}];
    nm = [{'(const)'} specs{i,3}];
    vv = ~any(isnan([X y]),2);
    if sum(vv) < 30, say('  %s : insufficient overlap (n=%d)', specs{i,1}, sum(vv)); continue; end
    Xv=X(vv,:); yv=y(vv); n=numel(yv); kx=size(Xv,2);
    bb=(Xv'*Xv)\(Xv'*yv); e=yv-Xv*bb; s2=(e'*e)/(n-kx); XtXi=inv(Xv'*Xv);
    Lq=4; S=(Xv.*e)'*(Xv.*e);
    for l=1:Lq, w=1-l/(Lq+1); G=(Xv(l+1:end,:).*e(l+1:end))'*(Xv(1:end-l,:).*e(1:end-l)); S=S+w*(G+G'); end
    V=XtXi*S*XtXi*n/(n-kx); seh=sqrt(diag(V));
    R2=1-(e'*e)/sum((yv-mean(yv)).^2);
    say('');
    say('  %s   n=%d  R2=%.4f  Rbar2=%.4f', specs{i,1}, n, R2, 1-(1-R2)*(n-1)/(n-kx));
    for j=1:numel(nm)
        say('      %-18s %+8.4f   se(HAC) %7.4f   t(HAC) %+6.2f', nm{j}, bb(j), seh(j), bb(j)/seh(j));
    end
end

fclose(fid);
fprintf('\nWROTE %s\n', out);
type(out);

%% ---------------------------------------------------------------------------
function both_write(fid, varargin)
    t = sprintf(varargin{:});
    fprintf('%s\n', t); fprintf(fid, '%s\n', t);
end

function tr = hp_tr(y, lambda)
    y = y(:); n = numel(y); tr = nan(n,1);
    v = ~isnan(y); yy = y(v); m = numel(yy);
    if m < 5, return; end
    I = speye(m); D = spdiags(ones(m-2,1)*[1 -2 1], 0:2, m-2, m);
    tr(v) = (I + lambda*(D'*D)) \ yy;
end
