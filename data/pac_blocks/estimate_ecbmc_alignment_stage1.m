function R = estimate_ecbmc_alignment_stage1()
%ESTIMATE_ECBMC_ALIGNMENT_STAGE1  Stage 1 of the ECB-MC alignment workflow (2026-07-04).
%   research/comparators/ECBMC_ALIGNMENT_FIX_WORKFLOW_2026-07-04.md — data verdicts that GATE Stages 2-4.
%   No model edits here; writes data/pac_blocks/results_ecbmc_alignment_stage1.txt.
%
%   G1  (1a/1b -> Stage 2 H1): AU labour-share stationarity + EC speed.
%       ln share = ln( CoE / (P_Y * Y) ), CoE = ABS 5206 A2302915V, P_Y = GDP IPD A2303730T,
%       Y = GDP volume (abs_5206_vol.csv col 124, house-estimator convention). The labour share IS
%       the cumulated (real product wage - productivity) object the model's ln_rw_level would track
%       (up to a heads-vs-hours wedge), so its ADF verdict is the H1 cointegration verdict.
%   G2  (1c -> Stage 3 H2): household NET WORTH / nominal GDP ratio stationarity + dln_c loading.
%       NW from ABS 5232 household balance sheet (column matched on 'NET WORTH' header).
%   G3  (1d -> Stage 2 S4): real-wage LEVEL (labour-share dev) in labour demand, sign/t of a_n_rw.
%       Employment = labo_emp_total (ABS labour account).
%   G4  (1e -> Stage 4 S3): fuel-import price (6457 MPI SITC-3, series 6013004, NEW column) split
%       from pcom: dln p_fuel = c + beta_fp*dln pcom(USD) + b_fx*dln TWI + eps; report beta, resid
%       std/rho for the p_fuel exogenous process.
%
%   Run:  /Applications/MATLAB_R2026a.app/bin/matlab -batch "cd data/pac_blocks; estimate_ecbmc_alignment_stage1"
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'matlab_io')); addpath(fullfile(here,'..','pac_helpers'));
root = auspac_root(); dr = fullfile(root,'data');
out = fullfile(here,'results_ecbmc_alignment_stage1.txt');
fid = fopen(out,'w'); pr = @(varargin) cellfun(@(f) fprintf(f, varargin{:}), {1, fid}, 'UniformOutput', false);
R = struct();

pr('=== ECB-MC ALIGNMENT STAGE 1 — estimation gates (2026-07-04) ===\n');

% ---------------- shared series ----------------
[yq_coe, COE] = get_series_yq('A2302915V');     % compensation of employees, SA, $m (5206)
[yq_py,  PY ] = get_series_yq('A2303730T');     % GDP IPD (5206)
[yqY,    Yv ] = load_abs_csv_col(fullfile(dr,'abs_rba','abs_5206_vol.csv'), 124);   % GDP volume
[yqC,    Cv ] = load_abs_csv_col(fullfile(dr,'abs_rba','abs_5206_vol.csv'), 87);    % consumption volume
[yq_pc,  PC ] = get_series_yq('A2303940R');     % consumption IPD
[yq_n,   EMP] = get_series_yq('labo_emp_total');% labour-account total employment
[yq_pf,  PF ] = get_series_yq('6013004');       % 6457 MPI fuels SITC-3 (NEW, 1981Q3+)
[yq_pcm, PCM] = get_series_yq('GRCPAIUSD');     % RBA commodity index, USD
[yq_fx,  TWI] = get_series_yq('FXRTWI_full');   % TWI (long series; plain FXRTWI is the 14q current-vintage pull)

