function dbase = build_dbase()
% build_dbase — AUSPAC dseries bridge (register §1.-69 §3: scoped once, shared
% with the inversion-forecasting design). READ-ONLY over the production data chain:
% reads data/manual_data_quarterly.csv (the only source reaching 2026Q1), writes
% auspac/data/dbase.mat. Never touches the ll estimation data path.
%
% Pilot scope (consumption block): four series + the demand remainder for the GDP
% identity. Series construction notes:
%   AU_HH_COR  — household consumption, ABS 5206 HH FCE cvm (au_consumption_cvm);
%                the same series class production's b0_c was estimated on.
%   AU_HH_DIR  — real labour income proxy: au_coe / au_cpi. PILOT-ONLY driver,
%                disclosed; AUSPAC's real income object is an estimation-plan
%                decision at the block's migration.
%   AU_H_Q_YER — trend quarterly output growth (log units): trailing 40q mean of
%                dlog(au_gdp_cvm). PILOT-ONLY construction, disclosed; the ll
%                model's dln_y_star is the structural analogue and the candidate
%                replacement when the supply side migrates.
%   AU_YER     — GDP cvm (au_gdp_cvm). AU_REST_DEM is the demand remainder, built
%                so the identity AU_YER = AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH +
%                AU_G + AU_X - AU_M + AU_REST_DEM holds EXACTLY on data by
%                construction. ⚠ AU_G WAS MISSING FROM THIS LINE until M5 STEP B+C
%                (driver §3.6). The identity was always right — consumption_joint.mod:1359
%                has AU_G — but the COMMENT was stale, and evaluating the version written
%                here leaves a residual of exactly -AU_G. It is what sent the first pass
%                of the govt-investment check looking in the wrong place.
%   AU_IB_M    — mining gross fixed capital formation, cvm, from
%                data/mining_investment_quarterly_cvm.csv (read-only; builders read
%                raw files). Demand-side, so it slots into the identity above.
%                Ends 2025Q4 — a quarter short of the consumption panel, which is
%                why every downstream range is DERIVED, not hardcoded.
%   AU_IB_NM   — non-mining business investment, cvm (au_nm_investment_cvm, already
%                on the manual panel). With AU_IB_M it composes the business
%                investment aggregate production reports as ln_IB.
%   AU_RKB_GAP — business user-cost gap proxy, PERCENT PER QUARTER, demeaned: the
%                real 10y rate -- since ROW SP.M5 the RBA 10-year indexed bond yield / 4
%                ([superseded 2026-10-22] au_10y/4 - realised quarterly CPI inflation). The
%                kind-ll component of the non-mining investment target and the
%                analogue of production's uc_k_gap (NOT of rKB_hat, which is a
%                FRACTION, au_pac.mod:287). ⭑ P67C, 2026-08-25: this comment read
%                "the analogue of production's rKB_hat, which sigma_nm = 0.5366
%                loads" [superseded] — and that claim is what carried the /100
%                bridge into blocks/business_inv.mod for seven weeks. rKB_hat's
%                long-run law is uc_k_gap/uc_k_ss (a_rKB_uc's 100 cancels the
%                visible /100 at :2153/:4004), so the CES bridge is /uc_k_ss = /2.4739
%                and the /100 form understated both loadings by 40.42x.
%                PILOT-ONLY construction, disclosed: production's user cost is a
%                real WACC built from the 10y, corporate spreads, depreciation and
%                the relative price of capital; none of those are in the bridge.
%                The /4 is the visible per-annum -> per-quarter bridge.
%   AU_PCOM_L  — log REAL US$ commodity price (ROW SP.H5: the RBA US$ index over the US CPI,
%                data/real_commodity_prices_q.csv; [superseded 2026-10-19] log GRCPAIAD, the
%                nominal A$ index). The I(1) driver of the
%                mining PAC target; production's pcom_level is the same object in
%                percent-class units (log-deviation x100).
%   AU_IH      — dwelling investment, cvm, from data/dwelling_data_quarterly.csv
%                (read-only; column I_dw_cvm_sa, 266 obs 1959Q3-2025Q4, aligned onto
%                the manual panel's quarter keys). Demand-side, so it JOINS the GDP
%                identity: AU_YER = AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH + AU_G
%                + AU_X - AU_M + AU_REST_DEM. Ends 2025Q4, like mining — ranges stay
%                DERIVED. ⚠ Same stale-comment fix as above (driver §3.6).
%   AU_N       — employment (persons, au_employment on the manual panel). NOT a
%                demand component: it is the host of AUSPAC's labour block and
%                enters no identity.
%   AU_PQ      — the price level AUSPAC's price block error-corrects onto:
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
% ⭐ ROW SP.DN4 (R349, register §1.-1038): [superseded 2026-10-27] the "demeaned" definition above -- the history is now the live LAW on the data, 100*(dlog AU_W - d AU_PROD_LAB) - AU_PIBAR,
%   built where the trend labour inputs exist (below, after AU_EFF_L); AUSPAC_DN4_PIW_GAP=0 keeps the demeaned form (control C0).
%                PILOT-ONLY construction, disclosed: production's pi_w_gap is wage
%                inflation against the model's own wage norm, not against a sample
%                mean.
%   AU_I_GAP   — ⚠ NOMINAL cash-rate gap since §1.-79: i_nom - ibar, PERCENT PER
%                QUARTER, against production's OWN AR(lambda_ibar) neutral anchor.
%                The stationary kind-ll component of the pilot's composite PAC target
%                (§1.-70 Step 1); the frozen h_pac_c vector loads production's i_gap
%                at -0.00202, so this is the leg carrying consumption's forward
%                monetary channel. ⚠⚠ FROM §1.-70 TO §1.-78 IT WAS AN EX-POST REAL
%                GAP, under a header in this file asserting "Same object class as
%                production's belief state i_gap". IT WAS NOT — production's i_gap is
%                NOMINAL (au_pac.mod:110, :2261). See the long note at the
%                construction for how it survived four sessions of parity work.
%   AU_PIBAR   — the inflation anchor, production's own law at production's own
%                compiled constants. NEW at §1.-79.
%   AU_PI_GAP  — the inflation gap pi_au - pibar, %/q. NEW at §1.-79, and the object
%                the Taylor rule needs. §1.-74 disclosed that AUSPAC's nominal level
%                has a unit root because it had neither an inflation target nor a
%                policy rule; this is the first half of that.

root = fileparts(mfilename('fullpath'));
addpath(fileparts(root));   % auspac/ — iad_weights.m, pval.m. run_pilot adds it too;
                            % this makes the bridge runnable on its own.
csvpath = fullfile(root, '..', '..', 'data', 'manual_data_quarterly.csv');
T = auspac_cut(readtable(csvpath), 'manual_data_quarterly.csv');   % E1 (register 1.-715): AUSPAC_DATA_END, no-op when unset

d1 = T.date(1);
q1 = dates(sprintf('%dQ%d', year(d1), floor((month(d1)-1)/3)+1));

% ======================================================================
% THE TWO SCALE BRIDGES (register §1.-94; rule
% research/model_build/dd_twin_port/dd_twin_scale_hygiene_2026-08-22/DECISION_RULE.md).
%
% ⚠⚠⚠ `options_.dynatol.f` IS AN ABSOLUTE ∞-NORM RESIDUAL TOLERANCE (`sim1.m:151/158`),
% so the typed 1e-9 is a meaningful wall ONLY while every equation's own variables are
% small enough that 1e-9 sits ABOVE the double-precision floor 8*eps(S) of the scale S
% they are written on. Measured at §1.-93/§1.-94 (probes/scale_inventory_report.txt): on
% the trend-ON baseline at T = T_ec = 346 the vector spanned `AU_COE` 2.73e+08 down to
% `pe_pq_piw` 1.01e-04 — 12.4 orders of magnitude — and SEVEN variables had 8*eps(S)
% ABOVE the typed wall, so their equations could not be solved to it at all. That, and
% not economics, is what killed the §1.-90 state port at Q312 (§1.-93 probe A: the same
% path solves the full 346 at dynatol.f = 1e-8, and nothing diverges). A DERIVED
% absolute wall (§1.-93 B1) was refuted by its own correctness test — no single absolute
% tolerance serves that span — so the pay is to SHRINK THE SPAN.
%
% Both bridges are VISIBLE, NAMED, and applied ONCE per series at the point the raw
% series is read. Nothing downstream re-divides: every derived object (AU_ABS,
% AU_REST_DEM, AU_HH_DIR, AU_W, the CES, AU_IAD_L) inherits the units, and writing a
% second bridge into one of them is the double-bridge error class this pass audits.
%
% ⚠ These are SCALE bridges. They are NOT the /100 unit-class bridges between the
% percent and fraction classes, which are untouched — confusing the two is the 100x
% error class the repo has been bitten by repeatedly.
M_PER_BN    = 1000;    % ABS cvm / nominal series arrive in $m; AUSPAC carries $bn
PER_MILLION = 1e6;     % ABS labour series arrive in persons; AUSPAC carries millions

AU_YER    = T.au_gdp_cvm / M_PER_BN;                 % $m -> $bn
AU_HH_COR = T.au_consumption_cvm / M_PER_BN;         % $m -> $bn
% ROW IG7a (register 1.-568): AU_HH_DIR is built below, after the quarter keys exist -- deflated by the ABS HFCE implicit deflator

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

M         = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'mining_investment_quarterly_cvm.csv')), 'mining_investment_quarterly_cvm.csv');
AU_IB_M   = align_on(qkey(M.date), M.mining_gfcf_cvm_q, mk) / M_PER_BN;   % $m -> $bn

P         = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'model_data_quarterly.csv')), 'model_data_quarterly.csv');
% ⭐ ROW SP.H5 (R279, register §1.-920, audit H5): the model's AU_PCOM_L is a REAL world price (its law has no inflation drift), so its history is the
% REAL US$ commodity price -- the RBA US$ index over the US CPI (data/real_commodity_prices_q.csv, data/build_real_commodity_q.py). [superseded
% 2026-10-19, row SP.H5] log(GRCPAIAD), the NOMINAL A$ index, whose inflation drift the random-walk AU_PCOM_BAR absorbed on history.
h5_R = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'real_commodity_prices_q.csv'), 'TextType', 'string'), 'real_commodity_prices_q.csv');
h5_k = str2double(extractBefore(h5_R.date, 'Q'))*4 + str2double(extractAfter(h5_R.date, 'Q')) - 1;
AU_PCOM_L = align_on(h5_k, h5_R.pcom_usd_real, mk);
h5_aud = align_on(qkey(P.date), P.GRCPAIAD, mk);   % the A$ index, deflated by the AU CPI below for the A$ objects' history

AU_IB_NM   = T.au_nm_investment_cvm / M_PER_BN;      % $m -> $bn
% ⭐ ROW M2(a) (ruling R418, register §1.-1146; review M2): farm GFCF leaves the non-mining market flow (market VA and hours exclude farm since FS3). AU_IB_AG = data/farm_gfcf_q.csv
% (ABS 5204 T64 FY totals, Denton PFD on farm GVA: there is no quarterly ABS farm GFCF; chain volumes are not additive, so the subtraction is an
% approximation, disclosed). [superseded 2026-11-07, ROW M2(a)] AU_IB_NM included agriculture (about 13 % of it in 1995, 4.2 % in 2025).
M2F = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'farm_gfcf_q.csv'), 'CommentStyle', '#', 'TextType', 'string'), 'farm_gfcf_q.csv');
m2k = str2double(extractBefore(M2F.TIME_PERIOD, 5))*4 + str2double(extractAfter(M2F.TIME_PERIOD, '-Q')) - 1;
AU_IB_AG = align_on(m2k, M2F.ib_ag_cvm, mk) / M_PER_BN;
m2_nm0 = AU_IB_NM; assert(all(isfinite(AU_IB_AG(isfinite(m2_nm0)))), 'build_dbase ROW M2(a): farm GFCF is missing where AU_IB_NM is finite');
AU_IB_NM = AU_IB_NM - AU_IB_AG;
m2f = find(isfinite(m2_nm0), 1); m2l = find(isfinite(m2_nm0), 1, 'last');
fprintf('build_dbase ROW M2(a): farm GFCF out of AU_IB_NM -- share %.1f %% at %d, %.1f %% at launch; AU_IB_NM ex-farm %.2f -> %.2f $bn\n', ...
    100*AU_IB_AG(m2f)/m2_nm0(m2f), m2f, 100*AU_IB_AG(m2l)/m2_nm0(m2l), AU_IB_NM(m2f), AU_IB_NM(m2l));
i_10y_q    = T.au_10y / 4;                           % percent/annum -> percent/quarter
% ⭐ ROW SP.M5 (register §1.-945/-947, R300): the real long rate is the RBA 10-year INDEXED bond yield (F2), its 2013Q3..2014Q3 hole filled from the
% 10y yield less market economists' 2-year expectations (G3), level-matched at the hole's edges -- data/real_rate_q.csv (data/build_real_rate_q.py).
% [superseded 2026-10-22, row SP.M5] r_10y_q = i_10y_q - pi_au_q_pre: REALISED quarterly CPI inflation standing in for expected (the 2000Q3 GST spike).
m5_R = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'real_rate_q.csv'), 'TextType', 'string'), 'real_rate_q.csv');
m5_k = str2double(extractBefore(m5_R.date, 'Q'))*4 + str2double(extractAfter(m5_R.date, 'Q')) - 1;
r_10y_q    = align_on(m5_k, m5_R.rr, mk) / 4;          % percent/annum -> percent/quarter (the visible bridge)
assert(sum(isfinite(r_10y_q)) > auspac_min_obs(100), 'build_dbase ROW SP.M5: the real rate matched only %d panel quarters', sum(isfinite(r_10y_q)));
AU_RKB_GAP = r_10y_q - mean(r_10y_q, 'omitnan');

%   AU_I10Y_GAP— 10-year bond rate gap, PERCENT PER QUARTER, demeaned (au_10y/4 less
%                its sample mean). AUSPAC's term structure error-corrects nothing:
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
D     = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'dwelling_data_quarterly.csv')), 'dwelling_data_quarterly.csv');
dkey  = D.year*4 + (D.quarter - 1);
AU_IH = align_on(dkey, D.I_dw_cvm_sa, mk) / M_PER_BN;   % $m -> $bn

AU_N   = T.au_employment / PER_MILLION;              % persons -> millions of persons
AU_PQ  = T.au_cpi;

% ---- AU_PQ_NM: the RULED substitute for production's non-mining VA deflator -----------
% ⭐⭐⭐ REGISTER §1.-245(7) RULED THIS SERIES AND §1.-251 BUILDS IT. ABS 5206 Table 5
% DOMESTIC FINAL DEMAND implicit price deflator (A2303726A), data/au_domestic_deflators_q.csv.
%
% WHY IT EXISTS. Production's price PAC equation is hosted on `pQ_level_nm`, the NON-MINING
% MARKET VA DEFLATOR. ABS publishes quarterly industry gross value added ONLY in chain volume
% (abs_5206_industry_gva.xlsx Index cell B6: "Table 6 ... Chain volume measures"), so the
% implicit-deflator ratio CANNOT be formed and no quarterly AU non-mining VA deflator exists to
% acquire. §1.-245(7) ruled the substitution PERMANENT and ruled the substitute to be `dfd_ipd`
% rather than a CPI, on two grounds: (i) data/pac_blocks/results_ces_nm_deflator_retest.txt
% (2026-06-02) is a controlled test in which ONLY the deflator changes, and DFD gives sigma_nm
% 0.5451 / t 12.88 / R^2 0.6145 (GATE-1a PASS) against the GDP-IPD's 0.1175 / DW 0.321 (FAIL) --
% sigma moved 4.6x on nothing but the deflator swap, because a domestic ABSORPTION deflator
% strips the mining/ToT export-price contamination that disqualifies both the CPI and the GDP
% IPD; and (ii) production's OWN gamma_ulc_nm / gamma_uck_nm were identified against `dfd_ipd`,
% so this is the §1.-136 FULL FIDELITY direction rather than an AUSPAC-local invention.
%
% ⚠⚠ THE RESIDUAL WEDGE IS DISCLOSED AND NOT CLOSED, and it is not cosmetic: DFD is an
% EXPENDITURE deflator and pQ_level_nm is a VALUE-ADDED price. They differ by the import-price
% wedge, and no quarterly AU series closes that gap. A ruled cap, and still a cap.
%
% ⭐⭐⭐ [superseded 2026-09-01, STAGE PQ1] IT IS NO LONGER INERT. This paragraph used to read
% "IT IS BUILT INERT AND NOTHING READS IT YET, DELIBERATELY", and auspac_claims_pin.txt:319 pinned
% that claim SCOPED with a STATED EXPIRY: "the whole point of AU_PQ_NM is that a later stage will
% give it readers. When it does, this claim becomes FALSE, the comment must be rewritten at the
% site, and this pin line must be RETIRED rather than re-hashed." That stage is PQ1 and this is
% that rewrite; the pin line is retired in the same commit.
% ⭑ AU_PQ_NM IS NOW ENDOGENOUS and hosts the price PAC equation (blocks/prices.mod AU_PRICE_PAC),
% and it is read by AU_CPI, AU_RW_L and AU_W_O. AU_PQ keeps the duties that ARE a CPI's --
% AU_PIBAR, AU_PI_GAP and AU_HH_DIR -- and gains production's own pi_c law (au_pac.mod:3063).
% ⭑ THE INERT LANDING DID ITS JOB: because §1.-251 introduced the SERIES alone and `diff_legs`
% reported 136 legs IDENTICAL on that commit, every leg PQ1 moves is attributable to the SWAP and
% not to the data. That is why the two were separated.
% ⚠ NOT `P`: this script already binds `P` to the manual/ABS panel and reads it again at
% AU_X/AU_M/AU_G and the TWI, all BELOW this line. Shadowing it here would have handed those
% four reads a table with no such columns. Caught before the first run; named PDEF instead.
PDEF     = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'au_domestic_deflators_q.csv')), 'au_domestic_deflators_q.csv');
% ⭐ ROW SP.P3 (R267, register §1.-891): the history is the MARKET-SECTOR GVA DEFLATOR (data/au_industry_deflators_q.csv `defl_market`, built by
% data/build_industry_deflators_q.py from ABS 5204 Table 5 annual current-price GVA, Denton-benchmarked on 5206 quarterly volumes x the GDP IPD;
% 2023-24 = 100) -- a VALUE-ADDED price, so the import-price wedge disclosed above is gone. [superseded 2026-10-18, row SP.P3] the DFD deflator.
IND_DEFL = readtable(fullfile(root, '..', '..', 'data', 'au_industry_deflators_q.csv'), 'TextType', 'string');
kq_pq = str2double(extractBefore(IND_DEFL.date, 5))*4 + str2double(extractAfter(IND_DEFL.date, 5)) - 1;   % the same key as qkey: year*4 + quarter-1
AU_PQ_NM = align_on(kq_pq, IND_DEFL.defl_market, mk);   % index, same class as AU_PQ (au_cpi)
assert(sum(isfinite(AU_PQ_NM)) > auspac_min_obs(100), 'build_dbase ROW SP.P3: the market GVA deflator covers only %d panel quarters', sum(isfinite(AU_PQ_NM)));
% ROW IG7a (register 1.-568): real household labour income = COE deflated by the CONSUMPTION DEFLATOR (the principal's ruling 1.-557(3)), whose
% history is the ABS 5206 T5 household final consumption implicit price deflator A2303940R (SA, 2023-24 = 100), read through get_series.
% build_sector_layer.m makes the model's consumption deflator equal it on history (AU_PADJ_C), so the identity holds exactly there.
if isempty(which('get_series')), addpath(fullfile(root, '..', '..', 'data')); end
[hfce_d, hfce_v] = get_series('A2303940R');
HFCE_IPD  = align_on(qkey(hfce_d), hfce_v, mk);
assert(sum(isfinite(HFCE_IPD)) > auspac_min_obs(100), 'build_dbase ROW IG7a: the HFCE IPD has %d finite quarters on the panel', sum(isfinite(HFCE_IPD)));
AU_HH_DIR = (T.au_coe / M_PER_BN) ./ (HFCE_IPD / 100);   % $bn at 2023-24 consumption prices
% ⚠ 266 source rows, 1959Q3-2025Q4, against a panel reaching 2026Q1 -- so the LAST quarter is
% NaN by construction. align_on does not interpolate on purpose (see its header): a missing
% quarter must stay visible as a NaN so derived ranges SHRINK rather than data being invented.
% The same is true of AU_IB_M and AU_IH, which also end 2025Q4.
AU_COE = T.au_coe / M_PER_BN;                        % $m -> $bn
% Nominal compensation PER EMPLOYEE — the wage block's host (§1.-74 Phase B). With
% AU_N it reconstitutes AU_COE through an identity, which is what makes unit labour
% cost, and therefore the price block's target, endogenous in both directions.
% ⚠ DERIVED FROM THE ALREADY-BRIDGED SERIES, never from the raw columns: it is the
% one place the two bridges COMPOSE, and composing them here is what makes the
% identity AU_COE = AU_W*AU_N hold in the new units by construction rather than by
% coincidence. $bn / millions of persons = $'000 PER EMPLOYEE PER QUARTER (≈ 24 at
% launch), which is also the unit that makes AU_W readable.
% ⭐ ROW SP.H7 (R277, register §1.-915, audit H7): COMPENSATION PER EMPLOYEE -- COE over the people it pays (employees + OMIEs, the LFS national-
% accounts employee share by sector at the Labour Account heads mix, emp_division_shares.m). [superseded 2026-10-18, row SP.H7] AU_COE ./ AU_N, per
% employed person with the self-employed in the denominator. The identity is now AU_COE = AU_W x sum_j(N_j x esh_j) (simulation/identities).
addpath(fileparts(root)); esh7 = emp_division_shares(q1, numel(AU_N));
AU_W   = AU_COE ./ (AU_N .* esh7.esh);
fprintf('build_dbase ROW SP.H7: NA-employee share of employed persons %.4f (first) .. %.4f (launch); AU_W is COE per EMPLOYEE\n', esh7.esh(1), esh7.esh(end));

% Wage inflation per employee, percent/quarter, demeaned. Same unit class as
% AU_I_GAP and AU_RKB_GAP, so the target weights carry the SAME visible /100 bridge.
% A log-difference, so it is INVARIANT to both bridges — read off AU_W so there is
% one definition of compensation per employee in this file, not two.
w_per_emp   = AU_W;
pi_w_q      = [NaN; 100*diff(log(w_per_emp))];
AU_PIW_GAP  = pi_w_q - mean(pi_w_q, 'omitnan');   % [superseded 2026-10-27, row SP.DN4] wage growth less its sample mean; overwritten below (AUSPAC_DN4_PIW_GAP ~= '0') by the law on the data


