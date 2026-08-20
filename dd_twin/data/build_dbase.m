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
%   AU_YER     — GDP cvm (au_gdp_cvm); AU_REST_DEM = AU_YER - AU_HH_COR so the
%                identity AU_YER = AU_HH_COR + AU_REST_DEM holds EXACTLY on data.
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

AU_REST_DEM = AU_YER - AU_HH_COR;

pi_au_q  = [NaN; 100*diff(log(T.au_cpi))];          % percent/quarter
i_nom_q  = T.au_cash_rate / 4;                       % percent/annum -> percent/quarter
r_real_q = i_nom_q - pi_au_q;
AU_I_GAP = r_real_q - mean(r_real_q, 'omitnan');

dbase = dseries([AU_HH_COR AU_HH_DIR AU_H_Q_YER AU_YER AU_REST_DEM AU_I_GAP], q1, ...
    {'AU_HH_COR','AU_HH_DIR','AU_H_Q_YER','AU_YER','AU_REST_DEM','AU_I_GAP'});

dbase.save(fullfile(root, 'dbase'), 'mat');
fprintf('build_dbase: %d obs %s..%s -> %s\n', dbase.nobs, ...
    char(dbase.dates(1)), char(dbase.dates(end)), fullfile(root, 'dbase.mat'));
end
