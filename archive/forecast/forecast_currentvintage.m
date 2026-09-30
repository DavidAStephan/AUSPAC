% forecast_currentvintage.m -- CURRENT-VINTAGE forecast from self-pulled authoritative data.
% Pulled 2026-06-28 from RBA statistical tables (public CSVs) + ABS-via-RBA:
%   real GDP (H1, GGDPCVGDP), cash rate (F1.1, FIRMMCRT), 10y yield (F2.1), CPI q/q (G1).
%   Unemployment rate: ABS 6202 A84423050A (SA) via get_series(), authoritative to the same
%   quarter as the ABS/RBA pulls above (see u_meas_rep construction below) -- NOT part of the
%   2026-06-28 RBA/ABS-via-RBA pull, read independently each run.
% AU OUTPUT GAP via the HAMILTON (2018) filter on real GDP, spliced to the existing E-SAT gap at
% the last pre-block quarter (derived below, not hardcoded).
% NOT reliably fetchable -> model-imputed via the ragged-edge replay (flagged): US block (us_ygap, us_pi),
% national accounts (dln_c, dln_ib -- imputed from 2023Q4 onward, their source columns end 2023Q3), wages
% (pi_w). FRED (US) blocked 403; ABS 5206 components not pulled past 2023Q3.
% INDICATIVE ONLY: replace with the official ABS/RBA vintage + the model's own gap construction before use.
%
% 2026-07-26 FIX (P1 publisher-fix plan): three changes in this pass.
%   (A1) the panel merge was a positional RAW=[RAW;NEW] append with a hardcoded splice anchor and
%        hardcoded jump-off/report literals; it duplicated 2025Q1-Q4 (already in dataset.csv) and
%        ran the panel to a phantom 2027Q1. Replaced with a date-keyed merge (overwrite-on-overlap,
%        append-on-new), self-asserted against dataset.csv where hand data and pipeline data overlap.
%   (A2) `i_au` was still built on the retired cash/16 double-scale (Tb.au_irate/4 and cashA/16)
%        that prepare_estimation_data.m:61 dropped on 2026-07-03 (au_irate is already cash/4).
%        Fixed to Tb.au_irate and cashA/4, with a units guard against i_ss.
%   (B.2) migrated to the 11-observable forecast_obsmap('production') map (was a hand-written
%        9-row map + an `ok9` hack that silently dropped the all-NaN dy_bar_gap column). The
%        11th observable, u_meas_rep (ABS 6202 minus the HP(1e5) NAIRU trend), is built directly
%        from get_series + archive/nairu_bar.mat over the WHOLE panel (in-sample and new quarters
%        alike -- no extrapolation needed, both cover the jump-off quarter). URATE now publishes
%        NAIRU_bar(T) + u_meas_rep instead of u_star_ss + 100*u_gap (register 4.7 / S2_results.md:
%        the old convention published a negative unemployment rate in other harnesses).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/archive'; ROOT='/Users/davidstephan/Documents/AUSPAC'; cd(HERE);
addpath(fullfile(ROOT,'data'));   % get_series.m lives here (B.2: u_meas_rep observable)
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'forecast_currentvintage');   % C5: fatal -- a forecast off a broken SS is silent-breakage risk
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne); T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
prm=@(p) M_.params(strcmp(M_.param_names,p));
g_y=prm('g_y'); pi_ss=prm('pi_ss_au'); i_ss=prm('i_ss'); tp_ss=prm('tp_ss');

% --- observable/shock map: 11-obs production (Item B.2). map(:,1) order matches the RAW column
% order built below exactly (cols 1-10 are the legacy 10; col 11 = u_meas_rep, appended after). ---
map = forecast_obsmap('production'); no = size(map,1); names = map(:,1).';

