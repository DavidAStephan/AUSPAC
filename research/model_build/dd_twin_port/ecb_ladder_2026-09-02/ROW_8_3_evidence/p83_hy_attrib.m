% p83_hy_attrib -- ROW 8.3 HY no-shock non-convergence: R20 or the rlong leg itself?
% Variants on the generated consumption_joint_hyb.mod (the probe's own builder output):
%   A as built (rlong reads Form A via R20); B R20 undone (rlong reads AU_PV_I); C rlong term removed
%   from AU_S_GAP (CONTROL: must reproduce the L73H base, which solved).
% Solve = class_table_probe.m:332-364's idiom exactly. Writes only the generated hyb file (restored by
% a final rebuild) and a report in the scratchpad.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
set(0,'DefaultFigureVisible','off');
repo = '/Users/davidstephan/Documents/AUSPAC'; root = fullfile(repo,'auspac');
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity'));
addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
cd(fullfile(root,'model'));
global M_ options_
rep = fopen('/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/cff6390f-b9a6-41a2-a818-e279b1f0a202/scratchpad/p83_hy_attrib_report.txt','w');
T = 200;
pintxt = fileread(fullfile(repo,'dynare','pins','CURRENT_IRF_PINS.txt'));
tk = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once'); eps_i_shock = str2double(tk{1});
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
enames = M_.endo_names; xnamesB = M_.exo_names;
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initH, innov0H, exonH, lastH, ~] = auspac_baseline(2*T);
ishkH = find(strcmp(exonH, 'res_AU_I_GAP'));
BinitH = zeros(numel(enames), M_.maximum_lag);
for i = 1:numel(enames), BinitH(i,:) = initH{enames{i}}(lastH-M_.maximum_lag+1:lastH).data; end
XallH = zeros(2*T, numel(xnamesB));
for j = 1:numel(xnamesB), XallH(:,j) = innov0H{xnamesB{j}}.data; end

build_joint_mce(struct('mode','hybrid','fin',true));
hyb = fullfile(root,'model','consumption_joint_hyb.mod');
txtA = fileread(hyb);
subR20 = '(AU_I10Y_GAP-AU_TP_GAP-res_AU_I10Y)';
assert(numel(strfind(txtA, subR20)) == 1, 'A: R20 substitution not found exactly once');
txtB = strrep(txtA, subR20, 'AU_PV_I');
assert(numel(strfind(txtA, '-au_s_rlong*AU_RLONG_DIFF(-1)')) == 1, 'C: rlong term not found exactly once');
txtC = strrep(txtA, '-au_s_rlong*AU_RLONG_DIFF(-1)', '');
V = {'A_as_built', txtA; 'B_R20_undone', txtB; 'C_no_rlong_CONTROL', txtC};
for v = 1:size(V,1)
    fh = fopen(hyb,'w'); fwrite(fh, V{v,2}); fclose(fh);
    dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
    options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
    a0h = pf_map_auspac(enames, xnamesB, initH, lastH, BinitH, XallH, ishkH, eps_i_shock);
    opt = struct('tolmode', 'relative', 'auxinit', true);
    try
        [~, d0] = pf_solve_ramp(T, a0h, opt);
        rf = ''; if isfield(d0,'rampfail'), rf = evalc('disp(d0.rampfail)'); end
        fprintf(rep, '%-20s ok=%d relres=%.3e %s\n', V{v,1}, d0.ok, d0.relres, strtrim(rf));
        % eigen-check on the linearised hybrid: count of forward roots vs forward vars (BK)
        try
            options_.order = 1; options_.noprint = 1;
            [dr, info] = resol(0, M_, options_, oo_);
            fprintf(rep, '%-20s resol info = %s\n', V{v,1}, mat2str(info));
        catch e2
            fprintf(rep, '%-20s resol threw: %s\n', V{v,1}, e2.message);
        end
    catch e
        fprintf(rep, '%-20s THREW: %s\n', V{v,1}, e.message);
    end
end
fh = fopen(hyb,'w'); fwrite(fh, txtA); fclose(fh);
fclose(rep);