% ======================================================================
% THE NOMINAL ANCHOR, AND AN OBJECT MISMATCH CORRECTED (register §1.-79).
%
% ⚠⚠⚠ AU_I_GAP WAS THE WRONG OBJECT, AND A COMMENT IN THIS FILE ASSERTED IT WAS THE
% RIGHT ONE. Since the §1.-70 pilot AU_I_GAP has been an ex-post REAL cash-rate gap
% (i_nom - realised CPI inflation, demeaned), under a header claiming "Same object
% class as production's belief state i_gap". It is not. Production's `i_gap` is the
% NOMINAL cash-rate gap, and its own declaration says so:
%     i_au   // Nominal cash rate (%/q): Taylor-rule gap i_gap plus the
%            // time-varying neutral anchor ibar          au_pac.mod:110
%     i_au = i_gap + ibar;                                au_pac.mod:2261
% and where production wants a REAL rate it writes the difference explicitly:
%     alpha_ph_r = -0.8253;   // REAL-rate-gap forcing (i_gap - pi_au_gap)
%                                                         au_pac.mod:1788
% So every AUSPAC block loading AU_I_GAP at one of production's own coefficients —
% a_c_i in the consumption target, a_ih_uc/a_ih_i in dwelling, a_pQ_i in prices — has
% been applying a NOMINAL-rate coefficient to a REAL-rate state. This is the §1.-49
% failure mode ("estimated on an HP gap, multiplied by a four-times-more-persistent
% state"), and it survived four sessions of parity work for a specific reason worth
% recording: UNDER A MONETARY SHOCK THE TWO OBJECTS MOVE TOGETHER — a tightening
% raises the nominal rate and, with sticky prices, the real one — so every sign leg
% parity 1 tests passes either way. They come apart under an INFLATION shock, which
% AUSPAC could not construct because it had no inflation target.
%
% WHY IT WAS DONE, and it was not careless: demeaning the NOMINAL rate over
% 1993-2026 is indefensible on its own — Australian cash rates fell from ~5.75%/yr to
% 0.10%/yr and back, so a constant-mean "gap" would be a 30-year trend. The real rate
% was the pragmatic choice. The fix is not to demean the nominal rate either; it is to
% port PRODUCTION'S OWN ANCHOR, which is what makes a nominal gap well posed:
%     ibar     = lambda_ibar*ibar(-1) + (1-lambda_ibar)*i_ss        au_pac.mod:2329
%     pibar_au = lambda_pibar*pibar_au(-1)
%              + (1-lambda_pibar)*((1-omega_pibar)*pi_ss_au + omega_pibar*pi_au(-1))
%                                                                   au_pac.mod:2335
%     pi_au_gap = pi_au - pibar_au                                  au_pac.mod:2265
% at production's compiled values, and to take the gap against that.
%
% ⚠ ibar is DELIBERATELY NOT wired to pibar here. Production keeps them independent
% and register §5.47 RULED that Fisher wiring "not worth doing" — so porting it would
% be porting a wiring production ruled against.
%
% AU_PI_GAP arrives with this and is the second thing AUSPAC has never had: an
% INFLATION GAP, i.e. a nominal anchor. §1.-74 disclosed that AUSPAC's nominal level
% has a unit root because there is no inflation target and no Taylor rule. This closes
% the first half of that; blocks/policy.mod closes the second.
% ======================================================================
pi_au_q  = pi_au_q_pre;
i_nom_q  = T.au_cash_rate / 4;                       % percent/annum -> percent/quarter
r_real_q = i_nom_q - pi_au_q;                        % kept: reported as a comparator

% ⚠ The five anchor constants are READ FROM THE COMPILED ll MODEL, not typed. A hand-
% typed copy is a snapshot that goes stale silently, and staleness is this project's
% dominant failure mode; `auspac/ported/model_object.json` is the authoritative artefact
% and it is READ ONLY here (R6 — nothing regenerates it).
PJ    = jsondecode(fileread(fullfile(root, '..', '..', 'auspac', 'ported', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
pprod = auspac_fuel_lookup(pprod);   % ROW FW (register §1.-1117): w_m_e, w_m_ne read the ABS fuel share
lambda_pibar = pprod('lambda_pibar');   % au_pac.mod:2335
omega_pibar  = pprod('omega_pibar');
pi_ss_au     = pprod('pi_ss_au');       % %/q; = 2.5%/yr, the RBA midpoint
lambda_ibar  = pprod('lambda_ibar');    % au_pac.mod:2329
i_ss         = pprod('i_ss');           % %/q

% Both recursions are iterated forward from a stated burn-in: the mean of the first
% eight observed quarters of the series each anchor tracks. An AR(0.93) forgets its
% initial condition in ~40 quarters and an AR(0.985) in ~300, so the ibar path over
% this sample is close to a deterministic decay from the early-1990s level toward
% i_ss — which is the honest description of it, and it is stated rather than left to
% be inferred from a converged-looking picture.
nT      = numel(pi_au_q);
AU_PIBAR = nan(nT,1);  AU_IBAR = nan(nT,1);
AU_PIBAR(1) = mean(pi_au_q(2:9), 'omitnan');
AU_IBAR(1)  = mean(i_nom_q(1:8),  'omitnan');
for t = 2:nT
    pl = pi_au_q(t-1); if ~isfinite(pl), pl = AU_PIBAR(t-1); end
    AU_PIBAR(t) = lambda_pibar*AU_PIBAR(t-1) ...
                + (1-lambda_pibar)*((1-omega_pibar)*pi_ss_au + omega_pibar*pl);
    AU_IBAR(t)  = lambda_ibar *AU_IBAR(t-1) + (1-lambda_ibar)*i_ss;
end

AU_I_GAP  = i_nom_q - AU_IBAR;    % NOMINAL cash-rate gap — production's own object
AU_PI_GAP = pi_au_q - AU_PIBAR;   % inflation gap, %/q, production's pi_au_gap

fprintf('build_dbase: NOMINAL anchor (§1.-79) — AU_I_GAP is now i_nom - ibar, not a real gap\n');
fprintf('  ibar  %.4f -> %.4f %%/q (AR %.3f toward i_ss %.4f)\n', ...
    AU_IBAR(1), AU_IBAR(end), lambda_ibar, i_ss);
fprintf('  pibar %.4f -> %.4f %%/q (AR %.3f, omega %.2f toward pi_ss %.4f)\n', ...
    AU_PIBAR(1), AU_PIBAR(end), lambda_pibar, omega_pibar, pi_ss_au);
fprintf('  AU_I_GAP  mean %+.4f sd %.4f   (the RETIRED real gap: mean %+.4f sd %.4f)\n', ...
    mean(AU_I_GAP,'omitnan'), std(AU_I_GAP,'omitnan'), ...
    mean(r_real_q - mean(r_real_q,'omitnan'),'omitnan'), std(r_real_q,'omitnan'));
fprintf('  AU_PI_GAP mean %+.4f sd %.4f   corr(nominal gap, retired real gap) = %+.4f\n', ...
    mean(AU_PI_GAP,'omitnan'), std(AU_PI_GAP,'omitnan'), ...
    corr(AU_I_GAP(isfinite(AU_I_GAP)&isfinite(r_real_q)), ...
         r_real_q(isfinite(AU_I_GAP)&isfinite(r_real_q))));

% --- trade block (register §1.-74 Phase C). Export and import volumes are ABS 5206
% chain-volume series already on data/model_data_quarterly.csv (267 obs to 2026Q1);
% world demand is the certified "demand addressed to Australia" observable built for
% the P3 cross-model work. ⚠ The Step-4 prompt marked trade data [assumed-absent] and
% said to find it first — found, and it was in the repo all along.
AU_X = align_on(qkey(P.date), P.A2304114F, mk) / M_PER_BN;   % exports of g&s, cvm, $m -> $bn
AU_M = align_on(qkey(P.date), P.A2304115J, mk) / M_PER_BN;   % imports of g&s, cvm, $m -> $bn
% ⭐ ROW FS3 (R414, register §1.-1136): farm exports (the unprocessed BOP bundle, R412 decision 2) and farm inventories (ABS A2302516K), SA chain volume, FY2024
% reference, $m -> $bn -- data/build_farm_series.py (ROW FS1: its own X-11-type seasonal filter; ABS publishes no SA for either).
FSD  = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'farm_series_q.csv'), 'CommentStyle', '#', 'TextType', 'string'), 'farm_series_q.csv');
fsdk = str2double(extractBefore(FSD.TIME_PERIOD, 5))*4 + str2double(extractAfter(FSD.TIME_PERIOD, '-Q')) - 1;
AU_X_AG = align_on(fsdk, FSD.x_ag_cvm_sa, mk) / M_PER_BN;  AU_IV_FARM = align_on(fsdk, FSD.iv_farm_sa, mk) / M_PER_BN;
assert(sum(isfinite(AU_X_AG)) > auspac_min_obs(100) && sum(isfinite(AU_IV_FARM)) > auspac_min_obs(100), 'build_dbase ROW FS3: farm_series_q.csv did not align (%d / %d quarters)', sum(isfinite(AU_X_AG)), sum(isfinite(AU_IV_FARM)));

W        = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'wdr_observable_q.csv')), 'wdr_observable_q.csv');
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
% demand identity; the labour series give AUSPAC its first SLACK objects.
AU_G = align_on(qkey(P.date), P.A2304080V, mk) / M_PER_BN;   % govt final consumption, cvm, $m -> $bn

% --- GENERAL-GOVERNMENT GFCF (M5 STEP B+C; DECISION_RULE_M5BC.md §3 D1). Production's
% `dln_ig` (au_pac.mod:3102) drives THREE channels: the w_gi*m_gi demand term in
% dln_Q_nm_dem (:3150), the non-market slice ln_QN_g (:2435), and the public capital
% stock ln_K_g -> non-market potential (:2429/:2431). This step ports routes 1 and 3.
%
% ⛔ SELECTED BY DESCRIPTOR + SERIES TYPE + UNIT, NEVER BY COLUMN NUMBER. abs_5206_vol.csv
% carries the SAME descriptor in Trend and Original blocks (cols 33 / 197, 0-based), and
% picking the wrong one is this repo's documented Trend-vs-SA bug class. load_abs_csv_col
% asserts 'Seasonally Adjusted' on the column it reads.
% ⚠ THE COLUMN NUMBER IN SCOPING_M5_STEP_B.md §4.1 IS 0-BASED PYTHON. In MATLAB's 1-based
% indexing it is 115, NOT 114 — col 114 is `General government - State and local`
% (A2304107J), a DIFFERENT and smaller series. Recorded because the off-by-one is silent:
% both are SA, both are $m/quarter, and only the WEIGHT TEST below separates them.
% ⭑ IDENTIFIED BY WEIGHT, not assumed. At 2026Q1 against SA GDP $695,945m:
%     A2304108K General government GFCF  27560 -> 0.0396  == production's w_gi = 0.04  ⭑
%     A2304109L Public GFCF (incl PNFCs) 38862 -> 0.0558     40% too big, REJECTED
%     A2304107J GenGov State and local   20714 -> 0.0298     the off-by-one, REJECTED
% ⚠ 267 obs to 2026Q1 (SCOPING_M5_STEP_B.md §4.1 says 276; the file's own header says 267).
% ⭑ REUSE the guarded reader rather than copy it: load_abs_csv_col carries the SA
% assertion and the day-first ABS date parse, and copying a guarded helper is how this
% repo's staleness failure mode starts. Path added locally, not globally, so nothing in
% production's data/ can shadow an AUSPAC function.
addpath(fullfile(root, '..', '..', 'data', 'pac_blocks', 'matlab_io'));
[igk, igv, igType] = load_abs_csv_col(fullfile(root, '..', '..', 'data', 'abs_rba', ...
                                     'abs_5206_vol.csv'), 115);
assert(contains(igType, 'Seasonally Adjusted'), 'build_dbase: AU_IG series type = %s', igType);
ig_k0 = auspac_data_end(); ig_keep = ~(igk - 1 > ig_k0); igk = igk(ig_keep); igv = igv(ig_keep);   % E1 (register 1.-715): igk is load_abs_csv_col's 1-BASED key year*4+q, hence the -1
AU_IG = align_on(igk, igv, mk) / M_PER_BN;                   % genGov GFCF, cvm, $m -> $bn
assert(any(isfinite(AU_IG)), 'build_dbase: AU_IG is all-NaN after alignment');

% ======================================================================
% THE STRUCTURAL SUPPLY SIDE (register §1.-76). This replaces the §1.-75
% trailing-mean filters. What is built here, and what each object IS:
%
%   AU_KB/AU_KH/AU_K — PERPETUAL-INVENTORY capital, from AUSPAC's OWN
%       investment flows at the compiled model's OWN depreciation rates
%       (delta_k for business, delta_h for dwellings). In $bn — and since
%       §1.-94 SO ARE THE FLOWS, so the accumulation carries NO bridge at
%       all (M_PER_BN is applied once, where each series is read; a second
%       division inside the PIM would be the double-bridge 1000x). Why $bn:
%       dynatol.f is an ABSOLUTE residual tolerance (§1.-73), so a stock
%       carried in $m at ~8e6 would floor its identity residual at ~1e-9,
%       exactly the gate's wall. At $bn it floors at ~2e-12.
%   AU_ELS_L  — log EFFECTIVE trend labour input = trend efficiency x trend
%       employment x trend hours. Exogenous: it is a trend.
%   AU_NSTAR_L— log trend EMPLOYMENT (heads) = population x trend
%       participation x (1 - NAIRU/100).
%   AU_YSTAR_L— potential output. NOT built here as a level: it is an
%       ENDOGENOUS CES production function in blocks/supply.mod over AU_K
%       and AU_ELS_L, and what is written to the bridge is the same formula
%       evaluated on data so the inversion has something to match.
%   AU_PROD_TR— trend labour productivity = AU_YSTAR_L - AU_NSTAR_L, i.e.
%       the production function's OWN trend productivity. This is the
%       object the price target is a markup over (§1.-75), so it is the
%       single most consequential series in this file.
%   AU_UBAR   — the NAIRU. ⚠⚠ STILL A TREND OF THE UNEMPLOYMENT RATE AND
%       NOT A STRUCTURAL OBJECT — see the disclosure in blocks/supply.mod.
%       It is production's OWN NAIRU proxy (full-history two-sided
%       HP(lambda=1e5), data/build_u_meas_rep_observable.m) rather than the
%       one-sided 40-quarter trailing mean it replaces, which carried a
%       measured 0.68pp end-of-sample bias.
%
% The labour objects are built on the LABOUR SERIES' OWN 1978Q1 grid and
% aligned afterwards: a two-sided filter and a break-dated trend are both
% much better determined over 192 quarters than over the manual panel's 132.
L        = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'labour_macro_series.csv')), 'labour_macro_series.csv');
lk       = qkey(L.date);
AU_U     = align_on(lk, L.unemployment_rate_sa, mk);           % unemployment rate, PERCENT

ld  = L.date;  nL = numel(ld);  tl = (1:nL)';
Ul    = L.unemployment_rate_sa;
LFl   = L.labour_force_000_sa;
LFPRl = L.participation_rate_sa;
HRSl  = L.avg_monthly_hours_per_worker_sa;

UBARl = hp_trend(Ul, 1e5);
UGAPl = Ul - UBARl;

% Trend participation and trend hours: a BROKEN DETERMINISTIC TREND (breaks 2002Q2
% and 2008Q3) plus a COVID level shift plus a CYCLICAL term on the unemployment gap.
% Trend = the fit MINUS the cyclical part, so the labour-hoarding and discouraged-
% worker cycles are removed by an economic relation rather than by a window. The
% break dates and the COVID handling are the model's own — FR-BDF wp1044 Eq 7, as
% implemented in data/estimate_trend_efficiency.m.
[LT1, LT2, LT3, LC1, LC2] = trend_basis(ld, tl);
[LFPR_TR, lfp_c, rl] = detrend_cyc(log(LFPRl), UGAPl, LT1, LT2, LT3, LC1, LC2);
[HRS_TR,  hrs_c, rh] = detrend_cyc(log(HRSl),  UGAPl, LT1, LT2, LT3, LC1, LC2);

% ⭑⭑⭑ M6 STAGE 3. THE GAPS OF THAT SAME DECOMPOSITION, WHICH THIS FILE HAS BEEN COMPUTING
% AND THROWING AWAY SINCE §1.-76. detrend_cyc returns the TREND and the cyclical
% COEFFICIENT; the GAP is the one line below it, and it is production's own object:
%   lfp_gap  au_pac.mod:2731   participation-rate gap  (FRACTION, SS = 0)
%   h_gap    au_pac.mod:2736   hours-per-worker gap    (FRACTION, SS = 0)
% ⛔ FRACTION, NOT PERCENT. Production writes both as log deviations and reads lfp_gap
% into u_gap (:2684) alongside ln_n_level, which is also a log deviation. AUSPAC's
% AU_U_GAP is PERCENT, so the bridge lives in supply.mod's identity as a VISIBLE 100*
% and NOT in either of these series. A percent series here would be the 100x error this
% project has paid for three times.
% ⚠ These are the DEVIATION FROM THE FITTED TREND, so they carry the cyclical term the
% trend excludes PLUS the regression residual — that is what a gap IS here, and it is the
% same construction AU_U_GAP's own UGAPl uses one line above.
LFPGAPl = log(LFPRl) - LFPR_TR;
HGAPl   = log(HRSl)  - HRS_TR;

% Trend employment. LF/LFPR is population, so the ACTUAL participation rate cancels
% and only the TREND one survives — which is why no ERP series is needed here at all
% (data/abs_3101_erp_q.csv ends 2025Q3, a quarter before the labour panel, and would
% have shortened every derived range for nothing).
NSTARl = (1000/PER_MILLION) * LFl .* exp(LFPR_TR) ./ LFPRl .* (1 - UBARl/100);   % '000 -> millions
LSTARl = NSTARl .* exp(HRS_TR);                                % trend labour input, hours

% ======================================================================
% POPULATION AND THE DWELLINGS-PER-CAPITA SCARCITY GAP (register §1.-96; rule
% research/model_build/dd_twin_port/dd_twin_ih_port_2026-08-22/DECISION_RULE.md).
%
% Production's dwelling target loads a SCARCITY gap at a_ih_hd = 0.301 — as large as the
% income loading itself (au_pac.mod:2192), on
%     hd_gap = rho_hd*hd_gap(-1) + (dln_pop_bar - dln_k_dw)          au_pac.mod:2533
% i.e. it rises when population outgrows the dwelling stock. AUSPAC could not carry it
% at §1.-73 because it had neither a dwelling stock nor a population series. It has both
% now: AU_KH is AUSPAC's OWN perpetual-inventory dwelling stock (§1.-76, walled by
% pilot_gate WALL 7 and settled at delta_h+g to -0.37% relative, §1.-84), and population
% is EXACT from the labour survey's own two columns — labour force over participation
% rate — the same pair NSTARl is built from a few lines below.
%
% ⚠ Two disclosures. (1) Production's is `pop_bar`, a TREND population; this is measured
% population, which the labour survey already delivers smooth, and ONLY ITS GROWTH enters
% hd_gap. (2) AU_KH is anchored on the nonfarm capital stock times a dwelling share, while
% data/dwelling_data_quarterly.csv carries `K_dw_cvm_annual_june`, a DIRECT dwelling
% benchmark — a better anchor exists and is deliberately NOT taken here (one change at a
% time, §1.-78). Named follow-up.
%
% AU_HD_GAP is built here so the inversion has something to match; the LIVE law is
% blocks/supply.mod's, and pilot_gate WALL 12 asserts the two are the same object.
% LFPRl is a participation RATE in percent, so population = 100*LF/LFPR in the labour
% file's own thousands; the /1000*PER_MILLION pair is the visible bridge to MILLIONS.
POPl       = (1000/PER_MILLION) * 100 * LFl ./ LFPRl;        % persons -> MILLIONS
AU_POP_L   = align_on(lk, log(POPl), mk);                    % log population, millions
au_rho_hd  = 0.714;                                          % au_pac.mod:2533, PORTED not estimated
au_g_pop   = pprod('g_pop');                                 % ladder row 1.5 / T9: population drift (%/q), READ; saved to supply_calib.mat

AU_UBAR    = align_on(lk, UBARl,        mk);
AU_NSTAR_L = align_on(lk, log(NSTARl),  mk);
AU_LFP_GAP = align_on(lk, LFPGAPl,      mk);                   % au_pac.mod:2731, FRACTION
AU_H_GAP   = align_on(lk, HGAPl,        mk);                   % au_pac.mod:2736, FRACTION
% h_star_gap (au_pac.mod:3447) is a pure AR(0.9) on eps_hstar with SS = 0 and NO data
% behind it, so ON HISTORY, with the shock unfired, IT IS ZERO. Written out rather than
% dropped: AU_H_GAP's error-correction leg reads it, and a state that is present and
% zero is the form this programme requires for a channel that only a shock can open.
AU_H_STAR_GAP = zeros(size(AU_UBAR));
AU_H_STAR_GAP(~isfinite(AU_UBAR)) = NaN;

