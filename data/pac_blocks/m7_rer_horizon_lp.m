%% m7_rer_horizon_lp.m -- M7 diagnostician: is the MEDIUM-HORIZON (Q8-Q16) commodity->RER
% response in the model too large? Builds the data-side comparator the register lacks.
%
% estimate_comfx_news.m already gives b_h = d s_proxy_{t+h} / d u_t (u = commodity growth surprise).
% That is NOT comparable to the model's "elasticity" apprec_h / pcom_gap_h, because the denominators
% differ. This script adds the MISSING companion LP -- the response of the COMMODITY GAP itself to
% the same surprise -- and forms the scale-free horizon-h elasticity
%       elast_h(data) = b_h^{s_proxy} / b_h^{pcom_gap}
% which IS directly comparable to the model's apprec_h / pcom_gap_h at every h.
%
% Two pcom_gap constructions, both already used in the repo:
%   (A) HP1600 deviation of ln pcom            (matches the model's pcom_level - pcom_bar concept)
%   (B) AR(0.92) accumulator of dln_pcom       (the estimate_rer_commodity.m / register 4.3 comparator)
%
% Horizons h = 0..16 (the register's Q8-Q16 window is the target). HAC Newey-West L = h+4.
% NO .mod edit, NO committed-artefact overwrite: writes m7_rer_horizon_lp_out.txt only.
%
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
% Run: matlab -batch "run(fullfile(auspac_paths('root'), 'data/pac_blocks/m7_rer_horizon_lp.m'))"

projectdir = fullfile(fileparts(mfilename('fullpath')), '..', '..');
absdir = fullfile(projectdir, 'data', 'abs_rba');
addpath(fullfile(projectdir, 'data'));

[gdU, gvU] = get_series('GRCPAIUSD'); okU = ~isnan(gvU);
qdc = datetime(year(gdU(okU)), (quarter(gdU(okU))-1)*3+1, 1);
qpc = gvU(okU);

Ta = readtable(fullfile(absdir,'rba_f11_pre2009.xls'),'Sheet','Data','VariableNamingRule','preserve');
Tb = readtable(fullfile(absdir,'rba_f11_exchange.xls'),'Sheet','Data','VariableNamingRule','preserve');
[da, ta_] = coerce([Ta{:,1}], Ta{:,15});
[db, tb_] = coerce([Tb{:,1}], Tb{:,3});
dt = [da; db]; tw = [ta_; tb_];
[dt, ix] = sort(dt); tw = tw(ix);
[qdt, qtw] = qavg(dt, tw);

ka = year(qdc)*4 + quarter(qdc);
kb = year(qdt)*4 + quarter(qdt);
[~, ia, ib] = intersect(ka, kb);
lnpcom = log(qpc(ia)); lntwi = log(qtw(ib));
qkey = ka(ia);
qdate = datetime(floor((qkey-1)/4), mod(qkey-1,4)*3+1, 1);
n = numel(qkey);

dln_pcom = 100 * [NaN; diff(lnpcom)];
s_proxy  = (lntwi - hp_trend(lntwi)) * 100;            % pp, UP = APPRECIATION
pgap_hp  = (lnpcom - hp_trend(lnpcom)) * 100;          % (A) pp
pgap_ar  = nan(n,1); acc = 0;                          % (B) AR(0.92) accumulator, as in estimate_rer_commodity.m
for t = 2:n
    acc = 0.92*acc + dln_pcom(t);
    pgap_ar(t) = acc;
end

v1 = ~isnan(dln_pcom(2:end)) & ~isnan(dln_pcom(1:end-1));
y1 = dln_pcom([false; v1]); X1 = [ones(sum(v1),1), dln_pcom([v1;false])];
b1 = (X1'*X1)\(X1'*y1); rho_hat = b1(2);

lines = {};
lines{end+1} = '===== M7: DATA-SIDE HORIZON-h COMMODITY->RER ELASTICITY (the Q8-Q16 comparator) =====';
lines{end+1} = sprintf('sample n=%d (%dQ%d..%dQ%d); rho_hat(AR1 dln_pcom) = %+.4f; u_t = dln_pcom_t - rho*dln_pcom_{t-1}', ...
    n, floor(qkey(1)/4), mod(qkey(1)-1,4)+1, floor(qkey(end)/4), mod(qkey(end)-1,4)+1, rho_hat);
lines{end+1} = 'LP: y_{t+h} = a + b*u_t + c1*u_{t-1} + c2*u_{t-2} + d*y_{t-1} + e ; HAC-NW L=h+4';
lines{end+1} = 'elast_h = b_h(s_proxy) / b_h(pcom_gap)  -- directly comparable to the model''s apprec_h/pcom_gap_h';
lines{end+1} = 'model REGIME=0 elast: Q1 0.0188 Q4 0.1378 Q8 0.4153 Q13 0.8551 Q16 1.1353';
lines{end+1} = 'model HYBRID  elast: Q1 0.0195 Q4 0.0554 Q8 0.1064 Q13 0.1880';
lines{end+1} = '(model quarter Q(k) == LP horizon h=k-1)';

SUBS = struct('name', {'full','1993Q2+','ex-COVID'}, ...
   'mask', {true(n,1), qdate >= datetime(1993,4,1), ~(qdate >= datetime(2020,1,1) & qdate <= datetime(2020,10,1))});
GAPS = struct('name', {'HP1600 gap of ln pcom','AR(0.92) accumulator'}, 'y', {pgap_hp, pgap_ar});

u = dln_pcom - rho_hat*[NaN; dln_pcom(1:end-1)];
Hset = 0:16;

for gidx = 1:numel(GAPS)
  for sidx = 1:numel(SUBS)
    submask = SUBS(sidx).mask;
    lines{end+1} = '';
    lines{end+1} = sprintf('--- pcom_gap = %s | sub-sample %s ---', GAPS(gidx).name, SUBS(sidx).name);
    lines{end+1} = sprintf('%3s %10s %9s %8s | %10s %9s %8s | %11s %6s', ...
        'h','b_s','se','t','b_pcom','se','t','elast_h','N');
    for h = Hset
      [bs, ses, ts, Ns] = lp1(s_proxy, u, s_proxy, h, submask, n);
      [bp, sep, tp, ~ ] = lp1(GAPS(gidx).y, u, GAPS(gidx).y, h, submask, n);
      if isnan(bs) || isnan(bp)
        lines{end+1} = sprintf('%3d %10s %9s %8s | %10s %9s %8s | %11s %6d', h,'n/a','n/a','n/a','n/a','n/a','n/a', Ns);
        continue;
      end
      lines{end+1} = sprintf('%3d %+10.4f %9.4f %+8.2f | %+10.4f %9.4f %+8.2f | %+11.4f %6d', ...
          h, bs, ses, ts, bp, sep, tp, bs/bp, Ns);
    end
  end
end

%% --- headline summary: the Q8-Q16 window, full sample, both gap constructions ---
lines{end+1} = '';
lines{end+1} = '===== HEADLINE: Q8-Q16 WINDOW (LP h=7..15), full sample =====';
for gidx = 1:numel(GAPS)
  el = nan(1,numel(Hset)); bsv = nan(1,numel(Hset)); bpv = nan(1,numel(Hset));
  for j = 1:numel(Hset)
    h = Hset(j);
    [bs,~,~,~] = lp1(s_proxy, u, s_proxy, h, true(n,1), n);
    [bp,~,~,~] = lp1(GAPS(gidx).y, u, GAPS(gidx).y, h, true(n,1), n);
    bsv(j)=bs; bpv(j)=bp; el(j)=bs/bp;
  end
  w = Hset>=7 & Hset<=15;
  lines{end+1} = sprintf('%s:', GAPS(gidx).name);
  lines{end+1} = sprintf('   mean b_s(h=7..15)      = %+.4f pp per 1pp surprise', mean(bsv(w)));
  lines{end+1} = sprintf('   mean b_pcom(h=7..15)   = %+.4f pp per 1pp surprise', mean(bpv(w)));
  lines{end+1} = sprintf('   RATIO-OF-MEANS elast   = %+.4f   (mean-of-ratios %+.4f)', mean(bsv(w))/mean(bpv(w)), mean(el(w)));
  lines{end+1} = sprintf('   model REGIME=0 mean elast over the same window (Q8..Q16) = 0.6737   [from m7_feer_diag]');
  lines{end+1} = sprintf('   model HYBRID  mean elast over the same window (Q8..Q16) approx 0.15');
end

lines{end+1} = '';
lines{end+1} = 'Cross-check anchors already in the repo (all APPRECIATION-POSITIVE):';
lines{end+1} = '  ln TWI ~ ln pcom LEVELS cointegrating elasticity   = +0.1072 (t=6.74)  == theta_rer_com';
lines{end+1} = '  s_gap_proxy ~ pcom_gap (register 4.3 comparator)   = +0.0624 (t=3.10, DW=0.49)';
lines{end+1} = '  HP-gap(ln twi) ~ HP-gap(ln pcom)                   = +0.2212 (t=5.88)';
lines{end+1} = '  dln_twi ~ dln_pcom growth-on-growth                = +0.1656 (t=3.19)';

txt = strjoin(lines, '\n');
fprintf('\n%s\n', txt);
fid = fopen(fullfile(projectdir,'data','pac_blocks','m7_rer_horizon_lp_out.txt'),'w');
fprintf(fid,'%s\n', txt); fclose(fid);
fprintf('\nm7_rer_horizon_lp DONE -> data/pac_blocks/m7_rer_horizon_lp_out.txt\n');

%% ---- helpers ----
function [b,se,t,N] = lp1(yvar, u, lagctrl, h, submask, n)
    tset = (3:(n-h))';
    tset = tset(submask(tset));
    valid = false(size(tset));
    for jj = 1:numel(tset)
        tt = tset(jj);
        valid(jj) = ~isnan(u(tt)) && ~isnan(u(tt-1)) && ~isnan(u(tt-2)) && ...
                    ~isnan(lagctrl(tt-1)) && ~isnan(yvar(tt+h));
    end
    tt = tset(valid); N = numel(tt);
    if N < 20, b=NaN; se=NaN; t=NaN; return; end
    Y = yvar(tt+h);
    X = [ones(N,1), u(tt), u(tt-1), u(tt-2), lagctrl(tt-1)];
    bb = (X'*X)\(X'*Y); e = Y - X*bb;
    V = nw_hac(X, e, h+4); sev = sqrt(diag(V));
    b = bb(2); se = sev(2); t = b/se;
end
function [d, v] = coerce(draw, vraw)
    nn = numel(draw); d = NaT(nn,1); v = nan(nn,1);
    for i=1:nn
        x = draw(i); if iscell(x), x=x{1}; end
        if isdatetime(x), d(i)=x;
        elseif isnumeric(x) && ~isnan(x), d(i)=datetime(x,'ConvertFrom','excel');
        elseif ischar(x)||isstring(x)
            dd=datetime(x,'InputFormat','dd-MMM-yyyy'); if isnat(dd), dd=datetime(x,'InputFormat','MMM-yyyy'); end
            if isnat(dd), try dd=datetime(x); catch, end; end
            d(i)=dd;
        end
        y = vraw(i); if iscell(y), y=y{1}; end
        if isnumeric(y), v(i)=y; elseif ischar(y)||isstring(y), v(i)=str2double(y); end
    end
    m=~isnat(d)&~isnan(v); d=d(m); v=v(m);
end
function [qd, qv] = qavg(d, v)
    k = year(d)*4 + quarter(d);
    [u_,~,g] = unique(k);
    qv = accumarray(g, v, [], @mean);
    yy = floor((u_-1)/4); qq = mod(u_-1,4)+1;
    qd = datetime(yy, (qq-1)*3+1, 1);
end
function tr = hp_trend(y, lam)
    if nargin<2, lam=1600; end
    y=y(:); nn=numel(y); I=speye(nn); e=ones(nn,1);
    D=spdiags([e -2*e e],0:2,nn-2,nn);
    tr = (I + lam*(D'*D)) \ y;
end
function V = nw_hac(X, e, L)
    nn = size(X,1); k = size(X,2);
    XtXinv = inv(X'*X); S = zeros(k,k);
    for lag = 0:L
        w = 1 - lag/(L+1); Gt = zeros(k,k);
        for t = (lag+1):nn
            Gt = Gt + (X(t,:)'*e(t)) * (e(t-lag)*X(t-lag,:));
        end
        if lag==0, S = S + Gt; else, S = S + w*(Gt + Gt'); end
    end
    V = XtXinv * S * XtXinv;
end
