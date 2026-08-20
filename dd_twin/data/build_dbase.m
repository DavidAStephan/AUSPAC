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
%                so the identity AU_YER = AU_HH_COR + AU_IB_M + AU_REST_DEM holds
%                EXACTLY on data by construction.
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

AU_REST_DEM = AU_YER - AU_HH_COR - AU_IB_M - AU_IB_NM;

pi_au_q  = pi_au_q_pre;
i_nom_q  = T.au_cash_rate / 4;                       % percent/annum -> percent/quarter
r_real_q = i_nom_q - pi_au_q;
AU_I_GAP = r_real_q - mean(r_real_q, 'omitnan');

dbase = dseries([AU_HH_COR AU_HH_DIR AU_H_Q_YER AU_YER AU_REST_DEM AU_I_GAP AU_IB_M AU_PCOM_L AU_IB_NM AU_RKB_GAP], q1, ...
    {'AU_HH_COR','AU_HH_DIR','AU_H_Q_YER','AU_YER','AU_REST_DEM','AU_I_GAP','AU_IB_M','AU_PCOM_L','AU_IB_NM','AU_RKB_GAP'});

dbase.save(fullfile(root, 'dbase'), 'mat');
fprintf('build_dbase: %d obs %s..%s -> %s\n', dbase.nobs, ...
    char(dbase.dates(1)), char(dbase.dates(end)), fullfile(root, 'dbase.mat'));
for v = {'AU_IB_M','AU_PCOM_L','AU_I_GAP','AU_IB_NM','AU_RKB_GAP'}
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