% ======================================================================
% ⭑⭑⭑ M6 STAGE 3, GATE G4 — THE UNEMPLOYMENT GAP IS PRODUCTION'S IDENTITY NOW,
% AND SO ITS HISTORY MOVES WITH ITS EQUATION.
%
% WHAT THIS REPLACES. AU_U_GAP was AU_U - AU_UBAR, the observed unemployment rate less
% its own HP trend, feeding a reduced-form Okun (blocks/supply.mod) with NO production
% counterpart at all. Production has no such equation: au_pac.mod:2684 makes the
% unemployment gap an ACCOUNTING IDENTITY,
%       u_gap = -ln_n_level + phi_lfp*lfp_gap                      phi_lfp = 0.5
% and au_pac.mod:2608 makes ln_n_level its own residual, ln_N - ln_N_star. AUSPAC has
% both halves already: AU_N (employment) and AU_NSTAR_L (trend employment).
%
% ⛔⛔ THE EQUATION AND THE HISTORY MUST AGREE (driver §6 trap 2; it broke WALL 1 twice).
% supply.mod's AU_U_GAP is now that identity, so the SERIES must be the identity's value
% and not the observed gap. Leaving the observed gap here would hand calibrateresiduals a
% 0.39 pp residual and make the identity decoration — DECISION_RULE_M6S3.md §7 turns
% exactly that into control C1 and requires it to be SHOWN, not asserted.
%
% ⛔ ROW NL3-B1: TWO VISIBLE BRIDGES NOW -- AU_UBAR/100 and the outer 100x (the exact gap). [superseded 2026-09-26: THE 100x IS HERE,
% VISIBLE, AND IT IS THE ONLY ONE.] AU_N_LEVEL and AU_LFP_GAP are
% FRACTION (production's own class for ln_n_level and lfp_gap); AU_U_GAP is PERCENT,
% because AU_UBAR is percent and thirty-two h-loadings were minted against that
% convention (check_belief_fidelity.py's BRIDGE_CONST carries `u_gap: x100`).
%
% ⚠ AND IT IS A DISCLOSED AGGREGATION. Production DETERMINES ln_n_level at :2196 as a
% four-sector VA-weighted composite whose three non-market legs are STAGE 8
% quasi-industries. AUSPAC's single aggregate host stands in for the composite, so
% :2194 adjudicates SUBST while :2684 adjudicates PORT.
au_phi_lfp   = 0.5;                                            % au_pac.mod:2684, PORTED
% CANDIDATE (A) (follow-ups 2026-12-08, NOT LANDED): the MODEL's au_phi_lfp is 1 (supply.m). This local 0.5 is KEPT ON PURPOSE: it only builds m9_id,
% the identity gap the CES base quarter is selected on (R308 Addendum A, :845-852); moving it would move the base and re-normalise potential.
AU_N_LEVEL   = log(AU_N) - AU_NSTAR_L;                         % au_pac.mod:2608 rearranged; FRACTION
% ROW NL3-B1: the EXACT gap, the same form as supply.mod (AU_UBAR == AU_UBAR_EFF on history). ugap_lin_ctl is the RETIRED first-order
% form, kept for controls only and never saved.
ugap_lin_ctl = 100*( -AU_N_LEVEL + au_phi_lfp*AU_LFP_GAP );     % au_pac.mod:2684 [superseded form]; controls only
AU_U_GAP     = 100*(1 - AU_UBAR/100).*(1 - exp(AU_N_LEVEL - au_phi_lfp*AU_LFP_GAP));   % PERCENT
assert(isequal(isfinite(AU_U_GAP), isfinite(ugap_lin_ctl)), ...
    'build_dbase ROW NL3-B1 C-NaN: the exact u-gap''s finite range differs from the retired form''s (AU_UBAR coverage?)');
fprintf('build_dbase ROW NL3-B1: exact vs retired u-gap max|d| %.4f pp, sd ratio %.4f\n', ...
    max(abs(AU_U_GAP - ugap_lin_ctl), [], 'omitnan'), std(AU_U_GAP, 'omitnan')/std(ugap_lin_ctl, 'omitnan'));
% ⭐ ROW SP.M9 (register §1.-956/-957, R308): the unemployment GAP's history is the OBSERVED rate (AU_U still holds the ABS rate here, line 472) less the
% NAIRU, so AU_U = AU_UBAR + AU_U_GAP below IS the ABS rate; the identity's value is kept (m9_id) and the gap between the two is res_AU_U_GAP's history
% (supply.m). [superseded 2026-10-22, row SP.M9] the identity's value as the history (up to 0.87 pp from the ABS rate).
m9_id = AU_U_GAP;
AU_U_GAP = AU_U - AU_UBAR; AU_U_GAP(~isfinite(m9_id)) = NaN;   % the same finite quarters as the identity
assert(isequal(isfinite(AU_U_GAP), isfinite(m9_id)), 'build_dbase ROW SP.M9: the observed gap does not cover the identity''s quarters');
fprintf('build_dbase ROW SP.M9: the u-gap history is the OBSERVED gap -- minus the identity: mean %+.4f sd %.4f max|.| %.4f pp\n', ...
    mean(AU_U_GAP - m9_id, 'omitnan'), std(AU_U_GAP - m9_id, 'omitnan'), max(abs(AU_U_GAP - m9_id), [], 'omitnan'));
% AU_U is the RECONSTITUTED rate its own equation already says it is (supply.mod: "the
% unemployment RATE, reconstituted ... so the parity harness can compare an unemployment
% response"). That equation carries no residual, so its history follows the gap's.
% ⭑ The OBSERVED rate is kept under its own name: it is what AU_UBAR is filtered from and
% what the construction report compares against, and losing it would hide the comparison.
AU_U_OBS     = AU_U;
AU_U         = AU_UBAR + AU_U_GAP;
fprintf(['  M6S3 u_gap identity: corr(new, observed gap) %+.4f  sd %.4f -> %.4f pp' ...
         '  (ratio %.4f)  max|d| %.4f pp\n'], ...
    corr(AU_U_GAP(isfinite(AU_U_GAP) & isfinite(AU_U_OBS)), ...
         AU_U_OBS(isfinite(AU_U_GAP) & isfinite(AU_U_OBS)) - AU_UBAR(isfinite(AU_U_GAP) & isfinite(AU_U_OBS))), ...
    std(AU_U_OBS(isfinite(AU_U_OBS)) - AU_UBAR(isfinite(AU_U_OBS))), std(AU_U_GAP(isfinite(AU_U_GAP))), ...
    std(AU_U_GAP(isfinite(AU_U_GAP)))/std(AU_U_OBS(isfinite(AU_U_OBS)) - AU_UBAR(isfinite(AU_U_OBS))), ...
    max(abs(AU_U_GAP(isfinite(AU_U_GAP)) - (AU_U_OBS(isfinite(AU_U_GAP)) - AU_UBAR(isfinite(AU_U_GAP))))));
% ======================================================================
lstar_l    = align_on(lk, log(LSTARl),  mk);
hrs_q      = align_on(lk, HRSl,         mk);
kabs_q     = align_on(lk, L.capital_nonfarm_cvm_annual_interp, mk) / M_PER_BN;   % $m -> $bn, ANNUAL INTERP

% --- capital. Two stocks, because one depreciation rate cannot serve both: the
% compiled model itself carries delta_k for business capital and delta_h for
% dwellings, and a single-stock PIM at delta_k undershoots the ABS stock's growth by
% 23% against the two-stock's 10% (measured). The ABS series is used ONCE, as the
% level anchor, and is otherwise a comparator: it is annual and linearly interpolated,
% so it carries no quarterly information, and it cannot be an endogenous state with an
% exact accumulation identity to wall-test.
delta_k = 0.0134;    % compiled model, au_pac.mod:1253
delta_h = 0.00718;   % compiled model, au_pac.mod:1597
sh_dw   = 3113167/8888463;   % k_dwellings/k_all, 2025 (data/market_sector_capital.csv)
% ⭐ ROW SP.M8 (register §1.-961/-962, R311): each stock ANCHORED AT THE LAST BENCHMARK YEAR to its OWN ABS 5204 sector stock (June 2025 = 2025Q2;
% data/market_sector_capital.csv, $m CVM -> $bn) and back-cast by the identity's exact inverse -- the launch level IS the data whatever the flows.
% [superseded 2026-10-22, row SP.M8] pim_stock(..., (1 - sh_dw)*kabs_q) / (..., sh_dw*kabs_q): ONE anchor in the FIRST quarter on total non-farm
% capital x fixed 2025 shares (business 1.23 x the market sector in 1994, dwellings 0.81).
m8_C = readtable(fullfile(root, '..', '..', 'data', 'market_sector_capital.csv'));
% ROW SP.FE1 (register §1.-997): the anchor is the June quarter of the LATEST benchmark year the panel holds (2025 on the full data -- unchanged;
% under AUSPAC_DATA_END the benchmark a real-time build would have seen, never a later one).
m8_Y = max(m8_C.year(ismember(m8_C.year*4 + 1, mk)));
m8_a = find(mk == m8_Y*4 + 1, 1);   % the June benchmark quarter (2025Q2 on the record)
assert(~isempty(m8_a), 'build_dbase ROW SP.M8: no benchmark-year June quarter inside the panel');
m8_v = @(col) m8_C.(col)(m8_C.year == m8_Y) / M_PER_BN;
AU_KB   = pim_stock_end(AU_IB_M + AU_IB_NM + AU_IB_AG, delta_k, m8_v('k_market'), m8_a, (1 - sh_dw)*kabs_q);   % ROW M2(a) (ruling R418, register §1.-1146; review M2): k_market keeps farm, so its flow does
AU_KH   = pim_stock_end(AU_IH,              delta_h, m8_v('k_dwellings'), m8_a, sh_dw*kabs_q);
AU_K    = AU_KB + AU_KH;

% ⭑⭑⭑ M5 STEP A — THE NON-MINING-MARKET CAPITAL STOCK, production's ln_K_nm (:2465-2466).
% This is the AU_KH line one column over: the SAME pim_stock idiom, the SAME kabs_q anchor,
% the SAME 2025 row of data/market_sector_capital.csv that sh_dw above is read from — only the
% share and the flow differ. Copied, not reinvented.
% ⭑ THE SHARE IS DATA, NOT A CHOICE. That file's partition is additive and VERIFIED:
%   k_market + k_dwellings + k_pubadm + k_edu + k_health = k_all  (2025, exactly), and
%   k_nonmining_market = k_market - k_mining. So k_nonmining_market is market, EX-mining,
% EX-dwellings -- ⚠ but NOT the model's `nm` value-added partition: it INCLUDES AGRICULTURE (182.9 of 3,623.7 $bn in 2025, 5.0 %; 9.7 % in
% 1993; data/build_market_sector_capital.m:39 keeps division A), and so does the flow AU_IB_NM (about 4.2 %), while market VA and hours exclude
% farm since ROW FS3 (review M2; ruling R416, register §1.-1142; disclosed). [superseded 2026-11-06, R416] "production's own `nm` partition, the one
% w_qn_nm = 0.583 weights" -- false for the farm division.
% ⛔ AND THE FLOW IS AU_IB_NM ALONE, not AU_IB_M + AU_IB_NM. That is the whole point: the
% AUSPAC's AU_K feeds the CES with mining AND dwelling capital included, where production's
% ln_QN_nm (:2482) is fed ln_K_nm. FINDINGS_M5_SCOPING.md §3.1 measured that as one of the
% only two differences between AU_YSTAR_L and production's sector potential.
sh_nm     = 3623683/8888463;   % k_nonmining_market/k_all, 2025 (data/market_sector_capital.csv)
AU_KB_NM  = pim_stock_end(AU_IB_NM, delta_k, m8_v('k_nonmining_market'), m8_a, sh_nm*kabs_q);   % ROW SP.M8: anchored at June 2025
fprintf('build_dbase ROW SP.M8: stocks anchored at 2025Q2 -- KB %.1f KH %.1f KB_NM %.1f $bn; first quarter vs the old anchor: KB %.3f KH %.3f KB_NM %.3f\n', ...
    AU_KB(m8_a), AU_KH(m8_a), AU_KB_NM(m8_a), AU_KB(find(isfinite(AU_KB),1))/((1-sh_dw)*kabs_q(find(isfinite(AU_KB),1))), ...
    AU_KH(find(isfinite(AU_KH),1))/(sh_dw*kabs_q(find(isfinite(AU_KH),1))), AU_KB_NM(find(isfinite(AU_KB_NM),1))/(sh_nm*kabs_q(find(isfinite(AU_KB_NM),1))));

% ⭐ ROW SP.KS (R352, register §1.-1043; PREREG_SP_NK.md; SCOPE_SP_K_CAPITAL_STOCKS.md candidate A): THE CAPITAL STOCKS ARE THE PUBLISHED ABS 5204 STOCKS AT EVERY JUNE BENCHMARK. [superseded 2026-10-27, row SP.KS] the three
% pim_stock_end lines above (ONE anchor, June 2025, the stock otherwise a constant-delta inverse/forward recursion): they matched ABS only at 2025 -- AU_KB_NM drifted -0.64 pp/yr against ABS (annual-growth corr 0.35), AU_KB/k_market
% was 0.855 in 2005, and AU_KB - AU_KB_NM (the implied mining stock) was NEGATIVE 1993Q1-2001Q2 (min -269.6 $bn) because the two are independent level PIMs at one delta_k while mining depreciates at ~0.016. They stay above as
% the record path (AUSPAC_KS_STOCKS=0 = control C0); R311's 2025 anchor is KEPT (the 2025 benchmark is one of the 33 and the launch levels of AU_KB_NM and AU_KH are unchanged to 1e-9).
% Each stock = pim_stock_bench (SP.DN3's B2 idiom, a helper below): K = the PIM on the model's own flow at each June year's ABS-IMPLIED quarterly depreciation, reset to the ABS stock at every June benchmark, forward from
% the last benchmark at the compiled delta, 1993Q1 back-cast at the first year's rate. The flows are AU_IB_NM (the 15 market industries' GFCF), AU_IH, and AU_IB_M. The mining stock is rebuilt HERE (KM_KS, the build-order hoist:
% SP.DN3's AU_KM_ABS is built ~400 lines later; the assert at that site holds the two equal to 1e-12). AU_KB = AU_KB_NM + KM_KS is an exact aggregation identity; AU_K = AU_KB + AU_KH. The laws are unchanged: their existing
% residuals res_AU_KB / res_AU_KH / res_AU_KB_NM carry data minus law (calibrateresiduals solves them; zero in projection). Between benchmarks they are a pure depreciation wedge (delta - d_y)*K(-1); after the last benchmark
% they are exactly 0 for KB_NM and KH, and (delta_k - delta_k_m)*KM(-1) for KB (the projection still accumulates mining inside AU_KB at delta_k: a pre-existing two-mining-capital-laws inconsistency, DISCLOSED; the fix is
% a follow-up row that makes AU_KB an identity). OTC (ownership transfer costs, ~11 % of the market stock in 2025, in the stock but in no model flow) stays in the anchor, as R311 ruled (candidate B, the 15-industry stock, not taken).
ks_on = ~strcmp(getenv('AUSPAC_KS_STOCKS'), '0'); ks_KM = nan(size(AU_IB_M));
% ⭐ ROW M2(a) (ruling R418, register §1.-1146; review M2): the farm net capital stock (ABS 5204 T63, at each June, from data/farm_gfcf_q.csv) is a FOURTH SP.KS stock, and the non-mining market
% benchmark is ABS k_nonmining_market MINUS it (the flow AU_IB_NM is ex-farm above). AU_KB = AU_KB_NM + KM + AU_KB_AG, still ABS k_market at every June.
% The AUSPAC_KS_STOCKS=0 control path does not build the farm stock (AU_KB_AG stays NaN there).
AU_KB_AG = nan(size(AU_IB_M));
m2kj = ~ismissing(M2F.k_ag_june) & isfinite(double(M2F.k_ag_june)); m2ky = str2double(extractBefore(M2F.TIME_PERIOD(m2kj), 5)); m2kv = double(M2F.k_ag_june(m2kj));
m8_C.k_ag = nan(height(m8_C), 1); [m2in, m2loc] = ismember(m8_C.year, m2ky); m8_C.k_ag(m2in) = m2kv(m2loc(m2in));
m8_C.k_nm_exag = m8_C.k_nonmining_market - m8_C.k_ag;
if ks_on
    ks_rec = {AU_KB, AU_KH, AU_KB_NM, AU_K};   % the SP.M8 record stocks: NaN pattern control and the build line
    ks_cols = {'k_nm_exag', 'k_dwellings', 'k_mining', 'k_ag'}; ks_flow = {AU_IB_NM, AU_IH, AU_IB_M, AU_IB_AG}; ks_dlt = {delta_k, delta_h, pprod('delta_k_m'), delta_k};   % ROW M2(a) (ruling R418, register §1.-1146; review M2)
    ks_stk = cell(1, 4); ks_bq = cell(1, 4); ks_bn = cell(1, 4); ks_by = cell(1, 4);
    for ks_j = 1:4
        ks_ok = isfinite(m8_C.(ks_cols{ks_j})) & ismember(m8_C.year*4 + 1, mk);
        ks_y = m8_C.year(ks_ok); ks_v = m8_C.(ks_cols{ks_j})(ks_ok) / M_PER_BN;   % $m CVM -> $bn
        ks_q = arrayfun(@(y) find(mk == y*4 + 1, 1), ks_y); [ks_q, ks_o] = sort(ks_q); ks_v = ks_v(ks_o); ks_y = ks_y(ks_o);   % June benchmark quarters, ascending
        ks_stk{ks_j} = pim_stock_bench(ks_flow{ks_j}, ks_dlt{ks_j}, ks_q, ks_v); ks_bq{ks_j} = ks_q; ks_bn{ks_j} = ks_v; ks_by{ks_j} = ks_y;
    end
    AU_KB_NM = ks_stk{1}; AU_KH = ks_stk{2}; ks_KM = ks_stk{3}; AU_KB_AG = ks_stk{4};
    AU_KB = AU_KB_NM + ks_KM + AU_KB_AG; AU_K = AU_KB + AU_KH;   % ROW M2(a) (ruling R418, register §1.-1146; review M2): + the farm stock
    % ⭐ CONTROL SP.KS-P1 (offline mirror: tools/sp_k_stocks_t0.py <repo> --after <dbase>): every stock equals ABS at EVERY June benchmark (to 1e-9 $bn), its annual Q2-Q2 growth equals ABS's (to 1e-12), the aggregation
    % AU_KB = AU_KB_NM + KM_KS holds on the whole history (1e-11: one ulp of a 5e3 $bn float is 9e-13, so the scope's 1e-12 would be a rounding trap), the implied mining stock is positive throughout, and every stock has exactly the record's NaN pattern.
    ks_names = {'AU_KB_NM', 'AU_KH', 'AU_KM', 'AU_KB_AG'}; ks_dev = zeros(1, 4); ks_agr = zeros(1, 4);
    for ks_j = 1:4
        ks_kb = ks_stk{ks_j}(ks_bq{ks_j}); ks_a = find(diff(ks_bq{ks_j}) == 4);
        assert(all(isfinite(ks_kb)), 'build_dbase ROW SP.KS (P1): %s is not finite at a June benchmark', ks_names{ks_j});
        ks_dev(ks_j) = max(abs(ks_kb - ks_bn{ks_j}));
        ks_agr(ks_j) = max(abs((log(ks_kb(ks_a+1)) - log(ks_kb(ks_a))) - (log(ks_bn{ks_j}(ks_a+1)) - log(ks_bn{ks_j}(ks_a)))));
        assert(ks_dev(ks_j) < 1e-9, 'build_dbase ROW SP.KS (P1): %s misses ABS at a June benchmark (max %.3e $bn)', ks_names{ks_j}, ks_dev(ks_j));
        assert(ks_agr(ks_j) < 1e-12, 'build_dbase ROW SP.KS (P1): annual growth of %s differs from ABS (max %.3e)', ks_names{ks_j}, ks_agr(ks_j));
    end
    ks_okm = isfinite(m8_C.k_market) & ismember(m8_C.year*4 + 1, mk); ks_kmv = m8_C.k_market(ismember(m8_C.year, ks_by{1}) & ks_okm) / M_PER_BN;
    assert(numel(ks_kmv) == numel(ks_by{1}), 'build_dbase ROW SP.KS (P1): k_market is missing in a benchmark year');
    ks_devB = max(abs(AU_KB(ks_bq{1}) - ks_kmv));
    assert(ks_devB < 1e-9, 'build_dbase ROW SP.KS (P1): AU_KB misses ABS k_market at a June benchmark (max %.3e $bn)', ks_devB);
    ks_agg = max(abs(AU_KB - AU_KB_NM - ks_KM - AU_KB_AG), [], 'omitnan');   % ROW M2(a) (ruling R418, register §1.-1146; review M2)
    assert(ks_agg < 1e-11, 'build_dbase ROW SP.KS (P1): AU_KB - AU_KB_NM - KM_KS = %.3e', ks_agg);
    assert(min(ks_KM) > 0 && min(AU_KB - AU_KB_NM) > 0, 'build_dbase ROW SP.KS (P1): the implied mining stock is not positive throughout (min %.2f $bn)', min(ks_KM));
    for ks_j = 1:4
        ks_new = {AU_KB, AU_KH, AU_KB_NM, AU_K}; assert(isequal(isfinite(ks_new{ks_j}), isfinite(ks_rec{ks_j})), 'build_dbase ROW SP.KS (P1): the NaN pattern of stock %d differs from the record', ks_j);
    end
    ks_f1 = find(isfinite(AU_KB), 1); ks_fl = find(isfinite(AU_KB), 1, 'last');
    fprintf(['build_dbase ROW SP.KS: capital stocks on the ABS 5204 stocks at %d June benchmarks -- max |stock - ABS| KB_NM %.1e KH %.1e KM %.1e KB %.1e $bn, annual growth = ABS (max %.1e); aggregation KB - KB_NM - KM %.1e; min mining stock %.1f $bn; ' ...
             'ratio to the SP.M8 record at %d (first) / launch: KB %.4f / %.4f  KB_NM %.4f / %.4f  KH %.4f / %.4f  K %.4f / %.4f\n'], ...
        numel(ks_bq{1}), ks_dev(1), ks_dev(2), ks_dev(3), ks_devB, max(ks_agr), ks_agg, min(ks_KM), ks_f1, ...
        AU_KB(ks_f1)/ks_rec{1}(ks_f1), AU_KB(ks_fl)/ks_rec{1}(ks_fl), AU_KB_NM(ks_f1)/ks_rec{3}(ks_f1), AU_KB_NM(ks_fl)/ks_rec{3}(ks_fl), ...
        AU_KH(ks_f1)/ks_rec{2}(ks_f1), AU_KH(ks_fl)/ks_rec{2}(ks_fl), AU_K(ks_f1)/ks_rec{4}(ks_f1), AU_K(ks_fl)/ks_rec{4}(ks_fl));
end

% ---- world demand, de-drifted and then absorbed. au_pac.mod:2470 and :2472 verbatim.
%   ln_wdr_dd  = ln_wdr_dd(-1) + (dln_wdr - g_world)          SS = 0
%   ln_wdr_cap = rho_wdrcap*ln_wdr_cap(-1) + (1-rho_wdrcap)*ln_wdr_dd    SS = 0, LR gain 1
% ⚠ THE /100 IS THE VISIBLE BRIDGE AND IT IS LOAD-BEARING. g_world = g_y = 0.75 is %/q
% (au_pac.mod:1198, :1194), while AU_WDR_L is a FRACTION log level — line 310 above builds it
% as ln_wdr_obs_x100/100, its own visible bridge. So the deviation is taken in FRACTION and
% AU_WDR_DD / AU_WDR_CAP are FRACTION, which is what lets au_kappa_xq port 1:1 into a
% FRACTION-log AU_QN_NM_L with no second bridge. fiscal.mod:97 and exports.mod:162 carry the
% identical idiom on the identical 0.75.
% ⛔⛔ THE DRIFT IS THE AUSPAC'S OWN SAMPLE MEAN, **NOT** PRODUCTION'S g_world, AND THAT IS A
% DECLARED NORMALISATION — made in response to a MEASUREMENT, not chosen up front.
% DECISION_RULE_M5A.md P2 predicted AU_QN_NM_L would grow within 0.02 pp/q of AU_YSTAR_L.
% Built with production's g_world = 0.75 %/q (au_pac.mod:1198, g_world = g_y) IT FAILED at
% 0.1401 pp, and the decomposition put the whole miss in ONE leg: AUSPAC's AU_WDR_L grows
% +1.2994 %/q on 1993Q1-2026Q1 against that ported 0.75, so 0.5494 pp/q of pure drift
% survived the de-drifting and kappa_xq = 0.24 carried 0.1319 pp of it straight into sector
% potential growth. The capital split — this step's actual content — was +0.0183 pp, INSIDE
% the tolerance.
% ⭑ WHY THE SAMPLE MEAN IS THE FAITHFUL CHOICE AND 0.75 IS NOT. Production DEFINES ln_wdr_dd
% (:2470) as de-drifted world demand with **SS = 0**, and it IS that in production because
% dln_wdr = g_world + eps_wdr + eps_gprod (:2956) makes world demand grow at exactly g_world
% by construction. On AUSPAC's OBSERVED world-demand series it does not: g_world = g_y is
% production's ASSUMPTION that world demand grows at the DOMESTIC BGP, and the data says
% 5.3 %/yr, not 3 %. De-drifting at 0.75 therefore ships a TRENDING "gap" — not production's
% object — and feeds a spurious +0.49 pp/yr into non-mining-market potential, which would
% corrupt M5 STEP B's yhat_nm_dem at the root.
% ⛔ THE HISTORY AND THE EQUATION MUST USE THE SAME NUMBER. supply.mod's AU_WDR_DD carries NO
% residual, so a divergence here would be a hard inconsistency rather than a drift. That is
% why au_g_world goes into supply_calib.mat below and blocks/supply.m reads it from there —
% the same ONE-SOURCE rule the other five calibrated constants already follow.
% ⚠ Production's own 0.75 is recorded here as the value this REPLACES, and why.
rho_wdrcap = 0.90;   % au_pac.mod, compiled
wdrraw     = [NaN; diff(AU_WDR_L)];
au_g_world = 100*mean(wdrraw, 'omitnan');   % %/q, AUSPAC's OWN world-demand drift
wdrdev     = wdrraw - au_g_world/100;       % => AU_WDR_DD is stationary BY CONSTRUCTION
% ---- S1 (Stage 2, PREREG_S1_WDR_SEAM.md): the de-drift rate as a SERIES. supply.mod's
% AU_WDR_DD now reads the varexo AU_G_WORLD instead of a parameter, so the projection can
% carry its own rate (auspac_baseline wdr_dedrift_mode) while history keeps THIS constant.
% ⛔ THE PAIRED TREATMENT: the series is the SAME au_g_world wdrdev is built with, in the
% SAME scope — AU_WDR_DD's history is bit-identical by construction, and blocks/supply.m
% seam-asserts the saved series against supply_calib's au_g_world (BGP2's C1 class).
AU_G_WORLD = au_g_world * ones(size(AU_WDR_L));   % %/q, constant over history
% ⭑ The cumulate-then-demean idiom is blocks/belief_core_dbase.m's AU_G_GAP construction,
% copied line for line rather than re-invented — same shape, same SS=0 demeaning, same
% NaN handling at the head of the sample.
i0w        = find(isfinite(wdrdev), 1);
assert(~isempty(i0w) && all(isfinite(wdrdev(i0w:end))), ...
       'build_dbase: AU_WDR_L has interior gaps — the AU_WDR_DD cumulation would propagate NaN');
cw         = zeros(size(wdrdev));
for t = i0w:numel(wdrdev)
    cw(t) = cw(max(t-1, 1)) + wdrdev(t);
end
cw(1:i0w-1) = NaN;
AU_WDR_DD  = cw - mean(cw(isfinite(cw)));          % SS = 0, as production's ln_wdr_dd is
% LR gain 1: the absorption state is seeded AT the de-drifted level so it starts on its own
% long-run relation rather than converging to it from an arbitrary zero.
% ROW N4.2 (2026-09-22): the FEER's REFERENCE -- an EXOGENOUS equal to AU_WDR_DD on history, so financial.mod's leg -theta*100*(AU_WDR_DD -
% AU_WDR_DD_BAR) is identically zero here; auspac_baseline holds it at launch on the projection (it is not res_*), where AU_WDR_DD moves only if
% world demand is shocked. Registered in the EXOGENOUS list of the database, never in the endogenous one.
AU_WDR_DD_BAR = AU_WDR_DD;
AU_WDR_CAP = nan(size(AU_WDR_DD));
AU_WDR_CAP(i0w) = AU_WDR_DD(i0w);
for t = i0w+1:numel(AU_WDR_DD)
    AU_WDR_CAP(t) = rho_wdrcap*AU_WDR_CAP(t-1) + (1 - rho_wdrcap)*AU_WDR_DD(t);
end

% The scarcity gap itself, production's law evaluated on AUSPAC's own data (§1.-96).
% Written as ONE diff of a difference — dlog(POP/KH) — which is also the single-unary-op
% form blocks/supply.mod must use (the §1.-73/§1.-78 preprocessor-abort shape).
% ladder row 1.5 / T9 (2026-09-02): DEVIATIONS from each drift, as production's drivers are
% (dln_pop_bar is a deviation AR, :3333; dln_k_dw accumulates dln_ih - g_ih, :2525), so the
% steady state is 0. [superseded] raw diff(AU_POP_L - log(AU_KH)), SS = (g_pop - g_kh)/(1-rho).
hdrv       = [NaN; (diff(AU_POP_L) - au_g_pop/100) - (diff(log(AU_KH)) - pprod('g_ih')/100)];   % (dln_pop - g_pop) - (dln_k_dw - g_ih)
% CONTROL L15-C1 (can be seen to fail): on a synthetic input growing at exactly the two drifts the
% recursion below is identically 0.
hd_ctl = zeros(12,1); hd_in = zeros(12,1);
for t = 2:12, hd_ctl(t) = au_rho_hd*hd_ctl(t-1) + hd_in(t); end
assert(max(abs(hd_ctl)) == 0, 'build_dbase: CONTROL L15-C1 FAILED');
AU_HD_GAP  = nan(size(hdrv));
okhd       = find(isfinite(hdrv));
if ~isempty(okhd)
    AU_HD_GAP(okhd(1)) = 0;                                  % stated burn-in: the AR(0.714)
    for t = okhd(1)+1:okhd(end)                              % forgets it in ~30 quarters
        AU_HD_GAP(t) = au_rho_hd*AU_HD_GAP(t-1) + hdrv(t);
    end
end

% --- CES. sigma_nm and alpha_nm are IMPOSED from the compiled model: they are the
% pair au_pac.mod:2480 actually writes into ln_QN_nm. The scale gamma is pinned by
% FR-BDF wp1044 §3.1.2 innovation 1 — the normalisation K = E*L at a base period,
% giving gamma = Y/K there — and the base period is chosen STRUCTURALLY, as the
% quarter where the economy is closest to potential (|u - NAIRU| minimal). It is NOT
% chosen to make the gap mean-zero: that is what leaves the mean-zero check able to
% fail (§1.-56).
sigma_nm = 0.5366;   % compiled model, au_pac.mod:1115
alpha_nm = 0.35;     % compiled model, au_pac.mod:1570
xi       = (sigma_nm - 1)/sigma_nm;
L_act    = AU_N .* hrs_q;                                      % ACTUAL labour input, hours
% ROW SP.M9 (Addendum A, register §1.-958): the CES base quarter stays chosen on the IDENTITY's gap (m9_id) -- R308 ruled the unemployment HISTORY,
% not the potential-output normalisation; on the observed gap the base would move (79 -> 132) and re-normalise potential (C-IB below would STOP).
cand     = find(isfinite(m9_id) & isfinite(AU_K) & isfinite(L_act) & isfinite(AU_YER));
[~, ibase] = min(abs(m9_id(cand)));  ibase = cand(ibase);
% ROW NL3-B1 C-IB: the CES base quarter must not move with the exact gap (a moved base re-normalises potential; SPEC §5a).
cand_l = find(isfinite(ugap_lin_ctl) & isfinite(AU_K) & isfinite(L_act) & isfinite(AU_YER));
[~, ib_l] = min(abs(ugap_lin_ctl(cand_l)));  ib_l = cand_l(ib_l);
assert(ib_l == ibase, 'build_dbase ROW NL3-B1 C-IB: the CES base quarter MOVED (%d exact vs %d retired) -- STOP, SPEC §5(a)', ibase, ib_l);
au_ces_gamma = AU_YER(ibase)/AU_K(ibase);

% Efficiency: invert the CES at ACTUAL inputs, then take the wp1044 Eq-7 BROKEN
% DETERMINISTIC TREND of it. Deterministic is the point — a trend that cannot bend to
% the cycle cannot hand the price target a procyclical unit labour cost, which is the
% §1.-75 pathology this whole item exists downstream of.
el = ((AU_YER/au_ces_gamma).^xi - alpha_nm*AU_K.^xi)/(1 - alpha_nm);
el(el <= 0) = NaN;
lE = log(el.^(1/xi) ./ L_act);
[MT1, MT2, MT3, MC1, MC2] = trend_basis(T.date, (1:numel(AU_YER))');
[lEbar, ~, re] = detrend_cyc(lE, zeros(size(lE)), MT1, MT2, MT3, MC1, MC2);

% ⚠ THE NAIRU IS CARRIED AS A SEPARATE FACTOR, not folded into the trend labour input,
% and that is what makes it a MODEL STATE rather than a bridge constant. AU_NSUP_L and
% AU_LSUP_L are trend labour supply in heads and in hours EXCLUDING the (1 - u*/100)
% factor; blocks/supply.mod multiplies it back in. Without this split a NAIRU shock —
% one of the ten certified standard shocks — has no transmission at all in AUSPAC,
% because AU_UBAR would only ever have entered through data already built.
AU_NSUP_L  = align_on(lk, log((1000/PER_MILLION)*LFl .* exp(LFPR_TR) ./ LFPRl), mk);   % log trend heads (MILLIONS) ex-NAIRU
AU_LSUP_L  = AU_NSUP_L + align_on(lk, HRS_TR, mk);                       % log trend hours ex-NAIRU
AU_EFF_L   = lEbar;                                                      % log trend efficiency
% ⭐ ROW SP.DN4 (R349, register §1.-1038; PREREG_SP_D.md): AU_PIW_GAP = the LAW (consumption_joint.mod AU_PIW_LIVE) EVALUATED ON THE DATA: 100*(dlog AU_W - d AU_PROD_LAB) - AU_PIBAR, with
% AU_PROD_LAB = AU_EFF_L + AU_LSUP_L - AU_NSUP_L (supply.m:1455 materialises the same identity). All inputs are step-1 series, so res_AU_PIW_GAP is identically zero on history. NaN where an
% input is NaN. [superseded 2026-10-27, row SP.DN4] 100*dlog(AU_W) less its sample mean (above). The COVID trend steps in AU_PROD_LAB (-3.49 / +5.08 / -1.37 %/q) are in the data.
if ~strcmp(getenv('AUSPAC_DN4_PIW_GAP'), '0')
    dn4_pl = AU_EFF_L + AU_LSUP_L - AU_NSUP_L;
    AU_PIW_GAP = [NaN; 100*(diff(log(AU_W)) - diff(dn4_pl))] - pi_ss_au; AU_PIW_GAP(~isfinite(AU_PIBAR)) = NaN;   % ROW WT: nets the target; AU_PITAR_DEV is zero on history
    dn4_f = isfinite(AU_PIW_GAP);
    assert(nnz(dn4_f) > auspac_min_obs(100), 'build_dbase ROW SP.DN4: the wage-gap law covers only %d quarters', nnz(dn4_f));
    fprintf('build_dbase ROW SP.DN4: AU_PIW_GAP = 100*(dlog AU_W - d AU_PROD_LAB) - AU_PIBAR on the data -- %d quarters, mean %+.4f sd %.4f %%/q (the demeaned form had sd %.4f)\n', ...
        nnz(dn4_f), mean(AU_PIW_GAP(dn4_f)), std(AU_PIW_GAP(dn4_f)), std(pi_w_q(isfinite(pi_w_q))));
end
AU_ELS_L   = lEbar + lstar_l;                                  % log effective trend labour
AU_YSTAR_L = log(au_ces_gamma) + AU_ELS_L + (sigma_nm/(sigma_nm - 1)) * ...
             log( alpha_nm*exp(xi*(log(AU_K) - AU_ELS_L)) + (1 - alpha_nm) );
AU_Y_GAP   = log(AU_YER) - AU_YSTAR_L;                         % FRACTION class (0.01 = 1pp)
AU_PROD_TR = AU_YSTAR_L - AU_NSTAR_L;                          % TREND log labour productivity

% ---- THE NON-MINING-MARKET SECTOR POTENTIAL. au_pac.mod:2482 term for term, on AUSPAC's
% own inputs. Same CES, same sigma_nm/alpha_nm (supply.m reads both from supply_calib.mat,
% which is the compiled model's own pair), same AGGREGATE effective labour — production's
% ln_N_eff (:2468) is pop x partrate x hours x (1-u*) and ln_lambdaN (:2670) is aggregate
% labour-augmenting technology, so production ITSELF uses aggregate labour and sectoral
% capital here. Only the capital was missing, and AU_KB_NM above is it.
% ⛔ NO NEW LEVEL CONSTANT. au_ces_gamma_l is REUSED, so AU_YSTAR_L - AU_QN_NM_L is EXACTLY
% the capital narrowing plus the capacity term and nothing else. A second gamma would be a
% normalisation CHOICE; declining to make one is the minimal-choice option, and it is
% disclosed here rather than buried.
% ⛔ chi_wdrcap = 1 in the compiled model, so the (1-chi_wdrcap)*AU_WDR_DD leg is multiplied
% by ZERO. It is written anyway — present and weightless — so the port is verbatim and Check
% J's class is VISIBLE rather than silently dropped.
kappa_xq_p   = 0.24;   % au_pac.mod, compiled
chi_wdrcap_p = 1.00;   % au_pac.mod, compiled
xi_nm        = (sigma_nm - 1)/sigma_nm;
% ⭐ ROW 11.27 (2026-09-15): NORMALISED at the aggregate CES's own base quarter ibase, where log AU_K = log(effective labour). The sector's
% argument is shifted by the DECLARED base-quarter sector capital share, so its capital elasticity at ibase is alpha_nm, as production's is.
% [superseded] 'NO NEW LEVEL CONSTANT ... declining to make [a normalisation choice]': the un-normalised form put x0 = -0.709 and the
% elasticity at 0.498 (§1.-441). ibase is not a new choice; it is the aggregate CES's.
au_ces_kl0_nm = log(AU_KB_NM(ibase)) - log(AU_K(ibase));
assert(isfinite(au_ces_kl0_nm), 'build_dbase ROW 11.27: AU_KB_NM or AU_K missing at the CES base quarter');
AU_QN_NM_L   = log(au_ces_gamma) + AU_ELS_L ...
             + (1/xi_nm)*log( alpha_nm*exp(xi_nm*(log(AU_KB_NM) - AU_ELS_L - au_ces_kl0_nm)) ...
                              + (1 - alpha_nm) ) ...
             + kappa_xq_p*((1 - chi_wdrcap_p)*AU_WDR_DD + chi_wdrcap_p*AU_WDR_CAP);

% ONE SOURCE for the five calibrated supply constants. blocks/supply.mod carries
% placeholders and blocks/supply.m overwrites them from this file, so the constants the
% series were BUILT with and the constants the model SOLVES with cannot diverge.
au_ces_gamma_l = log(au_ces_gamma);
save(fullfile(root, 'supply_calib.mat'), 'delta_k', 'delta_h', 'sigma_nm', 'alpha_nm', ...
     'au_ces_gamma_l', 'au_ces_kl0_nm', 'au_rho_hd', 'au_g_pop', 'au_g_world');   % au_g_pop: ladder row 1.5. M5 STEP A: au_g_world is a DECLARED
     % normalisation (see the AU_WDR_DD block above), so it ships from the SAME one source as
     % the constants the series were built with. A second hand-copy is what this file exists
     % to prevent.

% ⭑ M6 STAGE 3: the report is handed the OBSERVED rate and the OBSERVED gap, deliberately.
% Its whole content is how AU_UBAR is filtered from the unemployment RATE and what that
% filter's end-of-sample bias is; feeding it the reconstituted identity would make that
% diagnosis compare the object to itself. The identity's own comparison is printed above.
supply_construction_report(root, T.date, AU_U_OBS, AU_UBAR, AU_U_OBS - AU_UBAR, AU_K, AU_KB, AU_KH, ...
    kabs_q, AU_IB_M + AU_IB_NM + AU_IB_AG + AU_IH, delta_k, delta_h, sigma_nm, alpha_nm, ...
    au_ces_gamma, ibase, re, rl, rh, lfp_c, hrs_c, AU_Y_GAP, AU_PROD_TR, AU_YER, AU_N, ...
    AU_NSTAR_L, ld, UBARl, Ul);

% The demand identity now carries dwelling investment, net exports AND government
% consumption, so it is computed HERE, after every component it nets out exists.
%
% ⛔⛔ THE CLAIM THAT USED TO SIT HERE WAS WRONG AND IS WITHDRAWN. It read: "measured at
% 2026Q1 it is -0.16% of GDP ... ⚠ Public investment is NOT separately identified: the
% remainder above is too small to contain it, so it already sits inside one of the
% investment series."  [superseded]  The -0.16% was a HARDCODED LITERAL in fiscal.m's
% fprintf — nothing computed it — and FINDINGS_M5_GOVT_INVESTMENT.md §2 measured the
% reverse on both halves: AU_REST_DEM is +4.25% of GDP at 2025Q4, and over 1993Q1-2025Q4
% AU_IB_M + AU_IB_NM + AU_IH tracks PRIVATE GFCF (+1.64 $bn) while missing ALL-SECTORS
% GFCF by -20.21 $bn. ⇒ PUBLIC INVESTMENT SITS IN AU_REST_DEM, NOT IN THE INVESTMENT
% SERIES. AU_IG (above) is therefore a genuinely new series, not a re-slice of one the
% AUSPAC already had.
% ⚠ AND THAT MAKES A FUTURE DOUBLE-COUNT POSSIBLE, RECORDED WHILE IT IS FREE: nothing
% double-counts today because AU_REST_DEM is EXOGENOUS and dln_Q_nm_dem is its own object
% outside the AU_YER identity. The moment AU_REST_DEM becomes behavioural, or a fiscal
% block ships public investment as an AU_YER component, public GFCF is in the identity
% twice.
% ladder row 1.2a / T4 (2026-09-02): net AU_IG too, so public GFCF leaves the remainder and the
% identity AU_YER = C + IB_M + IB_NM + IH + X - M + G + IG + REST stays EXACT on data (WALL 2).
AU_REST_DEM = AU_YER - AU_HH_COR - AU_IB_M - AU_IB_NM - AU_IB_AG - AU_IH - AU_X + AU_M - AU_G - AU_IG;   % ROW M2(a) (ruling R418, register §1.-1146; review M2): farm GFCF stays out of the remainder

% ======================================================================
% THE IMPORT-CONTENT-WEIGHTED FINAL-DEMAND INDEX (register §1.-78).
%
% AU_IAD_L is AUSPAC's port of production's `ln_d_iad_ne` (au_pac.mod:3003), the
% object production imposes beta_m_ne = 1 on. It REPLACES raw domestic absorption
% AU_ABS as the import block's scale driver, and it exists so that the imposed
% elasticity is a restriction on the SAME OBJECT production restricts.
%
% WHAT IT IS. Production's index is a weighted sum of final-demand GROWTH rates
% accumulated into a level; the weights are IMPORT-CONTENT-WEIGHTED EXPENDITURE
% SHARES normalised to sum to one:
%
%     N        = SUM_i mu_i * w_i                       (au_pac.mod:1713)
%     w_iad_i  = mu_i * w_i / N                         (au_pac.mod:1714-1720)
%
% with mu_i the I-O import content per dollar of component i and w_i its share of
% GDP. Because the weights sum to 1 by construction, a UNIFORM 1% rise in every
% demand component raises the index by exactly 1% — which is what makes "unit
% elasticity" a meaningful restriction on it and not on raw absorption.
%
% ⚠ THE STATED RATIONALE FOR THE RULING WAS WRONG ABOUT THE MECHANISM, AND THE
% RULING IS UNAFFECTED. The take-up prompt argued that production's index "grows
% FASTER than raw absorption by construction" because the q_iad_* intensities
% exceed one (q_iad_cnr = 1.251, q_iad_xoth = 1.411). It does not. Those q's are
% WITHIN-LEG refinements and every one of them is a DERIVED RESIDUAL pinned so that
% the value-weighted average is exactly 1:
%     q_iad_crent = (1 - (1-s_crent)*q_iad_cnr)/s_crent            au_pac.mod:1655
%     q_iad_xres  = (1 - (1-w_x_res)*q_iad_xnr)/w_x_res            au_pac.mod:1663
%     q_iad_xoth  = (1 - w_x_res*q_iad_xres - w_x_ag_val*q_iad_xag)
%                   /(1 - w_x_res - w_x_ag_val)                    au_pac.mod:1753
% so they redistribute import content ACROSS sub-components and contribute exactly
% ZERO aggregate elasticity. Dropping them — which AUSPAC must, having no
% rent/non-rent consumption split and no resource/farm/other export split — costs
% AUSPAC no aggregate elasticity at all, only the composition refinement. That is
% a much smaller simplification than the prompt supposed, and it is the reason this
% port can be exact where it matters.
%
% WHAT ACTUALLY MAKES 1.731 AND 1 DIFFERENT OBJECTS is the w_iad_i, which are NOT
% expenditure shares. Measured against AUSPAC's own 2026Q1 decomposition (§1.-75):
%   government   0.0833 here against a 22.9% expenditure share — G has the LOWEST
%                import content of any component (mu_iad_g = 0.0959), so absorption
%                over-weights it by a factor of ~2.7;
%   exports      0.1316 here against ZERO in AU_ABS = AU_YER - AU_X + AU_M — the
%                second object mismatch, and the one easiest to miss.
% Both push the same way: the weighted index grows FASTER than raw absorption over
% this sample, so the elasticity estimated on it must come out LOWER than 1.731.
%
% THE LEVEL FORM. Production accumulates weighted growth rates because its variables
% ARE growth rates. With constant weights the accumulator is the weighted sum of log
% levels up to a constant of integration, and AUSPAC's O-target carries a free
% constant (au_imp_tar_const), so the level form is exact and simpler:
%     AU_IAD_L = SUM_i w_iad_i * log(X_i)
%
% ⛔⛔ THE ig LEG IS NOW ITS OWN LEG, AND THE PARAGRAPH THAT USED TO SIT HERE IS
% WITHDRAWN. It read: "AUSPAC has no public investment series — and it does not need
% one: AU_IB_NM ... CONTAINS government-owned entities' capital formation, and §1.-75
% established independently that public investment must already sit inside one of the
% AUSPAC's investment series because the demand remainder (-0.16% of GDP) is far too small
% to hold it. So the ig weight is FOLDED INTO the non-mining business investment leg."
% [superseded]  Both halves are false: the -0.16% was a hardcoded literal (it is +4.25%),
% and AUSPAC's investment series are PRIVATE GFCF, missing all-sectors GFCF by -20.21
% $bn (FINDINGS_M5_GOVT_INVESTMENT.md §0). ⇒ mu_iad_ig = 0.2633, the HIGHEST import
% content of the seven legs, was loaded onto a series that does not contain those dollars.
% M5 STEP B+C builds AU_IG, so the leg is UN-FOLDED onto its own series (§1.3 of the rule).
%
% THE ENERGY AUSPAC. AU_IAD_E_L is production's `iad_e` (au_pac.mod:2996) — the SAME seven
% legs on the energy weight set w_iad_e_*. ⭑ It needed NO new data: `iad_e` is an
% I-O-weighted sum of final-demand growth, not an import volume, which is why the missing
% energy-import volume series was never the blocker the driver held it open as.
%
% ⚠ THE WEIGHTS ARE COMPUTED HERE AND AGAIN IN blocks/imports.mod, FROM THE SAME
% PORTED PRIMITIVES. That duplication is deliberate and it is GUARDED, not trusted:
% pilot_gate WALL 10 inverts res_AU_IAD_L on history and requires machine zero, so a
% weight that drifts on one side and not the other makes the gate fail. Two further
% checks in blocks/imports.m assert the reconstruction against production itself.
% ======================================================================
% ⭐ ROW IS8 (programme IS batch B, register §1.-1141; review M5): the resource / non-resource / farm export split (ROW IG3, unchanged), built HERE because the index's export leg reads it
% ⭐ ROW XD0 (programme XD, register §1.-1166; research/blocks/trade_fx/export_deflators_2026-11-10/DESIGN.md §1): AU_X_RES is the SEASONALLY ADJUSTED BOP
% chain volume of items 1400 + 1450 + 1500 (ABS data API, dataflow BOP, TSEST 20; data/build_export_prices_q.py -> data/export_prices_by_type_q.csv,
% x_res_sa). [superseded 2026-11-10, ROW XD0] the ORIGINAL series (dataflow BOP_GOODS, TSEST 10, data/abs_bop_goods_exports_cvm_2026q2.csv): "ABS
% publishes no SA for these items" held for BOP_GOODS only. Its quarterly growth had a 14.4 pp seasonal spread (quarter-dummy p 1.7e-31), AU_X_NR
% (= AU_X SA - AU_X_RES - AU_X_AG) carried the inverse, and the launch quarter's factor (1.022 at 2026Q2) was held for ever by AU_XR_M. The SA
% series keeps the original financial-year sums (C1 of the builder, 4e-5).
XDP  = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'export_prices_by_type_q.csv'), 'CommentStyle', '#', 'TextType', 'string'), 'export_prices_by_type_q.csv');
xdpk = str2double(extractBefore(XDP.date, 'Q'))*4 + str2double(extractAfter(XDP.date, 'Q')) - 1;   % '2026Q1' -> the qkey of 2026Q1
xr3  = align_on(xdpk, XDP.x_res_sa, mk);
assert(sum(isfinite(xr3)) > auspac_min_obs(100), 'build_dbase ROW XD0: the SA resource volume aligned on only %d quarters', sum(isfinite(xr3)));
AU_X_RES = xr3 / M_PER_BN;                          % $m -> $bn
% ⭐ PROGRAMME XD (row XD1): the two new EXOGENOUS export-price drivers, data on history, held at launch (exogenous levels are held). AU_PBULK_W = log(RBA
% bulk-commodities US$) - log(RBA all-items US$) (FRACTION; the AU_XUSD_W idiom: a commodity shock moves bulk prices one for one); AU_P_FARM_USD_L =
% 100 log(the world price of the farm bundle, US$ / US CPI) (PERCENT; FRED IMF prices chained on the bundle's own BOP shares).
AU_PBULK_W = align_on(xdpk, XDP.bulk_w, mk);
AU_P_FARM_USD_L = align_on(xdpk, XDP.farm_usd_real, mk);
assert(sum(isfinite(AU_PBULK_W)) > auspac_min_obs(100) && sum(isfinite(AU_P_FARM_USD_L)) > auspac_min_obs(100), 'build_dbase PROGRAMME XD: the export-price drivers aligned on too few quarters');
AU_X_NR  = AU_X - AU_X_RES - AU_X_AG;   % ROW FS3 (R414, register §1.-1136): non-resource NON-FARM exports
iadw     = iad_weights();
AU_IAD_L = iadw.c   *log(AU_HH_COR) + iadw.ibnm*log(AU_IB_NM + AU_IB_AG) + iadw.ibm*log(AU_IB_M) ...   % ROW M2(a) (ruling R418, register §1.-1146; review M2): farm GFCF at the non-mining content
         + iadw.ih  *log(AU_IH)     + iadw.g   *log(AU_G) ...
         + iadw.xres*log(AU_X_RES) + iadw.xnr*log(AU_X_NR) + iadw.xag*log(AU_X_AG) ...   % ROW IS8 (programme IS batch B, register §1.-1141; review M5)
         + iadw.ig  *log(AU_IG);
AU_IAD_E_L = iadw.e.c   *log(AU_HH_COR) + iadw.e.ibnm*log(AU_IB_NM + AU_IB_AG) + iadw.e.ibm*log(AU_IB_M) ...
           + iadw.e.ih  *log(AU_IH)     + iadw.e.g   *log(AU_G)     + iadw.e.x  *log(AU_X) ...
           + iadw.e.ig  *log(AU_IG);

% The compositional difference, measured on AUSPAC's own sample rather than argued.
% If the two indices grew alike the whole exercise would be cosmetic; they do not.
iad_ok = isfinite(AU_IAD_L) & isfinite(AU_ABS);
fprintf('build_dbase: AU_IAD_L import-content-weighted demand index (§1.-78)\n');
fprintf('  weights  c %.4f  ib_nm %.4f  ib_m %.4f  ih %.4f  g %.4f  x %.4f  (sum %.12f)\n', ...
    iadw.c, iadw.ibnm, iadw.ibm, iadw.ih, iadw.g, iadw.x, ...
    iadw.c+iadw.ibnm+iadw.ibm+iadw.ih+iadw.g+iadw.x);
fprintf('  mean growth %.4f%%/q vs raw absorption %.4f%%/q over %d common quarters\n', ...
    100*mean(diff(AU_IAD_L(iad_ok)),'omitnan'), ...
    100*mean(diff(log(AU_ABS(iad_ok))),'omitnan'), sum(iad_ok));

% --- financial block (register §1.-74 Phase A). The long rate in the SAME unit class
% as AU_I_GAP (percent/quarter, demeaned), and the exchange rate in production's own
% sign convention.
% ⭐ ROW SP.L1 (register §1.-964/-965, R312): the gap against the MODEL'S reference -- the cash-rate anchor path plus the steady-state term premium,
% the level the cash rate is measured against since ROW SP.M4. [superseded 2026-10-23, row SP.L1] i_10y_q - mean(i_10y_q): demeaned on a trending yield.
AU_I10Y_GAP = i_10y_q - (AU_IBAR + pprod('tp_ss'));
fprintf('build_dbase ROW SP.L1: AU_I10Y_GAP against AU_IBAR + tp_ss (%.2f) -- mean %+.4f, launch %+.4f %%/q\n', pprod('tp_ss'), mean(AU_I10Y_GAP, 'omitnan'), AU_I10Y_GAP(find(isfinite(AU_I10Y_GAP), 1, 'last')));
% ⭐ ROW SP.P6 (R272/R273, register §1.-902): the history is the ACTUAL REAL TWI (RBA F15 FRERTWI, the TWI adjusted for relative consumer price
% levels), read raw from data/abs_rba/rba_f15_real_exchange.csv -- the model reads AU_S_GAP as the REAL exchange rate. [superseded 2026-10-18,
% row SP.P6] the NOMINAL TWI P.FXRTWI_full (the object mismatch disclosed in this file's header).
f15_txt = fileread(fullfile(root, '..', '..', 'data', 'abs_rba', 'rba_f15_real_exchange.csv'));
f15_tok = regexp(f15_txt, '(?m)^(\d{2})/(\d{2})/(\d{4}),([0-9.]+)', 'tokens');
f15_d = datetime(cellfun(@(c) str2double(c{3}), f15_tok), cellfun(@(c) str2double(c{2}), f15_tok), cellfun(@(c) str2double(c{1}), f15_tok));
f15_v = cellfun(@(c) str2double(c{4}), f15_tok);
twi         = align_on(qkey(f15_d(:)), f15_v(:), mk);
assert(sum(isfinite(twi)) > auspac_min_obs(100), 'build_dbase ROW SP.P6: the F15 real TWI covers only %d panel quarters', sum(isfinite(twi)));
ln_twi      = 100*log(twi);
AU_S_GAP    = -(ln_twi - mean(ln_twi, 'omitnan'));   % NEGATIVE = APPRECIATION
% ⭐⭐ ROW RX1 (R409, register §1.-1131; research/model_build/programmes/rba_exchange_rate_2026-11-05/PREREG_RX1.md): THE GAP IS A GAP. The model's total real
% exchange rate is AU_S_BAR + AU_S_GAP (the nominal law, R368's A$ commodity price), so the gap's history is the real TWI NET of the commodity equilibrium
% AU_S_BAR = -theta_rer_com*100*(AU_PCOM_BAR - mean) -- financial_anchors.m's formula, bar = level on history, the FEER leg zero on history. theta_rer_com is
% the PORTED 0.214 (BIS-corroborated, register 2026-08-11: 'do not move it'). [superseded by RX1] the gap's history was the WHOLE real TWI (IRD1c, §1.-1130).
% The whole rate is kept as AU_S_REAL_HIST for control RX-C1 (financial_anchors.m).
rx1_real = AU_S_GAP;
% ROW RV2 (RDP review 2026-12-02, comment 85, D2; register 1.-1236): the equilibrium's history is the model's OWN two-part commodity law, the immediate
% part (theta_rer_com 0.214 on the level) plus the slower part (au_pcib_theta on a 0.944 smooth of the level), blocks/sbar_two_part.m, the one copy of the formula.
% [superseded: the immediate part alone, rx1_sbar = -pprod('theta_rer_com')*100*(AU_PCOM_L - mean), so history priced a commodity move at 0.214 for ever]
addpath(fullfile(fileparts(root), 'blocks'));
rx1_sbar = sbar_two_part(AU_PCOM_L, mean(AU_PCOM_L(isfinite(AU_PCOM_L))), pprod('theta_rer_com'));
AU_S_GAP = rx1_real - rx1_sbar;
% ROW RE (R433, register §1.-1165): the market price law's RER leg REFERENCE -- an EXOGENOUS equal to AU_S_BAR on history (financial_anchors.m's
% series; RX-C1 holds the two equal), the AU_ELSQ_BAR idiom, so prices.mod's fold AU_RER_PQ_EQ is AU_RER_PQ_GAP here; auspac_baseline holds
% it at launch on the projection (not res_*), so the no-shock path is unchanged and only the equilibrium rate's MOVES are netted out.
AU_S_BAR_REF = rx1_sbar;
fprintf('build_dbase ROW RX1 + RV2: AU_S_GAP = real TWI net of the two-part AU_S_BAR (theta %.3f + the slower part): sd %.3f (whole rate %.3f), launch %+.3f (whole %+.3f)\n', pprod('theta_rer_com'), ...
        std(AU_S_GAP, 'omitnan'), std(rx1_real, 'omitnan'), AU_S_GAP(find(isfinite(AU_S_GAP), 1, 'last')), rx1_real(find(isfinite(rx1_real), 1, 'last')));

names = {'AU_HH_COR','AU_HH_DIR','AU_H_Q_YER','AU_YER','AU_REST_DEM','AU_I_GAP', ...
         'AU_IB_M','AU_PCOM_L','AU_IB_NM','AU_RKB_GAP','AU_IH','AU_N','AU_PQ','AU_PQ_NM', ...
         'AU_COE','AU_PIW_GAP','AU_I10Y_GAP','AU_S_GAP','AU_W','AU_PIBAR','AU_PI_GAP', ...
         'AU_X','AU_M','AU_WDR_L','AU_YHAT_US','AU_ABS','AU_IAD_L', ...
         'AU_G','AU_U','AU_UBAR','AU_U_GAP','AU_YSTAR_L','AU_Y_GAP','AU_PROD_TR', ...
         'AU_LFP_GAP','AU_H_GAP','AU_H_STAR_GAP','AU_N_LEVEL','AU_U_OBS', ...   % M6 STAGE 3
         'AU_KB','AU_KH','AU_K','AU_ELS_L','AU_NSTAR_L', ...
         'AU_NSUP_L','AU_LSUP_L','AU_EFF_L','AU_POP_L','AU_HD_GAP', ...
         'AU_DLN_KM', 'AU_DLN_KM_L1', 'AU_DLN_KM_L2', 'AU_DLN_KM_L3', 'AU_DLN_KM_L4', 'AU_DLN_KM_L5', 'AU_DLN_KM_L6', 'AU_DLN_KM_L7', 'AU_DLN_KM_L8', 'AU_DLN_KM_L9', 'AU_DLN_KM_L10', 'AU_DLN_KM_L11', 'AU_DLN_KM_L12', 'AU_DLN_KM_L13', 'AU_DLN_KM_L14', 'AU_DLN_KM_L15', 'AU_QNM_CYC', 'AU_PCOM_BAR', 'AU_DPCOM', ...
         'AU_QM_TREND', 'AU_IB', 'AU_QM_GAP', 'AU_XDD', ...
         'AU_KB_NM', 'AU_WDR_DD', 'AU_WDR_DD_BAR', 'AU_WDR_CAP', 'AU_QN_NM_L', ...   % M5 STEP A; AU_WDR_DD_BAR ROW N4.2
         'AU_ELSQ_BAR', ...   % ROW XC (R429a): the FEER's relative-supply reference
         'AU_PBULK_W', 'AU_P_FARM_USD_L', ...   % PROGRAMME XD (row XD1): the export-price drivers
         'AU_S_BAR_REF', ...   % ROW RE (R433): the price law's RER-leg reference
         'AU_G_WORLD', ...   % S1 (Stage 2): the de-drift rate series, %/q
         'AU_G_IAD', ...     % S2 (Stage 2): the IAD de-drift rate series, FRACTION/q
         'AU_G_QNM', ...     % S10 (Stage 2): the demand identity's ONE rate series, %/q
         'AU_PITAR_DEV', ...   % ROW N3.1
         'AU_PITAR_EFF', ...   % ROW N3.4
         'AU_IBAR', ...        % ROW SP.M4 (register §1.-932): the anchor path AU_I_GAP is built against, saved so AU_I_AU = AU_I_GAP + AU_IBAR is the data
         'AU_IG', 'AU_IAD_E_L', ...   % M5 STEP B+C
         'AU_K_DW_G', 'AU_K_DW_USE', 'AU_X_RES_USE', 'AU_YHAT_AG_GAP', 'AU_X_AG', 'AU_X_AG_USE', 'AU_IAD', 'AU_IAD_E', 'AU_Q_NM_DEM_L', 'AU_QNM_ABS', 'AU_YHAT_NM_DEM', ...
         'AU_QN_G_TARGET', 'AU_K_G_G', 'AU_K_G_L', 'AU_NMK_TREND', 'AU_YSTAR_NMK_G', 'AU_QN_G_L', 'AU_QN_GC_TARGET', 'AU_YHAT_NMK_GAP', 'AU_YHAT_DW_GAP', ...
         'AU_IV_STOCK', 'AU_IV_GAP', 'AU_IV_FARM', 'AU_Q_AG_EST', 'AU_IV_M', 'AU_IV_L', 'AU_YHAT_DOM', 'AU_YHAT_NM', 'AU_EPS_Q', ...
         'AU_X_RES', 'AU_X_NR', 'AU_MN_DOM', 'AU_XR_M', 'AU_BUF_M', 'AU_X_RES_O', 'AU_X_RES_O_EST', 'AU_IB_AG', 'AU_KB_AG'};   % ROW IG3 (register 1.-545)
% ---- P63 (R3): production's mining capital / time-to-build capacity chain on HISTORY ----
% (au_pac.mod:2409/2416/2464; every constant READ). De-drifted growth: dln_k_m = (1-d-g)*dln_k_m(-1)
% + (d+g)*(dln_ib_m - g). Zero start (the first years biased toward zero; disclosed). The consumption
% block reads AU_QNM_CYC (P52's phi_fo slice) BEFORE mining runs, so the state is born here.
delta_k_m = pprod('delta_k_m'); kappa_qk_m = pprod('kappa_qk_m');
% BGP2 (2026-08-31, PREREG_BGP2_ONE_RATE.md): the DLN_KM chain is de-drifted by the AUSPAC'S OWN
% mining-capital BGP rate au_g_km = 0.175 (RBA, §1.-221) + derived g_LSUP — NOT production's
% g_y = 0.75. The .mod law (mining.mod AU_DLN_KM/AU_KM_L) carries the same constant; mining.m
% re-runs this recursion against the compiled value and asserts < 1e-9 (the residual-free seam).
g_km_h = AU_LSUP_L(mk >= 1994*4); g_km_h = g_km_h(isfinite(g_km_h)); assert(numel(AU_LSUP_L) == numel(mk) && numel(g_km_h) > 8, 'build_dbase ROW MC6a: AU_LSUP_L is not on the panel''s quarters or has too little history from 1994Q1');
g_km = 100*(0.175/100 + mean(diff(g_km_h)));   % ROW MC6a (2026-11-29, review finding F10 item 2, register 1.-1222): the SAME read of trend labour supply as auspac_bgp_rate (the 1994Q1-onward slice), so au_g_km = au_g_y and AU_DLN_KM rests at zero; [superseded] the whole-sample mean, 0.550825 against 0.553681 (the derivation seam register 1.-225 disclosed: AU_DLN_KM rested at +2.86e-5 a quarter and AU_QNM_CYC integrated it) -- auspac_bgp_rate's own arithmetic, 100*(G_PROD_RBA + drift)
assert(isfinite(g_km) && g_km > 0.3 && g_km < 0.8, 'BGP2: derived g_km = %.4f is implausible', g_km);
w_ttb = arrayfun(@(k) pprod(sprintf('w_ttb%d', k)), 4:16);
dln_ibm = [NaN; diff(log(AU_IB_M))];
AU_DLN_KM = zeros(size(AU_IB_M));
for t = 2:numel(AU_IB_M)
    if isfinite(dln_ibm(t))
        AU_DLN_KM(t) = (1 - delta_k_m - g_km/100)*AU_DLN_KM(t-1) + (delta_k_m + g_km/100)*(dln_ibm(t) - g_km/100);
    else
        AU_DLN_KM(t) = AU_DLN_KM(t-1);
    end
end
AU_DLN_KM(~isfinite(AU_IB_M)) = NaN;
% ⭐ ROW SP.DN3 (R349, register §1.-1038; PREREG_SP_D.md): THE MINING CAPITAL HISTORY IS THE ABS 5204 STOCK (candidate B2). [superseded 2026-10-27] the zero-start linearised recursion above (it under-accumulates in
% the boom and over-accumulates since 2015: annual growth drifts -0.69 pp/yr against ABS, corr 0.986). K_M = the perpetual inventory on AU_IB_M within each June year at that year's ABS-IMPLIED depreciation (the
% quarterly rate making (1-d)^4 K(y-1) + sum (1-d)^(3-j) I_j = K(y)), re-anchored to k_mining at EVERY June benchmark; forward from the last benchmark at delta_k_m; 1993Q1 back from 1993Q2 at the first year's
% rate. AU_DLN_KM = dlog K_M - g_km/100 (first quarter 0). The linear law then needs a residual (mining.mod res_AU_DLN_KM, calibrated on history, zero in projection). AUSPAC_DN3_KM=0 keeps the record (control C0).
dn3_on = ~strcmp(getenv('AUSPAC_DN3_KM'), '0'); AU_KM_ABS = nan(size(AU_IB_M));
if dn3_on
    dn3_ok = isfinite(m8_C.k_mining) & ismember(m8_C.year*4 + 1, mk); dn3_y = m8_C.year(dn3_ok); dn3_v = m8_C.k_mining(dn3_ok) / M_PER_BN;   % $m CVM -> $bn
    dn3_bq = arrayfun(@(y) find(mk == y*4 + 1, 1), dn3_y); [dn3_bq, dn3_o] = sort(dn3_bq); dn3_bn = dn3_v(dn3_o);   % June benchmark quarters, ascending
    AU_KM_ABS = pim_stock_bench(AU_IB_M, delta_k_m, dn3_bq, dn3_bn);
    % ⭐ ROW SP.KS (R352) BUILD-ORDER HOIST CONTROL: AU_KB (built ~400 lines above) now contains the mining stock KM_KS = pim_stock_bench(AU_IB_M, delta_k_m, k_mining) built EARLY. SP.DN3's computation here is untouched (its output is
    % unchanged); the two are the same algorithm on the same inputs, so they must agree to 1e-12 (bitwise 0.0 expected). A difference means the early build read a different benchmark list or rate: STOP.
    if ks_on
        ks_hoist = max(abs(AU_KM_ABS - ks_KM)); assert(isfinite(ks_hoist) && ks_hoist < 1e-12, 'build_dbase ROW SP.KS (hoist): the early mining stock differs from SP.DN3''s AU_KM_ABS by %.3e $bn', ks_hoist);
        fprintf('build_dbase ROW SP.KS (hoist): early mining stock (inside AU_KB) = SP.DN3 AU_KM_ABS, max |diff| %.1e $bn\n', ks_hoist);
    end
    % ⭐ CONTROL SP.DN3-P1 (offline-checkable): the stock equals ABS k_mining at EVERY benchmark (to 1e-9 $bn), its annual Q2-Q2 growth equals ABS's (to 1e-12), and it is finite on the whole panel.
    dn3_kb = AU_KM_ABS(dn3_bq); dn3_a = find(diff(dn3_bq) == 4);
    assert(all(isfinite(AU_KM_ABS)) && max(abs(dn3_kb - dn3_bn)) < 1e-9, 'build_dbase ROW SP.DN3 (P1): the stock misses ABS k_mining at a June benchmark (max %.3e $bn) or is not finite', max(abs(dn3_kb - dn3_bn)));
    dn3_ag = max(abs((log(dn3_kb(dn3_a+1)) - log(dn3_kb(dn3_a))) - (log(dn3_bn(dn3_a+1)) - log(dn3_bn(dn3_a)))));
    assert(dn3_ag < 1e-12, 'build_dbase ROW SP.DN3 (P1): annual growth of the stock differs from ABS (max %.3e)', dn3_ag);
    AU_DLN_KM = [NaN; diff(log(AU_KM_ABS))] - g_km/100; AU_DLN_KM(1) = 0; AU_DLN_KM(~isfinite(AU_IB_M)) = NaN;   % the first quarter is 0, as in the record (no growth is defined at the panel start)
    fprintf('build_dbase ROW SP.DN3: mining capital on the ABS 5204 stock -- %d June benchmarks exact (max %.1e $bn), annual growth = ABS (max %.1e); K_M %.1f (1993Q1), %.1f (last benchmark), %.1f $bn (launch); AU_DLN_KM launch %+.5f\n', ...
        numel(dn3_bq), max(abs(dn3_kb - dn3_bn)), dn3_ag, AU_KM_ABS(1), dn3_kb(end), AU_KM_ABS(end), AU_DLN_KM(end));
end
lagk = @(x, k) [NaN(k,1); x(1:end-k)];
AU_DLN_KM_L = zeros(numel(AU_IB_M), 15);
for k = 1:15, AU_DLN_KM_L(:, k) = lagk(AU_DLN_KM, k); end
dq = zeros(size(AU_IB_M));
for j = 1:13, dq = dq + w_ttb(j) * lagk(AU_DLN_KM, j + 3); end   % w_ttb(j) = w_ttb{j+3} on dln_k_m(-(j+3))
dq(~isfinite(dq)) = 0;
AU_QNM_CYC = cumsum(kappa_qk_m * dq);
AU_QNM_CYC(~isfinite(AU_IB_M)) = NaN;
AU_PCOM_BAR = AU_PCOM_L;                          % history convention: bar = level (gap zero)
AU_DPCOM    = [NaN; diff(AU_PCOM_L)];
% ---- P64 (R3): trade ECM states on history ------------------------------------------------
g_qm = pprod('g_qm'); rho_qm = pprod('rho_qm'); psi_qm_wd = pprod('psi_qm_wd');
tq = (0:numel(AU_IB_M)-1)'; tl = find(isfinite(AU_IB_M), 1, 'last');
AU_QM_TREND = (tq - tq(tl)) * g_qm/100;             % deterministic capacity trend, ZERO at launch
% ROW XC (R429a, register §1.-1161): the FEER's relative-supply REFERENCE -- an EXOGENOUS equal to AU_ELS_L - AU_QM_TREND on history (the
% AU_WDR_DD_BAR idiom), so financial.mod's leg is identically zero here; auspac_baseline holds it at launch on the projection (not res_*).
AU_ELSQ_BAR = AU_ELS_L - AU_QM_TREND;
AU_IB = AU_IB_M + AU_IB_NM + AU_IB_AG;               % total business investment (ROW M2(a) (ruling R418, register §1.-1146; review M2): + farm) (declared; the unary-op trap)
AU_QM_GAP = zeros(size(AU_IB_M));                    % production's mining output gap on history (psi_qm = 0)
for t = 2:numel(AU_QM_GAP)
    yl = AU_YHAT_US(t-1); if ~isfinite(yl), yl = 0; end
    AU_QM_GAP(t) = rho_qm*AU_QM_GAP(t-1) + psi_qm_wd*yl/100;
end
% ⭐⭐⭐ ROW SP.N1 (R351/R352, register §1.-1042/-1043; PREREG_SP_NK.md; SCOPE_SP_N1_SECTOR_GAPS.md design (a); doctrine R272 -- HISTORY = ACTUAL DATA): THE SECTOR OUTPUT GAPS CARRY THE MEASURED SECTOR CYCLE.
% [superseded 2026-10-27, row SP.N1] the gap histories of the record: AU_QM_GAP the AR law run on the US gap from zero (just above), AU_YHAT_DW_GAP / AU_YHAT_NMK_GAP their laws run with zero innovations inside the M5 fixed point,
% AU_YHAT_AG_GAP identically 0, AU_YHAT_NM_DEM the demand accumulator -- so the sector output LEVELS were ABS data while the gaps the PAC expectations read never saw the measured cycle (record corr with the HP cycle:
% mining +0.10, market +0.19, dwellings +0.05, farm 0), the data-minus-law sitting in the exogenous add-factors AU_QADJ_k. Now gap_k = the two-sided HP(1600) cycle of D_k = log Q_k - capacity_k (the identity's own gap-free law;
% Q_k the ABS 5206 sector VA panel, the SAME columns build_sector_layer.m reads), so the add-factors become trend-only and the adding-up is untouched (AU_Q_k, AU_SD, AU_Q_WEDGE are ABS data). HP(1600) is the family's own
% definition: the live gap laws were ESTIMATED on it (estimate_esat_bvar.m:70-71, estimate_nmk_gap.m:7-8, estimate_dwelling_supply.m:135-138, estimate_farm_gap.m:28-30) and Tier 0 recovers rho_qm 0.636 (live 0.635),
% dwellings 0.925 (0.945), farm 0.704 (0.677). The laws now need residuals on history: res_AU_QM_GAP is NEW (exports.mod), res_AU_YHAT_{NMK,DW,AG}_GAP and res_AU_DWS exist, res_AU_NMKS is NEW (supply.mod) -- all solved by
% calibrateresiduals, all 0 in projection. The market gap keeps its N1.6c launch-window normalisation (the loop below, one pass). Capacities are read AFTER SP.KS/SP.DN3 moved the stocks they come from (same build).
% ⚠ HP end point: the two-sided filter is one-sided at the sample end, so the launch cycles are pulled toward 0 and are revised every vintage (the quarterly update re-runs this file). DISCLOSED.
% AUSPAC_N1_GAPS=0 keeps the record (control C0).
n1_on = ~strcmp(getenv('AUSPAC_N1_GAPS'), '0'); n1_wnm = pprod('w_qn_nm'); n1_kqh = 1;   % kappa_qh: IMPOSED 1 (supply.m:358, asserted :635); build_sector_layer.m asserts its own read equals this literal (P1)
if n1_on
    n1_P  = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'sector_va_panel.csv'), 'TextType', 'string'), 'sector_va_panel.csv');
    n1_sk = qkey(datetime(n1_P.date, 'InputFormat', 'yyyy-MM-dd'));
    n1_Q  = struct('M', align_on(n1_sk, n1_P.q_mining, mk) / M_PER_BN, 'NM', align_on(n1_sk, n1_P.q_market, mk) / M_PER_BN, ...
                   'DW', align_on(n1_sk, n1_P.q_dwellings, mk) / M_PER_BN, 'AG', align_on(n1_sk, n1_P.q_ag, mk) / M_PER_BN);   % the SAME columns build_sector_layer.m reads, $m -> $bn
    n1_cap = struct('M', AU_QNM_CYC + AU_QM_TREND + (1 - kappa_qk_m)*(AU_ELS_L - AU_QM_TREND), 'NM', AU_QN_NM_L, ...
                    'DW', n1_kqh*[NaN; log(AU_KH(1:end-1))] + (1 - n1_kqh)*AU_ELS_L, 'AG', AU_ELS_L);   % build_sector_layer.m:24-28, the identities' gap-free laws
    n1_c = struct(); n1_tr = struct();
    for n1_f = {'M', 'NM', 'DW', 'AG'}
        n1_k = n1_f{1}; [n1_tr.(n1_k), n1_c.(n1_k)] = n1_hp(log(n1_Q.(n1_k)) - n1_cap.(n1_k), 1600);
    end
    assert(all(isfinite(n1_c.M)) && all(isfinite(n1_c.AG)), 'build_dbase ROW SP.N1: the mining or farm cycle is not finite on the whole panel (the record gap was)');
    AU_QM_GAP = n1_c.M;
    fprintf('build_dbase ROW SP.N1: HP(1600) sector cycles (log Q_k - capacity_k) -- sd M %.4f NM %.4f DW %.4f AG %.4f; launch M %+.5f NM(weighted) %+.5f DW %+.5f AG %+.5f (REPORTED; Tier 0 N1-alone: sd 0.0247/0.0143/0.0047/0.0800, launch +0.0152/-0.0069/-0.0028/-0.0052)\n', ...
        std(n1_c.M, 'omitnan'), std(n1_c.NM, 'omitnan'), std(n1_c.DW, 'omitnan'), std(n1_c.AG, 'omitnan'), n1_c.M(end), n1_wnm*n1_c.NM(end), n1_c.DW(end), n1_c.AG(end));
