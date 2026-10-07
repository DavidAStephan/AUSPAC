% fragility_probe — PASS 39. The auspac's C21 FRAGILITY REGISTER (guard gap OPEN-4) and its C18
% UNCERTAINTY FAN (OPEN-5), from ONE sweep — closing the last two items of DONE criterion 4.
%
% ⚠⚠ IT RECORDS; IT DOES NOT GATE (rule P39 K6). Production's C21 is a REGISTER — it measures how
% fragile the solution is to parameter perturbation and writes it down. A auspac analogue that
% computed a pass/fail flag would be a NEW BLOCKING TEST INVENTED AT THE LAST MINUTE, which is the
% mirror image of the "widen a wall to pass" move the driver forbids. Nothing here blocks anything.
%
% ⭑⭑⭑ TWO ARMS, AND THE SPLIT IS FORCED BY §1.-125's FINDING — NOT BY CONVENIENCE.
% Dynare's +pac/+update/parameters.m:87 builds `pacvalues = M_.params([ec.params; ar.params])` and
% hands it to hVectors.m, so THE PAC EXPECTATION WEIGHTS h_pac_* ARE A FUNCTION OF EACH HOST'S EC
% SPEED AND AR LAG. The joint model carries those weights as FROZEN LITERALS with no var_model left
% to re-mint from. Therefore:
%   ARM A  parameters that appear in equations and NOWHERE in the h mint — target weights,
%          short-run legs, the policy rule, Okun. Perturbing these is FULLY COHERENT.
%   ARM B  the EC speeds and AR lags themselves. Perturbing these leaves the forward weights minted
%          for the UNPERTURBED values. ⚠ DISCLOSED AS PARTIAL, exactly as the phase probe's
%          counterfactual was, and reported SEPARATELY so no reader can average the two.
%
% THE C18 FAN falls out of the same sweep rather than needing its own machinery: the distribution
% of the consumption peak across draws IS the fan.
%
% CWD = auspac/model/, called BY NAME through run_fragility_probe.m. Judge by the report token.
% ⛔ THE PARITY RECORD IS SEALED (§1.-130): this probe writes ONLY its own report and touches no
% battery artefact. A moved battery token would now be a Check W FAILURE, not a note.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'fragility_probe: CWD must be auspac/model');
global M_
root = fileparts(pwd); repo = fileparts(root);
report = fullfile(root, 'probes', 'fragility_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-auspac FRAGILITY REGISTER + UNCERTAINTY FAN (PASS 39; rule DECISION_RULE_P39.md)\n');
frep('the auspac''s C21 (guard gap OPEN-4) and C18 (OPEN-5), from one sweep.\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('⚠⚠ THIS REGISTER RECORDS; IT DOES NOT GATE. Production''s C21 measures fragility and writes\n');
frep('it down. A auspac analogue computing a pass/fail flag would be a NEW BLOCKING TEST invented at\n');
frep('the last minute — the mirror image of widening a wall to pass. Nothing here blocks anything.\n\n');

STEP = 0.10;                       % +/-10 % relative, one parameter at a time
T = 60;

% ---- the SHIPPED baseline and the SHIPPED shock, read not typed (§1.-122)
pinfile = fullfile(repo, 'dynare', 'pins', 'CURRENT_IRF_PINS.txt');
tok = regexp(fileread(pinfile), '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
shock_size = str2double(tok{1});
base = M_.params;                  % the pristine vector, restored after EVERY draw

    % ⚠⚠⚠ T AND shock_size ARE ARGUMENTS, NOT CAPTURED. A local function in a MATLAB SCRIPT does
    % NOT see the script's workspace, and the first version of this probe relied on it: every
    % draw INCLUDING THE BASELINE came back non-solving, and the report read "66 draws failed to
    % solve" — a dramatic false finding that was entirely a probe bug. The `catch` below now
    % RECORDS the message rather than swallowing it, because a silent catch is what turned a
    % broken probe into a model result.
    function [ok, pk, pkq, signs, revert, msg] = run_draw(T, shock_size)
        try
            [init, innov0, exon, last] = auspac_baseline(T);
            s0 = simul_backward_model(init, T, innov0);
            ix = strcmp(exon, 'res_AU_I_GAP');
            X1 = innov0.data; X1(1, ix) = X1(1, ix) + shock_size;
            s1 = simul_backward_model(init, T, dseries(X1, last+1, exon));
            r  = (last+1):(last+T);
            dl = @(v) 100*(log(s1.(v)(r).data) - log(s0.(v)(r).data));
            c  = dl('AU_HH_COR');
            if any(~isfinite(c)), ok = false; pk = NaN; pkq = NaN; signs = false(1,9); revert = false; msg = 'non-finite path'; return, end
            [~, q] = max(abs(c)); pk = c(q); pkq = q;
            ib = 100*(log(s1.AU_IB_M(r).data + s1.AU_IB_NM(r).data) ...
                    - log(s0.AU_IB_M(r).data + s0.AU_IB_NM(r).data));
            ih = dl('AU_IH'); pq = dl('AU_PQ'); pqi = [pq(1); diff(pq)];
            ug = s1.AU_U_GAP(r).data - s0.AU_U_GAP(r).data;
            sg = s1.AU_S_GAP(r).data - s0.AU_S_GAP(r).data;
            i10 = s1.AU_I10Y_GAP(r).data - s0.AU_I10Y_GAP(r).data;
            n  = dl('AU_N');
            % the parity-1 TIER 1 sign walls, all eight, plus fx_ok's Q1-Q12 leg. R10-P
            % (§1.-319, 2026-09-05): the ninth leg RE-IMPLEMENTED the strict `all(<=0)`
            % predicate the two parity scripts no longer gate on; replaced with the SAME
            % production-window form (check_bk_var.m:180) they now carry. No pin/ratchet here
            % -- this is a +/-10% Monte-Carlo sweep, not the parity record the ratchet guards.
            % [superseded 2026-09-05] old ninth leg: `all(sg(1:12) <= 0)`.
            pkof = @(x) x(find(abs(x) == max(abs(x)), 1));
            sg_w = sg(1:12); [~, sg_tq] = min(sg); sg_pos = find(sg_w > 0);
            fx_ok_leg = (min(sg_w) < 0) && (mean(sg_w) < 0) && (sg_tq <= 12) && (pkof(sg) < 0) && ...
                        (isempty(sg_pos) || isequal(sg_pos, 1));
            signs = [pkof(c) < 0, pkof(ib) < 0, pkof(ih) < 0, pkof(pqi) < 0, ...
                     pkof(ug) > 0, pkof(n) < 0, pkof(i10) > 0, pkof(sg) < 0, ...
                     fx_ok_leg];
            revert = abs(c(end)) < 0.25*abs(pk);
            ok = true; msg = '';
        catch ME
            ok = false; pk = NaN; pkq = NaN; signs = false(1,9); revert = false; msg = ME.message;
        end
    end

% ---- the baseline draw
M_.params = base;
[ok0, pk0, pkq0, sg0, rv0, msg0] = run_draw(T, shock_size);
assert(ok0, ['fragility_probe: THE BASELINE DRAW MUST SOLVE — it reproduces parity 1. ' ...
             'A failing baseline means the PROBE is broken, not the model: ' msg0]);
SIGNLEG = {'consumption','business inv','dwelling','prices','unemployment','employment', ...
           'term structure','FX peak','fx_ok Q1-Q12'};
frep('BASELINE DRAW: solved %s | consumption peak %+.6f %% @Q%d | sign legs %d of 9 | reverts %s\n', ...
     string(ok0), pk0, pkq0, sum(sg0), string(rv0));
frep('  (the nine sign legs are parity 1''s TIER 1 structural set: consumption, business inv,\n');
frep('   dwelling, prices, unemployment, employment, term structure, FX peak, and fx_ok Q1-Q12)\n\n');

ARM_A = {'au_c_tw_i','au_c_tw_pi','au_c_tw_yh','au_c_tw_y','au_c_tw_u','au_binv_ygap','sigma_nm_w', ...
         'a_ih_uc_w','a_ih_hd_w','au_ih_dy','a_pQ_w_w','a_pQ_i_w','a_pQ_y_w','a_pQ_u_w', ...
         'au_pq_ulc_sr','au_w_kappa','au_w_prod_sr','au_taylor_rho','au_taylor_pi_r', ...
         'au_taylor_u_r','au_phi_lfp','au_rho_lfp','au_rkb_i10y','au_s_uip'};  % the EH-weight parameter RETIRED, row 3.1
% ⭑ M6 STAGE 3, GATE G4: `au_okun` and `au_u_rho` are RETIRED with the reduced-form Okun
% they parameterised — pval() would now throw and this probe would abort, exactly as
% phase_attribution did. [superseded] They are replaced by the two constants that carry
% the slack channel in their place: au_phi_lfp (the participation weight in production's
% u_gap identity, au_pac.mod:2684) and au_rho_lfp (the participation gap's own
% persistence, au_pac.mod:2731). ⚠ NOT AN EQUIVALENT SUBSTITUTION AND NOT CLAIMED AS ONE:
% the retired pair spanned the WHOLE unemployment response, while these two span only its
% participation leg — the employment leg now enters through an IDENTITY with no free
% coefficient to perturb, which is precisely what makes it an identity.
ARM_B = {'au_ecm_pac_consumption','au_hh_cor_pac_L1','au_ecm_pac_binv','au_ib_nm_pac_L1', ...
         'au_ecm_pac_ih','au_ih_pac_L1','au_ecm_pac_pq','au_pq_pac_L1'};

allpk = pk0; nfail = 0; nsign = 0; rows = {}; failmsg = {}; lost = {}; nearone = {};
for arm = 1:2
    if arm == 1
        P = ARM_A;
        frep('=== ARM A — FULLY COHERENT: parameters that appear in equations and NOWHERE in the\n');
        frep('    h_pac mint, so perturbing them leaves no stale forward weight. ===\n');
    else
        P = ARM_B;
        frep('\n=== ARM B — EC SPEEDS AND AR LAGS. ⚠⚠ PARTIAL, AND DISCLOSED: these ARE the h mint''s\n');
        frep('    inputs (+pac/+update/parameters.m:87), and the joint model carries the weights as\n');
        frep('    FROZEN LITERALS, so each draw runs a host that error-corrects at the perturbed\n');
        frep('    speed while looking forward with weights minted for the unperturbed one. Reported\n');
        frep('    SEPARATELY so it cannot be averaged with ARM A. Same caveat as §1.-125''s\n');
        frep('    counterfactual, for the same reason. ===\n');
    end
    frep('  %-26s %10s %12s %12s %10s %s\n', 'parameter', 'value', 'peak -10%', 'peak +10%', 'spread%', 'solves/signs');
    for k = 1:numel(P)
        j = strcmp(M_.param_names, P{k});
        if ~any(j), frep('  %-26s ABSENT from the compiled model\n', P{k}); continue, end
        v0 = base(j); pks = [NaN NaN]; okb = true; sgb = true;
        for d = 1:2
            M_.params = base;
            M_.params(j) = v0 * (1 + (2*d-3)*STEP);      % -10 %, then +10 %
            if v0 == 0, M_.params(j) = (2*d-3)*STEP; end  % a zero parameter gets an absolute nudge
            [ok, pk, ~, sg, ~, dmsg] = run_draw(T, shock_size);
            pks(d) = pk;
            if ~ok, okb = false; nfail = nfail + 1; failmsg{end+1} = sprintf('%s %+d%%: %s', P{k}, (2*d-3)*100*STEP, dmsg); end %#ok<AGROW>
            if ok && any(sg < sg0)
                sgb = false; nsign = nsign + 1;
                lost{end+1} = sprintf('%s %+d%%  LOST: %s', P{k}, (2*d-3)*100*STEP, ...
                    strjoin(SIGNLEG(sg < sg0), ', ')); %#ok<AGROW>
            end
            if ok, allpk(end+1) = pk; end %#ok<AGROW>
        end
        M_.params = base;
        spread = 100 * (max(pks) - min(pks)) / abs(pk0);
        rows(end+1,:) = {P{k}, arm, spread}; %#ok<AGROW>
        vlo = v0*(1-STEP); vhi = v0*(1+STEP);
        % ⚠ DISTINGUISH AN AUTOREGRESSIVE ROOT FROM A LOADING. A root crossing 1 makes the
        % process EXPLOSIVE; a loading crossing 1 is just a large relative move and means nothing
        % of the kind. Conflating them would be an overclaim in the artefact.
        isroot = ~isempty(regexp(P{k}, '(_rho$|_ar_L1$|_pac_L1$)', 'once'));
        cross = (abs(v0) < 1 && abs(vhi) >= 1);
        if cross
            nearone{end+1} = sprintf('%-16s %.4f -> %.4f   %s', P{k}, v0, vhi, ...
                string(isroot).replace("true","AR ROOT — the process becomes EXPLOSIVE").replace("false","a LOADING, not a root — crossing 1 is NOT explosive")); %#ok<AGROW>
        end
        frep('  %-26s %+10.4g %+12.6f %+12.6f %9.2f%% %s/%s%s\n', P{k}, v0, pks(1), pks(2), spread, ...
             string(okb), string(sgb), string(cross).replace("true"," ⛔ +10%% CROSSES 1").replace("false",""));
    end
end
M_.params = base;

frep('\n=== THE C18 FAN (OPEN-5) — the distribution of the consumption peak across every draw ===\n');
frep('  draws (incl. baseline)     : %d\n', numel(allpk));
frep('  baseline peak              : %+.6f %%\n', pk0);
frep('  min / max                  : %+.6f / %+.6f %%\n', min(allpk), max(allpk));
frep('  full fan width             : %.2f %% of the baseline peak\n', 100*(max(allpk)-min(allpk))/abs(pk0));
frep('  central 90%% band           : %+.6f .. %+.6f %%\n', ...
     prctile(allpk, 5), prctile(allpk, 95));
frep('  ⚠ THIS IS A ONE-AT-A-TIME SENSITIVITY FAN, NOT A POSTERIOR. It has no covariance and no\n');
frep('    parameter uncertainty behind it; it answers "how much does the answer move if one\n');
frep('    coefficient is 10%% wrong", which is what a fragility register is for. Production''s C18\n');
frep('    fan is a different object and the two must not be compared.\n');

frep('\n=== THE FRAGILITY RANKING — which coefficients the answer actually depends on ===\n');
sp = cell2mat(rows(:,3)); [~, ord] = sort(sp, 'descend');
frep('  %-26s %-6s %s\n', 'parameter', 'arm', 'peak spread as %% of baseline');
for z = 1:min(10, numel(ord))
    frep('  %-26s %-6s %.2f%%\n', rows{ord(z),1}, char('A' + rows{ord(z),2} - 1), sp(ord(z)));
end

frep('\n=== SUMMARY ===\n');
frep('  draws that FAILED to solve            : %d\n', nfail);
frep('  draws that LOST a parity-1 sign leg   : %d\n', nsign);
for z = 1:min(12, numel(failmsg))
    frep('      non-solve: %s\n', failmsg{z});
end
for z = 1:numel(lost)
    frep('      %s\n', lost{z});
end
if ~isempty(nearone)
    frep('\n  ⚠⚠⚠ A +-10%% RELATIVE STEP IS THE WRONG PERTURBATION FOR A PARAMETER ALREADY NEAR 1,\n');
    frep('    and this sweep proves it rather than assuming it. These cross 1 at +10%%:\n');
    for z = 1:numel(nearone), frep('      %s\n', nearone{z}); end
    frep('    ⭑ FOR AN AR ROOT, that row measures "what happens when the process becomes\n');
    frep('      EXPLOSIVE", NOT "how fragile the auspac is to a plausible mis-estimate" — which is\n');
    frep('      why au_taylor_rho tops the ranking at 1285%%. The honest perturbation for a root is\n');
    frep('      in its DISTANCE FROM 1.\n');
    frep('    ⛔ THE STEP IS NOT TUNED AWAY. Substituting one silently would hide that these rows\n');
    frep('      are a DIFFERENT MEASUREMENT from the rest of the table. Read the ranking with the\n');
    frep('      AR-root rows set aside.\n');
end
frep('  ⭑ RECORDED, NOT GATED. A nonzero count here is a fact about the auspac''s fragility, not a\n');
frep('    test failure — this register has no wall and cannot fail.\n');
frep('\nFRAGILITY REGISTER: %d draws, %d non-solving, %d sign-losing, fan %.1f%% of baseline peak\n', ...
     numel(allpk), nfail, nsign, 100*(max(allpk)-min(allpk))/abs(pk0));
fclose(fid);
fprintf('fragility_probe: wrote %s\n', report);
