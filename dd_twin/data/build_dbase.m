function dbase = build_dbase()
% build_dbase — the dd-twin dseries bridge (register §1.-69 §3: scoped once, shared
% with the inversion-forecasting design). READ-ONLY over the production data chain:
% reads data/manual_data_quarterly.csv (the only source reaching 2026Q1), writes
% dd_twin/data/dbase.mat. Never touches the ll estimation data path.
%
% Pilot scope (consumption block): four series + the demand remainder for the GDP
% identity. Series construction notes:
%   AU_HH_COR  — household consumption, ABS 5206 HH FCE cvm (au_consumption_cvm);
%                the same series class production's b0_c was estimated on.
%   AU_HH_DIR  — real labour income proxy: au_coe / au_cpi. PILOT-ONLY driver,
%                disclosed; the twin's real income object is an estimation-plan
%                decision at the block's migration.
%   AU_H_Q_YER — trend quarterly output growth (log units): trailing 40q mean of
%                dlog(au_gdp_cvm). PILOT-ONLY construction, disclosed; the ll
%                model's dln_y_star is the structural analogue and the candidate
%                replacement when the supply side migrates.
%   AU_YER     — GDP cvm (au_gdp_cvm). AU_REST_DEM is the demand remainder, built
%                so the identity AU_YER = AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH +
%                AU_X - AU_M + AU_REST_DEM holds EXACTLY on data by construction.
%   AU_IB_M    — mining gross fixed capital formation, cvm, from
%                data/mining_investment_quarterly_cvm.csv (read-only; builders read
%                raw files). Demand-side, so it slots into the identity above.
%                Ends 2025Q4 — a quarter short of the consumption panel, which is
%                why every downstream range is DERIVED, not hardcoded.
%   AU_IB_NM   — non-mining business investment, cvm (au_nm_investment_cvm, already
%                on the manual panel). With AU_IB_M it composes the business
%                investment aggregate production reports as ln_IB.
%   AU_RKB_GAP — business user-cost gap proxy, PERCENT PER QUARTER, demeaned: the
%                real 10y rate (au_10y/4 - realised quarterly CPI inflation). The
%                kind-ll component of the non-mining investment target and the
%                analogue of production's rKB_hat, which sigma_nm = 0.5366 loads.
%                PILOT-ONLY construction, disclosed: production's user cost is a
%                real WACC built from the 10y, corporate spreads, depreciation and
%                the relative price of capital; none of those are in the bridge.
%                The /4 is the visible per-annum -> per-quarter bridge.
%   AU_PCOM_L  — log RBA commodity price index (GRCPAIAD) from
%                data/model_data_quarterly.csv (read-only). The I(1) driver of the
%                mining PAC target; production's pcom_level is the same object in
%                percent-class units (log-deviation x100).
%   AU_IH      — dwelling investment, cvm, from data/dwelling_data_quarterly.csv
%                (read-only; column I_dw_cvm_sa, 266 obs 1959Q3-2025Q4, aligned onto
%                the manual panel's quarter keys). Demand-side, so it JOINS the GDP
%                identity: AU_YER = AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH +
%                AU_REST_DEM. Ends 2025Q4, like mining — ranges stay DERIVED.
%   AU_N       — employment (persons, au_employment on the manual panel). NOT a
%                demand component: it is the host of the twin's labour block and
%                enters no identity.
%   AU_PQ      — the price level the twin's price block error-corrects onto:
%                au_cpi. OBJECT MISMATCH, disclosed — production's pQ_nm block is
%                the non-mining VA deflator, and the manual panel carries no VA
%                deflator. Consequences are stated in blocks/prices.mod.
%   AU_COE     — nominal compensation of employees (au_coe). Exogenous. With AU_YER
%                it forms the nominal unit labour cost log(AU_COE)-log(AU_YER) that
%                the price block's O-target is a markup over.
%   AU_PIW_GAP — wage-inflation gap, PERCENT PER QUARTER, demeaned: quarterly log
%                growth of compensation per employee (au_coe/au_employment) less its
%                sample mean. The kind-ll component that carries production's
%                DOMINANT price-target loading a_pQ_w = 0.4367 on pi_w_gap.
%                PILOT-ONLY construction, disclosed: production's pi_w_gap is wage
%                inflation against the model's own wage norm, not against a sample
%                mean.
%   AU_I_GAP   — real cash-rate gap, PERCENT PER QUARTER, demeaned. The stationary
%                kind-ll component of the pilot's composite PAC target (§1.-70
%                Step 1). Same object class as production's belief state i_gap,
%                which the frozen h_pac_c vector loads at -0.00202 — i.e. this is
%                the leg that carries consumption's forward monetary channel.
%                PILOT-ONLY construction, disclosed: au_cash_rate is percent per
%                ANNUM, so the /4 below is the visible unit bridge required by the
%                two-unit-classes doctrine; the ex-post real rate uses realised
%                quarterly CPI inflation rather than an expectation, and the
%                neutral rate is the sample mean rather than the model's ibar.

