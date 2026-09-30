% wedge_ec_attribution.m -- HOW MUCH OF THE DEMAND-vs-GVA WEDGE IS THE theta_dem DRAIN?
%
% ⚠⚠ READ THIS FIRST: AS A TRIAGE TOOL THIS TEST FAILED, AND THE FILE IS KEPT SO THAT THE NEXT
% PASS TEMPTED BY THE SAME IDEA MEETS THE MEASUREMENT INSTEAD OF RE-RUNNING IT.
%
% It was built (2026-08-06) to answer "how much of the 82% demand block is the disclosed
% theta_dem drain, and therefore out of scope". IT CANNOT ANSWER THAT, and the falsifier is
% inside its own output:
%
%       eps_nt   EC% =  84.9    <- Stage P ALREADY FIXED THIS ONE (wedge 0.1738 -> 0.0310, -82%)
%       eps_pcom EC% = 100.1    <- blocked, unfixed, the #1 item on the worklist
%
% A measure that scores a SOLVED case at 85 and an UNSOLVED one at 100 cannot separate them:
% the whole table spans ~30-110%, so a 15pp difference is not a threshold. The reason is
% structural and should have been foreseen -- the EC is the model's ONLY reconciliation channel,
% so BY CONSTRUCTION almost any demand-vs-GVA mismatch ends up expressed as accumulated EC.
% "The wedge IS the EC" is therefore a near-tautology, not a diagnosis. It does NOT mean
% "disclosed, nothing to fix": Stages M/N/O/P each fixed a wedge that was 100% EC-mediated
% beforehand, by giving the output an expenditure door so the EC no longer had to drain it.
% THE EC SHARE IS THE SYMPTOM, NOT THE DIAGNOSIS.
%
% The discriminator that does work was already in demand_va_wedge_table: the `dominant` column.
% A SUPPLY-SECTOR label (MINING/DWELLINGS/AGRIC VA) means output moved with no demand
% counterpart -- that is the missing-door signature, and it is what Stage P was aimed at.
%
% TWO THINGS THIS DOES DELIVER, which is why it is tracked rather than deleted:
%   (1) the RESIDUAL column -- the part of the wedge NOT mediated by the EC at all, 0.3908pp of
%       2.3258pp, and it is CONCENTRATED rather than spread: eps_w (EC% 31), eps_pQ_nm (42),
%       eps_ib_nm (49), eps_pib (50), eps_COE (60), eps_lev (61) are nominal/investment shocks
%       whose wedge the reconciliation is not even absorbing. That partition did not exist before.
%   (2) a clean NEGATIVE for the mining group: all three MINING-VA shocks are ~100% EC with a
%       summed residual of 0.0014pp, i.e. there is NO second defect hiding behind the missing
%       mining door. If the door is built, the whole 0.3193pp is addressable and nothing else
%       remains to chase afterwards. That is a real input to the iad ruling (register 1.-13).
%
% ------------------------------------------------------------------------------------------
% THE ORIGINAL QUESTION, kept because the arithmetic below is sound and reusable.
% After the 2026-08-06 re-ranking, the persistent wedge (demand_va_wedge_table, sorted on p4+)
% splits by dominant term as:
%
%       demand      67 shocks   1.9084 pp   82.1%      <- THIS BLOCK
%       MINING VA    3 shocks   0.3193 pp   13.7%
%       market VA    3 shocks   0.0851 pp    3.7%
%       non-mkt VA   2 shocks   0.0094 pp    0.4%
%
% "demand" means final demand moved and no sector supplied it. For eps_i that was measured to be
% ENTIRELY the disclosed theta_dem error correction (register 1.-8: 0.0719/0.2246 = 0.32, and
% 0.95^23 = 0.31 -- the wedge IS the EC). Nobody has measured whether that is true of the OTHER
% 66. If it is, the 82% is a disclosed property of the ECB-BASE reconciliation and not a defect
% list; if it is not, the part that is not is the real remaining worklist and it is currently
% invisible, averaged in with 60-odd shocks that are.
%
% ⚠⚠ THIS DOES NOT TOUCH theta_dem AND IS NOT A PROPOSAL TO. theta_dem = 0.05 is settled at
% register 1.-4 and is spectrum-load-bearing. This script changes no parameter, recompiles
% nothing twice, and runs no counterfactual. It is an ACCOUNTING decomposition of the wedge the
% live model already produces.
%
% THE DECOMPOSITION, and it is exact rather than approximate.
%   ln_Q reads the two demand-side gaps with coefficient 1 each:
%       ln_Q = ... + yhat_nm_dem + w_qn_nmk*ln_Q_nmk + ...      (au_pac.mod:2349)
%       w_qn_nmk*ln_Q_nmk = w_qn_nmk*ln_QN_nmk + yhat_nmk_dem   (:2294 rearranged)
%   and each gap accumulates its own EC withdrawal:
%       dln_Q_nm_dem  contains  -theta_dem     * yhat_nm_dem(-1)    (:2937)
%       dln_Q_nmk_dem contains  -theta_dem_nmk * yhat_nmk_dem(-1)   (:2970)
%       ln_Q_nm_dem   = ln_Q_nm_dem(-1)  + dln_Q_nm_dem             (:2939)
%       ln_Q_nmk_dem  = ln_Q_nmk_dem(-1) + dln_Q_nmk_dem            (:2972)
%   so the EC terms' cumulative contribution to ln_Q at horizon h is exactly
%       -theta_dem * SUM_{s<h} yhat_nm_dem(s)  -  theta_dem_nmk * SUM_{s<h} yhat_nmk_dem(s)
%   and since D = ln_Q_div - ln_Q, the EC contribution to D is that with the sign flipped.
%
% ⚠ WHAT THIS IS AND IS NOT. Summing the REALISED gap path means the cumsum already contains
% every feedback the EC set off, so D_EC is the exact total of the withdrawals actually made
% along the realised path. It is NOT the counterfactual "what would D be at theta_dem = 0" --
% that is a different object (it needs a re-solve, and the un-corrected demand aggregate is a
% free I(1) accumulator that may not even satisfy BK). The accounting statement is the one that
% answers the question here: OF THE WEDGE WE HAVE, how much IS the drain.
%
% Read-only w.r.t. the model. Self-locating report. CONCURRENCY: owns archive/au_pac/ and
% +au_pac/ -- NEVER run concurrently with another gate/pin/diagnostic.
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "wedge_ec_attribution"
% Report: archive/diagnostics/wedge_ec_attribution_report.txt

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;                                   % never grade a stale workspace
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr; np = M_.param_nbr;
P   = @(nm) M_.params(strcmp(M_.param_names,nm));
row = @(v) find(strcmp(M_.endo_names,v),1);

