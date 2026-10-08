% run_target_info_probe — Design II feasibility (register §1.-69 §5).
% Questions: (1) does the composite-target .mod compile through the MATLAB layer;
% (2) WHICH updater mints the h-vectors for a composite target (pac.update.expectation
% has no components branch in the shipped source; pac.update.parameters does);
% (3) are the minted per-component vectors + GN finite and sensibly shaped
% (dd component loads the trend, ll component loads the gap).
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
root = fileparts(mfilename('fullpath'));
cd(root);
try
    fprintf('=== TARGET_INFO PROBE: compile ===\n');
    if isfolder(fullfile(root,'+target_info_probe')), rmdir('+target_info_probe','s'); end
    if isfolder(fullfile(root,'target_info_probe')), rmdir('target_info_probe','s'); end
    dynare('target_info_probe', 'nopreprocessoroutput', 'notime');
    fprintf('TARGET_INFO_COMPILE: PASS\n');

    fprintf('=== TARGET_INFO PROBE: initialize ===\n');
    pac.initialize('pac_probe');
    fprintf('TARGET_INFO_INITIALIZE: PASS\n');

    fprintf('=== TARGET_INFO PROBE: mint ===\n');
    minted = '';
    try
        pac.update.expectation('pac_probe');
        minted = 'pac.update.expectation';
    catch ME1
        fprintf('pac.update.expectation failed: %s\n', ME1.message);
        try
            pac.update.parameters('pac_probe', M_, oo_);
            minted = 'pac.update.parameters(name, M_, oo_)';
        catch ME2
            fprintf('pac.update.parameters(name,M_,oo_) failed: %s\n', ME2.message);
            M_ = pac.update.parameters('pac_probe', M_, oo_, true);
            minted = 'pac.update.parameters with verbose';
        end
    end
    fprintf('TARGET_INFO_MINT: PASS via %s\n', minted);

    fid = fopen('target_info_probe_hvec.txt', 'w');
    fprintf(fid, 'composite-target probe mint via %s\n', minted);
    for i = 1:numel(M_.param_names)
        nm = M_.param_names{i};
        if startsWith(nm, 'h_') || contains(nm, 'growth_neutrality') || startsWith(nm, 'pe_')
            fprintf(fid, '%s = %.16f\n', nm, M_.params(i));
        end
    end
    fclose(fid);
    type('target_info_probe_hvec.txt');
    fprintf('TARGET_INFO_PROBE: ALL PASS\n');
catch ME
    fprintf('TARGET_INFO_PROBE: FAIL\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
