function cl_hours_rw_t0()
% cl_hours_rw_t0 -- programme A3 group CL (2026-11-17; spec specs/a3/CL.md, finding 9 part (ii)). DATA TIER 0, no model change. DRAFT, NOT RUN
% BY ITS AUTHOR. Does Australian data carry a real-wage term in the market-HOURS target, in the employment block's frame (CWD auspac/blocks,
% a COPY of auspac/data/dbase_updated.mat, the block's sample 1996Q2 on, its pandemic convention ex-2020Q1-2021Q4)?
% Theory anchor: FR-BDF 2019 eq. 55 / FR-BDF 2026 eq. 29, n* = b0 + q - e - h - sigma*(w - pQ - e - h), sigma IMPOSED from the CES; AUSPAC's
% CES elasticity au_ces_sigma (0.5366, read with model_facts). The loading on the real wage is beta; theory says beta = -sigma.
% Real-wage objects (both FRACTION class, logs; the arbitrary level constant is absorbed by the regression constant):
%   rwA = log AU_W - log AU_PQ_NM - AU_PROD_LAB   FR-BDF's efficient real wage per hour (AU_PROD_LAB = efficiency x trend hours per head)
%   rwB = AU_RW_L (if the dbase carries it)        the model's object: rwA + au_pq_c0 - au_kd_on*AU_KDEEP(-1) + res_AU_PQ_O
% PART 1 (FR-BDF eq. 29 in levels): log AU_L_MKT - (log AU_Q_NM - AU_EFF_L) = b0 + beta*rw (+ trend), static OLS and DOLS(2), NW(8), the
%   residual's ADF(4) t (Engle-Granger, about -3.4 at 5 % for one regressor, -3.8 with a trend).
% PART 2 (the model's target in levels): log AU_L_MKT - [AU_LSTAR_MKT_L(-1) + AU_YHAT_NM_DEM/au_w_qn_nm] = b0 + beta*rw, as Part 1.
% PART 3 (the host, GOVERNING): the hours host's partial residual at the live short-run coefficients,
%   y = dlog L - L1*dlog L(-1) - L2*DLN_L2 - L3*DLN_L2(-1) - dy*d(Y_GAP) - ysr*YHAT_NM_DEM,
%   (a) the EC held at the live 0.30:  y - ec*(T0(-1) - log L(-1)) = c + ec*beta*rw(-1) [+ dummies]  (FR-BDF's contemporaneous target form)
%   (b) the same with the hat timing:  regressor rws(-1), rws = au_l_hat_rho*rws(-1) + (1-au_l_hat_rho)*rw(-1)   (the record's AU_L_HAT slot)
%   (c) the EC free:                   y = c + ec*(T0(-1) - log L(-1)) + phi*rw(-1), beta = phi/ec (delta method)
%   T0 = the live target WITHOUT a real-wage term, rebuilt as Part 2's (the dbase's AU_L_TARGET carries the block's Okun-forced hat history).
%   The PAC expectation term is left out (indicative, as ih_target_t0 Part 2): this is not the block's concentrated NLS.
% DECISION RULE (stated before the run), on PART 3(a) ex-2020Q1-2021Q4 with the model's object (rwB, else rwA):
%   (1) beta < 0 and |t vs 0| >= 1.96: the leg at the ESTIMATE (a significant estimate is never overridden by the anchor; |t vs -sigma| printed);
%   (2) |t vs 0| < 1.96 and |t vs -sigma| < 1.96: not identified -- the theory target -au_ces_sigma may be IMPOSED (coefficient policy), a
%       ruling for the principal because it reopens row 3.2a (R434), to be taken with the Tier D result (spec F9.5);
%   (3) |t vs -sigma| >= 1.96 and |t vs 0| < 1.96, or beta > 0 significant: CLOSED BY MEASUREMENT, the leg stays off, disclosed.
%   cd auspac/blocks; matlab -batch "addpath('<abs path to tools/a3>'); cl_hours_rw_t0"      Last console line: CL HOURS RW T0: DONE
here = fileparts(mfilename('fullpath')); evdir = fullfile(here, '..', '..', 'evidence', 'a3'); if ~isfolder(evdir), mkdir(evdir); end
fid = fopen(fullfile(evdir, 'cl_hours_rw_t0.txt'), 'w'); assert(fid > 0); P = @(varargin) say(fid, varargin{:});
assert(isfile(fullfile(pwd, 'employment.m')), 'cl_hours_rw_t0: run with CWD = auspac/blocks');
aus = fullfile(pwd, '..'); addpath(aus); addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
src = fullfile(aus, 'data', 'dbase_updated.mat'); tmp = [tempname() '.mat']; copyfile(src, tmp); dbc = onCleanup(@() delete(tmp)); %#ok<NASGU>
db = dseries(tmp); n = db.nobs; g = @(nm) col(db, nm); has = @(nm) ismember(nm, db.name);
mf = fullfile(aus, 'aux', 'model_facts.py'); [st, txt] = system(sprintf('python3 "%s" --stamp', mf));
P('cl_hours_rw_t0   run %s\nmodel_facts --stamp (status %d): %s\n', char(datetime('now')), st, strtrim(txt));
pv = @(nm) mfval(mf, nm);
sig = pv('au_ces_sigma'); ec = pv('au_ecm_pac_l'); L1 = pv('au_l_pac_L1'); L2 = pv('au_l_pac_L2'); L3 = pv('au_l_pac_L3');
dy = pv('au_l_dy'); ysr = pv('au_l_ygap_sr'); wq = pv('au_w_qn_nm'); rho = pv('au_l_hat_rho'); nrw = pv('au_n_rw');
P('live (model_facts): sigma %.4f | EC %.4f L1 %.4f L2 %.4f L3 %.4f dy %.4f ysr %.4f | w_qn_nm %.3f | hat rho %.3f | au_n_rw %.4f\n', sig, ec, L1, L2, L3, dy, ysr, wq, rho, nrw);
need = {'AU_L_MKT', 'AU_W', 'AU_PQ_NM', 'AU_Q_NM', 'AU_EFF_L', 'AU_LSTAR_MKT_L', 'AU_YHAT_NM_DEM', 'AU_Y_GAP'};
for k = 1:numel(need), assert(has(need{k}), 'cl_hours_rw_t0: dbase_updated lacks %s', need{k}); end
if has('AU_PROD_LAB'), prod = g('AU_PROD_LAB'); srcp = 'AU_PROD_LAB';
else, assert(has('AU_LSUP_L') && has('AU_NSUP_L')); prod = g('AU_EFF_L') + g('AU_LSUP_L') - g('AU_NSUP_L'); srcp = 'AU_EFF_L+AU_LSUP_L-AU_NSUP_L'; end
lag = @(x) [nan; x(1:end-1)];
ll = log(g('AU_L_MKT')); dl = [nan; diff(ll)]; dl1 = lag(dl); dl2 = lag(dl1); dl3 = lag(dl2);
mg = g('AU_YHAT_NM_DEM')/wq;                                           % the market gap (row 3.1's object), fraction
rwA = log(g('AU_W')) - log(g('AU_PQ_NM')) - prod;  RW = {'rwA FR-BDF w-pQ-e-h', rwA};
if has('AU_RW_L'), RW(end+1, :) = {'rwB the model''s AU_RW_L', g('AU_RW_L')}; end
gov = size(RW, 1);                                                     % the governing object: rwB when present, else rwA
% T0 is the LIVE joint's target in its long run (AU_L_O + AU_L_HAT, the hat -> the market gap since row 3.1; constant absorbed, the population hat
% term left out), NOT the dbase's AU_L_TARGET: the block's own AU_L_HAT history is forced by the Okun map on AU_U_GAP (employment.m:133), a different object.
T0 = lag(g('AU_LSTAR_MKT_L')) + mg; srct = 'rebuilt live form: AU_LSTAR_MKT_L(-1) + AU_YHAT_NM_DEM/au_w_qn_nm';
assert(nrw == 0, 'cl_hours_rw_t0: au_n_rw is not 0 on the record; T0 would omit a live term');
P('real-wage objects: %s (productivity from %s) | target T0: %s\n', strjoin(RW(:, 1)', ' ; '), srcp, srct);
d1 = sscanf(char(db.dates(1)), '%dQ%d'); kq = d1(1)*4 + d1(2) - 1 + (0:n-1)';
t0 = find(kq == 1996*4 + 1); assert(~isempty(t0), 'cl_hours_rw_t0: the dbase does not reach back to 1996Q2');
rows = (t0:n)'; cv = kq >= 2020*4 & kq <= 2021*4 + 3;
SM = {'1996Q2 on, full', rows; '1996Q2 on, ex 2020-21 (dummies) -- GOVERNING', rows; '1996Q2 to 2019Q4', rows(kq(rows) <= 2019*4 + 3)};
tt = (1:n)'/100;
% ---- PART 1 and PART 2: levels
Z1 = ll - (log(g('AU_Q_NM')) - g('AU_EFF_L')); Z2 = ll - T0;
LV = {'PART 1  FR-BDF eq.29: log L - (log Q_NM - EFF_L)', Z1; 'PART 2  model target: log L - T0', Z2};
for f = 1:size(LV, 1)
    P('\n=== %s\n', LV{f, 1});
    for r = 1:size(RW, 1)
        for wtr = [false true]
            X = RW{r, 2}; if wtr, X = [X tt]; end %#ok<AGROW>
            for s = [1 3]
                rr = SM{s, 2}; ok = rr(all(isfinite([LV{f, 2}(rr) X(rr, :)]), 2));
                [b, se, e] = nwols(LV{f, 2}(ok), [ones(numel(ok), 1) X(ok, :)], 8); adf = adft(e, 4);
                dX = [nan(1, size(X, 2)); diff(X)]; Zd = X; for k = -2:2, Zd = [Zd shiftk(dX, k)]; end %#ok<AGROW>
                okd = rr(all(isfinite([LV{f, 2}(rr) Zd(rr, :)]), 2)); [bd, sed] = nwols(LV{f, 2}(okd), [ones(numel(okd), 1) Zd(okd, :)], 8);
                P('  %-26s trend %d %-18s T %3d | beta OLS %+.4f (NW t %+5.2f, t vs -sigma %+5.2f) | DOLS %+.4f (t %+5.2f, vs -sigma %+5.2f) | ADF(4) %+.2f\n', ...
                  RW{r, 1}, wtr, SM{s, 1}(1:min(18, end)), numel(ok), b(2), b(2)/se(2), (b(2) + sig)/se(2), bd(2), bd(2)/sed(2), (bd(2) + sig)/sed(2), adf);
            end
        end
    end
end
% ---- PART 3: the host
y = dl - L1*dl1 - L2*dl2 - L3*dl3 - dy*[nan; diff(g('AU_Y_GAP'))] - ysr*g('AU_YHAT_NM_DEM');
gap = lag(T0) - lag(ll);
P('\n=== PART 3  the hours host, partial residual at the live L1/L2/L3/dy/ysr (expectation term left out)\n');
dec = '';
for r = 1:size(RW, 1)
    rw = RW{r, 2} - mean(RW{r, 2}(rows), 'omitnan'); rws = nan(n, 1); i0 = find(isfinite(rw), 1); rws(i0) = 0;
    for t = i0+1:n, rws(t) = rho*rws(t-1) + (1 - rho)*rw(t-1); end   % the hat slot: rws(t) = smoothed rw(t-1), unit long run
    for s = 1:3
        rr = SM{s, 2}; D = zeros(n, 0); if s == 2, ix = rr(cv(rr)); D = zeros(n, numel(ix)); for k = 1:numel(ix), D(ix(k), k) = 1; end, end
        % (a) EC held, contemporaneous target form
        ya = y - ec*gap; Xa = [ones(n, 1) ec*lag(rw) D]; ok = rr(all(isfinite([ya(rr) Xa(rr, 1:2)]), 2));
        [b, se] = nwols(ya(ok), Xa(ok, :), 4); ta0 = b(2)/se(2); taA = (b(2) + sig)/se(2);
        % (b) EC held, the hat timing
        Xb = [ones(n, 1) ec*lag(rws) D]; okb = rr(all(isfinite([ya(rr) Xb(rr, 1:2)]), 2)); [bb, seb] = nwols(ya(okb), Xb(okb, :), 4);
        % (c) EC free
        Xc = [ones(n, 1) gap lag(rw) D]; okc = rr(all(isfinite([y(rr) Xc(rr, 1:3)]), 2)); [bc, sec, ~, Vc] = nwols(y(okc), Xc(okc, :), 4);
        bet = bc(3)/bc(2); gr = [-bc(3)/bc(2)^2; 1/bc(2)]; seb_c = sqrt(gr'*Vc(2:3, 2:3)*gr);
        P('  %-26s %-46s T %3d | (a) beta %+.4f (t vs 0 %+5.2f, vs -sigma %+5.2f) | (b) hat timing %+.4f (t %+5.2f, vs -sigma %+5.2f) | (c) EC %+.3f (t %+5.2f), beta %+.4f (t %+5.2f, vs -sigma %+5.2f)\n', ...
          RW{r, 1}, SM{s, 1}, numel(ok), b(2), ta0, taA, bb(2), bb(2)/seb(2), (bb(2) + sig)/seb(2), bc(2), bc(2)/sec(2), bet, bet/seb_c, (bet + sig)/seb_c);
        if r == gov && s == 2
            if b(2) < 0 && abs(ta0) >= 1.96, dec = sprintf('(1) the leg at the ESTIMATE beta %+.4f (t %+.2f; vs -sigma %+.2f)', b(2), ta0, taA);
            elseif abs(ta0) < 1.96 && abs(taA) < 1.96, dec = sprintf('(2) NOT IDENTIFIED (beta %+.4f, t %+.2f; vs -sigma %+.2f): the anchor -%.4f may be imposed -- a ruling (row 3.2a)', b(2), ta0, taA, sig);
            else, dec = sprintf('(3) CLOSED BY MEASUREMENT (beta %+.4f, t %+.2f; vs -sigma %+.2f): the leg stays off, disclosed', b(2), ta0, taA); end
        end
    end
end
P('\nDECISION (rule in the header; PART 3(a), %s, ex-2020-21): %s\n', RW{gov, 1}, dec);
P('Reading a beta: a sustained +1 %% real wage moves the hours target by beta %% in the long run; FR-BDF imposes -0.53, ECB-BASE/ECB-MC -1.\n');
P('CL HOURS RW T0: DONE\n'); fclose(fid);
end

function say(fid, varargin), fprintf(fid, varargin{:}); fprintf(varargin{:}); end
function v = col(db, nm), v = db.(nm).data; v = v(:); end
function v = mfval(mf, nm)
[st, txt] = system(sprintf('python3 "%s" %s', mf, nm)); assert(st == 0, 'cl_hours_rw_t0: model_facts %s failed', nm);
tok = regexp(txt, 'value\s+([-0-9.eE+]+)', 'tokens', 'once'); assert(~isempty(tok), 'cl_hours_rw_t0: no value for %s', nm); v = str2double(tok{1});
end
function Z = shiftk(X, k), n = size(X, 1); Z = nan(size(X)); if k >= 0, Z(k+1:end, :) = X(1:n-k, :); else, Z(1:n+k, :) = X(1-k:end, :); end, end
function [b, se, e, V] = nwols(y, X, L)
b = X\y; e = y - X*b; Xe = X.*e; S = Xe'*Xe;
for l = 1:L, G = Xe(l+1:end, :)'*Xe(1:end-l, :); S = S + (1 - l/(L+1))*(G + G'); end
V = pinv(X'*X)*S*pinv(X'*X); se = sqrt(diag(V));
end
function t = adft(e, p)
de = diff(e); T = numel(de); Y = de(p+1:end); X = e(p+1:end-1);
for k = 1:p, X = [X de(p+1-k:T-k)]; end %#ok<AGROW>
b = X\Y; u = Y - X*b; s2 = (u'*u)/(numel(Y) - size(X, 2)); V = s2*pinv(X'*X); t = b(1)/sqrt(V(1, 1));
end