% --- existing RAW panel (mirror prepare_estimation_data transforms) ---
Tb=readtable(fullfile(ROOT,'dataset.csv')); Te=readtable(fullfile(ROOT,'data','extended_dataset.csv'));
dates=datetime(Tb.date,'InputFormat','yyyy-MM-dd'); datesE=datetime(Te.date,'InputFormat','yyyy-MM-dd');
assert(isequal(dates,datesE), 'dataset.csv and extended_dataset.csv are not date-aligned');
% (A2) i_au: Tb.au_irate is ALREADY cash/4 (prepare_estimation_data.m:61, double-/4 removed 2026-07-03);
% do NOT divide again here.
RAW=[ Tb.au_ygap, Tb.au_pi, Tb.au_irate, Tb.us_ygap, Tb.us_pi, Te.au_pi_w, ...
      [NaN;diff(log(Te.au_consumption))]*100, [NaN;diff(log(Te.au_gfcf_nondwelling))]*100, Te.au_i10/4, nan(height(Tb),1) ];

% --- Hamilton (2018) gap on authoritative real GDP (H1) ---
lines=strsplit(fileread(fullfile(ROOT,'data','rba_h1_gdp_2026q1.csv')),'\n'); gd=[]; gv=[];
for i=1:numel(lines)
    tok=regexp(strtrim(lines{i}),'^(\d{2})/(\d{2})/(\d{4}),([0-9]+)','tokens','once');
    if ~isempty(tok), gd(end+1,1)=str2double(tok{3})*4+ceil(str2double(tok{2})/3); gv(end+1,1)=str2double(tok{4}); end
end
y=100*log(gv); Hf=zeros(size(y))*NaN;                    % Hamilton: y_t on [1 y_{t-8..t-11}], resid = gap
X=[ones(numel(y),1) [nan(8,1);y(1:end-8)] [nan(9,1);y(1:end-9)] [nan(10,1);y(1:end-10)] [nan(11,1);y(1:end-11)]];
ok=all(~isnan([y X]),2); b=X(ok,:)\y(ok); Hf(ok)=y(ok)-X(ok,:)*b;   % gap (%) over the full GDP sample
gq=@(yr,q) Hf(gd==yr*4+q);                                % gap at year yr quarter q

% --- new/authoritative quarters block (pulled 2026-06-28): declare the start quarter once, derive dates ---
% cash rate target quarterly avg (F1.1, annual %): 2025 4.233/3.987/3.717/3.600 ; 2026Q1 3.797
NEW_START = datetime(2025,1,1);          % first quarter of the hand-entered authoritative block
cashA=[4.233 3.987 3.717 3.600 3.797];   % au_irate = cash/4 (quarterly); A2 FIX: was /16 downstream
i10A =[4.442 4.275 4.288 4.456 4.811];   % 10y quarterly avg (annual %); au_i10 = /4
cpiA =[0.90  0.70  1.20  0.80  1.20 ];   % CPI q/q % (headline; FLAG: may be SA vs the original au_pi)
nNEW = numel(cashA);
assert(all([numel(i10A) numel(cpiA)] == nNEW), 'hand-entered vintage vectors have unequal length');
NEWQ = NEW_START + calquarters(0:nNEW-1);
gapA = arrayfun(@(d) gq(year(d), quarter(d)), NEWQ);      % Hamilton gaps at the new quarters, derived not hardcoded
assert(~any(isnan(gapA)), 'Hamilton gap undefined for one of the new quarters');

% --- splice anchor: derived as the last quarter before the hand block, never hardcoded ---
ai = find(dates < NEWQ(1), 1, 'last');
assert(~isempty(ai), 'no pre-block quarter to anchor the Hamilton splice on');
assert(dates(ai) + calquarters(1) == NEWQ(1), 'gap between the existing panel and the new block');
anchor_date = dates(ai);
ay_anchor   = RAW(ai,1);                                    % existing E-SAT gap at the anchor
ham_anchor  = gq(year(anchor_date), quarter(anchor_date));  % Hamilton gap at the same quarter
assert(~isnan(ay_anchor) && ~isnan(ham_anchor), 'splice anchor has a NaN leg');