assert(isfield(oo_,'dr') && isfield(oo_.dr,'ghx') && ~isempty(oo_.dr.ghx) && all(isfinite(oo_.dr.ghx(:))), ...
       'wedge_ec_attribution: no finite decision rule in oo_.dr -- dynare did not solve');
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'wedge_ec_attribution');

dr = oo_.dr;
klag = dr.order_var(M_.nstatic + (1:M_.nspred));
T = zeros(n,n);  T(dr.order_var, klag) = dr.ghx;
R = zeros(n,ne); R(dr.order_var, :)    = dr.ghu;
stdv = sqrt(diag(M_.Sigma_e));

[sha_status, sha_out] = system('shasum -a 1 au_pac.mod');
if sha_status == 0, mod_sha1 = strtok(sha_out); else, mod_sha1 = 'UNKNOWN (shasum failed)'; end

H = 202;                                        % h = 0 .. 200 sits in columns 2 .. 202
th_m = P('theta_dem');  th_k = P('theta_dem_nmk');
w_qn_nm  = P('w_qn_nm');  w_qn_nmk = P('w_qn_nmk');
w_qn_m   = P('w_qn_m');   w_qn_dw  = P('w_qn_dw');   w_qn_ag = P('w_qn_ag');

A_ = struct('name',{},'Dpers',{},'hP',{},'ecP',{},'resP',{},'ecShare',{},'dom',{},'shape',{});

