% p4b3_pv_u_gap_probe -- STAGE_SPEC_4A_B3_PV_U_GAP.md (research/model_build/dd_twin_port/ecb_ladder_2026-09-02/)
% Sec0b PROBE P4B3, Sec3 "Probe P4B3" controls PC0-PC6, Sec4, Sec5 item 1. Read-only: MEASURES
% on the SHIPPED model (mod_sha1 6d584195df63, no edit) the 13-omitted-term contribution to
% production's pv_u_gap literal against the ONE term AUSPAC already carries
% (au_w_slack*AU_U_GAP(-1), wages.mod:164), on AUSPAC's own IRF paths. Never edits blocks/,
% parity/, model/, any pin, or the dbase.
%
% TEMPLATE: auspac/probes/cq16_sgap_legs_probe.m (AUSPAC-side idiom that works). Runner path
% order = run_shock_battery.m's; dynare_config; cd auspac/model; dynare('consumption_joint',
% 'stochastic','nopreprocessoroutput','notime'); solver triple re-asserted after compile; C0
% dbase pre-flight; auspac_baseline(200); shock_defs('equivalence'); equivalence_battery.m:110-155
% step-down + iterated normalisation (cq_run_norm_arm, transcribed below); run1/run0 differenced
% separately; derived floors; every coefficient via pval; csv/report rows read with split/[^\n]*.
%
% CWD CONTRACT: a SCRIPT, matching shock_battery.m's own contract exactly -- runs with
% CWD = auspac/model/ and M_/oo_/options_ ALREADY COMPILED by the runner (run_p4b3_probe.m),
% called BY NAME, never via run(). Re-asserts auspac_baseline.m:70-72's solver triple immediately
% after the runner's compile. Local functions follow all executable statements.
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('auspac/probes/run_p4b3_probe.m')"

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), ...
    'p4b3_pv_u_gap_probe: CWD must be auspac/model (run via run_p4b3_probe.m)');
root = fileparts(pwd);                                 % auspac/
repo = fileparts(root);                                % repo root
reportPath = fullfile(root, 'probes', 'p4b3_pv_u_gap_report.txt');

global M_ options_ %#ok<TLEV>
p4Stamp = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
p4fid = fopen(reportPath, 'w');
p4rep = @(varargin) fprintf(p4fid, varargin{:}) + fprintf(varargin{:});
p4rep('P4B3 PV_U_GAP PROBE -- STAGE_SPEC_4A_B3_PV_U_GAP.md Sec0b/Sec3 (run stamp %s)\n\n', p4Stamp);

options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;   % re-assert solver triple
p4rep('auspac recompiled OK (by the runner): endo %d | exo %d | param %d\n\n', ...
    M_.endo_nbr, M_.exo_nbr, numel(M_.param_names));

allctrl = true; failNote = '';
QS = [1 4 8 12 16 17 20 26];
liveVerdict = false; liveNote = '';

% ---- PC6 SCOPE snapshot BEFORE any work (scoped to archive/ and auspac/model, per spec: two
% parity files of row 4a-B8 are legitimately dirty elsewhere in auspac right now) ----
[stG0, gitBefore] = system(sprintf('cd %s && git status --short auspac/model', repo));
[st0hash, hashBefore] = system(sprintf('cd %s && git hash-object auspac/model/consumption_joint.mod', repo));
hashBefore = strtrim(hashBefore);

addpath(fullfile(root, 'parity'));

REGR13 = {'AU_G_GAP', 'AU_S_GAP', 'AU_S_GAP_LAG', 'AU_YHAT_NM', 'AU_QM_GAP', 'AU_YHAT_NMK_GAP', ...
          'AU_YHAT_DW_GAP', 'AU_I_GAP', 'AU_PI_GAP', 'AU_U_GAP', 'AU_YHAT_US', 'AU_PI_M', 'AU_DPCOM'};

