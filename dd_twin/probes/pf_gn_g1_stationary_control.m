% pf_gn_g1_stationary_control — LADDER ROW 0.8 (WORKFLOW_UNBLOCK W0.4): DEMONSTRATE that the G1
% parse survives a STATIONARY host, and that the guards it needs downstream are LOAD-BEARING.
%
% WHY A DEMONSTRATION AND NOT AN ASSERTION (§1.-360's lesson): a ruling about a behaviour is
% demonstrated, not read off the source. The stationary host this repairs only exists under
% R22(β), which is REVERTED, so the arm is built by DOCTORING A COPY OF THE GENERATED .mod TEXT —
% deleting one host's growth-neutrality term — and running the SAME function the probe calls.
% ⛔ NOTHING IS WRITTEN to any .mod: the doctored text lives in memory only.
%
% CWD CONTRACT: CWD = dd_twin/model/ (consumption_joint.mod is read by bare name), run by name:
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_pf_gn_g1_stationary_control.m')"
OUT = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'probes', ...
               'pf_gn_g1_stationary_control_report.txt');
fid = fopen(OUT, 'w');  frep = @(varargin) fprintf(fid, varargin{:});
fprintf('pf_gn_g1_stationary_control -> %s\n', OUT);
fails = {};

bwtxt   = fileread('consumption_joint.mod');
bwlines = strsplit(bwtxt, newline);
frep('dd-twin G1 STATIONARY-HOST CONTROL -- ladder row 0.8 (WORKFLOW_UNBLOCK W0.4)\n');
frep('%s\n\n', repmat('=', 1, 94));
frep('  SOURCE consumption_joint.mod (%d lines, %d bytes) read from CWD %s\n', ...
     numel(bwlines), numel(bwtxt), pwd);
frep('  The parse under test is dd_twin/probes/pf_gn_parse_hosts.m -- THE SAME FUNCTION\n');
frep('  pf_gn_wedge_probe''s G1 calls. A control that re-implements what it checks checks a copy.\n\n');

% ---------------------------------------------------------------- ARM A: the live model
[GA, mA] = pf_gn_parse_hosts(bwlines);
frep('ARM A -- THE LIVE BACKWARD MODEL (discovery mode: hosts found with build_joint_mce''s own shape)\n');
frep('  %-14s %-48s %-14s %s\n', 'host', 'cc (GN parameter)', 'trend half', 'stationary');
for k = 1:numel(GA)
    frep('  %-14s %-48s %-14s %s\n', GA(k).host, ternstr(GA(k).cc), ternstr(GA(k).trend), ...
         string(GA(k).stationary));
end
frep('  %d host(s), %d with a GN term, %d STATIONARY\n\n', mA.n, mA.ngn, mA.nstat);
if mA.nstat ~= 0
    fails{end+1} = sprintf('C1: ARM A found %d stationary host(s) in the LIVE model; the repair is being tested against a model that already carries the shape', mA.nstat);
end
% ⭐ C1b THE HOST SET ITSELF. Discovery must find the SIX PAC hosts and nothing else. Its first
% version omitted build_joint_mce's expectation-term filter and returned EIGHT -- the six plus
% AU_M and AU_G, production's growth-form ECMs, which carry no GN term either and would have been
% labelled STATIONARY PAC HOSTS. "No GN term" identifies that equation AND every ECM in the file.
frep('  C1b discovery must find the SIX PAC hosts and no ECM: got %d -- %s\n', mA.n, ...
     strjoin({GA.host}, ','));
if mA.n ~= 6
    fails{end+1} = sprintf('C1b: discovery found %d host(s), not 6 -- the shape filter is wrong (an ECM without an expectation term is not a PAC host)', mA.n);
end

% ---------------------------------------------------------------- ARM B: one host made stationary
% Pick the host to doctor by RULE, not by name: the LAST one discovered, so the arm does not
% encode which host R22(beta) happens to change.
victim = GA(end).host;  vline = GA(end).line;  vcc = GA(end).cc;
dl = bwlines;
dl{vline} = regexprep(dl{vline}, ...
    ['\+' regexptranslate('escape', vcc) '\*diff\(\w+\(-1\)\)'], '');
frep('ARM B -- ONE HOST MADE STATIONARY IN A COPY OF THE TEXT (nothing written to disk)\n');
frep('  doctored host : %s (line %d), GN term removed : %s\n', victim, vline, vcc);
frep('  line shrank %d -> %d bytes; the other %d host lines are BYTE-IDENTICAL : %s\n', ...
     numel(bwlines{vline}), numel(dl{vline}), numel(GA) - 1, ...
     string(all(arrayfun(@(g) isequal(dl{g.line}, bwlines{g.line}), GA(1:end-1)))));
if numel(dl{vline}) >= numel(bwlines{vline})
    fails{end+1} = 'C2c: the doctoring changed NOTHING -- the arm did not remove a GN term, so ARM B is not a counterfactual';