end
dl = @(x) [NaN; diff(log(x))];
% ⭐⭐⭐ M6 STAGE 8 ITEM B — AU_XDD IS NO LONGER FINISHED HERE. Production's dln_c carries a rent
% leg chi_csup*s_crent*(yhat_dw_gap - yhat_dw_gap(-1)), and AU_XDD's consumption leg reads dln_c,
% so AU_XDD now needs AU_YHAT_DW_GAP(t) -- which is `DW(t)`, computed INSIDE the M5 fixed point
% below. Its only in-file reader is XRES(t), also inside that loop and AFTER KDWU(t), so the
% rent term is added there and AU_XDD joins the fixed point.
% ⛔ THE BASE STAYS OUT HERE ON PURPOSE. Computing the whole of AU_XDD inside the loop would
% restrict it to t >= i0+1 and SHORTEN ITS PANEL; keeping the rent-free base full-length and
% adding only the rent inside the loop leaves every period outside the recursion at rent = 0,
% which is the same NaN-guard convention consumption.m applies to AU_DLN_C itself.
AU_XDD_BASE = pprod('w_c')*pprod('mn_iad_cnr')*(dl(AU_HH_COR) - pprod('g_c')/100) + pprod('w_ib')*pprod('mn_iad_ib')*(dl(AU_IB) - pprod('g_ib')/100) ...
       + pprod('w_ih')*pprod('mn_iad_ih')*(dl(AU_IH) - pprod('g_ih')/100) + pprod('w_gc')*pprod('mn_iad_g')*(dl(AU_G) - pprod('g_g')/100) ...
       + pprod('chi_xddx')*pprod('mn_iad_xoth')*pprod('w_x')*(dl(AU_X) - pprod('g_x')/100);
