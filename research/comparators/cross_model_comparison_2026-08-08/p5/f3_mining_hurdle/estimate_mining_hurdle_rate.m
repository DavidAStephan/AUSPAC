function res = estimate_mining_hurdle_rate(outfile)
%ESTIMATE_MINING_HURDLE_RATE  F3 re-test: does mining capex respond to a SLOW REAL
%   LONG-RATE hurdle, where it did not respond to the instantaneous policy-rate gap?
%
%   Context. au_pac.mod:1486 sets sigma_ibm = 0.0 ("dropped (rate-insensitive)"). The
%   evidence behind that is run (a) of data/pac_blocks/estimate_mining_investment_ecm.m:
%   the mining ECM with the DOMESTIC POLICY-RATE gap (au_irate - HP-trend, dataset.csv,
%   1993Q1-2024Q4, N=125) gives a2 = +3.3305 (t=+0.90), wrong-signed and insignificant.
%   Both Australian comparators instead carry a SLOW LONG-REAL-RATE hurdle:
%     PEER-A  RRMINT = 0.95*RRMINT(-1) + 0.05*[(real long rate + risk + delta)*P_I/P_gva]
%     PEER-B   mining cc includes the real 10-year rate (references/peerb/7.investblock.prg:193,344)
%   That specification was never nested by run (a). This script nests it.
%
%   Spec (identical ECM algebra to the incumbent, one regressor swapped):
%     dln_ibm(t) = c + a1*comgap(t-1) + a2*HURDLE(t-1) + a3*ibm_gap(t-1)
%                    + b1*dln_ibm(t-1) + b3*dln_pcom(t)
%   with the model mapping (ib_m_hat = theta*cf - sigma_ibm*rate/100):
%     b0_ibm = -a3,  theta_ibm = -a1/a3,  sigma_ibm = a2/a3.
%   a3<0 is the EC speed, so the HURDLE-RATE SIGN TEST is a2 < 0 (higher real hurdle =>
%   slower capex growth) which delivers sigma_ibm > 0.
%
%   Hurdle construction (PEER-A form, gap space):
%     i10q   = AU 10-year govt bond yield, %/yr -> /4 -> %/q     [percent class]
%     piE    = expected inflation, %/q (default: 4q trailing mean of pi_c = HFCE deflator)
%     r10    = i10q - piE                                        (ex-post real long rate)
%     r10gap = r10 - HP1600-trend(r10)                           (gap space, as au_irate_bar)
%     h(t)   = rho*h(t-1) + (1-rho)*r10gap(t)                    (unit long-run gain)
%   PRIMARY build runs r10/HP/smoother on the FULL 10y history (1969Q4-2026Q1) and then
%   aligns to the estimation keys, so a rho=0.95 smoother (half-life ~13q, ~20y memory)
%   is fully burnt in by 1987Q3. A per-sample zero-IC variant is reported as robustness.
%
%   Sources. i10: data/fred_IRLTLT01AUQ156N.csv. DISCLOSURE: this is an AU series taken
%   from FRED/OECD-MEI, contrary to the ABS/RBA-for-AU policy. It is used because it is
%   the repo's canonical au_i10 path (DATA_DICTIONARY.md:166) and because the RBA F2
%   in-repo file (FCMYGBAG10D) starts 2013-05-20 -- 26 years short of the mining-capex
%   sample. Overlap cross-check against RBA F2 is reported below.
%   pi_c: A2303940R (ABS 5206 HFCE IPD) via get_series_yq -- the model's own pi_c object.
%   Mining capex + commodity index: identical loads to the incumbent estimator.
%
%   EVIDENCE ONLY. Writes nothing into dynare/. sigma_ibm is NOT written back.
here = fileparts(mfilename('fullpath'));
root = fileparts(fileparts(fileparts(fileparts(fileparts(here)))));   % .../AUSPAC
addpath(fullfile(root, 'data', 'pac_blocks', 'matlab_io'));
addpath(fullfile(root, 'data', 'pac_helpers'));
addpath(fullfile(root, 'data'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_mining_hurdle_rate.txt');
end

RHO_PCOMGAP = 0.745;   % incumbent estimator's comgap accumulator (au_pac.mod:1481 rho_pcomgap)
RHO_PCOM_LIVE = 0.90;  % 1 - lambda_pcom (au_pac.mod:1482 lambda_pcom=0.10) = the LIVE pcom_level EC
RHO_GRID = [0 0.50 0.70 0.80 0.90 0.95 0.98];

%% ---------------------------------------------------------------- data loads
[yq_mi, miv] = load_macro_csv(fullfile(root,'data','mining_investment_quarterly_cvm.csv'), 'mining_gfcf_cvm_q');
lnIbm_all = log(miv);

[yq_c, cv] = load_commodity_quarterly(fullfile(root,'data','abs_rba','rba_i02_commodity.xlsx'));
lncom_all = log(cv);

% policy-rate gap (the incumbent run-(a) regressor), pp/q
[yq_r1, irate] = load_macro_csv(fullfile(root,'dataset.csv'), 'au_irate');
[yq_r2, ibar]  = load_macro_csv(fullfile(root,'dataset.csv'), 'au_irate_bar');
[yq_ig, irate_a, ibar_a] = align_quarters(yq_r1, irate, yq_r2, ibar);
igap_all = irate_a - ibar_a;

% AU 10-year govt bond, %/yr -> %/q
[yq_i10, i10_ann] = load_macro_csv(fullfile(root,'data','fred_IRLTLT01AUQ156N.csv'), 'IRLTLT01AUQ156N');
i10q_all = i10_ann / 4;

% HFCE deflator -> pi_c, %/q
[yq_pc, pC] = get_series_yq('A2303940R');
ok = ~isnan(pC); yq_pc = yq_pc(ok); pC = pC(ok);
pi_c_all = [NaN; 100*diff(log(pC))];

%% ------------------------------------------------- full-history real-rate build
[K10, i10q, pic] = align_quarters(yq_i10, i10q_all, yq_pc, pi_c_all);
good = ~isnan(i10q) & ~isnan(pic);
K10 = K10(good); i10q = i10q(good); pic = pic(good);
assert(all(diff(K10) == 1), 'full-history 10y/pi_c grid is not contiguous');
K10_raw = K10; pic_raw = pic;          % kept for the per-sample trailing-MA warm-up

% trailing-MA expectations need 8 quarters of warm-up: trim the working grid so no
% NaN ever reaches an IIR smoother (a single NaN would poison the whole filter path).
piE_raw = struct('ma4', movmean_trail(pic,4), 'ma8', movmean_trail(pic,8), ...
                 'cur', pic, 'hp', hp_filter(pic,1600));
keep = 8:numel(K10);
K10 = K10(keep); i10q = i10q(keep); pic = pic(keep);
piE = structfun(@(v) v(keep), piE_raw, 'UniformOutput', false);

variants = fieldnames(piE);
R10 = struct(); R10GAP = struct();
for v = 1:numel(variants)
    r = i10q - piE.(variants{v});
    R10.(variants{v}) = r;
    [~, g] = hp_filter(r, 1600);
    R10GAP.(variants{v}) = g;
end
% nominal-10y gap control (is the "real"-ness doing the work?)
[~, i10gap_full] = hp_filter(i10q, 1600);

%% ---------------------------------------------------------------- RBA F2 check
f2 = f2_overlap_check(root, K10, i10q);

%% ------------------------------------------------------------------ ECM sample
keys_full = intersect(yq_mi, yq_c);          % incumbent restricted sample
keys_rate = intersect(keys_full, yq_ig);     % incumbent rate-diagnostic subsample
keys_h    = intersect(keys_full, K10);       % hurdle sample

L = {};
L{end+1} = 'F3 MINING HURDLE-RATE RE-TEST -- slow real 10y hurdle in the mining-capex ECM';
L{end+1} = 'Evidence only. Nothing is written back to au_pac.mod. sigma_ibm stays 0 unless adjudicated.';
L{end+1} = '';
L{end+1} = sprintf('Samples: restricted keys n=%d (%s..%s); hurdle keys n=%d (%s..%s); policy-rate keys n=%d (%s..%s)', ...
    numel(keys_full), key2str(keys_full(1)), key2str(keys_full(end)), ...
    numel(keys_h),    key2str(keys_h(1)),    key2str(keys_h(end)), ...
    numel(keys_rate), key2str(keys_rate(1)), key2str(keys_rate(end)));
L{end+1} = sprintf('10y/pi_c full history for the smoother burn-in: %s..%s (n=%d)', ...
    key2str(K10(1)), key2str(K10(end)), numel(K10));
L{end+1} = f2;
L{end+1} = '';

%% =================================================================== BLOCK 0
L{end+1} = '=== (0) REPLICATION of the incumbent estimator (regressor-identical) ===';
rb0 = run_ecm(keys_full, [], RHO_PCOMGAP);
L = [L, fmt_run('(0a) restricted, no rate  [incumbent run (b)]', rb0, {'const','a1 comgap(-1)','a3 ibm_gap(-1)','b1 dln_ibm(-1)','b3 dln_pcom'})];
L{end+1} = sprintf('     => b0_ibm=%.4f theta_ibm=%.4f b1=%.4f b3=%.4f   [committed: 0.1269 / 0.9949 / 0.0742 / 0.0986]', ...
                   -rb0.b(3), -rb0.b(2)/rb0.b(3), rb0.b(4), rb0.b(5));
rd0 = run_ecm(keys_rate, pick(yq_ig, igap_all), RHO_PCOMGAP);
L = [L, fmt_run('(0b) POLICY-RATE gap      [incumbent run (a)]', rd0, {'const','a1 comgap(-1)','a2 rate(-1)','a3 ibm_gap(-1)','b1 dln_ibm(-1)','b3 dln_pcom'})];
L{end+1} = sprintf('     => implied sigma_ibm = a2/a3 = %+.2f  (t(a2)=%+.2f)   [committed: -31.36, t=+0.90]', ...
                   rd0.b(3)/rd0.b(4), rd0.tstat(3));
L{end+1} = '';

%% =================================================================== BLOCK 1
L{end+1} = '=== (1) HEADLINE: slow REAL 10y hurdle, piE = 4q trailing pi_c, full-history burn-in ===';
L{end+1} = '    h(t) = rho*h(t-1) + (1-rho)*r10gap(t);  regressor is h(t-1), pp/q. sigma_ibm = a2/a3; want a2<0.';
L{end+1} = sprintf('    %-6s %10s %8s %8s %10s %10s %8s %8s %6s', 'rho', 'a2', 't(a2)', 't_NW', 'sigma_ibm', 'a3', 't(a3)', 'R2', 'N');
grid_res = zeros(numel(RHO_GRID), 8);
for k = 1:numel(RHO_GRID)
    rho = RHO_GRID(k);
    h = smooth_unit(R10GAP.ma4, rho);
    r = run_ecm(keys_h, {K10, h}, RHO_PCOMGAP, 8);
    sg = r.b(3)/r.b(4);
    grid_res(k,:) = [rho, r.b(3), r.tstat(3), r.tstat_nw(3), sg, r.b(4), r.tstat(4), r.R2];
    L{end+1} = sprintf('    %-6.2f %+10.4f %+8.2f %+8.2f %+10.3f %+10.4f %+8.2f %8.3f %6d', ...
                       rho, r.b(3), r.tstat(3), r.tstat_nw(3), sg, r.b(4), r.tstat(4), r.R2, r.n); %#ok<AGROW>
end
[~, ibest] = max(abs(grid_res(:,3)));
rho_best = RHO_GRID(ibest);
L{end+1} = sprintf('    peak |t(a2)| at rho=%.2f: a2=%+.4f t=%+.2f (NW t=%+.2f) sigma_ibm=%+.3f', ...
                   rho_best, grid_res(ibest,2), grid_res(ibest,3), grid_res(ibest,4), grid_res(ibest,5));
L{end+1} = '';
h_best = smooth_unit(R10GAP.ma4, rho_best);
rbest = run_ecm(keys_h, {K10, h_best}, RHO_PCOMGAP, 8);
L = [L, fmt_run(sprintf('(1b) full print at rho=%.2f', rho_best), rbest, ...
     {'const','a1 comgap(-1)','a2 hurdle(-1)','a3 ibm_gap(-1)','b1 dln_ibm(-1)','b3 dln_pcom'})];
L{end+1} = sprintf('     sigma_ibm=%+.3f ; b0_ibm=%.4f theta_ibm=%.4f', rbest.b(3)/rbest.b(4), -rbest.b(4), -rbest.b(2)/rbest.b(4));
L{end+1} = sprintf('     economic size: +100bp/yr permanent real 10y => hurdle gap +0.25pp/q => mining target level %+.3f%%', ...
                   -(rbest.b(3)/rbest.b(4))*0.25);
% PEER-A's own smoothing constant, reported explicitly
rpeera = run_ecm(keys_h, {K10, smooth_unit(R10GAP.ma4, 0.95)}, RHO_PCOMGAP, 8);
L{end+1} = sprintf('     PEER-A rho=0.95 exactly: a2=%+.4f (t=%+.2f, NW t=%+.2f) sigma_ibm=%+.3f', ...
                   rpeera.b(3), rpeera.tstat(3), rpeera.tstat_nw(3), rpeera.b(3)/rpeera.b(4));
L{end+1} = '';

%% =================================================================== BLOCK 2
L{end+1} = '=== (2) IS IT THE "REAL"-NESS OR JUST THE LONG END? nominal 10y gap, same smoother grid ===';
L{end+1} = sprintf('    %-6s %10s %8s %10s %6s', 'rho', 'a2', 't(a2)', 'sigma_ibm', 'N');
for k = 1:numel(RHO_GRID)
    r = run_ecm(keys_h, {K10, smooth_unit(i10gap_full, RHO_GRID(k))}, RHO_PCOMGAP);
    L{end+1} = sprintf('    %-6.2f %+10.4f %+8.2f %+10.3f %6d', RHO_GRID(k), r.b(3), r.tstat(3), r.b(3)/r.b(4), r.n); %#ok<AGROW>
end
L{end+1} = '';

%% =================================================================== BLOCK 3
L{end+1} = '=== (3) EXPECTED-INFLATION VARIANTS (at the headline rho and at 0.95) ===';
L{end+1} = sprintf('    %-6s %-6s %10s %8s %10s %6s', 'piE', 'rho', 'a2', 't(a2)', 'sigma_ibm', 'N');
for v = 1:numel(variants)
    for rho = unique([rho_best 0.95])
        r = run_ecm(keys_h, {K10, smooth_unit(R10GAP.(variants{v}), rho)}, RHO_PCOMGAP);
        L{end+1} = sprintf('    %-6s %-6.2f %+10.4f %+8.2f %+10.3f %6d', variants{v}, rho, r.b(3), r.tstat(3), r.b(3)/r.b(4), r.n); %#ok<AGROW>
    end
end
L{end+1} = '';

%% =================================================================== BLOCK 4
L{end+1} = '=== (4) ROBUSTNESS ===';
% 4a: per-sample zero-IC construction (the incumbent HP discipline, no burn-in)
L{end+1} = '  (4a) per-sample construction: r10, HP-gap and smoother all rebuilt on the ECM keys, zero IC';
L{end+1} = sprintf('       %-6s %10s %8s %10s %6s', 'rho', 'a2', 't(a2)', 'sigma_ibm', 'N');
for k = 1:numel(RHO_GRID)
    r = run_ecm(keys_h, {'PERSAMPLE', RHO_GRID(k)}, RHO_PCOMGAP);
    L{end+1} = sprintf('       %-6.2f %+10.4f %+8.2f %+10.3f %6d', RHO_GRID(k), r.b(3), r.tstat(3), r.b(3)/r.b(4), r.n); %#ok<AGROW>
end
% 4b: LIVE comgap convention (rho = 1 - lambda_pcom = 0.90)
L{end+1} = sprintf('  (4b) comgap accumulator at the LIVE model EC speed rho=%.2f (=1-lambda_pcom) instead of %.3f', RHO_PCOM_LIVE, RHO_PCOMGAP);
L{end+1} = sprintf('       %-6s %10s %8s %10s %10s %8s', 'rho_h', 'a2', 't(a2)', 'sigma_ibm', 'a1', 't(a1)');
for k = 1:numel(RHO_GRID)
    r = run_ecm(keys_h, {K10, smooth_unit(R10GAP.ma4, RHO_GRID(k))}, RHO_PCOM_LIVE);
    L{end+1} = sprintf('       %-6.2f %+10.4f %+8.2f %+10.3f %+10.4f %+8.2f', RHO_GRID(k), r.b(3), r.tstat(3), r.b(3)/r.b(4), r.b(2), r.tstat(2)); %#ok<AGROW>
end
% 4c: horse race vs the policy-rate gap on the common sample
L{end+1} = '  (4c) HORSE RACE on the common 1993+ sample: hurdle(-1) AND policy-rate gap(-1) together';
kr = intersect(keys_rate, K10);
rh = run_ecm(kr, {K10, h_best}, RHO_PCOMGAP);
rr = run_ecm(kr, pick(yq_ig, igap_all), RHO_PCOMGAP);
rj = run_ecm2(kr, {K10, h_best}, pick(yq_ig, igap_all), RHO_PCOMGAP);
L{end+1} = sprintf('       hurdle alone   a2=%+.4f (t=%+.2f) sigma=%+.3f  N=%d', rh.b(3), rh.tstat(3), rh.b(3)/rh.b(4), rh.n);
L{end+1} = sprintf('       policy alone   a2=%+.4f (t=%+.2f) sigma=%+.3f  N=%d', rr.b(3), rr.tstat(3), rr.b(3)/rr.b(4), rr.n);
L{end+1} = sprintf('       joint: hurdle  a2h=%+.4f (t=%+.2f)   policy a2p=%+.4f (t=%+.2f)  N=%d', ...
                   rj.b(3), rj.tstat(3), rj.b(4), rj.tstat(4), rj.n);
% 4d: subsamples at the headline rho
L{end+1} = '  (4d) subsamples at the headline rho (pre-boom vs boom+)';
splitk = 2004*4 + 1;
for sp = 1:2
    if sp == 1, ks = keys_h(keys_h < splitk); tag = 'pre-2004';
    else,       ks = keys_h(keys_h >= splitk); tag = '2004Q1+'; end
    r = run_ecm(ks, {K10, h_best}, RHO_PCOMGAP);
    L{end+1} = sprintf('       %-9s a2=%+.4f (t=%+.2f) a3=%+.4f (t=%+.2f) sigma=%+.3f N=%d', ...
                       tag, r.b(3), r.tstat(3), r.b(4), r.tstat(4), r.b(3)/r.b(4), r.n); %#ok<AGROW>
end
% 4e: hurdle in an alternative timing -- contemporaneous
r = run_ecm_t0(keys_h, {K10, h_best}, RHO_PCOMGAP);
L{end+1} = sprintf('  (4e) contemporaneous hurdle(t) instead of (t-1): a2=%+.4f (t=%+.2f) sigma=%+.3f N=%d', ...
                   r.b(3), r.tstat(3), r.b(3)/r.b(4), r.n);
L{end+1} = '';

%% =================================================================== BLOCK 5
L{end+1} = '=== (5) IS THIS A NULL RESULT OR AN UNDERPOWERED ONE? ===';
L{end+1} = '    sigma_min = smallest |sigma_ibm| this sample could have called significant at |t|=1.64';
L{end+1} = '    = 1.64*se(a2)/|a3|. "lvl%@min" = mining-target level effect of a permanent +100bp/yr real 10y at sigma_min.';
L{end+1} = sprintf('    %-6s %10s %10s %10s %10s %8s', 'rho', 'sd(h) pp/q', 'se(a2)', 'sigma_min', 'lvl%@min', 'sd(cf)');
for k = 1:numel(RHO_GRID)
    h = smooth_unit(R10GAP.ma4, RHO_GRID(k));
    r = run_ecm(keys_h, {K10, h}, RHO_PCOMGAP);
    [tfa, loca] = ismember(keys_h, K10);  assert(all(tfa));
    sdh = std(h(loca));
    smin = 1.64 * r.se(3) / abs(r.b(4));
    L{end+1} = sprintf('    %-6.2f %10.4f %10.4f %10.2f %10.3f %8.3f', ...
        RHO_GRID(k), sdh, r.se(3), smin, -smin*0.25, std(cfgap_pp(keys_h, RHO_PCOMGAP))); %#ok<AGROW>
end
r0 = run_ecm(keys_h, {K10, smooth_unit(R10GAP.ma4, 0)}, RHO_PCOMGAP);
r95 = run_ecm(keys_h, {K10, smooth_unit(R10GAP.ma4, 0.95)}, RHO_PCOMGAP);
ci0 = sort(([r0.b(3)-1.64*r0.se(3), r0.b(3)+1.64*r0.se(3)])/r0.b(4));
ci95 = sort(([r95.b(3)-1.64*r95.se(3), r95.b(3)+1.64*r95.se(3)])/r95.b(4));
L{end+1} = sprintf('    90%% CI on sigma_ibm  @rho=0.00 : [%+.1f, %+.1f]   @rho=0.95 : [%+.1f, %+.1f]', ci0(1), ci0(2), ci95(1), ci95(2));
L{end+1} = sprintf('    incremental R2 from the hurdle @rho=0.00 : %+.4f   @rho=0.95 : %+.4f  (baseline R2=%.3f)', ...
    r0.R2 - rb0.R2, r95.R2 - rb0.R2, rb0.R2);
% cross-check against the model's OWN non-mining user-cost loading, read live from the compiled object
[bench, bstamp] = nonmining_benchmark(root);
L{end+1} = sprintf('    %s', bstamp);
if ~isnan(bench)
    L{end+1} = sprintf(['    NON-MINING ANALOGUE: sigma_nm*a_rKB_uc/(1-rho_rKB_aux) = %.1f = the LR loading of ib_hat on a ' ...
                        'pp/q user-cost gap,'], bench);
    L{end+1} = sprintf(['                         in the same units as sigma_ibm. It sits %s the mining 90%% CI at rho=0 ' ...
                        '[%+.1f, %+.1f]. [inferred: uc_k_gap carries spreads/delta/capital-gains legs the raw real-10y gap does not]'], ...
                        ternary(bench >= ci0(1) && bench <= ci0(2), 'INSIDE', 'OUTSIDE'), ci0(1), ci0(2));
end
L{end+1} = '';

%% =================================================================== BLOCK 6
L{end+1} = '=== (6) LEAD-TIME LAG SCAN -- LNG/iron-ore projects are years from FID to spend ===';
L{end+1} = sprintf('    %-5s | %-28s | %-28s', 'lag', 'rho=0.00 (raw real 10y gap)', 'rho=0.95 (PEER-A smoother)');
for lg = [1 2 4 6 8 12]
    ra = run_ecm_lag(keys_h, {K10, smooth_unit(R10GAP.ma4, 0)},    RHO_PCOMGAP, lg);
    rc = run_ecm_lag(keys_h, {K10, smooth_unit(R10GAP.ma4, 0.95)}, RHO_PCOMGAP, lg);
    L{end+1} = sprintf('    %-5d | a2=%+8.4f t=%+5.2f sig=%+7.2f | a2=%+8.4f t=%+5.2f sig=%+7.2f', ...
        lg, ra.b(3), ra.tstat(3), ra.b(3)/ra.b(4), rc.b(3), rc.tstat(3), rc.b(3)/rc.b(4)); %#ok<AGROW>
end
L{end+1} = '';

%% =================================================================== BLOCK 7
L{end+1} = '=== (7) SIDE OBSERVATION (out of F3 scope, reported not recommended): comgap regressor drift ===';
L{end+1} = sprintf('    The incumbent estimator builds comgap as an AR(%.3f) accumulator (au_pac.mod:1481 rho_pcomgap),', RHO_PCOMGAP);
L{end+1} = sprintf('    but the LIVE commodity object is pcom_level with EC speed lambda_pcom (au_pac.mod:1482) => AR(%.2f).', RHO_PCOM_LIVE);
L{end+1} = '    The M9 regressor-consistency discipline says the ECM is re-estimated on the accumulator the model feeds.';
rlive = run_ecm(keys_full, [], RHO_PCOM_LIVE);
L = [L, fmt_run(sprintf('  restricted ECM re-run at rho_com=%.2f', RHO_PCOM_LIVE), rlive, ...
     {'const','a1 comgap(-1)','a3 ibm_gap(-1)','b1 dln_ibm(-1)','b3 dln_pcom'})];
L{end+1} = sprintf('     => b0_ibm=%.4f theta_ibm=%.4f b1=%.4f b3=%.4f   [live values: 0.1269 / 0.9949(->theta_ibm_cf) / 0.0742 / 0.0986]', ...
                   -rlive.b(3), -rlive.b(2)/rlive.b(3), rlive.b(4), rlive.b(5));
L{end+1} = '     NOT a writeback proposal: it is a separate re-estimation with its own gate cost and its own belief-vector seam.';
L{end+1} = '';

%% =================================================================== summary
best = struct('rho', rho_best, 'a2', rbest.b(3), 't', rbest.tstat(3), 'tnw', rbest.tstat_nw(3), ...
              'sigma', rbest.b(3)/rbest.b(4), 'n', rbest.n);
sig10 = abs(best.t) > 1.64; sig05 = abs(best.t) > 1.96; rightsign = best.a2 < 0;
L{end+1} = '=== VERDICT ===';
L{end+1} = sprintf('best-|t| rho=%.2f : a2=%+.4f  t=%+.2f  NW t=%+.2f  sigma_ibm=%+.3f  N=%d', ...
                   best.rho, best.a2, best.t, best.tnw, best.sigma, best.n);
L{end+1} = sprintf('right-signed (a2<0): %s ; |t|>1.64: %s ; |t|>1.96: %s', tf(rightsign), tf(sig10), tf(sig05));
if rightsign && sig10
    L{end+1} = 'ADOPT-CANDIDATE: a slow real-10y hurdle IS significant where the instantaneous policy rate was not.';
else
    L{end+1} = 'REJECT: the slow real-10y hurdle is NOT significant either => sigma_ibm=0 survives the nested re-test.';
end
L{end+1} = 'NOTE: this is the maximum over a 7-point rho grid; the honest single-spec reference is PEER-A rho=0.95.';

write_results(outfile, L);
res = struct('grid', grid_res, 'best', best, 'baseline', rb0, 'policy', rd0);

%% ================================================================= subfunctions
    function R = run_ecm(keys, hurdle, rho_com, nw)
    if nargin < 4, nw = []; end
    [y, cols] = build_cols(keys, hurdle, rho_com, 1);
    R = ols_full(cols, y, nw);
    end

    function R = run_ecm_t0(keys, hurdle, rho_com)
    [y, cols] = build_cols(keys, hurdle, rho_com, 0);
    R = ols_full(cols, y);
    end

    function R = run_ecm_lag(keys, hurdle, rho_com, lg)
    [y, cols] = build_cols(keys, hurdle, rho_com, lg);
    R = ols_full(cols, y);
    end

    function c = cfgap_pp(keys, rho_com)
    [~, cols] = build_cols(keys, [], rho_com, 1);
    c = cols(:,2);
    end

    function R = run_ecm2(keys, hurdle, extra, rho_com)
    % two rate regressors: hurdle(-1) then policy gap(-1)
    [y, cols] = build_cols(keys, hurdle, rho_com, 1);
    [~, cols2] = build_cols(keys, extra, rho_com, 1);
    cols = [cols(:,1:3), cols2(:,3), cols(:,4:end)];
    R = ols_full(cols, y);
    end

    function [y, cols] = build_cols(keys, hurdle, rho_com, lg)
    % Mirrors the incumbent run_ecm indexing exactly: level series length T+1,
    % diffs length T, y = dln_ibm(3:T), lagged regressors (2:T-1), contemporaneous
    % dln_pcom(3:T). HP gaps are rebuilt per-sample (endpoint-dependent).
    [tfm, locm] = ismember(keys, yq_mi);  assert(all(tfm));
    [tfc, locc] = ismember(keys, yq_c);   assert(all(tfc));
    lnIbm_a = lnIbm_all(locm);
    lncom_a = lncom_all(locc);
    dln_ibm  = 100 * diff(lnIbm_a);
    dln_pcom = 100 * diff(lncom_a);
    [~, g_] = hp_filter(lnIbm_a, 1600);
    ibm_gap = 100 * g_;
    comgap = ar_accum(dln_pcom, rho_com);
    T = numel(dln_ibm);
    y = dln_ibm(3:T);
    cols = [ones(T-2,1), comgap(2:T-1)];
    if ~isempty(hurdle)
        z = resolve_rate(keys, hurdle);      % length numel(keys), on the LEVELS grid
        z = z(2:end);                        % align to the diff grid (length T)
        zl = [nan(lg,1); z(1:T-lg)];         % lag lg on the diff grid (lg=0 -> contemporaneous)
        cols = [cols, zl(3:T)];              % NaN rows are dropped by ols_full
    end
    cols = [cols, ibm_gap(2:T-1), dln_ibm(2:T-1), dln_pcom(3:T)];
    end

    function z = resolve_rate(keys, spec)
    if iscell(spec) && ischar(spec{1}) && strcmp(spec{1}, 'PERSAMPLE')
        rho = spec{2};
        [tfa, loca] = ismember(keys, K10);  assert(all(tfa), 'per-sample: keys outside the 10y/pi_c grid');
        % 4q trailing pi_c uses 3 PRE-sample quarters (so the MA itself is not truncated);
        % the HP trend and the smoother are strictly per-sample / zero-IC.
        [~, lraw] = ismember(keys, K10_raw);
        idx = (lraw(1)-3):lraw(end);  assert(idx(1) >= 1);
        maf = movmean_trail(pic_raw(idx), 4);
        rr = i10q(loca) - maf(4:end);
        [~, gg] = hp_filter(rr, 1600);
        z = smooth_unit(gg, rho);            % zero IC, within sample
    elseif iscell(spec)
        kk = spec{1}; vv = spec{2};
        [tfa, loca] = ismember(keys, kk);  assert(all(tfa));
        z = vv(loca);
    else
        kk = spec.k; vv = spec.v;
        [tfa, loca] = ismember(keys, kk);  assert(all(tfa));
        z = vv(loca);
    end
    end
end

%% ------------------------------------------------------------- free functions
function s = pick(k, v), s = struct('k', k(:), 'v', v(:)); end

function m = movmean_trail(x, w)
%MOVMEAN_TRAIL  trailing w-quarter mean, NaN for the first w-1 rows.
x = x(:); n = numel(x); m = nan(n,1);
for i = w:n, m(i) = mean(x(i-w+1:i)); end
end

function h = smooth_unit(x, rho)
%SMOOTH_UNIT  h(t) = rho*h(t-1) + (1-rho)*x(t), zero IC, unit long-run gain.
x = x(:);
if rho == 0, h = x; return; end
h = filter(1-rho, [1 -rho], x);
end

function s = tf(b), if b, s='YES'; else, s='NO'; end, end

function s = ternary(c, a, b), if c, s=a; else, s=b; end, end

function [bench, stamp] = nonmining_benchmark(root)
%NONMINING_BENCHMARK  LR loading of the NON-MINING investment target on a pp/q user-cost gap,
%   read live from dynare/aux/model_object.json (no hardcoded parameter values).
%     rKB_hat_LR = a_rKB_uc/(1-rho_rKB_aux) * (uc_k_gap/100)
%     ib_hat_LR  = -sigma_nm * rKB_hat_LR   => loading = sigma_nm*a_rKB_uc/(1-rho_rKB_aux)/100 per pp/q,
%   i.e. the sigma_ibm-equivalent (which multiplies rate/100) is sigma_nm*a_rKB_uc/(1-rho_rKB_aux).
bench = NaN; stamp = 'model_object.json unreadable -- non-mining benchmark skipped';
try
    J = jsondecode(fileread(fullfile(root,'dynare','aux','model_object.json')));
    g = @(nm) J.param(strcmp({J.param.name}, nm)).value;
    bench = g('sigma_nm') * g('a_rKB_uc') / (1 - g('rho_rKB_aux'));
    stamp = sprintf('model_object.json stamp: mod_sha1 %s | repo_head %s | generated %s (NOT re-exported by this script)', ...
        J.stamp.mod_sha1(1:8), J.stamp.repo_head(1:7), J.stamp.generated);
catch
end
end

function s = key2str(yq)
s = sprintf('(%d, %d)', floor((yq-1)/4), mod(yq-1,4)+1);
end

function L = fmt_run(title, R, names)
L = {sprintf('  %s  N=%d  R2=%.3f  DW=%.2f  sd=%.4f', title, R.n, R.R2, R.dw, R.sd)};
for j = 1:numel(names)
    L{end+1} = sprintf('      %-18s = %+.4f (t=%+.2f)', names{j}, R.b(j), R.tstat(j)); %#ok<AGROW>
end
end

function s = f2_overlap_check(root, K10, i10q)
%F2_OVERLAP_CHECK  quarterly-mean RBA F2 10y (FCMYGBAG10D, field 5) vs the FRED series.
try
    F = readcell(fullfile(root,'data','abs_rba','rba_f2_capital_market_yields.csv'));
    key = []; y10 = [];
    for i = 1:size(F,1)
        c = F{i,1}; d = NaT;
        if isdatetime(c), d = c;
        elseif ischar(c) || isstring(c)
            ss = char(string(c));
            if ~isempty(regexp(ss, '^\d{1,2}-[A-Za-z]{3}-\d{4}$','once'))
                try, d = datetime(ss,'InputFormat','dd-MMM-yyyy','Locale','en_US'); catch, end
            end
        end
        if isnat(d), continue; end
        v = F{i,5};
        if isnumeric(v) && isscalar(v) && ~isnan(v)
            key(end+1,1) = year(d)*4 + ceil(month(d)/3); y10(end+1,1) = v; %#ok<AGROW>
        end
    end
    uq = unique(key); Q = zeros(numel(uq),1);
    for k = 1:numel(uq), Q(k) = mean(y10(key==uq(k))); end
    [~, la] = ismember(uq, K10); m = la > 0;
    d = Q(m)/4 - i10q(la(m));
    cc = corrcoef(Q(m)/4, i10q(la(m)));
    s = sprintf('RBA F2 (FCMYGBAG10D) vs FRED cross-check over %d common quarters (%s..%s): mean diff %+.4f pp/q, max |diff| %.4f pp/q, corr %.4f', ...
        sum(m), key2str(min(uq(m))), key2str(max(uq(m))), mean(d), max(abs(d)), cc(1,2));
catch ME
    s = sprintf('RBA F2 cross-check unavailable (%s)', ME.message);
end
end
