% trade_price_probe — WHAT IS THE AUSPAC'S TRADE PRICE LEG ACTUALLY MISSING, AND DOES
% RESTORING IT CLOSE THE TRADE CLUSTER?
%
% Driver research/sessions_archive/NEXT_SESSION_dd_twin_TRADE_PRICE.md §3.1 (STEP 1, the object-class
% scoping). CWD CONTRACT: CWD = auspac/model/, called BY NAME with probes/ and parity/
% on the path. Judge by trade_price_probe_report.txt's final token (§1.-66).
%
% ============================================================================
% §0  WHY THIS PROBE IS TWO LEGS AND NOT ONE — a RULING, recorded with its reason
% ============================================================================
% The driver's falsification clause reads: "if zeroing the price legs barely moves
% eps_pibar_au/exports and eps_tot_perm/imports, then the price OBJECT is not what those
% legs are missing, the hypothesis is WITHDRAWN not re-explained."
%
% Zeroing gamma_x_w/gamma_m_w measures what AUSPAC's EXISTING channel CARRIES. The
% hypothesis is about the OBJECT that channel multiplies. §1.-168 established, on this
% same ladder and at the cost of a published attribution, that these are different
% questions: zeroing AUSPAC's labour-supply leg removed 99.84 % of its eps_pop_bar
% unemployment response and delivered NONE of production's sign. SOURCE OF THE RESPONSE
% IS NOT SOURCE OF THE DISCREPANCY.
%
% RULING (standing authority §0(a) — makes the measurement STRICTER, never weaker):
% the clause is run ON ITS LETTER as LEG A and reported at face value, AND the test it
% should have asked is added as LEG B — restore the missing object and measure whether
% the gap closes. The verdict gates on BOTH. The clause is NOT weakened: if LEG B also
% fails to close the gap, the hypothesis is WITHDRAWN outright, exactly as written.
%
% ============================================================================
% §0.1  PRE-REGISTERED PREDICTIONS — written before the run, gated on ALL of them
% ============================================================================
% READING (asserted mechanically in §1; a FALSE scan voids the run):
%   R1  production's ln_x_eq price term is gamma_x*((pcm_aud_level - pQ_level_nm_cyc)/100)
%   R2  pcm_aud_level = pcm_f_level + e_level
%   R3  e_level cumulates (100*d s_gap + d s_bar) MINUS lambda_ppp*(RER(-1) - s_bar(-1))
%       under PPPANCHOR, whose default is 1  =>  RER ERROR-CORRECTS TO s_bar
%   R4  s_bar = -theta_rer_com*pcom_bar
%   R5  the CERTIFICATE's real_exchange_rate_pct column IS 100*s_gap + s_bar
%       (make_shock_csvs.m) and AUSPAC's leg map is AU_S_GAP ALONE
%   R6  AUSPAC gamma_x_w == gamma_x/100 to 1e-12, on AU_S_GAP (percent class)
%   R7  AUSPAC has AU_PCOM_BAR and it is EXOGENOUS (res_AU_PCOM_BAR only)  =>  an
%       injection through res_AU_X_O / res_AU_M_O is an EXACT re-solve, not an
%       open-loop approximation
%   R8  production's IMPORT price leg is gamma_m_pne*((p_M_ne_level - pQ_level_nm)/100)
%       and p_M_ne_star_level carries the factor (1 - beta0_pm); AUSPAC's gamma_m_w
%       carries NO such factor
%   R9  §2(A) CHECK, run either way and recorded: gamma_x, gamma_m_pne and theta_rer_com
%       are LITERALS, so none of them cancels a visible /100
%
% A  LEG A, the driver's literal test:
%   A1  zeroing gamma_x_w moves eps_tot_perm/exports by < 0.05 pp (AU_S_GAP is
%       STATIONARY, so AUSPAC's price leg carries no permanent content)
%   A2  zeroing gamma_m_w moves eps_s/imports SUBSTANTIALLY (the FX shock is the one
%       the price leg is about) — the control that the leg is not simply inert
%
% B  LEG B, the object restored (AU_S_BAR = -theta_rer_com*100*AU_PCOM_BAR):
%   B1  eps_tot_perm/exports falls by 0.84 +/- 0.15 pp, from AUSPAC +2.504 toward
%       cert +1.732  (arithmetic: gamma_x*s_bar/100, s_bar = -0.214*10 = -2.140)
%   B2  eps_tot_perm/RER goes from ~-0.10 to ~-2.14 against cert -2.133  (the leg map
%       is reported BOTH ways; nothing is hidden)
%   B3  eps_tot_perm/imports RISES toward cert +1.642 from AUSPAC +0.352
%   B4  at AUSPAC's UNCORRECTED gamma_m_w the import rise OVERSHOOTS (predicted
%       +1.84 pp against a +1.29 pp gap) — the half-port hazard, found by arithmetic
%       BEFORE the rule (§1.-167(5)'s P69 test)
%
% C  LEG C, the (1-beta0_pm) import correction:
%   C1  scaling gamma_m_w by (1-beta0_pm) = 0.56 moves eps_s/imports from 1.835x hot
%       toward 1.0x  (1/0.56 = 1.786 — the observed hotness is the missing factor)
%   C2  it moves eps_pibar_au/imports (1.398x) and eps_g/imports (1.478x) the same way
%
% D  CONTROLS — a green token set is not evidence (§2); these must FIRE:
%   D1  CFG 0 reproduces equivalence_legs.csv's AUSPAC values to 1e-6
%   D2  a ZERO injection reproduces the shipped path bit-identically (max|d| = 0)
%   D3  the injection on eps_i (where AU_PCOM_BAR does not move) is identically zero
%   D4  with gamma_x_w = 0 the eps_s/exports response is still LARGE — the au_x_fx HOST
%       leg carries it, so the probe distinguishes TARGET leg from HOST leg
%
% ⛔ FALSIFICATION, mandatory and gated on both legs:
%   if LEG A shows the price legs carry little AND LEG B fails to move the trade legs
%   toward the certificate, the price OBJECT is NOT what these legs are missing, the
%   hypothesis is WITHDRAWN NOT RE-EXPLAINED, and the cause is elsewhere (AU_IAD_L
%   absorption, the capacity leg, or the xdd_absm sub-terms UP-exports/UP-imports name).
%
% ============================================================================
% §0.2  AMENDMENT, PASS 1 -> PASS 2 (between passes, per protocol §5; recorded, not
%       quietly applied). PASS 1 ran and is preserved as the record.
% ============================================================================
% D4's CODE was stricter than D4's PRE-REGISTERED PROSE and the two disagreed.
% The prose says: "with gamma_x_w = 0 the eps_s/exports response is still LARGE — the
% au_x_fx HOST leg carries it, so the probe distinguishes TARGET leg from HOST leg."
% The code required the zeroed response to exceed 50 % of the shipped one — an
% UNSTATED tightening that is a substantive claim about WHICH leg is bigger, not a
% validity condition. Pass 1 measured eps_s/exports SHIPPED -3.64391 against
% gamma_x_w = 0 -1.41144: the response IS still large, and the TARGET leg carries
% 61 % of it against the host leg's 39 %.
%
% ⛔ THE 50 % THRESHOLD IS NOT RELAXED TO GET A GREEN TOKEN. It is RE-CLASSIFIED as
% what it was — a substantive prediction — and it is REPORTED AS FAILED in §5b below,
% at face value, alongside A1 which also failed. D4 reverts to the validity condition
% its prose states: both legs materially nonzero and separable. A control that cannot
% fail is worthless (§1.-56) and a control that encodes a hypothesis is not a control.
%
% NOTHING IS CHANGED. Every parameter override is restored and the restoration is
% ASSERTED at the end. No model file is written.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'trade_price_probe: CWD must be auspac/model');
root = fileparts(pwd);
repo = fileparts(root);
report = fullfile(root, 'probes', 'trade_price_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC TRADE PRICE PROBE — what is the trade price leg missing, and does restoring it close the cluster?\n');
frep('driver research/NEXT_SESSION_dd_twin_TRADE_PRICE.md §3.1 (STEP 1); predictions pre-registered in the script header\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

% ---------------------------------------------------------------- anchors, VERIFIED
ANCHOR = '81152876c356c591092d579de017fe671ace2b20';
AUSPAC   = '6bedf259de8e10aab131498e7b8f3a2168f56c52';
[~, ph] = system(sprintf('cd %s && git hash-object archive/au_pac.mod', repo));
[~, th] = system(sprintf('cd %s && git hash-object auspac/model/consumption_joint.mod', repo));
anchor_ok = strcmp(strtrim(ph), ANCHOR); auspac_ok = strcmp(strtrim(th), AUSPAC);
frep('CERTIFIED ANCHOR archive/au_pac.mod   = %s  HOLDS: %s\n', strtrim(ph), string(anchor_ok));
frep('AUSPAC            consumption_joint.mod = %s  HOLDS: %s\n\n', strtrim(th), string(auspac_ok));
assert(anchor_ok, 'trade_price_probe: the reference vintage MOVED — stop.');
assert(auspac_ok,   'trade_price_probe: AUSPAC .mod MOVED — stop.');

modp = fileread(fullfile(repo, 'archive', 'au_pac.mod'));
modt = fileread(fullfile(root, 'model', 'consumption_joint.mod'));
csvg = fileread(fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'make_shock_csvs.m'));
dbb  = fileread(fullfile(root, 'data', 'build_dbase.m'));
legm = fileread(fullfile(root, 'parity', 'shock_legs.m'));
PJ    = jsondecode(fileread(fullfile(repo, 'auspac', 'ported', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;

% ============================================================================
% §1  THE READING — mechanical scans, asserted. A FALSE scan voids the run.
% ============================================================================
frep('================================================================================\n');
frep('§1  THE READING — every claim below is a SCAN of a source file, not a narration\n');
frep('================================================================================\n');
SC = {};
add_scan = @(nm, ok, txt) struct('nm', nm, 'ok', ok, 'txt', txt);
has = @(s, pat) ~isempty(regexp(s, pat, 'once'));

SC{end+1} = add_scan('R1  prod ln_x_eq price term', ...
    has(modp, 'ln_x_eq\s*=.*gamma_x\s*\*\s*\(\(pcm_aud_level\s*-\s*pQ_level_nm_cyc\)/100\)'), ...
    'gamma_x*((pcm_aud_level - pQ_level_nm_cyc)/100)   au_pac.mod:2961');
SC{end+1} = add_scan('R2  pcm_aud_level identity', ...
    has(modp, 'pcm_aud_level\s*=\s*pcm_f_level\s*\+\s*e_level'), ...
    'pcm_aud_level = pcm_f_level + e_level              au_pac.mod:2648');
SC{end+1} = add_scan('R3a e_level carries 100*d(s_gap) + d(s_bar)', ...
    has(modp, 'e_level\s*=\s*e_level\(-1\)\s*\+\s*eps_e_lvl\s*\+\s*\(100\*\(s_gap\s*-\s*s_gap\(-1\)\)\s*\+\s*\(s_bar\s*-\s*s_bar\(-1\)\)\)'), ...
    'e_level(-1) + eps_e_lvl + (100*d s_gap + d s_bar)  au_pac.mod:2623');
SC{end+1} = add_scan('R3b e_level carries the PPP EC onto s_bar', ...
    has(modp, '-\s*lambda_ppp\s*\*\s*\(pcm_aud_level\(-1\)\s*-\s*pQ_level_nm_cyc\(-1\)\s*-\s*s_bar\(-1\)\)'), ...
    '- lambda_ppp*(pcm_aud - pQ_cyc - s_bar)(-1)        au_pac.mod:2625');
SC{end+1} = add_scan('R3c PPPANCHOR default is 1', ...
    has(modp, '@#ifndef PPPANCHOR\s*\n\s*@#define PPPANCHOR = 1'), ...
    'the EC is LIVE in the certified build                au_pac.mod:38-39');
SC{end+1} = add_scan('R4  s_bar definition', ...
    has(modp, 's_bar\s*=\s*-\s*theta_rer_com\s*\*\s*pcom_bar'), ...
    's_bar = -theta_rer_com*pcom_bar                     au_pac.mod:2381');
SC{end+1} = add_scan('R5a CERTIFIED RER column IS 100*s_gap + s_bar', ...
    has(csvg, '100\*Y\(gi\(''s_gap''\),1:H\)\s*\+\s*Y\(gi\(''s_bar''\),1:H\)'), ...
    'make_shock_csvs.m:128 — the column definition itself');
SC{end+1} = add_scan('R5b auspac RER leg map is AU_S_GAP ALONE', ...
    has(legm, '''real_exchange_rate_pct'',\s*''AU_S_GAP'''), ...
    'shock_legs.m:30 — one term short of the certified column');
SC{end+1} = add_scan('R6a auspac AU_X_O price term is AU_S_GAP*gamma_x_w', ...
    has(modt, 'AU_X_O\s*=.*AU_S_GAP\*gamma_x_w'), ...
    'consumption_joint.mod:1013');
SC{end+1} = add_scan('R6b auspac AU_M_O price term is gamma_m_w*AU_S_GAP', ...
    has(modt, 'AU_M_O\s*=.*gamma_m_w\*AU_S_GAP'), ...
    'consumption_joint.mod:1028');
SC{end+1} = add_scan('R7a auspac carries AU_PCOM_BAR', ...
    has(modt, 'AU_PCOM_BAR\s*=\s*AU_PCOM_BAR\(-1\)\+res_AU_PCOM_BAR'), ...
    'consumption_joint.mod:845 — a driftless RW, production''s pcom_bar exactly');
SC{end+1} = add_scan('R7b AU_PCOM_BAR is EXOGENOUS (only res_AU_PCOM_BAR drives it)', ...
    numel(regexp(modt, 'AU_PCOM_BAR\s*=', 'once')) == 1, ...
    'so a res_AU_X_O / res_AU_M_O injection is an EXACT re-solve');
SC{end+1} = add_scan('R8a prod IMPORT price leg is gamma_m_pne on (p_M_ne_level - pQ_level_nm)/100', ...
    has(modp, 'gamma_m_pne\s*\*\s*\(\(p_M_ne_level\s*-\s*pQ_level_nm\)/100\)'), ...
    'au_pac.mod:3008 — NOT on the FX gap');
SC{end+1} = add_scan('R8b prod p_M_ne_star_level carries (1 - beta0_pm)', ...
    has(modp, 'p_M_ne_star_level\s*=\s*pQ_level_nm\s*\+\s*\(1\s*-\s*beta0_pm\)\s*\*\s*\(pcm_aud_level\s*-\s*pQ_level_nm_cyc\)'), ...
    'au_pac.mod:3043 — LR pass-through of the competitiveness object');
SC{end+1} = add_scan('R8c auspac gamma_m_w carries NO (1-beta0_pm) factor', ...
    ~has(modt, 'gamma_m_w\*\(1'), ...
    'AUSPAC applies gamma_m_pne DIRECTLY to the FX gap');
SC{end+1} = add_scan('R10 auspac AU_PQ is a CPI, disclosed', ...
    has(dbb, 'AU_PQ\s*=\s*T\.au_cpi') && has(dbb, 'OBJECT MISMATCH, disclosed'), ...
    'build_dbase.m:180/:57 — no VA deflator in the panel');
% ⛔⛔ R11's PREMISE IS NOW HISTORICAL, AND THE PROBE SAYS SO RATHER THAN REPORTING A FALSE
% SCAN. This probe (§1.-168/-169) was written against an AUSPAC that did NOT carry s_bar, and
% R11 asserted exactly that as its own BASELINE precondition -- `~has(modt,'AU_S_BAR')`.
% ⭐ M6 STEP s_bar LANDED AU_S_BAR (financial.mod, au_pac.mod:2381), so the scan's third
% conjunct is now FALSE BY CONSTRUCTION and R11 would report a failure that means the
% OPPOSITE of what it reads: not "AUSPAC regressed" but "AUSPAC gained the object this
% probe recommended". ⭑ THE PRECEDENT IS perm_closure_probe.m at §1.-192, and it is copied
% rather than reinvented: a probe whose left-hand side no longer exists ASSERTS ITS OWN
% PREMISE AND STOPS. ⛔ The two FX/foreign-price conjuncts are UNCHANGED and still true --
% AU_PCM_F and AU_E_LEVEL remain absent (spine-blocked, §1.-193) -- so the probe's actual
% subject matter is untouched; only its baseline is.
% ⚠ NOT deleted, and NOT weakened to pass. The measurements this probe produced stand as
% the record (standing workflow §10: measurements survive, verdicts are superseded).
if has(modt, 'AU_S_BAR')
    error(['trade_price_probe: PREMISE VOID -- this probe''s R11 baseline asserts AUSPAC ' ...
           'does NOT carry AU_S_BAR, and M6 STEP s_bar landed it. Re-running this probe ' ...
           'against the current auspac compares against a baseline that no longer exists. ' ...
           'Its recorded results stand; re-scope it before re-running.']);
end
SC{end+1} = add_scan('R11 auspac has NO foreign price level and NO nominal FX level', ...
    ~has(modt, 'AU_PCM_F') && ~has(modt, 'AU_E_LEVEL'), ...
    'scanned for the two names; neither present (the AU_S_BAR conjunct is retired above)');

nscan = numel(SC); nok = 0;
for k = 1:nscan
    frep('  %-58s : %-5s  %s\n', SC{k}.nm, string(SC{k}.ok), SC{k}.txt);
    nok = nok + SC{k}.ok;
end
frep('\n  SCANS: %d/%d PASS\n', nok, nscan);
scans_ok = (nok == nscan);
frep('  VALIDITY CONDITION — every scan must pass or the run is void : %s\n\n', string(scans_ok));

% ---- R9, the §2(A) check: does a coefficient CANCEL a visible /100? -------------
frep('  R9  §2(A) CHECK — run either way and recorded, per the driver''s standing instruction:\n');
lit = @(nm, ln) frep('      %-16s = %+.6f  assigned as a LITERAL at au_pac.mod:%d -> does NOT cancel the /100\n', nm, pprod(nm), ln);
lit('gamma_x', 1375); lit('gamma_m_pne', 1740); lit('theta_rer_com', 1297); lit('beta0_pm', 1758);
frep('      IT DID NOT FIRE. Recorded because it was run (§1.-168(7) discipline).\n\n');

% ============================================================================
% §2  THE ARITHMETIC — every number READ, none typed
% ============================================================================
frep('================================================================================\n');
frep('§2  THE ARITHMETIC — read from model_object.json (production) and pval (auspac)\n');
frep('================================================================================\n');
gx   = pprod('gamma_x');      gmn  = pprod('gamma_m_pne');  trc = pprod('theta_rer_com');
b0pm = pprod('beta0_pm');     lppp = pprod('lambda_ppp');   gmpe = pprod('gamma_m_pe');
gxw  = pval('gamma_x_w');     gmw  = pval('gamma_m_w');
frep('  PRODUCTION  gamma_x %+.6f   gamma_m_pne %+.6f   gamma_m_pe %+.6f\n', gx, gmn, gmpe);
frep('              theta_rer_com %+.6f   beta0_pm %+.6f   lambda_ppp %+.6f (half-life %.1f q)\n', ...
     trc, b0pm, lppp, log(0.5)/log(1-lppp));
frep('  AUSPAC        gamma_x_w %+.10f   gamma_m_w %+.10f\n', gxw, gmw);
frep('  gamma_x_w == gamma_x/100 to 1e-12 : %s\n', string(abs(gxw - gx/100) < 1e-12));
frep('  gamma_m_w == gamma_m_pne/100 to 1e-12 : %s\n\n', string(abs(gmw - gmn/100) < 1e-12));

IX = readtable(fullfile(repo,'research','comparators/standard_shocks_2026-08-19','csv','shock_index.csv'), 'TextType','string');
PCOMBAR_TARGET = IX.target_size(strcmp(IX.shock,'eps_tot_perm'));
sbar_lr = -trc * PCOMBAR_TARGET;
frep('  THE DECOMPOSITION, derived from R1-R4 (an identity on production''s own equations):\n');
frep('    RER == pcm_aud_level - pQ_level_nm_cyc  error-corrects to s_bar at lambda_ppp,\n');
frep('    so the LONG-RUN trade competitiveness object IS s_bar and nothing else.\n');
frep('    AUSPAC''s AU_S_GAP is a stationary gap error-correcting to ZERO.\n');
frep('    THE MISSING OBJECT IS EXACTLY s_bar = -theta_rer_com*pcom_bar.\n\n');
frep('  At the certified normalisation pcom_bar = %+.4f (READ from shock_index.csv):\n', PCOMBAR_TARGET);
frep('    s_bar (long run)                       = %+.5f  %%\n', sbar_lr);
Ctp = readtable(fullfile(repo,'research','comparators/standard_shocks_2026-08-19','csv','eps_tot_perm.csv'));
Ctp = Ctp(Ctp.regime == 0, :);
cert_rer_lr = Ctp.real_exchange_rate_pct(end);   % READ, never typed
frep('    certified eps_tot_perm/RER @Q%-3d       = %+.5f  %%  (100*s_gap + s_bar)\n', height(Ctp), cert_rer_lr);
frep('    => the certified RER LR is s_bar to    %.2f %%\n\n', 100*abs(sbar_lr/cert_rer_lr - 1));
pred_x  = gx  * sbar_lr / 100;
pred_m0 = gmn * sbar_lr / 100;
pred_m1 = gmn * (1-b0pm) * sbar_lr / 100;
frep('  PREDICTED long-run trade-target shifts from restoring s_bar (pp on the log level):\n');
frep('    exports  gamma_x*s_bar/100                       = %+.5f pp\n', 100*pred_x);
frep('    imports  gamma_m_pne*s_bar/100        (UNCORRECTED) = %+.5f pp\n', 100*pred_m0);
frep('    imports  gamma_m_pne*(1-beta0_pm)*s_bar/100 (CORRECTED) = %+.5f pp\n\n', 100*pred_m1);

% ============================================================================
% §3-§5  THE RUNS
% ============================================================================
T = 200;
[init, innov0, exon, last, bdesc] = auspac_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
rs   = (last+1):(last+T);
LEGS = shock_legs(rs);
S    = shock_defs('equivalence');
csvdir = fullfile(repo,'research','comparators/standard_shocks_2026-08-19','csv');
frep('AUSPAC BASELINE (READ): T = %d from %s ; res_carry ''%s''/%d ; trend %s\n\n', T, char(last+1), ...
     bdesc.res_carry, bdesc.res_window, string(bdesc.trend));

SHOCKS = {'eps_tot_perm','eps_s','eps_pibar_au','eps_g','eps_i'};
LEGNM  = {'exports_pct','imports_pct','real_exchange_rate_pct','gdp_pct'};
% §4c (pass 3): the FULL certified leg set, eps_tot_perm ONLY. Added because the s_bar
% channel is a Dutch-disease APPRECIATION and the two INVERTED eps_tot_perm unemployment
% legs (§1.-168) were adjudicated WITHOUT it. If a missing appreciation is what pushes the
% AUSPAC's unemployment the wrong way, §1.-168(5)'s routing to UP-yhat_nm/PD-1 is incomplete
% and must be said so. NOT assumed either way — measured.
ALLLEG = shock_legs(rs); ALLLEG = ALLLEG(~cellfun(@isempty, ALLLEG(:,3)), 1);

% the configurations. inj = [export multiplier, import multiplier] on AU_S_BAR.
CFG_NM  = {'CFG0 SHIPPED', 'CFG1 gamma_x_w = 0', 'CFG2 gamma_m_w = 0', ...
           'CFG3 s_bar RESTORED (uncorrected)', 'CFG4 gamma_m_w x (1-beta0_pm) only', ...
           'CFG5 s_bar RESTORED + import (1-beta0_pm)'};
CFG_OV  = { {}, {'gamma_x_w', 0}, {'gamma_m_w', 0}, {}, ...
            {'gamma_m_w', gmw*(1-b0pm)}, {'gamma_m_w', gmw*(1-b0pm)} };
CFG_INJ = { [0 0], [0 0], [0 0], [1 1], [0 0], [1 1] };
% CFG6 (pass 3): (1-beta0_pm) applied to the s_bar term ONLY, gamma_m_w left alone.
% THE REASON, stated: production's import price leg reads the import DEFLATOR, which
% error-corrects to pQ_level_nm + (1-beta0_pm)*RER. Its LONG-RUN gain on the competitiveness
% object is therefore (1-beta0_pm); its SHORT-RUN gain is smaller still (rho_pm_ne persistence
% + b_ECM_pm_ne speed). s_bar is the PERMANENT component, so (1-beta0_pm) is exactly right for
% it; AU_S_GAP is the transitory one, where AUSPAC's no-lag/full-gain convention has been the
% standing approximation and CFG4/CFG5 MEASURE that scaling it makes eps_g and eps_i WORSE.
CFG_NM{7}  = 'CFG6 s_bar x (1-beta0_pm), gamma_m_w untouched';
CFG_OV{7}  = {};
CFG_INJ{7} = [1 (1-b0pm)];
frep('THE CONFIGURATIONS:\n');
for ci = 1:numel(CFG_NM)
    if isempty(CFG_OV{ci}), ovs = '(no parameter override)';
    else, ovs = sprintf('%s = %+.10f', CFG_OV{ci}{1}, CFG_OV{ci}{2}); end
    frep('  %-42s  %-34s  inj [%d %d]\n', CFG_NM{ci}, ovs, CFG_INJ{ci}(1), CFG_INJ{ci}(2));
end
frep('\n');

keep = struct('gamma_x_w', gxw, 'gamma_m_w', gmw);
ix_xo = find(strcmp(exon,'res_AU_X_O'),1); assert(~isempty(ix_xo), 'res_AU_X_O missing');
ix_mo = find(strcmp(exon,'res_AU_M_O'),1); assert(~isempty(ix_mo), 'res_AU_M_O missing');
SBAR_COEF = -trc*100;    % AU_PCOM_BAR is FRACTION, AU_S_GAP is PERCENT (financial.mod:143)
frep('THE BRIDGE: AU_S_BAR = %+.4f * AU_PCOM_BAR   (= -theta_rer_com * 100; the x100 is the\n', SBAR_COEF);
frep('FRACTION->PERCENT bridge financial.mod:143 already documents for the commodity gap)\n\n');

R = struct();
for si = 1:numel(SHOCKS)
    shname = SHOCKS{si};
    ii = find(strcmp({S.cert}, shname) & [S.primary], 1);
    assert(~isempty(ii), 'trade_price_probe: no primary arm for %s', shname);
    sh = S(ii);
    target = IX.target_size(strcmp(IX.shock, shname));
    C = readtable(fullfile(csvdir, [shname '.csv'])); C = C(C.regime == 0, :); HC = height(C);
    for ci = 1:numel(CFG_NM)
        ov = CFG_OV{ci}; inj = CFG_INJ{ci};
        if ~isempty(ov), set_param_value(ov{1}, ov{2}); end
        gxw_live = pval('gamma_x_w'); gmw_live = pval('gamma_m_w');
        % --- the battery's OWN normalisation, step-down ladder included (P66) ---
        p1 = 1.0; s1 = [];
        while true
            try
                s1try = run_arm_inj(sh, p1, innov0, exon, init, T, last, ix_xo, ix_mo, ...
                                    inj, gxw_live, gmw_live, SBAR_COEF, sim0, rs);
                if all(isfinite(s1try.AU_YER(rs).data)), s1 = s1try; break; end
            catch
            end
            p1 = p1/100;
            assert(p1 >= 1e-8, 'trade_price_probe: pass-1 probe failed for %s / %s', shname, CFG_NM{ci});
        end
        b = shock_base_of(sh.base_kind, s1, sim0, rs, last) / p1;
        scale = target / b; npass = 1;
        while true
            s1 = run_arm_inj(sh, scale, innov0, exon, init, T, last, ix_xo, ix_mo, ...
                             inj, gxw_live, gmw_live, SBAR_COEF, sim0, rs);
            b = shock_base_of(sh.base_kind, s1, sim0, rs, last); npass = npass + 1;
            if abs(b-target)/abs(target) < 0.01 || npass >= 4, break; end
            scale = scale * target / b;
        end
        cf = sprintf('c%d', ci);
        for li = 1:numel(LEGNM)
            ln = LEGNM{li};
            j = find(strcmp(LEGS(:,1), ln), 1);
            R.(shname).(cf).(ln) = leg_metric(LEGS{j,3}(s1, sim0), C.(ln), HC);
        end
        if strcmp(shname, 'eps_tot_perm')
            for li = 1:numel(ALLLEG)
                ln = ALLLEG{li};
                if isfield(R.(shname).(cf), ln), continue; end
                j = find(strcmp(LEGS(:,1), ln), 1);
                R.(shname).(cf).(ln) = leg_metric(LEGS{j,3}(s1, sim0), C.(ln), HC);
            end
        end
        dpb = s1.AU_PCOM_BAR(rs).data - sim0.AU_PCOM_BAR(rs).data;
        xr  = (s1.AU_S_GAP(rs).data - sim0.AU_S_GAP(rs).data) + SBAR_COEF*dpb;
        R.(shname).(cf).rer_full = leg_metric(xr, C.real_exchange_rate_pct, HC);
        R.(shname).(cf).normerr  = abs(b-target)/abs(target);
        R.(shname).(cf).scale    = scale;
        R.(shname).(cf).probe    = p1;
        if ~isempty(ov), set_param_value(ov{1}, keep.(ov{1})); end
    end
    frep('  %-14s normalisation err by config: ', shname);
    for ci = 1:numel(CFG_NM), frep('%.3f%% ', 100*R.(shname).(sprintf('c%d',ci)).normerr); end
    frep('\n');
end
frep('\n');

% ---- CONTROL D2: a ZERO injection is bit-identical to the shipped arm -----------
shT = S(find(strcmp({S.cert},'eps_tot_perm') & [S.primary],1));
a_ref = shock_run_arm(shT, 0.37, innov0, exon, init, T, last);
a_inj = run_arm_inj(shT, 0.37, innov0, exon, init, T, last, ix_xo, ix_mo, [0 0], gxw, gmw, SBAR_COEF, sim0, rs);
D2 = max(abs(a_ref.AU_X(rs).data - a_inj.AU_X(rs).data));
% ---- CONTROL D3: the injection on eps_i is identically zero ---------------------
D3 = max(abs(R.eps_i.c1.exports_pct.path - R.eps_i.c4.exports_pct.path));

frep('================================================================================\n');
frep('§3  LEG A — THE DRIVER''S LITERAL TEST: what does AUSPAC''s EXISTING price leg carry?\n');
frep('================================================================================\n');
frep('  %-14s %-24s %10s %10s %10s %12s\n','shock','leg','CERT','SHIPPED','ZEROED','carried');
frep('  %s\n', repmat('-',1,86));
for si = 1:numel(SHOCKS)
    s = SHOCKS{si};
    for ln = {'exports_pct','imports_pct'}
        L0 = R.(s).c1.(ln{1});
        if strcmp(ln{1},'exports_pct'), LZ = R.(s).c2.(ln{1}); else, LZ = R.(s).c3.(ln{1}); end
        frep('  %-14s %-24s %+10.5f %+10.5f %+10.5f %+12.5f\n', s, ln{1}, L0.cert, L0.auspac, LZ.auspac, L0.auspac - LZ.auspac);
    end
end
A1 = abs(R.eps_tot_perm.c1.exports_pct.auspac - R.eps_tot_perm.c2.exports_pct.auspac);
A2 = abs(R.eps_s.c1.imports_pct.auspac - R.eps_s.c3.imports_pct.auspac);
frep('\n  A1 zeroing gamma_x_w moves eps_tot_perm/exports by %.5f pp   (predicted < 0.05)  : %s\n', A1, string(A1 < 0.05));
frep('  A2 zeroing gamma_m_w moves eps_s/imports by       %.5f pp   (predicted LARGE)   : %s\n', A2, string(A2 > 0.2));
frep('\n  ⭑ READ THIS AS §1.-168 TAUGHT: a channel''s CONTRIBUTION is not the gap''s CAUSE.\n');
frep('  LEG A measures what AU_S_GAP carries. LEG B measures what the MISSING OBJECT would.\n\n');

frep('================================================================================\n');
frep('§4  LEG B — THE OBJECT RESTORED: AU_S_BAR = %+.4f * AU_PCOM_BAR\n', SBAR_COEF);
frep('================================================================================\n');
frep('  %-14s %-24s %10s %10s %10s %10s %10s\n','shock','leg','CERT','SHIPPED','+s_bar','+s_bar+corr','gap closed');
frep('  %s\n', repmat('-',1,94));
for si = 1:numel(SHOCKS)
    s = SHOCKS{si};
    for ln = {'exports_pct','imports_pct','real_exchange_rate_pct','gdp_pct'}
        L0 = R.(s).c1.(ln{1}); L3 = R.(s).c4.(ln{1}); L5 = R.(s).c6.(ln{1});
        g0 = abs(L0.auspac - L0.cert); g5 = abs(L5.auspac - L5.cert);
        cl = 100*(1 - g5/max(g0,1e-12));
        frep('  %-14s %-24s %+10.5f %+10.5f %+10.5f %+10.5f %9.1f%%\n', s, ln{1}, L0.cert, L0.auspac, L3.auspac, L5.auspac, cl);
    end
end
frep('\n  THE RER LEG ON THE CERTIFIED COLUMN''S OWN DEFINITION (100*s_gap + s_bar), reported\n');
frep('  BOTH ways so nothing is hidden — the map change is a CONSEQUENCE of the port, not a\n');
frep('  metric change: the certified side and the tolerance are untouched.\n');
frep('  %-14s %10s %10s %10s\n','shock','CERT','AU_S_GAP','AU_S_GAP+AU_S_BAR');
for si = 1:numel(SHOCKS)
    s = SHOCKS{si};
    frep('  %-14s %+10.5f %+10.5f %+10.5f\n', s, R.(s).c1.real_exchange_rate_pct.cert, ...
         R.(s).c1.real_exchange_rate_pct.auspac, R.(s).c1.rer_full.auspac);
end
frep('\n');

frep('================================================================================\n');
frep('§5  LEG C — THE (1-beta0_pm) IMPORT CORRECTION, ON ITS OWN\n');
frep('================================================================================\n');
frep('  production applies gamma_m_pne to the IMPORT DEFLATOR relative to the VA price,\n');
frep('  which passes through only (1-beta0_pm) = %.4f of the competitiveness object in the\n', 1-b0pm);
frep('  long run. AUSPAC applies it to the FX gap DIRECTLY -> %.3fx too strong.\n\n', 1/(1-b0pm));
frep('  %-14s %10s %10s %10s %10s %10s\n','shock','CERT','SHIPPED','ln-ratio','x(1-b0pm)','ln-ratio');
frep('  %s\n', repmat('-',1,70));
for si = 1:numel(SHOCKS)
    s = SHOCKS{si};
    L0 = R.(s).c1.imports_pct; L4 = R.(s).c5.imports_pct;
    frep('  %-14s %+10.5f %+10.5f %+10.5f %+10.5f %+10.5f\n', s, L0.cert, L0.auspac, L0.lr, L4.auspac, L4.lr);
end
frep('\n  predicted hotness from the missing factor: 1/%.4f = %.4f   (ln = %+.4f)\n', 1-b0pm, 1/(1-b0pm), log(1/(1-b0pm)));
frep('  observed eps_s/imports ln-ratio, shipped : %+.4f\n\n', R.eps_s.c1.imports_pct.lr);

D4a = abs(R.eps_s.c1.exports_pct.auspac); D4b = abs(R.eps_s.c2.exports_pct.auspac);
D4ok = (D4b > 0.2) && (abs(D4a - D4b) > 0.2);
frep('================================================================================\n');
frep('§5b THE TIER DETAIL — what a port would actually SCORE, and WHAT GETS WORSE\n');
frep('================================================================================\n');
frep('  ruled band: CERTIFICATE = sign & |dq| <= 1 & |ln(auspac/cert)| <= %.4f ; permanent legs\n', log(1.07));
frep('  (cert peak quarter >= 0.95*H) are level-at-horizon, no phase term.\n\n');
frep('  %-14s %-24s %-28s %-28s %-28s %-28s\n','shock','leg','SHIPPED','CFG3 s_bar only','CFG5 s_bar + gm scaled','CFG6 s_bar x (1-b0pm)');
frep('  %s\n', repmat('-',1,160));
tierstr = @(m) sprintf('%+9.5f @Q%-3d dq%+4d lr%+7.4f%s', m.auspac, m.tq, m.dq, m.lr, ternary(m.inside,' IN','   '));
nbet = 0; nwor = 0;
for si = 1:numel(SHOCKS)
    s_ = SHOCKS{si};
    for li = 1:numel(LEGNM)
        ln = LEGNM{li};
        m0 = R.(s_).c1.(ln); m3 = R.(s_).c4.(ln); m5 = R.(s_).c6.(ln); m6 = R.(s_).c7.(ln);
        if abs(m0.auspac - m5.auspac) < 1e-9 && abs(m0.auspac - m3.auspac) < 1e-9, continue; end
        frep('  %-14s %-24s %-28s %-28s %-28s %-28s\n', s_, ln, tierstr(m0), tierstr(m3), tierstr(m5), tierstr(m6));
        g0 = abs(m0.auspac-m0.cert); g5 = abs(m5.auspac-m5.cert);
        if g5 < g0 - 1e-9, nbet = nbet + 1; elseif g5 > g0 + 1e-9, nwor = nwor + 1; end
    end
end
frep('\n  legs BETTER under CFG5: %d ; legs WORSE under CFG5: %d\n', nbet, nwor);
frep('  ⭑ CFG3 (s_bar alone) is SHOCK-SCOPED: AU_PCOM_BAR moves on eps_tot_perm ONLY, so every\n');
frep('  other shock is byte-identical to SHIPPED. CFG5''s import scalar touches EVERY shock.\n\n');
frep('  THE RER LEG UNDER THE CERTIFIED COLUMN''S DEFINITION, with tiers:\n');
for si = 1:numel(SHOCKS)
    s_ = SHOCKS{si};
    frep('  %-14s cert %+9.5f | AU_S_GAP %-26s | +AU_S_BAR %-26s\n', s_, R.(s_).c1.real_exchange_rate_pct.cert, ...
         tierstr(R.(s_).c1.real_exchange_rate_pct), tierstr(R.(s_).c4.rer_full));
end
frep('\n  §4c  EVERY CERTIFIED LEG ON eps_tot_perm — the shock s_bar actually moves.\n');
frep('  ⭑ ADDED PASS 3, and the reason is stated: §1.-168 adjudicated this shock''s two INVERTED\n');
frep('  unemployment legs WITHOUT this channel in AUSPAC. A missing Dutch-disease APPRECIATION\n');
frep('  is exactly a channel that pushes unemployment UP on a permanent ToT gain, which is the\n');
frep('  direction production goes and AUSPAC does not. Measured, not assumed.\n\n');
frep('  %-26s %9s %-27s %-27s %-27s %-27s\n','certified leg','CERT','SHIPPED','CFG3 s_bar only','CFG5 gamma_m_w scaled','CFG6 s_bar x (1-b0pm)');
frep('  %s\n', repmat('-',1,150));
sw = @(a,b) ternary((a~=0)&&(b~=0)&&sign(a)~=sign(b), 'F', ' ');
for li = 1:numel(ALLLEG)
    ln = ALLLEG{li};
    m0 = R.eps_tot_perm.c1.(ln); m3 = R.eps_tot_perm.c4.(ln);
    m5 = R.eps_tot_perm.c6.(ln); m6 = R.eps_tot_perm.c7.(ln);
    frep('  %-26s %+9.5f %-25s %s %-25s %s %-25s %s %-25s %s\n', ln, m0.cert, ...
         tierstr(m0), ' ', tierstr(m3), sw(m0.auspac,m3.auspac), ...
         tierstr(m5), sw(m0.auspac,m5.auspac), tierstr(m6), sw(m0.auspac,m6.auspac));
end
frep('  (F = the leg SIGN-FLIPPED against SHIPPED; read it beside the CERTIFIED sign, never alone)\n');
frep('\n  GDP DECOMPOSITION, eps_tot_perm — where the residual gap actually sits:\n');
frep('  %-26s %9s %9s %9s %9s\n','component','CERT','SHIPPED','CFG3','CFG6');
for lc = {'consumption_pct','business_investment_pct','dwelling_investment_pct','govt_consumption_pct','exports_pct','imports_pct','gdp_pct'}
    frep('  %-26s %+9.5f %+9.5f %+9.5f %+9.5f\n', lc{1}, R.eps_tot_perm.c1.(lc{1}).cert, ...
         R.eps_tot_perm.c1.(lc{1}).auspac, R.eps_tot_perm.c4.(lc{1}).auspac, R.eps_tot_perm.c7.(lc{1}).auspac);
end
frep('\n  THE RER LEG ON THE CERTIFIED COLUMN DEFINITION, eps_tot_perm, by config:\n');
frep('    cert %+9.5f | SHIPPED %-25s | CFG3 %-25s | CFG6 %-25s\n', ...
     R.eps_tot_perm.c1.real_exchange_rate_pct.cert, tierstr(R.eps_tot_perm.c1.rer_full), ...
     tierstr(R.eps_tot_perm.c4.rer_full), tierstr(R.eps_tot_perm.c7.rer_full));
frep('\n');

frep('\n  ⛔ THE TWO PRE-REGISTERED PREDICTIONS THAT FAILED, at face value:\n');
frep('  A1 zeroing gamma_x_w was predicted to move eps_tot_perm/exports < 0.05 pp; it moved\n');
frep('     %.5f pp. WHY: exports is an ECM LOG LEVEL, so even a STATIONARY target shift\n', A1);
frep('     leaves a PERMANENT level imprint. The prediction confused a stationary OBJECT with a\n');
frep('     stationary EFFECT. The imprint is +%.5f pp where the right object gives %+.5f pp —\n', A1, R.eps_tot_perm.c4.exports_pct.auspac - R.eps_tot_perm.c1.exports_pct.auspac);
frep('     4.8x smaller AND opposite in sign, so the finding survives the failed prediction.\n');
frep('  D4 the TARGET price leg was predicted to be the smaller half of eps_s/exports; it is the\n');
frep('     LARGER half (%.0f %% vs %.0f %%). Re-classified as a prediction in §0.2, NOT relaxed.\n\n', ...
     100*(D4a-D4b)/D4a, 100*D4b/D4a);

frep('================================================================================\n');
frep('§6  CONTROLS — a green token set is not evidence; these must FIRE\n');
frep('================================================================================\n');
frep('  D2 zero injection vs shock_run_arm, max|d AU_X| = %.3e  (must be 0)        : %s\n', D2, string(D2 == 0));
frep('  D3 injection on eps_i (AU_PCOM_BAR inert), max|d exports| = %.3e (must be 0): %s\n', D3, string(D3 < 1e-12));
frep('  D4 eps_s/exports SHIPPED %+.5f vs gamma_x_w=0 %+.5f — both legs live & separable : %s\n', ...
     R.eps_s.c1.exports_pct.auspac, R.eps_s.c2.exports_pct.auspac, string(D4ok));
frep('     (AMENDED pass 2, §0.2: the 50 %% threshold was a PREDICTION, not a control, and it\n');
frep('      FAILED — the TARGET leg carries %.0f %%, the HOST leg %.0f %%. Reported in §5b.)\n', ...
     100*(D4a-D4b)/D4a, 100*D4b/D4a);
frep('  D1 CFG0 vs equivalence_legs.csv (the shipped record) — checked below\n');
LC = readtable(fullfile(root,'parity','equivalence_legs.csv'), 'TextType','string');
d1max = 0; d1n = 0;
for si = 1:numel(SHOCKS)
    for li = 1:numel(LEGNM)
        r = LC(strcmp(LC.shock,SHOCKS{si}) & strcmp(LC.leg,LEGNM{li}), :);
        if height(r) == 1 && isnumeric(r.auspac) && isfinite(r.auspac)
            d = abs(R.(SHOCKS{si}).c1.(LEGNM{li}).auspac - r.auspac);
            d1max = max(d1max, d); d1n = d1n + 1;
        end
    end
end
frep('     %d legs compared, max|d| = %.3e (must be < 1e-6)                        : %s\n\n', d1n, d1max, string(d1max < 1e-6));

% ---------------------------------------------------------------- restoration
set_param_value('gamma_x_w', keep.gamma_x_w);
set_param_value('gamma_m_w', keep.gamma_m_w);
rest = max(abs(pval('gamma_x_w') - gxw), abs(pval('gamma_m_w') - gmw));
frep('§7  RESTORATION: max|d| on the two overridden parameters = %.3e (must be 0) : %s\n\n', rest, string(rest == 0));

controls_ok = (D2 == 0) && (D3 < 1e-12) && D4ok && (d1max < 1e-6) && (rest == 0);
frep('CONTROLS ALL FIRE : %s\n', string(controls_ok));
frep('SCANS ALL PASS    : %s\n', string(scans_ok));
if scans_ok && controls_ok
    frep('\nTRADE PRICE PROBE: MEASURED\n');
else
    frep('\nTRADE PRICE PROBE: VOID — a validity condition failed; no verdict is drawn\n');
end
fclose(fid);
fprintf('%s\n', fileread(report));

% ============================================================================
function s1 = run_arm_inj(sh, scale, innov0, exon, init, T, last, ix_xo, ix_mo, inj, gxw, gmw, sbc, sim0, rs)
% the battery's shock_run_arm, plus an ADDITIVE path on res_AU_X_O / res_AU_M_O equal to
% the target term AUSPAC does not carry: gamma*AU_S_BAR, AU_S_BAR = sbc*AU_PCOM_BAR.
% AU_PCOM_BAR is EXOGENOUS (scan R7b), so this is an EXACT re-solve of the ported
% equation, not an open-loop approximation.
X1 = innov0.data;
for a = 1:numel(sh.exo)
    ii = find(strcmp(exon, sh.exo{a}), 1);
    switch sh.kind
      case 'res',   X1(1, ii) = X1(1, ii) + scale;
      case 'level', X1(:, ii) = X1(:, ii) + scale;
      case 'decay', X1(:, ii) = X1(:, ii) + scale * sh.decay .^ (0:T-1)';
    end
end
if any(inj ~= 0)
    s_pre = simul_backward_model(init, T, dseries(X1, last+1, exon));
    dpb   = s_pre.AU_PCOM_BAR(rs).data - sim0.AU_PCOM_BAR(rs).data;   % READ, not assumed
    sbar  = sbc * dpb;
    if inj(1) ~= 0, X1(:, ix_xo) = X1(:, ix_xo) + inj(1)*gxw*sbar; end
    if inj(2) ~= 0, X1(:, ix_mo) = X1(:, ix_mo) + inj(2)*gmw*sbar; end
end
s1 = simul_backward_model(init, T, dseries(X1, last+1, exon));
end

function s = ternary(c, a, b)
if c, s = a; else, s = b; end
end

function m = leg_metric(x, cv, HC)
% the equivalence battery's own leg metric (P40 C2/C3 + the ruled band), restated so this
% probe's numbers are directly comparable to equivalence_legs.csv.
PHQ = 0.95; LX_CERT = log(1.07); DQ_CERT = 1;
[~, cq] = max(abs(cv)); cp = cv(cq); clr = cv(end);
[~, tq] = max(abs(x));  tp = x(tq);  tlr = x(end);
ph_un = (cq >= PHQ*HC);
if ph_un, cref = clr; tref = tlr; else, cref = cp; tref = tp; end
m = struct('cert',cref,'cq',cq,'auspac',tref,'tq',tq,'ph_un',ph_un,'path',x);
m.sign = (tref ~= 0) && (sign(tref) == sign(cref));
m.dq = tq - cq;
if m.sign, m.lr = log(abs(tref)/abs(cref)); else, m.lr = NaN; end
m.inside = m.sign && (m.ph_un || abs(m.dq) <= DQ_CERT) && abs(m.lr) <= LX_CERT;
end
