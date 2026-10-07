% yen_tail_probe -- workstream 2 of PROMPT_NEXT_SESSION.md: decompose the no-shock NOMINAL-GDP tail excess
% epsilon = mean(100*Dlog AU_YEN - n) over Q161-200 (register §1.-635(4); yen_seam_probe_report.txt: 0.026130 %/q).
% R0 (backward) ONLY, NO model change. Extends yen_seam_probe.m's exact decomposition from the launch quarters
% to the TAIL, and splits every leg per component so the drifting one can be named:
%   100Dlog YEN - n = (100Dlog YER - g_y)                 real leg
%                   + sum_i wN_i*(PI_i - pi_ss)           price legs (signed nominal shares sum to 1)
%                   + sum_i wN_i*D(PADJ_i)                PADJ legs
%                   + sum_i (wN_i - wR_i)*100Dlog V_i     composition legs
%                   + resid2                              accounting leftover (Tornqvist weights)
% Arms: T=200 (reproduces epsilon, CT0) and T=400 (the same windows plus Q361-400: a transition or a drift?).
%
% ⚠ CWD = auspac/model, called BY NAME:
%   matlab -batch "addpath('<dynare>/matlab'); addpath('<this dir>'); yen_tail_probe"
% ⚠ dseries: ismember(nm, s.name), never isfield.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'yen_tail_probe: CWD must be auspac/model');
root = fileparts(pwd);
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'blocks'));
outdir = fileparts(mfilename('fullpath'));
out = fullfile(outdir, 'yen_tail_probe_report.txt');
fid = fopen(out, 'w'); c1f = onCleanup(@() fclose(fid));
frep = @(varargin) fprintf(fid, varargin{:});
frep('yen_tail_probe (workstream 2, §1.-635(4)) | %s | CWD=%s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), pwd);

global M_ options_
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[~, sha] = system('git hash-object consumption_joint.mod');
frep('consumption_joint.mod %s\n', strtrim(sha));
pv = @(n) M_.params(find(strcmp(M_.param_names, n), 1));
pi_ss = pv('au_pi_ss'); g_y = auspac_bgp_rate(); n_bgp = g_y + pi_ss;
frep('BGP: au_pi_ss=%.7f g_y=%.7f n=%.7f %%/q\n', pi_ss, g_y, n_bgp);

cid  = {'C','IB','IH','G','IG','X','M'};
csgn = [+1, +1,  +1,  +1, +1, +1, -1];
cEN  = {'AU_EN_C','AU_EN_IB','AU_EN_IH','AU_EN_G','AU_EN_IG','AU_EN_X','AU_EN_M'};
cV   = {'AU_HH_COR','AU_IB','AU_IH','AU_G','AU_IG','AU_X','AU_M'};
cPI  = {'AU_PI_C','AU_PI_IB','AU_PI_IH','AU_PI_G','AU_PI_G','AU_PI_X','AU_PI_M'};
cPADJ= {'AU_PADJ_C','AU_PADJ_IB','AU_PADJ_IH','AU_PADJ_NMK','AU_PADJ_NMK','AU_PADJ_X','AU_PADJ_IMP'};
nC = numel(cid);
% extra price objects printed for the "which price level does not converge" question
xPI = {'AU_PIBAR','AU_PI_AU','AU_PI_M_NE','AU_PI_M_E','AU_PI_W','AU_PI_W_NMK'};
xLV = {'AU_PCOM_L','AU_PCOM_BAR','AU_S_GAP','AU_RER'};

TARGET_EPS = 0.026130;
Tlist = [200 400];
for T = Tlist
    frep('\n================================================================================\n');
    frep('ARM T=%d (no-shock baseline, auspac_baseline(%d), simul_backward_model)\n', T, T);
    [initB, innov0B, ~, lastB, bdesc] = auspac_baseline(T);
    s0 = simul_backward_model(initB, T, innov0B);
    frep('  auspac_baseline: res_carry=%s res_window=%d\n', bdesc.res_carry, bdesc.res_window);
    rs = lastB:(lastB+T);                      % Q0..QT
    gv = @(nm) s0.(nm)(rs).data';
    EN = zeros(nC, T+1); V = EN; PI = EN; PADJ = EN;
    for k = 1:nC
        EN(k,:) = gv(cEN{k}); V(k,:) = gv(cV{k}); PI(k,:) = gv(cPI{k}); PADJ(k,:) = gv(cPADJ{k});
    end
    N = sum(csgn' .* EN, 1); R = sum(csgn' .* V, 1);
    YER = gv('AU_YER'); YEN = gv('AU_YEN');
    dYEN = 100*diff(log(YEN)); dYER = 100*diff(log(YER));        % t = 1..T
    realx = dYER - g_y;
    pr = zeros(nC, T); pa = pr; co = pr;
    wNs = zeros(nC, T); wRs = wNs;
    for t = 1:T
        p0 = t; p1 = t+1;
        wN = 0.5*(csgn' .* EN(:,p0) / N(p0) + csgn' .* EN(:,p1) / N(p1));
        wR = 0.5*(csgn' .* V(:,p0)  / R(p0) + csgn' .* V(:,p1)  / R(p1));
        wNs(:,t) = wN; wRs(:,t) = wR;
        pr(:,t) = wN .* (PI(:,p1) - pi_ss);
        pa(:,t) = wN .* (PADJ(:,p1) - PADJ(:,p0));
        co(:,t) = (wN - wR) .* (100*(log(V(:,p1)) - log(V(:,p0))));
    end
    % YER vs R: YEN = N*YER/R, so 100DlogYEN = 100DlogYER + 100DlogN - 100DlogR exactly; the price/PADJ/comp
    % legs decompose 100DlogN - 100DlogR (plus pi_ss, since the signed weights sum to 1).
    resid = dYEN - n_bgp - (realx + sum(pr,1) + sum(pa,1) + sum(co,1));
    wins = {[161 200], [101 140], [41 80]};
    if T >= 400, wins = [wins, {[241 280], [361 400]}]; end
    for iw = 1:numel(wins)
        w = wins{iw}(1):wins{iw}(2);
        frep('\n  WINDOW Q%d-%d (means, %%/q):\n', w(1), w(end));
        frep('    epsilon = mean(100DlogYEN - n)        = %+.6f\n', mean(dYEN(w) - n_bgp));
        frep('    real leg (100DlogYER - g_y)           = %+.6f\n', mean(realx(w)));
        frep('    price legs sum wN*(PI - pi_ss)        = %+.6f\n', mean(sum(pr(:,w),1)));
        frep('    PADJ legs                             = %+.6f\n', mean(sum(pa(:,w),1)));
        frep('    composition legs                      = %+.6f\n', mean(sum(co(:,w),1)));
        frep('    resid2                                = %+.3e (max |.| %.3e)\n', mean(resid(w)), max(abs(resid(w))));
        frep('    %-4s %9s %9s %11s %11s %11s %11s %12s %12s\n', 'i', 'wN', 'wR', 'PI-pi_ss', 'price leg', ...
             'comp leg', 'PADJ leg', 'DlogV-g_y', 'D(wN) /40q');
        for k = 1:nC
            dv = mean(100*(log(V(k,w+1)) - log(V(k,w)))) - g_y;
            frep('    %-4s %9.4f %9.4f %+11.6f %+11.6f %+11.6f %+11.6f %+12.6f %+12.3e\n', cid{k}, ...
                 mean(wNs(k,w)), mean(wRs(k,w)), mean(PI(k,w+1)) - pi_ss, mean(pr(k,w)), mean(co(k,w)), ...
                 mean(pa(k,w)), dv, wNs(k,w(end)) - wNs(k,w(1)));
        end
        frep('    extra inflation objects (mean - pi_ss):');
        for j = 1:numel(xPI)
            if ismember(xPI{j}, s0.name)
                x = s0.(xPI{j})(rs).data'; frep(' %s %+.5f;', xPI{j}, mean(x(w+1)) - pi_ss);
            end
        end
        frep('\n    extra level objects (change over the window):');
        for j = 1:numel(xLV)
            if ismember(xLV{j}, s0.name)
                x = s0.(xLV{j})(rs).data'; frep(' %s %+.5f;', xLV{j}, x(w(end)+1) - x(w(1)));
            end
        end
        frep('\n');
    end
    if T == 200
        ev = mean(dYEN(161:200) - n_bgp);
        ct0 = abs(ev - TARGET_EPS);
        frep('\n  CT0: |epsilon(Q161-200) - %.6f| = %.3e (bar 1e-6) : %s\n', TARGET_EPS, ct0, string(ct0 < 1e-6));
        assert(ct0 < 1e-6, 'yen_tail_probe CT0 FAILED -- STOP');
    end
    ct1 = max(abs(resid(41:end)));
    frep('  CT1: max|resid2| over Q41-Q%d = %.3e (bar 1e-3 pp) : %s\n', T, ct1, string(ct1 < 1e-3));
    % negative control: drop the import leg's composition term -- the identity must break
    rbad = resid + co(strcmp(cid,'M'),:);
    nc = max(abs(rbad(41:end))) > 10*ct1 && max(abs(rbad(41:end))) > 1e-4;
    frep('  CT1 NEGATIVE CONTROL (import composition leg dropped): max|resid| = %.3e : FIRES = %s\n', ...
         max(abs(rbad(41:end))), string(nc));
    assert(ct1 < 1e-3, 'yen_tail_probe CT1 FAILED -- STOP');
    % the level consequence: cumulative excess, and the nominal ratios' denominators
    E = cumsum(dYEN - n_bgp);
    frep('  E(t) cumulative excess: E(40)=%+.4f E(100)=%+.4f E(200)=%+.4f', E(40), E(100), E(min(200,T)));
    if T >= 400, frep(' E(300)=%+.4f E(400)=%+.4f', E(300), E(400)); end
    frep('\n  per-component PI - pi_ss at Q%d:', T);
    for k = 1:nC, frep(' %s %+.6f;', cid{k}, PI(k,end) - pi_ss); end
    frep('\n  per-component 100DlogV - g_y at Q%d:', T);
    for k = 1:nC, frep(' %s %+.6f;', cid{k}, 100*(log(V(k,end)) - log(V(k,end-1))) - g_y); end
    frep('\n');
    if T == 400
        save(fullfile(outdir, 'yen_tail_probe_T400.mat'), 'dYEN', 'dYER', 'pr', 'pa', 'co', 'wNs', 'wRs', 'PI', 'V', 'EN', 'n_bgp', 'g_y', 'pi_ss');
    end
end
frep('\nyen_tail_probe: DONE\n');
fprintf('yen_tail_probe -> %s\n', out);