root = fileparts(mfilename('fullpath'));
csvpath = fullfile(root, '..', '..', 'data', 'manual_data_quarterly.csv');
T = readtable(csvpath);

d1 = T.date(1);
q1 = dates(sprintf('%dQ%d', year(d1), floor((month(d1)-1)/3)+1));

AU_YER    = T.au_gdp_cvm;
AU_HH_COR = T.au_consumption_cvm;
AU_HH_DIR = T.au_coe ./ T.au_cpi;

dlgdp = [NaN; diff(log(AU_YER))];
AU_H_Q_YER = NaN(size(dlgdp));
for t = 2:numel(dlgdp)
    w = max(2, t-39):t;
    AU_H_Q_YER(t) = mean(dlgdp(w), 'omitnan');
end

pi_au_q_pre = [NaN; 100*diff(log(T.au_cpi))];        % percent/quarter, used twice below

% --- mining block inputs (register §1.-70 Step 3). Both read-only, both aligned
% onto the manual panel's quarter keys; a missing quarter stays NaN and every
% downstream range is derived from lastobservedperiod rather than assumed.
qkey = @(d) year(d)*4 + floor((month(d)-1)/3);
mk   = qkey(T.date);

M         = readtable(fullfile(root, '..', '..', 'data', 'mining_investment_quarterly_cvm.csv'));
AU_IB_M   = align_on(qkey(M.date), M.mining_gfcf_cvm_q, mk);

P         = readtable(fullfile(root, '..', '..', 'data', 'model_data_quarterly.csv'));
pcom      = align_on(qkey(P.date), P.GRCPAIAD, mk);
AU_PCOM_L = log(pcom);

AU_IB_NM   = T.au_nm_investment_cvm;
i_10y_q    = T.au_10y / 4;                           % percent/annum -> percent/quarter
r_10y_q    = i_10y_q - pi_au_q_pre;
AU_RKB_GAP = r_10y_q - mean(r_10y_q, 'omitnan');

