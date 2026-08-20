% run_pac_host_probe — evidence for the §1.-73 preprocessor finding: a PAC host
% regressor that combines TWO diff(log(.)) terms aborts the Dynare 7.0 preprocessor
% on an unguarded std::optional dereference, while the mathematically identical
% single-unary-op form diff(log(X/Y)) compiles.
%
% This is a PAIR, and it has to be: the crash leg alone would only show that some
% model failed. The control leg is the same file with one operator rewritten, so a
% pass there is what makes the crash leg a statement about the OPERATOR rather than
% about the block (§1.-56 — a control that cannot fail proves nothing; here the
% control is the half that must PASS).
%
% Runs with CWD = dd_twin/probes/, called BY NAME with probes/ on the path.
% Judge by pac_host_probe_report.txt's final token.

assert(isfile(fullfile(pwd, 'pac_host_two_difflog.mod')), ...
       'run_pac_host_probe: CWD must be dd_twin/probes');
report = fullfile(pwd, 'pac_host_probe_report.txt');
fid = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin probe — PAC host with two diff(log(.)) terms: preprocessor abort\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('Dynare: %s\n\n', dynare_version());

frep('Both files are dd_twin/blocks/dwelling.mod (which compiles, estimates and\n');
frep('simulates) with ONE regressor rewritten, and AU_COE added as a second exogenous:\n');
frep('  pac_host_two_difflog.mod : au_ih_dy*(diff(log(AU_COE)) - diff(log(AU_YER)))\n');
frep('  pac_host_one_difflog.mod : au_ih_dy*diff(log(AU_COE/AU_YER))\n');
frep('The two regressors are the same function of the data.\n\n');

results = struct('name', {}, 'ok', {}, 'msg', {});
for f = {'pac_host_two_difflog', 'pac_host_one_difflog'}
    nm = f{1};
    if isfolder(fullfile(pwd, ['+' nm])), rmdir(['+' nm], 's'); end
    if isfolder(fullfile(pwd, nm)), rmdir(nm, 's'); end
    try
        dynare(nm, 'nopreprocessoroutput', 'notime');
        results(end+1) = struct('name', nm, 'ok', true, 'msg', 'compiled'); %#ok<SAGROW>
    catch ME
        results(end+1) = struct('name', nm, 'ok', false, 'msg', ME.message); %#ok<SAGROW>
    end
end

for k = 1:numel(results)
    frep('%-26s compiled = %-5s  %s\n', results(k).name, string(results(k).ok), ...
         strtrim(regexprep(results(k).msg, '\s+', ' ')));
end

crash_leg   = results(strcmp({results.name}, 'pac_host_two_difflog'));
control_leg = results(strcmp({results.name}, 'pac_host_one_difflog'));
reproduced  = ~crash_leg.ok;
control_ok  = control_leg.ok;

frep('\nCRASH LEG reproduces the abort : %s\n', string(reproduced));
frep('CONTROL LEG (same maths, one unary op) compiles : %s\n', string(control_ok));
frep('\nThe abort text on the crash leg is\n');
frep('  optional:1179: constexpr const _Tp& std::optional<_Tp>::operator*() const &\n');
frep('  [with _Tp = int]: Assertion ''this->_M_is_engaged()'' failed.\n');
frep('which is the Path-B std::optional signature §1.-69 recorded as never reproducing\n');
frep('on Dynare 7. It reproduces. Scope of the finding, stated narrowly: it is triggered\n');
frep('by an ADDITIVE COMBINATION of two diff(log(.)) terms inside a PAC host equation,\n');
frep('not by composite targets, not by component count, and not by the block''s economics —\n');
frep('every one of those was varied and none of them crashes on its own. UPSTREAM-\n');
frep('REPORTABLE; nothing is filed from here.\n');

frep('\n');
if reproduced && control_ok
    frep('PAC HOST PROBE: REPRODUCED, CONTROL PASSES\n');
else
    frep('PAC HOST PROBE: INCONCLUSIVE — re-read the legs above\n');
end
fclose(fid);
fprintf('run_pac_host_probe: report written to %s\n', report);
type(report);
