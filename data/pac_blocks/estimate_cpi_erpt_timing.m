%% estimate_cpi_erpt_timing.m -- B (session 2026-07-28): two empirical questions the
%  commodity->CPI K6 adjudication turns on.
%
%  PART 1 -- ERPT TIMING.  Is the model's IMPACT-quarter FX pass-through to CONSUMER prices
%  too fast relative to what this repo's own data say?  Method is deliberately the SAME
%  distributed-lag form the repo used to estimate b_sr_pm (see estimate_import_price_ecm.m
%  step 2: "Dlog p_M = b_ECM*resid(-1) + AR + Dlog pQ + Dlog TWI"), extended to 0..8 lags of
%  Dlog TWI so the TIMING (not just the impact) is measured.  Running it first on the IMPORT
%  deflator validates the harness: it must reproduce the committed b_sr_pm = 0.5494.
%
%  PART 2 -- WHAT DO THE DATA SAY ABOUT THE IMPACT CPI RESPONSE TO A COMMODITY SHOCK?
%  Local projection of AU consumer-price inflation on the *world US$* commodity-price surprise
%  (the exact empirical counterpart of the model's eps_pcom: the model's dln_pcom is the
%  USD/world price, converted to AUD inside the model by + e_level).  The LP therefore lets the
%  AUD appreciate endogenously, exactly as the model does -- so b_0 is directly comparable to
%  the model's pi_au Q1 per unit eps_pcom.
%
%  Surprise construction and sub-samples follow data/pac_blocks/estimate_comfx_news.m verbatim
%  so the two passes are on a common footing.
%
%  Units: everything 100*dlog => PERCENT class (%/q), same class as model pi_au / dln_pcom.
%  Sign: TWI UP = APPRECIATION.  Model e_level UP = DEPRECIATION.  A model coefficient of
%  +g on d(e_level) corresponds to a data coefficient of -g on dlog(TWI).
%
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
%  Run: matlab -batch "run(fullfile(auspac_paths('root'), 'data/pac_blocks/estimate_cpi_erpt_timing.m'))"

proj = auspac_paths('root');
addpath(fullfile(proj,'data'));
addpath(fullfile(proj,'data','pac_helpers'));

qk = @(d) year(d)*4 + quarter(d);

S = struct();
nms = {'x10001','A2303940R','A2303730T','A2303729J','GRCPAIUSD','GRCPAIAD','FXRTWI_full'};
for i=1:numel(nms)
    [d,v] = get_series(nms{i});
    ok = ~isnan(v) & ~isnat(d);
    S.(nms{i}) = containers.Map(qk(d(ok)), v(ok));
end

% common quarterly grid: 1970Q1..2026Q2
kall = (1970*4+1):(2026*4+2);
G = nan(numel(kall), numel(nms));
for i=1:numel(nms)
    m = S.(nms{i});
    for t=1:numel(kall)
        if isKey(m, kall(t)), G(t,i) = m(kall(t)); end
    end
end
cpi = G(:,1); pC = G(:,2); pQ = G(:,3); pM = G(:,4);
pcomU = G(:,5); pcomA = G(:,6); twi = G(:,7);

dl = @(x) 100*[NaN; diff(log(x))];
d_cpi = dl(cpi); d_pC = dl(pC); d_pQ = dl(pQ); d_pM = dl(pM);
d_pcomU = dl(pcomU); d_pcomA = dl(pcomA); d_twi = dl(twi);

qd = datetime(floor((kall-1)/4), mod(kall-1,4)*3+1, 1)';
qtr = mod(kall-1,4)'+1;
D2 = double(qtr==2); D3 = double(qtr==3); D4 = double(qtr==4);

