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
% Read-only w.r.t. the model. Self-locating report. CONCURRENCY: owns archive/au_pac/ and +au_pac/
% -- NEVER run concurrently with another gate/pin/diagnostic.
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "demand_va_wedge_table"
% Report: archive/diagnostics/demand_va_wedge_table_report.txt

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

    % ---- SHAPE of the wedge over the horizon ----------------------------------------
    % The peak alone cannot tell a one-quarter accounting blip from a permanent hole, and
    % that distinction decides whether a shock is worth structural work. eps_q peaks
    % highest of all 86 shocks and is ~zero at every h>=1; eps_nt peaked third and never
    % decayed. Ranked by peak they look comparable; they are not the same KIND of defect.
    absD   = abs(D);
    D0     = absD(2);                    % h = 0   (impact)
    Dpers  = max(absD(6:end));           % h >= 4  (what survives past the impact quarter)
    D200   = absD(end);                  % h = 200 (what never goes away)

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
    R_(k).D0        = 100*D0;
    R_(k).Dpers     = 100*Dpers;
    R_(k).D200      = 100*D200;
    if inert
        R_(k).shape = 'inert';
    elseif D200 > 0.25*peakD
        R_(k).shape = 'PERMANENT';
    elseif Dpers < 0.25*peakD
        R_(k).shape = 'SPIKE';
    else
        R_(k).shape = 'hump';
    end
end

