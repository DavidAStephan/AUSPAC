% c5_phi_recompute.m -- STAGE_SPEC_3_1_3_2_JOINT_v2.md §3 C5 (RE-SPECIFIED): recompute Phi and
% BOTH h-vectors (pv_i, pv_i_uip) from dynare/aux/build_pv_var.m's OWN formula in a scratch
% clone, and assert all 29 WRITTEN coefficients (14 AU_PV_I + 15 AU_PV_I_UIP) to 1e-12,
% INCLUDING the deviation-form pair -- the parser that m1_prestage_probe.m PART (d) used,
% `([+-]?[0-9.]+)\*([a-zA-Z_][a-zA-Z0-9_]*)\(-1\)`, does NOT match a deviation-form term like
% `(pi_m(-1)-pi_ss_au)` because of the literal `(` before the name; M1 reproduced 14 of 16 pv_i_uip
% terms and left "the other 2 are identical [inferred] until C5 prints them" (pv_i_uip's report,
% carried forward at §1.-318). This script is that print: the parser is fixed to
% `\*\(?(\w+)\(-1\)`, an optional literal `(` before the captured name, which matches BOTH
% `X(-1)` and `(X(-1) - Y)` without changing what it captures (group 2 stays the bare name).
%
% READS dynare/ (build_pv_var.m, aux_consumption.mod, via a scratch copy under
% research/model_build/dd_twin_port/ecb_ladder_2026-09-02/c5_scratch/); WRITES scratch only. Reuses m1_prestage_probe.m
% PART (d)'s scratch idiom (auspac/probes/m1_prestage_probe.m:359-390) verbatim in structure.
% MATLAB-only (build_pv_var.m calls `dynare aux_consumption.mod`); no --apply flag, this is a
% probe/control, not an edit script.

