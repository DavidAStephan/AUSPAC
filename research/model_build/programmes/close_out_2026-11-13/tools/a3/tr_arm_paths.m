% tr_arm_paths -- programme A3 group TR (2026-11-17; spec specs/a3/TRADE.md, findings 4 (T3), 11 (X1) and 12 (T4)). DRAFT PROBE, NOT RUN BY ITS
% AUTHOR. A read: it changes nothing. It is tools/a3/cl_arm_paths.m (group CL) with three additions the TR reads need:
%   (1) PER-EXOGENOUS sizes and kinds inside one arm (a linked world-demand + US-gap arm mixes a permanent LEVEL on AU_WDR_L, a fraction, with a
%       one-quarter RESIDUAL on res_AU_YHAT_US, a percent);
%   (2) a kind 'decay' (imp*rho^(q-1) in quarter q), for a world-demand path that follows the US gap's own persistence;
%   (3) OPTIONAL exogenous names ('?name'): skipped, with a note, in a regime that does not carry them (the belief partner res_bs_yhat_us in MCE).
% Same machinery as cl_arm_paths.m / dev_panel.m: R0 = auspac_baseline + simul_backward_model (exact for any per-exogenous shape); MCE =
% pf_exhibit_setup + pf_solve_auspac, no-shock first, the shocked path seeded from it. ⚠ pf_solve_auspac applies ONE scalar a.shock times ONE
% a.shape to every exogenous of the arm (pf_solve_auspac.m:165-175), so an MCE arm whose exogenous differ in size or shape is NOT solved: it prints
% 'MCE <arm> MIXED (solve its components as separate arms and add them)' -- the spec reads the linked arm in MCE as the sum of its two components.
% Run it in the DEV WORKSPACE (tr_ws_run.sh does that for the record joint and one variant):
%   cd ~/AUSPAC_devws/auspac/model; TRA_OUT=... TRA_ARMS=... TRA_VARS=... $AUSPAC_MATLAB -batch "addpath('<dynare>'); dynare_config; \
%      addpath('<abs path to tools/a3>'); addpath('../probes'); tr_arm_paths"            Token: 'TR ARM PATHS: DONE'
% ENV
%   TRA_ARMS    'label:exo=size/kind[/rho]+exo=size/kind;label2:...'   kind = res (quarter 1 only) | level (every quarter) | decay (size*rho^(q-1)).
%               Units are each exogenous's own: AU_WDR_L is a log level (FRACTION, 0.01 = +1 %); res_AU_YHAT_US and res_bs_yhat_us are PERCENT
%               (1 = +1 % of US output; AU_YHAT_US is read /100 by every live reader except the RV2.2 US rule and Phillips curve, which read percent).
%               The record's US-gap shock (the reference's SHARED eps_q_us, archive/au_pac.mod:2109 and :2323) fires the live AND the belief residual
%               by the same amount (the belief_partner.m rule; this pair is not in its table because no class arm shocks the US gap).
%               Examples (spec TRADE.md section 5):
%                 yus:res_AU_YHAT_US=1/res+?res_bs_yhat_us=1/res          US gap +1 %, AR 0.8057 (belief partner, R0 and HY only)
%                 wdr:AU_WDR_L=0.01/level                                  = the class arm eps_wdr (control: exports +0.149 @Q14 R0, class table)
%                 link_perm:AU_WDR_L=0.01/level+res_AU_YHAT_US=1/res+?res_bs_yhat_us=1/res
%                 link_temp:AU_WDR_L=0.01/decay/0.8057+res_AU_YHAT_US=1/res+?res_bs_yhat_us=1/res
%   TRA_VARS    comma list; log: = 100*log(shock/no-shock) (%), x100: = 100*difference (a fraction-class variable in %), plain = difference
%               (a percent-class variable, or a rate), e.g. log:AU_X,log:AU_X_NR,log:AU_X_RES,log:AU_YER,AU_S_GAP,AU_S_BAR,AU_PV_I_UIP,AU_I_US
%   TRA_REGIMES R0 (default) | R0,MCE     TRA_RT (R0 horizon, 200)     TRA_MT (MCE horizon, 100)     TRA_OUT (required)     TRA_TAG
%   TRA_Q       quarter grid (default '1 2 3 4 5 6 8 10 12 14 16 20 24 30 40 60 80')
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'tr_arm_paths: CWD must be auspac/model (of the dev workspace)');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
out = getenv('TRA_OUT'); assert(~isempty(out), 'tr_arm_paths: TRA_OUT is required');
regs = getenv('TRA_REGIMES'); if isempty(regs), regs = 'R0'; end; REGS = strsplit(regs, ',');
RT = str2double(getenv('TRA_RT')); if ~isfinite(RT), RT = 200; end
MT = str2double(getenv('TRA_MT')); if ~isfinite(MT), MT = 100; end
Q = str2num(getenv('TRA_Q')); if isempty(Q), Q = [1 2 3 4 5 6 8 10 12 14 16 20 24 30 40 60 80]; end %#ok<ST2NM>
VARS = strtrim(strsplit(getenv('TRA_VARS'), ',')); assert(~isempty(VARS{1}), 'tr_arm_paths: TRA_VARS is required');
A = struct('lab', {}, 'exo', {}, 'imp', {}, 'kind', {}, 'rho', {}, 'opt', {});
for s = strsplit(getenv('TRA_ARMS'), ';')
    if isempty(strtrim(s{1})), continue, end
    c = strfind(s{1}, ':'); assert(~isempty(c), 'tr_arm_paths: bad arm spec %s (label:...)', s{1});
    lab = strtrim(s{1}(1:c(1)-1)); parts = strsplit(strtrim(s{1}(c(1)+1:end)), '+');
    a = struct('lab', lab, 'exo', {{}}, 'imp', [], 'kind', {{}}, 'rho', [], 'opt', []);
    for p = parts
        e = strsplit(p{1}, '='); assert(numel(e) == 2, 'tr_arm_paths: bad exogenous spec %s', p{1});
        f = strsplit(e{2}, '/'); kd = f{2}; assert(any(strcmp(kd, {'res', 'level', 'decay'})), 'tr_arm_paths: bad kind %s', kd);
        rh = NaN; if strcmp(kd, 'decay'), assert(numel(f) == 3, 'tr_arm_paths: decay needs /rho'); rh = str2double(f{3}); end
        nm = strtrim(e{1}); op = startsWith(nm, '?'); if op, nm = nm(2:end); end
        a.exo{end+1} = nm; a.imp(end+1) = str2double(f{1}); a.kind{end+1} = kd; a.rho(end+1) = rh; a.opt(end+1) = op;
    end
    A(end+1) = a; %#ok<SAGROW>