% --- date-keyed merge: overwrite authoritative columns in place where the quarter already exists in
% dataset.csv (2025Q1-Q4 typically), append a new row only for genuinely new quarters (2026Q1). Cash
% and 10y are pure data and are self-asserted against dataset.csv BEFORE being overwritten -- this is
% the anti-staleness guard: the moment the hand block and the pipeline disagree on a pure data series,
% the script stops instead of publishing a mixed-vintage panel. au_ygap is NEVER compared this way
% (E-SAT vs Hamilton is a deliberate methodology seam, guide Gotcha C). ---
NEWvals = [ ay_anchor + (gapA(:) - ham_anchor), cpiA(:), cashA(:)/4, i10A(:)/4 ];   % au_ygap(spliced), au_pi, i_au(A2 fix: /4), i_10y
NEWcols = [1 2 3 9];
for j = 1:nNEW
    k = find(dates == NEWQ(j), 1);
    if isempty(k)
        dates(end+1,1) = NEWQ(j); %#ok<AGROW>
        RAW(end+1,:) = nan(1,size(RAW,2));
        k = numel(dates);
    else
        for c = [3 9]
            if ~isnan(RAW(k,c))
                d = abs(RAW(k,c) - NEWvals(j, NEWcols==c));
                assert(d < 1e-3, 'hand-entered %s at %s disagrees with dataset.csv by %.4g -- the block is stale', ...
                       names{c}, datestr(NEWQ(j)), d);
            end
        end
        if ~isnan(RAW(k,2)) && abs(RAW(k,2) - cpiA(j)) > 1e-3
            warning('CPI at %s: hand %.3f vs dataset.csv %.3f (SA-vs-original flag)', datestr(NEWQ(j)), cpiA(j), RAW(k,2));
        end
    end
    RAW(k, NEWcols) = NEWvals(j,:);
end
% cols 4,5 (US), 6 (wages), 7,8 (NA): left NaN on any newly-appended row -> ragged-edge imputed

% --- post-merge integrity asserts ---
assert(issorted(dates) && numel(unique(dates)) == numel(dates), 'panel dates duplicated or out of order');
assert(dates(end) == NEWQ(end), 'panel does not end at the declared jump-off quarter');
assert(size(RAW,1) == numel(dates), 'RAW/dates length mismatch');

% --- (A2) units guard: i_au column mean must sit near i_ss (cash/4), not near i_ss/4 (cash/16) ---
i_au_mean = mean(RAW(~isnan(RAW(:,3)),3));
assert(abs(i_au_mean - i_ss) < 0.6, ...
       'i_au column mean %.4f is far from i_ss %.4f -- scale-class error (cash/4 vs cash/16)', ...
       i_au_mean, i_ss);

% --- (B.2 step 4) 11th observable: u_meas_rep = ABS 6202 A84423050A (SA) minus the full-history
% HP(1e5) NAIRU trend (archive/nairu_bar.mat), built over the WHOLE merged panel (in-sample and the
% new quarters alike) -- no extrapolation needed, both series cover the jump-off quarter. ---
[ud_s, uv_s] = get_series('A84423050A'); NB = load(fullfile(HERE,'nairu_bar.mat'));
ucol = nan(numel(dates),1);
for t = 1:numel(dates)
    m = find(year(ud_s)==year(dates(t)) & quarter(ud_s)==quarter(dates(t)), 1);
    g = find(year(NB.ud)==year(dates(t)) & quarter(NB.ud)==quarter(dates(t)), 1);
    if ~isempty(m) && ~isempty(g) && ~isnan(uv_s(m)) && ~isnan(NB.nairu_bar(g))
        ucol(t) = uv_s(m) - NB.nairu_bar(g);
    end
