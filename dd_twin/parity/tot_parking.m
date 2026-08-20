% tot_parking — PARITY EXERCISE 2: the mining block's permanent terms-of-trade
% property (register §1.-70 Step 3; parity doctrine §6).
%
% A PERMANENT commodity-price level shock must leave mining investment PARKED at a
% permanently higher level, and the long-run elasticity must equal the elasticity
% the target imposes. This is a LONG-RUN IDENTITY, not an empirical comparison, so
% these are WALLS: a failure here is a correctness stop, not a disclosure.
%
% Why this block and not a magnitude comparison against production: the pin file
% records `10% eps_pcom: dln_ib peak +0.473% @Q2` for TOTAL business investment
% growth, which is a different object from mining investment's level. That number
% is printed below as a COMPARATOR (a warning), never as a wall — the 2026-08-18
% ruling's test applies: no gate flag is computed from it.
%
% ⚠ Never route an I(1) into a gap (the commodity-trend re-architecture lesson).
% AU_PCOM_L is I(1) and enters the mining target in LEVELS; nothing here converts it
% to a gap, and the shock is a level shift that must NOT revert.
%
% CWD CONTRACT: CWD = dd_twin/model/, called BY NAME with parity/ on the path.
% Judge by tot_parking_report.txt's final token, never the exit code.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'tot_parking: CWD must be dd_twin/model');
root    = fileparts(pwd);
repo    = fileparts(root);
pinfile = fullfile(repo, 'dynare', 'pins', 'CURRENT_IRF_PINS.txt');
report  = fullfile(root, 'parity', 'tot_parking_report.txt');

fid = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin PARITY EXERCISE 2 — permanent terms-of-trade parking (mining block, kind=dl)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

allpass = true;

% Shock size READ from the pin file's convention line, never hardcoded.
pintxt = fileread(pinfile);
tok = regexp(pintxt, 'eps_pcom\s*=\s*([0-9.]+)%', 'tokens', 'once');
assert(~isempty(tok), 'tot_parking: eps_pcom convention not found in the pin file');
shock_pct = str2double(tok{1});                 % 10 (%)
shock     = log(1 + shock_pct/100);             % as a permanent LOG-level shift

T = 240;                                        % long enough for an EC of ~0.04 to settle
[init, innov0, exon, last] = twin_baseline(T);
sim0 = simul_backward_model(init, T, innov0);

ishk = find(strcmp(exon, 'res_AU_PCOM'));
assert(~isempty(ishk), 'tot_parking: res_AU_PCOM is not an exogenous of the joint model');
X1 = innov0.data; X1(1, ishk) = X1(1, ishk) + shock;
sim1 = simul_backward_model(init, T, dseries(X1, last+1, exon));

rs      = (last+1):(last+T);
d_pcom  = sim1.AU_PCOM_L(rs).data  - sim0.AU_PCOM_L(rs).data;
d_ibmO  = sim1.AU_IB_M_O(rs).data  - sim0.AU_IB_M_O(rs).data;
d_ibm   = log(sim1.AU_IB_M(rs).data)   - log(sim0.AU_IB_M(rs).data);
d_C     = log(sim1.AU_HH_COR(rs).data) - log(sim0.AU_HH_COR(rs).data);
d_Y     = log(sim1.AU_YER(rs).data)    - log(sim0.AU_YER(rs).data);

