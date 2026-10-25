function sp_ld2_mech(out)
% sp_ld2_mech -- ROW SP.LD2 part 2: on the record's R0 baseline, the non-fuel import-price law's gap to its star at the launch and the price/volume paths
% after it. Token 'SP_LD2 MECH: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac';
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
en = cellstr(M_.endo_names); pn = cellstr(M_.param_names);
T = 12; [initB, innov0B, ~, lastB] = auspac_baseline(T); s = auspac_simul_bw(initB, T, innov0B);
rs = (lastB-7):(lastB+6); p('SP_LD2 MECH | launch %s | columns %s..%s\n', char(lastB), char(rs(1)), char(rs(end)));
V = en(~cellfun(@isempty, regexp(en, '^(AU_PI_M_NE|AU_PM_NE\w*|AU_P_M_NE\w*|AU_PMNE\w*|AU_STAR_M_NE\w*|AU_PI_M|AU_M|AU_M_O|AU_P_M_L|AU_PM_L)$', 'once')));
V = [V; en(~cellfun(@isempty, regexp(en, '(M_NE|MNE).*(STAR|GAP|_L)$', 'once')))];
V = unique(V, 'stable');
for k = 1:numel(V)
    if ~ismember(V{k}, s.name), continue, end
    x = s{V{k}}(rs).data; p('%-22s', V{k}); p(' %9.4f', x); p('\n');
end
q = pn(~cellfun(@isempty, regexp(pn, 'pmne', 'once'))); for k = 1:numel(q), p('%s = %.4f  ', q{k}, M_.params(strcmp(pn, q{k}))); end; p('\n');
p('SP_LD2 MECH: DONE\n');
end
