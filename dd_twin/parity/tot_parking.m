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

% --- WALL T1: the price shock is PERMANENT (an I(1) level shift must not decay).
pcom_perm = abs(d_pcom(end) - shock) < 1e-10;
frep('\nWALL T1 the commodity shock is permanent: |Q%d - shock| = %.3e (wall 1e-10) : %s\n', ...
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

% --- WALL T4 (negative control): consumption must NOT park. The twin's consumption
% block has no commodity channel, so a permanent ToT shock can only reach it through
% the GDP identity, which consumption does not read. A nonzero parked consumption
% response would mean the blocks are coupled in a way nothing in the code says.
c_inert = abs(d_C(end)) < 1e-10;
frep('WALL T4 consumption does NOT park on a ToT shock (no commodity channel exists in\n');
frep('        the twin''s consumption block): |dlog C @Q%d| = %.3e (wall 1e-10) : %s\n', ...
     T, abs(d_C(end)), string(c_inert));
if ~c_inert, allpass = false; end

% --- WALL T5: GDP inherits the mining response through the demand identity, at the
% right SHARE. Checked on the IMPACT quarter, not the terminal one: the identity
% implies dlog(Y)/dlog(IB_M) = IB_M/Y evaluated at the point of comparison, and at
% Q1 that is still the observed data share. See the baseline note below for why the
% terminal quarter is NOT the right place to read this.
share_data  = init.AU_IB_M(last).data / init.AU_YER(last).data;
share_q1    = d_Y(1) / d_ibm(1);
y_ok = d_Y(1) > 0 && abs(share_q1 - share_data) < 1e-3;
frep('WALL T5 GDP inherits mining at the identity share (AU_YER = AU_HH_COR + AU_IB_M +\n');
frep('        AU_REST_DEM): impact dlog(Y)/dlog(IB_M) = %.6f vs the observed mining share\n', share_q1);
frep('        of GDP at %s = %.6f, |diff| = %.3e (wall 1e-3) : %s\n', ...
     char(last), share_data, abs(share_q1 - share_data), string(y_ok));
if ~y_ok, allpass = false; end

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