% ---- THE SORT KEY IS THE PERSISTENT WEDGE, NOT THE PEAK (principal's ruling, 2026-08-06) ----
% Ranking on the peak put eps_q at #1 and eps_nmk at #4 -- 0.470pp, 17% of the table -- when
% both are ONE-QUARTER identity injections that are <=0.033 at every h>=4. That mis-directed
% the worklist: structural effort spent at the top of a peak-ranked list was largely spent on
% an accounting artefact with no expenditure counterpart, which Stage E already books in full.
%
% The ruling was to fix the WORKLIST rather than the model. Three options were rejected and it
% is worth recording why, because each looks reasonable:
%   - routing the IS residual to inventories (mirroring iv_ag / iv_m) asserts an expenditure
%     movement that nothing evidences: iv_ag and iv_m dispose of a MEASURED supply movement
%     with no demand door, whereas eps_q is white noise in a gap DEFINITION with no measured
%     supply behind it. It would close the metric without making the model truer;
%   - deleting the free IS residual outright is the ECB-BASE / FR-BDF alignment and is the
%     right long-run target, but the historical shock decomposition (register 1.-0.5) is the
%     evidence that would say whether the residual does real work or absorbs measurement
%     error in the gap definition, and it is BLOCKED. Delete-then-find-out is the wrong order;
%   - adding sup_rec_E to ln_Q_div was already ruled out: it zeroes the metric, changes no model.
%
% So: sort on Dpers (= the p4+ column, the largest |D| at any h>=4). Nothing is hidden -- the
% peak stays as its own column, and the SPIKE shocks are listed explicitly below with what
% they WOULD have ranked at, so the demotion is visible rather than silent.
[~, ord] = sort([R_.Dpers], 'descend');
[~, ord_peak] = sort([R_.peakD], 'descend');   % kept for the demotion audit only

% ======================= WHAT EACH SHOCK IS, AND WHERE IT ENTERS =======================
% Read off the .mod, never hand-transcribed, so this cannot drift from the model the way a
% maintained list would. Two things are extracted:
%   (1) the shocks-block trailing comment  -> what the shock IS;
%   (2) every equation whose RHS names it  -> where it ENTERS, and of what KIND.
%
% THE KIND IS THE POINT, and it is what the peak-ranked table could not show. A shock that
% enters a law of motion (own lag on the RHS) is an EQUATION shock: something behaves
% differently and the effect propagates at that equation's own persistence. A shock added
% to a contemporaneous DEFINITION -- no lag anywhere on the RHS -- is an IDENTITY shock: it
% displaces an accounting identity for exactly one quarter and nothing carries it forward,
% because nothing is behaving. eps_q is BOTH, at different sites: an AR innovation in the
% belief VAR and in yhat_nm, and an IDENT injection in yhat_nm_dem -- and it is the IDENT
% site that ln_Q reads, which is the whole of its 0.3160pp wedge.
%
% ⚠ KIND IS NOT SHAPE. An IDENT injection into a GAP dies in one quarter; an IDENT injection
% into a GROWTH RATE (eps_gprod -> dln_wdr) is cumulated and is PERMANENT. Equally, a SPIKE
% need not be IDENT: eps_DSR/eps_dep_inc enter AR equations and reach GDP only through a
% first-DIFFERENCE term in consumption. The two columns are independent evidence.
modtxt   = fileread('au_pac.mod');
modtxt   = regexprep(modtxt, '//[^\n]*', '');          % strip line comments FIRST
modtxt   = regexprep(modtxt, '@#[^\n]*', '');          % strip preprocessor directives
modtxt   = regexprep(modtxt, '\[[^\]\n]*\]', '');      % strip [blockname=...,name=...] tags
stmts    = strsplit(modtxt, ';');

shk_desc  = containers.Map('KeyType','char','ValueType','char');
shk_sites = containers.Map('KeyType','char','ValueType','any');
for j = 1:ne, shk_sites(M_.exo_names{j}) = {}; end

% (1) descriptions: the shocks-block trailing comments were stripped above, so re-read raw
raw = strsplit(fileread('au_pac.mod'), newline);
for i = 1:numel(raw)
    t = regexp(raw{i}, '^\s*var\s+(eps_\w+)\s*;\s*stderr\s+[^;]+;\s*//\s*(.*?)\s*$', 'tokens', 'once');
    if ~isempty(t), shk_desc(t{1}) = strtrim(t{2}); end
end

% (2) entry sites + kind
for s = 1:numel(stmts)
    st = stmts{s};
    if ~contains(st, '='), continue; end
    if ~contains(st, 'eps_'), continue; end
    eqpos = strfind(st, '=');
    lhs   = strtrim(st(1:eqpos(1)-1));
    rhs   = st(eqpos(1)+1:end);
    lhs   = regexprep(lhs, '\s+', '');
    % PAC/ECM hosts are written diff(X) = ...; the endogenous is X, not the literal LHS text.
    % Keep the original text for display (it tells the reader it is a difference equation) but
    % resolve and own-lag-test against the inner name.
    lhsdisp = lhs;
    tk = regexp(lhs, '^diff\((\w+)\)$', 'tokens', 'once');
    if ~isempty(tk), lhs = tk{1}; end
    if isempty(row(lhs)), continue; end                % not a declared endogenous -> not an equation
    if contains(rhs, [lhs '(-'])
        kind = 'AR   ';                                % own lag on the RHS: propagates
    elseif ~isempty(regexp(rhs, '\w\(\s*-', 'once'))
        kind = 'DYN  ';                                % lags of OTHER variables
    else
        kind = 'IDENT';                                % contemporaneous definition
    end
    for j = 1:ne
        nm = M_.exo_names{j};
        if ~isempty(regexp(rhs, ['(^|[^0-9A-Za-z_])' nm '([^0-9A-Za-z_]|$)'], 'once'))
            c = shk_sites(nm); c{end+1} = sprintf('%s %s', kind, lhsdisp); shk_sites(nm) = c; %#ok<AGROW>
        end
    end
end

% FALSIFIER: a shock that demonstrably moves the model MUST have been found entering an
% equation. If this fires, the parse above broke -- do not trust the sites column.
for k = 1:numel(R_)
    if ~R_(k).inert
        assert(~isempty(shk_sites(R_(k).name)), sprintf( ...
            ['demand_va_wedge_table: %s moves the model but no entry equation was parsed for it. ' ...
             'The .mod statement parse is broken -- fix it rather than trusting the sites column.'], ...
            R_(k).name));
    end
end

L = {};
L{end+1} = '============ DEMAND-vs-GVA WEDGE: ALL SHOCKS BY PERSISTENT WEDGE SIZE ============';
L{end+1} = sprintf('timestamp=%s   au_pac.mod sha1=%s', datestr(now,31), mod_sha1);
L{end+1} = sprintf('dims: %d endo / %d exo / %d param   REGIME=0   horizon h=0..%d   shocks at 1 s.d.', ...
                   n, ne, np, H-2);
L{end+1} = '';
L{end+1} = 'D = ln_Q_div - ln_Q  =  (free bottom-up FINAL DEMAND)  -  (bottom-up SECTOR GVA), in pp of GDP.';
L{end+1} = 'NO theta_E and NO reconciliation line (cap_rec_E / sup_rec_E) in either term -- this is the';
L{end+1} = 'RAW accounting gap. iv_gap enters both aggregates identically and cancels.';
L{end+1} = '';
L{end+1} = 'COLUMNS';
L{end+1} = '  |D|pp    : max_h |D(h)| at 1 s.d., in pp of GDP -- the PEAK. Reported, not ranked on.';
L{end+1} = '  @h       : the horizon where that maximum falls.';
L{end+1} = '  GVA      : ln_Q at @h -- the value-added impact.';
L{end+1} = '  DEMAND   : ln_Q_div at @h -- the final-demand impact.  (DEMAND - GVA = +/-|D|pp)';
L{end+1} = '  W/GVA%   : |D|pp as % of the shock''s OWN peak |ln_Q| -- divides the shock size out.';
L{end+1} = '  FREE%    : the census metric (|D| over peak |ln_Q_div|), for cross-reference.';
L{end+1} = '  dominant : the largest single term of the exact attribution at @h, and its value.';
L{end+1} = '             A SUPPLY-SECTOR label (MINING/DWELLINGS/AGRIC VA) means output moved with no';
L{end+1} = '             demand counterpart. "demand" means final demand moved and no sector supplied it.';
L{end+1} = '  @0       : |D| at impact.';
L{end+1} = '  p4+      : the largest |D| at any h>=4.  *** THE SORT KEY ***';
L{end+1} = '  @200     : |D| at h=200 -- what never goes away.';
L{end+1} = '  shape    : SPIKE     = p4+ < 25% of peak -- an impact blip that does not survive.';
L{end+1} = '             PERMANENT = @200 > 25% of peak -- a hole that never closes.';
L{end+1} = '             hump      = neither: a genuine but transitory medium-horizon wedge.';
L{end+1} = '';
L{end+1} = '⚠ THE SORT KEY IS p4+, NOT THE PEAK, AND THAT IS A RULING (2026-08-06) -- see the note';
L{end+1} = 'at the sort in demand_va_wedge_table.m for the three rejected alternatives. Ranking on';
L{end+1} = 'the peak cannot distinguish a one-quarter accounting blip from a permanent hole, and it';
L{end+1} = 'put two identity injections (eps_q, eps_nmk -- 17% of the table between them) at the head';
L{end+1} = 'of a worklist they do not belong at the head of. Nothing is hidden by the change: the peak';
L{end+1} = 'is still a column, and the DEMOTED block below names every shock the change moved and by';
L{end+1} = 'how much. The per-shock section gives the reason WHY in each case -- read off the .mod,';
L{end+1} = 'not maintained by hand.';
L{end+1} = '';
L{end+1} = sprintf('%-16s %8s %5s %9s %9s %8s %8s  %-14s %9s  %8s %8s %8s  %-9s', ...
                   'shock','|D|pp','@h','GVA','DEMAND','W/GVA%','FREE%','dominant','value', ...
                   '@0','p4+','@200','shape');
L{end+1} = repmat('-',1,146);
for k = ord
    r = R_(k);
    L{end+1} = sprintf('%-16s %8.4f %5d %+9.4f %+9.4f %8.1f %8.1f  %-14s %+9.4f  %8.4f %8.4f %8.4f  %-9s', ...
        r.name, r.peakD, r.hD, r.lnQ_at, r.div_at, r.wedge_rel, r.free_rel, r.dom, r.domv, ...
        r.D0, r.Dpers, r.D200, r.shape); %#ok<AGROW>
end

pk = [R_.peakD];    % peak         -- reported, and the historically-quoted total
ps = [R_.Dpers];    % persistent   -- THE SORT KEY
L{end+1} = repmat('-',1,104);
L{end+1} = sprintf('%d shocks with nonzero stderr, of %d declared.', numel(R_), ne);
L{end+1} = sprintf('PEAK       |D|pp  total %.4f  mean %.4f  median %.4f  max %.4f', ...
                   sum(pk), mean(pk), median(pk), max(pk));
L{end+1} = sprintf('PERSISTENT p4+    total %.4f  mean %.4f  median %.4f  max %.4f   <- ranked on this', ...
                   sum(ps), mean(ps), median(ps), max(ps));
L{end+1} = sprintf('  the gap between them, %.4f pp, is impact-only wedge: it exists for one quarter', sum(pk)-sum(ps));
L{end+1} = '  and no structural change can reach it, because nothing is behaving when it happens.';
cum = cumsum(ps(ord)); tot = sum(ps);
n50 = find(cum >= 0.50*tot, 1); n80 = find(cum >= 0.80*tot, 1);
L{end+1} = sprintf('CONCENTRATION: the top %d shocks carry 50%% of the PERSISTENT wedge; the top %d carry 80%%.', n50, n80);
L{end+1} = sprintf('  -> the top %d are: %s', n50, strjoin({R_(ord(1:n50)).name}, ' '));
L{end+1} = '';
L{end+1} = sprintf('(%d of those move NOTHING at all despite a nonzero stderr -- excluded from the worklist below.)', sum([R_.inert]));
L{end+1} = '';

% ---- DEMOTION AUDIT: make the ruling's effect visible instead of silent --------------
% A change of sort key that is not shown is indistinguishable from a change that hides a
% finding. Every shock whose rank moved by more than two places is named, with both keys.
L{end+1} = 'DEMOTED / PROMOTED by ranking on p4+ instead of the peak (rank moves > 2 places):';
rank_new = zeros(1,numel(R_)); rank_new(ord)      = 1:numel(R_);
rank_old = zeros(1,numel(R_)); rank_old(ord_peak) = 1:numel(R_);
mv = rank_new - rank_old;               % >0 = demoted (moved down the list)
[~, omv] = sort(abs(mv), 'descend');
nmv = 0;
for k = omv
    if abs(mv(k)) <= 2 || R_(k).inert, continue; end
    nmv = nmv + 1; if nmv > 10, break; end
    if mv(k) > 0, tag = 'DEMOTED '; else, tag = 'promoted'; end
    L{end+1} = sprintf('   %s %-16s #%d -> #%d   peak %.4f  p4+ %.4f  (%s)', ...
                       tag, R_(k).name, rank_old(k), rank_new(k), R_(k).peakD, R_(k).Dpers, R_(k).shape); %#ok<AGROW>
end
if nmv == 0, L{end+1} = '   (none -- the two keys agree to within two places everywhere)'; end
L{end+1} = '';

L{end+1} = 'BY DOMINANT TERM (count and summed PERSISTENT |D|pp) -- this is the worklist:';
ud = unique({R_(~[R_.inert]).dom});
agg = zeros(1,numel(ud)); cnt = zeros(1,numel(ud));
for q = 1:numel(ud)
    sel = strcmp({R_.dom}, ud{q}) & ~[R_.inert];
    cnt(q) = sum(sel); agg(q) = sum(ps(sel));
end
[~, oq] = sort(agg, 'descend');
for q = oq
    L{end+1} = sprintf('   %-14s %3d shock(s)   summed p4+ = %8.4f pp  (%4.1f%% of persistent total)', ...
                       ud{q}, cnt(q), agg(q), 100*agg(q)/tot); %#ok<AGROW>
end
L{end+1} = '';
L{end+1} = 'BY SHAPE -- both keys, because the contrast IS the finding:';
L{end+1} = '   (peak = what the shock does at its worst; p4+ = what survives to be worked on)';
us = {'PERMANENT','hump','SPIKE'};
for q = 1:numel(us)
    sel = strcmp({R_.shape}, us{q});
    if ~any(sel), continue; end
    nmz = {R_(sel).name}; [~,oz] = sort([R_(sel).Dpers],'descend'); nmz = nmz(oz);
    L{end+1} = sprintf('   %-10s %3d shock(s)   peak %8.4f pp (%4.1f%%)   p4+ %8.4f pp (%4.1f%%)', ...
                       us{q}, sum(sel), sum(pk(sel)), 100*sum(pk(sel))/sum(pk), ...
                       sum(ps(sel)), 100*sum(ps(sel))/tot); %#ok<AGROW>
    L{end+1} = sprintf('        %s', strjoin(nmz(1:min(8,numel(nmz))), ' ')); %#ok<AGROW>
end
L{end+1} = '';
L{end+1} = 'The SPIKE row is the point of the ruling: it is a large share of the PEAK total and a';
L{end+1} = 'negligible share of the PERSISTENT one. eps_q and eps_nmk are IS residuals injected into';
L{end+1} = 'contemporaneous gap DEFINITIONS (au_pac.mod yhat_nm_dem / yhat_nmk_dem), so they displace';
L{end+1} = 'the identity for exactly one quarter. Stage E already books the whole of it in ln_Q_E via';
L{end+1} = 'sup_rec_E. They remain OPEN and DISCLOSED on the raw metric; they are not worklist items.';
L{end+1} = '';
L{end+1} = '======================= WHAT EACH SHOCK IS, AND WHERE IT ENTERS =======================';
L{end+1} = 'Both columns are read off au_pac.mod at run time. "is" = the shocks-block comment.';
L{end+1} = '"enters" = every equation whose RHS names the shock, tagged by KIND:';
L{end+1} = '   AR    = the equation carries its own lag -> an EQUATION shock; it propagates.';
L{end+1} = '   DYN   = lags of other variables on the RHS, but not its own.';
L{end+1} = '   IDENT = NO lag anywhere on the RHS -- a contemporaneous DEFINITION, i.e. the shock is';
L{end+1} = '           added to an accounting identity rather than to anything that behaves.';
L{end+1} = '';
L{end+1} = '⚠ KIND AND SHAPE ARE TWO DIFFERENT DIAGNOSTICS -- do not collapse them. IDENT does not';
L{end+1} = 'imply SPIKE, and SPIKE does not imply IDENT. What an IDENT injection does depends on';
L{end+1} = 'WHAT IS BEING DEFINED: into a GAP or LEVEL (eps_q -> yhat_nm_dem) it displaces the';
L{end+1} = 'identity for exactly one quarter, because nothing carries it forward; into a GROWTH';
L{end+1} = 'RATE (eps_gprod -> dln_wdr) it is cumulated by that variable''s own level accumulator';
L{end+1} = 'and is PERMANENT. And a SPIKE can come from an AR site instead: eps_DSR and eps_dep_inc';
L{end+1} = 'enter AR equations but reach GDP only through a FIRST-DIFFERENCE term in consumption,';
L{end+1} = 'so the impulse lands once. Read the two columns together.';
L{end+1} = '⚠ the parse does not evaluate @#if branches, so a site listed here may belong to a';
L{end+1} = '  regime that is not compiled in this build; it over-reports rather than under-reports.';
L{end+1} = '';
for k = ord
    r = R_(k);
    if r.inert, continue; end
    if isKey(shk_desc, r.name), d = shk_desc(r.name); else, d = '(no shocks-block comment)'; end
    L{end+1} = sprintf('%-16s |D|=%7.4f  %-9s  %s', r.name, r.peakD, r.shape, d); %#ok<AGROW>
    st = shk_sites(r.name);
    for q = 1:numel(st)
        L{end+1} = sprintf('%16s   enters  %s', '', st{q}); %#ok<AGROW>
    end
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