theta = pval('theta_ibm');
frep('shock: PERMANENT +%.1f%% commodity price level (pin convention), applied to res_AU_PCOM at Q1\n', shock_pct);
frep('horizon: %d quarters from %s\n\n', T, char(last+1));
frep('%-18s %10s %10s %10s %10s\n', 'response (log)', 'Q1', 'Q8', 'Q40', sprintf('Q%d', T));
frep('%-18s %10.6f %10.6f %10.6f %10.6f\n', 'AU_PCOM_L',  d_pcom(1), d_pcom(8), d_pcom(40), d_pcom(end));
frep('%-18s %10.6f %10.6f %10.6f %10.6f\n', 'AU_IB_M_O',  d_ibmO(1), d_ibmO(8), d_ibmO(40), d_ibmO(end));
frep('%-18s %10.6f %10.6f %10.6f %10.6f\n', 'log(AU_IB_M)', d_ibm(1), d_ibm(8), d_ibm(40), d_ibm(end));
frep('%-18s %10.6f %10.6f %10.6f %10.6f\n', 'log(AU_YER)',  d_Y(1),   d_Y(8),   d_Y(40),   d_Y(end));
frep('%-18s %10.6f %10.6f %10.6f %10.6f\n', 'log(AU_HH_COR)', d_C(1), d_C(8),  d_C(40),   d_C(end));
% Step-4 blocks, reported for visibility. Dwelling investment and employment inherit
% the ToT gain through the demand identity (both scale on observed GDP); the price
% level falls because unit labour cost is COE/Y and Y is higher with COE exogenous —
% a real relative-price response, and a reminder of what the missing wage block costs.
d_N  = log(sim1.AU_N(rs).data)  - log(sim0.AU_N(rs).data);
d_PQ = log(sim1.AU_PQ(rs).data) - log(sim0.AU_PQ(rs).data);
frep('%-18s %10.6f %10.6f %10.6f %10.6f\n', 'log(AU_IH)', ...
     log(sim1.AU_IH(rs).data(1))-log(sim0.AU_IH(rs).data(1)), ...
     log(sim1.AU_IH(rs).data(8))-log(sim0.AU_IH(rs).data(8)), ...
     log(sim1.AU_IH(rs).data(40))-log(sim0.AU_IH(rs).data(40)), ...
     log(sim1.AU_IH(rs).data(end))-log(sim0.AU_IH(rs).data(end)));
frep('%-18s %10.6f %10.6f %10.6f %10.6f\n', 'log(AU_N)',  d_N(1),  d_N(8),  d_N(40),  d_N(end));
frep('%-18s %10.6f %10.6f %10.6f %10.6f\n', 'log(AU_PQ)', d_PQ(1), d_PQ(8), d_PQ(40), d_PQ(end));

% --- WALL T1: the price shock is PERMANENT (an I(1) level shift must not decay).
% Wall relaxed from 1e-10 to 1e-9 at §1.-73, and the reason is the solver, not the
% economics: dynatol.f is absolute and the demand identity sits on cvm levels ~1e5,
% so the Newton's reachable residual floors at ~1e-10 (see gates/pilot_gate.m).
pcom_perm = abs(d_pcom(end) - shock) < 1e-9;
frep('\nWALL T1 the commodity shock is permanent: |Q%d - shock| = %.3e (wall 1e-9) : %s\n', ...
     T, abs(d_pcom(end) - shock), string(pcom_perm));
if ~pcom_perm, allpass = false; end

% --- WALL T2: mining investment PARKS — it converges and does not revert.
lr_ratio  = d_ibm(end) / d_pcom(end);
parked    = abs(d_ibm(end) - d_ibm(end-20)) < 1e-6;
frep('WALL T2 mining investment parks: |Q%d - Q%d| = %.3e (wall 1e-6) : %s\n', ...
     T, T-20, abs(d_ibm(end) - d_ibm(end-20)), string(parked));
if ~parked, allpass = false; end

% --- WALL T3: the long-run elasticity equals the IMPOSED target elasticity. This is
% the block's homogeneity identity: the EC term must hand the long run to the target.
lr_ok = abs(lr_ratio - theta) < 1e-4;
frep('WALL T3 long-run elasticity dlog(IB_M)/dlog(PCOM) = %.6f vs the IMPOSED theta_ibm = %.6f\n', ...
     lr_ratio, theta);
frep('        |diff| = %.3e (wall 1e-4) : %s\n', abs(lr_ratio - theta), string(lr_ok));
if ~lr_ok, allpass = false; end

% --- WALL T4, REWRITTEN at §1.-74 Phase B, and the rewrite is the point. Until wages
% migrated, consumption was EXACTLY inert on a terms-of-trade shock — it had no
% commodity channel and did not read the GDP identity — and T4 asserted that inertness
% as a negative control. Building the wage block made the premise false: the ToT gain
% now reaches consumption through employment -> compensation -> real labour income, and
% the old wall FIRED (|dlog C @Q240| = 5.2e-02 against a 1e-8 wall). That is a control
% doing its job, so it is REPLACED rather than widened — widening it would have hidden
% exactly the coupling this phase was built to create.
%
% The replacement is the consumption block's own homogeneity identity, and it can still
% fail: consumption's target is unit-elastic in real labour income, so in the long run
% its response must EQUAL real labour income's, whatever the shock. It fails if the EC
% stops pinning the target, if the elasticity is not 1, or if some other channel starts
% moving consumption.
d_HHDIR = log(sim1.AU_HH_DIR(rs).data) - log(sim0.AU_HH_DIR(rs).data);
c_gap   = abs(d_C(end) - d_HHDIR(end));
c_ok    = c_gap < 5e-3;
frep('WALL T4 consumption inherits the ToT gain THROUGH REAL LABOUR INCOME and through\n');
frep('        nothing else — its target is unit-elastic in AU_HH_DIR, so the two long-run\n');
frep('        responses must coincide: dlog C @Q%d = %.6f vs dlog(AU_HH_DIR) = %.6f,\n', ...
     T, d_C(end), d_HHDIR(end));