end
assert(~isempty(A), 'tr_arm_paths: TRA_ARMS is required');
[~, sha] = system('git hash-object consumption_joint.mod'); t00 = tic;
fid = fopen(out, 'w'); assert(fid > 0, 'tr_arm_paths: cannot open %s', out);   % closed explicitly at the end
fprintf(fid, '# tr_arm_paths | %s | joint %s | %s | regimes %s | R0 T %d | MCE T %d\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')), ...
        strtrim(sha), getenv('TRA_TAG'), regs, RT, MT);
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
if any(strcmp(REGS, 'R0'))
    evalc('[init, innov0, exon, last] = auspac_baseline(RT);'); rs = (last+1):(last+RT); s0 = simul_backward_model(init, RT, innov0);
    for k = 1:numel(A)
        X1 = innov0.data; used = {};
        for j = 1:numel(A(k).exo)
            ix = find(strcmp(exon, A(k).exo{j}));
            if isempty(ix), assert(A(k).opt(j) == 1, 'tr_arm_paths: %s names a missing exogenous %s', A(k).lab, A(k).exo{j}); continue, end
            X1(:, ix) = X1(:, ix) + A(k).imp(j) * local_shape(A(k).kind{j}, A(k).rho(j), size(X1, 1)); used{end+1} = A(k).exo{j}; %#ok<SAGROW>
        end
        s1 = simul_backward_model(init, RT, dseries(X1, last+1, exon));
        local_write(fid, 'R0', A(k), used, VARS, @(v) s1{v}(rs).data, @(v) s0{v}(rs).data, Q);
    end
    fprintf('tr_arm_paths R0: %d arms, %.0f s\n', numel(A), toc(t00));
