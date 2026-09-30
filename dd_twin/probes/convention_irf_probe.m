% convention_irf_probe — step 3a FIFTH PASS (rule DECISION_RULE_I.md, PRE-REGISTERED).
% IS OPTION B-f INERT FOR THE SHOCK EXHIBITS, OR ONLY FOR THE LEVEL?
%
% Rule H found res_carry='hosts' closes the level outright (mean Y_GAP -0.00749, WALL T7 PASSES).
% Rule H also ARGUED, and did not measure, that a residual convention is inert for anything that
% differences two simulations. ⚠ THAT ARGUMENT IS NOT FREE: parity/monetary_irf.m's walls
% P2/P5/P7/P9/P14/P16/P18 are RELATIVE PEAK MISSES against certified production pins at a 1e-2
% wall, and the twin's demand identity is written on LEVELS, so a different baseline level changes
% the share weights a log-deviation is taken over. "The residual cancels" is a claim about a
% NONLINEAR system and it is measured here before it licenses anything.
%
% [superseded] (2026-09-21: a HISTORICAL probe -- the shipped default is 'rebase' since row N1.12, §1.-492) NOTHING SHIPPED CHANGES: opts.res_carry stays 'none' by default and this probe passes 'hosts'
% explicitly. CWD = dd_twin/model/, called BY NAME. Judge by the report token (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'convention_irf_probe: CWD must be dd_twin/model');
root   = fileparts(pwd); repo = fileparts(root);
report = fullfile(root, 'probes', 'convention_irf_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin CONVENTION-IRF PROBE (§1.-103 step 3a, 5th pass; rule DECISION_RULE_I.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

pintxt = fileread(fullfile(repo, 'dd_twin', 'ported', 'CURRENT_IRF_PINS.txt'));
tok = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
assert(~isempty(tok), 'convention_irf_probe: shock convention not found in the pin file');
shock_size = str2double(tok{1});
frep('§1 THE SHOCK: 100bp eps_i = %.4f %%/q, READ from dd_twin/ported/CURRENT_IRF_PINS.txt\n\n', shock_size);

T = 60;
CONV = {'none', 'hosts'};
IRF = cell(1, 2);
for c = 1:2
    [init, innov0, exon, last] = twin_baseline(T, struct('res_carry', CONV{c}, 'res_decay', 1.0));
    ishk = find(strcmp(exon, 'res_AU_I_GAP'));
    assert(~isempty(ishk), 'convention_irf_probe: res_AU_I_GAP is not an exogenous');
    X1 = innov0.data; X1(1, ishk) = X1(1, ishk) + shock_size;
    innov1 = dseries(X1, last+1, exon);
    s0 = simul_backward_model(init, T, innov0);
    s1 = simul_backward_model(init, T, innov1);
    rs = (last+1):(last+T);
    d = struct();
    d.C     = 100*(log(s1.AU_HH_COR(rs).data)  - log(s0.AU_HH_COR(rs).data));
    d.IB    = 100*(log(s1.AU_IB_M(rs).data + s1.AU_IB_NM(rs).data) ...
                 - log(s0.AU_IB_M(rs).data + s0.AU_IB_NM(rs).data));
    d.IH    = 100*(log(s1.AU_IH(rs).data)      - log(s0.AU_IH(rs).data));
    d.PI    = (100*diff(log(s1.AU_PQ((last):(last+T)).data)) - 100*diff(log(s0.AU_PQ((last):(last+T)).data)));
    d.I10Y  = s1.AU_I10Y_GAP(rs).data - s0.AU_I10Y_GAP(rs).data;
    d.SGAP  = s1.AU_S_GAP(rs).data    - s0.AU_S_GAP(rs).data;
    d.UGAP  = s1.AU_U_GAP(rs).data    - s0.AU_U_GAP(rs).data;
    IRF{c} = d;
end

OBJ = {'C','consumption %'; 'IB','business inv %'; 'IH','dwelling inv %'; ...
       'PI','AU_PQ inflation %/q'; 'I10Y','AU_I10Y_GAP %/q'; 'SGAP','AU_S_GAP'; 'UGAP','AU_U_GAP pp'};
frep('§2 SIGNED PEAKS UNDER EACH CONVENTION (T = %d)\n', T);
frep('  %-22s %14s %5s %14s %5s %12s %8s\n', 'object', 'none', '@Q', 'hosts', '@Q', 'rel change', 'sign ok');
signs_ok = true; rels = zeros(size(OBJ,1),1);
for i = 1:size(OBJ,1)
    a = IRF{1}.(OBJ{i,1}); b = IRF{2}.(OBJ{i,1});
    [~, ia] = max(abs(a)); [~, ib] = max(abs(b));
    pa = a(ia); pb = b(ib);
    so = (sign(pa) == sign(pb));
    signs_ok = signs_ok && so;
    rels(i) = abs(pb - pa) / max(abs(pa), eps);
    frep('  %-22s %+14.5f %5d %+14.5f %5d %12.4f %8s\n', OBJ{i,2}, pa, ia, pb, ib, rels(i), string(so));
end

% R10-P (§1.-319, 2026-09-05): fx0/fx1 RE-IMPLEMENTED the strict `all(<=0)` predicate the two
% parity scripts no longer gate on; replaced with the SAME production-window form
% (check_bk_var.m:180) for both conventions. No pin/ratchet here -- this is a dated,
% already-adjudicated convention comparison, not the parity record the ratchet guards.
% [superseded 2026-09-05] old form:
%   fx0 = all(IRF{1}.SGAP(1:12) <= 0);
%   fx1 = all(IRF{2}.SGAP(1:12) <= 0);
fx_ok_r10p = @(sgap) (min(sgap(1:12)) < 0) && (mean(sgap(1:12)) < 0) && ...
    (find(sgap == min(sgap), 1) <= 12) && (sgap(find(abs(sgap) == max(abs(sgap)), 1)) < 0) && ...
    (isempty(find(sgap(1:12) > 0, 1)) || isequal(find(sgap(1:12) > 0), 1));
fx0 = fx_ok_r10p(IRF{1}.SGAP);
fx1 = fx_ok_r10p(IRF{2}.SGAP);
frep('\n§3 THE fx_ok GATE LEG (a WALL, not a comparator): production''s window form (R10-P,\n');
frep('  §1.-319) -- min/mean(Q1-12) < 0, trough <= Q12, peak < 0, positives confined to Q1\n');
frep('  none  : %s (max over Q1-12 = %+.6f)\n', string(fx0), max(IRF{1}.SGAP(1:12)));
frep('  hosts : %s (max over Q1-12 = %+.6f)\n', string(fx1), max(IRF{2}.SGAP(1:12)));

frep('\n§4 THE PRE-REGISTERED PREDICTIONS (DECISION_RULE_I.md, stated before this ran)\n');
pI1 = signs_ok;
frep('  P-I1  every peak SIGN unchanged between conventions : %s\n', string(pI1));
pI2 = all(rels < 0.05);
[wmax, iw] = max(rels);
frep('  P-I2  every peak MAGNITUDE changes by < 5%% : worst %s %.4f : %s\n', OBJ{iw,2}, wmax, string(pI2));
pI3 = fx0 && fx1;
frep('  P-I3  fx_ok holds under BOTH conventions : %s\n', string(pI3));

frep('\n§5 THE PRE-REGISTERED RULE (DECISION_RULE_I.md), applied\n');
if pI1 && pI2 && pI3
    verdict = 'B-f INERT FOR THE SHOCK EXHIBITS — step 3b is a low-risk pass';
    frep('  clause 1: the convention is effectively inert for the shock exhibits. B-f''s blast\n');
    frep('  radius is confined to the LEVEL walls.\n');
elseif pI1 && pI3
    verdict = sprintf('B-f MOVES MAGNITUDES (worst %.1f%%) — step 3b is a RE-PINNING pass', 100*wmax);
    frep('  clause 2: signs and the FX wall survive, but peak magnitudes move against 1e-2 parity\n');
    frep('  walls. B-f still explains the level; step 3b must be scoped as a RE-PINNING pass.\n');
    frep('  That is a COST, not a refutation.\n');
else
    verdict = 'B-f DANGEROUS — a sign or the FX wall does not survive the convention';
    frep('  clause 3: the design ruling must weigh a correct LEVEL against a broken SHOCK exhibit.\n');
    frep('  Nothing is flipped.\n');
end

frep('\n§6 STATED LIMITS\n');
frep('  - Peaks only. Two IRFs can share a peak and differ over the tail; the parity walls read\n');
frep('    peaks and peak quarters, which is why those are what is compared.\n');
frep('  - The certified production pins are NOT re-read here. This probe compares the twin to\n');
frep('    ITSELF under two conventions; whether either matches production is monetary_irf''s job.\n');
frep('  - res_decay = 1.0 only. A decayed carry would sit between the two columns.\n');

frep('\n');
frep('CONVENTION IRF PROBE: %s\n', verdict);
fclose(fid); type(report);