% ---------------- G1: labour share ----------------
kC=isfinite(COE); kP=isfinite(PY); kY=isfinite(Yv);
[k1, coe, py, yv] = align_quarters(yq_coe(kC),COE(kC), yq_py(kP),PY(kP), yqY(kY),Yv(kY));
lshare = log(coe ./ (py/100 .* yv));            % IPD is index(2021-22=100)-ish; /100 scale irrelevant to logs+demean
lshare = lshare - mean(lshare,'omitnan');
[stat_f, phi_f, hl_f, n_f] = adf_ec(lshare, 4);
i93 = find(k1 >= 1993*4+1, 1);
[stat_93, phi_93, hl_93, n_93] = adf_ec(lshare(i93:end), 4);
pr('\n-- G1: labour share ln(CoE/(P*Y)) --\n');
pr('   full  %s..%s  n=%d : ADF t=%.2f (5%%crit -2.89, 10%% -2.58), phi=%.4f, half-life %.1fq\n', qs(k1(1)), qs(k1(end)), n_f, stat_f, phi_f, hl_f);
pr('   1993+                n=%d : ADF t=%.2f, phi=%.4f, half-life %.1fq\n', n_93, stat_93, phi_93, hl_93);
g1 = ternary(stat_93 < -2.58 || stat_f < -2.58, 'PASS', ternary(stat_93 < -2.17 || stat_f < -2.17, 'BORDERLINE', 'FAIL'));  % -2.17 ~ 25%ile
pr('   GATE G1 = %s  -> lambda_rw_lvl candidate = -phi (1993+) = %.4f\n', g1, -phi_93);
R.G1 = g1; R.lambda_rw_lvl = -phi_93; R.adf_full = stat_f; R.adf_93 = stat_93;

% ---------------- G2: wealth ratio ----------------
% NET WORTH column from the 5232 household balance sheet xlsx (header-matched).
xl = fullfile(dr,'abs_rba','abs_5232_household_balance_sheet.xlsx');
Craw = readcell(xl, 'Sheet','Data1');
hdr1 = string(Craw(1,:));
jnw = find(contains(upper(hdr1), 'NET WORTH'), 1);
assert(~isempty(jnw), 'NET WORTH column not found in %s', xl);
% ABS TS layout: rows 1-9 metadata (desc, unit, type, freq, ..., series ID row 10), data from 11
idrow = string(Craw(10,:)); nwid = idrow(jnw);
dts = Craw(11:end,1); NWv = Craw(11:end,jnw);
ok = cellfun(@(d) isa(d,'datetime')||isnumeric(d), dts) & cellfun(@isnumeric, NWv);
dd = dts(ok); NW = cell2mat(NWv(ok));
if isa(dd{1},'datetime'), dtv = vertcat(dd{:}); else, dtv = datetime(cell2mat(dd), 'ConvertFrom','excel'); end
yq_nw = year(dtv)*4 + quarter(dtv);
kNW=isfinite(NW); kCv=isfinite(Cv); kPc=isfinite(PC);
[k2, nw, py2, yv2, cv2, pc2] = align_quarters(yq_nw(kNW),NW(kNW), yq_py(kP),PY(kP), yqY(kY),Yv(kY), yqC(kCv),Cv(kCv), yq_pc(kPc),PC(kPc));
ngdp_ann = 4 * (py2/100 .* yv2) / 1000;         % $m -> $bn annualized (NW is $bn)
lratio = log(nw ./ ngdp_ann); lratio = lratio - mean(lratio,'omitnan');
[stat_w, phi_w, hl_w, n_w] = adf_ec(lratio, 4);
% dln_c loading on the lagged ratio deviation
dlnc = 100*diff(log(cv2)); dlny = 100*diff(log(yv2)); T = numel(dlnc);
X = [ones(T-1,1), dlnc(1:end-1), dlny(2:end), 100*lratio(2:T)];
RG = ols_full(X, dlnc(2:end));
pr('\n-- G2: household net worth (%s) / annual nominal GDP --\n', nwid);
pr('   ratio %s..%s n=%d : ADF t=%.2f, phi=%.4f, half-life %.1fq\n', qs(k2(1)), qs(k2(end)), n_w, stat_w, phi_w, hl_w);
pr('   dln_c = c + rho dln_c(-1) + b_y dln_y + a_c_wl*ratio(-1):  a_c_wl=%+.5f (t=%+.2f) R2=%.3f n=%d\n', RG.b(4), RG.tstat(4), RG.R2, RG.n);
g2 = ternary(RG.b(4) > 0 && RG.tstat(4) > 1.65, 'PASS', ternary(RG.b(4) > 0 && RG.tstat(4) > 1.0, 'BORDERLINE', 'FAIL'));
pr('   GATE G2 = %s   (need + sign; wealth ratio ABOVE trend -> higher consumption growth)\n', g2);
R.G2 = g2; R.a_c_wl = RG.b(4); R.t_wl = RG.tstat(4); R.adf_wratio = stat_w; R.phi_wratio = phi_w;