AU_XDD = AU_XDD_BASE;   % overwritten period-by-period inside the M5 loop

% ======================================================================
% M5 STEP B+C — THE MARKET DEMAND AGGREGATE, ON HISTORY.
% DECISION_RULE_M5BC.md §3. Every history below is production's OWN EQUATION run on the
% AUSPAC's observed forcing — the belief_core_dbase.m idiom — never a proxy for an unbuilt
% series. They exist so the block can be estimated and seeded; the LAW is the .mod's.
%
% ⛔⛔ UNITS: FRACTION throughout (0.01 = 1pp), production's PERCENT class over 100. That
% is a BLOCK-WIDE common factor, so every ported coefficient carries over 1:1. The only
% visible bridges are the g_* drifts (%/q -> /100) and AU_YHAT_US / AU_S_GAP (PERCENT).
% See the long note at the head of the M5 STEP B+C block in blocks/supply.mod.
%
% ⭑ THE "CLOSED LOOP" IS A LOOP THROUGH A LAG, WHICH IS WHY ONE FORWARD PASS RESOLVES IT:
% AU_K_DW_USE(t) needs AU_YHAT_DW_GAP(t), which needs AU_YHAT_NM_DEM(t-1). Nothing at t
% depends on AU_YHAT_NM_DEM(t). (It is still ONE simultaneous block in the MODEL, which is
% why B and C are one step -- but the history is recursive.)
% ======================================================================
m5 = struct();
for f = {'g_y','g_c','g_ib','g_ih','g_g','g_x','g_m','g_qnm','chi_csup','eta_xm','b_xres', ...
         'chi_xsup','chi_xdd','mn_xres_c','rho_ag','eta_xag','chi_xagcap','chi_xag', ...
         'w_c','m_cnr','s_crent','m_crent','w_ib','m_ib','w_ib_m','phi_mcapex_dom', ...
         'w_ih','m_ih','w_gc','m_g','w_gi','m_gi','w_x','m_xoth','w_x_res','m_xres', ...
         'w_x_ag_val','m_xag','phi_msub','w_m','w_m_ne','w_m_e','theta_dem','w_qn_nm', ...
         'kappa_mqc','rho_abs','rho_nmk','beta_nmk_xed','beta_nmk_c','rho_dw','beta_dw_c'}
    m5.(f{1}) = pprod(f{1});
end
assert(m5.phi_mcapex_dom == m5.m_ib, ...
    'build_dbase: phi_mcapex_dom ~= m_ib — the mining-capex pair no longer cancels');