repo = fileparts(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath'))))));   % .../AUSPAC
here = fileparts(mfilename('fullpath'));                          % .../research/model_build/dd_twin_port/ecb_ladder_2026-09-02
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

scratch = fullfile(here, 'c5_scratch');
if ~isfolder(scratch), mkdir(scratch); end
copyfile(fullfile(repo, 'dynare', 'aux', 'build_pv_var.m'), fullfile(scratch, 'build_pv_var.m'));
copyfile(fullfile(repo, 'dynare', 'aux', 'aux_consumption.mod'), fullfile(scratch, 'aux_consumption.mod'));

entryDir = pwd;
phiOK = true;
try
    cd(scratch);
    build_pv_var;   % script: writes pv_var_hvectors.txt IN scratch (CWD-relative)
    hv = fileread(fullfile(scratch, 'pv_var_hvectors.txt'));
catch ME
    phiOK = false;
    hv = '';
    fprintf('c5_phi_recompute: PHI RECOMPUTE ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir);

report = fullfile(here, 'c5_phi_recompute_report.txt');
fid = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('c5_phi_recompute -- STAGE_SPEC_3_1_3_2_JOINT_v2.md C5 (Phi + both h-vectors, RE-SPECIFIED)\n');
frep('run stamp: %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
frep('scratch: %s\n\n', scratch);

if ~phiOK
    frep('PHI RECOMPUTE ABORTED -- see console.\n');
    fclose(fid);
    error('c5_phi_recompute: build_pv_var.m aborted -- C5 FAILS by construction');
end

% ---- the FIXED parser: \*\(?(\w+)\(-1\), captures the bare name whether or not it is preceded
% by a literal '(' -- so BOTH `X(-1)` and `(X(-1) - Y)` are captured identically (group 2 = X).
% (local_parse is a LOCAL FUNCTION, defined at the END of this script file -- MATLAB requires
% every local function in a script to come after all executable script statements.)
parseLit = @(expr) local_parse(expr);

tokPvi    = regexp(hv, 'pv_i = (.*?);', 'tokens', 'once');
tokPviUip = regexp(hv, 'pv_i_uip = (.*?);', 'tokens', 'once');
assert(~isempty(tokPvi) && ~isempty(tokPviUip), 'c5_phi_recompute: pv_i / pv_i_uip lines not found');
freshPvi    = parseLit(tokPvi{1});
freshPviUip = parseLit(tokPviUip{1});

% the two literals AS PRE-REGISTERED (STAGE_SPEC_3_1_3_2_JOINT_v2.md §0 Part A / Part B and
% PREREG_3_1_AU_PV_I.md §1), keyed on build_pv_var.m's OWN belief-VAR names so the fresh
% recompute can be diffed name-for-name, not by position. 14 + 15 = 29 WRITTEN terms.
specPvi = containers.Map( ...
  {'b_g_gap','b_s_gap','b_s_gap_lag','b_yhat_nm','b_q_m_gap','b_yhat_nmk_gap','b_yhat_dw_gap', ...
   'b_i_gap','b_pi_au_gap','b_u_gap','b_yhat_us','ibar','pi_m'}, ...
  {0.184840183326, 0.002967893292, -0.024559316990, 1.314594692433, 0.035919672713, ...
   0.040829900866, 0.106713367904, 0.206162049959, 0.019305785109, -4.589843851045, ...
   0.125890785884, 1.000000000000, 0.000461181849});
% NOTE: dln_pcom carries the *100 bridge on the AUSPAC side only; build_pv_var.m's raw literal
% coefficient is the UN-bridged production number -- printed and diffed separately below.
specPvi_dlnpcom = 0.000143220683;

specPviUip = containers.Map( ...
  {'i_us_m_ibar_us','b_g_gap','b_s_gap','b_s_gap_lag','b_yhat_nm','b_q_m_gap','b_yhat_nmk_gap', ...
   'b_yhat_dw_gap','b_i_gap','b_pi_au_gap','b_u_gap','b_yhat_us','pi_us_gap','pi_m'}, ...
  {-0.080000000000, 0.253693928187, 0.010729372277, -0.038491623043, 2.049440936593, ...
   0.055964094429, 0.068317768005, 0.114143322430, 0.432276770508, 0.034114627263, ...
   -7.892865301408, -0.042706705601, -0.060167279357, 0.000762089630});
specPviUip_dlnpcom = 0.000232911872;
% (compare() is also a LOCAL FUNCTION at the end of this file, for the same reason.)

namesPvi    = keys(specPvi);
namesPviUip = keys(specPviUip);
[maxPvi, missPvi]       = compare(freshPvi, specPvi, namesPvi);
[maxPviUip, missPviUip] = compare(freshPviUip, specPviUip, namesPviUip);

% the dln_pcom / piQ term does NOT carry a `(-1)` bare-name-in-parens deviation form in
% build_pv_var.m's output (it is a plain `dln_pcom(-1)` term, already captured by the ORIGINAL
% un-fixed parser) -- listed here for completeness of the 29-term count, not as a parser-fix target.
freshDlnPcomPvi    = NaN; if isKey(freshPvi, 'dln_pcom'), freshDlnPcomPvi = freshPvi('dln_pcom'); end
freshDlnPcomPviUip = NaN; if isKey(freshPviUip, 'dln_pcom'), freshDlnPcomPviUip = freshPviUip('dln_pcom'); end

frep('--- AU_PV_I (14 written terms + dln_pcom) ---\n');
for kk = 1:numel(namesPvi)
    nm = namesPvi{kk};
    if isKey(freshPvi, nm)
        frep('  %-14s spec=%+.12f fresh=%+.12f diff=%.3e\n', nm, specPvi(nm), freshPvi(nm), abs(freshPvi(nm)-specPvi(nm)));
    else
        frep('  %-14s MISSING from fresh recompute\n', nm);
    end
end
frep('  %-14s spec=%+.12f fresh=%+.12f diff=%.3e\n', 'dln_pcom', specPvi_dlnpcom, freshDlnPcomPvi, abs(freshDlnPcomPvi-specPvi_dlnpcom));
frep('  AU_PV_I maxdiff (13 keyed terms) = %.3e; missing = {%s}\n\n', maxPvi, strjoin(missPvi, ','));

frep('--- AU_PV_I_UIP (15 written terms + dln_pcom) ---\n');
for kk = 1:numel(namesPviUip)
    nm = namesPviUip{kk};
    if isKey(freshPviUip, nm)
        frep('  %-14s spec=%+.12f fresh=%+.12f diff=%.3e\n', nm, specPviUip(nm), freshPviUip(nm), abs(freshPviUip(nm)-specPviUip(nm)));
    else
        frep('  %-14s MISSING from fresh recompute\n', nm);
    end
end
frep('  %-14s spec=%+.12f fresh=%+.12f diff=%.3e\n', 'dln_pcom', specPviUip_dlnpcom, freshDlnPcomPviUip, abs(freshDlnPcomPviUip-specPviUip_dlnpcom));
frep('  AU_PV_I_UIP maxdiff (14 keyed terms) = %.3e; missing = {%s}\n\n', maxPviUip, strjoin(missPviUip, ','));

allctrl = isempty(missPvi) && isempty(missPviUip) && maxPvi < 1e-12 && maxPviUip < 1e-12 ...
          && abs(freshDlnPcomPvi - specPvi_dlnpcom) < 1e-12 && abs(freshDlnPcomPviUip - specPviUip_dlnpcom) < 1e-12;
if allctrl
    frep('C5 (RE-SPECIFIED): PASS -- all 29 written coefficients match to 1e-12, including the\n');
    frep('pi_m deviation-form pair (AU_PV_I''s and AU_PV_I_UIP''s), captured by the fixed parser\n');
    frep('\\*\\(?(\\w+)\\(-1\\).\n');
else
    frep('C5 (RE-SPECIFIED): FAIL -- see diffs/missing above.\n');
end
fclose(fid);
fprintf('c5_phi_recompute: report written to %s\n', report);
type(report);

% ============================================================================
% LOCAL FUNCTIONS (must follow all script-level statements, MATLAB script-function rule)
% ============================================================================
function m = local_parse(expr)
    m = containers.Map();
    m0 = regexp(expr, '([+-]?[0-9.]+)\*\(i_us-ibar_us\)', 'tokens', 'once');
    if ~isempty(m0), m('i_us_m_ibar_us') = str2double(m0{1}); end
    toks = regexp(expr, '([+-]?[0-9.]+)\*\(?([a-zA-Z_][a-zA-Z0-9_]*)\(-1\)', 'tokens');
    for t = 1:numel(toks)
        m(toks{t}{2}) = str2double(toks{t}{1});
    end
end

function [maxdiff, missing] = compare(fresh, spec, names)
    maxdiff = 0; missing = {};
    for kk = 1:numel(names)
        nm = names{kk};
        if isKey(fresh, nm) && isKey(spec, nm)
            maxdiff = max(maxdiff, abs(fresh(nm) - spec(nm)));
        else
            missing{end+1} = nm; %#ok<AGROW>
        end
    end
end
