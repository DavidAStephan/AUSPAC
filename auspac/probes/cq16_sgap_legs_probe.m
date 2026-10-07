% cq16_sgap_legs_probe -- STAGE SPEC 3.1+3.2+3.3 JOINT v3 (research/model_build/dd_twin_port/ecb_ladder_2026-09-02/
% STAGE_SPEC_3_1_3_2_3_3_JOINT_v3.md) §3 CONTROL C-Q16: AUSPAC's AU_S_GAP SIX-LEG
% decomposition (lag/uip/tot/rlong/pi_dom/pi_for) on TWO shocks, eps_pibar_au and eps_g, on
% the model the L35A battery builds (row 3.3's AU_RLONG_DIFF leg). Read-only: this script
% never edits blocks/, parity/, model/, any pin, or the dbase.
%
% TEMPLATE: auspac/probes/m3_exports_decomp_probe_b.m (AUSPAC-side idiom that works).
% Normalisation of record: equivalence_battery.m:110-155's own step-down-then-iterate
% procedure, transcribed as literally as this context allows (P66/P40 K3).
%
% CWD CONTRACT: a SCRIPT, matching shock_battery.m's own contract exactly -- runs with
% CWD = auspac/model/ and M_/oo_/options_ ALREADY COMPILED by the runner
% (run_cq16_sgap_legs_probe.m), called BY NAME, never via run(). Re-asserts
% auspac_baseline.m:70-72's solver triple immediately after the runner's compile (dynare()
% resets options_ on every compile). Local functions follow all executable statements.
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('auspac/probes/run_cq16_sgap_legs_probe.m')"

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), ...
    'cq16_sgap_legs_probe: CWD must be auspac/model (run via run_cq16_sgap_legs_probe.m)');
root = fileparts(pwd);                                 % auspac/
repo = fileparts(root);                                % repo root
reportPath = fullfile(root, 'probes', 'cq16_sgap_legs_report.txt');

global M_ options_ %#ok<TLEV>
cqStamp = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
cqfid = fopen(reportPath, 'w');
cqrep = @(varargin) fprintf(cqfid, varargin{:}) + fprintf(varargin{:});
cqrep('C-Q16 SGAP LEGS PROBE -- STAGE_SPEC_3_1_3_2_3_3_JOINT_v3.md Sec3 (run stamp %s)\n\n', cqStamp);

options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;   % re-assert solver triple
cqrep('auspac recompiled OK (by the runner): endo %d | exo %d | param %d\n\n', ...
    M_.endo_nbr, M_.exo_nbr, numel(M_.param_names));

allctrl = true; failNote = '';
QS = [1 4 8 12 16 17 19 26];

% ---- SCOPE snapshot BEFORE any work: this probe must not dirty auspac/model itself ----
[stG0, gitBefore] = system(sprintf('cd %s && git status --short auspac/model', repo));

addpath(fullfile(root, 'parity'));