try
    % ---- PC0: dbase integrity pre-flight (cq16:44-73 idiom): the 13 regressors + AU_W ----
    p0dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
    p0dts = p0dbase.dates;
    p0sentinels = [REGR13, {'AU_W'}];
    p0missing = {}; p0lastIdx = nan(1, numel(p0sentinels));
    for p0k = 1:numel(p0sentinels)
        p0nm = p0sentinels{p0k};
        if ~ismember(p0nm, p0dbase.name)
            p0missing{end+1} = p0nm; %#ok<AGROW>
        else
            p0nz = find(~isnan(p0dbase{p0nm}.data));
            if isempty(p0nz), p0missing{end+1} = [p0nm '(all-NaN)']; %#ok<AGROW>
            else, p0lastIdx(p0k) = p0nz(end); end
        end
    end
    p0maxIdx = max(p0lastIdx(~isnan(p0lastIdx)));
    p0tailGap = p0maxIdx - p0lastIdx;
    p0tailBad = ~isnan(p0lastIdx) & (p0tailGap > 1);
    p0OK = isempty(p0missing) && ~any(p0tailBad);
    p4rep('--- PC0: dbase integrity pre-flight (13 regressors + AU_W, tail spread <= 1 quarter) ---\n');
    for p0k = 1:numel(p0sentinels)
        if isnan(p0lastIdx(p0k)), p4rep('  %-16s MISSING\n', p0sentinels{p0k});
        else, p4rep('  %-16s last non-NaN = %s (tail gap %d q)\n', p0sentinels{p0k}, char(p0dts(p0lastIdx(p0k))), p0tailGap(p0k)); end
    end
    if ~p0OK
        allctrl = false;
        failNote = [failNote, sprintf('PC0 dbase truncated (missing=%s); ', strjoin(p0missing, ','))];
        error('p4b3_pv_u_gap_probe: PC0: FAIL -- dbase truncated');
    end
    p4rep('PC0 PASS\n\n');

    T = 200;
    [init, innov0, exon, last, bdesc] = auspac_baseline(T); %#ok<ASGLU>
    sim0 = simul_backward_model(init, T, innov0);
    rs = (last+1):(last+T);
    assert(options_.dynatol.f == 1e-9 && options_.dynatol.x == 1e-12 && options_.simul.maxit == 200, ...
        'p4b3: canonical solver triple not asserted after auspac compile/baseline');

    S = shock_defs('equivalence');
    IX = readtable(fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'shock_index.csv'), 'TextType', 'string');
    EL = readtable(fullfile(root, 'parity', 'equivalence_legs.csv'), 'TextType', 'string');

    % ---- the 14 coefficients, PARSED at run time from archive/au_pac.mod:2691 (wages.m:33-38's
    % idiom generalised to all 14 terms) -- never typed ----------------------------------------
    auSrc  = fileread(fullfile(repo, 'archive', 'au_pac.mod'));
    pvLine = regexp(auSrc, '^\s*pv_u_gap\s*=[^;]*;', 'match', 'lineanchors', 'once');
    assert(~isempty(pvLine), 'p4b3: pv_u_gap equation not found in au_pac.mod');
    p4rep('--- production pv_u_gap literal (archive/au_pac.mod), VERBATIM ---\n%s\n\n', pvLine);

    % production regressor name -> {AUSPAC state ('' = ABSENT/DROPPED), bridge tag}
    prodNames = {'b_g_gap', 'b_s_gap', 'b_s_gap_lag', 'b_yhat_nm', 'b_q_m_gap', 'b_yhat_nmk_gap', ...
                 'b_yhat_dw_gap', 'b_i_gap', 'b_pi_au_gap', 'b_u_gap', 'b_yhat_us', 'piQ', 'pi_m', 'dln_pcom'};
    auspacState = {'AU_G_GAP', 'AU_S_GAP', 'AU_S_GAP_LAG', 'AU_YHAT_NM', 'AU_QM_GAP', 'AU_YHAT_NMK_GAP', ...
                 'AU_YHAT_DW_GAP', 'AU_I_GAP', 'AU_PI_GAP', 'AU_U_GAP', 'AU_YHAT_US', '', 'AU_PI_M', 'AU_DPCOM'};
    bridgeTag = {'none', 'div100', 'div100', 'none', 'none', 'none', 'none', 'none', 'none', ...
                 'div100', 'div100', 'DROPPED', 'devss', 'mul100'};

    r4Coef = nan(1, numel(prodNames));
    for k = 1:numel(prodNames)
        nm = prodNames{k};
        if strcmp(nm, 'piQ') || strcmp(nm, 'pi_m')
            pat = ['([-+]?\d*\.?\d+)\s*\*\s*\(' nm '\(-1\)-pi_ss_au\)'];
        else
            pat = ['([-+]?\d*\.?\d+)\s*\*\s*' regexptranslate('escape', nm) '\(-1\)'];
        end
        tok = regexp(pvLine, pat, 'tokens', 'once');
        assert(~isempty(tok), 'p4b3: coefficient on %s(-1) not found in pv_u_gap literal', nm);
        r4Coef(k) = str2double(tok{1});
    end
    assert(numel(prodNames) == 14 && all(isfinite(r4Coef)), 'p4b3: parsed coefficient count != 14 or non-finite');
    assert(sum(strcmp(auspacState, '')) == 1 && strcmp(auspacState{strcmp(prodNames, 'piQ')}, ''), ...
        'p4b3: piQ must be the ONLY unmapped (ABSENT) name');
    p4rep('parsed 14 coefficients (name, coef, auspac state, bridge):\n');
    for k = 1:numel(prodNames)
        p4rep('  %-14s %+.14f  -> %-16s [%s]\n', prodNames{k}, r4Coef(k), auspacState{k}, bridgeTag{k});
    end
    r4_bu_idx = find(strcmp(prodNames, 'b_u_gap'), 1);
    r4_bu     = r4Coef(r4_bu_idx);

    % ---- kappa_w: NOT an AUSPAC-compiled parameter (au_w_slack already embeds it) -- read from
    % production via model_object.json, exactly wages.m:26-27's pprod idiom, never typed ----
    PJ    = jsondecode(fileread(fullfile(repo, 'auspac', 'ported', 'model_object.json')));
    pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
    kappa_w = pprod('kappa_w');
    p4rep('kappa_w (pprod, auspac/ported/model_object.json) = %+.10f\n', kappa_w);

    % ---- PC1: compiled-equation scan -- the shipped wage equation (compiled tag is name=''AU_W'',
    % the joint model''s own tag; AU_WAGE_PC is the ESTIMATION-mod tag), au_w_slack by \< \> ----
    modTxt = fileread('consumption_joint.mod');
    wageBlock = regexp(modTxt, 'name=''AU_W''\][\s\S]*?res_AU_W;', 'match', 'once');
    pc1_hasEq   = ~isempty(wageBlock);
    pc1_hasSlack = pc1_hasEq && ~isempty(regexp(wageBlock, '\<au_w_slack\>', 'once'));
    pc1OK = pc1_hasEq && pc1_hasSlack;
    if ~pc1OK
        allctrl = false;
        failNote = [failNote, sprintf('PC1 compiled-equation scan FAIL (eq found=%d, au_w_slack found=%d); ', pc1_hasEq, pc1_hasSlack)];
    end
    p4rep('\n--- PC1: compiled AU_W (a.k.a. AU_WAGE_PC) equation, VERBATIM from consumption_joint.mod ---\n%s\n', wageBlock);
    p4rep('PC1: equation found=%d ; au_w_slack matched by word boundary=%d -- PASS=%d\n\n', pc1_hasEq, pc1_hasSlack, pc1OK);

    au_w_slack   = pval('au_w_slack');
    au_w_pac_L1  = pval('au_w_pac_L1');
    au_w_anchor  = pval('au_w_anchor');
    au_w_prod_sr = pval('au_w_prod_sr');
    au_w_rw_gap  = pval('au_w_rw_gap');
    au_ecm_pac_w = pval('au_ecm_pac_w');
    au_wage_mspill = pval('au_wage_mspill');
    au_g_km      = pval('au_g_km');
    p4rep('compiled wage coefficients (pval): au_w_slack=%+.14f au_w_pac_L1=%+.10f au_w_anchor=%+.10f au_w_prod_sr=%+.10f\n', ...
        au_w_slack, au_w_pac_L1, au_w_anchor, au_w_prod_sr);
    p4rep('                                    au_w_rw_gap=%+.10f au_ecm_pac_w=%+.10f au_wage_mspill=%+.16g au_g_km=%+.16g\n\n', ...
        au_w_rw_gap, au_ecm_pac_w, au_wage_mspill, au_g_km);

    % ---- sanity: the parsed b_u_gap value is the SAME literal wages.m carried into au_w_slack --
    slackFromParsed = -kappa_w * r4_bu * 1e-4;
    buCheckOK = abs(slackFromParsed - au_w_slack) < 1e-12;
    if ~buCheckOK
        allctrl = false;
        failNote = [failNote, sprintf('parsed b_u_gap disagrees with compiled au_w_slack (parsed-implied %+.14f vs compiled %+.14f); ', slackFromParsed, au_w_slack)];
    end
    p4rep('sanity: -kappa_w*b_u_gap(parsed)*1e-4 = %+.14f vs compiled au_w_slack = %+.14f (max dev %.3e) -- PASS=%d\n\n', ...
        slackFromParsed, au_w_slack, abs(slackFromParsed - au_w_slack), buCheckOK);

    % ---- au_pq_ulc_sr (PE CPI bound, INFORMATIONAL), READ from prices_block_report.txt --------
    prTxt = fileread(fullfile(root, 'blocks', 'prices_block_report.txt'));
    ulcTok = regexp(prTxt, 'au_pq_ulc_sr\s*=\s*([-+]?[0-9.eE]+)', 'tokens', 'once');
    assert(~isempty(ulcTok), 'p4b3: au_pq_ulc_sr not found in prices_block_report.txt');
    au_pq_ulc_sr = str2double(ulcTok{1});
    p4rep('au_pq_ulc_sr (READ, prices_block_report.txt) = %+.10f (PE CPI bound multiplier, INFORMATIONAL; /100 on AU_PIW_GAP written out below)\n\n', au_pq_ulc_sr);

    HT = 40; HFULL = 200;
    shockList = {'eps_i', 'eps_g', 'eps_pibar_au', 'eps_tot_perm', 'eps_ustar'};
    scoredLegs = {'cpi_inflation_qtr_pp', 'cpi_inflation_yy_pp', 'consumption_pct', 'unemployment_rate_pp', 'unemployment_gap_pp'};

    % O-term index set: the 12 non-u, non-piQ names (i.e. everything except b_u_gap and piQ)
    oIdx = setdiff(1:14, [r4_bu_idx, find(strcmp(prodNames, 'piQ'))]);
    assert(numel(oIdx) == 12, 'p4b3: O-term set is not 12 (got %d)', numel(oIdx));

    liveAny = false; liveReasons = {};

    for si = 1:numel(shockList)
        shName = shockList{si};
        shidx = find(strcmp({S.cert}, shName), 1);
        sh = S(shidx);
        ixr = IX(strcmp(IX.shock, shName), :);
        target = ixr.target_size;

        [s1, allctrl, failNote] = p4_run_norm_arm(sh, target, innov0, exon, init, T, last, sim0, rs, p4rep, allctrl, failNote);
        if isempty(s1), continue, end

        dv    = @(nm) s1{nm}(rs).data(1:HFULL) - sim0{nm}(rs).data(1:HFULL);
        dlogv = @(nm) log(s1{nm}(rs).data(1:HFULL)) - log(sim0{nm}(rs).data(1:HFULL));
        lagv  = @(v) [0; v(1:end-1)];

        % ---- raw dv of the 13 live regressors (AU_U_GAP included; piQ absent) ----
        dvState = struct();
        for k = 1:numel(REGR13)
            dvState.(REGR13{k}) = dv(REGR13{k});
        end

        % ---- bridged dv, per §0 col ("bridge"), for the 12 O-set states -----------------------
        bridged = cell(1, 14);
        for k = oIdx
            st = auspacState{k};
            switch bridgeTag{k}
                case 'none',   bridged{k} = dvState.(st);
                case 'div100', bridged{k} = dvState.(st) / 100;
                case 'mul100', bridged{k} = dvState.(st) * 100;
                case 'devss',  bridged{k} = dvState.(st);   % deviation constant cancels in run1-run0
                otherwise, error('p4b3: unexpected bridge tag %s for %s', bridgeTag{k}, st);
            end
        end

        % ---- C(q): the carried term (au_w_slack, never typed) ----------------------------------
        Cq = au_w_slack * lagv(dvState.AU_U_GAP);

        % ---- O(q): the 12-term omission, -kappa_w/100 * sum coef_j * bridged_j(q-1) ------------
        termMat = zeros(HFULL, 12);
        for jj = 1:12
            k = oIdx(jj);
            termMat(:, jj) = r4Coef(k) * lagv(bridged{k});
        end
        Oq = -(kappa_w/100) * sum(termMat, 2);
        Nq = Cq + Oq;
        Rq = Oq ./ Cq;   % signed; REINFORCING if > 0

        % ---- PC3: NC-F -- the AU_G_GAP term measures IDENTICALLY 0 (frozen varexo) -------------
        gGapIdx = find(strcmp(prodNames, 'b_g_gap'), 1);
        gGapTerm = -(kappa_w/100) * r4Coef(gGapIdx) * lagv(dvState.AU_G_GAP);
        pc3OK = max(abs(gGapTerm)) == 0;
        if ~pc3OK
            allctrl = false; failNote = [failNote, sprintf('%s: PC3 NC-F FAIL -- AU_G_GAP term nonzero (max %.3e); ', shName, max(abs(gGapTerm)))]; %#ok<AGROW>
        end

        % ---- PC4: self-test (cq16:169-174 idiom) -- dropping the b_yhat_nm term breaks O by
        % EXACTLY that term. Oq_noNM_indep is recomputed by EXCLUDING the column from the sum
        % (independent of the subtraction below), so an indexing bug in oIdx/nmCol would be
        % visible as a nonzero deviation rather than cancelling by construction. ------------------
        nmIdx = find(strcmp(prodNames, 'b_yhat_nm'), 1);
        nmCol = find(oIdx == nmIdx, 1);
        keepCols = setdiff(1:12, nmCol);
        nmTerm = -(kappa_w/100) * termMat(:, nmCol);
        Oq_noNM_indep = -(kappa_w/100) * sum(termMat(:, keepCols), 2);
        pc4dev = max(abs((Oq - Oq_noNM_indep) - nmTerm));
        pc4OK = pc4dev < 1e-12;
        if ~pc4OK
            allctrl = false; failNote = [failNote, sprintf('%s: PC4 self-test FAIL (drop b_yhat_nm) dev=%.3e; ', shName, pc4dev)]; %#ok<AGROW>
        end

        % ---- PC2: wage-equation identity, reconstructed from the 7 compiled legs (pf_price_
        % host_rate_probe.m:198-217's idiom, on dv rather than levels) --------------------------
        dlW  = dlogv('AU_W');
        lhs  = dlW - lagv(dlW);                                  % dv(diff(log(AU_W)))
        dPIB = dv('AU_PIBAR'); dPR = dv('AU_PROD_TR'); dRW = dv('AU_RW_L');
        dlIBM = dlogv('AU_IB_M'); dDKM = dv('AU_DLN_KM');
        t1 = au_w_pac_L1  * lagv(lhs);
        t2 = au_w_anchor  * dPIB / 100;
        t3 = au_w_prod_sr * (dPR - lagv(dPR));
        t4 = au_w_slack   * lagv(dvState.AU_U_GAP);
        t5 = -au_w_rw_gap * lagv(dRW - lagv(dRW));
        t6 = -au_ecm_pac_w* lagv(dRW);
        t7 = au_wage_mspill * ((dlIBM - lagv(dlIBM)) - dDKM);
        % res_AU_W is untouched by every one of these 5 shocks (shock_defs exo lists checked --
        % none reads res_AU_W), so its response is 0 BY CONSTRUCTION, not measured, and is NOT a
        % free eighth term.
        recon2 = t1 + t2 + t3 + t4 + t5 + t6 + t7;
        K_wage = 2*abs(au_w_pac_L1) + abs(au_w_anchor)/100 + 2*abs(au_w_prod_sr) + abs(au_w_slack) ...
               + 3*abs(au_w_rw_gap) + abs(au_ecm_pac_w) + 3*abs(au_wage_mspill) + 1;
        nfloorWage = max(2*K_wage*options_.dynatol.f, 1e-12);
        pc2resid = max(abs(recon2 - lhs));
        pc2OK = pc2resid <= nfloorWage;
        if ~pc2OK
            allctrl = false; failNote = [failNote, sprintf('%s: PC2 wage-equation identity FAIL max|resid|=%.3e > %.3e; ', shName, pc2resid, nfloorWage)]; %#ok<AGROW>
        end

        % ---- PE bounds ---------------------------------------------------------------------
        peWageImpact = 100 * Oq;                                    % pp/q, impact
        peWageCum    = 100 * Oq / (1 - au_w_pac_L1);                % pp/q, own-lag cumulated
        peCPIbound   = peWageCum * au_pq_ulc_sr;                     % INFORMATIONAL, x/100 on AU_PIW_GAP written out

        [~, argmaxQ] = max(abs(Oq(1:HT)));
        p4rep('\n=== %s -- C/O/N/R decomposition (kappa_w=%.4f; PC2 max|resid| Q1..%d = %.3e, PASS=%d; PC3=%d; PC4=%d) ===\n', ...
            shName, kappa_w, HFULL, pc2resid, pc2OK, pc3OK, pc4OK);
        printQs = unique([QS, argmaxQ], 'stable');
        for qi = 1:numel(printQs)
            q = printQs(qi);
            tag = ''; if q == argmaxQ, tag = ' [ARGMAX Q1..40]'; end
            p4rep('  Q%-3d C %+.6e | O %+.6e | N %+.6e | R(O/C) %+.4f | PE-wage-impact %+.6f pp/q | PE-wage-cum %+.6f pp/q | PE-CPI(info) %+.6f pp/q%s\n', ...
                q, Cq(q), Oq(q), Nq(q), Rq(q), peWageImpact(q), peWageCum(q), peCPIbound(q), tag);
        end

        % ---- PC5: bridge unit check -- sd of each bridged input, 13-term table at argmax --------
        p4rep('  --- PC5: sd of each bridged O-set input (Q1-%d, this run) ---\n', HFULL);
        for jj = 1:12
            k = oIdx(jj);
            p4rep('    %-16s sd(bridged dv) = %+.6e  (bridge=%s, coef=%+.10f)\n', auspacState{k}, std(bridged{k}), bridgeTag{k}, r4Coef(k));
        end
        p4rep('  --- 13-term table @ argmax Q%d (12 O-terms + the carried b_u_gap term; piQ excluded, DROPPED) ---\n', argmaxQ);
        for jj = 1:12
            k = oIdx(jj);
            termVal = -(kappa_w/100) * termMat(argmaxQ, jj);
            p4rep('    %-14s %+.6e (%+.1f %% of O)\n', prodNames{k}, termVal, 100*termVal/Oq(argmaxQ));
        end
        p4rep('    %-14s %+.6e  (the carried term, C, not part of O)\n\n', 'b_u_gap', Cq(argmaxQ));

        % ---- PRE-STATED MATERIALITY BAND: (i) at cert_q of the 5 scored legs, |O|>=0.10|C| -----
        legRows = EL(strcmp(EL.shock, shName), :);
        for lg = 1:numel(scoredLegs)
            lgName = scoredLegs{lg};
            rowIdx = find(strcmp(legRows.leg, lgName), 1);
            if isempty(rowIdx), continue, end
            qc = legRows.cert_q(rowIdx);
            if isnan(qc) || qc < 1 || qc > HFULL, continue, end
            qc = round(qc);
            ratio = abs(Oq(qc)) / max(abs(Cq(qc)), 1e-15);
            hit = ratio >= 0.10;
            p4rep('  materiality @ %s cert_q=%d: |O|=%.4e |C|=%.4e ratio=%.4f  LIVE-trip(i)=%d\n', ...
                lgName, qc, abs(Oq(qc)), abs(Cq(qc)), ratio, hit);
            if hit
                liveAny = true;
                liveReasons{end+1} = sprintf('(i) %s/%s @Q%d ratio=%.4f', shName, lgName, qc, ratio); %#ok<AGROW>
            end
        end
        % ---- (ii) cumulated PE wage bound >= 0.01 pp/q at any q<=40 ------------------------
        maxPEcum = max(abs(peWageCum(1:HT)));
        hitii = maxPEcum >= 0.01;
        p4rep('  materiality (ii): max|PE-wage-cum| Q1..%d = %.6f pp/q  LIVE-trip(ii)=%d\n', HT, maxPEcum, hitii);
        if hitii
            liveAny = true;
            liveReasons{end+1} = sprintf('(ii) %s max|PE-wage-cum|=%.6f pp/q', shName, maxPEcum); %#ok<AGROW>
        end
    end

    liveVerdict = liveAny;
    liveNote = strjoin(liveReasons, '; ');
    auspacOK = true;
catch ME
    auspacOK = false;
    allctrl = false;
    p4rep('P4B3 PROBE -- ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end

% ---- PC6: SCOPE (archive/ and auspac/model ONLY -- other auspac subdirs are legitimately
% dirty right now from row 4a-B8's in-flight work, per spec) ----
[stDyn, dynStatus] = system(sprintf('cd %s && git status --short archive', repo));
dynCleanOK = (stDyn == 0) && isempty(strtrim(dynStatus));
[stG1, gitAfter] = system(sprintf('cd %s && git status --short auspac/model', repo));
[st1hash, hashAfter] = system(sprintf('cd %s && git hash-object auspac/model/consumption_joint.mod', repo));
hashAfter = strtrim(hashAfter);
selfCleanOK = (stG0 == 0) && (stG1 == 0) && isequal(gitBefore, gitAfter);
hashOK = strcmp(hashBefore, hashAfter);
pc6OK = dynCleanOK && selfCleanOK && hashOK;
if ~pc6OK
    allctrl = false;
    failNote = [failNote, sprintf('PC6 SCOPE FAIL: dynCleanOK=%d selfCleanOK=%d hashOK=%d; ', dynCleanOK, selfCleanOK, hashOK)];
end
p4rep('\n--- PC6 (SCOPE, archive/ + auspac/model only) ---\n');
p4rep('  consumption_joint.mod hash-object BEFORE=%s AFTER=%s -- PASS=%d\n', hashBefore, hashAfter, hashOK);
p4rep('  archive/ git status --short: PASS(empty)=%d (production never touched)\n', dynCleanOK);
p4rep('  auspac/model git status --short UNCHANGED by this probe run: PASS=%d (BEFORE=%s ; AFTER=%s)\n', ...
    selfCleanOK, strtrim(gitBefore), strtrim(gitAfter));
p4rep('  scope note: two parity files of row 4a-B8 (equivalence_legs.csv/biphasic_legs.csv siblings)\n');
p4rep('  are legitimately dirty elsewhere in auspac right now -- PC6 is scoped to archive/ + auspac/model,\n');
p4rep('  not the whole auspac tree, and that scoping is deliberate, not an omission.\n\n');

if exist('auspacOK', 'var') && auspacOK && allctrl
    if liveVerdict
        p4rep('P4B3: MEASURED -- LIVE (%s)\n', liveNote);
    else
        p4rep('P4B3: MEASURED -- OMISSION IMMATERIAL (no leg reached 0.10*|C| at cert_q; no cumulated PE wage bound reached 0.01 pp/q on any probed shock)\n');
    end
else
    p4rep('P4B3: FAIL -- %s\n', failNote);
end
fclose(p4fid);
fprintf('p4b3_pv_u_gap_probe: report written to %s\n', reportPath);
type(reportPath);


% ================================================================================================
% LOCAL FUNCTIONS (a script's local functions must follow all executable statements)
% ================================================================================================
function [s1, allctrl, failNote] = p4_run_norm_arm(sh, target, innov0, exon, init, T, last, sim0, rs, frep, allctrl, failNote)
% p4_run_norm_arm -- equivalence_battery.m:110-155's own two-pass-then-iterate normalisation,
% transcribed as literally as this context allows (P66/P40 K3), verbatim from
% cq16_sgap_legs_probe.m's cq_run_norm_arm (STAGE_SPEC_4A_B3_PV_U_GAP.md Sec0b names it as the
% idiom of record).
p1 = 1.0; s1p = [];
while true
    try
        [s1try, ~] = shock_run_arm(sh, p1, innov0, exon, init, T, last);
        if all(isfinite(s1try.AU_YER(rs).data)), s1p = s1try; break; end
    catch
    end
    p1 = p1 / 100;
    if p1 < 1e-8
        frep('  %s: PASS-1 PROBE FAILED at every scale down to 1e-8\n', sh.cert);
        break
    end
end
if isempty(s1p)
    allctrl = false; failNote = [failNote, sprintf('%s: no finite pass-1 run; ', sh.cert)];
    s1 = [];
    return
end
s1 = s1p;
if p1 ~= 1.0
    frep('  %s: pass-1 probe scale STEPPED DOWN to %.0e (P66)\n', sh.cert, p1);
end
b1v = shock_base_of(sh.base_kind, s1, sim0, rs, last) / p1;
if abs(b1v) < 1e-12
    allctrl = false; failNote = [failNote, sprintf('%s: normalisation base %.3e below the 1e-12 floor; ', sh.cert, b1v)];
    s1 = [];
    return
end
scale = target / b1v; npass = 1; b2v = b1v;
while true
    [s1, dbg] = shock_run_arm(sh, scale, innov0, exon, init, T, last);
    b2v = shock_base_of(sh.base_kind, s1, sim0, rs, last); npass = npass + 1;
    normerr = abs(b2v - target) / abs(target);
    frep('  %s normalisation pass %d: scale %+.6g -> achieved %+.6g (err %.3f %%)\n', sh.cert, npass, scale, b2v, 100*normerr);
    if normerr < 0.01 || npass >= 4, break, end
    scale = scale * target / b2v;
end
frep('  %s normalisation: base(pass1) %+.6g ; final err %.3f %% (K3 wall 1 %%: %s) ; %s\n\n', ...
    sh.cert, b1v, 100*normerr, string(normerr < 0.01), dbg);
if normerr >= 0.01
    allctrl = false; failNote = [failNote, sprintf('%s: normalisation error >= 1%%; ', sh.cert)]; %#ok<AGROW>
end
end
