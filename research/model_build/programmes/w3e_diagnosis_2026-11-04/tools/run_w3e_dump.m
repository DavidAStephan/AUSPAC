% run_w3e_dump -- W3e diagnosis (register §1.-1129): the live PF gate, copied by make_w3e_dump.py, with its report in evidence/ and the T* dump.
% Same setup as auspac/probes/run_pf_gates_only.m. Token 'W3E DUMP: WRITTEN'.
here = fileparts(mfilename('fullpath')); repo = fileparts(fileparts(fileparts(fileparts(fileparts(here)))));
addpath(fullfile(repo, 'auspac')); addpath(auspac_paths('dynare')); dynare_config; set(0,'DefaultFigureVisible','off');
root = fullfile(repo, 'auspac'); addpath(root); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'gates'));
addpath(fullfile(root, 'model')); addpath(here);
setenv('W3E_DUMP', fullfile(fileparts(here), 'evidence', 'w3e'));
try
    cd(fullfile(root, 'model'));
    w3e_dump_gates;
catch ME
    fprintf('W3E DUMP: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