end
if any(strcmp(REGS, 'MCE'))
    S0 = pf_exhibit_setup(MT); mlP = S0.mlP; en = M_.endo_names;
    b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul; [oo0, d0] = pf_solve_auspac(MT, S0.a, b0);
    assert(d0.ok && d0.relres < 1e-10, 'tr_arm_paths: the MCE no-shock path did not converge (relres %.2e)', d0.relres);
    g = @(oo, v) local_row(oo, en, v, mlP, MT);
    for k = 1:numel(A)
        keep = false(1, numel(A(k).exo)); jx = zeros(1, numel(A(k).exo));
        for j = 1:numel(A(k).exo)
            i = find(strcmp(S0.xnames, A(k).exo{j}));
            if isscalar(i) && S0.a.x2p(i) > 0, keep(j) = true; jx(j) = i; continue, end
            if ~A(k).opt(j), fprintf(fid, '\nMCE %s EXO-NOT-MAPPED (%s)\n', A(k).lab, A(k).exo{j}); keep(:) = false; break, end
            fprintf(fid, '\nMCE %s: optional %s not carried by the MCE model, skipped\n', A(k).lab, A(k).exo{j});
        end
        if ~any(keep), continue, end
        kk = find(keep); sh = arrayfun(@(j) {local_shape(A(k).kind{j}, A(k).rho(j), MT) * A(k).imp(j)}, kk);
        if any(cellfun(@(z) max(abs(z - sh{1})) > 0, sh)), fprintf(fid, '\nMCE %s MIXED (solve its components as separate arms and add them)\n', A(k).lab); continue, end
        a = S0.a; a.ishk = jx(kk); a.shock = A(k).imp(kk(1)); a.shape = local_shape(A(k).kind{kk(1)}, A(k).rho(kk(1)), MT);
        b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul; [oo1, d1] = pf_solve_auspac(MT, a, b1);
        if ~(d1.ok && isfinite(d1.relres) && d1.relres < 1e-10), fprintf(fid, '\nMCE %s REFUSED relres %.1e\n', A(k).lab, d1.relres); continue, end
        local_write(fid, 'MCE', A(k), A(k).exo(kk), VARS, @(v) g(oo1, v), @(v) g(oo0, v), Q);
    end
    fprintf('tr_arm_paths MCE: T = %d, %.0f s cumulative\n', MT, toc(t00));
end
fprintf(fid, 'TR ARM PATHS: DONE\n'); fclose(fid); fprintf('TR ARM PATHS: DONE (%s; %.0f s)\n', out, toc(t00));

function x = local_row(oo, en, v, mlP, MT)
i = find(strcmp(en, v)); assert(numel(i) == 1, 'tr_arm_paths: %s is not an MCE endogenous', v); x = oo.endo_simul(i, mlP+(1:MT))';
end
function s = local_shape(kind, rho, T)
switch kind
    case 'res',   s = [1; zeros(T-1, 1)];
    case 'level', s = ones(T, 1);
    case 'decay', s = rho .^ (0:T-1)';
end
end
function local_write(fid, reg, a, used, VARS, f1, f0, Q)
d = cell(1, numel(a.exo)); for j = 1:numel(a.exo), d{j} = sprintf('%s=%g/%s', a.exo{j}, a.imp(j), a.kind{j}); if strcmp(a.kind{j}, 'decay'), d{j} = sprintf('%s/%g', d{j}, a.rho(j)); end, end
fprintf(fid, '\n%s  %s  (%s; fired: %s)\n%-22s', reg, a.lab, strjoin(d, ' + '), strjoin(used, ','), 'variable');
for q = Q, fprintf(fid, '%9s', sprintf('Q%d', q)); end
fprintf(fid, '\n');
for j = 1:numel(VARS)
    v = VARS{j};
    try
        if startsWith(v, 'log:'), n = v(5:end); dv = 100*log(f1(n)./f0(n));
        elseif startsWith(v, 'x100:'), n = v(6:end); dv = 100*(f1(n) - f0(n));
        else, dv = f1(v) - f0(v);
        end
    catch e
        fprintf(fid, '%-22s  NOT READ (%s)\n', v, strrep(e.message, newline, ' ')); continue
    end
    qq = Q(Q <= numel(dv)); fprintf(fid, '%-22s%s\n', v, sprintf('%+9.4f', dv(qq)));
end
end
