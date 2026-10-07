% costpush_cf -- scratch R0 counterfactuals for the comparator cost-push arm (costpush_1pct_ruleoff).
% PROBE-ONLY, writes only to the scratchpad. CWD = auspac/model, called by name.
assert(isfile(fullfile(pwd,'consumption_joint.mod')));
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
out = fullfile(getenv('SCR'), 'costpush_cf_report.txt'); fid = fopen(out,'w'); P = @(varargin) fprintf(fid, varargin{:});
global M_ options_
T = 200;
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params;
[init, innov0, exon, last, ~] = auspac_baseline(T);
rs = (last+1):(last+T);
RF = {'au_taylor_rho',0,'au_taylor_pi_r',0,'au_taylor_u_r',0,'au_s_rho',0,'au_s_uip',0,'au_s_tot',0,'au_s_pi',0,'au_s_nfa',0};
iPQ = find(strcmp(exon,'res_AU_PQ_NM')); iE = find(strcmp(exon,'res_AU_E_L')); iS = find(strcmp(exon,'res_AU_S_GAP'));
H = [1 2 3 4 5 6 8 10 12 14 16 20 24 30 40];

CASES = {
 'A  probe arm as published (real RER held: S_GAP=0)',        {},                                   'none'
 'B  NEER held via res_AU_E_L (S_GAP=0)',                      {},                                   'E'
 'C  NEER held via S_GAP (real appreciation in S_GAP)',        {},                                   'S'
 'D  B + consumption pi/real-rate legs off',                   {'au_c_tw_pi_live',0,'au_c_tw_pi',0}, 'E'
 'F  B + user-cost capital-gains leg off (au_rkb_cgk=0)',      {'au_rkb_cgk',0},                     'E'
 'G  B + user-cost Fisher leg off (au_rkb_fisher=0)',          {'au_rkb_fisher',0},                  'E'
 'H  B + IB_NM Tobin-Q leg off (au_binv_kacc=0)',              {'au_binv_kacc',0},                   'E'
 'I  B + IB_NM accelerator off (au_binv_ygap=0)',              {'au_binv_ygap',0},                   'E'
};
for c = 1:size(CASES,1)
    M_.params = P0; setp([RF CASES{c,2}]);
    s0 = simul_backward_model(init, T, innov0);
    X0 = innov0.data; scale = 1; pin = zeros(T,1); pinS = zeros(T,1); s1 = []; b = NaN; dE = NaN; it = 0;
    for outer = 1:3
      for it = 1:60                                   % pin E_L to its no-shock path (cases B/C)
        X = X0; X(1:T,iPQ) = X(1:T,iPQ) + scale*[1; zeros(T-1,1)];
        if strcmp(CASES{c,3},'E'), X(1:T,iE) = X(1:T,iE) + pin; end
        if strcmp(CASES{c,3},'S'), X(1:T,iS) = X(1:T,iS) + pinS; end
        try
            s1 = simul_backward_model(init, T, dseries(X, last+1, exon));
        catch ME
            P('\n=== %s FAILED (outer %d it %d): %s\n', CASES{c,1}, outer, it, ME.message); s1 = []; break
        end
        dE = s1.AU_E_L(rs).data - s0.AU_E_L(rs).data;
        if strcmp(CASES{c,3},'none') || max(abs(dE(1:120))) < 1e-7, break, end
        pin = pin - (dE - [0; dE(1:end-1)]);
        pinS = pinS - 0.8*dE;
      end
      if isempty(s1), break, end
      b = 100*(log(s1.AU_PQ_NM(rs).data(1)) - log(s0.AU_PQ_NM(rs).data(1)));
      if abs(b-1) < 1e-3, break, end
      scale = scale/b;
    end
    if isempty(s1), continue, end
    d  = @(v) s1{v}(rs).data - s0{v}(rs).data;
    dl = @(v) 100*(log(s1{v}(rs).data) - log(s0{v}(rs).data));
    Y0 = s0.AU_YER(rs).data; ct = @(v) 100*d(v)./Y0;
    P('\n=== %s   (scale %.4f, PQ_NM Q1 %+.3f %%, max|dE_L| %.1e, pin iters %d)\n', CASES{c,1}, scale, b, max(abs(dE(1:120))), it);
    P('%-26s', 'h'); P('%7d', H); P('\n');
    row = @(lab, x) [P('%-26s', lab), P('%+7.3f', x(H)), P('\n')];
    row('GDP %', dl('AU_YER'));
    row(' ctb C', ct('AU_HH_COR')); row(' ctb IB_NM', ct('AU_IB_NM')); row(' ctb IH', ct('AU_IH'));
    row(' ctb X', ct('AU_X')); row(' ctb -M', -ct('AU_M')); row(' ctb IV', ct('AU_IV_L'));
    row(' identity remainder', dl('AU_YER') - (ct('AU_HH_COR')+ct('AU_IB_NM')+ct('AU_IB_M')+ct('AU_IH')+ct('AU_X')-ct('AU_M')+ct('AU_G')+ct('AU_IG')+ct('AU_IV_L')));
    row('C %', dl('AU_HH_COR')); row('X_NR %', dl('AU_X_NR')); row('IB_NM %', dl('AU_IB_NM'));
    row('PQ_NM level %', dl('AU_PQ_NM')); row('PI_GAP (%/q)', d('AU_PI_GAP'));
    row('nominal E_L (+=depr)', d('AU_E_L')); row('S_GAP (+=depr)', d('AU_S_GAP')); row('RER_PQ_GAP x100', 100*d('AU_RER_PQ_GAP'));
    row('RKB_GAP', d('AU_RKB_GAP')); row('CG_K', d('AU_CG_K')); row('RP_K', d('AU_RP_K')); row('Q_GAP', d('AU_Q_GAP'));
    row('YHAT_NM_DEM x100', 100*d('AU_YHAT_NM_DEM')); row('IB_NM_HAT x100', 100*d('AU_IB_NM_HAT'));
    row('RW_L x100', 100*d('AU_RW_L')); row('U_GAP x100', 100*d('AU_U_GAP'));
    gy = dl('AU_YER'); [mn, imn] = min(gy); [mx, imx] = max(gy);
    P('GDP trough %+.3f @Q%d, peak %+.3f @Q%d; cum Q1-20 %+.3f\n', mn, imn, mx, imx, sum(gy(1:20)));
end
P('\nCOSTPUSH_CF: DONE\n'); fclose(fid);

function setp(kv)
global M_
for i = 1:2:numel(kv)
    ip = find(strcmp(M_.param_names, kv{i}), 1); assert(~isempty(ip), 'setp: %s', kv{i}); M_.params(ip) = kv{i+1};
end
end
