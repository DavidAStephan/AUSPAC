function info = build_joint_mce(opts)
% build_joint_mce — AUSPAC's FORWARD-EXPECTATIONS (MCE) variant, for perfect
% foresight. Register §1.-80 Phase 2. Runs with CWD = auspac/model/.
%
% WHAT IT IS. AUSPAC's R0 analogue is the backward VAR: every PAC expectation is a
% frozen h-vector over lagged states, which is why M_.maximum_lead = 0 and why the PF
% Phase-0 probe could prove PF ≡ backward exactly. Scoping §6.2 and §6.3 need the
% AUSPAC's analogue of production's R1/R2 — expectations that are model-consistent — and
% register §1.-68 ruled that those migrate as PF rather than as a stochastic MCE solve.
% This file builds that variant.
%
% THE SUBSTITUTION, and it is production's own m=1 recursion (au_pac.mod REGIME==1):
%
%     pac_expectation_pac_c = (1 - b0_c)*beta_pac*pac_expectation_pac_c(+1)
%                           + b0_c*(c_hat - c_hat(-1));
%
% i.e. the whole backward expectation block of a host — the `pe_*` component terms AND
% the growth-neutrality correction — collapses into ONE forward recursion on the
% composite target. That recursion is a CLOSED item in production (CLAUDE.md's
% do-not-re-litigate list, "the hand-rolled m=1 MCE recursion"), so it is ported, not
% redesigned.
%
% ⚠ THE TRANSFORM IS GENERATED FROM THE COMPILED BACKWARD MODEL, NOT HAND-WRITTEN.
% Ten PAC hosts would be ten chances to mistype a parameter name [RV1.7: the model carries SIX PAC hosts today, the six PE_MCE_* recursions], and a hand-copied
% variant is a snapshot that goes stale the moment a block is re-estimated — the
% doctrine Step 5's mint generator already established. Every host is PARSED out of
% `consumption_joint.mod` by its own shape:
%
%     diff(log(X)) = ec*(TARGET(-1) - log(X(-1))) + ar*diff(log(X(-1)))
%                    + <expectation terms> + res_X;
%
% and the expectation terms are IDENTIFIED, not assumed: a term qualifies if it names a
% `pe_*` auxiliary, a `pac_expectation_pac_*` variable, or a growth-neutrality
% correction. If the parse does not find exactly one EC term and at least one
% expectation term for a host, this errors rather than silently shipping a host with
% no expectation at all — which would look like a working model and be a different one.
%
% ⚠ beta is READ from the compiled ll model (`beta_pac` in
% auspac/ported/model_object.json), never typed.
%
% The `pe_*` equations are LEFT IN PLACE and become reporting-only: they still define
% their variables, the inversion machinery still sees them, and nothing reads them.
% Deleting them would change the variable set and with it every by-name mapping the
% probes rely on.

% R-B3(a) (register §1.-89 ruling, probe research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/): the
% FINANCIAL/FX extension of the transform. AUSPAC's 10y is ALREADY a 40-quarter
% expectations-hypothesis average — computed off the PERCEIVED policy law
% (au_i10y_i0/i1, DERIVED in blocks/financial.m from au_taylor_rho). Under perfect
% foresight the model-consistent path is available, so the extension replaces that
% expectation operator with the path itself:
%     AU_I10Y_GAP = (1/H) * sum_{h=0}^{H-1} AU_I_GAP(+h) + res_AU_I10Y      (Form A)
% H READ from the block report, never typed. AU_S_GAP and AU_RKB_GAP are NOT rewritten —
% they read the 10y contemporaneously and become forward-looking THROUGH it. Units:
% both objects are percent/quarter, so the sum carries no bridge; the x4 to annualised
% pp stays a REPORTING bridge in the exhibits. ⚠ The preprocessor reduces the leads to
% lead-1 auxiliaries (AUX_ENDO_LEAD_*), so M_.maximum_lead stays 1 while
% orig_maximum_endo_lead becomes H-1 — and the terminal column now binds on those
% auxiliaries (handled in pf_solve_auspac). opts.fin overrides FIN_DEFAULT below; the
% probe runs both settings and asserts the OFF setting is byte-identical to the
% pre-extension generator.
FIN_DEFAULT = true;   % ⭐ ROW 10.4 (2026-09-14): FIN inside the MCE-of-record -- production REGIME=1 runs pv_i forward; driver §8(4) leaves it to 10.4's
                      % MEASUREMENT (battery L86A). [superseded] 'OFF until rb3a_probe PASSES': rb3a's standing K0 KILL compares a 2026-08-22 before/
                      % archive (endo 373) against today's model (388) -- a stale vintage, not a finding about FIN; its K1-K5 FIN legs measured FEASIBLE (§1.-101).
% ⭐⭐⭐ ANCHOR_DEFAULT — au_omega_pibar = 0 in the FORWARD variant ONLY (2026-08-30).
% ⛔ THIS MAKES THE FORWARD AUSPAC DELIBERATELY DIFFER FROM PRODUCTION ON ONE COEFFICIENT, and
% it is the principal's call, recorded in PREREG_PF_ANCHOR_OMEGA0.md, not assumed here.
% WHY. consumption_joint.mod:1797 blends the fixed target with LAGGED REALIZED inflation at
% au_omega_pibar = 0.30, and :2109's wage law reads the anchor at au_w_anchor. That closes a
% loop -- realized pi down -> anchor down -> wage growth down -> nominal ULC down -> AU_PQ_O
% drift down -> the PV of target changes down -> realized pi down. MEASURED on the no-shock
% 2T=400 path: the anchor tracks (1-omega)*pi_ss + omega*pi_realized to +0.015 (so it FOLLOWS
% rather than leads), realized inflation starts at 1.12 %/q, overshoots the 0.625 target and is
% still falling at 0.149 by Q392, and AU_PQ_TARGET's four-window drift spread is 1.51 against
% 0.00-0.05 for the other five hosts. A PF solve needs a constant asymptotic drift to pin its
% terminal condition; that host has none.
% ⚠⚠ [superseded 2026-09-12, ledger row 7.5(iii)] THE TWO SPREADS IN THE SENTENCE ABOVE ARE THE
% 2026-08-30 MEASUREMENT AND BOTH ARE STALE. They are kept because they are the evidence the
% ANCHOR_DEFAULT decision was taken on and a historical record is not edited (CLAUDE.md) — but a
% reader must not carry them forward as the live state. LIVE, read from
% `auspac/probes/pf_phase2_report.txt`'s own four-window table (Q52-100 / Q152-200 / Q252-300 /
% Q348-396) rather than typed: AU_PQ_TARGET's spread is **0.11**, not 1.51, and the other five
% hosts run **0.00-0.13**, not 0.00-0.05 — so AU_PQ_TARGET is no longer the outlier the sentence
% describes; at this vintage it sits INSIDE the range of its peers. The decomposition in the same
% table shows why: AU_PQ_O, its trending half, tracks it at 0.11 while AU_PQ_HAT, its gap half,
% carries the 4.51. ⚖ THE DECISION IS NOT RE-OPENED HERE and ANCHOR_DEFAULT is untouched: this
% row is a disclosure, and whether a 0.11 spread still warrants the override is a measurement a
% Phase-10 row (10.2, the anchor under MCE) is scoped to take.
% ⚠ PRODUCTION IS NOT THEREBY WRONG. omega = 0.30 is its estimated de-anchoring weight and is
% harmless in a BACKWARD STOCHASTIC solve, where a slow loop never gets 400 quarters to run. It
% is the deterministic FORWARD solve that exposes it -- which is AUSPAC's whole purpose.
ANCHOR_DEFAULT = false;  % OFF until this probe records a PASS -- the FIN_DEFAULT idiom exactly
if nargin < 1 || ~isstruct(opts), opts = struct(); end
% ⭑ ROW 4b-M1 (2026-09-07): the ENV VERB, in this file's own idiom. R1 (§1.-343) authorises
% "K7/K8 read-only, FIN_DEFAULT NOT flipped" -- and until now there was NO WAY to run them with
% FIN on except by flipping the committed default, which the ruling forbids. That is the
% "the tool has no verb for the ruled operation" trap (§6.5, four times on 2026-09-07). The verb
% is added, exactly as AUSPAC_ANCHOR0 does for the anchor twelve lines below, so the TEST is
% explicit and reproducible while the committed default stays production-faithful.
%     AUSPAC_FIN=1 matlab -batch "run('auspac/probes/run_pf_battery.m')"
if ~isfield(opts, 'fin') || isempty(opts.fin)
    opts.fin = FIN_DEFAULT || strcmp(getenv('AUSPAC_FIN'), '1');
