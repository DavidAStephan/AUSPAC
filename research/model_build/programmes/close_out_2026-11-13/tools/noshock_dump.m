% noshock_dump -- programme CO (2026-11-15): the R0 no-shock path of the joint in the CWD's tree, selected levels at a quarter grid, full
% precision, so that two trees can be compared (a gap-form row must leave this path unchanged). A read. CWD = auspac/model.
% ENV: ND_OUT output file; ND_T (default 200); ND_VARS "V1,V2,..." (default below); ND_SET "param=value,...".
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'noshock_dump: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 200; if ~isempty(getenv('ND_T')), T = str2double(getenv('ND_T')); end
vs = 'AU_HH_COR,AU_HH_TARGET,AU_YH_RATIO,AU_PV_YH,AU_HH_OCOR_L,AU_HH_YPOT,AU_YER,AU_IB,AU_IH,AU_M,AU_X,AU_P_C_L,AU_W,AU_S_GAP,AU_I_GAP,AU_U_GAP,AU_NFA_GDP,AU_B_G';
if ~isempty(getenv('ND_VARS')), vs = getenv('ND_VARS'); end
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
st = getenv('ND_SET');   % "param=value,..." overrides of compiled parameters (e.g. a gate off), to compare two paths in ONE tree
if ~isempty(st)
    for kv = strsplit(st, ','), p = strsplit(kv{1}, '='); j = find(strcmp(M_.param_names, strtrim(p{1})), 1);
        assert(~isempty(j), 'noshock_dump: %s is not a parameter', p{1}); M_.params(j) = str2double(p{2}); end
end
[initB, innov0B, ~, lastB] = auspac_baseline(T);
rs = (lastB+1):(lastB+T); s0 = auspac_simul_bw(initB, T, innov0B);
Q = [1 2 4 8 20 40 80 120 200]; Q = Q(Q <= T);
fid = fopen(getenv('ND_OUT'), 'w');
for v = strsplit(vs, ',')
    n = strtrim(v{1}); a = s0{n}(rs).data;
    fprintf(fid, '%-16s%s\n', n, sprintf(' %.12g', a(Q)));
end
fclose(fid); fprintf('NOSHOCK_DUMP: DONE\n');
