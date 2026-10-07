% s3_pi_impact_attribution — WHY IS THE AUSPAC-PF's IMPACT INFLATION POSITIVE ON A
% TIGHTENING? (S3 attribution instrument, PREREG_S3_EXHIBITS.md §2.2; measurement only,
% no model file moves.)
%
% The pf_monetary DIRECTION regression is PINNED by archaeology to the M6 STAGE 3 battery
% (§1.-192: the estimated Okun `AU_U_GAP = 0.8332*AU_U_GAP(-1) - 13.083*AU_Y_GAP` RETIRED
% for production's accounting identity u_gap = -ln_n_level + phi_lfp*lfp_gap): the pi leg
% read -0.0930 %/q (sign TRUE) at the M6 S1 battery and +0.0275 @Q1 (FALSE) at M6 S3's,
% with only DDFORM/coverage work in between. This instrument makes the mechanism [stated]:
%   (i)  every leg of the AU_PQ law (consumption_joint.mod:2072), shocked-minus-base,
%        Q1-12, on the PF monetary solve (the exhibit's own setup, T = 200);
%   (ii) the wage law's slack leg au_w_slack*AU_U_GAP(-1);
%   (iii) AU_U_GAP's deviation vs the RETIRED-Okun counterfactual
%        u_cf(t) = 0.8332*u_cf(t-1) - 13.083*ygap_dev(t) — a DIAGNOSTIC restatement of
%        the auspac's own shocked paths (§1.-168's u_prod class, NOT a re-solve; the two
%        coefficients are quoted historical constants, [superseded] as model objects);
%   (iv) the same objects on the backward (R0) solve, for the regime contrast.
% UNITS: pi and dlogW legs are fraction/q x100 => %/q at print; U_GAP is PERCENT
% (production's class, §1.-192's one visible bridge); Y_GAP is FRACTION (the retired
% au_okun = 13.083 carried the x100 internally, so u_cf = 13.083*ygap_dev is percent).
% CWD CONTRACT: CWD = auspac/model/, phase-2 state current, parity/ on path.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 's3_pi_attr: CWD must be auspac/model');
report = fullfile(fileparts(fileparts(pwd)), 'research', 'model_build/dd_twin_port/s3_exhibits_2026-08-31', ...
                  's3_pi_impact_attribution_report.txt');