end
if isnan(ucol(end))
    % never silent: flat-extrapolate the last valid trend value and warn with the measured drift
    lastg = find(~isnan(NB.nairu_bar), 1, 'last');
    mlast = find(year(ud_s)==year(dates(end)) & quarter(ud_s)==quarter(dates(end)), 1);
    assert(~isempty(mlast) && ~isnan(uv_s(mlast)), 'ABS 6202 A84423050A does not cover the jump-off quarter %s -- cannot build u_meas_rep', datestr(dates(end)));
    dprev5 = find(~isnan(NB.nairu_bar) & (1:numel(NB.nairu_bar)).' <= lastg-5, 1, 'last');
    drift = NaN; if ~isempty(dprev5), drift = (NB.nairu_bar(lastg)-NB.nairu_bar(dprev5))/1.25; end
    warning('nairu_bar.mat does not cover the jump-off quarter %s -- flat-extrapolating from %s (measured drift %.3f pp/yr)', ...
             datestr(dates(end)), datestr(NB.ud(lastg)), drift);
    ucol(end) = uv_s(mlast) - NB.nairu_bar(lastg);
end
assert(~isnan(ucol(end)), 'u_meas_rep missing at the jump-off quarter %s', datestr(dates(end)));
assert(abs(mean(ucol,'omitnan')) < 0.5, 'u_meas_rep column mean %.4f is far from the expected near-zero gap', mean(ucol,'omitnan'));
RAW(:,11) = ucol;

% --- demean by common-sample mean (rows with first 9 present), then to model units. (B.2 step 5):
% u_meas_rep (col 11) is NOT demeaned -- it is already a gap around a slow trend (in-sample mean
% ~+0.02pp), matching the convention in estimation_data.mat / build_u_meas_rep_observable.m. The
% common-sample mask stays over columns 1:9 as before (cols 10-11 do not participate in defining it). ---
common=all(~isnan(RAW(:,1:9)),2); mu=mean(RAW(common,:),1,'omitnan'); mu(11)=0;
OBS=RAW-mu; frv=cell2mat(map(:,3)); for k=1:size(OBS,2), if frv(k), OBS(:,k)=OBS(:,k)/100; end; end
Nq=size(OBS,1);

% --- invertibility guards (Item B.6): full 11-obs map once; each quarter's ragged SUBSET inside the loop
% (subset conditioning can be worse than the full map's). ---
oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2)); Bfull=R(oi,ci);
assert(rcond(Bfull)>1e-7, 'forecast_currentvintage: full 11-obs observable/shock map near-singular');