%   AU_I10Y_GAP— 10-year bond rate gap, PERCENT PER QUARTER, demeaned (au_10y/4 less
%                its sample mean). The twin's term structure error-corrects nothing:
%                it is an EXPECTATIONS-HYPOTHESIS identity on the policy path, so
%                this series exists to estimate against and to invert the term
%                premium out of, not to drive anything exogenously.
%   AU_S_GAP   — real exchange rate gap analogue, PERCENT, SIGN CONVENTION
%                NEGATIVE = APPRECIATION (production's `s_gap`). Built as
%                -100*(log(TWI) - mean), because the TWI rises when the AUD
%                appreciates and production's s_gap falls. ⚠ OBJECT MISMATCH,
%                disclosed: production's s_gap is a REAL exchange rate; this is the
%                NOMINAL trade-weighted index, because a real TWI needs a foreign
%                price LEVEL and the bridge carries only `us_pi`, an inflation rate
%                from which a level could only be cumulated off an arbitrary base.
%                Source `FXRTWI_full` (the spliced series, 225 obs from 1970Q2) —
%                ⚠ NOT `FXRTWI`, which the Step-4 prompt named and which holds only
%                14 observations (2023Q1-2026Q2); the prompt's "318 obs" was the
%                FILE's row count, not the series'.
%
% --- Step 4 blocks (register §1.-73): dwelling investment, employment, prices.
% Dwelling investment is the only one that arrives from outside the manual panel,
% and it carries its date as year/quarter columns rather than a date column.
D     = readtable(fullfile(root, '..', '..', 'data', 'dwelling_data_quarterly.csv'));
dkey  = D.year*4 + (D.quarter - 1);
AU_IH = align_on(dkey, D.I_dw_cvm_sa, mk);

AU_N   = T.au_employment;
% Nominal compensation PER EMPLOYEE — the wage block's host (§1.-74 Phase B). With
% AU_N it reconstitutes AU_COE through an identity, which is what makes unit labour
% cost, and therefore the price block's target, endogenous in both directions.
AU_W   = T.au_coe ./ T.au_employment;
AU_PQ  = T.au_cpi;
AU_COE = T.au_coe;

% Wage inflation per employee, percent/quarter, demeaned. Same unit class as
% AU_I_GAP and AU_RKB_GAP, so the target weights carry the SAME visible /100 bridge.
w_per_emp   = T.au_coe ./ T.au_employment;
pi_w_q      = [NaN; 100*diff(log(w_per_emp))];
AU_PIW_GAP  = pi_w_q - mean(pi_w_q, 'omitnan');


pi_au_q  = pi_au_q_pre;
i_nom_q  = T.au_cash_rate / 4;                       % percent/annum -> percent/quarter
r_real_q = i_nom_q - pi_au_q;
AU_I_GAP = r_real_q - mean(r_real_q, 'omitnan');

% --- trade block (register §1.-74 Phase C). Export and import volumes are ABS 5206
% chain-volume series already on data/model_data_quarterly.csv (267 obs to 2026Q1);
% world demand is the certified "demand addressed to Australia" observable built for
% the P3 cross-model work. ⚠ The Step-4 prompt marked trade data [assumed-absent] and
% said to find it first — found, and it was in the repo all along.
AU_X = align_on(qkey(P.date), P.A2304114F, mk);       % exports of goods and services, cvm
AU_M = align_on(qkey(P.date), P.A2304115J, mk);       % imports of goods and services, cvm

W        = readtable(fullfile(root, '..', '..', 'data', 'wdr_observable_q.csv'));
wq       = W.q;                                        % '1991Q1' style keys
wkey     = zeros(numel(wq),1);
for t = 1:numel(wq)
    ss = char(wq(t));
    wkey(t) = str2double(ss(1:4))*4 + str2double(ss(6)) - 1;
end
AU_WDR_L = align_on(wkey, W.ln_wdr_obs_x100/100, mk);  % log level of world demand

AU_YHAT_US = T.us_ygap;                                % US output gap, percent (manual panel)


% Domestic absorption — the import block's scale driver, and an identity on the demand
% side rather than a new observable: GDP less net exports.
AU_ABS = AU_YER - AU_X + AU_M;


% --- fiscal and supply blocks (register §1.-75). Government consumption completes the
% demand identity; the labour series give the twin its first SLACK objects.
AU_G = align_on(qkey(P.date), P.A2304080V, mk);        % govt final consumption expenditure, cvm

L        = readtable(fullfile(root, '..', '..', 'data', 'labour_macro_series.csv'));
lk       = qkey(L.date);
AU_U     = align_on(lk, L.unemployment_rate_sa, mk);           % unemployment rate, PERCENT
AU_LF    = align_on(lk, L.labour_force_000_sa, mk);            % labour force, thousands

% NAIRU proxy and potential output, BOTH pilot-only constructions and disclosed as
% such. The twin has no structural supply block; what it has is the same trailing-mean
% idiom AU_H_Q_YER already uses, applied to two objects:
%   u_bar     — a trailing 40q mean of the unemployment rate;
%   prod_trend— a trailing 40q mean of productivity GROWTH, CUMULATED (a trailing mean
%               of the productivity LEVEL would lag a trending series by ~20 quarters).
% Potential output is then potential employment x trend productivity, re-centred so the
% resulting gap is mean-zero over the sample — the level of a potential-output object
% built this way carries no information and the re-centring says so out loud.
AU_UBAR = NaN(size(AU_U));
for t = 1:numel(AU_U)
    w = max(1, t-39):t;
    AU_UBAR(t) = mean(AU_U(w), 'omitnan');
end
prod_l  = log(AU_YER) - log(AU_N);
dprod   = [NaN; diff(prod_l)];
gprod   = NaN(size(dprod));
for t = 2:numel(dprod)
    w = max(2, t-39):t;
    gprod(t) = mean(dprod(w), 'omitnan');
end
prod_tr = NaN(size(prod_l));
first_ok = find(isfinite(prod_l), 1);
prod_tr(first_ok) = prod_l(first_ok);
for t = (first_ok+1):numel(prod_l)
    if isfinite(gprod(t)), prod_tr(t) = prod_tr(t-1) + gprod(t); end
end
n_star_l   = log(AU_LF*1000 .* (1 - AU_UBAR/100));
ystar_raw  = n_star_l + prod_tr;
AU_YSTAR_L = ystar_raw + mean(log(AU_YER) - ystar_raw, 'omitnan');
AU_Y_GAP   = log(AU_YER) - AU_YSTAR_L;                 % FRACTION class (0.01 = 1pp)
AU_PROD_TR = prod_tr;   % TREND log labour productivity — the price block's target uses
                        % this rather than actual productivity (§1.-75; see prices.mod)
AU_U_GAP   = AU_U - AU_UBAR;                           % PERCENT class (pp)

% The demand identity now carries dwelling investment, net exports AND government
% consumption, so it is computed HERE, after every component it nets out exists. What
% is left is inventories plus the statistical discrepancy: measured at 2026Q1 it is
% -0.16% of GDP, against government consumption's 22.9% — i.e. the decomposition is
% checkable arithmetic, not an assumption. ⚠ Public investment is NOT separately
% identified: the remainder above is too small to contain it, so it already sits
% inside one of the investment series. Disclosed rather than double-counted.
AU_REST_DEM = AU_YER - AU_HH_COR - AU_IB_M - AU_IB_NM - AU_IH - AU_X + AU_M - AU_G;

% --- financial block (register §1.-74 Phase A). The long rate in the SAME unit class
% as AU_I_GAP (percent/quarter, demeaned), and the exchange rate in production's own
% sign convention.
AU_I10Y_GAP = i_10y_q - mean(i_10y_q, 'omitnan');
twi         = align_on(qkey(P.date), P.FXRTWI_full, mk);
ln_twi      = 100*log(twi);
AU_S_GAP    = -(ln_twi - mean(ln_twi, 'omitnan'));   % NEGATIVE = APPRECIATION

names = {'AU_HH_COR','AU_HH_DIR','AU_H_Q_YER','AU_YER','AU_REST_DEM','AU_I_GAP', ...
         'AU_IB_M','AU_PCOM_L','AU_IB_NM','AU_RKB_GAP','AU_IH','AU_N','AU_PQ', ...
         'AU_COE','AU_PIW_GAP','AU_I10Y_GAP','AU_S_GAP','AU_W', ...
         'AU_X','AU_M','AU_WDR_L','AU_YHAT_US','AU_ABS', ...
         'AU_G','AU_U','AU_UBAR','AU_U_GAP','AU_YSTAR_L','AU_Y_GAP','AU_PROD_TR'};
dbase = dseries([AU_HH_COR AU_HH_DIR AU_H_Q_YER AU_YER AU_REST_DEM AU_I_GAP ...
                 AU_IB_M AU_PCOM_L AU_IB_NM AU_RKB_GAP AU_IH AU_N AU_PQ ...
                 AU_COE AU_PIW_GAP AU_I10Y_GAP AU_S_GAP AU_W ...
                 AU_X AU_M AU_WDR_L AU_YHAT_US AU_ABS ...
                 AU_G AU_U AU_UBAR AU_U_GAP AU_YSTAR_L AU_Y_GAP AU_PROD_TR], q1, names);

dbase.save(fullfile(root, 'dbase'), 'mat');
fprintf('build_dbase: %d obs %s..%s -> %s\n', dbase.nobs, ...
    char(dbase.dates(1)), char(dbase.dates(end)), fullfile(root, 'dbase.mat'));
for v = {'AU_IB_M','AU_PCOM_L','AU_I_GAP','AU_IB_NM','AU_RKB_GAP','AU_IH','AU_N', ...
         'AU_PQ','AU_COE','AU_PIW_GAP','AU_I10Y_GAP','AU_S_GAP','AU_W', ...
         'AU_X','AU_M','AU_WDR_L','AU_YHAT_US','AU_ABS','AU_G','AU_U','AU_U_GAP','AU_Y_GAP'}
    x = dbase{v{1}}.data; ok = find(isfinite(x));
    fprintf('  %-10s observed %s..%s (%d obs)\n', v{1}, ...
        char(dbase.dates(ok(1))), char(dbase.dates(ok(end))), numel(ok));
end
end

function y = align_on(src_keys, src_vals, tgt_keys)
% align_on — put src_vals on the target quarter keys, NaN where the source has no
% observation. Deliberately not an interpolation: a missing quarter must stay
% visible as a NaN so the derived ranges shrink rather than the data being invented.
y = NaN(numel(tgt_keys), 1);
for t = 1:numel(tgt_keys)
    ix = find(src_keys == tgt_keys(t), 1);
    if ~isempty(ix), y(t) = src_vals(ix); end
end
end
