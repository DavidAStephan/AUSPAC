% demand_va_wedge_table.m -- ALL SHOCKS RANKED BY THE ABSOLUTE DEMAND-vs-GVA WEDGE.
%
% THE QUESTION THIS ANSWERS, and why it needed its own table. The identity census
% (sd_gap_irf_decomp_report.txt) ranks shocks by RATIOS -- WORST% and FREE% -- which is the right
% way to ask "is this shock's accounting closed". It is the wrong way to ask "where are we up to",
% because a ratio cannot distinguish a large failure on a shock that barely moves the economy from
% a small failure on one that dominates it. eps_nmk reads FREE 669% on a raw wedge of 0.154pp;
% eps_pcom reads FREE 15% on a wedge nearly as large. Ranked by ratio the first looks like the
% whole problem; ranked by SIZE they are comparable. This table ranks by size.
%
% THE OBJECT. Per shock, at 1 standard deviation, over the IRF horizon:
%
%       D(h) = ln_Q_div(h) - ln_Q(h)          [pp of GDP]
%
%   ln_Q_div = the DEMAND impact: the free bottom-up sum of final demand (:~4709), with no theta_E
%              error correction and none of the Stage A / Stage E reconciliation lines.
%   ln_Q     = the GVA impact: the bottom-up sum of the five sector value-added blocks (:3846).
%
% ⚠ ln_Q_div, NOT ln_Q_E, AND THIS IS THE WHOLE POINT. ln_Q_E carries the theta_E EC to ln_Q plus
% cap_rec_E (which mirrors the production-side demand-to-potential drains straight into the
% expenditure side) plus sup_rec_E. Measuring the wedge on ln_Q_E therefore measures partly how
% hard the reconciliation machinery is working, not how far apart the two measures are. D has no
% theta_E in either term and no reconciliation line in either term. It is the raw accounting gap.
%
% EXACT ATTRIBUTION, asserted. iv_gap enters BOTH aggregates identically and cancels, so
%
%   D = DEM + MKT + NMK + MINING + DWELL + AGRIC
%
%   DEM    = + the cumulated final-demand legs (ex iv_gap, ex iv_ag, ex iv_m)
%   MKT    = - (w_qn_nm*ln_QN_nm + yhat_nm_dem)     market VA -- reads demand, error-corrects
%   NMK    = - w_qn_nmk*ln_Q_nmk                    non-market VA -- reads demand
%   MINING = - w_qn_m*ln_Q_m  + iv_m                supply-determined; NET of the Stage O absorber
%   DWELL  = - w_qn_dw*ln_Q_dw                      supply-determined; rent is its channel
%   AGRIC  = - w_qn_ag*ln_Q_ag + iv_ag              supply-determined; NET of the Stage M absorber
%
% AGRIC and MINING are NET of their Stage M / Stage O inventory absorbers, so a near-zero row
% there is those stages working. The residual of that identity is ASSERTED < 1e-10 for every
% shock, so the attribution cannot
% drift away from the model the way a hand-transcribed leg list can.
%
% ⚠ 1-SD SHOCKS, DELIBERATELY. The ranking therefore reflects the identity failure AND the
% calibrated shock size, which is what "where are we up to" means -- a broken identity on a shock
% with stderr 0 costs nothing. The per-unit view is the WEDGE/GVA column, which divides out the
% shock size; read the two together. Neither is "the" metric.
%
% Read-only w.r.t. the model. Self-locating report. CONCURRENCY: owns dynare/au_pac/ and +au_pac/
% -- NEVER run concurrently with another gate/pin/diagnostic.
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "demand_va_wedge_table"
% Report: dynare/diagnostics/demand_va_wedge_table_report.txt

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;                                   % never grade a stale workspace (check_bk.m precedent)
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr; np = M_.param_nbr;
P    = @(nm) M_.params(strcmp(M_.param_names,nm));
row  = @(v) find(strcmp(M_.endo_names,v),1);

assert(isfield(oo_,'dr') && isfield(oo_.dr,'ghx') && ~isempty(oo_.dr.ghx) && all(isfinite(oo_.dr.ghx(:))), ...
       'demand_va_wedge_table: no finite decision rule in oo_.dr -- dynare did not solve');
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'demand_va_wedge_table');

dr = oo_.dr;
klag = dr.order_var(M_.nstatic + (1:M_.nspred));
T = zeros(n,n);  T(dr.order_var, klag) = dr.ghx;
R = zeros(n,ne); R(dr.order_var, :)    = dr.ghu;
stdv = sqrt(diag(M_.Sigma_e));

[sha_status, sha_out] = system('shasum -a 1 au_pac.mod');
if sha_status == 0, mod_sha1 = strtok(sha_out); else, mod_sha1 = 'UNKNOWN (shasum failed)'; end

