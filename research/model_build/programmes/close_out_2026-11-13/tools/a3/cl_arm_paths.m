% cl_arm_paths -- programme A3 group CL (2026-11-17; spec specs/a3/CL.md). DRAFT PROBE, NOT RUN BY ITS AUTHOR. A read: it changes nothing.
% The paths (shock minus no-shock) of ANY model variables on ANY arm, in R0 and optionally MCE, at a quarter grid, on the joint model in
% the CWD. It exists because (i) the dev panel reads only the class legs at their peak, and the CL reads need hours, the real wage, the
% labour share and named quarters (Q1..Q5, Q15); (ii) no class arm shocks the WAGE residual (finding 9): an arm here is any exogenous set.
% The R0 and MCE machinery is dev_panel.m's (auspac/probes/dev_panel.m: auspac_baseline + simul_backward_model; pf_exhibit_setup +
% pf_solve_auspac with the no-shock path first and the shocked path seeded from it), so its numbers compare with a dev panel at the same
% horizons, not with the class table. Run it in the DEV WORKSPACE after run_dev.sh (or cl_ws_run.sh) has put the joint to read there:
%   cd ~/AUSPAC_devws/auspac/model; CLA_OUT=... CLA_ARMS=... CLA_VARS=... $AUSPAC_MATLAB -batch "addpath('<dynare>'); dynare_config; \
%      addpath('<abs path to tools/a3>'); addpath('../probes'); cl_arm_paths"            Token: 'CL ARM PATHS: DONE'
% ENV
%   CLA_ARMS    'label:exo1+exo2:size:kind;...'  kind = res (quarter 1 only) | level (every quarter). Sizes as the class table's ARM lines:
%               eps_i  res_AU_I_GAP+res_bs_i_gap:0.25:res      eps_g  res_AU_G:0.043798265:res      eps_c  res_AU_HH_COR:0.018887296:res
%               eps_pop_bar  AU_POP_L+AU_NSUP_L+AU_LSUP_L:0.01:level      eps_ustar  AU_UBAR:-1:level      eps_eff_bar  AU_EFF_L:0.01:level
%               eps_w (NEW, finding 9)  res_AU_W:0.01:res   (+1 % on the wage's growth equation in quarter 1; the wage level is I(1) since WP3)
%   CLA_VARS    comma list; prefix log: = 100*log(shock/no-shock) (%), x100: = 100*difference (a log-level variable in %), plain = difference
%               e.g. log:AU_HH_COR,log:AU_L_MKT,AU_U,x100:AU_RW_L,log:AU_W,log:AU_PQ_NM,x100:AU_L_TARGET,lsh,log:AU_YER,x100:AU_Y_GAP
%               'lsh' = 100*(log(AU_COE/AU_YEN) shock - no-shock): the labour share's log deviation (unit-free)
%   CLA_REGIMES R0 (default) | R0,MCE     CLA_RT (R0 horizon, 200)     CLA_MT (MCE horizon, 100)
%   CLA_Q       quarter grid (default '1 2 3 4 5 6 8 10 12 15 16 20 24 30 40 60 80')     CLA_OUT (required)     CLA_TAG (free text for the header)
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'cl_arm_paths: CWD must be auspac/model (of the dev workspace)');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
out = getenv('CLA_OUT'); assert(~isempty(out), 'cl_arm_paths: CLA_OUT is required');
regs = getenv('CLA_REGIMES'); if isempty(regs), regs = 'R0'; end; REGS = strsplit(regs, ',');
RT = str2double(getenv('CLA_RT')); if ~isfinite(RT), RT = 200; end
MT = str2double(getenv('CLA_MT')); if ~isfinite(MT), MT = 100; end
Q = str2num(getenv('CLA_Q')); if isempty(Q), Q = [1 2 3 4 5 6 8 10 12 15 16 20 24 30 40 60 80]; end %#ok<ST2NM>
VARS = strtrim(strsplit(getenv('CLA_VARS'), ',')); assert(~isempty(VARS{1}), 'cl_arm_paths: CLA_VARS is required');
A = struct('lab', {}, 'exo', {}, 'imp', {}, 'kind', {});
for s = strsplit(getenv('CLA_ARMS'), ';')
    if isempty(strtrim(s{1})), continue, end
    f = strsplit(strtrim(s{1}), ':'); assert(numel(f) == 4 && any(strcmp(f{4}, {'res', 'level'})), 'cl_arm_paths: bad arm spec %s', s{1});
    A(end+1) = struct('lab', f{1}, 'exo', {strsplit(f{2}, '+')}, 'imp', str2double(f{3}), 'kind', f{4}); %#ok<SAGROW>