try
    % ---- C0: dbase integrity pre-flight (m1_prestage_probe.m:161-179 idiom, trap 63) ----
    c0dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
    c0dts = c0dbase.dates;
    c0sentinels = {'AU_S_GAP', 'AU_RLONG_DIFF', 'AU_PI_C', 'AU_PV_I'};
    c0missing = {}; c0lastIdx = nan(1, numel(c0sentinels));
    for c0k = 1:numel(c0sentinels)
        c0nm = c0sentinels{c0k};
        if ~ismember(c0nm, c0dbase.name)
            c0missing{end+1} = c0nm; %#ok<AGROW>
        else
            c0nz = find(~isnan(c0dbase{c0nm}.data));
            if isempty(c0nz), c0missing{end+1} = [c0nm '(all-NaN)']; %#ok<AGROW>
            else, c0lastIdx(c0k) = c0nz(end); end
        end
    end
    c0maxIdx = max(c0lastIdx(~isnan(c0lastIdx)));
    c0tailGap = c0maxIdx - c0lastIdx;
    c0tailBad = ~isnan(c0lastIdx) & (c0tailGap > 1);
    c0OK = isempty(c0missing) && ~any(c0tailBad);
    cqrep('--- C0: dbase integrity pre-flight (tail spread <= 1 quarter) ---\n');
    for c0k = 1:numel(c0sentinels)
        if isnan(c0lastIdx(c0k)), cqrep('  %-14s MISSING\n', c0sentinels{c0k});
        else, cqrep('  %-14s last non-NaN = %s (tail gap %d q)\n', c0sentinels{c0k}, char(c0dts(c0lastIdx(c0k))), c0tailGap(c0k)); end
    end
    if ~c0OK
        allctrl = false;
        failNote = [failNote, sprintf('C0 dbase truncated (missing=%s); ', strjoin(c0missing, ','))];
        error('cq16_sgap_legs_probe: C-Q16: FAIL -- C0 dbase truncated');
    end
    cqrep('C0 PASS\n\n');

    T = 200;
    [init, innov0, exon, last, bdesc] = auspac_baseline(T); %#ok<ASGLU>
    sim0 = simul_backward_model(init, T, innov0);
    rs = (last+1):(last+T);
    assert(options_.dynatol.f == 1e-9 && options_.dynatol.x == 1e-12 && options_.simul.maxit == 200, ...
        'cq16: canonical solver triple not asserted after auspac compile/baseline');

    S = shock_defs('equivalence');
    IX = readtable(fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'shock_index.csv'), 'TextType', 'string');

    % ---- read the COMPILED equation text so a missing leg is a visible FAIL, not a silent
    % zero (financial.mod's terms are concatenated into consumption_joint.mod at build time) ----
    modTxt = fileread('consumption_joint.mod');
    sgapBlock = regexp(modTxt, "name='AU_S_GAP'\][\s\S]*?res_AU_S_GAP;", 'match', 'once');
    rlongBlock = regexp(modTxt, "name='AU_RLONG_DIFF'\][\s\S]*?;", 'match', 'once');
    assert(~isempty(sgapBlock), 'cq16: C-Q16: FAIL -- name=''AU_S_GAP'' equation not found in consumption_joint.mod');
    assert(~isempty(rlongBlock), 'cq16: C-Q16: FAIL -- name=''AU_RLONG_DIFF'' equation not found in consumption_joint.mod (row 3.3 leg absent)');
    legNames = {'au_s_rho', 'au_s_uip', 'au_s_tot', 'au_s_rlong', 'au_s_pi'};
    legPresent = cellfun(@(n) ~isempty(regexp(sgapBlock, ['\<' n '\>'], 'once')), legNames);
    piCount = numel(regexp(sgapBlock, '\<au_s_pi\>', 'match'));
    legsOK = all(legPresent) && piCount == 2;
    if ~legsOK
        allctrl = false;
        failNote = [failNote, sprintf('C-Q16 compiled-equation scan: missing leg(s) [%s] or au_s_pi count=%d (expect 2); ', ...
            strjoin(legNames(~legPresent), ','), piCount)];
    end
    cqrep('--- compiled AU_S_GAP equation (consumption_joint.mod), VERBATIM ---\n%s\n\n', sgapBlock);
    cqrep('--- compiled AU_RLONG_DIFF equation (consumption_joint.mod), VERBATIM ---\n%s\n\n', rlongBlock);
    cqrep('leg-name scan: %s present=[%s] ; au_s_pi occurs %d times (expect 2, one per additive pi term) -- PASS=%d\n\n', ...
        strjoin(legNames, ','), strjoin(string(legPresent), ','), piCount, legsOK);

    % ---- compiled coefficients, via pval (never typed) ----
    au_s_rho = pval('au_s_rho'); au_s_uip = pval('au_s_uip'); au_s_tot = pval('au_s_tot');
    au_s_rlong = pval('au_s_rlong'); au_s_pi = pval('au_s_pi');
    cqrep('compiled coefficients (pval): au_s_rho=%.10f au_s_uip=%.10f au_s_tot=%.10f au_s_rlong=%.10f au_s_pi=%.10f\n\n', ...
        au_s_rho, au_s_uip, au_s_tot, au_s_rlong, au_s_pi);

    K_sgap = abs(au_s_rho) + abs(au_s_uip*100) + abs(au_s_tot) + abs(au_s_rlong) + 2*abs(au_s_pi) + 1;
    nfloorSgap = max(2*K_sgap*options_.dynatol.f, 1e-12);
    K_rlong = 6*1 + 1;   % six unit-coefficient bracket terms + the LHS's own unit coefficient
    nfloorRlong = max(2*K_rlong*options_.dynatol.f, 1e-12);
    cqrep('DERIVED floors (phase_attribution.m:261-272 idiom): K_sgap=%.6f -> nfloor=%.3e ; K_rlong=%.6f -> nfloor=%.3e\n\n', ...
        K_sgap, nfloorSgap, K_rlong, nfloorRlong);

    HT = 200;
    shockList = {'eps_pibar_au', 'eps_g'};
    certQ = containers.Map({'eps_pibar_au', 'eps_g'}, {16, 17});
    certVal = containers.Map({'eps_pibar_au', 'eps_g'}, {0.918572, NaN});   % eps_g has no single-number cert leg here

    for si = 1:numel(shockList)
        shName = shockList{si};
        shidx = find(strcmp({S.cert}, shName), 1);
        sh = S(shidx);
        ixr = IX(strcmp(IX.shock, shName), :);
        target = ixr.target_size;

        [s1, allctrl, failNote] = cq_run_norm_arm(sh, target, innov0, exon, init, T, last, sim0, rs, cqrep, allctrl, failNote);
        if isempty(s1), continue, end

        dv = @(nm) s1{nm}(rs).data(1:HT) - sim0{nm}(rs).data(1:HT);
        lagv = @(v) [0; v(1:end-1)];

        dv_SGAP = dv('AU_S_GAP'); dv_SBAR = dv('AU_S_BAR');
        dv_PVIUIP = dv('AU_PV_I_UIP'); dv_PCOML = dv('AU_PCOM_L'); dv_PCOMBAR = dv('AU_PCOM_BAR');
        dv_PIGAP = dv('AU_PI_GAP'); dv_PIUSGAP = dv('AU_PI_US_GAP'); dv_RLONGDIFF = dv('AU_RLONG_DIFF');
        dv_PVI = dv('AU_PV_I'); dv_TPGAP = dv('AU_TP_GAP'); dv_PIC = dv('AU_PI_C');
        dv_IBARUS = dv('AU_IBAR_US'); dv_USTPGAP = dv('AU_USTP_GAP'); dv_PIUS = dv('AU_PI_US');

        lagLeg = au_s_rho * lagv(dv_SGAP);
        uipLeg = -au_s_uip * (100*dv_PVIUIP);
        totLeg = -au_s_tot * (dv_PCOML - dv_PCOMBAR);
        rlongLeg = -au_s_rlong * lagv(dv_RLONGDIFF);
        piDomLeg = au_s_pi * dv_PIGAP;
        piForLeg = -au_s_pi * dv_PIUSGAP;
        recon = lagLeg + uipLeg + totLeg + rlongLeg + piDomLeg + piForLeg;
        residSgap = max(abs(recon - dv_SGAP));
        sgapOK = residSgap <= nfloorSgap;
        if ~sgapOK
            allctrl = false; failNote = [failNote, sprintf('%s: C-Q16 six-leg identity FAIL max|resid|=%.3e > %.3e; ', shName, residSgap, nfloorSgap)]; %#ok<AGROW>
        end

        bracketRecon = (dv_PVI + dv_TPGAP - dv_PIC) - (dv_IBARUS + dv_USTPGAP - dv_PIUS);
        residBracket = max(abs(bracketRecon - dv_RLONGDIFF));
        bracketOK = residBracket <= nfloorRlong;
        if ~bracketOK
            allctrl = false; failNote = [failNote, sprintf('%s: AU_RLONG_DIFF bracket identity FAIL max|resid|=%.3e > %.3e; ', shName, residBracket, nfloorRlong)]; %#ok<AGROW>
        end

        usHalfOK = max(abs(dv_IBARUS)) < 1e-10 && max(abs(dv_USTPGAP)) < 1e-10 && max(abs(dv_PIUS)) < 1e-10;
        if ~usHalfOK
            allctrl = false; failNote = [failNote, sprintf('%s: US-half NOT identically 0 (max|IBAR_US|=%.3e max|USTP_GAP|=%.3e max|PI_US|=%.3e); ', ...
                shName, max(abs(dv_IBARUS)), max(abs(dv_USTPGAP)), max(abs(dv_PIUS)))]; %#ok<AGROW>
        end

        qc = certQ(shName);
        reconNoRlong = recon - rlongLeg;
        selfTestOK = abs((reconNoRlong(qc) - dv_SGAP(qc)) - (-rlongLeg(qc))) < max(nfloorSgap, 1e-12);
        if ~selfTestOK
            allctrl = false; failNote = [failNote, sprintf('%s: C5-style self-test (drop rlong @Q%d) FAILED; ', shName, qc)]; %#ok<AGROW>
        end

        rer = dv_SGAP + dv_SBAR;
        [~, argmaxQ] = max(abs(dv_SGAP(1:40)));
        cqrep('=== %s -- AU_S_GAP six-leg decomposition (identity max|resid| Q1..%d = %.3e, PASS=%d) ===\n', shName, HT, residSgap, sgapOK);
        printQs = unique([QS, argmaxQ], 'stable');
        for qi = 1:numel(printQs)
            q = printQs(qi);
            tag = ''; if q == argmaxQ, tag = ' [ARGMAX Q1..40]'; end
            cqrep('  Q%-3d AU_S_GAP %+.6e | rer(+S_BAR) %+.6e | lag %+.3e uip %+.3e tot %+.3e rlong %+.3e pi_dom %+.3e pi_for %+.3e%s\n', ...
                q, dv_SGAP(q), rer(q), lagLeg(q), uipLeg(q), totLeg(q), rlongLeg(q), piDomLeg(q), piForLeg(q), tag);
        end
        cqrep('\n  AU_RLONG_DIFF bracket identity max|resid| Q1..%d = %.3e (floor %.3e) -- PASS=%d\n', HT, residBracket, nfloorRlong, bracketOK);
        cqrep('  US-half asserted identically 0 (a control that CAN fail): max|AU_IBAR_US|=%.3e max|AU_USTP_GAP|=%.3e max|AU_PI_US|=%.3e -- PASS=%d\n', ...
            max(abs(dv_IBARUS)), max(abs(dv_USTPGAP)), max(abs(dv_PIUS)), usHalfOK);
        cqrep('  self-test (drop rlong leg @Q%d): breaks by exactly %+.6e (the rlong leg itself) -- PASS=%d\n', qc, -rlongLeg(qc), selfTestOK);
        cqrep('--- bracket inputs at the same quarters ---\n');
        for qi = 1:numel(printQs)
            q = printQs(qi);
            cqrep('  Q%-3d AU_PV_I %+.3e AU_TP_GAP %+.3e (AU_PI_C-ss) %+.3e | AU_IBAR_US-ss %+.3e AU_USTP_GAP %+.3e AU_PI_US-ss %+.3e | AU_RLONG_DIFF %+.6e\n', ...
                q, dv_PVI(q), dv_TPGAP(q), dv_PIC(q), dv_IBARUS(q), dv_USTPGAP(q), dv_PIUS(q), dv_RLONGDIFF(q));
        end
        cqrep('\n');

        % ---- shares at the certified quarter, AUSPAC vs production (READ, never typed) ----
        piComb = piDomLeg(qc) + piForLeg(qc);
        auspacShares = struct('lag', lagLeg(qc), 'uip', uipLeg(qc), 'tot', totLeg(qc), 'rlong', rlongLeg(qc), 'pi', piComb);
        fn = fieldnames(auspacShares);
        cqrep('--- auspac shares of AU_S_GAP @Q%d (s_gap=%+.6e) ---\n', qc, dv_SGAP(qc));
        for k = 1:numel(fn)
            cqrep('  %-6s %+.6e (%+.1f %% of s_gap)\n', fn{k}, auspacShares.(fn{k}), 100*auspacShares.(fn{k})/dv_SGAP(qc));
        end

        if strcmp(shName, 'eps_pibar_au')
            m2path = fullfile(repo, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'm2_r8_channel_report_RUN1.txt');
            m2Txt = fileread(m2path);
            m2Lines = regexp(m2Txt, '(?m)^\s*Q16\s+s_gap[^\n]*$', 'match');
            assert(numel(m2Lines) == 1, 'cq16: M2 report Q16 line count = %d (expect 1)', numel(m2Lines));
            m2F = split(strtrim(m2Lines{1}));
            m2Map = cq_parse_labeled_line(m2Lines{1});
            cqrep('\n  M2 production Q16 line (READ, verbatim, %d fields split): %s\n', numel(m2F), m2Lines{1});
            prodS = m2Map('s_gap') * 100;   % production s_gap is FRACTION; auspac AU_S_GAP is PERCENT (100*log)
            fnP = {'lag', 'uip', 'tot', 'rlong', 'pi'};
            cqrep('  M2 production shares @Q16 (x100 fraction->percent bridge, VISIBLE here):\n');
            for k = 1:numel(fnP)
                pv = m2Map(fnP{k}) * 100;
                cqrep('    %-6s %+.6e (%+.1f %% of s_gap)  [auspac %+.6e (%+.1f %% of s_gap)]\n', ...
                    fnP{k}, pv, 100*pv/prodS, auspacShares.(fnP{k}), 100*auspacShares.(fnP{k})/dv_SGAP(qc));
            end
            cqrep('  M2 production nfa leg @Q16 = %+.6e (%+.1f %%) -- ABSENT in auspac (disclosed, alpha_s_nfa not ported)\n', ...
                m2Map('nfa')*100, 100*m2Map('nfa')*100/prodS);
            certified = certVal(shName);
            auspacQ16 = dv_SGAP(qc);
            cqrep('\n  CERTIFIED eps_pibar_au/real_exchange_rate_pct @Q16 = %+.6f ; production (this run, x100) = %+.6f ; auspac = %+.6f (%.1f %% of certified)\n\n', ...
                certified, prodS, auspacQ16, 100*auspacQ16/certified);
        end

        if strcmp(shName, 'eps_g')
            m3path = fullfile(repo, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'm3_exports_decomp_report_RUN5.txt');
            m3Txt = fileread(m3path);
            prodBlock = regexp(m3Txt, 'PART \(d\) PRODUCTION[\s\S]*?ASSERT ~0\)', 'match', 'once');
            assert(~isempty(prodBlock), 'cq16: M3 PART (d) PRODUCTION block not found');
            m3Lines = regexp(prodBlock, '(?m)^\s*Q17\s+s_gap[^\n]*$', 'match');
            assert(numel(m3Lines) >= 1, 'cq16: M3 report Q17 line count = %d (expect >=1)', numel(m3Lines));
            m3Line = m3Lines{1};
            m3F = split(strtrim(m3Line));
            m3Map = cq_parse_labeled_line(m3Line);
            cqrep('  M3 production Q17 line (READ, verbatim, %d fields split): %s\n', numel(m3F), m3Line);
            prodS17 = m3Map('s_gap') * 100;
            fnP = {'lag', 'uip', 'tot', 'rlong', 'pi'};
            cqrep('  M3 production shares @Q17 (x100 fraction->percent bridge, VISIBLE here):\n');
            for k = 1:numel(fnP)
                pv = m3Map(fnP{k}) * 100;
                cqrep('    %-6s %+.6e (%+.1f %% of s_gap)  [auspac %+.6e (%+.1f %% of s_gap)]\n', ...
                    fnP{k}, pv, 100*pv/prodS17, auspacShares.(fnP{k}), 100*auspacShares.(fnP{k})/dv_SGAP(qc));
            end
            cqrep('  M3 production nfa leg @Q17 = %+.6e (%+.1f %%) -- ABSENT in auspac (disclosed)\n\n', ...
                m3Map('nfa')*100, 100*m3Map('nfa')*100/prodS17);

            dv_X = 100*(log(s1{'AU_X'}(rs).data(1:HT)) - log(sim0{'AU_X'}(rs).data(1:HT)));
            [~, xArgmax] = max(abs(dv_X(1:40)));
            meanS10_19 = mean(dv_SGAP(10:19));
            m3PartE = 0.6595 * meanS10_19;
            cqrep('  eps_g exports leg 100*(log AU_X_1 - log AU_X_0): Q3 %+.6f | Q19 %+.6f | argmax Q%d %+.6f\n', ...
                dv_X(3), dv_X(19), xArgmax, dv_X(xArgmax));
            cqrep('  M3 PART (e) arithmetic (INFORMATIONAL, spec Sec2 P8): 0.6595 x mean(AU_S_GAP, Q10-Q19)=%+.6f -> %+.6f ; measured Q19 exports level = %+.6f\n\n', ...
                meanS10_19, m3PartE, dv_X(19));
        end
    end

    auspacOK = true;
catch ME
    auspacOK = false;
    allctrl = false;
    cqrep('C-Q16 PROBE -- ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end

% ---- C9-style SCOPE ----
[stTw, auspacHashOut] = system(sprintf('cd %s && git hash-object auspac/model/consumption_joint.mod', repo));
auspacModSha1 = strtrim(auspacHashOut);
[stDyn, dynStatus] = system(sprintf('cd %s && git status --short archive', repo));
dynCleanOK = (stDyn == 0) && isempty(strtrim(dynStatus));
[stG1, gitAfter] = system(sprintf('cd %s && git status --short auspac/model', repo));
selfCleanOK = (stG0 == 0) && (stG1 == 0) && isequal(gitBefore, gitAfter);
c9ok = dynCleanOK && selfCleanOK;
if ~c9ok
    allctrl = false;
    failNote = [failNote, sprintf('C9 SCOPE FAIL: dynCleanOK=%d selfCleanOK=%d; ', dynCleanOK, selfCleanOK)];
end
cqrep('\n--- C9 (SCOPE) ---\n');
cqrep('  auspac mod_sha1 (auspac/model/consumption_joint.mod, PRINTED not asserted -- the battery decides it) = %s\n', auspacModSha1);
cqrep('  archive/ git status --short: PASS(empty)=%d (production never touched)\n', dynCleanOK);
cqrep('  auspac/model git status --short UNCHANGED by this probe run: PASS=%d (this probe is read-only; BEFORE=%s ; AFTER=%s)\n', ...
    selfCleanOK, strtrim(gitBefore), strtrim(gitAfter));
cqrep('  ⚠ auspac/model MAY carry the stage''s own tracked edits (e.g. build_joint_mce.m) at this point -- that is\n');
cqrep('    expected before commit and is NOT what this control tests; it tests that THIS PROBE added no further diff.\n\n');

if exist('auspacOK', 'var') && auspacOK && allctrl
    cqrep('C-Q16: MEASURED -- see per-shock blocks above (eps_pibar_au @Q16, eps_g @Q17); all identities/self-tests/US-half PASS; mod_sha1=%s\n', auspacModSha1);
else
    cqrep('C-Q16: FAIL -- %s\n', failNote);
end
fclose(cqfid);
fprintf('cq16_sgap_legs_probe: report written to %s\n', reportPath);
type(reportPath);


% ================================================================================================
% LOCAL FUNCTIONS (a script's local functions must follow all executable statements)
% ================================================================================================
function [s1, allctrl, failNote] = cq_run_norm_arm(sh, target, innov0, exon, init, T, last, sim0, rs, frep, allctrl, failNote)
% cq_run_norm_arm -- equivalence_battery.m:110-155's own two-pass-then-iterate normalisation,
% transcribed as literally as this context allows (P66/P40 K3), shared across both shocks.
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

function m = cq_parse_labeled_line(line)
% cq_parse_labeled_line -- generic "label value" scraper for the M2/M3 report rows (register
% §1.-322's lesson: split()/[^\n]* over strsplit()/.*, so an empty field or a cross-line greedy
% match cannot silently shift another field). Matches a bare word directly followed by
% whitespace and a signed scientific-notation number -- immune to the surrounding "|" and
% "rer(100*s_gap+s_bar)" noise because those are not "word IMMEDIATELY followed by whitespace
% then a number" (the ")" or "+" breaks the adjacency).
tok = regexp(line, '(\w+)\s+([+-]?\d+\.?\d*[eE][+-]?\d+)', 'tokens');
m = containers.Map();
for k = 1:numel(tok)
    m(tok{k}{1}) = str2double(tok{k}{2});
end
end