for j = 1:ne
    if stdv(j) == 0, continue; end
    Y = zeros(n,H); Y(:,2) = R(:,j)*stdv(j);
    for t = 3:H, Y(:,t) = T*Y(:,t-1); end
    gv = @(v) Y(row(v), :);

    lnQ    = gv('ln_Q');
    lnQdiv = gv('ln_Q_div');
    D      = lnQdiv - lnQ;

    g = gv('yhat_nm_dem');       % market demand-side gap
    k = gv('yhat_nmk_dem');      % non-market demand-side gap

    % LAGGED cumulative sum: the EC withdrawal at t reads the gap at t-1, so the contribution
    % standing in ln_Q at column c is the sum over columns 2..c-1. cumsum then shift by one.
    cg = [0, cumsum(g(1:end-1))];
    ck = [0, cumsum(k(1:end-1))];
    D_EC  = th_m*cg + th_k*ck;                  % EC contribution to D (sign: EC lowers ln_Q)
    D_RES = D - D_EC;                           % everything else

    % FALSIFIER on the construction rather than a print. At impact nothing has accumulated, so
    % the EC contribution must be exactly zero -- if the lag/shift were wrong it would not be.
    assert(abs(D_EC(2)) < 1e-14, sprintf(['wedge_ec_attribution: the EC contribution is nonzero ' ...
        'AT IMPACT for %s (%.3e). The cumulative sum is mis-lagged -- the EC term reads the gap ' ...
        'at t-1, so nothing can have accumulated at h=0.'], M_.exo_names{j}, D_EC(2)));

    % dominant attribution term, same construction as demand_va_wedge_table (kept in step so the
    % two reports can be read side by side; a divergence here would mean one of them drifted)
    ivg = gv('iv_gap'); ivag = gv('iv_ag'); ivm = gv('iv_m');
    MKT    = -(w_qn_nm*gv('ln_QN_nm') + g);
    NMK    = - w_qn_nmk*gv('ln_Q_nmk');
    MINING = - w_qn_m  *gv('ln_Q_m')  + ivm;
    DWELL  = - w_qn_dw *gv('ln_Q_dw');
    AGRIC  = - w_qn_ag *gv('ln_Q_ag') + ivag;
    DEM    = lnQdiv - ivg - ivag - ivm;
    resid  = max(abs(D - (DEM + MKT + NMK + MINING + DWELL + AGRIC)));
    assert(resid < 1e-10, sprintf(['wedge_ec_attribution: attribution does not reconstruct for ' ...
        '%s (resid %.3e). Same assert as demand_va_wedge_table -- a VA block or expenditure-only ' ...
        'leg was added and neither script was updated.'], M_.exo_names{j}, resid));

    absD = abs(D);
    peakD = max(absD);
    if peakD < 1e-12, continue; end             % inert: nothing to attribute

    % Evaluate at the PERSISTENT peak (the h>=4 maximum), because that is the horizon the
    % re-ranked worklist is built on. The impact quarter is deliberately not where this is read.
    [Dpers, ip] = max(absD(6:end)); ip = ip + 5;

    terms = [DEM(ip) MKT(ip) NMK(ip) MINING(ip) DWELL(ip) AGRIC(ip)];
    lbl   = {'demand','market VA','non-mkt VA','MINING VA','DWELLINGS VA','AGRIC VA'};
    [~, it] = max(abs(terms));

    if     abs(D(end))     > 0.25*peakD, shp = 'PERMANENT';
    elseif max(absD(6:end)) < 0.25*peakD, shp = 'SPIKE';
    else,                                 shp = 'hump';
    end

    q = numel(A_)+1;
    A_(q).name    = M_.exo_names{j};
    A_(q).Dpers   = 100*Dpers;
    A_(q).hP      = ip - 2;
    A_(q).ecP     = 100*abs(D_EC(ip));
    A_(q).resP    = 100*abs(D_RES(ip));
    % share of the wedge AT THAT HORIZON that is the accumulated EC withdrawal
    A_(q).ecShare = 100*D_EC(ip)/D(ip);
    A_(q).dom     = lbl{it};
    A_(q).shape   = shp;
end

[~, ord] = sort([A_.Dpers], 'descend');

% ================================== REPORT ==================================
L = {};
L{end+1} = '========== HOW MUCH OF THE DEMAND-vs-GVA WEDGE IS THE theta_dem DRAIN? ==========';
L{end+1} = sprintf('timestamp=%s   au_pac.mod sha1=%s', datestr(now,31), mod_sha1);
L{end+1} = sprintf('dims: %d endo / %d exo / %d param   REGIME=0   theta_dem=%.4f  theta_dem_nmk=%.4f', ...
                   n, ne, np, th_m, th_k);