end
assert(~isempty(A), 'cl_arm_paths: CLA_ARMS is required');
[~, sha] = system('git hash-object consumption_joint.mod'); t00 = tic;
fid = fopen(out, 'w'); assert(fid > 0, 'cl_arm_paths: cannot open %s', out);   % closed explicitly at the end (a script's onCleanup does not fire at its end)
fprintf(fid, '# cl_arm_paths | %s | joint %s | %s | regimes %s | R0 T %d | MCE T %d\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')), ...
        strtrim(sha), getenv('CLA_TAG'), regs, RT, MT);
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
if any(strcmp(REGS, 'R0'))
    evalc('[init, innov0, exon, last] = auspac_baseline(RT);'); rs = (last+1):(last+RT); s0 = simul_backward_model(init, RT, innov0);
    for k = 1:numel(A)
        ix = find(ismember(exon, A(k).exo)); assert(numel(ix) == numel(A(k).exo), 'cl_arm_paths: %s names a missing exogenous', A(k).lab);
        X1 = innov0.data; X1(:, ix) = X1(:, ix) + A(k).imp * local_shape(A(k).kind, size(X1, 1));
        s1 = simul_backward_model(init, RT, dseries(X1, last+1, exon));
        local_write(fid, 'R0', A(k), VARS, @(v) s1{v}(rs).data, @(v) s0{v}(rs).data, Q);
    end
    fprintf('cl_arm_paths R0: %d arms, %.0f s\n', numel(A), toc(t00));
end
if any(strcmp(REGS, 'MCE'))
    S0 = pf_exhibit_setup(MT); mlP = S0.mlP; en = M_.endo_names;   % the MCE model's names, read where dev_panel.m reads them
    b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul; [oo0, d0] = pf_solve_auspac(MT, S0.a, b0);
    assert(d0.ok && d0.relres < 1e-10, 'cl_arm_paths: the MCE no-shock path did not converge (relres %.2e)', d0.relres);
    g = @(oo, v) local_row(oo, en, v, mlP, MT);
    for k = 1:numel(A)
        a = S0.a; a.ishk = find(ismember(S0.xnames, A(k).exo));
        if numel(a.ishk) ~= numel(A(k).exo) || ~all(S0.a.x2p(a.ishk) > 0), fprintf(fid, 'MCE %s EXO-NOT-MAPPED\n', A(k).lab); continue, end
        a.shock = A(k).imp; a.shape = local_shape(A(k).kind, MT);
        b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul; [oo1, d1] = pf_solve_auspac(MT, a, b1);
        if ~(d1.ok && isfinite(d1.relres) && d1.relres < 1e-10), fprintf(fid, 'MCE %s REFUSED relres %.1e\n', A(k).lab, d1.relres); continue, end
        local_write(fid, 'MCE', A(k), VARS, @(v) g(oo1, v), @(v) g(oo0, v), Q);
    end
    fprintf('cl_arm_paths MCE: T = %d, %.0f s cumulative\n', MT, toc(t00));
end
fprintf(fid, 'CL ARM PATHS: DONE\n'); fclose(fid); fprintf('CL ARM PATHS: DONE (%s; %.0f s)\n', out, toc(t00));

function x = local_row(oo, en, v, mlP, MT)
i = find(strcmp(en, v)); assert(numel(i) == 1, 'cl_arm_paths: %s is not an MCE endogenous', v); x = oo.endo_simul(i, mlP+(1:MT))';
end
function s = local_shape(kind, T)
if strcmp(kind, 'res'), s = [1; zeros(T-1, 1)]; else, s = ones(T, 1); end
end
function local_write(fid, reg, a, VARS, f1, f0, Q)
fprintf(fid, '\n%s  %s  (%s, %s %g)\n%-22s', reg, a.lab, strjoin(a.exo, '+'), a.kind, a.imp, 'variable');
for q = Q, fprintf(fid, '%9s', sprintf('Q%d', q)); end
fprintf(fid, '\n');
for j = 1:numel(VARS)
    v = VARS{j};
    try
        if strcmp(v, 'lsh'), d = 100*((log(f1('AU_COE')) - log(f1('AU_YEN'))) - (log(f0('AU_COE')) - log(f0('AU_YEN'))));
        elseif startsWith(v, 'log:'), n = v(5:end); d = 100*log(f1(n)./f0(n));
        elseif startsWith(v, 'x100:'), n = v(6:end); d = 100*(f1(n) - f0(n));
        else, d = f1(v) - f0(v);
        end
    catch e
        fprintf(fid, '%-22s  NOT READ (%s)\n', v, strrep(e.message, newline, ' ')); continue
    end
    qq = Q(Q <= numel(d)); fprintf(fid, '%-22s%s\n', v, sprintf('%+9.4f', d(qq)));
end
end