end
% ROW 4c-H1: opts.mode selects the OUTPUT OBJECT. 'mce' (DEFAULT, byte-identical to the
% pre-4c-H1 generator) = production's REGIME=1 analogue. 'hybrid' = production's REGIME=2
% analogue: the fin rewrite ON, the m=1 PAC rewrite SKIPPED, its OWN output file.
if ~isfield(opts, 'mode') || isempty(opts.mode), opts.mode = 'mce'; end
assert(any(strcmp(opts.mode, {'mce','hybrid'})), 'build_joint_mce: unknown mode ''%s''', opts.mode);
pac_on = strcmp(opts.mode, 'mce');
assert(pac_on || opts.fin, ['build_joint_mce: mode ''hybrid'' with fin=false is the shipped ' ...
       'backward auspac minus its PAC expectations, which is not an object this repo defines']);
% ⭑ The env var makes the TEST explicit and reproducible without flipping the committed
% default, which must stay production-faithful until a PASS is recorded:
%     AUSPAC_ANCHOR0=1 matlab -batch "run('auspac/probes/run_pf_battery.m')"
if ~isfield(opts, 'anchor') || isempty(opts.anchor)
    opts.anchor = ANCHOR_DEFAULT || strcmp(getenv('AUSPAC_ANCHOR0'), '1');
end

root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
src  = fullfile(root, 'model', 'consumption_joint.mod');
if pac_on
    dst = fullfile(root, 'model', 'consumption_joint_mce.mod');
else
    dst = fullfile(root, 'model', 'consumption_joint_hyb.mod');   % NEVER the fin-OFF file of record
end
assert(isfile(src), 'build_joint_mce: run build_joint first (%s missing)', src);

PJ    = jsondecode(fileread(fullfile(root, '..', 'auspac', 'ported', 'model_object.json')));
beta  = PJ.param(find(strcmp({PJ.param.name}, 'beta_pac'), 1)).value;
% ROW 9.2: production's forward-UIP constants, READ. beta_uip is compiled; rho_pv_anchor is assigned only under production's
% forward macro branch and so is absent from the object -- read from its single assignment in au_pac.mod, asserted once.
beta_uip = PJ.param(find(strcmp({PJ.param.name}, 'beta_uip'), 1)).value;
assert(isscalar(beta_uip) && beta_uip > 0 && beta_uip < 1, 'build_joint_mce ROW 9.2: beta_uip not read from model_object.json');
auptxt = fileread(fullfile(root, '..', 'archive', 'au_pac.mod'));
tkr = regexp(auptxt, '(?m)^rho_pv_anchor\s*=\s*([0-9.eE+-]+)\s*;', 'tokens');
assert(numel(tkr) == 1, 'build_joint_mce ROW 9.2: expected ONE rho_pv_anchor assignment in au_pac.mod, found %d', numel(tkr));
rho_pv_anchor = str2double(tkr{1}{1});

txt   = fileread(src);
lines = strsplit(txt, newline);

% ---- 1. find the PAC hosts and parse each one -----------------------------------
isexp = @(t) contains(t, 'pe_') || contains(t, 'pac_expectation_pac_') ...
          || contains(t, 'growth_neutrality_correction');