end
[GB, mB] = pf_gn_parse_hosts(dl);
frep('  %-14s %-48s %-14s %s\n', 'host', 'cc (GN parameter)', 'trend half', 'stationary');
for k = 1:numel(GB)
    frep('  %-14s %-48s %-14s %s\n', GB(k).host, ternstr(GB(k).cc), ternstr(GB(k).trend), ...
         string(GB(k).stationary));
end
frep('  %d host(s), %d with a GN term, %d STATIONARY\n', mB.n, mB.ngn, mB.nstat);
frep('  ⭐ THE PARSE RETURNED. Before this row it would have ERRORED here: pf_gn_wedge_probe.m''s\n');
frep('     G1 asserted ~isempty(tk) with the message "host %%s carries no GN term (R1 regex)".\n\n');
if mB.nstat ~= 1 || ~GB(end).stationary
    fails{end+1} = 'C2: ARM B did not return exactly ONE stationary host, and it the doctored one';
end
if mB.n ~= mA.n
    fails{end+1} = sprintf('C2b: the host COUNT moved %d -> %d -- removing a GN term must not remove a host', mA.n, mB.n);
end
same = arrayfun(@(a, b) isequal(a, b), GA(1:end-1), GB(1:end-1));
frep('  C3 the other %d host records are UNCHANGED by the doctoring : %s\n', numel(same), ...
     string(all(same)));
if ~all(same)
    fails{end+1} = 'C3: doctoring one host changed another host''s record';
end

% ---------------------------------------------------------------- C4 WHAT THE OLD CODE ACTUALLY DID
% ⛔⭐⭐⭐ THE FIRST VERSION OF THIS CONTROL DEMONSTRATED ITS PREMISE AND ASSERTED ITS CONCLUSION,
% AND THE CONCLUSION WAS FALSE. It ran contains({'aa','bb','cc'}, '') -- true, and true of the
% probe's own G3 locator too -- and then SAID that an unguarded G3 "would take mean() over the
% whole right-hand side: a wrong number, not an error". IT NEVER LOOKED AT THE NEXT LINE. The
% pre-edit probe reads
%     gnIdx = find(contains(termStrs, G(k).cc));
%     assert(isscalar(gnIdx), 'host %s GN term not uniquely located among %d split terms', h, nT);
% so an empty cc gives gnIdx = 1:nT with nT >= 6 on every host, isscalar is FALSE, and the probe
% ABORTS. There is no silent wrong number. ⇒ the verifier's STOP, and the p38 C5 class: a control
% that demonstrates its premise and asserts its conclusion while the file under test refutes it.
% WHAT IS TRUE, AND IT IS SMALLER: the abort is LOUD BUT MISDIAGNOSED -- its message says the GN
% term is "not uniquely located", i.e. AMBIGUOUS, when the truth is that the host HAS NONE. That is
% what the repair buys: zero-by-absence with the host named, instead of an abort blaming the parser.
% RUN, not asserted, on the DOCTORED host's own right-hand side.
vrhs = extractAfter(dl{vline}, '=');
vterms = strsplit(regexprep(strtrim(vrhs), ';$', ''), '+');   % any split with n > 1 suffices
vidx = find(contains(vterms, ''));                            % the pre-edit locator, empty cc
frep('\n  C4 WHAT THE PRE-EDIT CODE ACTUALLY DID WITH AN EMPTY cc, RUN on %s''s own RHS:\n', victim);
frep('     the RHS splits into %d term(s); find(contains(terms, '''')) returns %d of them\n', ...
     numel(vterms), numel(vidx));
frep('     => isscalar(gnIdx) is %s, so the PRE-EDIT probe ABORTS. It is NOT a silent wrong number.\n', ...
     string(isscalar(vidx)));
frep('     The message it aborts with is "host %s GN term not uniquely located among %d split\n', ...
     victim, numel(vterms));
frep('     terms" -- which says AMBIGUOUS where the truth is ABSENT. LOUD BUT MISDIAGNOSED, and\n');
frep('     that misdiagnosis is what the repair removes: zero BY ABSENCE, host named.\n');
if isscalar(vidx)
    fails{end+1} = 'C4: the pre-edit locator returned a SCALAR on an empty cc -- then the site really would be silent and this control''s premise is wrong';
end
if numel(vidx) ~= numel(vterms)
    fails{end+1} = 'C4: contains(terms, '''') did not match every term -- the premise about MATLAB''s contains is wrong here';
end

frep('\n%s\n', repmat('=', 1, 94));
for i = 1:numel(fails), frep('  ⛔ %s\n', fails{i}); end
if isempty(fails)
    frep('G1 STATIONARY-HOST CONTROL: PASS\n');
else
    frep('G1 STATIONARY-HOST CONTROL: FAIL (%d finding(s))\n', numel(fails));
end
fclose(fid);
type(OUT);

function s = ternstr(x)
if isempty(x), s = '(none -- STATIONARY)'; else, s = x; end
end
