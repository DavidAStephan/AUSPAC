% w12_fxq1_probe — completion workflow TIER 1 row W1.2: WHAT IS FX_Q1_POS_PIN A NUMBER OF?
% AUSPAC-INTERNAL ONLY (research/model_build/dd_twin_port/lean/ROW_W1.2.md). ⛔ §1.-368's cross-model FX-Q1 comparison is CLOSED
% PREMISE FALSE and stays closed: NOTHING in this probe reads a production number.
%
% The live FX equation (consumption_joint.mod, [name='AU_S_GAP']) is
%   AU_S_GAP = au_s_rho*AU_S_GAP(-1) - au_s_uip*AU_I10Y_GAP - au_s_tot*(AU_PCOM_L - AU_PCOM_BAR)
%              + au_s_pi*AU_PI_GAP - au_s_pi*AU_PI_US_GAP + res_AU_S_GAP
% and AU_I10Y_GAP = au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res_AU_I10Y. On the monetary shock
% this decomposes the Q1..Q8 FX response term by term, ACCUMULATION-FREE at Q1 (every lag is the shared
% initial condition). Each term is recomputed from the simulated paths and pval, never assumed; the
% decomposition's residual is a CONTROL that fires if the compiled equation carries a term not listed.
%
% CWD CONTRACT: CWD = auspac/model, called BY NAME (run_w12_fxq1_probe.m).
% OUTPUT: probes/w12_fxq1_probe_report_<W12_TAG>.txt, default tag LIVE (never a dated file by default).
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'w12_fxq1_probe: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
csvdir = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv');
tag = getenv('W12_TAG'); if isempty(tag), tag = 'LIVE'; end
report = fullfile(root, 'probes', ['w12_fxq1_probe_report_' tag '.txt']);
fid = fopen(report, 'w'); P = @(varargin) fprintf(fid, varargin{:});
P('W1.2 FX-Q1 OBJECT, AUSPAC-INTERNAL (research/model_build/dd_twin_port/lean/ROW_W1.2.md) -- tag %s -- %s\n', tag, ...
  char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
[~, twh] = system(sprintf('cd %s && git hash-object auspac/model/consumption_joint.mod', repo));
P('AUSPAC .mod: git hash-object = %s ; NO production number is read anywhere in this probe\n', strtrim(twh));

T = 200;
[init, innov0, exon, last, ~] = auspac_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
rs = (last+1):(last+T);
IX = readtable(fullfile(csvdir, 'shock_index.csv'), 'TextType', 'string');
target = IX.target_size(strcmp(IX.shock, 'eps_i'));
SE = shock_defs('equivalence'); sh = SE(strcmp({SE.cert}, 'eps_i'));
s1 = shock_run_arm(sh, 1.0, innov0, exon, init, T, last);
b1 = shock_base_of(sh.base_kind, s1, sim0, rs, last); scale = target / b1; npass = 1;
while true
    s1 = shock_run_arm(sh, scale, innov0, exon, init, T, last);
    b2 = shock_base_of(sh.base_kind, s1, sim0, rs, last); npass = npass + 1;
    err = abs(b2 - target) / abs(target);
    if err < 1e-6 || npass >= 4, break, end
    scale = scale * target / b2;
end
P('eps_i: target dAU_I_GAP(Q1) %+.4f (READ from shock_index.csv) ; scale %+.8g ; achieved err %.2e after %d passes\n', ...
  target, scale, err, npass);
d = @(v) s1.(v)(rs).data - sim0.(v)(rs).data;
dS = d('AU_S_GAP'); dI = d('AU_I_GAP'); dI10 = d('AU_I10Y_GAP');
dTOT = d('AU_PCOM_L') - d('AU_PCOM_BAR'); dPI = d('AU_PI_GAP'); dPU = d('AU_PI_US_GAP');
c = struct('rho', pval('au_s_rho'), 'uip', pval('au_s_uip'), 'tot', pval('au_s_tot'), 'pi', pval('au_s_pi'), ...
           'i0', pval('au_i10y_i0'), 'i1', pval('au_i10y_i1'));
lag = [0; dS(1:end-1)];
tl = c.rho*lag; t10 = -c.uip*dI10; tt = -c.tot*dTOT; tp = c.pi*dPI; tu = -c.pi*dPU;
res = dS - (tl + t10 + tt + tp + tu);
r10 = dI10 - (c.i0*dI + c.i1*[0; dI(1:end-1)]);
P('\nCOEFFICIENTS (pval, and where each comes from -- financial.mod / financial.m, read 2026-09-11):\n');
P('  au_s_uip   %+.10f  CALIBRATED: AUSPAC''s own P64-shipped estimate, read from twin_model_object_p64.json\n', c.uip);
P('                            (financial.m:690-705); today''s free estimate is insignificant, t -1.33; the\n');
P('                            .mod labels it "ESTIMATED (not ported)" (financial.mod:289). NOT production''s.\n');
P('  au_i10y_i0 %+.10f  DERIVED: the 40-quarter expectations-hypothesis weight of AUSPAC''s OWN perceived\n', c.i0);
P('                            policy AR(2) (financial.m:168-183). NOT production''s pv_i (T10).\n');
P('  au_i10y_i1 %+.10f  DERIVED, same construction (the weight on I_GAP(-1))\n', c.i1);
P('  au_s_rho   %+.10f  PORTED from rho_s ; au_s_tot %+.4f PORTED from beta_s_tot (x100 x100) ; au_s_pi %+.4f (T1: the x100 bridge Check BR flags)\n', ...
  c.rho, c.tot, c.pi);
P('\nCONTROL C1 -- the decomposition is complete: max|dS - sum of terms| = %.3e ; max|dI10 - (i0 dI + i1 dI(-1))| = %.3e\n', ...
  max(abs(res)), max(abs(r10)));
c1 = max(abs(res)) < 1e-10 && max(abs(r10)) < 1e-10;
P('   C1 : %s   (fires if the compiled AU_S_GAP or AU_I10Y_GAP carries a term this probe does not list)\n', string(c1));
P('\nTHE FX RESPONSE, TERM BY TERM (percent; appreciation < 0)\n');
P('  Q   dS            lag(rho)      -uip*dI10     -tot*dToT     +pi*dPI       -pi*dPI_US    | 10y share of dS\n');
for q = 1:8
    P('  %-3d %+.6e %+.6e %+.6e %+.6e %+.6e %+.6e | %7.3f %%\n', q, dS(q), tl(q), t10(q), tt(q), tp(q), tu(q), 100*t10(q)/dS(q));
end
share1 = t10(1) / dS(1);
P('\nQ1: dS %+.9e ; -uip*i0*dI(1) = %+.9e (%.4f %% of dS) ; every other term %+.3e\n', dS(1), -c.uip*c.i0*dI(1), ...
  100*(-c.uip*c.i0*dI(1))/dS(1), dS(1) - t10(1));
% the pinned object, PARSED from its own file (never typed)
pl = readlines(fullfile(root, 'aux', 'fx_q1_pos_pin.txt'));
pr = pl(startsWith(strtrim(pl), 'R0 |'));
assert(numel(pr) == 1, 'w12_fxq1_probe: expected exactly one live R0 row in fx_q1_pos_pin.txt');
pv = str2double(strtrim(extractBetween(pr, '|', '|')));
P('FX_Q1_POS_PIN R0 row (PARSED): %+.12e ; this probe''s dS(1) %+.12e ; ratio %.8f ; |diff| %.3e\n', ...
  pv(1), dS(1), dS(1)/pv(1), abs(dS(1) - pv(1)));
P('   (monetary_irf.m writes that pin from its OWN run; a ratio of 1 to ~1e-6 says the two runs measure one object)\n');
P('\nW1.2 FX-Q1 PROBE: C1 %s ; Q1 10y share %.4f %% ; %s\n', string(c1), 100*share1, ...
  string(ifelse(abs(share1 - 1) < 0.01, 'THE PIN IS SET ON THE SHORTCUT (-au_s_uip*AU_I10Y_GAP)', 'THE PIN IS NOT ONE TERM')));
fclose(fid);

function y = ifelse(c, a, b)
if c, y = a; else, y = b; end
end