H = 202;                                        % h = 0 .. 200 sits in columns 2 .. 202

w_qn_m   = P('w_qn_m');   w_qn_nm  = P('w_qn_nm');  w_qn_nmk = P('w_qn_nmk');
w_qn_dw  = P('w_qn_dw');  w_qn_ag  = P('w_qn_ag');

R_ = struct('name',{},'peakD',{},'hD',{},'lnQ_at',{},'div_at',{},'signD',{}, ...
            'peak_lnQ',{},'wedge_rel',{},'free_rel',{},'dom',{},'domv',{},'resid',{},'inert',{});

for j = 1:ne
    if stdv(j) == 0, continue; end             % stderr==0: no IRF, nothing to measure
    Y = zeros(n,H); Y(:,2) = R(:,j)*stdv(j);
    for t = 3:H, Y(:,t) = T*Y(:,t-1); end
    gv = @(v) Y(row(v), :);

    lnQ    = gv('ln_Q');
    lnQdiv = gv('ln_Q_div');
    D      = lnQdiv - lnQ;

    % ---- exact attribution ----
    % iv_gap enters ln_Q_div and ln_Q IDENTICALLY (as a level, once cumulated), so it is removed
    % from both sides and appears nowhere below -- that is the cancellation, made explicit.
    % iv_ag / iv_m are EXPENDITURE-ONLY (Stages M and O), so they are pulled out of the demand
    % aggregate and booked against the sector whose unrouted VA they exist to absorb. AGRIC and
    % MINING are therefore NET positions: what the sector's output did, less what its inventory
    % absorber caught. A near-zero AGRIC/MINING row is Stage M / Stage O working.
    ivg    = gv('iv_gap');  ivag = gv('iv_ag');  ivm = gv('iv_m');
    MKT    = -(w_qn_nm*gv('ln_QN_nm') + gv('yhat_nm_dem'));
    NMK    = - w_qn_nmk*gv('ln_Q_nmk');
    MINING = - w_qn_m  *gv('ln_Q_m')  + ivm;
    DWELL  = - w_qn_dw *gv('ln_Q_dw');
    AGRIC  = - w_qn_ag *gv('ln_Q_ag') + ivag;
    DEM    = lnQdiv - ivg - ivag - ivm;         % pure final-demand legs
    resid  = max(abs(D - (DEM + MKT + NMK + MINING + DWELL + AGRIC)));
    assert(resid < 1e-10, sprintf(['demand_va_wedge_table: attribution does not reconstruct for ' ...
        '%s (resid %.3e >= 1e-10). FIRST suspect: a new VA block or a new expenditure-only leg was ' ...
        'added to ln_Q / ln_Q_div and this script was not updated -- that is what this assert is ' ...
        'for.'], M_.exo_names{j}, resid));

    [peakD, iD] = max(abs(D));
    peak_lnQ    = max(abs(lnQ));
    peak_div    = max(abs(lnQdiv));

    % dominant attribution term at the wedge peak
    terms = [DEM(iD) MKT(iD) NMK(iD) MINING(iD) DWELL(iD) AGRIC(iD)];
    lbl   = {'demand','market VA','non-mkt VA','MINING VA','DWELLINGS VA','AGRIC VA'};
    [~, it] = max(abs(terms));
    % A shock can carry a nonzero stderr and still move nothing (e.g. a declared-but-inert
    % measurement shock). max(abs(0)) then returns index 1, i.e. h = -1, which is not a horizon.
    % Report those honestly rather than printing a fictitious one.
    inert = (peakD < 1e-12);
    if inert, iD = 2; lbl{it} = 'no effect'; end

    k = numel(R_)+1;
    R_(k).name      = M_.exo_names{j};
    R_(k).peakD     = 100*peakD;                       % pp of GDP
    R_(k).hD        = iD - 2;                          % column 2 == h=0
    R_(k).lnQ_at    = 100*lnQ(iD);
    R_(k).div_at    = 100*lnQdiv(iD);
    R_(k).signD     = sign(D(iD));
    R_(k).peak_lnQ  = 100*peak_lnQ;
    R_(k).wedge_rel = 100*peakD/max(peak_lnQ, eps);    % wedge as % of the shock's own GVA effect
    R_(k).free_rel  = 100*peakD/max(peak_div, eps);    % the census FREE% metric, for cross-reference
    R_(k).dom       = lbl{it};
    R_(k).inert     = inert;
    R_(k).domv      = 100*terms(it);
    R_(k).resid     = resid;
end

[~, ord] = sort([R_.peakD], 'descend');

