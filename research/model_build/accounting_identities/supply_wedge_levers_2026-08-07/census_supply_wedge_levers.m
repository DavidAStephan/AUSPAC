% census_supply_wedge_levers.m -- THE TWO REMAINING LEVERS ON THE SUPPLY-FAMILY WEDGE, MEASURED.
% <!-- model-sha1: 766091eebe5bb1abbe35fa9acf1b5eb5f276600e | repo-head: d265103d | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-07 -->
%
% CONTEXT (register 1.-18 fifth-pass addendum). After Package A (d265103d) and the doors
% rejection (DOORS_REJECTION.md), the residual supply-family wedge has NO inventory-door
% remedy on either side. The named remaining levers, ALL principal's rulings, are:
%   (1) kappa_mqc-class absorption STRENGTH  -- the O-CAP capacity absorber (chi_ivmcap) and
%       its gap-keyed sibling (chi_ivm) currently sit at the I-O-tied point 1.0 (absorb
%       exactly the domestic share of mining capacity/output). "Re-opening the strength"
%       means scaling past 1.0, i.e. absorbing MORE than the I-O-justified share. This
%       census MEASURES that ray so the ruling is informed; it does not adopt anything.
%   (2) the 1.-5 sd_gap remedy menu -- raise theta_E / PEER-B-style 2/3E+1/3P average /
%       accept-and-document. theta_E enters exactly ONE equation (ln_Q_E, report-only per
%       the :1312 comment, Check-E-enforced), so the theta_E counterfactual is EXACT by
%       reporting-layer refiltering -- no re-solve, no approximation.
%   (3) acceptance-and-documentation (the default if neither measurement pays).
%
% WHAT THIS SCRIPT DOES. One compile (REGIME=0), then:
%   PART B (pristine solve): the 1.-5 menu census. Simulate the sd_gap_decomp.m harness
%     stream EXACTLY (rng(12345), H=6000, burn=1000, E(:,2:H)=randn(ne,H-1)); extract the
%     theta-invariant innovation dD(t) = sd_gap(t) - (1-theta_E0)*sd_gap(t-1); re-filter at
%     each candidate theta_E; report std / ACF1 / max / std(yhat_E_theta) / scale-free ratio
%     against the ABS yardsticks. Reconstruction at theta_E0 asserted == simulated sd_gap.
%   PART A (re-solve per arm): the absorption-strength census. set_param_value the
%     chi_ivm/chi_ivmcap arms, resol, recompute BOTH tracked wedge metrics per arm --
%     persistent total (demand_va_wedge_table's sum of p4+) and non-EC residual
%     (wedge_ec_attribution's summed RESIDUAL at the persistent peak) -- plus named-shock
%     detail, max|eig| and the determinacy count. The baseline arm is ASSERTED against the
%     tracked wedge_ec_attribution_report.txt summary line (parsed at runtime, never
%     hardcoded), so a drifted replication cannot silently grade the arms.
%
% NO .mod EDIT. Parameters are dialed in memory only; the tree stays clean.
% Read-only w.r.t. the model. CONCURRENCY: owns dynare/au_pac/ and +au_pac/ -- NEVER run
% concurrently with another gate/pin/diagnostic.
% Run (from repo root):
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch \
%     "addpath('../research/model_build/accounting_identities/supply_wedge_levers_2026-08-07'); census_supply_wedge_levers"
% Report: research/model_build/accounting_identities/supply_wedge_levers_2026-08-07/CENSUS_SUPPLY_WEDGE_LEVERS.txt

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;                                   % never grade a stale workspace (check_bk.m precedent)
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr; np = M_.param_nbr;
P   = @(nm) M_.params(strcmp(M_.param_names,nm));
row = @(v) find(strcmp(M_.endo_names,v),1);

assert(isfield(oo_,'dr') && isfield(oo_.dr,'ghx') && ~isempty(oo_.dr.ghx) && all(isfinite(oo_.dr.ghx(:))), ...
       'census_supply_wedge_levers: no finite decision rule in oo_.dr -- dynare did not solve');
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'census_supply_wedge_levers');

[sha_status, sha_out] = system('shasum -a 1 au_pac.mod');
if sha_status == 0, mod_sha1 = strtok(sha_out); else, mod_sha1 = 'UNKNOWN (shasum failed)'; end

outdir  = fileparts(mfilename('fullpath'));
outfile = fullfile(outdir, 'CENSUS_SUPPLY_WEDGE_LEVERS.txt');

L = {};
L{end+1} = '========= CENSUS: THE TWO REMAINING SUPPLY-FAMILY-WEDGE LEVERS (register 1.-18) =========';
L{end+1} = sprintf('timestamp=%s   au_pac.mod sha1=%s', datestr(now,31), mod_sha1);
L{end+1} = sprintf('dims: %d endo / %d exo / %d param   REGIME=0', n, ne, np);
L{end+1} = sprintf('live: chi_ivm=%.4g chi_ivmcap=%.4g theta_E=%.4g theta_dem=%.4g theta_dem_nmk=%.4g', ...
                   P('chi_ivm'), P('chi_ivmcap'), P('theta_E'), P('theta_dem'), P('theta_dem_nmk'));
L{end+1} = 'MEASUREMENT ONLY -- no parameter is adopted here; every lever below is a principal''s ruling.';
L{end+1} = '';

% ============================================================================================
% PART B -- the 1.-5 sd_gap remedy menu: theta_E refilter census (EXACT, no re-solve)
% ============================================================================================
% Premise this rests on, stated falsifiably: theta_E enters ONLY ln_Q_E (:3017), and ln_Q_E is
% report-only (:1312 comment, Check-E transitive enforcement). Therefore every OTHER series in
% the simulation -- including ln_Q and the innovation dD -- is invariant to theta_E, and the
% theta_E counterfactual is the refilter sd_theta(t) = (1-theta)*sd_theta(t-1) + dD(t). The
% reconstruction assert below is the falsifier: if theta_E fed anything live, the theta_E0
% refilter could not reproduce the simulated sd_gap path bit-tight.
dr = oo_.dr;
klag = dr.order_var(M_.nstatic + (1:M_.nspred));
T = zeros(n,n);  T(dr.order_var, klag) = dr.ghx;
R = zeros(n,ne); R(dr.order_var, :)    = dr.ghu;
stdv = sqrt(diag(M_.Sigma_e));

rng(12345); H = 6000; burn = 1000;               % the sd_gap_decomp.m harness stream, EXACTLY
E = zeros(ne,H); E(:,2:H) = randn(ne,H-1);       % E(:,1)=0 -- no shock drawn at t=1
Yf = zeros(n,H); for t=2:H, Yf(:,t) = T*Yf(:,t-1) + R*(stdv.*E(:,t)); end
ret = burn+1:H;

sd = Yf(row('sd_gap'), :);
ya = Yf(row('yhat_au'), :);
yE = Yf(row('yhat_E'), :);

thE0 = P('theta_E');
dD = [0, sd(2:end) - (1-thE0)*sd(1:end-1)];      % theta-invariant innovation (sd(1)=0)

% falsifier: refilter at theta_E0 must reproduce the simulated path
chk = zeros(1,H); for t=2:H, chk(t) = (1-thE0)*chk(t-1) + dD(t); end
assert(max(abs(chk - sd)) < 1e-10, ...
    ['census PART B: the theta_E0 refilter does NOT reproduce the simulated sd_gap ' ...
     '(max err %.3e). Either theta_E feeds something live (the report-only premise is ' ...
     'broken -- check :1312/Check E) or the dD extraction is mis-lagged. Do not trust ' ...
     'any theta arm below.'], max(abs(chk - sd)));

% ABS yardsticks, quoted with provenance (research/model_build/accounting_identities/sd_gap_2026-08-03/sd_gap_data_benchmark.py
% v2, ABS 5206 SA CVM 1993Q2-2026Q1): published-SD comparator std 0.5151, ACF(1) = -0.009
% (WHITE); scale-free data ratio std(SD)/std(HP1600 GDP cycle) = 0.509. These are DATA
% artefact numbers, not model pins.
DATA_STD = 0.5151; DATA_ACF1 = -0.009; DATA_RATIO = 0.509;

L{end+1} = '================ PART B: the 1.-5 sd_gap remedy menu, measured per theta_E ================';
L{end+1} = sprintf('harness: rng(12345) H=%d burn=%d (sd_gap_decomp.m stream); refilter EXACT (assert<1e-10);', H, burn);
L{end+1} = sprintf('std(dD) [theta-invariant innovation] = %.4f pp   vs ABS published-SD std %.4f (WHITE, ACF1=%.3f)', ...
                   100*std(dD(ret)), DATA_STD, DATA_ACF1);
L{end+1} = sprintf('std(yhat_au) = %.4f pp (theta-invariant)   scale-free DATA ratio = %.3f', 100*std(ya(ret)), DATA_RATIO);
L{end+1} = '';
L{end+1} = sprintf('%-9s %12s %8s %10s %12s %12s %14s', ...
                   'theta_E','std(sd_gap)','ACF1','max|sd|','std(yhat_E)','sd/yhat_au','x ABS-std');
L{end+1} = repmat('-',1,84);

thetas = [thE0 0.15 0.20 0.30 0.50 0.75 1.00];
for th = thetas
    sdth = zeros(1,H); for t=2:H, sdth(t) = (1-th)*sdth(t-1) + dD(t); end
    yEth = yE - sd + sdth;                       % exact: only the EC filter differs
    s  = sdth(ret); v = std(s);
    a1 = corr(s(2:end)', s(1:end-1)');
    L{end+1} = sprintf('%-9.2f %12.4f %8.3f %10.4f %12.4f %12.3f %14.2f%s', ...
        th, 100*v, a1, 100*max(abs(s)), 100*std(yEth(ret)), v/std(ya(ret)), ...
        100*v/DATA_STD, tern(abs(th-thE0)<1e-12,'   <- LIVE','')); %#ok<AGROW>
end
L{end+1} = '';
L{end+1} = 'READING. The data comparator is WHITE with std 0.5151; theta_E=1 gives sd_gap = dD exactly';
L{end+1} = '(zero memory, matching the data''s ACF); intermediate thetas trade persistence for level.';
L{end+1} = 'The x ABS-std column is the model/data multiple 1.-5 tracked (was 4.02x at theta_E=0.10 on';
L{end+1} = 'the 2026-08-03 vintage). NOTE the floor: even at theta_E=1 the multiple cannot fall below';
L{end+1} = 'std(dD)/0.5151 -- the per-quarter innovation is ALREADY bigger than the data''s, which is';
L{end+1} = 'the aggregation-wedge finding of 1.-5; theta_E fixes the MEMORY mismatch only.';
L{end+1} = '';
L{end+1} = 'PEER-B-style 2/3E+1/3P headline (menu item iii): headline - ln_Q = (2/3)*sd_gap at ANY';
L{end+1} = 'theta_E, so the device scales every std row above by exactly 2/3 and leaves ACF1';
L{end+1} = 'unchanged. It is a REPORTING device, composable with (i), orthogonal to the wedge metric.';
L{end+1} = '';
L{end+1} = 'VINTAGE CONTEXT (the headline finding of this part). The 1.-5 menu was framed on the';
L{end+1} = '2026-08-03 measurement std(sd_gap)=2.0692 = 4.02x the ABS comparator. The pin history in';
L{end+1} = 'sd_gap_decomp.m dates the collapse: Stages A-O took it 2.0692 -> 0.3350 by 2026-08-05';
L{end+1} = '(CONTROL_PIN_PHI1), and the two-basis + Package A vintage measured HERE puts it at the';
L{end+1} = 'value in the theta_E0 row above -- BELOW the ABS comparator on level. The menu''s premise';
L{end+1} = '("model discrepancy too volatile") is therefore STALE on the level margin; what remains';
L{end+1} = 'mismatched is PERSISTENCE only (model ACF1 at theta_E0 vs the data''s white -0.009).';
L{end+1} = '';
fprintf('%s\n', strjoin(L,'\n'));

% ============================================================================================
% PART A -- kappa_mqc-class absorption strength: the chi_ivm/chi_ivmcap ray (re-solve per arm)
% ============================================================================================
% Parse the tracked baseline from wedge_ec_attribution_report.txt (never hardcode):
%   "SUMMED at the persistent peak:  p4+ 2.1710 pp   EC-DRAIN 1.9671 pp   RESIDUAL 0.2158 pp"
rep = fileread('diagnostics/wedge_ec_attribution_report.txt');
tok = regexp(rep, 'SUMMED at the persistent peak:\s+p4\+\s+([\d.]+)\s+pp\s+EC-DRAIN\s+([\d.]+)\s+pp\s+RESIDUAL\s+([\d.]+)\s+pp', 'tokens', 'once');
assert(~isempty(tok), 'census PART A: could not parse the tracked wedge_ec_attribution_report.txt summary line');
trk_p4 = str2double(tok{1}); trk_res = str2double(tok{3});

NAMED = {'eps_pcom','eps_s','eps_cn','eps_m_ne','eps_c','eps_wtH','eps_ib_nm','eps_pib', ...
         'eps_ib_m','eps_i','eps_x','eps_ag','eps_q_us','eps_m_e'};

arms = struct('label', {}, 'ivm', {}, 'cap', {});
arms(end+1) = struct('label','BASELINE (I-O-tied)', 'ivm',1.0, 'cap',1.0);
arms(end+1) = struct('label','cap 1.25',            'ivm',1.0, 'cap',1.25);
arms(end+1) = struct('label','cap 1.50',            'ivm',1.0, 'cap',1.50);
arms(end+1) = struct('label','cap 2.00',            'ivm',1.0, 'cap',2.00);
arms(end+1) = struct('label','cap 3.00',            'ivm',1.0, 'cap',3.00);
arms(end+1) = struct('label','gap 1.50 (chi_ivm)',  'ivm',1.5, 'cap',1.0);
arms(end+1) = struct('label','joint 1.50/1.50',     'ivm',1.5, 'cap',1.5);

L2 = {};
L2{end+1} = '======== PART A: kappa_mqc-class ABSORPTION STRENGTH (chi_ivm / chi_ivmcap ray) ========';
L2{end+1} = 'chi=1.0 is the I-O-tied point (absorb exactly the domestic share, ~19.7% of mining';
L2{end+1} = 'output/capacity). chi>1 is OVER-absorption: the falsifiable-expenditure-claim discipline';
L2{end+1} = 'that carried Stage O-CAP past the sup_rec_E prohibition NO LONGER HOLDS there -- that is';
L2{end+1} = 'exactly why this is a ruling. Metrics are the two tracked ones: persistent total';
L2{end+1} = '(demand_va_wedge_table sum of p4+) and non-EC residual (wedge_ec_attribution summed';
L2{end+1} = 'RESIDUAL), both recomputed in-memory per arm with the tracked scripts'' own arithmetic.';
L2{end+1} = sprintf('Baseline falsifier: tracked report p4+=%.4f RESIDUAL=%.4f (parsed at runtime).', trk_p4, trk_res);
L2{end+1} = '';
L2{end+1} = sprintf('%-22s %10s %10s %11s %11s %12s %6s', ...
                    'arm','p4+ total','vs base','non-EC res','vs base','max|eig|','det');
L2{end+1} = repmat('-',1,88);

% resol is called OUTSIDE stoch_simul here, and the base-workspace options_ can carry an
% EMPTY qz_criterium (stoch_simul sets it only in its own copy) -- stochastic_solvers then
% dies at `abs(dr.eigval) > options_.qz_criterium` with an incompatible-sizes error.
% 1.000001 is Dynare's own stoch_simul default for a stochastic model.
if ~isfield(options_,'qz_criterium') || isempty(options_.qz_criterium)
    options_.qz_criterium = 1.000001;
end

thm = P('theta_dem'); thk = P('theta_dem_nmk');
base_p4 = NaN; base_res = NaN; named_base = containers.Map();
named_rows = {};   % per-arm named-shock detail, printed after the summary table

for a = 1:numel(arms)
    set_param_value('chi_ivm',    arms(a).ivm);
    set_param_value('chi_ivmcap', arms(a).cap);
    [dr2, info] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
    if info(1) ~= 0
        L2{end+1} = sprintf('%-22s  ** UNSOLVED (resol info=%d) **', arms(a).label, info(1)); %#ok<AGROW>
        continue;
    end
    ev = dr2.eigval; ev = ev(isfinite(ev));
    mxeig = max(abs(ev)); nexp = sum(abs(ev) > 1 + 1e-6);
    det_ok = (nexp == M_.nsfwrd);

    [p4tot, restot, shk] = wedge_metrics(dr2, M_, thm, thk);

    if a == 1
        base_p4 = p4tot; base_res = restot; named_base = shk;
        assert(abs(p4tot - trk_p4) < 5e-4 && abs(restot - trk_res) < 5e-4, ...
            ['census PART A: baseline arm does NOT reproduce the tracked report ' ...
             sprintf('(p4+ %.6f vs %.4f, res %.6f vs %.4f). ', p4tot, trk_p4, restot, trk_res) ...
             'The replication has drifted from the tracked scripts -- fix before reading arms.']);
    end
    L2{end+1} = sprintf('%-22s %10.4f %+9.1f%% %11.4f %+9.1f%% %12.6f %6s', ...
        arms(a).label, p4tot, 100*(p4tot-base_p4)/base_p4, restot, 100*(restot-base_res)/base_res, ...
        mxeig, tern(det_ok,'OK','**NO**')); %#ok<AGROW>

    % named-shock detail block
    det = sprintf('  -- %s (chi_ivm=%.2f chi_ivmcap=%.2f):', arms(a).label, arms(a).ivm, arms(a).cap);
    for q = 1:numel(NAMED)
        nm = NAMED{q};
        if ~isKey(shk, nm), continue; end
        v = shk(nm); vb = named_base(nm);
        det = sprintf('%s\n     %-10s p4+ %7.4f (%+6.1f%%)  non-EC %7.4f', det, nm, v(1), ...
                      100*(v(1)-vb(1))/max(vb(1),eps), v(2));
    end
    named_rows{end+1} = det; %#ok<AGROW>
end

% restore the committed values in memory (hygiene; nothing is written anywhere)
set_param_value('chi_ivm', 1.0); set_param_value('chi_ivmcap', 1.0);

L2{end+1} = '';
L2{end+1} = '---- per-arm named-shock detail (p4+ pp, %-move vs baseline, non-EC residual pp) ----';
L2 = [L2, named_rows];
L2{end+1} = '';
L2{end+1} = 'READING. The supply-family four are eps_pcom / eps_s / eps_cn / eps_m_ne (the re-exposed';
L2{end+1} = 'doorless export supply content, DOORS_REJECTION.md). The honest-cost side to watch is';
L2{end+1} = 'eps_ib_m / eps_i / eps_x / eps_ag (the Stage O-CAP adoption already cost eps_ib_m +13%).';
L2{end+1} = 'max|eig| is the EIG_PIN object: any adopted arm re-fires the tripwire and owes the v2';
L2{end+1} = 're-pin protocol plus the full battery. NOTHING IS ADOPTED BY THIS CENSUS.';

fprintf('%s\n', strjoin(L2,'\n'));
fid = fopen(outfile,'w'); fprintf(fid,'%s\n', strjoin([L, L2],'\n')); fclose(fid);
fprintf('census_supply_wedge_levers: report written to %s\n', outfile);

% ============================================================================================
function [p4tot, restot, shk] = wedge_metrics(dr, M_, thm, thk)
% Both tracked metrics, recomputed with the tracked scripts' own arithmetic:
%   p4tot  = sum over shocks of 100*max|D(h>=4)|          (demand_va_wedge_table sort object)
%   restot = sum over shocks of 100*|D_RES(persistent pk)| (wedge_ec_attribution RESIDUAL)
% shk maps shock name -> [p4, nonEC] for the named-detail table.
n = M_.endo_nbr; ne = M_.exo_nbr;
row  = @(v) find(strcmp(M_.endo_names,v),1);
klag = dr.order_var(M_.nstatic + (1:M_.nspred));
T = zeros(n,n);  T(dr.order_var, klag) = dr.ghx;
R = zeros(n,ne); R(dr.order_var, :)    = dr.ghu;
stdv = sqrt(diag(M_.Sigma_e));
H = 202;

r_lnQ = row('ln_Q'); r_div = row('ln_Q_div');
r_g   = row('yhat_nm_dem'); r_k = row('yhat_nmk_dem');

p4tot = 0; restot = 0; shk = containers.Map();
for j = 1:ne
    if stdv(j) == 0, continue; end
    Y = zeros(n,H); Y(:,2) = R(:,j)*stdv(j);
    for t = 3:H, Y(:,t) = T*Y(:,t-1); end
    D = Y(r_div,:) - Y(r_lnQ,:);
    absD = abs(D);
    if max(absD) < 1e-12, continue; end
    [Dpers, ip] = max(absD(6:end)); ip = ip + 5;   % h>=4 window, wedge_ec_attribution's indexing
    g = Y(r_g,:); k = Y(r_k,:);
    cg = [0, cumsum(g(1:end-1))]; ck = [0, cumsum(k(1:end-1))];
    D_EC = thm*cg + thk*ck;
    assert(abs(D_EC(2)) < 1e-14, 'wedge_metrics: EC nonzero at impact -- cumsum mis-lagged');
    resP = abs(D(ip) - D_EC(ip));
    p4tot  = p4tot  + 100*Dpers;
    restot = restot + 100*resP;
    shk(M_.exo_names{j}) = [100*Dpers, 100*resP];
end
end

function s = tern(c,a,b), if c, s = a; else, s = b; end, end