% ---------------- G3: real-wage level in labour demand ----------------
kE=isfinite(EMP);
[k3, emp, ls3, yv3] = align_quarters(yq_n(kE),EMP(kE), k1,lshare, yqY(kY),Yv(kY));
dlnN = 100*diff(log(emp)); dlnY3 = 100*diff(log(yv3)); T3 = numel(dlnN);
X3 = [ones(T3-1,1), dlnN(1:end-1), dlnY3(2:end), 100*ls3(2:T3)];
R3 = ols_full(X3, dlnN(2:end));
pr('\n-- G3: labour demand dln_N = c + rho dln_N(-1) + b_y dln_Y + a_n_rw*lshare(-1) --\n');
pr('   %s..%s n=%d : a_n_rw=%+.5f (t=%+.2f) R2=%.3f  [expect NEGATIVE: high real-wage level -> lower labour demand]\n', qs(k3(1)), qs(k3(end)), R3.n, R3.b(4), R3.tstat(4), R3.R2);
g3 = ternary(R3.b(4) < 0 && abs(R3.tstat(4)) > 1.65, 'PASS', 'FAIL');
pr('   GATE G3 = %s\n', g3);
R.G3 = g3; R.a_n_rw = R3.b(4); R.t_nrw = R3.tstat(4);

% ---------------- G4: fuel-import price split ----------------
kPF=isfinite(PF); kPCM=isfinite(PCM); kTWI=isfinite(TWI);
[k4, pf, pcm4, twi4] = align_quarters(yq_pf(kPF),PF(kPF), yq_pcm(kPCM),PCM(kPCM), yq_fx(kTWI),TWI(kTWI));
dpf = 100*diff(log(pf)); dpcm = 100*diff(log(pcm4)); dtwi = 100*diff(log(twi4));
T4 = numel(dpf);
X4 = [ones(T4,1), dpcm, dtwi];
R4 = ols_full(X4, dpf);
res4 = dpf - X4*R4.b;
rho4 = corr(res4(2:end), res4(1:end-1));
pr('\n-- G4: dln p_fuel(AUD, 6013004) = c + beta_fp*dln pcom(USD) + b_fx*dln TWI --\n');
pr('   %s..%s n=%d : beta_fp=%+.4f (t=%+.2f), b_fx=%+.4f (t=%+.2f), R2=%.3f\n', qs(k4(1)), qs(k4(end)), R4.n, R4.b(2), R4.tstat(2), R4.b(3), R4.tstat(3), R4.R2);
pr('   residual: std=%.3f%%/q, AR(1)=%.3f   corr(dln p_fuel, dln pcom)=%.3f\n', std(res4), rho4, corr(dpf, dpcm));
g4 = ternary(R4.n > 100, 'PASS', 'FAIL');
pr('   GATE G4 = %s  -> Stage 4: p_fuel own process (beta_fp pass-through + idiosyncratic eps_pfuel std %.3f)\n', g4, std(res4));
R.G4 = g4; R.beta_fp = R4.b(2); R.sd_pfuel = std(res4); R.rho_pfuel = rho4;

pr('\n=== SUMMARY: G1=%s G2=%s G3=%s G4=%s ===\n', R.G1, R.G2, R.G3, R.G4);
fclose(fid);
fprintf('\nreport -> %s\n', out);
end

% ---------- helpers ----------
function [tstat, phi, hl, n] = adf_ec(x, p)
% ADF with constant + p lagged diffs; returns t on the level coefficient, the EC speed phi
% (Delta x_t = c + phi*x_{t-1} + ...), implied half-life in quarters, and the usable n.
    x = x(isfinite(x)); dx = diff(x); T = numel(dx);
    Y = dx(p+1:end);
    X = [ones(T-p,1), x(p+1:end-1+1-1+0)];   % x_{t-1} aligned: levels x(p+1 : T) pair with dx(p+1:T)
    X = [ones(T-p,1), x(p+1:T)];
    for j = 1:p, X = [X, dx(p+1-j:T-j)]; end %#ok<AGROW>
    b = X\Y; e = Y - X*b; s2 = (e'*e)/(numel(Y)-numel(b));
    V = s2*inv(X'*X); %#ok<MINV>
    tstat = b(2)/sqrt(V(2,2)); phi = b(2); hl = log(0.5)/log(max(1e-9,1+phi)); n = numel(Y);
end
function s = qs(k), y = floor((k-1)/4); q = k-4*y; s = sprintf('%dQ%d', y, q); end
function r = ternary(c, a, b), if c, r = a; else, r = b; end, end