% --- ragged-edge replay -> jump-off (last date in the merged panel). av now ranges over all 11
% columns (Item B.2 step 3: the all-NaN dy_bar_gap column self-excludes every quarter, which is
% exactly what the deleted `ok9` hack was hand-coding). ---
yp=zeros(n,1); uT=zeros(ne,1);
for t=1:Nq
    av=find(~isnan(OBS(t,:))); if isempty(av), continue; end
    Bsub=R(oi(av),ci(av));
    assert(rcond(Bsub)>1e-9, 'forecast_currentvintage: subset observable/shock map near-singular at t=%d (%s)', t, datestr(dates(min(t,numel(dates)))));
    u=Bsub\(OBS(t,av).'-T(oi(av),:)*yp); uv=zeros(ne,1); uv(ci(av))=u; yp=T*yp+R*uv; uT=uv;
end
y0=yp;
% --- forecast + level report ---
rho=forecast_cfg().rho_af; Hh=12; Yf=zeros(n,Hh+1); Yf(:,1)=y0; for h=2:Hh+1, Yf(:,h)=T*Yf(:,h-1)+R*(rho^(h-1))*uT; end   % single-sourced (D fix)
GDPg=(g_y+[0 diff(Yf(row('ln_Q'),:))]*100)*4; CPI=(pi_ss+Yf(row('pi_au'),:))*4;
CASH=(i_ss+Yf(row('i_au'),:))*4; Y10=(i_ss+tp_ss+Yf(row('i_10y'),:))*4;

% --- (B.2 step 7) URATE = NAIRU_bar(T) + u_meas_rep, flat-extrapolated, same convention as
% run_forecast.m (B.0), keyed on this script's own jump-off quarter dates(end). ---
k_nbcv = find(year(NB.ud)==year(dates(end)) & quarter(NB.ud)==quarter(dates(end)), 1);
assert(~isempty(k_nbcv) && ~isnan(NB.nairu_bar(k_nbcv)), 'nairu_bar.mat does not cover the jump-off quarter %s', datestr(dates(end)));
nb_path_cv = repmat(NB.nairu_bar(k_nbcv), 1, Hh+1);
URATE = nb_path_cv + Yf(row('u_meas_rep'),:);

fid=fopen('forecast/forecast_currentvintage.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
p('############ AU-PAC CURRENT-VINTAGE FORECAST (jump-off %dQ%d) ############', year(dates(end)), quarter(dates(end)));
p('INDICATIVE: self-pulled RBA/ABS data 2026-06-28 + ABS 6202 unemployment (own pull each run);');
p('AU output gap = Hamilton(2018) on real GDP; 11 observables (forecast_obsmap production map).');
p('AUTHORITATIVE inputs to %dQ%d: real GDP (H1), cash rate (F1.1), 10y (F2.1), CPI q/q (G1),', year(dates(end)), quarter(dates(end)));
p('unemployment rate (ABS 6202 A84423050A via get_series, HP(1e5) NAIRU trend via nairu_bar.mat).');
p('MODEL-IMPUTED (not reliably fetchable): US gap+CPI, wages; dln_c/dln_ib imputed from 2023Q4 onward');
p('(their source columns end 2023Q3). FLAG CPI may be SA vs the original au_pi.');
p('jump-off sanity: max|state|=%.1f. Hamilton gap %dQ%d=%.2f%% (spliced to E-SAT gap %.2f%% @%dQ%d).', ...
  max(abs(y0)), year(dates(end)), quarter(dates(end)), gapA(end), ay_anchor, year(anchor_date), quarter(anchor_date));
p('AC-A1: panel rows=%d, last date=%dQ%d, duplicate dates=%d (asserted; printed per plan Item A).', ...
  numel(dates), year(dates(end)), quarter(dates(end)), numel(dates)-numel(unique(dates)));
p('AC-A4: i_au column mean=%.4f vs i_ss=%.4f (units guard, asserted <0.6 gap).', i_au_mean, i_ss);
p('');
p('Recent AU data pulled (%dQ%d..%dQ%d): cash %s ; 10y %s ; CPIqq %s', year(NEWQ(1)), quarter(NEWQ(1)), year(NEWQ(end)), quarter(NEWQ(end)), ...
  strjoin(compose('%.2f',cashA),'/'), strjoin(compose('%.2f',i10A),'/'), strjoin(compose('%.1f',cpiA),'/'));
p('GDP q/q growth: %s%% ; jump-off output gap (spliced) %.2f%% ; u_meas_rep @jump-off %.4f pp (NAIRU_bar %.4f pp)', ...
  strjoin(compose('%.2f',diff(log(gv(end-nNEW:end)))*100),'/'), OBS(end,1)*100, ucol(end), nb_path_cv(1));
p('');
p('FORECAST from %dQ%d (annualised %%):', year(dates(end)), quarter(dates(end)));
p('  %-18s | %6s %6s %6s %6s %6s','horizon ->','T+1','T+2','T+4','T+6','T+8');
rr=@(l,x) p('  %-18s | %6.2f %6.2f %6.2f %6.2f %6.2f', l, x(2),x(3),x(5),x(7),x(9));
rr('Real GDP growth',GDPg); rr('CPI inflation',CPI); rr('Unemployment rate',URATE); rr('Cash rate',CASH); rr('10y yield',Y10);
p('##########################################################################');
fclose(fid);
