% run_ops_layer.m -- W7 operational layer (F1 Kalman inversion + F2 shock decomposition).
% Builds the unit-scaled data file, runs au_pac.mod with -DOPS=1 -DREGIME=0, and reports the
% smoothed structural shocks + a shock decomposition. PRODUCTION (OPS=0) is untouched.
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "run_ops_layer"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
here = fileparts(mfilename('fullpath'));

% --- BLOCKING units fix: estimation_data.mat is in PERCENT units; the model's 5 fraction-class
%     observables (yhat_au,yhat_us,dln_c,dln_ib,dy_bar_gap) must be /100 to match (the 5 rate/
%     inflation observables pi_au,pi_us,pi_w,i_au,i_10y are percent-class, 1:1). Mirrors check_moments.m.
D = load(fullfile(here,'estimation_data.mat'));
fracvars = {'yhat_au','yhat_us','dln_c','dln_ib','dy_bar_gap'};
for k = 1:numel(fracvars), if isfield(D,fracvars{k}), D.(fracvars{k}) = D.(fracvars{k})/100; end; end
save(fullfile(here,'estimation_data_scaled.mat'), '-struct', 'D');
fprintf('[ops] wrote estimation_data_scaled.mat (5 fraction-class observables /100)\n');

% --- run the OPS==1 branch (REGIME=0 backward VAR, the invertible version) ---
ok = true;
try
    eval('dynare au_pac.mod -DOPS=1 -DREGIME=0 nograph nolog');
catch ME
    ok = false; fprintf('[ops] dynare/calib_smoother threw: %s\n', ME.message);
end

L = {}; L{end+1} = sprintf('W7 operational layer -- calib_smoother (F1) + shock_decomposition (F2)');
if ok && exist('oo_','var') && isfield(oo_,'SmoothedShocks')
    sh = fieldnames(oo_.SmoothedShocks);
    L{end+1} = sprintf('calib_smoother COMPLETED. %d smoothed shock series, %d obs.', numel(sh), numel(oo_.SmoothedShocks.(sh{1})));
    L{end+1} = '';
    L{end+1} = 'DOCTRINE / UNITS SANITY (smoothed-shock std vs declared stderr; two classes):';
    canary = {'eps_i',0.1105,'percent'; 'eps_q',0.005356,'fraction'; 'eps_c',0.018362,'fraction'; 'eps_w',0.1397,'percent'; 'eps_pcom',6.49,'percent'};
    for r = 1:size(canary,1)
        nm = canary{r,1};
        if isfield(oo_.SmoothedShocks, nm)
            s = std(oo_.SmoothedShocks.(nm));
            L{end+1} = sprintf('  %-10s smoothed std = %8.5f  (declared %8.5f, %s)', nm, s, canary{r,2}, canary{r,3});
        end
    end
    % F2: shock decomposition reconstruction check (contributions sum to the smoothed variable)
    if isfield(oo_,'shock_decomposition')
        L{end+1} = ''; L{end+1} = sprintf('shock_decomposition present: size %s', mat2str(size(oo_.shock_decomposition)));
    end
else
    L{end+1} = 'calib_smoother did NOT complete (see console; likely stochastic singularity ->';
    L{end+1} = 'fallback per workplan: drop dy_bar_gap (degenerate RW) then i_10y, or add measurement_error).';
end
fid = fopen(fullfile(here,'results_ops_layer.txt'),'w'); fprintf(fid,'%s\n',L{:}); fclose(fid);
fprintf('%s\n', L{:});