% ⭐ ROW 4b-M5 (2026-09-03, T18, register §1.-293): each host's TREND HALF is READ off its own
% growth-neutrality term `pac_<x>_growth_neutrality_correction*diff(<TREND>(-1))` before that term
% is stripped below, and travels in info.trend so pf_termpe can pin PE* to the drift of the
% object production itself declares the host must grow with (never a typed rate, never a
% hand-maintained table). Every host carries one (six, measured); a host without one is an
% assertion failure, not a silent fallback. ⚠ The GENERATED .mod TEXT IS UNCHANGED by this
% (R-B3(a)'s K0 compares it byte-for-byte to the archive).
hosts = struct('name', {}, 'line', {}, 'lhsvar', {}, 'ec', {}, 'target', {}, 'pe', {}, 'trend', {});
for i = 1:numel(lines)
    L = lines{i};
    if ~contains(L, '=') || startsWith(strtrim(L), '['), continue; end
    lhs = strtrim(extractBefore(L, '='));
    if ~startsWith(lhs, 'diff(log('), continue; end
    rhs = extractAfter(L, '=');
    tk = regexp(rhs, '(\w+)\*\((\w+)\(-1\)-log\((\w+)\(-1\)\)\)', 'tokens', 'once');
    if isempty(tk), continue; end
    terms = strsplit(regexprep(strtrim(rhs), ';$', ''), '+');
    petms = terms(cellfun(isexp, terms));
    if isempty(petms), continue; end
    tr = regexp(rhs, '_pac_growth_neutrality_correction\*diff\((\w+)\(-1\)\)', 'tokens', 'once');
    assert(~isempty(tr), ...
        'build_joint_mce: host %s carries no growth-neutrality term, so its trend half cannot be read (row 4b-M5)', tk{3});
    h = struct('name', tk{3}, 'line', i, 'lhsvar', lhs, ...
               'ec', tk{1}, 'target', tk{2}, 'pe', {petms}, 'trend', tr{1});
    hosts(end+1) = h; %#ok<AGROW>
end
% P64 (R3): the floor is 6, not 8 — three of production's ten "hosts" were never PAC blocks
% (wages re-specified as production's Phillips curve at P58; exports and imports as
% production's growth-form ECMs at P64), so the joint model legitimately carries 7 PAC hosts.
% P66 lowers this again: government consumption is production's ECM too, so SIX of
% production's ten "hosts" were never PAC blocks (wages P58, exports+imports P64, govt P66).
assert(numel(hosts) >= 5, ...
    'build_joint_mce: parsed only %d PAC hosts — the generated .mod shape has moved', numel(hosts));

% ---- 2. rewrite each host and append its forward recursion -----------------------
% ROW 4c-H1: in 'hybrid' mode (pac_on = false) the m=1 PAC rewrite is SKIPPED entirely —
% the loop body still executes shape validation via the host PARSE above, but nrw = 0
% means it writes nothing: no host line is touched, no PE_MCE_ variable is declared.
nrw = numel(hosts); if ~pac_on, nrw = 0; end
newvars = cell(nrw,1);
gnF06 = cell(0,2);   % ROW MC7: the MCE growth-neutrality parameters (name, assignment)
neweqs  = cell(nrw,1);
for k = 1:nrw
    h  = hosts(k);
    pv = sprintf('PE_MCE_%s', h.name);
    L  = lines{h.line};
    % drop every expectation term, then splice in the single forward one
    for j = 1:numel(h.pe)
        L = strrep(L, ['+' strtrim(h.pe{j})], '');
        L = strrep(L, strtrim(h.pe{j}), '');
    end
    L = regexprep(L, '\+\s*\+', '+');
    % ROW MC7 (register 1.-1223; review 2026-11-29 finding F06; reverses R57 in part): the forward host keeps a growth-neutrality term, c = 1 - own lags - ec/(1 - beta*(1-ec)), on the trend the
    % backward host's own term reads (h.trend); the price host has row WP3's term on AU_PITAR_DEV instead.
    gnt = '';
    % AU_L_MKT is LEFT OUT (the principal, 2026-11-30, register 1.-1225): its trend AU_L_O nets non-market employment off trend employment, so the term read a cyclical movement (register 1.-1224).
    mc7only = getenv('AUSPAC_MC7_ONLY');   % DIAGNOSTIC (register 1.-1224): a comma list of hosts that keep the term ('none' = no host); unset = all four
    if ismember(h.name, {'AU_HH_COR', 'AU_IB_M', 'AU_IB_NM', 'AU_IH'}) && (isempty(mc7only) || ismember(h.name, strsplit(mc7only, ',')))
        lg = unique(regexp(L, '\w+_pac_L\d+', 'match'), 'stable');
        assert(~isempty(lg), 'build_joint_mce F06: host %s carries no own-lag coefficient', h.name);
        gp = ['au_gn_mce_' lower(h.name(4:end))]; ex = '';
        if strcmp(h.name, 'AU_HH_COR'), ex = ' - alpha_c_wb*au_cwg_on'; end
        gnF06(end+1, :) = {gp, sprintf('%s = 1 - (%s) - %s/(1 - %.17g*(1 - %s))%s;   // ROW MC7 (register 1.-1223): MCE growth neutrality of %s', gp, strjoin(lg, ' + '), h.ec, beta, h.ec, ex, h.name)}; %#ok<AGROW>
        gnt = sprintf('+%s*diff(%s(-1))', gp, h.trend);
    end
    L = strrep(L, ['+res_' h.name], ['+' pv gnt '+res_' h.name]);
    assert(contains(L, pv), 'build_joint_mce: could not splice %s into its host', pv);
    lines{h.line} = L;
    newvars{k} = pv;
    neweqs{k}  = sprintf(['\t[blockname='''',name=''%s'']\n\t%s =  (1-%s)*%.16g*%s(+1)' ...
                          ' + %s*(%s - %s(-1));\n'], ...
                         pv, pv, h.ec, beta, pv, h.ec, h.target, h.target);
end

% ---- 2b. R-B3(a): the financial/FX extension (Form A, explicit leads) -------------
fin = struct('on', logical(opts.fin), 'H', NaN, 'line', 0, 'eq', '');
if opts.fin
    rep = fileread(fullfile(root, 'blocks', 'financial_block_report.txt'));
    tkH = regexp(rep, 'H = (\d+) quarters', 'tokens', 'once');
    assert(~isempty(tkH), 'build_joint_mce: the EH horizon H is not in financial_block_report.txt');
    fin.H = str2double(tkH{1});
    % ⭐⭐⭐ ROW 7.6 (2026-09-12): THE ANCHOR CARRIES THE TERM-PREMIUM TERM AND SO DOES THE
    % REWRITE. Row 7.6 landed `+AU_TP_GAP` in financial.mod's backward AU_I10Y_GAP (production's
    % own `i_10y_eh = pv_i + tp + cp_gap`, au_pac.mod:2833), which moved this exact-match anchor.
    % ⛔ THE ASSERT BELOW FIRED AND THAT IS THE GUARD WORKING: it refused to rewrite a line whose
    %    shape it no longer recognised rather than silently matching something else. The fix is
    %    the anchor and the replacement, not the assert.
    % ⚖ AND THE PREMIUM MUST SURVIVE THE REWRITE. What Form A replaces is the PERCEIVED-AR
    %    approximation to `pv_i` -- the expected-policy-path half -- with the model-consistent
    %    EH average. The term premium is a SEPARATE additive term in production's own identity and
    %    is VAR/exogenous in all three regimes by the driver's own bounding device (C). Dropping
    %    it here would make the forward 10-y regime-INCONSISTENT with the backward one and would
    %    silently disable the `eps_tp` arm under HY and MCE -- which is exactly what the first
    %    L50A class table showed: every HY `eps_tp` leg reading +0.0000 because the hybrid model
    %    in that run predated the term.
    % The anchor accepts BOTH shapes so this generator still runs against a pre-7.6 block.
    % ⭐⭐⭐ ROW 8.2 (2026-09-13, register §1.-416): the anchor accepts the BELIEF-CORE PV law too.
    % Form A replaces whatever the BACKWARD law is with the forward 40-quarter EH average (driver §3's
    % table: R0 gets the belief-core PV, HY/MCE get Form A), so only the ANCHOR moves -- the
    % REPLACEMENT below is untouched. Row 8.2 turns the backward law into `AU_I10Y_GAP = AU_PV_I
    % [+AU_TP_GAP] + res_AU_I10Y`, and without this the generator asserted "found 0 -- the block shape
    % has moved", which is row 7.6's design working (it asserts rather than mis-rewriting).
    % ⚠ NARROWED 2026-09-13 AFTER CHECK T FAILED THIS VERY COMMENT. [superseded] "Under HY/MCE the
    % AU_PV_I equation then has NO READER" -- that OVER-CLAIMED, and the generated files say so:
    % consumption_joint_hyb.mod declares and defines AU_PV_I with NO reader (this rewrite removed it),
    % while consumption_joint_mce.mod still carries `AU_I10Y_GAP = AU_PV_I+AU_TP_GAP+res_AU_I10Y;`.
    % The reason is that the MCE file of record is built FIN-OFF (FIN_DEFAULT = false; Check MF reports
    % "on-disk form (fin-OFF)") and this rewrite runs ONLY when fin is on.
    % ⚪ [superseded 2026-10-27, RV1.7] FIN_DEFAULT is TRUE since ROW 10.4 (line ~62): the MCE file of record is built FIN-ON and carries
    % Form A, AU_I10Y_GAP = (1/40)*sum AU_I_GAP(+k) + AU_TP_GAP + res_AU_I10Y (Check MF: 'on-disk form (Form-A)'). The two sentences above are history.
    % ⇒ TRUE CLAIM: in any FIN-ON build -- which is the HY exhibit's -- AU_PV_I loses its only reader.
    % Production goes further and does not emit the VAR literal at all under its forward branch
    % (au_pac.mod:2821-2830, `@#if PVMODE_i == 0`). Left to the dead-name / zero-loaded guards to
    % report rather than pre-empted here.
    pat = ['^\s*AU_I10Y_GAP\s*=\s*(au_i10y_i0\*AU_I_GAP\+au_i10y_i1\*AU_I_GAP\(-1\)|AU_PV_I)' ...
           '(\+AU_TP_GAP)?\+res_AU_I10Y;\s*$'];
    hit = find(~cellfun(@isempty, regexp(lines, pat, 'once')));
    assert(numel(hit) == 1, ...
        'build_joint_mce: expected exactly one perceived-law AU_I10Y_GAP equation, found %d — the block shape has moved', numel(hit));
    has_tp = ~isempty(regexp(lines{hit}, 'AU_TP_GAP', 'once'));
    terms = cell(1, fin.H);
    terms{1} = 'AU_I_GAP';
    for h = 1:fin.H-1, terms{h+1} = sprintf('AU_I_GAP(+%d)', h); end
    tptail = '';
    if has_tp, tptail = '+AU_TP_GAP'; end
    % ⭐ R366 (register §1.-1059, R371/R372 §1.-1061, RVQ5): the NEUTRAL-RATE leg, as Form A's own construction -- the H-quarter expected average of
    % (AU_IBAR(+h) - au_iss_dom), the model-consistent counterpart of R0's unit-loading belief leg 1.0*(AU_IBAR(-1)-au_iss_dom) in AU_PV_I
    % (the +1 PV restriction, closed, untouched). Without it a neutral-rate move reached the 10-year in R0 only (RV3 Tier 0 (A): +1.00 vs -0.003).
    ibt = cell(1, fin.H); ibt{1} = '(AU_IBAR-au_iss_dom)';
    for h = 1:fin.H-1, ibt{h+1} = sprintf('(AU_IBAR(+%d)-au_iss_dom)', h); end
    fin.eq = sprintf('\tAU_I10Y_GAP =  (1/%d)*(%s)+(1/%d)*(%s)%s+res_AU_I10Y;', fin.H, strjoin(terms, '+'), fin.H, strjoin(ibt, '+'), tptail);
    lines{hit} = fin.eq;
    fin.line = hit;
    assert(~contains(fin.eq, 'au_i10y_'), 'build_joint_mce: the perceived EH weights survived the rewrite');
    % ⭐⭐ ROW 9.2 (2026-09-14, register §1.-425): THE FORWARD UIP PV in every FIN-ON build -- production's own REGIME=2 branch
    % (au_pac.mod:2866-2868), which is WP2965 Eq 10's one-period UIP jumper solved forward. The belief-state literal (row 8.4) stays
    % the R0 law; here it is REPLACED, never summed with. Premium stays res_AU_S_GAP, foreign block exogenous (device C).
    patu = '^\s*AU_PV_I_UIP\s*=.*;\s*$';
    hitu = find(~cellfun(@isempty, regexp(lines, patu, 'once')));
    assert(numel(hitu) == 1, 'build_joint_mce ROW 9.2: expected exactly one AU_PV_I_UIP equation, found %d', numel(hitu));
    diffu = '(AU_I_GAP-(AU_I_US-AU_IBAR_US))';
    % ⭐ ROW RI.B (2026-10-11, register §1.-790, PREREG_RI_B.md): the UIP PV prices the rate differential WITHOUT the slow anchor. The
    % reference's rho_pv_anchor = 0.995 (half-life ~138 q) exists to extract PARKED components under permanent shocks; on the dd model the
    % differential is already net of the inflation target (AU_I_AU = AU_I_GAP + AU_IBAR + AU_PITAR_EFF) and parks at <= 0.003 pp_ann on the
    % walled permanent arms (LR1/LR2/LR4), while under a transitory shock the anchor's memory WAS the forward RER's late tail (126-153 per cent of
    % the RER at Q100-Q190 under W2's +100 bp; RER late/peak 4.8e-2) and absorbed 10-30 per cent of the cyclical FX pricing by Q8-Q20 (RI.B
    % evidence ri_b_mce_legs_*). AU_PV_ANCHOR_UIP stays DEFINED but UNREAD BY THE PV -- disclosed, not deleted (AU_PV_ANCHOR_U precedent).
    lines{hitu} = sprintf('\tAU_PV_I_UIP =  (1-%.16g)*%s+%.16g*AU_PV_I_UIP(+1);', beta_uip, diffu, beta_uip);
    fin.uipvars = {'AU_PV_ANCHOR_UIP'};
    fin.uipeqs  = {sprintf(['\t[blockname='''',name=''AU_PV_ANCHOR_UIP'']\n\tAU_PV_ANCHOR_UIP =  %.16g*AU_PV_ANCHOR_UIP(-1)' ...
                            '+(1-%.16g)*%s;\n'], rho_pv_anchor, rho_pv_anchor, diffu)};
    fin.uipline = hitu;
    % ROW EU (R475, register §1.-1208): the expected inflation-gap differential of the real-rate UIP term, EX-ANTE, by the same forward recursion
    % (R0's belief literal is REPLACED, never summed with). The gap to the TARGET: AU_I_GAP is the rate net of the target, not of the trend belief.
    hitp = find(~cellfun(@isempty, regexp(lines, '^\s*AU_PV_PID\s*=.*;\s*$', 'once')));
    assert(numel(hitp) <= 1, 'build_joint_mce ROW EU: expected at most one AU_PV_PID equation, found %d', numel(hitp));
    if ~isempty(hitp), lines{hitp} = sprintf('\tAU_PV_PID =  (1-%.16g)*(AU_PI_GAP_TAR(+1)-AU_PI_US_GAP(+1))+%.16g*AU_PV_PID(+1);', beta_uip, beta_uip); end
    % ⭐ ROW UF (2026-11-26, register §1.-1210, R478 PROVISIONAL; programme SW stages S9-S11): FR-BDF's expected real short-rate spread,
    % DISCOUNTED at beta_uip 0.92 (as R0's literal), MODEL-CONSISTENT, in both forward regimes. The R0 belief literal (apply_review_rows ROW UF) is
    % REPLACED, never summed with, by its forward recursion AU_PV_FRB = (i - i*) - (pi(+1) - pi*(+1)) + beta_uip*AU_PV_FRB(+1), the inflation gap
    % to the TARGET as row EU's AU_PV_PID. ⛔ [superseded 2026-11-26, the second build] the UNDISCOUNTED recursion: it failed W1 (the grown
    % no-shock solve diverged) and W3e (horizon witness 0.78) at UF3, accumulating any non-zero spread over the whole horizon. The legs,
    % the premium and the mining slot are R0's: the three regimes differ in the expectation only. The AU_PV_ name gives it pf_solve_auspac's zero
    % pin at T+1 (the sum beyond the horizon is zero); X_AU_FRBREF is the forward model's own no-shock path's sum (pf_emref_attach, au_frs_on off
    % on that path). ⛔ [superseded 2026-11-26, the first build of this row] the forward NOMINAL UIP (ECB-(RE)BASE eq. 10, AU_DE_L(+1) = AU_SPR -
    % AU_S_PREM, the equilibrium held): it FAILED forward wall W3e at UF2. The horizon-invariance witness moved 5.48e-2 of the hosts' peak between
    % T* 320 and 380, against a bar of 5.93e-5 (evidence/UF2_pf_gates.txt). With no level anchor the nominal rate is a unit root, and its impact
    % jump prices a terminal that NFA's slow adjustment (stages/S10.md: settled by about Q800) has not reached at Q320-380.
    hpv = find(~cellfun(@isempty, regexp(lines, '^\s*AU_PV_FRB\s*=.*;\s*$', 'once')));
    assert(numel(hpv) <= 1, 'build_joint_mce ROW UF: expected at most one AU_PV_FRB equation, found %d', numel(hpv));
    if ~isempty(hpv)
        % THE REFERENCE NETS THE FLOW, not the sum (MEASURED, chain UF4: netting the sum, as R0 does, failed W1 and W3e). A forward sum's value
        % depends on the path beyond any horizon, so a sum taken from the 2T reference path disagrees with a shorter solve's own T+1 pin, and a
        % longer solve holding it past 2T kinks there (AU_IB_M's target growth peaked in the last window, rho2 1.00000). Netting the flow
        % (stage S9's forward C, the device S8's UIP used) makes the sum exactly zero along the reference path at any horizon. X_AU_FRBREF is
        % therefore the reference path's own FLOW in the forward files (pf_emref_attach) and its literal SUM in R0 (auspac_baseline).
        lines{hpv} = sprintf('\tAU_PV_FRB =  ((AU_I_GAP-(AU_I_US-AU_IBAR_US))-(AU_PI_GAP_TAR(+1)-AU_PI_US_GAP(+1))-X_AU_FRBREF)+%.16g*AU_PV_FRB(+1);', beta_uip);
        hsf = find(~cellfun(@isempty, regexp(lines, '^\s*AU_S_GAP\s*=.*;\s*$', 'once')));
        assert(numel(hsf) == 1 && numel(strfind(lines{hsf}, '(AU_PV_FRB-X_AU_FRBREF)')) == 1, 'build_joint_mce ROW UF: the AU_S_GAP line does not read (AU_PV_FRB-X_AU_FRBREF) once');
        lines{hsf} = strrep(lines{hsf}, '(AU_PV_FRB-X_AU_FRBREF)', 'AU_PV_FRB');
        fprintf('build_joint_mce ROW UF: AU_PV_FRB (the expected real-spread sum) by its forward recursion, discounted at %.4g, its flow net of the reference path''s\n', beta_uip);
    end
    kxu = find(strcmp(strtrim(lines), 'X_AU_BSYUSREF'));   % ROW UIP (programme A3): the row's one reader is the R0 literal replaced above; a declared, unused varexo is a Dynare error
    assert(numel(kxu) <= 1, 'build_joint_mce ROW UIP: expected at most ONE X_AU_BSYUSREF declaration, found %d', numel(kxu)); lines(kxu) = [];
end

% ---- ROW 10.1 (2026-09-14): PERMANENT INCOME FORWARD in 'mce' mode -- production REGIME=1's pv_yh branch (au_pac.mod:2755),
% WP2965 Eq 16. One reader (AU_HH_TARGET), replaced in place. beta_c READ, never typed.
if pac_on
    beta_c = PJ.param(find(strcmp({PJ.param.name}, 'beta_c'), 1)).value;
    assert(isscalar(beta_c) && beta_c > 0 && beta_c < 1, 'build_joint_mce ROW 10.1: beta_c not read');
    hyh = find(~cellfun(@isempty, regexp(lines, '^\s*AU_PV_YH\s*=.*;\s*$', 'once')));
    assert(numel(hyh) == 1, 'build_joint_mce ROW 10.1: expected exactly one AU_PV_YH equation, found %d', numel(hyh));
    lines{hyh} = sprintf('\tAU_PV_YH =  (1-%.16g)*AU_YH_RATIO+%.16g*AU_PV_YH(+1);', beta_c, beta_c);
    % ⭐ R370 (register §1.-1059, RVQ6): FULL MCE's dwelling real rates deflate by MODEL-CONSISTENT expected inflation. DW1 (§1.-784) reads the
    % belief layer's AU_BS_PI_GAP(-1) (+ the no-shock wedge) as the expected inflation of each lagged real rate; under perfect foresight
    % the expectation formed at t-1 of quarter t's inflation is AU_PI_GAP itself. HY keeps the belief form (it keeps belief expectations).
    dwl = '(au_dwei_on*(AU_BS_PI_GAP(-1)+X_AU_PIWEDGE_L)+(1-au_dwei_on)*AU_PI_GAP(-1))';
    % ⭐ ROW DW2 (R454 item 2, register §1.-1190): the expectation is carried as a STATE, AU_PIE_DW = AU_PI_GAP(+1), and the laws read its lag.
    % [superseded 2026-11-19, ROW DW2] the laws read AU_PI_GAP itself: right in every quarter but the one a surprise lands in, where the shock
    % quarter's realised inflation was read as if expected the quarter before (register §1.-1188 read 3: a cost push gave a real rate of
    % -1.87 pp nobody held and MCE dwellings ROSE). With the state the shock quarter reads the expectation held before the shock (its initial
    % column: the launch quarter's realised gap, R0's own quarter-1 value, set in pf_solve_auspac); every later quarter is the old form.
    dwn = '(au_dwei_on*AU_PIE_DW(-1)+(1-au_dwei_on)*AU_PI_GAP(-1))';
    ndw = sum(cellfun(@(l) numel(strfind(l, dwl)), lines));
    assert(ndw == 4, 'build_joint_mce R370: expected DW1''s lagged deflator in exactly 4 equations (AU_UC_TREND, AU_DLN_PH; AU_IH_HAT and pe_ih_hat since ROW IHE, register 1.-1234), found %d', ndw);
    lines = strrep(lines, dwl, dwn);
    kxw = find(strcmp(strtrim(lines), 'X_AU_PIWEDGE_L'));   % R370: its two readers are gone in MCE, and a declared, unused varexo is a Dynare error
    assert(numel(kxw) == 1, 'build_joint_mce R370: expected ONE X_AU_PIWEDGE_L declaration, found %d', numel(kxw)); lines(kxw) = [];
    newvars = [newvars(:); {'AU_PIE_DW'}];   % ROW DW2: declared and defined with the PAC states below
    neweqs  = [neweqs(:); {sprintf('\t[blockname='''',name=''AU_PIE_DW'']\n\tAU_PIE_DW =  AU_PI_GAP(+1);\n')}];
    nrw     = numel(newvars);
    % ⭐ REVIEW ROW 4.1 (register §1.-1173): the consumption target's real rate, the same doctrine. apply_review_rows.m put the belief
    % layer's expected inflation (+ the no-shock wedge) in AU_HH_TARGET; under perfect foresight the expectation formed in quarter t of
    % next quarter's inflation is AU_PI_GAP(+1). HY keeps the belief form.
    cwl = '(au_cei_on*(AU_BS_PI_GAP+X_AU_PIWEDGE)+(1-au_cei_on)*AU_PI_GAP)';
    ncw = sum(cellfun(@(l) numel(strfind(l, cwl)), lines));
    kxc = find(strcmp(strtrim(lines), 'X_AU_PIWEDGE'));
    % the row is all or nothing: one reader with one declaration, or neither (a joint built before the row, which Tier D's record panel solves)
    assert((ncw == 1 && numel(kxc) == 1) || (ncw == 0 && isempty(kxc)), 'build_joint_mce ROW 4.1: the contemporaneous expected-inflation deflator has %d reader(s) and %d X_AU_PIWEDGE declaration(s); expected 1 and 1, or 0 and 0', ncw, numel(kxc));
    if ncw == 1
        lines = strrep(lines, cwl, '(au_cei_on*AU_PI_GAP(+1)+(1-au_cei_on)*AU_PI_GAP)'); lines(kxc) = [];
        % ROW MC11 (register 1.-1227): the R0 expectation term pe_pi_gap reads the same leg a quarter earlier (apply_review_rows.m). No MCE host reads that term (its recursion replaces it), and
        % X_AU_PIWEDGE is no longer declared here, so the line goes back to the form before the row.
        mc11l = '(au_cei_on*(AU_BS_PI_GAP(-1)+X_AU_PIWEDGE_L)+(1-au_cei_on)*AU_PI_GAP(-1))'; nmc11 = sum(cellfun(@(l) numel(strfind(l, mc11l)), lines));
        assert(nmc11 <= 1, 'build_joint_mce ROW MC11: the lagged expected-inflation leg has %d readers, expected at most 1', nmc11);
        lines = strrep(lines, mc11l, 'AU_PI_GAP(-1)');
    end
end

% ⭐ ROW RV5 (RDP review 2026-12-02, comment 30, D5; register 1.-1236). FULL MCE's consumption labour-income leg reads the growth of effective labour
% with NO reference. Row MC7's growth-neutrality coefficient subtracts alpha_c_wb (au_gn_mce_hh_cor = 1 - lags - b0/(1-0.98(1-b0)) - alpha_c_wb*au_cwg_on),
% which is right on a trend step only if the labour leg supplies alpha_c_wb of the trend's growth; with the leg read against X_AU_DELSREF (the no-shock
% path's own lagged change) it supplied NOTHING on the no-shock path, so the host's growth terms supplied 0.82 of the target's trend growth there and the
% error-correction term had to close a standing gap. Without the reference the leg supplies alpha_c_wb x the growth of effective labour on EVERY path, so
% the coefficient is right on the no-shock path and on the trend steps alike. R0 and HY keep the gap form (their hosts carry no MC7 term).
% [superseded: the MCE leg read au_cwg_on*(diff(AU_ELS_L(-1))-X_AU_DELSREF), as R0's]
if pac_on
    rv5o = 'au_cwg_on*(diff(AU_ELS_L(-1))-X_AU_DELSREF)';
    nrv5 = sum(cellfun(@(l) numel(strfind(l, rv5o)), lines));
    kxd = find(strcmp(strtrim(lines), 'X_AU_DELSREF'));
    assert((nrv5 == 1 && numel(kxd) == 1) || (nrv5 == 0 && isempty(kxd)), 'build_joint_mce ROW RV5: the labour leg has %d reader(s) of X_AU_DELSREF and %d declaration(s); expected 1 and 1 (or 0 and 0, a joint built before row CW)', nrv5, numel(kxd));
    if nrv5 == 1
        assert(sum(cellfun(@(l) numel(regexp(l, '(?<![A-Za-z0-9_])X_AU_DELSREF(?![A-Za-z0-9_])')), lines)) == 2, 'build_joint_mce ROW RV5: X_AU_DELSREF has a reader other than the consumption host');
        lines = strrep(lines, rv5o, 'au_cwg_on*diff(AU_ELS_L(-1))'); lines(kxd) = [];
        fprintf('build_joint_mce ROW RV5: the MCE consumption labour leg reads diff(AU_ELS_L(-1)) with no reference (X_AU_DELSREF dropped)\n');
    end
end

% ---- 3. declare the new endogenous and append the equations ---------------------
% ROW 9.2: the forward-UIP anchor state joins the PAC newvars (it exists in EVERY FIN-ON build, including 'hybrid' where nrw = 0).
if fin.on && isfield(fin, 'uipvars')
    newvars = [newvars(:); fin.uipvars(:)];
    neweqs  = [neweqs(:);  fin.uipeqs(:)];
    nrw     = numel(newvars);
end
% ---- ROW 10.2 (2026-09-14): WAGE-SLACK PV FORWARD in 'mce' mode -- production REGIME=1's pv_u_gap_mce (au_pac.mod:2701-2703).
% AU_PV_U is in pv_u_gap units, FRACTION (the literal reads 0.0633*AU_U_GAP(-1)/100), so the PERCENT gap enters with a VISIBLE /100 bridge.
% rho_pv_anchor is assigned only under production's forward macro branch (absent from model_object.json): READ from its single assignment.
if pac_on
    beta_w = PJ.param(find(strcmp({PJ.param.name}, 'beta_w'), 1)).value;
    assert(isscalar(beta_w) && beta_w > 0 && beta_w < 1, 'build_joint_mce ROW 10.2: beta_w not read');
    if ~exist('rho_pv_anchor', 'var')
        tkr2 = regexp(fileread(fullfile(root, '..', 'archive', 'au_pac.mod')), '(?m)^rho_pv_anchor\s*=\s*([0-9.eE+-]+)\s*;', 'tokens');
        assert(numel(tkr2) == 1, 'build_joint_mce ROW 10.2: expected ONE rho_pv_anchor assignment in au_pac.mod, found %d', numel(tkr2));
        rho_pv_anchor = str2double(tkr2{1}{1});
    end
    hpu = find(~cellfun(@isempty, regexp(lines, '^\s*AU_PV_U\s*=.*;\s*$', 'once')));
    assert(numel(hpu) == 1, 'build_joint_mce ROW 10.2: expected exactly one AU_PV_U equation, found %d', numel(hpu));
    % ⭐ ROW 10.2r (2026-09-15): the slack is REFERENCED to the no-shock path X_AU_UREF (pf_uref_auspac), behind the visible switch au_pvu_live.
    % ⭐⭐⭐ ROW N2.2g (2026-09-19, principal's direction): ECB-MC's WAGE-SLACK FORM, behind AUSPAC_WAGE_SLACK.
    % ECBMC_APPENDIX_E_F_REFERENCE.md:318 -- ECB-MC's wage Phillips reads a CURRENT LAGGED unemployment gap
    % (-0.0921*DE_G_R_LUN(-1)), NOT a present value. It uses PV machinery freely elsewhere (_VE) but in this
    % equation over the WAGE GAP's own forward expectation (:317), never over the slack; and no slack anchor or
    % reference path is recorded (:328's anchor is the INFLATION target). The whole anchor/reference stack here
    % exists only because of the PV form: a PV at beta_w=0.98 amplifies a PARKED input by 1/(1-beta_w) = 50x.
    % ⭐ ECB-MC's form IS this PV with the forward recursion and the anchor stripped, keeping the current term --
    % so the WAGE EQUATION AND EVERY COEFFICIENT IN IT ARE UNTOUCHED, and the implied direct slack coefficient
    % au_w_kappa*(1-beta_w)/100 = 0.05798 is exactly the IMPACT-PRESERVING value: DERIVED, NOT FITTED.
    % ⚠ ECB-MC's own 0.0921 sits on a GAP-equation LHS, not a growth LHS -- NOT unit-transferable; that it lands
    % in the same order of magnitude is corroboration, not the source.
    % ⚠ AU_PV_ANCHOR_U and X_AU_UREF stay DEFINED but become UNREAD BY THE PV -- disclosed, not deleted.
    % ⭐ pf_solve_auspac's AU_PV_U terminal block keys off M_.lead_lag_incidence(end,.) > 0 (:306-308), so with the
    % lead gone it skips ITSELF -- no solver change needed.
    % ⚖ ROW N2.2g ADOPTED 2026-09-21 (R74, register §1.-496): the DEFAULT is now 'ecbmc'; AUSPAC_WAGE_SLACK=pv rebuilds the PV/anchor/reference
    % form as a control. MEASURED on the N3.3 build (mini N22G2, MCE only -- R0/HY are untouched by this branch): eps_s 6 -> 2 wall failures (both
    % real-wage rows, the fiscal gap and investment heal), supply arms 1/0 -> 1/1 (AU_K 0.943, CONVERGING under R75: 0.987 at Q400), LR4 7 -> 9
    % (real-wage rows heal, four marginal rows at -0.05..-0.06 join). ⚠ DISCLOSED: the no-shock u-gap reads -0.225 pp AT Q200, a TERMINAL
    % artefact confined to the last ~10 quarters (+0.019 @Q160, +0.012 @Q180, -0.028 @Q190; at T=400 the SAME quarter Q200 reads +0.023).
    wslack = getenv('AUSPAC_WAGE_SLACK'); if isempty(wslack), wslack = 'ecbmc'; end
    assert(any(strcmp(wslack, {'ecbmc','pv'})), 'build_joint_mce: AUSPAC_WAGE_SLACK must be ''ecbmc'' (default) or ''pv''');
    if strcmp(wslack, 'ecbmc')
        lines{hpu} = sprintf('\tAU_PV_U =  (1-%.16g)*au_pvu_live*AU_U_GAP(-1)/100;', beta_w);
        % ⚠ PJ is PRODUCTION's parse, where this parameter is called kappa_w -- AUSPAC renames it au_w_kappa.
        % My first draft looked up the AUSPAC's name, got an empty index, and a COSMETIC diagnostic took the whole
        % build down. Guarded now: the message degrades, the build never does.
        ikw = find(strcmp({PJ.param.name}, 'kappa_w'), 1);
        if isempty(ikw)
            fprintf('build_joint_mce ROW N2.2g: ECB-MC wage-slack form -- AU_PV_U reads a CURRENT LAGGED u-gap (k_dir not reported: kappa_w absent from PJ)\n');
        else
            fprintf('build_joint_mce ROW N2.2g: ECB-MC wage-slack form -- AU_PV_U reads a CURRENT LAGGED u-gap (no PV, no anchor, no reference); implied k_dir = %.5f\n', ...
                    PJ.param(ikw).value * (1-beta_w) / 100);
        end
    else
    lines{hpu} = sprintf('\tAU_PV_U =  (1-%.16g)*(au_pvu_live*(AU_U_GAP-X_AU_UREF)/100-AU_PV_ANCHOR_U)+%.16g*AU_PV_U(+1);', beta_w, beta_w);
    end
    newvars = [newvars(:); {'AU_PV_ANCHOR_U'}];
    neweqs  = [neweqs(:); {sprintf(['\t[blockname='''',name=''AU_PV_ANCHOR_U'']\n\tAU_PV_ANCHOR_U =  %.16g*AU_PV_ANCHOR_U(-1)' ...
                                    '+(1-%.16g)*au_pvu_live*(AU_U_GAP-X_AU_UREF)/100;\n'], rho_pv_anchor, rho_pv_anchor)}];
    wagepv_ref = true;
    % ---- ROW 10.2m (2026-09-15): production's LIVE employment target under MCE (au_pac.mod:2199 n_hat = ... + (yhat_nm_dem/w_qn_nm)*a_n_y
    % + (ln_rw_level/100)*a_n_rw), referenced like the wage PV (R62), weighted by production's MARKET employment share (its n_hat drives only the
    % market clone), all READ. Measured need: the MCE Okun ratio was 0.11 vs production 0.48 (§1.-439).
    % ⭐ ROW SP.C2 (R212, register §1.-809): the live target is the HOURS host's (AU_L_HAT); the full cyclical requirement, no theta_h.
    hnh = find(~cellfun(@isempty, regexp(lines, '^\s*AU_L_HAT\s*=.*;\s*$', 'once')));
    assert(numel(hnh) == 1, '11.1m: AU_L_HAT eq count %d', numel(hnh));
    % ROW N1.12: the BASE now carries production's DEMAND leg (apply_live_n_target 'demand'); the MCE form REPLACES it with the REFERENCED two-leg
    % form, exactly as it replaced the proxy before. Either base anchor is accepted, so a base built before N1.12 still generates.
    % ⭐⭐ ROW N4.3 (2026-09-22, register 1.-519): THE OBJECT IS THE OUTPUT GAP, as in the base since N1.13. [superseded] mceform read
    % (AU_YHAT_NM_DEM(-1)-X_AU_DEMREF)/au_w_qn_nm -- written for N1.12's demand leg and NEVER UPDATED when N1.13 moved the base to AU_Y_GAP:
    % this builder learned to RECOGNISE the new base anchors (ancY/ancYR below) and went on substituting the OLD object, so the MCE column ran
    % N1.12's target while R0, HY and PF ran N1.13's. MEASURED on the arm that exposed it (eps_wdr permanent, Q200, L114A's own LR report):
    % AU_Y_GAP +0.069 but AU_YHAT_NM_DEM -0.130 -- OPPOSITE SIGNS -- so MCE employment fell 0.117 %% into a POSITIVE output gap and the class
    % sign on unemployment was lost (1.-518). One defect, three symptoms (the third: 1.-516's MCE u-gap closed with its output gap at +0.15).
    % ⚠ The /au_w_qn_nm divisor goes WITH the old object (N1.12 folded the market-share divisor into the accumulator; a gap needs none).
    % The referencing (ROW 10.2r) is KEPT and only re-pointed: in a forward solve it makes the leg exactly zero at the terminal by
    % construction. The reference is now ~0 (the rebased no-shock output gap), so it is nearly a numerical no-op -- which is the disclosure:
    % the OBJECT was the defect, not the referencing.
    ancOld = 'AU_YHAT_NM(-1)*au_l_hat_y'; ancNew = 'au_nlive*au_n_mkt_w*AU_YHAT_NM_DEM(-1)/au_w_qn_nm*au_l_hat_y';
    mceform = 'au_nlive*au_n_mkt_w*((AU_Y_GAP(-1)-X_AU_YGAPREF)*au_l_hat_y+au_n_rw*(AU_RW_L(-1)-X_AU_RWREF))';   % ROW SP.C2: no theta_h (the hours target)
    mceform_th = 'au_nlive*au_n_mkt_w*((AU_Y_GAP(-1)-X_AU_YGAPREF)*au_l_hat_y*(1-au_theta_h)+au_n_rw*(AU_RW_L(-1)-X_AU_RWREF))';   % the non-default ygap base keeps theta_h   % ROW DH3 (R133)   % ROW N4.3
    ancY = 'au_nlive*au_n_mkt_w*AU_Y_GAP(-1)*au_l_hat_y*(1-au_theta_h)';   % ROW DH3 (R133): the base's gap leg carries (1 - theta_h)   % ROW N1.13: the base built with AUSPAC_NLEG=ygap
    ancYR = 'au_nlive*au_n_mkt_w*(AU_Y_GAP(-1)*au_l_hat_y+au_n_rw*AU_RW_L(-1))';   % ROW SP.C2: the default ygap_rw base (apply_live_n_target)   % ROW DH3 (R133)   % ROW N1.14: the base built with AUSPAC_NLEG=ygap_rw (it DECLARES au_n_rw)
    % ⭐ R375 (register §1.-1070): the 'gapt' base. Its referenced form subtracts ONE quasi-differenced output-gap reference (ref_t - rho*ref_(t-1),
    % filled by pf_solve_auspac / condition_path_surprise under the marker au_l_ref_t = 2) and the real-wage reference at today's alignment.
    ancGT = 'au_nlive*au_n_mkt_w*(AU_Y_GAP-au_l_hat_rho*AU_Y_GAP(-1)+au_n_rw*AU_RW_L(-1))';
    mceform_gt = 'au_nlive*au_n_mkt_w*((AU_Y_GAP-au_l_hat_rho*AU_Y_GAP(-1)-X_AU_YGAPREF)+au_n_rw*(AU_RW_L(-1)-X_AU_RWREF))';
    base_gt = contains(lines{hnh}, ancGT);
    % ⭐ REVIEW ROW 3.1 (register §1.-1169): the 'gapm' base, gapt on the market sector's own gap. Same referencing; the marker au_l_ref_m = 1 (below)
    % tells the three fill sites that the reference object is AU_YHAT_NM_DEM, not AU_Y_GAP.
    ancGM = 'au_nlive*au_n_mkt_w*((AU_YHAT_NM_DEM-au_l_hat_rho*AU_YHAT_NM_DEM(-1))/au_w_qn_nm+au_n_rw*AU_RW_L(-1))';
    mceform_gm = 'au_nlive*au_n_mkt_w*((AU_YHAT_NM_DEM-au_l_hat_rho*AU_YHAT_NM_DEM(-1)-X_AU_YGAPREF)/au_w_qn_nm+au_n_rw*(AU_RW_L(-1)-X_AU_RWREF))';
    base_gm = contains(lines{hnh}, ancGM);
    if base_gm, lines{hnh} = strrep(lines{hnh}, ancGM, mceform_gm); base_gt = true; end   % everything a gapt base does below applies (declarations, the au_l_ref_t marker)
    base_rw = ~base_gt && contains(lines{hnh}, ancYR); base_y = ~base_gt && ~base_rw && contains(lines{hnh}, ancY); base_live = base_gt || base_rw || base_y || contains(lines{hnh}, ancNew);
    assert(base_live || contains(lines{hnh}, ancOld), '11.1m: anchor');
    if base_gm, elseif base_gt, lines{hnh} = strrep(lines{hnh}, ancGT, mceform_gt); elseif base_rw, lines{hnh} = strrep(lines{hnh}, ancYR, mceform); elseif base_y, lines{hnh} = strrep(lines{hnh}, ancY, mceform_th); elseif base_live, lines{hnh} = strrep(lines{hnh}, ancNew, mceform); else, lines{hnh} = strrep(lines{hnh}, ancOld, mceform); end   % ROW SP.C2
    nlive_ref = true;
    nrw = numel(newvars);
end
txt2 = strjoin(lines, newline);
% ROW 4c-H1: guarded by nrw > 0 — 'hybrid' mode has an EMPTY newvars/neweqs (E3 above), and
% `sprintf('\t%s\n', newvars{:})` on an empty cell array is a legal no-op, but
% `assert(contains(txt2, newvars{1}))` on an empty cell indexes newvars{1}, which errors. Guard
% both, not just the assert, so the declaration/append is skipped as a unit in hybrid mode.
if nrw > 0
    vblock = sprintf('\t%s\n', newvars{:});
    txt2 = regexprep(txt2, '^var\n', ['var' newline vblock], 'once', 'lineanchors');
    % ⛔ ROW 4c-H7 (2026-09-07): this assert USED TO READ `contains(txt2, newvars{1})`, which the
    % SPLICE at :165 already guarantees (and :166 already asserts) -- so it could not fail for the
    % reason its own message gives. DEMONSTRATED: with the `^var` anchor above perturbed, the
    % declaration was skipped, this assert PASSED, and the file shipped 95 bytes short with
    % PE_MCE_* used but never declared. Test the INSERTED BLOCK, which is what :202 does.
    assert(contains(txt2, vblock), 'build_joint_mce: failed to declare the MCE variables');
    txt2 = regexprep(txt2, 'end;\s*$', [strjoin(neweqs, newline) newline 'end;' newline]);
end

% ---- ROW 10.2r: declare the reference exogenous and the drive switch (MCE 10.2 builds only); every insertion asserted -------------
if exist('wagepv_ref', 'var') && wagepv_ref
    n0 = numel(txt2);
    txt2 = regexprep(txt2, '^varexo\n', ['varexo' newline sprintf('\tX_AU_UREF\n')], 'once', 'lineanchors');
    assert(numel(txt2) > n0, 'build_joint_mce ROW 10.2r: varexo X_AU_UREF was not declared');
    n0 = numel(txt2);
    txt2 = regexprep(txt2, '^parameters\n', ['parameters' newline sprintf('\tau_pvu_live\n')], 'once', 'lineanchors');
    assert(numel(txt2) > n0, 'build_joint_mce ROW 10.2r: parameter au_pvu_live was not declared');
    n0 = numel(txt2);
    txt2 = regexprep(txt2, '^model;', ['au_pvu_live = 1;   // ROW 10.2r: 1 = the wage-slack PV reads the referenced slack; 0 ONLY inside pf_uref_auspac' newline 'model;'], 'once', 'lineanchors');
    assert(numel(txt2) > n0, 'build_joint_mce ROW 10.2r: au_pvu_live was not assigned');
    if exist('nlive_ref', 'var') && nlive_ref
        txt2 = regexprep(txt2, '^varexo\n', ['varexo' newline sprintf('\tX_AU_YGAPREF\n\tX_AU_RWREF\n')], 'once', 'lineanchors');   % ROW N4.3: was X_AU_DEMREF
        a_n_rw = PJ.param(find(strcmp({PJ.param.name}, 'a_n_rw'), 1)).value;
        if ~base_rw && ~base_gt, txt2 = regexprep(txt2, '^parameters\n', ['parameters' newline sprintf('\tau_n_rw\n')], 'once', 'lineanchors'); end   % R375: a gapt base declares it   % ROW N1.14: a ygap_rw base already declares it
        if ~base_live, txt2 = regexprep(txt2, '^parameters\n', ['parameters' newline sprintf('\tau_nlive\n')], 'once', 'lineanchors'); end   % ROW N1.12: the base already declares it
        n_mkt_w = PJ.param(find(strcmp({PJ.param.name}, 'share_n_nm'), 1)).value - PJ.param(find(strcmp({PJ.param.name}, 'share_n_nmk'), 1)).value - PJ.param(find(strcmp({PJ.param.name}, 'share_n_ag'), 1)).value;
        if ~base_live, txt2 = regexprep(txt2, '^parameters\n', ['parameters' newline sprintf('\tau_n_mkt_w\n')], 'once', 'lineanchors'); end   % ROW N1.12: the base already declares it
        if base_gt   % R375 (register §1.-1070): the marker tells the fill sites to put the quasi-differenced output-gap reference in column t
            txt2 = regexprep(txt2, '^parameters\n', ['parameters' newline sprintf('\tau_l_ref_t\n')], 'once', 'lineanchors');
            txt2 = regexprep(txt2, '^model;', ['au_l_ref_t = 2;   // R375: X_AU_YGAPREF carries ref_t - au_l_hat_rho*ref_(t-1) in column t (X_AU_RWREF unchanged)' newline 'model;'], 'once', 'lineanchors');
            if exist('base_gm', 'var') && base_gm   % REVIEW ROW 3.1: the reference OBJECT is the market gap
                txt2 = regexprep(txt2, '^parameters\n', ['parameters' newline sprintf('\tau_l_ref_m\n')], 'once', 'lineanchors');
                txt2 = regexprep(txt2, '^model;', ['au_l_ref_m = 1;   // REVIEW ROW 3.1: X_AU_YGAPREF is built from AU_YHAT_NM_DEM (the market gap), not AU_Y_GAP' newline 'model;'], 'once', 'lineanchors');
            end
        end
        if base_rw || base_gt      % ROW N1.14: the base assigns all three   % R375: so does a gapt base
        elseif base_live   % ROW N1.12: only au_n_rw is new here -- the base assigns au_nlive and au_n_mkt_w itself
            txt2 = regexprep(txt2, '^model;', [sprintf('au_n_rw = %.16g;   // production a_n_rw, READ', a_n_rw) newline 'model;'], 'once', 'lineanchors');
        else
        txt2 = regexprep(txt2, '^model;', [sprintf('au_nlive = 1;\nau_n_mkt_w = %.16g;   // share_n_nm - share_n_nmk - share_n_ag, READ\nau_n_rw = %.16g;   // production a_n_rw, READ', n_mkt_w, a_n_rw) newline 'model;'], 'once', 'lineanchors');
        end
    end
end

% ---- the FORWARD-ONLY anchor override (see ANCHOR_DEFAULT above) --------------------
% Rewrites the PARAMETER ASSIGNMENT, not the equation: the de-anchoring TERM stays visible in
% the .mod so a reader sees production's structure and sees it multiplied by zero, which is
% this repo's standing preference (trap 11 -- write a structural zero OUT when both objects
% exist). ⛔ Word-boundary regexp, never a bare replace: `au_omega_pibar` is a substring of
% nothing today, but the guard costs nothing and Check D exists because that changes.
anchor_hits = 0;
if opts.anchor
    % ⛔ ONE output. regexprep returns only the string -- asking for a second is
    % "Too many output arguments", which is exactly how this line failed on its first run.
    txt2 = regexprep(txt2, ...
        '(?<![A-Za-z0-9_])au_omega_pibar(?![A-Za-z0-9_])\s*=\s*[^;]+;', ...
        'au_omega_pibar = 0;   // FORWARD-VARIANT OVERRIDE (build_joint_mce): production 0.30', ...
        'once');
    anchor_hits = ~isempty(regexp(txt2, 'FORWARD-VARIANT OVERRIDE', 'once'));
    assert(anchor_hits == 1, ...
        ['build_joint_mce: the anchor override did NOT reach the generated MCE model. The ' ...
         'assignment `au_omega_pibar = ...;` was not found in consumption_joint.mod -- so the ' ...
         'forward variant would silently keep production''s 0.30 and the test would report a ' ...
         'null result as a failure.']);
end

% ROW 4c-H3: 'hybrid' mode skips the `end;` re-append at :204, which is what terminates the
% mce file with a newline -- so consumption_joint_hyb.mod ended without one. A NO-OP on the
% 'mce' path, and C-H8's byte-identity is what says so.
% ⭐ ROW WP3 (rulings R423/R424, register §1.-1153/-1154): in 'mce' mode the price host's FR-BDF anchor term reads its MCE coefficient. The backward-derived au_pq_pitar
% compensates an expectation that misses a target change; MCE's model-consistent expectation does not miss it, so the backward value
% double-counts. HY keeps au_pq_pitar. The MCE value is DERIVED, the same homogeneity condition on the m=1 recursion written below:
% under a permanent rise g in target growth PE_MCE settles at a*g/(1 - beta*(1-a)), so the host passes through L1 + a/(1-beta*(1-a)) of g
% (1.31 at a 0.05, L1 0.58) and homogeneity needs c = 1 - L1 - a/(1-beta*(1-a)) (NEGATIVE). Clone run 3 measured the zero by interpolation
% at -0.3048 against this formula's -0.3069 (research/model_build/wage_price/va_price_ulc_scope_2026-11-07/evidence/wp3_clone2/chain.log).
% au_pq_pitar_mce is read by no R0 equation, so aggregate() drops it from the joint: it is declared and set HERE, as an expression.
if pac_on && contains(txt2, 'AU_PITAR_DEV*au_pq_pitar/100')
    assert(numel(strfind(txt2, 'AU_PITAR_DEV*au_pq_pitar/100')) == 1, 'build_joint_mce ROW WP3: the anchor term is not unique');
    txt2 = strrep(txt2, 'AU_PITAR_DEV*au_pq_pitar/100', 'AU_PITAR_DEV*au_pq_pitar_mce/100');
    txt2 = regexprep(txt2, '^parameters\n', ['parameters' newline sprintf('\tau_pq_pitar_mce\n')], 'once', 'lineanchors');
    assert(numel(regexp(txt2, '^model;', 'lineanchors')) == 1, 'build_joint_mce ROW WP3: model; is not unique');
    txt2 = regexprep(txt2, '^model;', sprintf('au_pq_pitar_mce = 1 - au_pq_pac_L1 - au_ecm_pac_pq/(1 - %.17g*(1 - au_ecm_pac_pq));   // ROW WP3: MCE homogeneity\nmodel;', beta), 'once', 'lineanchors');
end
for kF06 = 1:size(gnF06, 1)   % ROW MC7: declare and set the MCE growth-neutrality parameters (read by no R0 equation, as au_pq_pitar_mce)
    assert(numel(regexp(txt2, '^parameters\n', 'lineanchors')) == 1 && numel(regexp(txt2, '^model;', 'lineanchors')) == 1, 'build_joint_mce F06: parameters / model; not unique');
    txt2 = regexprep(txt2, '^parameters\n', ['parameters' newline sprintf('\t%s\n', gnF06{kF06, 1})], 'once', 'lineanchors');
    txt2 = regexprep(txt2, '^model;', [gnF06{kF06, 2} '\nmodel;'], 'once', 'lineanchors');
end
if ~endsWith(txt2, newline), txt2 = [txt2 newline]; end
fh = fopen(dst, 'w'); fwrite(fh, txt2); fclose(fh);

% ⭐ LADDER ROW 4a-B7 (2026-09-04, E7's decision (C)): a SIDECAR provenance stamp beside the
% generated .mod, NEVER a byte inside it -- rb3a_probe.m's K0 byte-identity (k0a) and one-line-
% diff (k0b) checks would break on any in-file PRODUCER/FORM line. Gitignored (.gitignore).
% Check MF (auspac/aux/check_mce_form.py) reads this ONLY for the reader's benefit (S2); the
% FORM verdict itself (S1) is always derived from the .mod's own AU_I10Y_GAP line, never from
% this stamp.
[~, src_sha_raw] = system(sprintf('git hash-object %s', src));
src_sha = strtrim(src_sha_raw);
if numel(src_sha) >= 12, src_sha12 = src_sha(1:12); else, src_sha12 = src_sha; end
stk = dbstack('-completenames');
if numel(stk) >= 2
    producer_name = stk(2).name;
else
    producer_name = 'base/command-line';
end
form_tag = 'fin-OFF'; if fin.on, form_tag = 'Form-A'; end
if ~pac_on, form_tag = 'Hybrid'; end     % ROW 4c-H1: Form A + PAC rewrite SKIPPED
anchor_tag = 'off'; if opts.anchor, anchor_tag = 'on'; end
sidecar_path = [dst(1:end-4) '.PRODUCER.txt'];  % ROW 4c-H1: the sidecar follows the file
scfh = fopen(sidecar_path, 'w');
fprintf(scfh, 'PRODUCER %s | FORM %s | SOURCE mod_sha1 %s | ANCHOR %s | built %s\n', ...
        producer_name, form_tag, src_sha12, anchor_tag, ...
        char(datetime('now', 'Format', 'yyyy-MM-dd''T''HH:mm:ss')));
fclose(scfh);

info = struct('n_hosts', numel(hosts), 'beta', beta, ...
              'hosts', {arrayfun(@(h) h.name, hosts, 'UniformOutput', false)}, ...
              'ec',    {arrayfun(@(h) h.ec, hosts, 'UniformOutput', false)}, ...
              'target',{arrayfun(@(h) h.target, hosts, 'UniformOutput', false)}, ...
              'trend', {arrayfun(@(h) h.trend, hosts, 'UniformOutput', false)}, ...
              'npe',   {arrayfun(@(h) numel(h.pe), hosts)}, ...
              'fin',   fin, ...
              'file',  dst, 'anchor', opts.anchor, 'mode', opts.mode, 'pac', pac_on);
fprintf('build_joint_mce: %d PAC hosts rewritten to the m=1 forward recursion at beta = %.4f\n', ...
        numel(hosts), beta);
% ROW 4c-H1 (E8): a THIRD branch, for the hybrid mode, printing mode/pac_on/H/dst — purely
% narrative, no gating value. mce-mode fin-ON/OFF keep their pre-4c-H1 two-branch messages.
if ~pac_on
    fprintf(['build_joint_mce: HYBRID mode=%s pac_on=%d — Form-A 10y (H=%d quarters) + the m=1 ' ...
             'PAC rewrite SKIPPED (hosts stay backward), file=%s\n'], opts.mode, pac_on, fin.H, dst);
elseif fin.on
    fprintf('build_joint_mce: R-B3(a) ON — AU_I10Y_GAP rewritten to the model-consistent %d-quarter EH average (Form A)\n', fin.H);
else
    fprintf('build_joint_mce: R-B3(a) OFF — the 10y keeps its perceived-law EH weights\n');
end
end