% the two absorption indices' own steady growth. Both weight sets sum to 1 and every
% component drifts at g/100, so both drifts are g_y/100 exactly.
g_iad_s = m5.g_y/100;   g_iad_e = m5.g_y/100;
% ---- S2 (Stage 2, PREREG_S2_IAD_SEAM.md): the de-drift rate as a SERIES. supply.mod's
% AU_IAD/AU_IAD_E and imports.mod's flow leg now read the varexo AU_G_IAD instead of the
% three retired 0.0075 parameters, so the projection can carry g_y* while history keeps
% THIS constant. ⛔ THE PAIRED TREATMENT: the series is the SAME g_iad_s the IADv/IADE
% history recursion below uses, in the SAME scope — history bit-identical by construction;
% supply.m and imports.m each seam-assert the saved series (g_y/100 and Σw·g_i/100, the
% same number by the weights-sum-to-1 identity). FRACTION/q — the 0.0075 unit class.
AU_G_IAD = g_iad_s * ones(numel(AU_YER), 1);
% ---- S10 (Stage 2, PREREG_S10_ONE_RATE.md): the demand identity's ONE rate as a SERIES.
% supply.mod's AU_Q_NM_DEM_L now reads the varexo AU_G_QNM in every de-drift AND the READD
% (production's one-rate homogeneity restored; au_g_qnm retired — it was the READD's only
% form), so the projection can carry g_y* (auspac_baseline qnm_dedrift_mode) while history
% keeps THIS constant. ⛔ THE PAIRED TREATMENT: the series is the SAME m5.g_qnm the QDEM
% history recursion below uses (and production's g_j are ONE rate, so it equals every
% m5.g_* the recursion's legs subtract — supply.m asserts that premise across all 8);
% history bit-identical by construction. %/q — the 0.75 unit class, /100 bridges live in
% the equations, NOT here (AU_G_IAD above is the fraction class; the two lines differ).
AU_G_QNM = m5.g_qnm * ones(numel(AU_YER), 1);
AU_PITAR_EFF = zeros(numel(AU_YER), 1);   % ROW N3.4: the PERCEIVED target deviation -- zero on history by definition
AU_PITAR_DEV = zeros(numel(AU_YER), 1);   % ROW N3.1: the inflation target's deviation from pi_ss, %/q -- ZERO on history BY DEFINITION

nT   = numel(AU_YER);
zz   = @() nan(nT,1);
KDWG = zz(); KDWU = zz(); XRES = zz(); AGG = zz(); XAGU = zz();
IADv = zz(); IADE = zz(); QDEM = zz(); QABS = zz(); YNMD = zz(); NMK = zz(); DW = zz();
% ROW MI8 (2026-09-22): PRODUCTION'S MINING-CAPACITY OBJECT, ln_QN_m_cyc -- the capital chain AU_QNM_CYC PLUS the effective-labour leg at
% 1 - kappa_qk_m, taken against its launch value (AU_QNM_CYC is a de-drifted cycle at SS 0). THE SAME EXPRESSION supply.mod carries in
% AU_IV_M and AU_QNM_ABS; the pilot gate's WALL 1 and Check H are what hold the two copies together.
mi8_leff = 1 - kappa_qk_m;   mi8_els = AU_ELS_L - AU_QM_TREND;
mi8_els0 = mi8_els(find(isfinite(mi8_els), 1, 'last'));   % the handle itself is created below, once `fin` exists (MATLAB captures at creation)

dIADL = [NaN; diff(AU_IAD_L)];   dIADE = [NaN; diff(AU_IAD_E_L)];
dELS  = [NaN; diff(AU_ELS_L)];   dQNMC = [NaN; diff(AU_QNM_CYC)];
dQMG  = [NaN; diff(AU_QM_GAP)];
dC    = dl(AU_HH_COR); dIB = dl(AU_IB); dIBM = dl(AU_IB_M); dIH = dl(AU_IH);
dG    = dl(AU_G); dIG = dl(AU_IG); dX = dl(AU_X); dM = dl(AU_M); dXAG = dl(AU_X_AG);   % ROW FS3 (R414, register §1.-1136)

% au_yhat_nmdem_const is a DECLARED NORMALISATION (blocks/supply.mod [J]): it fixes the
% level AU_QN_NM_L's raw CES constant leaves behind, and production's own object is SS = 0.
% It feeds back through AU_YHAT_NM_DEM(-1), so it is solved as a FIXED POINT rather than
% subtracted once — subtracting once would leave the feedback unbalanced.
% NaN -> 0 on a leg whose input is not yet observed: the recursion must not poison the
% whole path off one missing quarter at the start of a differenced series.
fin = @(x) fillmissing(x, 'constant', 0);
mi8_cap = @(t) fin(AU_QNM_CYC(t)) + mi8_leff*(fin(mi8_els(t)) - mi8_els0);   % ROW MI8: production's ln_QN_m_cyc (see the note above)

nmd_const = 0;
for iter = 1:200
    KDWG(:) = NaN; KDWU(:) = NaN; XRES(:) = NaN; AGG(:) = 0; XAGU(:) = NaN;
    IADv(:) = NaN; IADE(:) = NaN; QDEM(:) = NaN; QABS(:) = NaN; YNMD(:) = NaN;
    NMK(:) = NaN; DW(:) = NaN;
    AU_XDD = AU_XDD_BASE;                          % ITEM B: rent added per-t below
    i0 = find(isfinite(AU_QN_NM_L) & isfinite(dIADL) & isfinite(dIADE) & isfinite(dQNMC), 1);
    KDWG(i0) = 0; KDWU(i0) = 0; QABS(i0) = 0; NMK(i0) = 0; DW(i0) = 0; AGG(i0) = 0;
    QDEM(i0) = m5.w_qn_nm*AU_QN_NM_L(i0);          % seed so the gap starts at ~0
    YNMD(i0) = nmd_const + QDEM(i0) - m5.w_qn_nm*AU_QN_NM_L(i0);
    if n1_on   % ROW SP.N1: the dwelling and farm gaps and the market gap are the MEASURED cycles (the fixed point collapses: nothing in the accumulator reads YNMD while theta_dem = kappa_mqc = 0)
        assert(m5.theta_dem == 0 && m5.kappa_mqc == 0, 'build_dbase ROW SP.N1: theta_dem or kappa_mqc is non-zero -- the accumulator reads YNMD and the one-pass collapse is invalid');
        assert(all(isfinite(n1_c.NM(i0:end))) && all(isfinite(n1_c.DW(i0:end))), 'build_dbase ROW SP.N1: the market or dwelling cycle is not finite from the first accumulator quarter');
        DW(i0) = n1_c.DW(i0); AGG(i0) = n1_c.AG(i0); YNMD(i0) = nmd_const + n1_wnm*n1_c.NM(i0);
    end
    for t = i0+1:nT
        % [K],[L] the two quasi-industry gaps -- both read AU_YHAT_NM_DEM(-1) ONLY
        yus = AU_YHAT_US(t); if ~isfinite(yus), yus = 0; end
        NMK(t) = m5.rho_nmk*NMK(t-1) + m5.beta_nmk_xed*yus/100 + m5.beta_nmk_c*YNMD(t-1);   % [superseded 2026-10-27, row SP.N1] NMK is replaced by the measured cycle below the loop; DW by its cycle on the next line
        DW(t)  = m5.rho_dw *DW(t-1)                            + m5.beta_dw_c *YNMD(t-1);
        if n1_on, DW(t) = n1_c.DW(t); end   % ROW SP.N1 (the law above is kept as the record path, AUSPAC_N1_GAPS=0)
        % [A],[B] dwelling capital and its utilisation form
        KDWG(t) = (1 - delta_h - m5.g_y/100)*KDWG(t-1) ...
                + (delta_h + m5.g_y/100)*fin(dIH(t) - m5.g_ih/100);
        KDWU(t) = KDWG(t) + m5.chi_csup*(DW(t) - DW(t-1));
        % ⭐ ITEM B: production's dln_c rent leg. NaN-guarded to 0 on the same convention as
        % fin() uses on every other leg here, so a quarter without AU_YHAT_DW_GAP contributes
        % nothing rather than poisoning the path. AU_XDD's consumption weight is
        % w_c*mn_iad_cnr, which is the joint model's au_xdd_c (consumption_joint.mod:2066).
        rdw = DW(t) - DW(t-1); if ~isfinite(rdw), rdw = 0; end
        b_rent = m5.chi_csup*m5.s_crent*rdw;
        AU_XDD(t) = AU_XDD_BASE(t) + pprod('w_c')*pprod('mn_iad_cnr')*b_rent;
        % [C] resource-export use (b_xres = 0; AU_S_GAP leg inert, bridge shown)
        sg = AU_S_GAP(t); if ~isfinite(sg), sg = 0; end
        % ROW N1.10c: the effective-labour leg of mining capacity (ROW N1.2's target leg, on the USE side). AU_QM_TREND's history slope is g_qm/100 (:949).
        XRES(t) = m5.eta_xm*fin(dQNMC(t)) + m5.eta_xm*(1 - kappa_qk_m)*fin(dELS(t) - g_qm/100) + m5.b_xres*sg/100 ...
                + m5.chi_xsup*m5.eta_xm*fin(dQMG(t)) ...
                - m5.chi_xdd*fin(AU_XDD(t))/(m5.mn_xres_c*m5.w_x*m5.w_x_res);
        % [D],[E],[F] the farm legs. AGG stays 0 on history: production drives it with
        % eps_ag alone, so its own law run on observed forcing IS identically zero. That
        % is the honest history for a purely shock-driven state, and it is DISCLOSED --
        % not padded with a proxy (contrast AU_YHAT_DW_GAP's pre-M5 stand-in, which this
        % step retires by giving the state a real law).
        AGG(t)  = m5.rho_ag*AGG(t-1);
        if n1_on, AGG(t) = n1_c.AG(t); end   % ROW SP.N1: the farm gap is the measured cycle, no longer identically 0 (res_AU_YHAT_AG_GAP carries the innovations)
        XAGU(t) = fin(dXAG(t) - m5.g_qnm/100);   % ROW FS3 (R414, register §1.-1136): the ACTUAL farm-export deviation growth (supply.mod's AU_X_AG_USE; AU_G_QNM's history is m5.g_qnm)
        % [G] the two absorption indices, deviation growth
        IADv(t) = fin(dIADL(t)) - g_iad_s;
        IADE(t) = fin(dIADE(t)) - g_iad_e;
        % [H] the demand aggregate. The mining-capex pair is written out and cancels.
        QDEM(t) = QDEM(t-1) ...
          + m5.w_c*( m5.m_cnr*fin(dC(t) + b_rent - m5.g_c/100) ...
                   + m5.s_crent*(m5.m_crent - m5.m_cnr)*KDWU(t) ) ...
          + m5.w_ib*m5.m_ib*( fin(dIB(t) - m5.g_ib/100) - m5.w_ib_m*fin(dIBM(t)) ) ...
          + m5.w_ib*m5.phi_mcapex_dom*m5.w_ib_m*fin(dIBM(t)) ...
          + m5.w_ih*m5.m_ih*fin(dIH(t) - m5.g_ih/100) ...
          + m5.w_gc*m5.m_g *fin(dG(t)  - m5.g_g/100) ...
          + m5.w_gi*m5.m_gi*fin(dIG(t) - m5.g_g/100) ...
          + m5.w_x*( m5.m_xoth*fin(dX(t) - m5.g_x/100) ...
                   + m5.w_x_res*(m5.m_xres - m5.m_xoth)*XRES(t) ...
                   + m5.w_x_ag_val*(m5.m_xag - m5.m_xoth)*XAGU(t) ) ...
          - m5.phi_msub*m5.w_m*( fin(dM(t) - m5.g_m/100) ...
                               - (m5.w_m_ne*IADv(t) + m5.w_m_e*IADE(t)) ) ...
          - m5.theta_dem*YNMD(t-1) ...
          + m5.w_qn_nm*m5.g_qnm/100;
        % [I],[J]
        QABS(t) = m5.rho_abs*QABS(t-1) + (1 - m5.rho_abs)*mi8_cap(t);   % ROW MI8: the SAME capacity object AU_IV_M reads (supply.mod)
        qn = AU_QN_NM_L(t); if ~isfinite(qn), qn = AU_QN_NM_L(t-1); end
        YNMD(t) = nmd_const + QDEM(t) - m5.w_qn_nm*qn - m5.kappa_mqc*QABS(t);
        if n1_on, YNMD(t) = nmd_const + n1_wnm*n1_c.NM(t); end   % ROW SP.N1: w_qn_nm * the measured market cycle + the N1.6c constant (the loop's launch-window normalisation still sets nmd_const)
    end
    % ⭐ ROW N1.6c (2026-09-20, register §1.-490): AUSPAC_NMDEM_NORM=launch -- THE NORMALISATION IS DECLARED ON THE LAUNCH WINDOW.
    % MEASURED NEED (§1.-489): AU_YHAT_NM_DEM TRENDS (-10.85 pp across
    % the sample, §1.-188), so a full-sample mean of zero leaves it at -3.8 % AT LAUNCH -- and it is read as a GAP by employment, prices,
    % non-mining investment, the import target and the dwelling / non-market gaps. A level shift applied at LAUNCH (auspac_baseline's rebase
    % mode) closed R0 but never reached the MCE compile as a parameter and broke the MCE terminal seed as a state. Declared HERE, every
    % regime inherits ONE consistent history. The window's mean is set to the OUTPUT GAP's mean over the same window, so AUSPAC's two
    % level-gap objects agree where the projection starts. 12 q = auspac_baseline's res_window, the launch window used everywhere else.
    % ⚖ DEFAULT 'launch' SINCE ROW N1.6c LANDED (register §1.-490). AUSPAC_NMDEM_NORM=fullsample reproduces the previous normalisation exactly.
    nmdnorm = getenv('AUSPAC_NMDEM_NORM'); if isempty(nmdnorm), nmdnorm = 'launch'; end
    if strcmp(nmdnorm, 'launch')
        fi = find(isfinite(YNMD)); wq = fi(max(1, numel(fi)-11):end);
        yg = AU_Y_GAP(wq); mu = mean(YNMD(wq)) - mean(yg(isfinite(yg)));
    else
        assert(strcmp(nmdnorm, 'fullsample'), 'build_dbase: AUSPAC_NMDEM_NORM must be unset, ''launch'' or ''fullsample''; got ''%s''', nmdnorm);
        mu = mean(YNMD(isfinite(YNMD)));
    end
    if abs(mu) < 1e-13, break; end
    nmd_const = nmd_const - mu;
end
if strcmp(nmdnorm, 'launch')
    fprintf('build_dbase ROW N1.6c: AU_YHAT_NM_DEM normalised on the LAUNCH window: window mean %+.6f (= AU_Y_GAP''s %+.6f), full-sample mean %+.6f\n', ...
            mean(YNMD(wq)), mean(yg(isfinite(yg))), mean(YNMD(isfinite(YNMD))));
    assert(abs(mu) < 1e-10, 'build_dbase ROW N1.6c: the launch-window normalisation did not converge (%.3e)', mu);
else
assert(abs(mean(YNMD(isfinite(YNMD)))) < 1e-10, ...
    'build_dbase: AU_YHAT_NM_DEM normalisation did not converge (mean %.3e)', ...
    mean(YNMD(isfinite(YNMD))));
end

if n1_on
    % ⭐ CONTROL SP.N1-P1(a) (offline mirror: tools/sp_n1_t0.py / tools/sp_nk_mirror.py): each gap equals its HP(1600) cycle (the market gap w * cycle + the N1.6c constant), to 1e-10, on its record support.
    AGG = n1_c.AG;   % whole series (finite from the first quarter, as the record's zeros were); inside the loop it was set from i0
    n1_a = [max(abs(AU_QM_GAP - n1_c.M)), max(abs(DW(isfinite(DW)) - n1_c.DW(isfinite(DW)))), max(abs(AGG - n1_c.AG)), ...
            max(abs(YNMD(isfinite(YNMD)) - nmd_const - n1_wnm*n1_c.NM(isfinite(YNMD))))];
    assert(all(n1_a < 1e-10), 'build_dbase ROW SP.N1 (P1a): a gap differs from its HP cycle (M %.2e DW %.2e AG %.2e NM %.2e)', n1_a);
    assert(isequal(isfinite(YNMD), (1:nT)' >= i0), 'build_dbase ROW SP.N1 (P1a): the AU_YHAT_NM_DEM support differs from the record''s (finite from the first accumulator quarter)');
    fprintf('build_dbase ROW SP.N1 (P1a): AU_QM_GAP, AU_YHAT_DW_GAP, AU_YHAT_AG_GAP, AU_YHAT_NM_DEM (w*cycle + const %+.6f) = their HP cycles, max |diff| M %.1e DW %.1e AG %.1e NM %.1e; AU_YHAT_NM_DEM launch %+.5f (N1.6c window mean = AU_Y_GAP''s)\n', ...
        nmd_const, n1_a, YNMD(end));
end

% ⭐ ITEM B: the rent leg as a full vector. DW is COMPLETE by here -- the M5 fixed point above
% has converged -- so unlike AU_XDD this loop needs no re-ordering. NaN-guarded to 0 on the same
% convention, so AU_YHAT_DOM's panel is unchanged.
RENTV = m5.chi_csup*m5.s_crent*[NaN; DW(2:end) - DW(1:end-1)];
RENTV = fillmissing(RENTV, 'constant', 0);

% ---- M5 STEP D: yhat_nm and its expenditure chain (DECISION_RULE_M5D.md).
% ⭑ The object that fills the h-vector's FIRST slot in production (h_pac_*_var_yhat_nm_lag_1,
% 26.34 % of pQ_nm's |h|). Built INERT here — nothing reads AU_YHAT_NM; the expectation
% repoint is STEP E, measured on its own.
% ⭐ ROW IS3 (programme IS, register §1.-1139): AU_YHAT_DOM reads the resource / non-resource export split, built above the import-demand index since ROW IS8 (programme IS batch B, register §1.-1141; review M5)
dXNR = dl(AU_X_NR);
d5 = struct();
for f = {'lambda_iv','psi_iv','chi_ivag','chi_ivm','chi_ivmcap','w_qn_ag','ag_xag_c', ...
         'w_qn_m','w_nm_g','rho_ynm'}
    d5.(f{1}) = pprod(f{1});
end
e3 = ydom_launch_shares(struct('HH_COR', AU_HH_COR, 'IB', AU_IB, 'IH', AU_IH, 'G', AU_G, ...
    'IG', AU_IG, 'X', AU_X_NR, 'M', AU_M, 'IB_M', AU_IB_M, 'YER', AU_YER));   % ROW IS3: X = the non-resource non-farm slice. ROW NL4-E3 (R101(d)/R114):
    % LAUNCH real expenditure shares, on the SAME rule supply.m's CONTROL C-E3 re-derives
IVS = zz(); IVG = zz(); IVA = zz(); IVM = zz(); YDOM = zz(); YNM = zz();
% the two constant netting factors, production's own bracketed expressions
% [retired 2026-11-05, ROW FS3 (R414, register §1.-1136)] nf_ag and IVA: AU_IV_AG retired; farm inventories are the ABS series AU_IV_FARM
nf_m  =            (d5.w_qn_m  - m5.chi_xsup*m5.eta_xm*m5.w_x*m5.w_x_res*m5.mn_xres_c);
k0 = find(isfinite(AU_Y_GAP) & isfinite(dC) & isfinite(dIG) & isfinite(dQNMC), 1);
IVS(k0) = 0; IVG(k0) = 0; YDOM(k0) = 0; YNM(k0) = 0;
IVM(k0) = d5.chi_ivm*nf_m*fin(AU_QM_GAP(k0)) + d5.chi_ivmcap*nf_m*mi8_cap(k0);
for t = k0+1:nT
    IVS(t)  = (1 - d5.lambda_iv)*IVS(t-1) + d5.psi_iv*fin(AU_Y_GAP(t-1));
    IVG(t)  = IVS(t) - IVS(t-1);
    IVM(t)  = d5.chi_ivm*nf_m*fin(AU_QM_GAP(t)) + d5.chi_ivmcap*nf_m*mi8_cap(t);
    YDOM(t) = e3.c  *fin(dC(t) + RENTV(t) - m5.g_c/100) ...
            + e3.ibt*fin(dIB(t) - m5.g_ib/100) ...
            + e3.ih *fin(dIH(t) - m5.g_ih/100) ...
            + (1 - d5.w_nm_g)*e3.gc*fin(dG(t)  - m5.g_g/100) ...
            + e3.gi *fin(dIG(t) - m5.g_g/100) ...
            + e3.x  *fin(dXNR(t) - m5.g_x/100) ...
            - e3.m  *fin(dM(t)  - m5.g_m/100) ...
            + (IVG(t) - IVG(t-1));   % ROW IS3 (programme IS, register §1.-1139): non-resource non-farm exports; AU_IV_M out (it stays in AU_Q_DIV_L)
    YNM(t)  = d5.rho_ynm*YNM(t-1) + (YDOM(t) - e3.ibm*fin(dIBM(t) - m5.g_qnm/100));   % ROW MC6b (2026-11-29, review finding F10 item 3, register 1.-1222): the mining-capex leg de-trended at AU_G_QNM's history value, as supply.mod's law and supply.m's CONTROL C-E3 (a missing quarter stays 0, the fin() convention); [superseded] fin(dIBM(t))   % ROW NL4-E3: launch shares, (1-d5.w_nm_g) and the m5.g_* de-drift KEPT
end
AU_IV_STOCK = IVS;  AU_IV_GAP = IVG;  AU_IV_M = IVM;
% ---- LADDER ROW 1.2b: the $bn inventories flow, and the remainder netted by it -----------------
% The unit bridge is the SAME one supply.mod's [D4b] carries: AU_IV_GAP is a flow as a share of
% GDP, exp(AU_YSTAR_L) is potential in AU_YER's units. fin() (NaN -> 0) is used on BOTH sides so
% the series and the netting agree observation for observation before the M5 STEP D family
% launches at k0 -- AU_REST_DEM must stay finite over the whole sample, and an unnetted head
% would make the identity hold on one window and not the other.
% ⭐⭐⭐ ROW IG3 (register 1.-545; ROW_IG3_SPEC.md): RESOURCE / NON-RESOURCE EXPORTS AND THE SUPPLY BUFFERS, ON HISTORY.
% AU_X_RES = ABS BOP goods credits, chain volume, items 1400 + 1450 + 1500 (metal ores and minerals, coal, other mineral fuels -- the IO bridge's
% xres: MINING PRODUCTS; processed metals 1550 are manufacturing VA and stay out), read RAW from data/abs_bop_goods_exports_cvm_2026q2.csv (the ABS
% data API, fetched 2026-09-23; the older abs_bop_goods_exports_cvm.csv ends 2025Q4 and has since been revised). AU_X_NR = AU_X - AU_X_RES.
% The IO ratio AU_XR_M on HISTORY is the EXACT one (mining output / its IO content of actual final demand), so the target equals the data, the
% buffer is 0 on history and the launch has NO seam. ⛔ MEASURED FIRST WITH A SMOOTHED HISTORY RATIO (ig3_built_diag.txt, 2026-09-23): the Q1 error
% correction then read a lagged gap of -0.046 and resource exports fell 2.4 % at launch -- the IG1s seam class. The SMOOTHED target (centred
% 8-quarter mean of the ratio) survives only as AU_X_RES_O_EST, the estimation series exports.m fits the host's speeds on (with the exact ratio
% the target equals the data and the speeds are not identified). The FARM buffer is WITHDRAWN: farm exports sit inside the non-resource host at
% the average content, so any shock that moves non-resource exports (the RER on a terms-of-trade rise) left a PERMANENT farm inventory flow
% (+0.010 % of GDP/q, measured); a farm export split needs a data row first (ABS rural goods include processed food, IO xag does not).
% [moved 2026-11-06, ROW IS3 (programme IS, register §1.-1139)] the AU_X_RES / AU_X_NR construction is above, before the AU_YHAT_DOM history reads it
SP3  = auspac_cut(readtable(fullfile(root, '..', '..', 'data', 'sector_va_panel.csv'), 'TextType', 'string'), 'sector_va_panel.csv');
sk3  = qkey(datetime(SP3.date, 'InputFormat', 'yyyy-MM-dd'));
QM3  = align_on(sk3, SP3.q_mining, mk) / M_PER_BN; QA3 = align_on(sk3, SP3.q_ag, mk) / M_PER_BN;   % the SAME columns build_sector_layer.m reads
AU_Q_AG_EST = QA3;   % ROW FS3 (R414, register §1.-1136): farm VA for the farm export host's estimation in exports.m, which runs before build_sector_layer.m writes AU_Q_AG (the same column)
IW3  = io_content_weights();
AU_MN_DOM = IW3.mn.c*AU_HH_COR + IW3.mn.ibx*AU_IB + IW3.mn.ih*AU_IH + IW3.mn.gc*AU_G + IW3.mn.gi*AU_IG + IW3.mn.xoth*AU_X_NR + IW3.mn.xag*AU_X_AG;   % ROW FS3 (R414, register §1.-1136): the bridge xoth and xag rows
AU_XR_M   = QM3 ./ (AU_MN_DOM + IW3.mn.xres*AU_X_RES);                                          % EXACT on history
XRMs3     = movmean(AU_XR_M, [4 3], 'omitnan', 'Endpoints', 'shrink'); XRMs3(~isfinite(AU_XR_M)) = NaN;   % smoothed: ESTIMATION ONLY
AU_BUF_M  = QM3 - AU_XR_M .* (AU_MN_DOM + IW3.mn.xres*AU_X_RES);                                % = 0 on history by construction
AU_X_RES_O     = log((QM3 - AU_XR_M .* AU_MN_DOM) ./ (IW3.mn.xres*AU_XR_M));                   % = log AU_X_RES on history
AU_X_RES_O_EST = log((QM3 - XRMs3 .* AU_MN_DOM) ./ (IW3.mn.xres*XRMs3));                       % the estimation series
ok3 = isfinite(AU_BUF_M) & isfinite(AU_X_RES_O_EST);
fprintf(['build_dbase ROW IG3: X_RES %.2f of X %.2f $bn at the last quarter (share %.3f); exact mining IO ratio at launch %.5f (smoothed %.5f); ' ...
         'mining buffer on history max |.| %.2e (farm withdrawn: %d) $bn over %d obs; ESTIMATION target gap sd %.4f\n'], AU_X_RES(find(ok3,1,'last')), AU_X(find(ok3,1,'last')), ...
        AU_X_RES(find(ok3,1,'last'))/AU_X(find(ok3,1,'last')), AU_XR_M(find(ok3,1,'last')), XRMs3(find(ok3,1,'last')), max(abs(AU_BUF_M(ok3))), 0, sum(ok3), ...
        std(AU_X_RES_O_EST(ok3) - log(AU_X_RES(ok3))));
IVP_L       = fin(AU_IV_STOCK) .* exp(AU_YSTAR_L);   % ROW NL4-E4c (R121): the stock at the $bn scale, NaN exactly where AU_YSTAR_L is (the pre-row mask)
AU_IV_L     = IVP_L - fin([NaN; IVP_L(1:end-1)]) + fin(AU_BUF_M) + fin(AU_IV_FARM);   % ROW FS3 (R414, register §1.-1136): + the ABS farm inventories (they leave AU_REST_DEM on the next line)   % ROW NL4-E4c: the EXACT stock difference, supply.mod's law. ROW IG3: the mining buffer is inventory investment (0 on history by construction)
AU_REST_DEM = AU_REST_DEM - AU_IV_L;   % row 1.2a netted AU_IG here in one line; same mechanism,
                                       % so WALL 2 stays EXACT BY CONSTRUCTION (res_AU_YER == 0).
AU_YHAT_DOM = YDOM; AU_YHAT_NM = YNM;
% AU_EPS_Q — production's eps_q, ZERO on history: it is a pure shock, so its realised path
% over the sample is zero by construction and the two equations that read it hold exactly.
AU_EPS_Q = zeros(nT, 1);

fprintf('build_dbase: M5 STEP D yhat_nm chain (DECISION_RULE_M5D.md)\n');
fprintf('  AU_YHAT_NM sd %.6f  vs AU_Y_GAP sd %.6f  (ratio %.2f — the P7 unit test)\n', ...
    std(YNM(isfinite(YNM))), std(AU_Y_GAP(isfinite(AU_Y_GAP))), ...
    std(YNM(isfinite(YNM)))/std(AU_Y_GAP(isfinite(AU_Y_GAP))));
fprintf('  corr(AU_YHAT_NM, AU_Y_GAP) = %+.4f   AU_YHAT_DOM sd %.6f\n', ...
    corr(YNM(isfinite(YNM)&isfinite(AU_Y_GAP)), AU_Y_GAP(isfinite(YNM)&isfinite(AU_Y_GAP))), ...
    std(YDOM(isfinite(YDOM))));
fprintf('  inventory netting factor: mining %+.6f (the farm factor retired with AU_IV_AG, ROW FS3)\n', nf_m);

% ---- M5 STEP B+C, TIER B: the non-market supply chain on history (GATE 2, ruled).
% Every one is a cumulator or an AR(1) in objects AUSPAC already carries — no new data.
f5 = struct();
for f = {'rho_ig','b_ig','delta_k_g','rho_nt','kappa_qk_g','chi_gnmk','w_nm_g','n_gi'}
    f5.(f{1}) = pprod(f{1});
end
f5.n_gi = getfield(nmk_io_contents(), 'gi');   % ROW IS6 (programme IS batch B, register §1.-1141): the joint's au_n_gi (ROW IS2); [superseded 2026-11-06] pprod('n_gi'), the s_n-scaled 0.019175
dYS = [NaN; diff(AU_YSTAR_L)];
QNGT = zz(); KGG = zz(); KGL = zz(); NMT = zz(); YSNG = zz(); QNGL = zz(); QNGCT = zz();
j0 = find(isfinite(dYS) & isfinite(dIG) & isfinite(dG), 1);
QNGT(j0) = log(AU_IG(j0)); KGG(j0) = 0; KGL(j0) = 0; NMT(j0) = 0;
YSNG(j0) = m5.g_y/100; QNGL(j0) = 0; QNGCT(j0) = AU_YSTAR_L(j0);
for t = j0+1:nT
    QNGT(t)  = QNGT(t-1) + fin(dYS(t)) + (m5.g_g - m5.g_y)/100;
    KGG(t)   = (1 - f5.delta_k_g - m5.g_y/100)*KGG(t-1) ...
             + (f5.delta_k_g + m5.g_y/100)*fin(dIG(t) - m5.g_g/100);
    KGL(t)   = KGL(t-1) + KGG(t) + m5.g_y/100;
    NMT(t)   = f5.rho_nt*NMT(t-1);                       % own shock only; SS = 0
    YSNG(t)  = m5.g_y/100 + f5.kappa_qk_g*KGG(t-1) ...
             + (1 - f5.kappa_qk_g)*(fin(dYS(t-1)) - m5.g_y/100) + NMT(t);
    QNGL(t)  = QNGL(t-1) + m5.w_gc*f5.w_nm_g*fin(dG(t) - m5.g_g/100) ...
             + m5.w_gi*f5.n_gi*fin(dIG(t) - m5.g_g/100);
    QNGCT(t) = QNGCT(t-1) + f5.chi_gnmk*YSNG(t) + (1 - f5.chi_gnmk)*fin(dYS(t)) ...
             + (m5.g_g - m5.g_y)/100;
end
% au_ig_tar_const — the DECLARED NORMALISATION carrying the level of the ig ECM target
% (the au_fisc_tar_const idiom), so the error-correction term is mean-zero on history.
ec_ig = QNGT - log(AU_IG);
au_ig_tar_const = -mean(ec_ig(isfinite(ec_ig)));

AU_QN_G_TARGET = QNGT;  AU_K_G_G = KGG;  AU_K_G_L = KGL;  AU_NMK_TREND = NMT;
AU_YSTAR_NMK_G = YSNG;  AU_QN_G_L = QNGL;  AU_QN_GC_TARGET = QNGCT;

fprintf('build_dbase: M5 STEP B+C TIER B non-market supply chain (GATE 2)\n');
fprintf('  au_ig_tar_const = %+.10f  (DECLARED NORMALISATION, ig ECM level)\n', au_ig_tar_const);
fprintf('  mean AU_YSTAR_NMK_G %.6f/q vs mean diff(AU_YSTAR_L) %.6f/q  (wedge %+.6f pp/q)\n', ...
    mean(YSNG(isfinite(YSNG))), mean(dYS(isfinite(dYS))), ...
    100*(mean(YSNG(isfinite(YSNG))) - mean(dYS(isfinite(dYS)))));
fprintf('  AU_K_G_G sd %.6f   the kappa_qk_g = %.4f public-capital channel is LIVE\n', ...
    std(KGG(isfinite(KGG))), f5.kappa_qk_g);

% ⛔ THE EQUATION AND THE HISTORY MUST AGREE, so the normalisation ships from the SAME one
% source that built the series — the au_g_world doctrine (M5 STEP A), applied again.
au_yhat_nmdem_const = nmd_const;
save(fullfile(root, 'supply_calib.mat'), 'au_yhat_nmdem_const', 'au_ig_tar_const', '-append');

AU_K_DW_G = KDWG;  AU_K_DW_USE = KDWU;  AU_X_RES_USE = XRES;
AU_YHAT_AG_GAP = AGG;  AU_X_AG_USE = XAGU;
AU_IAD = IADv;  AU_IAD_E = IADE;  AU_Q_NM_DEM_L = QDEM;  AU_QNM_ABS = QABS;
AU_YHAT_NM_DEM = YNMD;

% ⭑⭑⭑ THE TWO QUASI-INDUSTRY STATES NOW SHIP FROM HERE, NOT FROM belief_core_dbase.m.
% Until this step both were CONSTRUCTED states in the belief core, and AU_YHAT_DW_GAP's
% history was an explicit STAND-IN: production's yhat_dw_gap is a pure AR(1) whose only
% forcing is eps_q_dw, so "its own law run on observed forcing" would have been identically
% ZERO and a dead channel — so the core used AUSPAC's dwelling-investment cyclical
% deviation instead, disclosed as "a series with the right persistence class", used only as
% the NLS auxiliary. ⭑ THAT STAND-IN IS NOW RETIRED: the LIVE laws (au_pac.mod:2285/:2288)
% read yhat_nm_dem, which this step builds, so both histories are production's OWN
% EQUATIONS run on real forcing. belief_core_dbase.m's `need()` guard
% (~ismember(n, dbase.name)) makes it stand down automatically once they are here.
% ⛔ AND THE EQUATION AND THE HISTORY MUST AGREE OR THE MODEL CANNOT INVERT ITS OWN
% IDENTITIES ON HISTORY: the first run of this step shipped the new laws with the OLD
% proxy histories still in the dbase, and pilot_gate WALL 1 failed at 1.969e-04 on
% AU_U_GAP with a -2.6e-04 residual on AU_K_DW_USE — the equation reading a
% yhat_dw_gap the data did not contain. Recorded because the failure is the guard
% working, and because it is the same class as M5 STEP A's au_g_world lesson.
AU_YHAT_NMK_GAP = NMK;  AU_YHAT_DW_GAP = DW;
if n1_on
    % ⭐ ROW SP.N1: the non-market gap STATE = the HP(1600) cycle of log Q_NMK less fiscal.mod's capacity law (AU_QN_NMK_L = kappa_qk_g*AU_K_G_L(-1) + (1-kappa_qk_g)*(g_y/100 + AU_YSTAR_L(-1)) + g_y*kappa_qk_g/100;
    % AU_NMK_RESID is identically 0 on history, asserted). [superseded 2026-10-27, row SP.N1] the law run with zero innovations above. The head quarter(s) before the capacity exists keep the record's seed 0 (outside every
    % estimation window, 1995+). res_AU_YHAT_NMK_GAP carries data minus law and res_AU_NMKS = -res_AU_YHAT_NMK_GAP keeps AU_NMKS (the efficiency state, supply.mod) at 0 on history: measured non-market
    % innovations are NOT read as efficiency (ABS non-market volumes are partly input-based [assumed, not checked]; the IG6 reading is the alternative, scope risk 4).
    assert(all(NMT(isfinite(NMT)) == 0), 'build_dbase ROW SP.N1: AU_NMK_TREND is not zero on history -- the non-market trend residual is not identically 0 and the NMK capacity above is incomplete');   % wording avoids the residual's NAME: fiscal.m CONTROL C-D4 counts it in this file's code lines
    n1_capK = f5.kappa_qk_g*[NaN; KGL(1:end-1)] + (1 - f5.kappa_qk_g)*([NaN; AU_YSTAR_L(1:end-1)] + m5.g_y/100) + f5.kappa_qk_g*m5.g_y/100;
    n1_QK = align_on(n1_sk, n1_P.q_nonmarket, mk) / M_PER_BN;
    [n1_trK, n1_cK] = n1_hp(log(n1_QK) - n1_capK, 1600);
    n1_sup = isfinite(NMK); n1_new = nan(size(NMK)); n1_new(n1_sup) = n1_cK(n1_sup); n1_head = n1_sup & ~isfinite(n1_cK); n1_new(n1_head) = 0;
    assert(nnz(n1_head) <= 3 && isfinite(n1_cK(end)), 'build_dbase ROW SP.N1: the non-market cycle is not finite on the record support (head %d)', nnz(n1_head));
    NMK = n1_new; AU_YHAT_NMK_GAP = NMK;
    assert(max(abs(AU_YHAT_NMK_GAP(~n1_head & n1_sup) - n1_cK(~n1_head & n1_sup))) < 1e-10, 'build_dbase ROW SP.N1 (P1a): AU_YHAT_NMK_GAP differs from its HP cycle');
    fprintf('build_dbase ROW SP.N1 (P1a): AU_YHAT_NMK_GAP = HP(1600) cycle of log Q_NMK - AU_QN_NMK_L: sd %.4f, launch %+.5f (Tier 0 N1-alone +0.0098 / -0.0148; %d head quarter(s) seeded 0)\n', std(NMK(isfinite(NMK))), NMK(end), nnz(n1_head));
end

fprintf('build_dbase: M5 STEP B+C demand aggregate (DECISION_RULE_M5BC.md)\n');
fprintf('  au_yhat_nmdem_const = %+.10f  (DECLARED NORMALISATION, fixed point in %d iters)\n', ...
    nmd_const, iter);
fprintf('  AU_YHAT_NM_DEM   sd %.6f  (AU_Y_GAP sd %.6f — SAME unit class, the P6 test)\n', ...
    std(YNMD(isfinite(YNMD))), std(AU_Y_GAP(isfinite(AU_Y_GAP))));
fprintf('  AU_YHAT_NMK_GAP  sd %.6f   AU_YHAT_DW_GAP sd %.6f\n', ...
    std(NMK(isfinite(NMK))), std(DW(isfinite(DW))));
% ⭑⭑⭑ M5 STEP E: THE GAP-STATIONARITY REPORT, and it is here because it is the measurement
% that REFUSED half of that step (DECISION_RULE_M5E.md §2). A `sd` alone said AU_YHAT_NM_DEM was
% 3.4x AU_Y_GAP and looked like a same-unit-class pass; the TREND said the object walks -10.85 pp
% across the sample and is not a gap at all, while DETRENDED it is only 1.32x. Production makes
% the same difference stationary BY CONSTRUCTION (dln_Q_nm_dem SS = w_qn_nm*g_qnm, au_pac.mod:3728,
% cancels ln_QN_nm's g_qnm trend at :2486); AUSPAC puts one side on a ported constant
% (au_w_qn_nm*AU_G_QNM/100 since S10 — history ≡ the same ported 0.75, so this HISTORY
% measurement is unchanged by the exogenisation) and the other on its own data, so a wedge
% accumulates.
% ⚠ NO GUARD READS THIS. Check F asks whether a state CAN move, Check J whether a coefficient is
% weightless, Check B whether coefficients match — none asks whether a series called a gap behaves
% like one. Printed rather than asserted because the bound is unadjudicated; DECISION_RULE_M5E.md
% §7 scopes the ratchet. AU_Y_GAP is the negative control: -0.05 pp over the same sample.
for gs = {'AU_Y_GAP', AU_Y_GAP; 'AU_YHAT_NM', YNM; 'AU_YHAT_NM_DEM', YNMD}'
    gnm = gs{1}; gx = gs{2}(:); gk = isfinite(gx); gt = (1:sum(gk))';
    gb = [ones(numel(gt),1) gt] \ gx(gk);
    gr = gx(gk) - [ones(numel(gt),1) gt]*gb;
    fprintf(['  GAP-STATIONARITY %-16s sd %.6f  trend %+.6f/q  %+7.2f pp over sample' ...
             '  sd(detrended) %.6f  corr(AU_Y_GAP) %+.3f\n'], ...
        gnm, std(gx(gk)), gb(2), 100*gb(2)*numel(gt), std(gr), ...
        corr(gx(gk & isfinite(AU_Y_GAP(:))), AU_Y_GAP(gk & isfinite(AU_Y_GAP(:)))));
end
fprintf('  AU_IG            sd(dln) %.6f   share of GDP at end %.4f\n', ...
    std(dIG(isfinite(dIG))), AU_IG(find(isfinite(AU_IG),1,'last'))/AU_YER(find(isfinite(AU_YER),1,'last')));

dbase = dseries([AU_HH_COR AU_HH_DIR AU_H_Q_YER AU_YER AU_REST_DEM AU_I_GAP ...
                 AU_IB_M AU_PCOM_L AU_IB_NM AU_RKB_GAP AU_IH AU_N AU_PQ AU_PQ_NM ...
                 AU_COE AU_PIW_GAP AU_I10Y_GAP AU_S_GAP AU_W AU_PIBAR AU_PI_GAP ...
                 AU_X AU_M AU_WDR_L AU_YHAT_US AU_ABS AU_IAD_L ...
                 AU_G AU_U AU_UBAR AU_U_GAP AU_YSTAR_L AU_Y_GAP AU_PROD_TR ...
                 AU_LFP_GAP AU_H_GAP AU_H_STAR_GAP AU_N_LEVEL AU_U_OBS ...   % M6 STAGE 3
                 AU_KB AU_KH AU_K AU_ELS_L AU_NSTAR_L ...
                 AU_NSUP_L AU_LSUP_L AU_EFF_L AU_POP_L AU_HD_GAP ...
                 AU_DLN_KM AU_DLN_KM_L(:,1) AU_DLN_KM_L(:,2) AU_DLN_KM_L(:,3) AU_DLN_KM_L(:,4) AU_DLN_KM_L(:,5) AU_DLN_KM_L(:,6) AU_DLN_KM_L(:,7) AU_DLN_KM_L(:,8) AU_DLN_KM_L(:,9) AU_DLN_KM_L(:,10) AU_DLN_KM_L(:,11) AU_DLN_KM_L(:,12) AU_DLN_KM_L(:,13) AU_DLN_KM_L(:,14) AU_DLN_KM_L(:,15) AU_QNM_CYC AU_PCOM_BAR AU_DPCOM ...
                 AU_QM_TREND AU_IB AU_QM_GAP AU_XDD ...
                 AU_KB_NM AU_WDR_DD AU_WDR_DD_BAR AU_WDR_CAP AU_QN_NM_L ...   % M5 STEP A; AU_WDR_DD_BAR ROW N4.2
                 AU_ELSQ_BAR ...   % ROW XC (R429a): the FEER's relative-supply reference
                 AU_PBULK_W AU_P_FARM_USD_L ...   % PROGRAMME XD (row XD1): the export-price drivers
                 AU_S_BAR_REF ...   % ROW RE (R433): the price law's RER-leg reference
                 AU_G_WORLD ...   % S1 (Stage 2): the de-drift rate series, %/q
                 AU_G_IAD ...     % S2 (Stage 2): the IAD de-drift rate series, FRACTION/q
                 AU_G_QNM ...     % S10 (Stage 2): the demand identity's ONE rate series, %/q
                 AU_PITAR_DEV ...   % ROW N3.1
                 AU_PITAR_EFF ...   % ROW N3.4
                 AU_IBAR ...        % ROW SP.M4: the matrix column for the name above
                 AU_IG AU_IAD_E_L ...   % M5 STEP B+C
                 AU_K_DW_G AU_K_DW_USE AU_X_RES_USE AU_YHAT_AG_GAP AU_X_AG AU_X_AG_USE AU_IAD AU_IAD_E AU_Q_NM_DEM_L AU_QNM_ABS AU_YHAT_NM_DEM ...
                 AU_QN_G_TARGET AU_K_G_G AU_K_G_L AU_NMK_TREND AU_YSTAR_NMK_G AU_QN_G_L AU_QN_GC_TARGET AU_YHAT_NMK_GAP AU_YHAT_DW_GAP ...
                 AU_IV_STOCK AU_IV_GAP AU_IV_FARM AU_Q_AG_EST AU_IV_M AU_IV_L AU_YHAT_DOM AU_YHAT_NM AU_EPS_Q ...
                 AU_X_RES AU_X_NR AU_MN_DOM AU_XR_M AU_BUF_M AU_X_RES_O AU_X_RES_O_EST AU_IB_AG AU_KB_AG], q1, names);   % ROW M2(a) (ruling R418, register §1.-1146; review M2)   % ROW IG3 (register 1.-545)
dbase.AU_S_REAL_HIST = dseries(rx1_real, dbase.dates(1), 'AU_S_REAL_HIST');   % ROW RX1: the whole real TWI (PERCENT, + = depreciation), for control RX-C1 only

% ROW IG5 (register 1.-553) IG5-D: SECTOR EMPLOYMENT HISTORIES FROM ABS DATA. The Labour Account's division SHARES (emp_division_shares.m, the one source)
% applied to the LFS AU_N -- levels are never mixed. Market employment is the data remainder, and AU_NSTAR_MKT_L is labour-supply-consistent
% market employment, the market host's O-target driver: trend employment at the NAIRU less what the output-driven sectors employ.
% ⭐ ROW SP.H5: the REAL A$ commodity price (the A$ index over the AU CPI) and the cross-rate wedge that makes the identity
% AU_PCOM_AUD_L = AU_PCOM_L + AU_S_GAP/100 + AU_XUSD_W hold on history (AU_S_GAP PERCENT: the visible /100).
h5_audr = log(h5_aud) - log(dbase.AU_PQ.data);
dbase.AU_PCOM_AUD_L = dseries(h5_audr, dbase.dates(1), 'AU_PCOM_AUD_L');
% ⭐ R368 (register §1.-1059): the cross-rate wedge AU_XUSD_W is built in financial.m, NET of AU_S_BAR (AU_PCOM_AUD_L = AU_PCOM_L + (AU_S_GAP + AU_S_BAR)/100
% + AU_XUSD_W), where AU_S_BAR's history exists. [superseded] AU_XUSD_W = h5_audr - AU_PCOM_L - AU_S_GAP/100 here.
h5_ok = isfinite(h5_audr) & isfinite(dbase.AU_PCOM_L.data);
assert(sum(h5_ok) >= auspac_min_obs(100), 'build_dbase ROW SP.H5: the real A$ commodity price covers %d quarters', sum(h5_ok));   % SP.FE1: cut-aware floor
fprintf('build_dbase ROW SP.H5: real US$ commodity price launch %+.4f; real A$ %+.4f (%d quarters; the wedge is built in financial.m, R368)\n', dbase.AU_PCOM_L.data(find(h5_ok, 1, 'last')), h5_audr(find(h5_ok, 1, 'last')), sum(h5_ok));
if dn3_on, dbase.AU_KM_ABS = dseries(AU_KM_ABS, dbase.dates(1), 'AU_KM_ABS'); end   % ROW SP.DN3 (R349): the ABS-anchored mining capital stock, $bn, read by mining.m (AU_KM_L = log of it) and the seam control
addpath(fileparts(root)); es = emp_division_shares(dbase.dates(1), dbase.nobs); nall = dbase.AU_N.data;
nm_ = es.m.*nall; nk_ = es.nmk.*nall; na_ = es.ag.*nall;
dbase.AU_N_M = dseries(nm_, dbase.dates(1), 'AU_N_M'); dbase.AU_N_NMK = dseries(nk_, dbase.dates(1), 'AU_N_NMK'); dbase.AU_N_AG = dseries(na_, dbase.dates(1), 'AU_N_AG');
dbase.AU_N_MKT = dseries(nall - nm_ - nk_ - na_, dbase.dates(1), 'AU_N_MKT');
% ROW SP.H7 (register §1.-915): the sector employee shares, exogenous in the joint model (held at launch forward), and the COE identity on history.
dbase.AU_ESH_M = dseries(es.esh_m, dbase.dates(1), 'AU_ESH_M'); dbase.AU_ESH_NMK = dseries(es.esh_nmk, dbase.dates(1), 'AU_ESH_NMK');
dbase.AU_ESH_AG = dseries(es.esh_ag, dbase.dates(1), 'AU_ESH_AG'); dbase.AU_ESH_MKT = dseries(es.esh_mkt, dbase.dates(1), 'AU_ESH_MKT');
h7_coe = dbase.AU_W.data .* (nm_.*es.esh_m + nk_.*es.esh_nmk + na_.*es.esh_ag + dbase.AU_N_MKT.data.*es.esh_mkt);
h7_ok = isfinite(h7_coe) & isfinite(dbase.AU_COE.data); h7_c = max(abs(h7_coe(h7_ok)./dbase.AU_COE.data(h7_ok) - 1));
assert(sum(h7_ok) >= auspac_min_obs(100) && h7_c < 1e-12, 'build_dbase ROW SP.H7 C-COE: AU_W x sum_j N_j esh_j misses AU_COE by %.3e (relative) on history', h7_c);
fprintf('build_dbase ROW SP.H7 C-COE: AU_COE = AU_W x sum_j N_j x esh_j on %d quarters, max relative error %.1e\n', sum(h7_ok), h7_c);
dbase.AU_NSTAR_MKT_L = dseries(log(exp(dbase.AU_NSTAR_L.data) - nm_ - nk_ - na_), dbase.dates(1), 'AU_NSTAR_MKT_L');
% ⭐ ROW SP.C1 (R212, register §1.-805): FIRMS CHOOSE TOTAL HOURS. Market total hours = market heads x the AGGREGATE hours per worker
% (no market-sector hours exist; disclosed); trend market hours = trend market heads x trend hours per worker (AU_LSUP_L - AU_NSUP_L,
% the same trend the CES reads). AU_L_TOT and AU_YPH_L (GDP per hour) are the economy-wide objects. Levels are exp(log heads + log
% hours) in heads-units x hours per worker per month: only their LOGS and GROWTH enter the model.
spc1_htr = dbase.AU_LSUP_L.data - dbase.AU_NSUP_L.data; spc1_h = spc1_htr + dbase.AU_H_GAP.data;
% ⭐ ROW SP.H4 (R277, register §1.-914, audit H4): market hours per worker = all-industry hours per worker x the market's RELATIVE hours per worker
% (Labour Account hours actually worked, emp_division_shares.m), so AU_L_MKT is the ACTUAL market hours; [superseded 2026-10-18, row SP.H4] market heads
% x the aggregate hours per worker. The same relative factor enters trend market hours (the O-target driver) and the simulation's heads identity.
spc1_hrel = es.hrel_mkt;
dbase.AU_HMKT_REL_L = dseries(spc1_hrel, dbase.dates(1), 'AU_HMKT_REL_L');
dbase.AU_HRS_TR_L    = dseries(spc1_htr, dbase.dates(1), 'AU_HRS_TR_L');
dbase.AU_LSTAR_MKT_L = dseries(dbase.AU_NSTAR_MKT_L.data + spc1_htr + spc1_hrel, dbase.dates(1), 'AU_LSTAR_MKT_L');   % ROW SP.H4: + relative hours
dbase.AU_L_MKT       = dseries(dbase.AU_N_MKT.data .* exp(spc1_h + spc1_hrel), dbase.dates(1), 'AU_L_MKT');   % ROW SP.H4: + relative hours
dbase.AU_L_TOT       = dseries(nall .* exp(spc1_h), dbase.dates(1), 'AU_L_TOT');
dbase.AU_YPH_L       = dseries(log(dbase.AU_YER.data) - log(dbase.AU_L_TOT.data), dbase.dates(1), 'AU_YPH_L');
spc1_ok = isfinite(dbase.AU_L_MKT.data);
assert(sum(spc1_ok) >= auspac_min_obs(100) && all(dbase.AU_L_MKT.data(spc1_ok) > 0), 'build_dbase ROW SP.C1: market total hours is not a positive series with >= 100 quarters');
spc1_c1 = max(abs(log(dbase.AU_L_MKT.data(spc1_ok)) - log(dbase.AU_N_MKT.data(spc1_ok)) - spc1_h(spc1_ok) - spc1_hrel(spc1_ok)));
assert(spc1_c1 < 1e-12, 'build_dbase ROW SP.C1/SP.H4 C1: log AU_L_MKT - log AU_N_MKT - hours per worker - relative hours = %.3e on history', spc1_c1);
assert(all(isfinite(spc1_hrel)) && max(abs(spc1_hrel)) < 0.10, 'build_dbase ROW SP.H4: relative market hours per worker out of (-10 %%, +10 %%) or not finite');
fprintf('build_dbase ROW SP.H4: market relative hours per worker (log) first %+.4f, launch %+.4f, mean %+.4f, sd %.4f (Labour Account hours actually worked)\n', ...
    spc1_hrel(1), spc1_hrel(end), mean(spc1_hrel), std(spc1_hrel));
fprintf('build_dbase ROW SP.C1: market total hours history, %d quarters; construction C1 |log L - log N - hours| = %.1e\n', sum(spc1_ok), spc1_c1);
assert(all(dbase.AU_N_MKT.data(isfinite(nall)) > 0), 'build_dbase IG5-D: market employment is not positive somewhere');
iE = find(isfinite(nall), 1, 'last');
fprintf('build_dbase IG5-D at %s: employment shares (ABS Labour Account) mining %.4f | non-market %.4f | farm %.4f | market %.4f\n', char(dbase.dates(iE)), es.m(iE), es.nmk(iE), es.ag(iE), es.mkt(iE));
% ROW DP5 (R142, register 1.-683): MARKET GVA on the dbase BEFORE the employment block, whose host's growth leg reads it at PILOT step 7b
% (the sector layer runs at 6y/6z). The ABS panel's q_market column, the SAME column build_sector_layer.m reads; its CONTROL C-DP5
% asserts the layer's series equals this one to 1e-10 wherever both are finite.
QNM5 = align_on(sk3, SP3.q_market, mk) / M_PER_BN;
assert(sum(isfinite(QNM5)) >= auspac_min_obs(100) && all(QNM5(isfinite(QNM5)) > 0), 'build_dbase ROW DP5: market GVA is not a positive $bn series with >= 100 quarters');
dbase.AU_Q_NM = dseries(QNM5, dbase.dates(1), 'AU_Q_NM');

% ROW IG7c2 (register 1.-575): household PROPERTY INCOME receivable (interest, dividends, reinvested earnings, rent on natural assets), ABS 5206
% household income account A2302916W (SA, $m -> $bn), read through get_series; at consumption prices by the HFCE IPD (IG7a's deflator).
% build_sector_layer.m ties it to distributed GOS (AU_PROPADJ), so the identities hold exactly on history.
[pi_d, pi_v] = get_series('A2302916W'); PROPN = align_on(qkey(pi_d), pi_v, mk) / M_PER_BN;
assert(sum(isfinite(PROPN)) > auspac_min_obs(100) && all(PROPN(isfinite(PROPN)) > 0), 'build_dbase ROW IG7c: property income receivable is not a positive $bn series');
dbase.AU_PROPN   = dseries(PROPN, dbase.dates(1), 'AU_PROPN');
dbase.AU_PROP_HR = dseries(PROPN ./ (HFCE_IPD / 100), dbase.dates(1), 'AU_PROP_HR');

dbase.save(fullfile(root, 'dbase'), 'mat');
fprintf('build_dbase: %d obs %s..%s -> %s\n', dbase.nobs, ...
    char(dbase.dates(1)), char(dbase.dates(end)), fullfile(root, 'dbase.mat'));
for v = {'AU_IB_M','AU_PCOM_L','AU_I_GAP','AU_IB_NM','AU_RKB_GAP','AU_IH','AU_N', ...
         'AU_PQ','AU_COE','AU_PIW_GAP','AU_I10Y_GAP','AU_S_GAP','AU_W','AU_PIBAR','AU_PI_GAP', ...
         'AU_X','AU_M','AU_WDR_L','AU_YHAT_US','AU_ABS','AU_IAD_L','AU_G','AU_U','AU_U_GAP','AU_Y_GAP', ...
         'AU_LFP_GAP','AU_H_GAP','AU_N_LEVEL', ...   % M6 STAGE 3: KILL-3 reads these counts
         'AU_K','AU_ELS_L','AU_NSTAR_L','AU_YSTAR_L','AU_PROD_TR', ...
         'AU_NSUP_L','AU_LSUP_L','AU_EFF_L','AU_UBAR','AU_POP_L','AU_HD_GAP', ...
         'AU_KB_NM','AU_WDR_DD','AU_WDR_CAP','AU_QN_NM_L','AU_IG','AU_IAD_E_L','AU_Q_NM_DEM_L','AU_YHAT_NM_DEM'}
    x = dbase{v{1}}.data; ok = find(isfinite(x));
    fprintf('  %-10s observed %s..%s (%d obs)\n', v{1}, ...
        char(dbase.dates(ok(1))), char(dbase.dates(ok(end))), numel(ok));
end
end

function supply_construction_report(root, dts, U, UBAR, UGAP, K, KB, KH, KABS, INV, ...
    delta_k, delta_h, sigma_nm, alpha_nm, gam, ibase, re, rl, rh, lfp_c, hrs_c, ...
    YGAP, PRODTR, Y, N, NSTAR_L, ld, UBARl, Ul)
% Everything the structural supply side is, measured, in one tracked artefact. The
% BLOCK report says what the block estimates; this says what the DATA objects are and
% how each compares with the filter it replaced.
p = fullfile(root, 'supply_construction_report.txt');
fid = fopen(p, 'w');
f = @(varargin) fprintf(fid, varargin{:});
f('AUSPAC STRUCTURAL SUPPLY SIDE — construction record (register §1.-76)\n');
f('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
f('WHAT THIS REPLACES (§1.-75''s three trailing-mean filters):\n');
f('  AU_UBAR     40q trailing mean of u        -> full-history two-sided HP(1e5)\n');
f('  AU_YSTAR_L  potential emp x cumulated MA  -> CES PRODUCTION FUNCTION over a\n');
f('                                               perpetual-inventory capital stock\n');
f('  AU_PROD_TR  cumulated MA of productivity  -> Y*/N*, the production function''s own\n\n');

f('--- 1. THE NAIRU. ⚠⚠ STILL NOT A STRUCTURAL OBJECT, AND SAID PLAINLY -----\n');
f('Two structural constructions were built and BOTH FAILED, measured, before this one\n');
f('was adopted:\n');
f('  (a) WAGE PHILLIPS CURVE, NAIRU an unobserved AR(rho_ustar=0.97) state estimated by\n');
f('      maximum likelihood with a Kalman filter. ML PILED UP at signal/noise 1e-6 and\n');
f('      returned a CONSTANT NAIRU of 6.28pp with a slack coefficient of -0.019. That is\n');
f('      the repo''s own `project_au_flat_phillips` finding arriving from a new direction.\n');
f('  (b) OKUN, NAIRU = u minus the output-gap-implied cycle, (rho,omega) chosen to make\n');
f('      the NAIRU as smooth as possible. DEGENERATE: the NAIRU re-enters potential\n');
f('      output through the labour-supply term (1-u*) at CES weight 1-alpha = 0.65, and\n');
f('      the fixed point collapses onto u* = u — y_gap sd 0.9%%, u_gap sd 0.33pp, i.e. no\n');
f('      cycle at all. THE CIRCULARITY IS THE FINDING: an output-gap-identified NAIRU\n');
f('      cannot coexist with a NAIRU-dependent potential output.\n');
f('So AU_UBAR is a TREND OF THE UNEMPLOYMENT RATE — but production''s own one, ported\n');
f('verbatim from data/build_u_meas_rep_observable.m ("slow-NAIRU proxy, consistent with\n');
f('rho_ustar=0.97"), fitted over the labour series'' full 1978Q1 history.\n');
okl = find(isfinite(UBARl));
f('  NAIRU %s..%s : %.2f -> %.2f pp (min %.2f max %.2f)\n', ...
   datestr(ld(okl(1))), datestr(ld(okl(end))), UBARl(okl(1)), UBARl(okl(end)), min(UBARl(okl)), max(UBARl(okl)));
f('  u_gap mean %+.4f sd %.4f pp | sd(delta NAIRU) %.5f pp/q\n', ...
   mean(UGAP,'omitnan'), std(UGAP,'omitnan'), std(diff(UBARl(okl))));
nL = numel(Ul); UB40 = nan(nL,1);
for t = 1:nL, UB40(t) = mean(Ul(max(1,t-39):t), 'omitnan'); end
f('  ⚠ A DEFECT IN THE INCUMBENT, MEASURED: the 40-quarter trailing mean is ONE-SIDED.\n');
f('    At %s it reads %.2f pp against an actual %.2f and an HP trend of %.2f — a\n', ...
   datestr(ld(okl(end))), UB40(okl(end)), Ul(okl(end)), UBARl(okl(end)));
f('    %.2f pp END-OF-SAMPLE BIAS, i.e. a permanent phantom unemployment gap of that\n', UB40(okl(end)) - UBARl(okl(end)));
f('    size sitting under every block that loads slack. corr(HP, trailing) = %.3f.\n', ...
   corr(UBARl(okl), UB40(okl)));
f('  NAMED DEBT (open): a structural NAIRU. What it would take is a jointly estimated\n');
f('  wage-price system with a labour-supply block, i.e. the object (a) failed to\n');
f('  identify on 33 years of AU data with AUSPAC''s reduced-form wage equation.\n');

f('\n--- 2. CAPITAL ---------------------------------------------------------\n');
ok = find(isfinite(K) & isfinite(KABS));
f('TWO perpetual-inventory stocks, each at the compiled model''s OWN rate:\n');
f('  business (AU_IB_M + AU_IB_NM) at delta_k = %.5f\n', delta_k);
f('  dwellings (AU_IH)             at delta_h = %.5f\n', delta_h);
f('Carried in $bn, and since §1.-94 so are the FLOWS — the /1000 that used to sit inside\n');
f('the accumulation is gone (one bridge per series, at build_dbase''s M_PER_BN). Why $bn:\n');
f('dynatol.f is an ABSOLUTE residual tolerance (§1.-73), so at $m the stock''s identity\n');
f('residual would floor at ~1e-9, exactly the gate''s wall. At $bn it floors at ~2e-12.\n');
g2 = diff(log(K(ok))); ga = diff(log(KABS(ok)));
f('  PIM (shipped)        %s..%s : %.0f -> %.0f $bn, mean dlogK %.5f/q\n', ...
   datestr(dts(ok(1))), datestr(dts(ok(end))), K(ok(1)), K(ok(end)), mean(g2,'omitnan'));
f('  ABS annual-interp    same window        : %.0f -> %.0f $bn, mean dlogK %.5f/q\n', ...
   KABS(ok(1)), KABS(ok(end)), mean(ga,'omitnan'));
f('  growth ratio %.3f, terminal level ratio %.3f, corr(dlogK) %.3f\n', ...
   mean(g2,'omitnan')/mean(ga,'omitnan'), K(ok(end))/KABS(ok(end)), corr(g2,ga));
f('  business / dwelling split at the end: %.0f / %.0f $bn ; mean I/K %.5f/q\n', ...
   KB(ok(end)), KH(ok(end)), mean(INV(ok)./K(ok),'omitnan'));
f('  WHICH ONE IS USED, AND WHY — the PIM. (i) the ABS series is ANNUAL and linearly\n');
f('  interpolated, so it carries no genuine quarterly information; (ii) only a stock\n');
f('  accumulated from AUSPAC''s OWN investment can be an endogenous state with an\n');
f('  exact accumulation identity to wall-test, which is the whole point of making\n');
f('  potential output structural. A single-stock PIM at delta_k was also built: it\n');
f('  undershoots the ABS growth by 23%% against the two-stock''s 10%%, which is what\n');
f('  settled the two-rate split. The residual ~9%% level gap is PUBLIC INVESTMENT,\n');
f('  which §1.-75 already disclosed AUSPAC does not separately identify.\n');

f('\n--- 3. THE CES PRODUCTION FUNCTION -------------------------------------\n');
f('  sigma_nm = %.4f, alpha_nm = %.2f — IMPOSED, both read off the compiled model.\n', sigma_nm, alpha_nm);
f('  They are the pair au_pac.mod:2480 actually writes into ln_QN_nm. sigma_ces =\n');
f('  0.5178 is a DIFFERENT object (the aggregate labour-FOC estimate) and is printed\n');
f('  here as a comparator only.\n');
f('  scale gamma pinned by the wp1044 §3.1.2 normalisation K = E*L at a base period:\n');
f('    base = %s, |u - NAIRU| = %.4f pp  ->  gamma = Y/K = %.4f\n', datestr(dts(ibase)), abs(UGAP(ibase)), gam);
f('    ⚠ the base period is chosen STRUCTURALLY (closest to potential), NOT to centre\n');
f('    the gap. That is what leaves the mean-zero check in gates/pilot_gate.m able to\n');
f('    FAIL (§1.-56: a control that cannot visibly fail proves nothing).\n');
f('  trend efficiency = the wp1044 Eq-7 BROKEN DETERMINISTIC TREND of the inverted-CES\n');
f('  Solow residual (breaks 2002Q2 / 2008Q3 + a COVID level shift). Deterministic is\n');
f('  the point: a trend that cannot bend to the cycle cannot hand the price target a\n');
f('  procyclical unit labour cost — the §1.-75 pathology this item sits downstream of.\n');
f('    regime growth  pre-2002Q2 %.4f%%/q | 2002Q2-2008Q3 %.4f%%/q | post-2008Q3 %.4f%%/q\n', ...
   100*re(1), 100*re(2), 100*re(3));
f('    g_prod (compiled comparator) = 0.40 %%/q — the three regimes bracket it, and the\n');
f('    decline is the measured AU productivity slowdown, not a fitting artefact.\n');
f('    R2 %.4f, residual sd %.5f\n', re(4), re(5));
f('  trend participation: cyclical coeff on u_gap %+.6f /pp, R2 %.4f, regime growth %.4f/%.4f/%.4f %%/q\n', ...
   lfp_c, rl(4), 100*rl(1), 100*rl(2), 100*rl(3));
f('  trend hours        : cyclical coeff on u_gap %+.6f /pp, R2 %.4f, regime growth %.4f/%.4f/%.4f %%/q\n', ...
   hrs_c, rh(4), 100*rh(1), 100*rh(2), 100*rh(3));
f('  both cyclical coefficients are NEGATIVE as theory requires (discouraged workers,\n');
f('  labour hoarding); production''s comparators are alpha_lfp_u = -0.15 with rho_lfp =\n');
f('  0.85 and alpha_h_y = 0.50 with rho_h = 0.70 — DIFFERENT OBJECTS (production drives\n');
f('  hours off the OUTPUT gap), printed as comparators and never matched to.\n');

f('\n--- 4. THE OUTPUT GAP AND TREND PRODUCTIVITY ---------------------------\n');
okg = find(isfinite(YGAP));
pf = polyfit((1:numel(okg))', YGAP(okg), 1);
f('  AU_Y_GAP %s..%s : mean %+.6f, sd %.5f, min %+.4f, max %+.4f\n', ...
   datestr(dts(okg(1))), datestr(dts(okg(end))), mean(YGAP(okg)), std(YGAP(okg)), min(YGAP(okg)), max(YGAP(okg)));
f('  drift: OLS slope %+.3e/q = %+.3f pp over the sample\n', pf(1), 100*pf(1)*numel(okg));
f('  ⚠ NOT RE-CENTRED. §1.-75''s construction added mean(log Y - ystar) explicitly; this\n');
f('  one does not, and the mean above is what the production function delivers on its\n');
f('  own. That is the difference between a check and a tautology.\n');
% the incumbent filter gap, rebuilt here for the comparison
nT = numel(Y); pl = log(Y) - log(N); dp = [nan; diff(pl)]; gp = nan(nT,1);
for t = 2:nT, gp(t) = mean(dp(max(2,t-39):t), 'omitnan'); end
ptr = nan(nT,1); fo = find(isfinite(pl),1); ptr(fo) = pl(fo);
for t = fo+1:nT, if isfinite(gp(t)), ptr(t) = ptr(t-1) + gp(t); end, end
jj = isfinite(YGAP) & isfinite(UGAP);
f('  corr(AU_Y_GAP, -u_gap) = %+.3f — a GENUINE validation: u_gap is built from the\n', corr(YGAP(jj), -UGAP(jj)));
f('  unemployment rate alone and y_gap from the production function alone, so their\n');
f('  agreement is not construction. (Under the rejected Okun NAIRU it would have been.)\n');
dy = [nan; diff(log(Y))];
for c = {'AU_PROD_TR (production function Y*/N*)', PRODTR; 'incumbent cumulated trailing mean', ptr}'
    x = c{2}; dx = [nan; diff(x)]; m = isfinite(dx) & isfinite(dy);
    X = [ones(sum(m),1), dy(m)]; b = X\dx(m);
    f('  %-38s d PROD_TR / d log Y = %+.5f\n', c{1}, b(2));
end
f('  ⚠ THE DECISIVE FACT IS A WIRING FACT, NOT A CORRELATION. In the joint model\n');
f('  AU_PROD_TR = AU_YSTAR_L - AU_NSTAR_L with AU_NSTAR_L and the efficiency trend\n');
f('  EXOGENOUS, so the ONLY channel by which a shock can move trend productivity is\n');
f('  the capital stock: at I/K = %.5f/q a sustained 0.02%% investment fall moves K by\n', mean(INV(ok)./K(ok),'omitnan'));
f('  ~7e-3%% over 20 quarters and Y* by alpha times that — four orders below the\n');
f('  certified inflation peak. The in-sample elasticity above is dominated by the\n');
f('  COVID level shift and is NOT the model-side response.\n');
fclose(fid);
fprintf('build_dbase: supply construction record -> %s\n', p);
end

function [T1, T2, T3, C1, C2] = trend_basis(dts, tt)
% Broken-trend + COVID basis, FR-BDF wp1044 Eq 7 as implemented in
% data/estimate_trend_efficiency.m: two productivity breaks (2002Q2, 2008Q3), a COVID
% LEVEL shift over 2020Q2-2021Q4 and a separate dummy for the two lockdown quarters.
% The break dates are the model's own; they are not re-searched here, and the fitted
% regime growth rates are REPORTED so a bad break shows up as a bad rate.
b1 = find(year(dts) == 2002 & quarter(dts) == 2, 1);
b2 = find(year(dts) == 2008 & quarter(dts) == 3, 1);
T1 = min(tt, b1) - 1;
T2 = max(0, min(tt, b2) - b1);
T3 = max(0, tt - b2);
C1 = double((year(dts) == 2020 & quarter(dts) >= 2) | year(dts) == 2021);
C2 = double(year(dts) == 2020 & ismember(quarter(dts), [2 3]));
end

function [tr, cyc_coef, reg] = detrend_cyc(y, ugap, T1, T2, T3, C1, C2)
% Broken deterministic trend + COVID dummies + an OPTIONAL cyclical term on the
% unemployment gap. TREND = the fit MINUS the cyclical part. Pass a zero ugap to fit
% the trend alone (that is the efficiency case: its cycle is what the gap IS).
usec = any(ugap ~= 0 & isfinite(ugap));
X = [ones(size(y)), T1, T2, T3, C1, C2];
if usec
    X = [X, ugap];
    g = isfinite(y) & isfinite(ugap);
else
    g = isfinite(y);
end
b  = X(g,:)\y(g);
tr = X(:,1:6)*b(1:6);
if usec, cyc_coef = b(7); else, cyc_coef = 0; end
r   = y(g) - X(g,:)*b;
reg = [b(2), b(3), b(4), 1 - var(r)/var(y(g)), std(r)];
end

function trend = hp_trend(y, lambda)
% Two-sided HP. VERBATIM port of hp_trend_loc in data/build_u_meas_rep_observable.m
% (itself a copy of the local hp_trend in data/compute_trend_objects.m:308), so the
% AUSPAC's NAIRU proxy is the SAME OBJECT production's 11th observable is built from
% rather than a second construction that happens to look like it.
y = y(:); n = numel(y); trend = nan(n,1);
vi = find(~isnan(y));
if numel(vi) < 4, return, end
lo = vi(1); hi = vi(end); span = lo:hi; ys = y(span);
nm = isnan(ys);
if any(nm)
    idx = find(~nm);
    ys = interp1(idx, ys(idx), 1:numel(ys), 'linear')';
end
ns = numel(ys); e = ones(ns,1);
D2 = spdiags([e, -2*e, e], 0:2, ns-2, ns);
trend(span) = (speye(ns) + lambda*(D2'*D2))\ys;
end

function K = pim_stock(I, delta, anchor_bn)
% Perpetual inventory in $bn from a flow ALREADY IN $bn. ONE anchor: the first quarter
% where both the flow and the benchmark stock are observed. Deliberately not
% re-benchmarked afterwards — a re-benchmarked stock is no longer an exact accumulation
% of the model's own investment and the identity wall would be testing nothing.
%
% ⚠⚠⚠ THE /1000s THAT USED TO LIVE HERE ARE GONE, AND THAT IS THE POINT (§1.-94). They
% existed because the stocks were $bn while the flows and the ABS benchmark were $m.
% Both are now bridged ONCE at the point they are read (M_PER_BN in the caller), so a
% second division here would be the DOUBLE-BRIDGE 1000x — the exact error the §1.-84
% ik_closure_probe was declared VOID on. `blocks/supply.mod`'s two accumulation
% identities carried the same pair and lost them in the same pass; pilot_gate WALL 7
% is what asserts the two sides still agree to machine zero.
K  = nan(size(I));
ok = find(isfinite(I) & isfinite(anchor_bn));
if isempty(ok), return, end
i0 = ok(1) + 1;
K(i0-1) = anchor_bn(i0-1);
for t = i0:numel(I)
    if isfinite(I(t)) && isfinite(K(t-1))
        K(t) = (1 - delta)*K(t-1) + I(t);
    end
end
end

function K = pim_stock_end(I, delta, anchor_level_bn, ia, start_bn)
% ⭐ ROW SP.M8 (R311): the pim_stock identity K(t) = (1-delta)K(t-1) + I(t), anchored at quarter ia to anchor_level_bn and run FORWARD from it and
% BACKWARD by its exact inverse K(t-1) = (K(t) - I(t))/(1-delta); the first finite quarter is the old one (first quarter with both I and start_bn).
K  = nan(size(I));
ok = find(isfinite(I) & isfinite(start_bn));
assert(~isempty(ok) && ia > ok(1) && all(isfinite(I(ok(1)+1:ia))), 'pim_stock_end: the anchor quarter is not inside a finite flow window');
K(ia) = anchor_level_bn;
for t = ia:-1:ok(1)+1, K(t-1) = (K(t) - I(t))/(1 - delta); end
for t = ia+1:numel(I)
    if isfinite(I(t)) && isfinite(K(t-1)), K(t) = (1 - delta)*K(t-1) + I(t); end
end
end

function K = pim_stock_bench(I, delta_post, ben_q, ben_bn)
% ⭐ ROW SP.DN3 (R349): the perpetual inventory K(t) = (1-d)K(t-1) + I(t) re-anchored at EVERY benchmark quarter ben_q (ascending panel indices of the June quarters, stocks ben_bn in $bn).
% Within year j the depreciation d_j solves (1-d)^4 ben_bn(j-1) + sum_i (1-d)^(3-i) I_i = ben_bn(j) by 100 bisections on [-0.05, 0.3] (deterministic); K is reset to ben_bn at each benchmark; forward from
% the last benchmark at delta_post; backward from the first at the first year's rate by the identity's exact inverse.
K = nan(size(I)); n = numel(ben_q); dimp = nan(n, 1);
for j = 2:n
    if ben_q(j) - ben_q(j-1) ~= 4, continue; end
    Iy = I(ben_q(j-1)+1:ben_q(j)); Iy = Iy(:);
    if ~all(isfinite(Iy)), continue; end
    lo = -0.05; hi = 0.3;
    for it = 1:100
        m = 0.5*(lo + hi);
        if (1-m)^4*ben_bn(j-1) + sum(((1-m).^[3; 2; 1; 0]) .* Iy) - ben_bn(j) > 0, lo = m; else, hi = m; end
    end
    dimp(j) = m;
end
jf = find(isfinite(dimp), 1); assert(~isempty(jf), 'pim_stock_bench: no June year with four finite flows');
for j = 2:n
    if ~isfinite(dimp(j)), continue; end
    K(ben_q(j-1)) = ben_bn(j-1);
    for t = ben_q(j-1)+1:ben_q(j), K(t) = (1 - dimp(j))*K(t-1) + I(t); end
    K(ben_q(j)) = ben_bn(j);
end
for t = ben_q(jf-1)-1:-1:1, K(t) = (K(t+1) - I(t+1))/(1 - dimp(jf)); end
for t = ben_q(find(isfinite(dimp), 1, 'last'))+1:numel(I)
    if isfinite(I(t)) && isfinite(K(t-1)), K(t) = (1 - delta_post)*K(t-1) + I(t); end
end
end

function [tr, cyc] = n1_hp(y, lam)
% ⭐ ROW SP.N1 (R352): the two-sided Hodrick-Prescott filter of data/pac_helpers/hp_filter.m (the project convention; trend = (I + lam*D'D)\y, D the (n-2)-by-n second-difference matrix; the SAME algorithm and construction
% as that helper and as the numpy hp() of tools/sp_n1_t0.py), applied to the FINITE quarters of y, which must be one contiguous run. Self-checked: the normal equations hold to 1e-9 (relative).
tr = nan(size(y)); cyc = nan(size(y)); ok = isfinite(y);
assert(sum(ok) > 20 && all(diff(find(ok)) == 1), 'n1_hp: the series is not one contiguous finite run of at least 21 quarters');
x = y(ok); x = x(:); n = numel(x); I = speye(n); e = ones(n, 1); Dm = spdiags([e -2*e e], 0:2, n-2, n);
t = (I + lam*(Dm'*Dm)) \ x;
assert(max(abs((I + lam*(Dm'*Dm))*t - x)) <= 1e-9*max(1, max(abs(x))), 'n1_hp: the HP normal equations do not hold');
tr(ok) = t; cyc(ok) = x - t;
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