fid = fopen(fullfile(proj,'data','pac_blocks','results_cpi_erpt_timing.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

pp('==================================================================================');
pp('estimate_cpi_erpt_timing.m  --  run %s', datestr(now,31));
pp('grid 1970Q1..2026Q2; all series via get_series (single source of truth)');
pp('TWI UP = APPRECIATION.  model e_level UP = DEPRECIATION (flip the sign to compare).');
pp('==================================================================================');
pp('');

%% ================= PART 1: distributed-lag ERPT, 0..8 lags of dlog TWI =================
NL = 8;
specs = { 'IMPORT deflator  A2303729J', d_pM, 1;    % 1 = include dlog pQ control + AR(1)
          'HFCE deflator    A2303940R', d_pC, 1;
          'HEADLINE CPI     6401 10001', d_cpi, 2}; % 2 = also seasonal dummies (Original series)

pp('---------------- PART 1: ERPT distributed lag  y_t = c + AR(1) + a*dlogpQ_t + sum_{j=0..8} g_j*dlogTWI_{t-j} ----------------');
pp('HAC Newey-West, L = 8.  g_0 = IMPACT quarter.  Cumulative = sum_{j<=h} g_j.');
pp('');
ERPT = struct();
for sp = 1:size(specs,1)
  ynm = specs{sp,1}; y = specs{sp,2}; mode = specs{sp,3};
  for ss = 1:2
     if ss==1, msk = true(numel(kall),1); lab='full';
     else,     msk = qd >= datetime(1993,4,1); lab='1993Q2+'; end
     Xc = [ones(numel(kall),1), [NaN; y(1:end-1)]];
     cn = {'const','AR1'};
     if mode>=1, Xc = [Xc, d_pQ]; cn{end+1}='dlogpQ'; end
     if mode>=2, Xc = [Xc, D2, D3, D4]; cn(end+1:end+3) = {'Q2','Q3','Q4'}; end
     j0 = size(Xc,2);
     for j=0:NL
        Xc = [Xc, [nan(j,1); d_twi(1:end-j)]];
        cn{end+1} = sprintf('dTWI(-%d)',j);
     end
     g = all(isfinite([y, Xc]),2) & msk;
     [b, se, ~, N] = olshac(y(g), Xc(g,:), 8);
     gj = b(j0+1:end); sej = se(j0+1:end);
     cum = cumsum(gj);
     % HAC se of the cumulative sums
     [~,~,V,~] = olshac(y(g), Xc(g,:), 8);
     Vg = V(j0+1:end, j0+1:end);
     secum = zeros(NL+1,1);
     for h=0:NL
        w = zeros(NL+1,1); w(1:h+1)=1;
        secum(h+1) = sqrt(w'*Vg*w);
     end
     pp('[%s] %s   N=%d', ynm, lab, N);
     pp('   %-8s %-10s %-10s %-8s | %-11s %-10s', 'lag j','g_j','se','t','cum(0..j)','se(cum)');
     for h=0:NL
        pp('   %-8d %+10.4f %10.4f %+8.2f | %+11.4f %10.4f', h, gj(h+1), sej(h+1), gj(h+1)/sej(h+1), cum(h+1), secum(h+1));
     end
     pp('   IMPACT SHARE of the 8-quarter cumulative: g_0/cum(0..8) = %+0.3f', gj(1)/cum(NL+1));
     pp('');
     ERPT.(sprintf('s%d_%d',sp,ss)) = struct('g',gj,'se',sej,'cum',cum,'secum',secum,'N',N,'name',ynm,'sub',lab);
  end
end

pp('MODEL COMPARATORS (archive/b1_cpi_decomp.txt, REGIME=0, exact backward T,R):');
pp('  import deflator, impact ERPT   : b_sr_pm = 0.5494 (a PARAMETER, estimated here as g_0)');
pp('  consumer CPI,   impact ERPT    : d pi_au(Q1)/d e_level(Q1) = +0.095601  =>  data g_0 should be -0.0956');
pp('  consumer CPI,   long-run ERPT  : cum = +0.161 (Q200, permanent-FX experiment)');
pp('  model impact share of LR CPI ERPT: 0.631 at Q1, 0.971 by Q2');
pp('');

%% ================= PART 2: commodity-surprise local projection onto CPI =================
pp('---------------- PART 2: LP of AU consumer-price inflation on the WORLD US$ commodity surprise ----------------');
% AR(1) of dln_pcom(USD) -> rho_hat (same construction as estimate_comfx_news.m)
lag1 = [NaN; d_pcomU(1:end-1)];
gg = isfinite(d_pcomU) & isfinite(lag1);
yy = d_pcomU(gg); xx = lag1(gg);
br = [ones(numel(yy),1), xx]\yy; rho_hat = br(2);
pp('AR(1) of 100*dlog(GRCPAIUSD): rho_hat = %+0.4f  (model rho_pcom = 0.3839)  N=%d', rho_hat, numel(yy));
pp('');

RHOS = [rho_hat, 0.3839];
RHONM = {'rho_hat','model rho_pcom'};
HMAX = 12;
for rv = 1:2
  rho_use = RHOS(rv);
  u = d_pcomU - rho_use*[NaN; d_pcomU(1:end-1)];
  for sp = [2 3]   % HFCE deflator (SA) and headline CPI (Original + seasonals)
    ynm = specs{sp,1}; y = specs{sp,2}; mode = specs{sp,3};
    for ss = 1:2
      if ss==1, msk = true(numel(kall),1); lab='full'; else, msk = qd>=datetime(1993,4,1); lab='1993Q2+'; end
      pp('[LP  %s | %s | rho=%s (%.4f)]', ynm, lab, RHONM{rv}, rho_use);
      pp('   %-4s %-10s %-9s %-8s %-6s | %-11s', 'h','b_h','se','t','N','cum(0..h)');
      bs = nan(HMAX+1,1);
      for h=0:HMAX
        yh = [y(1+h:end); nan(h,1)];
        Xc = [ones(numel(kall),1), u, [NaN;u(1:end-1)], [nan(2,1);u(1:end-2)], [NaN; y(1:end-1)]];
        if mode>=2, Xc = [Xc, D2, D3, D4]; end
        g = all(isfinite([yh, Xc]),2) & msk;
        [b,se,~,N] = olshac(yh(g), Xc(g,:), h+4);
        bs(h+1) = b(2);
        pp('   %-4d %+10.4f %9.4f %+8.2f %-6d | %+11.4f', h, b(2), se(2), b(2)/se(2), N, sum(bs(1:h+1)));
      end
      pp('');
    end
  end
end

pp('MODEL COMPARATORS for PART 2 (per 1 unit of eps_pcom, i.e. divide the 10%% pins by 10):');
pp('  COMFX=0   (committed)          : pi_au Q1 = +0.01116 %%/q   Q2 +0.00394  Q3 -0.00165  Q4 -0.00454');
pp('  beta_s_news=0.1829 (estimated) : pi_au Q1 = -0.00743 %%/q   Q2 -0.00006  Q3 +0.00312  Q4 +0.00229');
pp('  beta_s_news=0.2163             : pi_au Q1 = -0.01082 %%/q');
pp('  NOTE the LP surprise u_t IS the model eps_pcom by construction (dln_pcom is AR(1) in the model).');
pp('');
pp('DONE %s', datestr(now,31));
fclose(fid);

%% ---------------- helpers ----------------
function [b, se, V, N] = olshac(y, X, L)
   N = numel(y);
   b = X\y; e = y - X*b;
   XtX = X'*X;
   S = (X.*e)'*(X.*e);
   for l=1:L
      w = 1 - l/(L+1);
      Gm = (X(1+l:end,:).*e(1+l:end))'*(X(1:end-l,:).*e(1:end-l));
      S = S + w*(Gm + Gm');
   end
   V = (XtX\S)/XtX;
   se = sqrt(diag(V));
end
