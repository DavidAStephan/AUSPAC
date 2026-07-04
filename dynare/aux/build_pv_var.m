% build_pv_var.m — compute VAR-based-expectation h-vectors for the 5 PV objects
% (full VAR baseline, Option A / ECB-MC-faithful). Forms each PV object as a frozen-h
% linear combination of the lagged esat_consumption belief-VAR state:
%   pv^VAR_t = weight * e_flow' * (I - beta*Phi)^{-1} * Phi * state(-1)
% where Phi is the production belief-VAR companion (same one the PAC blocks use).
% Output: pv_var_hvectors.txt with ready-to-paste Dynare expressions. One-off; deletable.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare aux_consumption.mod nograph nolog

% --- production belief-VAR matrices (Option A keeps these unchanged) ---
[A0, A0star, AR, B] = get_companion_matrix('esat_consumption', 'var');
names = M_.var.esat_consumption.list_of_variables_in_companion_var;
names = cellfun(@(x) strtrim(char(x)), names, 'UniformOutput', false);
k = numel(names);
if ndims(AR) == 3, AR1 = AR(:,:,1); else, AR1 = AR; end   % VAR(1) AR matrix
AR1 = AR1(1:k, 1:k);                                       % drop any constant augmentation
if isempty(A0), A0 = eye(k); end
A0 = A0(1:k, 1:k);
Phi = A0 \ AR1;                                            % reduced-form transition (A0=I expected)
fprintf('\nesat_consumption: %d vars, A0==I? %d, max|eig(Phi)|=%.4f\n', ...
    k, isequal(round(A0,8), eye(k)), max(abs(eig(Phi))));
if ~isempty(B), fprintf('VAR intercept max|B| = %.3e (expect ~0 for gap states)\n', max(abs(B(:)))); end
fprintf('belief-VAR variables (%d): %s\n', k, strjoin(names, ', '));

idx = @(nm) find(strcmp(names, nm), 1);

% --- discount factors + yhat_au weights (verbatim from au_pac.mod) ---
beta_c = 0.95; beta_w = 0.98; kappa_10 = 0.97; beta_uip = 0.92;
w_qn_m = 0.1180; w_qn_nm = 0.6043; w_qn_nmk = 0.1849; w_qn_dw = 0.0928;

% Anchors (near-unit-root level states) are forecast OUT of the GAP PV and passed
% through 1:1, so each pv object's SS matches its jumper (pv_i->i_ss, gaps->0).
anchors = {'ibar','pibar_au','pibar_us'};
ai = cellfun(idx, anchors);

% --- per-object: name, discount, weight, GAP flow selector, explicit anchor passthrough ---
sel = @(pairs) build_sel(pairs, idx, k);
objs = {
 'pv_yh',       beta_c,   (1-beta_c),  sel({'yh_ratio_hat',1}), '';   % D1 (2026-06-23): FR-BDF permanent income discounts the DISPOSABLE-INCOME gap (yH-ybar), not the output gap. yh_ratio_hat = AUSPAC's income-to-output ratio gap = the exact analog of wp736 eq 60 PV(yH-ybar). Aggregate income (FR-BDF fn 45 rejects decomposed wage/transfer/property propensities). yh_ratio_hat is a companion member but NOT belief-shadowed -> the literal references the realized yh_ratio_hat(-1) (build_sel else-branch), consistent with the documented c_hat realized-vs-belief seam (au_pac.mod ~1850). check_belief_sync re-generates identically.
 'pv_u_gap',    beta_w,   (1-beta_w),  sel({'u_gap',1}),                          '';
 'pv_i',        kappa_10, (1-kappa_10),sel({'i_gap',1}),                          'ibar';   % long rate: anchor passes 1:1
 'pv_i_uip',    beta_uip, (1-beta_uip),         sel({'i_gap',1}),                          '';       % weight 1
 'pv_r_lh_gap', beta_c,   (1-beta_c),  sel({'i_gap',1; 'pi_au_gap',-1}),          '';       % Option A: real POLICY-rate gap
};

