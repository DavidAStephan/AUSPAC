% m7_feer_ecform.m -- M7 deep dive: measure the FEER channel's response profile across all
% three regimes, for whatever au_pac.mod currently says.
%
% Run it twice (baseline, then with a candidate edit) and diff the two outputs. It does NOT
% edit au_pac.mod and does not write any committed artefact -- output goes to
% m7_feer_ecform_out.txt (gitignored) or to the file named in the M7_ECFORM_OUT env var.
%
% Objects dumped, chosen to be exactly the quantities M7 and the gates argue about:
%   (1) monetary eps_i -> s_gap: trough, hump, PHASE RATIO   [check_bk_var FX_PHASE_PIN]
%   (2) permanent-ToT eps_tot_perm -> s_gap and yhat_au terminal   [check_bk_var nonmon]
%   (3) commodity eps_pcom -> s_gap peak                      [the original M7 object]
%   (4) max|eig|                                              [stationarity]
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

outfile = getenv('M7_ECFORM_OUT');
if isempty(outfile), outfile = 'diagnostics/m7_feer_ecform_out.txt'; end

H = 200;
L = {};
L{end+1} = sprintf('===== m7_feer_ecform  (%s) =====', datestr(now,31));

for rnum = [0 2 1]
    clear oo_ M_ options_;
    evalc(sprintf('dynare au_pac.mod -DREGIME=%d nograph nolog', rnum));
    switch rnum
        case 0, rname = 'REGIME=0 VAR (production)';
        case 1, rname = 'REGIME=1 full-MCE';
        case 2, rname = 'REGIME=2 HYBRID';
    end

    T = oo_.dr.ghx; R = oo_.dr.ghu;
    % rebuild the full state transition on the DR ordering
    nstatic = M_.nstatic; npred = M_.npred; nboth = M_.nboth;
    iv = oo_.dr.order_var; n = M_.endo_nbr;
    Tfull = zeros(n,n); Rfull = zeros(n, M_.exo_nbr);
    ipred = oo_.dr.order_var(nstatic+1 : nstatic+npred+nboth);
    Tfull(iv, ipred) = oo_.dr.ghx; Rfull(iv, :) = oo_.dr.ghu;
    me = max(abs(eig(Tfull)));

    row = @(nm) find(strcmp(M_.endo_names, nm), 1);
    col = @(nm) find(strcmp(M_.exo_names, nm), 1);
    path = @(sh, tgt, scl) local_path(Tfull, Rfull, col(sh), row(tgt), scl, H);

    % (1) monetary: 100bp = 0.25 %/q.  ECONOMIC-impulse convention, matching check_bk_var
    % (R(:,j)*tgt, NOT tgt/sd) so magnitudes are directly comparable with the gate reports.
    s_i = path('eps_i','s_gap', 0.25) * 100;         % per cent
    [tr, tq] = min(s_i(1:min(12,H)));                % trough inside the transmission window
    seg = s_i(tq:end); [hp, hq] = max(seg); hq = hq + tq - 1;
    ratio = max(hp,0)/max(abs(tr), eps);
    L{end+1} = sprintf('%-28s max|eig| %.9f', rname, me);
    L{end+1} = sprintf('   eps_i  -> s_gap : trough %+7.4f%% @Q%d ; hump %+7.4f%% @Q%d ; RATIO %.4f', ...
        tr, tq, hp, hq, ratio);

    % (2) permanent ToT
    s_tp = path('eps_tot_perm','s_gap', 10.0) * 100;
    y_tp = path('eps_tot_perm','yhat_au', 10.0) * 100;
    [pk_y, pq_y] = max(abs(y_tp));
    L{end+1} = sprintf('   eps_tot_perm    : s_gap end %+7.4f%% ; yhat_au peak %+7.4f%% @Q%d end %+7.4f%% ; |end|/|peak| %.4f', ...
        s_tp(end), y_tp(pq_y), pq_y, y_tp(end), abs(y_tp(end))/max(pk_y,eps));

    % (3) commodity
    s_pc = path('eps_pcom','s_gap', 10.0) * 100;
    [pk_s, pq_s] = min(s_pc);
    L{end+1} = sprintf('   eps_pcom-> s_gap : peak %+7.4f%% @Q%d', pk_s, pq_s);
end

txt = strjoin(L, newline);
fid = fopen(outfile,'w'); fprintf(fid,'%s\n',txt); fclose(fid);
disp(txt);

function p = local_path(T, R, jc, ir, scl, H)
    n = size(T,1); x = R(:,jc)*scl; p = zeros(H,1); p(1) = x(ir);
    for t = 2:H, x = T*x; p(t) = x(ir); end
end