L{end+1} = '';
L{end+1} = 'D = ln_Q_div - ln_Q, decomposed at each shock''s PERSISTENT peak (the h>=4 maximum,';
L{end+1} = 'which is the horizon demand_va_wedge_table now ranks on):';
L{end+1} = '';
L{end+1} = '    D  =  EC-DRAIN  +  RESIDUAL';
L{end+1} = '    EC-DRAIN = theta_dem*SUM_{s<h} yhat_nm_dem(s) + theta_dem_nmk*SUM_{s<h} yhat_nmk_dem(s)';
L{end+1} = '';
L{end+1} = '⚠ NO PARAMETER IS CHANGED AND NO COUNTERFACTUAL IS RUN. theta_dem is settled (register';
L{end+1} = '1.-4, spectrum-load-bearing) and is not in question here. Summing the REALISED gap path';
L{end+1} = 'means EC-DRAIN is the exact total of the withdrawals actually made -- it is NOT "what D';
L{end+1} = 'would be at theta_dem=0", which needs a re-solve the un-corrected aggregate may not';
L{end+1} = 'even admit. The question asked is: OF THE WEDGE WE HAVE, HOW MUCH IS THE DRAIN.';
L{end+1} = '';
L{end+1} = '⚠⚠ EC%% IS NOT A TRIAGE KEY AND MUST NOT BE READ AS ONE. eps_nt -- which Stage P ALREADY';
L{end+1} = 'FIXED, cutting its wedge 82%% -- scores 84.9, while the blocked eps_pcom scores 100.1. The';
L{end+1} = 'EC is the model''s only reconciliation channel, so almost ANY mismatch shows up as';
L{end+1} = 'accumulated EC; "the wedge IS the EC" is near-tautological, not a finding of';
L{end+1} = '"disclosed, nothing to fix". Stages M/N/O/P each fixed a wedge that was ~100%% EC-mediated';
L{end+1} = 'beforehand. THE EC SHARE IS THE SYMPTOM, NOT THE DIAGNOSIS. The discriminator is the';
L{end+1} = 'dominant column in demand_va_wedge_table: a SUPPLY-SECTOR label = output with no door.';
L{end+1} = '';
L{end+1} = 'What IS usable here is the RESIDUAL column -- wedge the reconciliation is not even';
L{end+1} = 'absorbing -- and the mining group''s near-zero residual, which says there is no SECOND';
L{end+1} = 'defect behind the missing mining door. Read RESIDUAL for size; ignore the share.';
L{end+1} = '';
L{end+1} = sprintf('%-16s %9s %5s %10s %10s %8s  %-13s %-9s', ...
                   'shock','p4+ pp','@h','EC-DRAIN','RESIDUAL','EC%','dominant','shape');
L{end+1} = repmat('-',1,92);
for q = ord
    a = A_(q);
    L{end+1} = sprintf('%-16s %9.4f %5d %10.4f %10.4f %8.1f  %-13s %-9s', ...
        a.name, a.Dpers, a.hP, a.ecP, a.resP, a.ecShare, a.dom, a.shape); %#ok<AGROW>
end

pers = [A_.Dpers]; ecv = [A_.ecP]; rev = [A_.resP];
L{end+1} = repmat('-',1,92);
L{end+1} = sprintf('%d shocks attributed (inert shocks skipped).', numel(A_));
L{end+1} = sprintf('SUMMED at the persistent peak:  p4+ %.4f pp   EC-DRAIN %.4f pp   RESIDUAL %.4f pp', ...
                   sum(pers), sum(ecv), sum(rev));
L{end+1} = sprintf('  -> %.1f%% of the persistent wedge is the accumulated theta_dem/theta_dem_nmk drain.', ...
                   100*sum(ecv)/sum(pers));
L{end+1} = '';
L{end+1} = 'BY DOMINANT TERM -- the 82%% "demand" block is the one this script exists to test:';
ud = unique({A_.dom});
tp = zeros(1,numel(ud)); te = zeros(1,numel(ud)); tr = zeros(1,numel(ud)); cn = zeros(1,numel(ud));
for q = 1:numel(ud)
    sel = strcmp({A_.dom}, ud{q});
    cn(q) = sum(sel); tp(q) = sum(pers(sel)); te(q) = sum(ecv(sel)); tr(q) = sum(rev(sel));
end
[~, oq] = sort(tp, 'descend');
for q = oq
    L{end+1} = sprintf('   %-14s %3d shock(s)   p4+ %8.4f   EC %8.4f (%5.1f%%)   RESIDUAL %8.4f', ...
                       ud{q}, cn(q), tp(q), te(q), 100*te(q)/max(tp(q),eps), tr(q)); %#ok<AGROW>
end
L{end+1} = '';
L{end+1} = 'THE RESIDUAL WORKLIST -- shocks with the largest NON-EC wedge, which is what is left';
L{end+1} = 'to work on once the disclosed drain is accounted for:';
[~, orr] = sort(rev, 'descend');
for q = orr(1:min(15,numel(orr)))
    a = A_(q);
    L{end+1} = sprintf('   %-16s RESIDUAL %8.4f pp   (of p4+ %7.4f, EC%% %6.1f)  %-13s %s', ...
                       a.name, a.resP, a.Dpers, a.ecShare, a.dom, a.shape); %#ok<AGROW>
end

outfile = fullfile(fileparts(mfilename('fullpath')), 'wedge_ec_attribution_report.txt');
fid = fopen(outfile,'w');
for i = 1:numel(L), fprintf(fid, '%s\n', L{i}); end
fclose(fid);
for i = 1:numel(L), fprintf('%s\n', L{i}); end
fprintf('\nwedge_ec_attribution PASSED. Report: %s\n', outfile);