% SS state: gaps=0, anchors at SS (only needed to confirm SS; gaps drop out)
fid = fopen('pv_var_hvectors.txt','w');
fprintf(fid, 'VAR-based-expectation h-vectors for the 5 PV objects (full VAR baseline, Option A / ECB-MC-faithful).\n');
fprintf(fid, 'pv^VAR_t = weight*e_gapflow''*(I-beta*Phi)^{-1}*Phi*state(-1) [+ anchor(-1)], esat_consumption companion.\n');
fprintf(fid, 'Anchors (ibar,pibar) forecast out of the gap PV and passed 1:1 so SS matches the jumper (pv_i->i_ss,\n');
fprintf(fid, 'others->0). Spread/term-premium fixed (ECB-MC/FR-BDF). Companion = synced belief vintage (lambda_i=0.1, psi_qm=0,\nproduction PAC speeds); piQ/pi_m emitted in DEVIATION form so the pasted literals are SS-exact (audit H1).\n\n');
for o = 1:size(objs,1)
    nm = objs{o,1}; beta = objs{o,2}; wt = objs{o,3}; e_flow = objs{o,4}; anch = objs{o,5};
    h = wt * (e_flow' / (eye(k) - beta*Phi)) * Phi;     % 1 x k row
    extra = '';
    if strcmp(nm, 'pv_i_uip')
        % AUDIT M1 (2026-06-11): UIP rate DIFFERENTIAL — subtract the PV of the US rate gap
        % (ECB-(RE)BASE Eq 10 i = i^F + E dS; FR-BDF eq 94 uses PV(i)-PV(i*)). The US gap flow is
        % i_us_t - ibar_us_t = alpha_i_us*pi_us_gap(t-1) + beta_i_us*yhat_us(t-1) + eps_i_us
        % (no own persistence, au_pac.mod). Decompose PV_us = (realized current gap, the eps_i_us
        % surprise has no expected future) + Sum_{j>=1} beta^j E[us_{t+j}|z(-1)]
        %                                  = (i_us - ibar_us) + e_us'[(I-beta*Phi)^{-1} - I] z(-1).
        % Domestic leg unchanged (US block is exogenous to domestic states -> the monetary-shock
        % s_gap IRF is bit-identical; alpha_s_uip=0.15 stays calibrated to the domestic loading).
        % BC6/PV3 audit (2026-06-21): MUST equal au_pac.mod's i_us policy block (alpha_i_us, beta_i_us @ :3737-3738).
        % Hardcoded here (this aux model has no US policy block). If they change in au_pac.mod, regenerating the
        % h-vectors will silently shift pv_i_uip's US leg -> check_belief_sync.m byte-diffs the committed literal and
        % FAILS, surfacing the desync. Keep these two lines in sync by hand.
        alpha_i_us = 0.5; beta_i_us = 0.5;              % verbatim from au_pac.mod policy block (:3737-3738)
        e_us = zeros(k,1);
        e_us(idx('pi_us_gap')) = alpha_i_us;
        e_us(idx('yhat_us'))   = beta_i_us;
        h_us = wt * (e_us' * ((eye(k) - beta*Phi) \ eye(k) - eye(k)));   % j>=1 expected US leg
        h = h - h_us;
        extra = sprintf('%+0.12f*(i_us-ibar_us) ', -wt);                 % realized current US gap
    end
    h(ai) = 0;                                          % zero anchor loadings (forecast out)
    if ~isempty(anch), h(idx(anch)) = h(idx(anch)) + 1; end   % pass anchor through 1:1
    % paste-ready translation (audit H1 2026-06-10):
    %  - gap states with a shadow belief law in au_pac.mod -> b_* names;
    %  - states with NONZERO SS (piQ, pi_m: SS = pi_ss_au) -> DEVIATION form, so the
    %    pasted literal is exact at SS (the old raw-level paste leaked <= 5.8e-4 into
    %    the static residuals).
    shadow = containers.Map( ...
        {'g_gap','s_gap','s_gap_lag','yhat_nm','q_m_gap','yhat_nmk_gap','yhat_dw_gap','i_gap','i_gap_lag','pi_au_gap','u_gap','yhat_us'}, ...
        {'b_g_gap','b_s_gap','b_s_gap_lag','b_yhat_nm','b_q_m_gap','b_yhat_nmk_gap','b_yhat_dw_gap','b_i_gap','b_i_gap_lag','b_pi_au_gap','b_u_gap','b_yhat_us'});   % E4: g_gap -> b_g_gap; F5 2026-07-04: s_gap/s_gap_lag -> INSULATED b_ shadows (realized s_gap in pv_i_uip would re-open the i_gap->pv->s_gap resonance the insulation kills)
    devss = containers.Map({'piQ','pi_m'}, {'pi_ss_au','pi_ss_au'});
    terms = {};
    for j = 1:k
        if abs(h(j)) > 1e-12
            nmj = names{j};
            if isKey(shadow, nmj)
                terms{end+1} = sprintf('%+0.12f*%s(-1)', h(j), shadow(nmj)); %#ok<AGROW>
            elseif isKey(devss, nmj)
                terms{end+1} = sprintf('%+0.12f*(%s(-1)-%s)', h(j), nmj, devss(nmj)); %#ok<AGROW>
            else
                terms{end+1} = sprintf('%+0.12f*%s(-1)', h(j), nmj); %#ok<AGROW>
            end
        end
    end
    expr = sprintf('%s = %s%s;', nm, extra, strjoin(terms, ' '));
    fprintf(fid, '// %s : beta=%.2f weight=%.4f anchor=%s  (%d terms)\n%s\n\n', nm, beta, wt, ternary(isempty(anch),'none',anch), numel(terms), expr);
    fprintf('  %-12s beta=%.2f wt=%.4f anchor=%-5s -> %d terms, ||h||=%.4f\n', nm, beta, wt, ternary(isempty(anch),'none',anch), numel(terms), norm(h));
end
fclose(fid);
fprintf('\nwrote dynare/aux/pv_var_hvectors.txt\n');

function r = ternary(c,a,b), if c, r=a; else, r=b; end, end

function s = build_sel(pairs, idx, k)
    s = zeros(k,1);
    for r = 1:size(pairs,1)
        i = idx(pairs{r,1});
        if isempty(i), error('flow variable not in companion: %s', pairs{r,1}); end
        s(i) = pairs{r,2};
    end
end
