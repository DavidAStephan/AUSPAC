function sp_j_base(out, Ra, Rb)
% sp_j_base -- SP.J bar: the no-shock baseline path (R0) of consumption and GDP at Q1/Q8/Q40, model root Rb vs Ra. Token 'SP_J BASE: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
V = struct();
for c = {Ra, Rb}
    R = c{1}; cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime'); options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12;
    evalc('[init, innov0, exon, last] = auspac_baseline(200);'); s0 = auspac_simul_bw(init, 200, innov0); r = (last+1):(last+200);
    V.(matlab.lang.makeValidName(['m' num2str(numel(fieldnames(V)))])) = [log(s0.AU_HH_COR(r).data) log(s0.AU_YER(r).data)];
    rmpath(R); rmpath(fullfile(R, 'parity')); rmpath(fullfile(R, 'probes'));
end
f = fieldnames(V); a = V.(f{1}); b = V.(f{2}); d = 100*(b - a); Q = [1 8 40];
fid = fopen(out, 'w'); fprintf(fid, 'SP_J BASE | no-shock path, %s minus %s (%%)\n', Rb, Ra);
fprintf(fid, 'consumption Q1/Q8/Q40: %+.3f %+.3f %+.3f | GDP Q1/Q8/Q40: %+.3f %+.3f %+.3f\nSP_J BASE: DONE\n', d(Q,1), d(Q,2)); fclose(fid); type(out);
end