L = {};
L{end+1} = '================== DEMAND-vs-GVA WEDGE: ALL SHOCKS BY ABSOLUTE SIZE ==================';
L{end+1} = sprintf('timestamp=%s   au_pac.mod sha1=%s', datestr(now,31), mod_sha1);
L{end+1} = sprintf('dims: %d endo / %d exo / %d param   REGIME=0   horizon h=0..%d   shocks at 1 s.d.', ...
                   n, ne, np, H-2);
L{end+1} = '';
L{end+1} = 'D = ln_Q_div - ln_Q  =  (free bottom-up FINAL DEMAND)  -  (bottom-up SECTOR GVA), in pp of GDP.';
L{end+1} = 'NO theta_E and NO reconciliation line (cap_rec_E / sup_rec_E) in either term -- this is the';
L{end+1} = 'RAW accounting gap. iv_gap enters both aggregates identically and cancels.';
L{end+1} = '';
L{end+1} = 'COLUMNS';
L{end+1} = '  |D|pp    : max_h |D(h)| at 1 s.d., in pp of GDP.  *** THE SORT KEY ***';
L{end+1} = '  @h       : the horizon where that maximum falls.';
L{end+1} = '  GVA      : ln_Q at @h -- the value-added impact.';
L{end+1} = '  DEMAND   : ln_Q_div at @h -- the final-demand impact.  (DEMAND - GVA = +/-|D|pp)';
L{end+1} = '  W/GVA%   : |D|pp as % of the shock''s OWN peak |ln_Q| -- divides the shock size out.';
L{end+1} = '  FREE%    : the census metric (|D| over peak |ln_Q_div|), for cross-reference.';
L{end+1} = '  dominant : the largest single term of the exact attribution at @h, and its value.';
L{end+1} = '             A SUPPLY-SECTOR label (MINING/DWELLINGS/AGRIC VA) means output moved with no';
L{end+1} = '             demand counterpart. "demand" means final demand moved and no sector supplied it.';
L{end+1} = '';
L{end+1} = sprintf('%-16s %8s %5s %9s %9s %8s %8s  %-14s %9s', ...
                   'shock','|D|pp','@h','GVA','DEMAND','W/GVA%','FREE%','dominant','value');
L{end+1} = repmat('-',1,104);
for k = ord
    r = R_(k);
    L{end+1} = sprintf('%-16s %8.4f %5d %+9.4f %+9.4f %8.1f %8.1f  %-14s %+9.4f', ...
        r.name, r.peakD, r.hD, r.lnQ_at, r.div_at, r.wedge_rel, r.free_rel, r.dom, r.domv); %#ok<AGROW>
end

pk = [R_.peakD];
L{end+1} = repmat('-',1,104);
L{end+1} = sprintf('%d shocks with nonzero stderr, of %d declared.', numel(R_), ne);
L{end+1} = sprintf('|D|pp  total %.4f  mean %.4f  median %.4f  max %.4f', ...
                   sum(pk), mean(pk), median(pk), max(pk));
cum = cumsum(pk(ord)); tot = sum(pk);
n50 = find(cum >= 0.50*tot, 1); n80 = find(cum >= 0.80*tot, 1);
L{end+1} = sprintf('CONCENTRATION: the top %d shocks carry 50%% of the total wedge; the top %d carry 80%%.', n50, n80);
L{end+1} = sprintf('  -> the top %d are: %s', n50, strjoin({R_(ord(1:n50)).name}, ' '));
L{end+1} = '';
L{end+1} = sprintf('(%d of those move NOTHING at all despite a nonzero stderr -- excluded from the worklist below.)', sum([R_.inert]));
L{end+1} = '';
L{end+1} = 'BY DOMINANT TERM (count and summed |D|pp) -- this is the worklist:';
ud = unique({R_(~[R_.inert]).dom});
agg = zeros(1,numel(ud)); cnt = zeros(1,numel(ud));
for q = 1:numel(ud)
    sel = strcmp({R_.dom}, ud{q}) & ~[R_.inert];
    cnt(q) = sum(sel); agg(q) = sum(pk(sel));
end
[~, oq] = sort(agg, 'descend');
for q = oq
    L{end+1} = sprintf('   %-14s %3d shock(s)   summed |D| = %8.4f pp  (%4.1f%% of total)', ...
                       ud{q}, cnt(q), agg(q), 100*agg(q)/tot); %#ok<AGROW>
end
L{end+1} = '';
L{end+1} = sprintf('attribution reconstruction: max residual over all shocks = %.3e  [asserted < 1e-10]', ...
                   max([R_.resid]));
L{end+1} = '======================================================================================';

txt = strjoin(L,'\n');
rpt = fullfile(fileparts(mfilename('fullpath')), 'demand_va_wedge_table_report.txt');
fid = fopen(rpt,'w'); fprintf(fid,'%s\n',txt); fclose(fid);
fprintf('\n%s\n', txt);
fprintf('\ndemand_va_wedge_table PASSED. Report: %s\n', rpt);