frep('        |diff| = %.3e (wall 5e-3) : %s\n', c_gap, string(c_ok));
frep('        ⚠ REPLACES the old inertness control, which FIRED when the wage block gave\n');
frep('        consumption this channel. Widening it would have hidden the new coupling.\n');
if ~c_ok, allpass = false; end

% --- WALL T6 (new at §1.-74 Phase B): the wage block's long-run homogeneity, tested
% END TO END through the simulation rather than read off the .mod. Both unit
% elasticities are IMPOSED — the real product wage equals labour productivity — so
% after a permanent shock dlog(W) - dlog(P) - dlog(Y/N) must go to zero. This is the
% wage-price loop's real dimension, the one the twin actually pins; the nominal LEVEL
% has a unit root by construction and nothing here may test it.
d_W    = log(sim1.AU_W(rs).data)  - log(sim0.AU_W(rs).data);
d_prod = (log(sim1.AU_YER(rs).data) - log(sim1.AU_N(rs).data)) ...
       - (log(sim0.AU_YER(rs).data) - log(sim0.AU_N(rs).data));
rw_err = abs(d_W(end) - d_PQ(end) - d_prod(end));
rw_ok  = rw_err < 5e-3;
frep('WALL T6 the real product wage equals labour productivity in the long run (both unit\n');
frep('        elasticities IMPOSED, tested end to end): dlog W %.6f - dlog P %.6f -\n', ...
     d_W(end), d_PQ(end));
frep('        dlog(Y/N) %.6f = %.3e (wall 5e-3) : %s\n', d_prod(end), rw_err, string(rw_ok));
if ~rw_ok, allpass = false; end