fid  = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('S3 PI IMPACT ATTRIBUTION — the auspac-PF monetary impact inflation decomposed leg by\n');
frep('leg, vs the backward regime and the retired-Okun counterfactual. PREREG_S3_EXHIBITS.md.\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 200;
S = pf_exhibit_setup(T, @s3_bw);
global M_
pv  = @(nm) M_.params(strcmp(M_.param_names, nm));
mlP = S.mlP;

% base + shocked PF solves, exactly the exhibit's construction
b0 = S.fullb; b0.guess = S.ooT0.endo_simul;
[oo0, d0] = pf_solve_auspac(T, S.a, b0);
b1 = S.fullb; b1.shock = true; if d0.ok, b1.guess = oo0.endo_simul; end
[oo1, d1] = pf_solve_auspac(T, S.a, b1);
frep('SOLVES: base relres %.3e, shocked %.3e (wall 1e-10) : %s\n\n', d0.relres, d1.relres, ...
     string(d0.relres < 1e-10 && d1.relres < 1e-10));
assert(d0.relres < 1e-10 && d1.relres < 1e-10, 's3_pi_attr: a PF solve failed the wall');

% fetch with ONE LAG: T+1 values, index 1 = the pre-shock quarter (t = 0)
gl = @(nm, oo) oo.endo_simul(find(strcmp(M_.endo_names, nm), 1), mlP+(0:T))';
dv = @(nm) gl(nm, oo1) - gl(nm, oo0);                  % level deviation, T+1
Q  = 1:12;

% --------- (i) the AU_PQ law, leg by leg (consumption_joint.mod:2072 verbatim) --------
% Each leg evaluated on BOTH paths and differenced, so nonlinearities stay exact.
leg = @(f) f(oo1) - f(oo0);                            % T-vector maker
lagd = @(x) x(1:end-1);                                % value at t-1, aligned to t = 1..T
curd = @(x) x(2:end);                                  % value at t
dlg  = @(nm, oo) diff(log(gl(nm, oo)));                % dlog, t = 1..T
% ⚠ THE LAW DECOMPOSED IS THE MCE ONE (consumption_joint_mce.mod:1961 — the model the PF
% solve runs): the backward law's pe_pq_o + gn-correction + au_pq_hat_tw·pe_pq_hat are
% REPLACED there by the single m=1 jumper PE_MCE_AU_PQ. Run 2 decomposed the BACKWARD
% law on the PF path and its leg-sum control correctly FAILED at 4.66e-05 — the control
% doing its job; restated here rather than papered over.
L = struct();
L.ecm  = leg(@(oo) pv('au_ecm_pac_pq')*(lagd(gl('AU_PQ_TARGET', oo)) - log(lagd(gl('AU_PQ', oo)))));
L.pemce = leg(@(oo) curd(gl('PE_MCE_AU_PQ', oo)));
L.ulc  = leg(@(oo) pv('au_pq_ulc_sr')*diff(log(gl('AU_COE', oo)./gl('AU_YER', oo))) ...
                  - pv('au_pq_ulc_sr')/100*curd(gl('AU_PIBAR', oo)));
L.ygap = leg(@(oo) pv('au_pq_ygap_sr')*curd(gl('AU_YHAT_NM_DEM', oo)));
L.uck  = leg(@(oo) pv('au_pq_uck_sr')*diff(gl('AU_RKB_GAP', oo)));
tot    = leg(@(oo) dlg('AU_PQ', oo));

% the L1 leg reads the t-1 DIFF. mlP = 1, so t = -1 does not exist in endo_simul — and
% it is not needed: both solves share history through t = 0 (the shock hits at Q1), so
% the lagged-diff DEVIATION is exactly 0 at Q1; for t >= 2 it is the t-1 element of the
% contemporaneous diff deviation.
dpqdev = diff(log(gl('AU_PQ', oo1))) - diff(log(gl('AU_PQ', oo0)));   % dev of dlogPQ, t = 1..T
L.L1 = pv('au_pq_pac_L1')*[0; dpqdev(1:T-1)];

names = fieldnames(L);
sumL  = zeros(T, 1);
for k = 1:numel(names), sumL = sumL + L.(names{k}); end
idres = max(abs(sumL(Q) - tot(Q)));
frep('(i) AU_PQ LAW, shocked-minus-base, %%/q (x100), Q1-12. LEG-SUM CONTROL: max |sum - total|\n');
frep('    over Q1-12 = %.3e (< 1e-9; res_AU_PQ is unshocked so the identity must close) : %s\n', ...
     idres, string(idres < 1e-9));
frep('    %-6s', 'leg'); frep(' %+9s', 'Q1'); for q = 2:8, frep(' %+9s', sprintf('Q%d', q)); end; frep('\n');
for k = 1:numel(names)
    v = 100*L.(names{k});
    frep('    %-6s', names{k}); for q = 1:8, frep(' %+9.4f', v(q)); end; frep('\n');
end
v = 100*tot; frep('    %-6s', 'TOTAL'); for q = 1:8, frep(' %+9.4f', v(q)); end; frep('\n');
[~, imax] = max(100*structfun(@(x) x(1), L));
frep('    largest Q1 leg: %s\n\n', names{imax});

% --------- (ii)+(iii) slack: actual vs the retired-Okun counterfactual ---------------
u_dev = curd(dv('AU_U_GAP'));                          % PERCENT, t = 1..T
y_dev = curd(dv('AU_Y_GAP'));                          % FRACTION
u_cf  = zeros(T, 1);
for t = 1:T
    if t == 1, up = 0; else, up = u_cf(t-1); end
    u_cf(t) = 0.8332*up - 13.083*y_dev(t);             % the RETIRED estimates, historical
end
wslack1 = pv('au_w_slack')*[0; u_dev(1:end-1)];        % the wage law's slack leg (t-1)
frep('(ii/iii) SLACK AT IMPACT — identity-Okun actual vs retired-Okun counterfactual (pp):\n');
frep('    %-22s', 'quarter'); for q = 1:8, frep(' %+9d', q); end; frep('\n');
frep('    %-22s', 'u_dev (identity, live)'); for q = 1:8, frep(' %+9.4f', u_dev(q)); end; frep('\n');
frep('    %-22s', 'u_cf (retired Okun)');    for q = 1:8, frep(' %+9.4f', u_cf(q)); end; frep('\n');
frep('    %-22s', 'wage slack leg x100');    for q = 1:8, frep(' %+9.4f', 100*wslack1(q)); end; frep('\n');
r14 = mean(abs(u_dev(1:4)))/max(mean(abs(u_cf(1:4))), eps);
frep('    P-B1: mean|u_dev| / mean|u_cf| over Q1-4 = %.3f (predicted < 0.20) : %s\n\n', ...
     r14, string(r14 < 0.20));

% --------- (iv) the backward regime, same objects ------------------------------------
frep('(iv) BACKWARD (R0), same shock, same objects:\n');
frep('    %-22s', 'quarter'); for q = 1:8, frep(' %+9d', q); end; frep('\n');
frep('    %-22s', 'pi dev %/q');   for q = 1:8, frep(' %+9.4f', S.bw.pi(q)); end; frep('\n');
frep('    %-22s', 'u_dev pp');     for q = 1:8, frep(' %+9.4f', S.bw.u(q)); end; frep('\n');
frep('    %-22s', 'y_dev x100');   for q = 1:8, frep(' %+9.4f', 100*S.bw.y(q)); end; frep('\n');
[~, qk] = max(abs(S.bw.pi(1:60)));
frep('    backward pi peak %+.4f %%/q @Q%d (negative = disinflation, sign leg %s)\n\n', ...
     S.bw.pi(qk), qk, string(S.bw.pi(qk) < 0));

% --------- the PF pi, for the record --------------------------------------------------
piPF = 100*tot;
[pkf, qkf] = max(abs(piPF(1:60)));
frep('PF pi peak %+.4f %%/q @Q%d — the DIRECTION leg''s object (certified R1 -0.0951 @Q4)\n', ...
     piPF(qkf), qkf);
frep('\nS3 PI IMPACT ATTRIBUTION: MEASURED\n');
fclose(fid); type(report);

function bw = s3_bw(S)
Tb = S.T;
simB0 = simul_backward_model(S.init, Tb, S.innov0(S.last+1:S.last+Tb));
X1 = S.innov0(S.last+1:S.last+Tb).data;
X1(1, S.ishk) = X1(1, S.ishk) + S.shock;
simB1 = simul_backward_model(S.init, Tb, dseries(X1, S.last+1, S.exon));
rng2 = S.last+1:S.last+Tb;
lvl  = 100*(log(simB1.AU_PQ(rng2).data) - log(simB0.AU_PQ(rng2).data));
bw = struct();
bw.pi = [lvl(1); diff(lvl)];
bw.u  = simB1.AU_U_GAP(rng2).data - simB0.AU_U_GAP(rng2).data;
bw.y  = simB1.AU_Y_GAP(rng2).data - simB0.AU_Y_GAP(rng2).data;
end