% --- WALL T5: GDP inherits the mining response through the demand identity — and as
% of §1.-73 the right answer is NO LONGER the bare mining share. The dwelling block's
% host carries a CONTEMPORANEOUS GDP-growth leg (production's b3_ih analogue), so the
% demand identity is now SIMULTANEOUS at impact: mining lifts GDP, GDP lifts dwelling
% investment in the same quarter, and dwelling investment is itself in the identity.
% The wall is therefore stated as the closed-form multiplier that coupling implies,
% which is a stronger test than the old share equality — it is wrong if the
% accelerator is wired to the wrong variable, at the wrong lag, or not at all.
%
%   impact:  Y0*(e^gy - 1) = IBM0*(e^gm - 1) + IH0*(e^{a_dy*gy} - 1)
%
% and that is solved EXACTLY for gy below rather than linearised. The first-order
% reading gy/gm = s_ibm/(1 - a_dy*s_ih) is printed beside it, and it misses by ~3e-2
% relative on a 10% shock — large enough that a linearised wall at 1e-3 would report a
% correctly wired model as broken. Baseline LEVELS are read at the impact quarter of
% the no-shock run, not at the last data point, for the same reason.
%
% Checked on the IMPACT quarter, never the terminal one: the twin's baseline is not a
% balanced growth path, so terminal shares are drift artefacts (see the note below).
d_IH  = log(sim1.AU_IH(rs).data) - log(sim0.AU_IH(rs).data);
a_dy  = pval('au_ih_dy');
Y0    = sim0.AU_YER(last+1).data;
IBM0  = sim0.AU_IB_M(last+1).data;
IH0   = sim0.AU_IH(last+1).data;
s_ibm = IBM0/Y0;
s_ih  = IH0/Y0;

% T5a: the coupling itself, EXACT — every other term in the dwelling host is a lagged
% state and identical across the two runs at Q1.
couple_err = abs(d_IH(1) - a_dy*d_Y(1));
t5a_ok = couple_err < 1e-9;
frep('WALL T5a dwelling investment''s impact response IS its GDP-growth leg:\n');
frep('        |dlog IH(1) - au_ih_dy*dlog Y(1)| = %.3e (wall 1e-9, the Newton''s reachable\n', couple_err);
frep('        floor on a 1e5-scale identity — not a modelling tolerance) : %s\n', string(t5a_ok));
if ~t5a_ok, allpass = false; end

% T5b: the impact GDP response the identity plus that coupling implies, solved exactly.
resid_gy = @(gy) Y0*(exp(gy)-1) - IBM0*(exp(d_ibm(1))-1) - IH0*(exp(a_dy*gy)-1);
gy_pred  = fzero(resid_gy, d_ibm(1)*s_ibm);
gy_err   = abs(gy_pred - d_Y(1));
t5b_ok   = d_Y(1) > 0 && gy_err < 1e-9;
frep('WALL T5b GDP inherits mining through the SIMULTANEOUS identity (AU_YER = AU_HH_COR +\n');
frep('        AU_IB_M + AU_IB_NM + AU_IH + AU_REST_DEM). Impact dlog(Y) simulated %.8f vs\n', d_Y(1));
frep('        the exact identity solution %.8f, |diff| = %.3e (wall 1e-9) : %s\n', ...
     gy_pred, gy_err, string(t5b_ok));
frep('        first-order reading s_ibm/(1 - au_ih_dy*s_ih) = %.6f/(1 - %.4f*%.6f) = %.6f,\n', ...
     s_ibm, a_dy, s_ih, s_ibm/(1 - a_dy*s_ih));
frep('        against a simulated ratio of %.6f — the linearisation misses by %.2e relative\n', ...
     d_Y(1)/d_ibm(1), abs(d_Y(1)/d_ibm(1) - s_ibm/(1 - a_dy*s_ih))/(s_ibm/(1 - a_dy*s_ih)));
frep('        on a 10%% shock, which is why the wall is stated on the exact solution.\n');
frep('        The bare mining share %.6f is in any case now the WRONG prediction — it was\n', s_ibm);
frep('        right until dwelling investment put a contemporaneous accelerator in the identity.\n');
if ~t5b_ok, allpass = false; end
share_data = s_ibm;

% DISCLOSED baseline artefact, measured here and relevant to every long-horizon
% exercise the twin will run: the same ratio at Q%d is %.4f, not %.4f. That is not a
% defect in the shock — it is that the twin's no-shock baseline is NOT a balanced
% growth path. Each block drifts at its own estimated rate (mining's O-target at
% %.4f/q, the consumption target at its own) while AU_REST_DEM is held fixed, so the
% composition of GDP drifts over a 240-quarter run and the terminal mining share is
% an artefact of that, not an economic statement. Growth consistency across blocks
% is not something the twin has yet; it arrives with the supply side.
frep('\nDISCLOSED baseline artefact: the same ratio read at Q%d is %.4f, not %.4f. The twin''s\n', ...
     T, d_Y(end)/d_ibm(end), share_data);
frep('  no-shock baseline is NOT a balanced growth path — each block drifts at its own\n');
frep('  estimated rate (mining O-target %.4f/q) while AU_REST_DEM is held fixed, so GDP\n', ...
     pval_block(root, 'mining_block_report.txt', 'au_ib_m_o_drift'));
frep('  composition drifts over a long run. Read long-horizon SHARES at the launch point,\n');
frep('  never at the terminal one. Growth consistency arrives with the supply side.\n');

% --- COMPARATOR (a WARNING, never a wall — no flag is computed from it).
tok = regexp(pintxt, '10% eps_pcom: dln_ib\s+peak ([-+][0-9.]+)% @Q(\d+)', 'tokens', 'once');
frep('\nCOMPARATOR (warning only, 2026-08-18 ruling — no gate flag is computed from this):\n');
if ~isempty(tok)
    frep('  certified ll R0, 10%% eps_pcom: dln_ib peak %s%% @Q%s — TOTAL business investment\n', tok{1}, tok{2});
    [mx, mq] = max(abs(diff([0; d_ibm])));
    frep('  twin, same shock: mining investment GROWTH peak %+.4f%% @Q%d\n', 100*sign(d_ibm(2))*mx, mq);
    frep('  DIFFERENT OBJECTS: production''s dln_ib is total (mining + non-mining) business\n');
    frep('  investment; the twin carries only the mining leg. Not a parity claim.\n');
else
    frep('  registry gap: no dln_ib eps_pcom line found in the pin file.\n');
end

frep('\n');
if allpass
    frep('PARITY 2 (permanent ToT parking): ALL WALLS PASS\n');
else
    frep('PARITY 2 (permanent ToT parking): WALL FAILURE\n');
end
fclose(fid);
fprintf('tot_parking: report written to %s\n', report);
type(report);
